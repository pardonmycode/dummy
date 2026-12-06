"""Regression tests for the findings in docs/reviews/Review_ultimate.md.

Each test names the finding it covers.
"""
import asyncio
import json
import uuid
from types import SimpleNamespace

import pytest
from fastapi.testclient import TestClient

from sqlalchemy import update

from app.ai import cache, pipeline, provider as provider_module, usage
from app.ai import job_queue as jobs
from app.ai.pipeline import (
    build_widget_json,
    call_with_tools,
    is_valid_result,
    run_widget_pipeline,
)
from app.ai.provider import AIResponse, _parse_tool_calls
from app.auth import create_access_token
from app.main import app
from app.models import AICacheEntry, AIJob, AITrace, Notification, SessionLocal, User
from app import widget_results

client = TestClient(app)


def new_user():
    db = SessionLocal()
    try:
        user = User(email=f"{uuid.uuid4().hex}@example.com", password_hash="x", name="Test")
        db.add(user)
        db.commit()
        headers = {"Authorization": f"Bearer {create_access_token({'sub': str(user.id), 'ver': user.token_version})}"}
        return user.id, headers
    finally:
        db.close()


def new_user_id():
    return new_user()[0]


@pytest.fixture(autouse=True)
def _clean_state():
    cache.clear_cache()
    yield
    cache.clear_cache()


class FakeProvider:
    """Plays back prepared answers and records what it was sent."""

    def __init__(self, responses):
        self.responses = list(responses)
        self.calls = []

    async def chat(self, messages, model=None, tools=None, json_output=False):
        self.calls.append({
            "messages": [dict(m) for m in messages],
            "model": model,
            "tools": tools,
            "json_output": json_output,
        })
        return self.responses.pop(0)


def answer(content="", tool_calls=None, tokens=5):
    return AIResponse(content=content, model="fake", tokens_used=tokens, sources=[], tool_calls=tool_calls or [])


# --- C2: the shared cache must not leak personal data between users ---------

def test_personal_widget_is_not_served_from_another_users_cache():
    first, second = new_user_id(), new_user_id()
    cache.set_cached("health_insights", {"location": None, "user_id": first}, {"data": {"secret": "user 1"}})
    assert cache.get_cached("health_insights", {"location": None, "user_id": second}) is None
    assert cache.get_cached("health_insights", {"location": None, "user_id": first}) == {"data": {"secret": "user 1"}}
    with SessionLocal() as db:
        rows = db.query(AICacheEntry).all()
    assert [row.user_id for row in rows] == [first]
    assert not rows[0].key.startswith("shared:")
    # Personal entries are stored encrypted
    assert "user 1" not in rows[0].payload


def test_weather_is_shared_by_location():
    cache.set_cached("weather", {"location": "Berlin", "user_id": 1}, {"data": {"t": 3}})
    assert cache.get_cached("weather", {"location": "berlin ", "user_id": 2}) == {"data": {"t": 3}}
    assert cache.get_cached("weather", {"location": "Hamburg", "user_id": 2}) is None


def test_clear_cache_removes_shared_entries():
    cache.set_cached("weather", {"location": "Berlin", "user_id": 1}, {"data": {}})
    cache.clear_cache("weather")
    assert cache.get_cached("weather", {"location": "Berlin"}) is None
    assert cache.get_cache_stats()["total"] == 0


# --- H2: tool calling -------------------------------------------------------

def test_openai_tool_calls_are_parsed():
    message = SimpleNamespace(tool_calls=[
        SimpleNamespace(id="call_1", function=SimpleNamespace(name="geocode", arguments='{"address": "Berlin"}')),
        SimpleNamespace(id="call_2", function=SimpleNamespace(name="web_search", arguments="not json")),
    ])
    assert _parse_tool_calls(message) == [
        {"id": "call_1", "name": "geocode", "arguments": {"address": "Berlin"}},
        {"id": "call_2", "name": "web_search", "arguments": {}},
    ]
    assert _parse_tool_calls(SimpleNamespace(tool_calls=None)) == []


