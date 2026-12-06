"""Data API (fake and client), tools on top of it, source and link checks (F, G, M4, M10)."""
import asyncio
import importlib
import json
import uuid

import httpx
import pytest
from fastapi.testclient import TestClient

from app import data_api, tracker_store
from app.ai import grounding, pipeline
from app.ai.provider import AIResponse
from app.ai.tools import get_food_nutrition, get_news, get_tracker_data
from app.models import SessionLocal, User
from fake_data_api.app import app as fake_app

fake = TestClient(fake_app)


def new_user_id():
    with SessionLocal() as db:
        user = User(email=f"{uuid.uuid4().hex}@example.com", password_hash="x", name="Test")
        db.add(user)
        db.commit()
        return user.id


# --- The fake API -------------------------------------------------------------------

def test_fake_events_are_deterministic_and_complete():
    first = fake.get("/v1/events", params={"city": "Koeln", "date": "2026-12-31"}).json()
    again = fake.get("/v1/events", params={"city": "köln", "date": "2026-12-31"}).json()
    assert first == again
    assert first["city"] == "Köln"
    for event in first["events"]:
        assert {"id", "name", "venue", "address", "coordinates", "start", "end", "price", "link"} <= set(event)
        assert event["start"].startswith("2026-12-31")
    assert first["events"] == sorted(first["events"], key=lambda e: e["start"])


def test_fake_events_validate_their_input():
    assert fake.get("/v1/events", params={"city": "Berlin", "date": "morgen"}).status_code == 422
    assert fake.get("/v1/events", params={"city": "Berlin", "type": "rave"}).status_code == 422
    assert fake.get("/v1/events", params={"city": "Berlin", "limit": 2}).json()["events"].__len__() <= 2


def test_fake_food_scales_with_the_amount():
    body = fake.get("/v1/food", params={"query": "quark", "amount_g": 250}).json()
    assert body["food"] == "Magerquark"
    assert body["protein"] == 30.0 and body["calories"] == 168
    assert fake.get("/v1/food", params={"query": "Drachenfrucht"}).status_code == 404


def test_fake_news():
    body = fake.get("/v1/news", params={"topic": "Fußball", "limit": 3}).json()
    assert len(body["articles"]) == 3
    assert all(a["link"].startswith("https://news.widgetly.example/") for a in body["articles"])


# --- The client -----------------------------------------------------------------------

def test_client_uses_the_configured_api_with_its_key(monkeypatch):
    seen = []

    def handler(request: httpx.Request):
        seen.append(request)
        return httpx.Response(200, json={"city": "Berlin", "events": [], "source": {"name": "Echt"}})

    real_client = httpx.AsyncClient
    monkeypatch.setattr(data_api.settings, "DATA_API_URL", "https://data.example.test")
    monkeypatch.setattr(data_api.settings, "DATA_API_KEY", "geheim")
    monkeypatch.setattr(data_api.httpx, "AsyncClient",
                        lambda **kwargs: real_client(transport=httpx.MockTransport(handler), **kwargs))

    body = asyncio.run(data_api.get_events("Berlin", date="2026-12-31"))

    assert body["source"] == {"name": "Echt"}
    request = seen[0]
    assert str(request.url).startswith("https://data.example.test/v1/events?")
    assert request.url.params["city"] == "Berlin" and request.url.params["date"] == "2026-12-31"
    assert request.headers["Authorization"] == "Bearer geheim"
    assert not data_api.is_fake()


def test_client_reports_failures(monkeypatch):
    real_client = httpx.AsyncClient
    monkeypatch.setattr(data_api.settings, "DATA_API_URL", "https://data.example.test")
    monkeypatch.setattr(data_api.httpx, "AsyncClient", lambda **kwargs: real_client(
        transport=httpx.MockTransport(lambda request: httpx.Response(500)), **kwargs))
    with pytest.raises(data_api.DataApiError):
        asyncio.run(data_api.get_news("Wetter"))


def test_production_needs_a_data_api(monkeypatch):
    from app import config

    monkeypatch.setenv("ENVIRONMENT", "production")
    monkeypatch.setenv("SECRET_KEY", "x" * 40)
    monkeypatch.setenv("DATA_API_URL", "")
    try:
        with pytest.raises(RuntimeError, match="DATA_API_URL"):
            importlib.reload(config)
    finally:
        monkeypatch.setenv("ENVIRONMENT", "")
        importlib.reload(config)


@pytest.mark.parametrize("url, allowed", [
    ("https://events.widgetly.example/e/1", True),
    ("https://widgetly.example", True),
    ("https://www.openstreetmap.org/x", True),
    ("http://events.widgetly.example/e/1", False),  # no https
    ("https://widgetly.example.evil.com/", False),
    ("https://evilwidgetly.example/", False),
    ("javascript:alert(1)", False),
    ("not a url", False),
])
def test_link_allow_list(url, allowed):
    assert data_api.link_allowed(url) is allowed


# --- Tools ------------------------------------------------------------------------------

def test_food_and_news_tools_use_the_data_api():
    food = asyncio.run(get_food_nutrition("Haferflocken", 50))
    assert food["food"] == "Haferflocken" and food["protein"] == 6.8
    assert food["sources"][0]["name"] == "Widgetly Data API (Fake)"
    assert asyncio.run(get_food_nutrition("Einhornfleisch"))["error"] == "Food not found"
    news = asyncio.run(get_news("Klima"))
    assert news["articles"] and news["sources"]


def test_tracker_tool_returns_only_the_users_own_entries():
    owner, other = new_user_id(), new_user_id()
    with SessionLocal() as db:
        tracker_store.add_entry(db, owner, "protein", 30, "g")
        tracker_store.add_entry(db, owner, "protein", 20, "g")
        tracker_store.add_entry(db, other, "protein", 999, "g")
        db.commit()
    data = asyncio.run(get_tracker_data(owner))
    assert list(data["trackers"]) == ["protein"]
    assert sum(data["trackers"]["protein"]["per_day"].values()) == 50
    assert asyncio.run(get_tracker_data(0))["error"] == "No user"


def test_the_pipeline_passes_the_user_to_the_tracker_tool(monkeypatch):
    seen = {}

    async def fake_tracker(user_id, tracker_type=None):
        seen["user_id"] = user_id
        return {"trackers": {}}

    monkeypatch.setattr(pipeline, "get_tracker_data", fake_tracker)
    asyncio.run(pipeline.execute_tool("get_tracker_data", {}, {"user_id": 42}))
    assert seen == {"user_id": 42}


