"""App and backend agree on the data of AI widgets (R2-H1).

contracts/widget_data/<widget>.json is an answer as the backend sends it.
This test checks the example against the backend; test/contracts_test.dart
checks that the app shows it. The party widget once read other field
names than the backend sends and stayed empty with real data.
"""
import asyncio
import json
import uuid
from pathlib import Path

import pytest

from app.ai import evals, grounding, pipeline
from app.ai.validation import WIDGET_SCHEMAS, validate_widget_data
from app.models import SessionLocal, User

CONTRACTS = Path(__file__).resolve().parents[2] / "contracts" / "widget_data"


def example(name: str) -> dict:
    return json.loads((CONTRACTS / f"{name}.json").read_text(encoding="utf-8"))


@pytest.fixture
def user_id():
    with SessionLocal() as db:
        user = User(email=f"{uuid.uuid4().hex}@example.com", password_hash="!", name="C")
        db.add(user)
        db.commit()
        return user.id


def test_party_example_is_a_valid_answer():
    answer = example("parties")
    assert answer["status"] == "ok"
    assert validate_widget_data("party_recommendations", answer["data"]) == {"valid": True, "errors": []}
    assert grounding.check_sources(WIDGET_SCHEMAS["party_recommendations"], answer["data"]) == []
    # The tile shows the sources of the envelope
    assert answer["sources"] and all(source.get("name") for source in answer["sources"])


def test_party_example_has_the_fields_the_backend_sends(monkeypatch, user_id):
    model = evals.ScriptedModel("grounded")
    monkeypatch.setattr(pipeline, "get_provider", lambda: model)
    result = asyncio.run(pipeline.run_widget_pipeline(
        "parties", {"user_id": user_id}, location="Hamburg", force_refresh=True))
    assert result["status"] == "ok"

    answer = example("parties")
    assert set(result) == set(answer)
    assert set(result["data"]) == set(answer["data"])
    sent = {key for event in result["data"]["events"] for key in event}
    documented = {key for event in answer["data"]["events"] for key in event}
    assert sent == documented
    assert result["sources"] == answer["sources"]