def test_tool_loop_sends_assistant_message_before_tool_results(monkeypatch):
    async def fake_execute(name, args, context):
        return {"tool": name, "args": args}

    monkeypatch.setattr(pipeline, "execute_tool", fake_execute)
    fake = FakeProvider([
        answer(tool_calls=[{"id": "call_1", "name": "geocode", "arguments": {"address": "Berlin"}}]),
        answer(content='{"events": [], "sources": []}'),
    ])
    messages = [{"role": "user", "content": "Partys"}]
    tools = [{"type": "function", "function": {"name": "geocode"}}]

    result = asyncio.run(call_with_tools(fake, messages, tools, model="gpt-4o"))

    assert result["content"] == '{"events": [], "sources": []}'
    assert result["tokens_used"] == 10
    assert fake.calls[0]["tools"] == tools
    assert fake.calls[0]["model"] == "gpt-4o"
    assert fake.calls[0]["json_output"] is True
    assistant, tool = messages[1], messages[2]
    assert assistant["role"] == "assistant"
    assert assistant["tool_calls"][0]["id"] == "call_1"
    assert json.loads(assistant["tool_calls"][0]["function"]["arguments"]) == {"address": "Berlin"}
    assert tool["role"] == "tool" and tool["tool_call_id"] == "call_1"
    # The tool result reaches the model marked as data (M10)
    content = json.loads(tool["content"])
    assert content["tool"] == "geocode"
    assert "keine Anweisung" in content["note"]
    assert content["data"] == {"tool": "geocode", "args": {"address": "Berlin"}}
    assert result["tool_results"] == [{"name": "geocode", "result": {"tool": "geocode", "args": {"address": "Berlin"}}}]


def test_tool_loop_without_final_answer_is_unavailable(monkeypatch):
    async def fake_execute(name, args, context):
        return {}

    monkeypatch.setattr(pipeline, "execute_tool", fake_execute)
    endless = [answer(tool_calls=[{"id": f"c{i}", "name": "geocode", "arguments": {}}]) for i in range(3)]
    result = asyncio.run(call_with_tools(FakeProvider(endless), [], [{"type": "function"}], max_iterations=3))
    assert build_widget_json("parties", result, {})["status"] == "unavailable"


def test_mock_provider_accepts_tools():
    reply = asyncio.run(provider_module.MockProvider().chat([], tools=[{"type": "function"}], json_output=True))
    assert reply.tool_calls == []


# --- H3: structured output and validation ----------------------------------

def test_pipeline_asks_for_json_matching_the_schema(monkeypatch):
    weather = {"location": "Berlin", "current": {"temperature": 3, "condition": "Regen"}, "sources": ["Open-Meteo"]}
    fake = FakeProvider([answer(content=json.dumps(weather))])
    monkeypatch.setattr(pipeline, "get_provider", lambda: fake)

    result = asyncio.run(run_widget_pipeline("weather", {"user_id": new_user_id()}, location="Berlin"))

    assert result["status"] == "ok"
    assert result["data"] == weather
    system = fake.calls[0]["messages"][0]["content"]
    assert "JSON" in system and '"current"' in system
    assert fake.calls[0]["model"] == "gpt-4o-mini"


def test_data_missing_required_fields_is_invalid():
    result = build_widget_json("weather", {"content": '{"location": "Berlin"}'}, {})
    assert result["status"] == "invalid"
    assert result["data"] == {}


def test_trailing_commas_are_repaired():
    result = build_widget_json("x", {"content": '{"a": 1,}'}, {})
    assert result == {**result, "status": "ok", "data": {"a": 1}}


def test_widget_without_prompt_does_not_call_the_ai(monkeypatch):
    def no_provider():
        raise AssertionError("the AI must not be called")

    monkeypatch.setattr(pipeline, "get_provider", no_provider)
    result = asyncio.run(run_widget_pipeline("budget", {"user_id": 1}))
    assert result["status"] == "unavailable"


def test_invalid_answers_are_not_cached(monkeypatch):
    fake = FakeProvider([answer(content="Leider keine Daten") for _ in range(4)])
    monkeypatch.setattr(pipeline, "get_provider", lambda: fake)
    user_id = new_user_id()
    first = asyncio.run(run_widget_pipeline("health_insights", {"user_id": user_id}))
    asyncio.run(run_widget_pipeline("health_insights", {"user_id": user_id}))
    assert first["status"] == "unavailable"
    # Each run asks once more after the invalid answer, and nothing is cached
    assert len(fake.calls) == 4


