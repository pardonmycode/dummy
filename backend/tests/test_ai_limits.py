"""AI can be turned off, and all users together have a daily budget (R2-M8)."""
import asyncio
import importlib
import uuid

import pytest
from sqlalchemy import func, select

from app import config
from app.ai import pipeline, usage
from app.ai.provider import AIResponse
from app.models import AIUsage, SessionLocal, User


class Counting:
    def __init__(self):
        self.calls = 0

    async def chat(self, messages, model=None, tools=None, json_output=False):
        self.calls += 1
        return AIResponse(content='{"insights": ["gut"]}', model="fake", tokens_used=5, sources=[], tool_calls=[])


def new_user() -> int:
    with SessionLocal() as db:
        user = User(email=f"{uuid.uuid4().hex}@example.com", password_hash="x", name="Test")
        db.add(user)
        db.commit()
        return user.id


def run(user_id: int) -> dict:
    return asyncio.run(pipeline.run_widget_pipeline("health_insights", {"user_id": user_id}, force_refresh=True))


@pytest.fixture
def model(monkeypatch):
    provider = Counting()
    monkeypatch.setattr(pipeline, "get_provider", lambda: provider)
    return provider


def test_ai_enabled_false_stops_all_ai_calls(monkeypatch, model):
    monkeypatch.setattr(pipeline.settings, "AI_ENABLED", False)
    result = run(new_user())
    assert result["status"] == "error"
    assert "inaktiv" in result["data"]["error"]
    assert model.calls == 0


def test_the_global_budget_stops_ai_calls_for_everyone(monkeypatch, model):
    first, second = new_user(), new_user()
    # Other tests used tokens today too: the budget leaves room for 10 more
    with SessionLocal() as db:
        total = db.scalar(select(func.coalesce(func.sum(AIUsage.tokens), 0)).where(AIUsage.day == usage._today()))
    monkeypatch.setattr(usage.settings, "AI_GLOBAL_DAILY_TOKEN_BUDGET", total + 10)

    assert run(first)["status"] == "ok"  # 5 tokens, still under the budget
    usage.add_usage(first, 5)  # now exactly at the budget
    result = run(second)
    assert result["status"] == "error"
    assert "ausgelastet" in result["data"]["error"]
    assert model.calls == 1


def test_a_global_budget_of_0_means_no_limit(monkeypatch, model):
    monkeypatch.setattr(usage.settings, "AI_GLOBAL_DAILY_TOKEN_BUDGET", 0)
    assert usage.global_budget_exceeded() is None
    assert run(new_user())["status"] == "ok"


@pytest.mark.parametrize("value, enabled", [
    ("", True), ("true", True), ("1", True), ("false", False), ("0", False), (" OFF ", False), ("no", False),
])
def test_ai_enabled_setting(monkeypatch, value, enabled):
    if value:
        monkeypatch.setenv("AI_ENABLED", value)
    else:
        monkeypatch.delenv("AI_ENABLED", raising=False)
    try:
        assert importlib.reload(config).settings.AI_ENABLED is enabled
    finally:
        monkeypatch.delenv("AI_ENABLED", raising=False)
        importlib.reload(config)
