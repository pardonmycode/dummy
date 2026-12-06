"""Data API (fake and client), tools on top of it, source and link checks (F, G, M4, M10)."""
import asyncio
import importlib
import os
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

    database_url = os.environ["DATABASE_URL"]
    monkeypatch.setenv("ENVIRONMENT", "production")
    monkeypatch.setenv("SECRET_KEY", "x" * 40)
    monkeypatch.setenv("DATABASE_URL", "postgresql://u:p@db/widgetly")
    monkeypatch.setenv("DATA_API_URL", "")
    try:
        with pytest.raises(RuntimeError, match="DATA_API_URL"):
            importlib.reload(config)
    finally:
        monkeypatch.setenv("ENVIRONMENT", "")
        monkeypatch.setenv("DATABASE_URL", database_url)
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


# --- Grounding: sources, invented events, links, tool data as data -------------------------

def test_tool_data_is_shortened_and_cleaned():
    cleaned = grounding.clean_tool_data({"text": "a\x00b\x1b" + "x" * 600, "items": list(range(50))})
    assert cleaned["text"].startswith("ab") and len(cleaned["text"]) == grounding.MAX_TEXT + 1
    assert len(cleaned["items"]) == grounding.MAX_ITEMS


def test_links_to_foreign_domains_are_removed_everywhere():
    data = {
        "events": [{"name": "A", "link": "https://evil.example/x", "url": "https://events.widgetly.example/e/1"}],
        "note": "Mehr unter https://evil.example/y und https://news.widgetly.example/a/1",
    }
    cleaned, removed = grounding.strip_disallowed_links(data)
    assert removed == 2
    assert "link" not in cleaned["events"][0]
    assert cleaned["events"][0]["url"] == "https://events.widgetly.example/e/1"
    assert cleaned["note"] == "Mehr unter [Link entfernt] und https://news.widgetly.example/a/1"


def test_invented_events_are_dropped_and_all_invented_is_invalid():
    tool_event = {"name": "Techno Night", "venue": "Club", "start": "2026-12-06T23:00:00"}
    tools = [{"name": "search_events", "result": {"events": [tool_event]}}]
    data = {"events": [{"name": "techno night "}, {"name": "Erfunden"}], "sources": ["x"]}
    kept, errors = grounding.ground_events(data, tools)
    assert [e["name"] for e in kept["events"]] == ["Techno Night"] and errors == []
    _, errors = grounding.ground_events({"events": [{"name": "Erfunden"}]}, tools)
    assert errors


def test_sources_are_required_when_the_schema_requires_them():
    schema = {"required": ["events", "sources"]}
    assert grounding.check_sources(schema, {"sources": []})
    assert grounding.check_sources(schema, {})
    assert grounding.check_sources(schema, {"sources": [{"name": "API"}]}) == []
    assert grounding.check_sources({"required": ["x"]}, {}) == []


def test_party_answer_without_tool_call_is_rejected(monkeypatch):
    """M4: a model that skips the tool and makes up events gets nothing through."""
    invented = {"events": [{"name": "Phantasie-Party", "location": "Irgendwo", "start": "2026-12-31T22:00"}],
                "sources": [{"name": "Ausgedacht"}]}

    class NoTools:
        calls = 0

        async def chat(self, messages, model=None, tools=None, json_output=False):
            NoTools.calls += 1
            return AIResponse(content=json.dumps(invented), model="fake", tokens_used=1, sources=[], tool_calls=[])

    monkeypatch.setattr(pipeline, "get_provider", lambda: NoTools())
    result = asyncio.run(pipeline.run_widget_pipeline("parties", {"user_id": new_user_id()},
                                                      location="Berlin", force_refresh=True))
    assert result["status"] == "invalid"
    assert result["data"] == {}
    assert NoTools.calls == 2  # one retry with the reason


def test_retry_tells_the_model_what_was_wrong():
    text = pipeline._retry_instruction(["Keine Quellen angegeben"])
    assert text.startswith(pipeline.RETRY_INSTRUCTION)
    assert "Keine Quellen angegeben" in text and "Werkzeug-Ergebnissen" in text


def test_schema_checks_nested_fields_and_types():
    from app.ai.validation import validate_widget_data

    bad = {"events": [{"name": "A", "location": "B"}], "sources": []}
    errors = validate_widget_data("party_recommendations", bad)["errors"]
    assert "Missing required field: events[0].start" in errors
    wrong_type = {"location": "Berlin", "current": {"temperature": "warm", "condition": "x"}, "sources": []}
    assert "current.temperature: expected number" in validate_widget_data("weather_summary", wrong_type)["errors"]