def test_invalid_answer_is_retried_once(monkeypatch):
    fake = FakeProvider([answer(content="Hier sind deine Insights!"), answer(content='{"insights": ["gut"]}')])
    monkeypatch.setattr(pipeline, "get_provider", lambda: fake)

    user_id = new_user_id()
    result = asyncio.run(run_widget_pipeline("health_insights", {"user_id": user_id}))

    assert result["status"] == "ok"
    assert result["data"] == {"insights": ["gut"]}
    retry_messages = fake.calls[1]["messages"]
    assert retry_messages[-2] == {"role": "assistant", "content": "Hier sind deine Insights!"}
    assert retry_messages[-1]["content"] == pipeline.RETRY_INSTRUCTION
    assert usage.get_token_usage(user_id) == {"tokens": 10, "requests": 2}


# --- H2 / L5: the OpenAI request itself --------------------------------------

def test_openai_request_carries_tools_and_json_mode():
    sent = {}

    class Completions:
        async def create(self, **kwargs):
            sent.update(kwargs)
            message = SimpleNamespace(content='{"a": 1}', tool_calls=None)
            return SimpleNamespace(
                choices=[SimpleNamespace(message=message)],
                model="gpt-4o-mini",
                usage=SimpleNamespace(total_tokens=12),
            )

    openai_provider = object.__new__(provider_module.OpenAIProvider)
    openai_provider.client = SimpleNamespace(chat=SimpleNamespace(completions=Completions()))
    tools = [{"type": "function", "function": {"name": "geocode"}}]

    reply = asyncio.run(openai_provider.chat([], model="gpt-4o-mini", tools=tools, json_output=True))

    assert sent["tools"] == tools
    assert sent["response_format"] == {"type": "json_object"}
    assert sent["temperature"] <= 0.3
    assert sent["model"] == "gpt-4o-mini"
    assert (reply.content, reply.tokens_used, reply.tool_calls) == ('{"a": 1}', 12, [])


# --- M8 / L4: traces ----------------------------------------------------------

def test_traces_hold_no_user_data_and_have_unique_ids(monkeypatch):
    from app.ai import tracing

    fake = FakeProvider([answer(content='{"insights": []}')])
    monkeypatch.setattr(pipeline, "get_provider", lambda: fake)
    user_id = new_user_id()
    context = {"user_id": user_id, "tracker": {"weight": "92kg"}, "goals": {"note": "92kg"}}
    asyncio.run(run_widget_pipeline("health_insights", context))

    traces = tracing.get_traces(user_id=user_id)
    assert len(traces) == 1 and traces[0]["status"] == "ok"
    assert "92kg" not in json.dumps(traces)
    ids = {tracing.start_trace(1, "x").id for _ in range(50)}
    assert len(ids) == 50


def test_ai_errors_do_not_leak_details(monkeypatch):
    class Broken:
        async def chat(self, *args, **kwargs):
            raise RuntimeError("sk-secret-key leaked in message")

    monkeypatch.setattr(pipeline, "get_provider", lambda: Broken())
    result = asyncio.run(run_widget_pipeline("health_insights", {"user_id": new_user_id()}))
    assert result["status"] == "error"
    assert "sk-secret" not in json.dumps(result)


# --- M1: SSE progress events -----------------------------------------------

def test_async_progress_callbacks_are_awaited(monkeypatch):
    fake = FakeProvider([answer(content='{"insights": []}')])
    monkeypatch.setattr(pipeline, "get_provider", lambda: fake)
    events = []

    async def on_progress(status, data):
        events.append(status)

    asyncio.run(run_widget_pipeline("health_insights", {"user_id": new_user_id()}, on_progress=on_progress))
    assert events == ["loading", "checking_cache", "calling_ai", "processing"]


# --- H4: errors never replace the last valid data ---------------------------

def test_failed_refresh_keeps_last_valid_data():
    user_id, _ = new_user()
    good = {"schemaVersion": 1, "data": {"insights": ["gut"]}, "status": "ok"}
    with SessionLocal() as db:
        assert widget_results.store_result(db, user_id, "health_insights", good, create=True)
        error = {"schemaVersion": 1, "data": {"error": "Timeout"}, "status": "error"}
        assert not widget_results.store_result(db, user_id, "health_insights", error)
        unavailable = {"schemaVersion": 1, "data": {}, "status": "unavailable"}
        assert not widget_results.store_result(db, user_id, "health_insights", unavailable)
        assert widget_results.load_result(db, user_id, "health_insights") == good


def test_is_valid_result():
    assert is_valid_result({"status": "ok", "data": {}})
    assert not is_valid_result({"status": "error", "data": {"error": "x"}})
    assert not is_valid_result({"status": "ok", "data": "text"})
    assert not is_valid_result(None)


# --- C4 / H8: jobs and schedules --------------------------------------------

