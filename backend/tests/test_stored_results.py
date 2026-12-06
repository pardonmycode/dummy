"""GET /widgets/{id}/data and the stored AI results (R2-M2)."""
import uuid
from datetime import datetime, timedelta, timezone

import pytest
from fastapi.testclient import TestClient

from app import widget_results
from app.ai import cache, evals, pipeline, tracing
from app.ai.provider import AIResponse
from app.auth import create_access_token
from app.main import app
from app.models import SessionLocal, User

client = TestClient(app)


def new_user():
    with SessionLocal() as db:
        user = User(email=f"{uuid.uuid4().hex}@example.com", password_hash="x", name="Test")
        db.add(user)
        db.commit()
        token = create_access_token({"sub": str(user.id), "ver": user.token_version})
        return user.id, {"Authorization": f"Bearer {token}"}


def stored(user_id, insights, age_minutes):
    generated = datetime.now(timezone.utc) - timedelta(minutes=age_minutes)
    result = {"schemaVersion": 1, "data": {"insights": insights}, "sources": [{"name": "Widgetly Tracker"}],
              "generatedAt": generated.isoformat(), "expiresAt": None, "status": "ok"}
    with SessionLocal() as db:
        assert widget_results.store_result(db, user_id, "health_insights", result, create=True)


class Model:
    def __init__(self, content='{"insights": ["neu"], "sources": [{"name": "Widgetly Tracker"}]}'):
        self.content, self.calls = content, 0

    async def chat(self, messages, model=None, tools=None, json_output=False):
        self.calls += 1
        return AIResponse(content=self.content, model="fake", tokens_used=5, sources=[], tool_calls=[])


@pytest.fixture
def model(monkeypatch):
    fake = Model()
    monkeypatch.setattr(pipeline, "get_provider", lambda: fake)
    return fake


def get(headers, widget="health_insights", **params):
    return client.get(f"/api/widgets/{widget}/data", params=params, headers=headers).json()


def test_a_fresh_stored_result_is_returned_without_the_ai(model):
    user_id, headers = new_user()
    stored(user_id, ["gespeichert"], age_minutes=5)
    body = get(headers)
    assert body["data"] == {"insights": ["gespeichert"]} and body["status"] == "ok"
    assert model.calls == 0


def test_an_old_result_is_refreshed_and_the_new_one_stored(model):
    user_id, headers = new_user()
    stored(user_id, ["alt"], age_minutes=60)
    assert get(headers)["data"]["insights"] == ["neu"]
    assert model.calls == 1
    with SessionLocal() as db:
        assert widget_results.load_result(db, user_id, "health_insights")["data"]["insights"] == ["neu"]
    # Now fresh: the next request needs no AI call
    get(headers)
    assert model.calls == 1


def test_the_first_valid_answer_is_stored(model):
    user_id, headers = new_user()
    assert get(headers)["data"]["insights"] == ["neu"]
    with SessionLocal() as db:
        assert widget_results.load_result(db, user_id, "health_insights") is not None


def test_when_the_ai_fails_the_last_valid_data_is_returned_as_stale(model):
    user_id, headers = new_user()
    stored(user_id, ["alt"], age_minutes=60)
    model.content = "kein JSON"
    body = get(headers)
    assert body["status"] == "stale"
    assert body["data"] == {"insights": ["alt"]}


def test_without_stored_data_a_failure_is_reported(model):
    _, headers = new_user()
    model.content = "kein JSON"
    body = get(headers)
    assert body["status"] != "ok" and body["data"] == {}


@pytest.mark.parametrize("widget", ["tasks", "steps_tracker", "tagesbriefing", "mood_tracker"])
def test_widgets_without_ai_data_leave_no_trace(model, widget):
    user_id, headers = new_user()
    assert get(headers, widget=widget)["status"] == "unavailable"
    assert model.calls == 0
    assert tracing.get_traces(user_id=user_id) == []


def test_parties_are_shared_by_city(monkeypatch):
    """The party answer depends only on the city: a second user of the same
    city gets it without another AI call."""
    scripted = evals.ScriptedModel("grounded")
    monkeypatch.setattr(pipeline, "get_provider", lambda: scripted)
    cache.clear_cache()
    first = get(new_user()[1], widget="parties", location="Leipzig")
    calls = scripted.calls
    second = get(new_user()[1], widget="parties", location="leipzig")
    assert first["status"] == "ok" and first["data"]["events"]
    assert second["data"] == first["data"]
    assert scripted.calls == calls
