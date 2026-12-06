"""Tests for the data format the app relies on (R3)."""
import uuid
from datetime import datetime, timedelta, timezone

import httpx
import pytest
from fastapi.testclient import TestClient

from app import weather
from app.ai.pipeline import build_widget_json
from app.auth import create_access_token
from app.main import app
from app.models import SessionLocal, User
from app.tracker_store import TRACKER_UNITS

FORECAST = {
    "current": {"temperature_2m": 1.8, "weather_code": 3},
    "hourly": {
        "time": ["2026-11-30T23:00", "2026-12-01T00:00"],
        "temperature_2m": [1.9, 1.8],
        "weather_code": [3, 61],
    },
    "daily": {
        "time": ["2026-11-30", "2026-12-01"],
        "weather_code": [71, 0],
        "temperature_2m_max": [1.9, 5.1],
        "temperature_2m_min": [-1.5, 0.4],
    },
}

client = TestClient(app)


def new_user_headers():
    db = SessionLocal()
    try:
        user = User(
            email=f"{uuid.uuid4().hex}@example.com", password_hash="x", name="Test"
        )
        db.add(user)
        db.commit()
        return {"Authorization": f"Bearer {create_access_token({'sub': str(user.id), 'ver': user.token_version})}"}
    finally:
        db.close()


@pytest.fixture
def headers():
    return new_user_headers()


@pytest.fixture
def fake_weather(monkeypatch):
    weather._cache.clear()
    calls = []

    async def fetch_json(url, params):
        calls.append((url, params))
        if url == weather.GEOCODING_URL:
            if params["name"] == "Nirgendwo":
                return {}
            return {"results": [{"name": params["name"], "latitude": 1, "longitude": 2}]}
        return FORECAST

    monkeypatch.setattr(weather, "fetch_json", fetch_json)
    yield calls
    weather._cache.clear()


def test_weather_uses_location_and_app_format(headers, fake_weather):
    r = client.get("/api/widgets/weather/data?location=Hamburg", headers=headers)
    assert r.status_code == 200
    body = r.json()
    assert body["status"] == "ok"
    assert body["sources"] == [{"name": "Open-Meteo"}]
    assert body["data"] == {
        "location": "Hamburg",
        "temperature": 1.8,
        "condition": "Bewölkt",
        "icon": "cloudy",
        "hourly": [
            {"time": "23:00", "temp": 1.9, "icon": "cloudy"},
            {"time": "00:00", "temp": 1.8, "icon": "rain"},
        ],
        "daily": [
            {"date": "Mo", "high": 1.9, "low": -1.5, "icon": "snow"},
            {"date": "Di", "high": 5.1, "low": 0.4, "icon": "sunny"},
        ],
    }


def test_weather_is_cached_per_location(headers, fake_weather):
    for location in ("Hamburg", "hamburg", "Berlin"):
        client.get(f"/api/widgets/weather/data?location={location}", headers=headers)
    assert len(fake_weather) == 4  # two locations, two requests each


def test_unknown_location_is_404(headers, fake_weather):
    r = client.get("/api/widgets/weather/data?location=Nirgendwo", headers=headers)
    assert r.status_code == 404


def test_weather_outage_is_502(headers, monkeypatch):
    weather._cache.clear()

    async def fail(url, params):
        raise httpx.ConnectError("offline")

    monkeypatch.setattr(weather, "fetch_json", fail)
    r = client.get("/api/widgets/weather/data", headers=headers)
    assert r.status_code == 502


@pytest.mark.parametrize("tracker,unit", sorted(TRACKER_UNITS.items()))
def test_tracker_entries_show_up_in_widget(headers, tracker, unit):
    r = client.post(
        f"/api/tracker/{tracker}/entries", json={"value": 20, "unit": unit}, headers=headers
    )
    assert r.status_code == 200
    data = client.get(f"/api/widgets/{tracker}_tracker/data", headers=headers).json()["data"]
    assert [e["value"] for e in data["entries"]] == [20]
    # The other user must not see the entry
    other = client.get(
        f"/api/widgets/{tracker}_tracker/data", headers=new_user_headers()
    ).json()
    assert other["data"] == {"entries": []}


def test_tracker_timestamps_keep_the_same_instant(headers):
    sent = datetime.now(timezone(timedelta(hours=5))).replace(microsecond=0)
    client.post(
        "/api/tracker/protein/entries",
        json={"value": 1, "unit": "g", "timestamp": sent.isoformat()},
        headers=headers,
    )
    data = client.get("/api/widgets/protein_tracker/data", headers=headers).json()["data"]
    received = datetime.fromisoformat(data["entries"][0]["timestamp"])
    assert received.tzinfo is not None
    assert received == sent


def test_ai_widget_without_provider_is_unavailable(headers):
    body = client.get("/api/widgets/tasks/data", headers=headers).json()
    assert body["status"] == "unavailable"
    assert body["data"] == {}


def test_build_widget_json_always_returns_objects():
    ok = build_widget_json("x", {"content": '{"a": 1}', "sources": ["Quelle"]}, {})
    assert (ok["data"], ok["status"]) == ({"a": 1}, "ok")
    assert ok["sources"] == [{"name": "Quelle"}]
    for text in ("Hallo", "[1]", '"x"', ""):
        result = build_widget_json("x", {"content": text}, {})
        assert (result["data"], result["status"]) == ({}, "unavailable")


def test_sync_and_templates_are_not_shadowed(headers):
    widgets = [{"id": "a", "widgetType": "weather"}]
    r = client.post(
        "/api/dashboard/sync",
        json={"dashboards": [{"name": "Mein", "widgets": widgets}]},
        headers=headers,
    )
    assert r.status_code == 200
    r = client.get("/api/dashboard/sync", headers=headers)
    assert r.status_code == 200
    dashboard = r.json()["dashboards"][0]
    assert dashboard["widgets"] == widgets
    assert client.get("/api/dashboard/templates", headers=headers).status_code == 200
    assert client.get(f"/api/dashboard/{dashboard['id']}", headers=headers).status_code == 200


@pytest.mark.parametrize(
    "origin, allowed",
    [
        ("http://localhost:54321", True),
        ("http://127.0.0.1:1234", True),
        ("http://localhost.evil.example", False),
        ("https://evil.example", False),
    ],
)
def test_cors_allows_only_local_origins(origin, allowed):
    r = client.options(
        "/api/auth/login",
        headers={"Origin": origin, "Access-Control-Request-Method": "POST"},
    )
    assert (r.headers.get("access-control-allow-origin") == origin) is allowed