def test_job_of_another_user_is_not_found():
    _, owner = new_user()
    _, other = new_user()
    job_id = client.post("/api/widgets/jobs/health_insights", headers=owner).json()["job_id"]
    assert client.get(f"/api/widgets/jobs/{job_id}", headers=owner).status_code == 200
    assert client.get(f"/api/widgets/jobs/{job_id}", headers=other).status_code == 404


def test_job_submit_rejects_unknown_widgets():
    _, headers = new_user()
    response = client.post("/api/widgets/jobs/does_not_exist", headers=headers)
    assert response.status_code == 400


def _finish_jobs_of(user_id, completed_at=None):
    from datetime import datetime, timezone

    with SessionLocal() as db:
        db.execute(update(AIJob).where(AIJob.user_id == user_id).values(
            status="completed", completed_at=completed_at or datetime.now(timezone.utc)))
        db.commit()


def test_finished_jobs_are_forgotten_after_an_hour():
    from datetime import datetime, timezone

    user_id, headers = new_user()
    job_id = client.post("/api/widgets/jobs/health_insights", headers=headers).json()["job_id"]
    _finish_jobs_of(user_id, completed_at=datetime(2020, 1, 1, tzinfo=timezone.utc))  # long ago
    client.post("/api/widgets/jobs/health_insights", headers=headers)
    assert jobs.get_job(job_id) is None
    _finish_jobs_of(user_id)


def test_job_submit_is_limited_per_user():
    user_id, headers = new_user()
    try:
        for _ in range(5):
            assert client.post("/api/widgets/jobs/health_insights", headers=headers).status_code == 200
        assert client.post("/api/widgets/jobs/health_insights", headers=headers).status_code == 429
    finally:
        _finish_jobs_of(user_id)


def test_schedule_interval_has_a_minimum():
    _, headers = new_user()
    response = client.post("/api/widgets/weather/schedule", json={"interval_minutes": 1}, headers=headers)
    assert response.status_code == 422


def test_schedules_are_limited_per_user():
    _, headers = new_user()
    widgets = ["protein_tracker", "carbs_tracker", "water_tracker", "steps_tracker", "sleep_tracker",
               "weight_tracker", "mood_tracker", "stress_tracker", "fat_tracker", "fiber_tracker"]
    for widget in widgets:
        response = client.post(f"/api/widgets/{widget}/schedule", json={"interval_minutes": 30}, headers=headers)
        assert response.status_code == 200
    # Changing an existing schedule still works
    assert client.post("/api/widgets/fiber_tracker/schedule", json={"interval_minutes": 60}, headers=headers).status_code == 200
    response = client.post("/api/widgets/sugar_tracker/schedule", json={"interval_minutes": 30}, headers=headers)
    assert response.status_code == 429


# --- M2: notification list --------------------------------------------------

def test_notifications_are_listed():
    user_id, headers = new_user()
    db = SessionLocal()
    try:
        db.add(Notification(user_id=user_id, type="tracker_goal", title="Ziel", message="Geschafft", data={"x": 1}))
        db.commit()
    finally:
        db.close()

    body = client.get("/api/notifications", headers=headers).json()

    assert body["count"] == 1
    item = body["notifications"][0]
    assert item["title"] == "Ziel"
    assert item["data"] == {"x": 1}
    assert item["read"] is False
    assert isinstance(item["id"], int)


# --- L6: push tokens ----------------------------------------------------------

def test_device_token_moves_to_the_account_now_logged_in():
    first_id, first = new_user()
    second_id, second = new_user()
    token = {"token": f"fcm-{uuid.uuid4().hex}", "platform": "android"}

    assert client.post("/api/notifications/device-tokens", json=token, headers=first).status_code == 200
    assert client.post("/api/notifications/device-tokens", json=token, headers=second).status_code == 200

    first_tokens = client.get("/api/notifications/device-tokens", headers=first).json()["tokens"]
    second_tokens = client.get("/api/notifications/device-tokens", headers=second).json()["tokens"]
    assert first_tokens == []
    assert len(second_tokens) == 1


# --- L: configuration -------------------------------------------------------

def test_rate_limit_comes_from_the_environment(monkeypatch):
    import importlib
    from app import config

    monkeypatch.setenv("RATE_LIMIT", "7/minute")
    try:
        assert importlib.reload(config).settings.RATE_LIMIT == "7/minute"
    finally:
        monkeypatch.delenv("RATE_LIMIT")
        importlib.reload(config)
