"""Tracker entries are checked before they are stored (R2-H2).

A NaN value used to be stored and then broke every read of the tracker,
because JSON cannot carry it.
"""
import uuid
from datetime import datetime, timedelta, timezone

import pytest
from fastapi.testclient import TestClient

from app import tracker_store
from app.auth import create_access_token
from app.main import app
from app.models import SessionLocal, User
from app.tracker_store import TRACKER_UNITS

client = TestClient(app)


@pytest.fixture
def user():
    with SessionLocal() as db:
        user = User(email=f"v_{uuid.uuid4().hex[:8]}@example.com", password_hash="!", name="V")
        db.add(user)
        db.commit()
        token = create_access_token({"sub": str(user.id), "ver": user.token_version})
        return user.id, {"Authorization": f"Bearer {token}"}


def post_raw(headers, body: str, tracker: str = "protein"):
    return client.post(
        f"/api/tracker/{tracker}/entries",
        content=body,
        headers={**headers, "Content-Type": "application/json"},
    )


@pytest.mark.parametrize("value", ["NaN", "Infinity", "-Infinity"])
def test_non_finite_values_are_rejected(user, value):
    _, headers = user
    assert post_raw(headers, f'{{"value": {value}, "unit": "g"}}').status_code == 422
    # Reading still works
    assert client.get("/api/tracker/protein/entries", headers=headers).status_code == 200
    assert client.get("/api/widgets/protein_tracker/data", headers=headers).status_code == 200


@pytest.mark.parametrize("value", [0, -5, 100_001])
def test_values_must_be_in_range(user, value):
    _, headers = user
    r = client.post("/api/tracker/protein/entries", json={"value": value, "unit": "g"}, headers=headers)
    assert r.status_code == 422


def test_largest_value_is_accepted(user):
    _, headers = user
    r = client.post("/api/tracker/water/entries", json={"value": 100_000, "unit": "ml"}, headers=headers)
    assert r.status_code == 200


@pytest.mark.parametrize("tracker,unit", sorted(TRACKER_UNITS.items()))
def test_each_tracker_takes_only_its_unit(user, tracker, unit):
    _, headers = user
    wrong = "l" if unit != "l" else "g"
    r = client.post(f"/api/tracker/{tracker}/entries", json={"value": 1, "unit": wrong}, headers=headers)
    assert r.status_code == 422
    r = client.post(f"/api/tracker/{tracker}/entries", json={"value": 1, "unit": unit}, headers=headers)
    assert r.status_code == 200


def test_missing_unit_means_the_trackers_unit(user):
    _, headers = user
    assert client.post("/api/tracker/water/entries", json={"value": 250}, headers=headers).status_code == 200
    entries = client.get("/api/tracker/water/entries", headers=headers).json()["entries"]
    assert [(e["value"], e["unit"]) for e in entries] == [(250, "ml")]


@pytest.mark.parametrize("field,length", [("note", 501), ("meal_name", 201), ("unit", 11)])
def test_text_fields_have_limits(user, field, length):
    _, headers = user
    body = {"value": 1, "unit": "g", field: "x" * length}
    r = client.post("/api/tracker/protein/entries", json=body, headers=headers)
    assert r.status_code == 422


def test_timestamps_far_in_the_future_are_rejected(user):
    _, headers = user
    now = datetime.now(timezone.utc)
    later = (now + timedelta(days=2)).isoformat()
    soon = (now + timedelta(hours=3)).isoformat()  # a clock that is a bit ahead
    r = client.post("/api/tracker/protein/entries", json={"value": 1, "timestamp": later}, headers=headers)
    assert r.status_code == 422
    r = client.post("/api/tracker/protein/entries", json={"value": 1, "timestamp": soon}, headers=headers)
    assert r.status_code == 200


def test_a_stored_nan_no_longer_breaks_reading(user):
    """Entries stored before the check are skipped instead of failing every read."""
    user_id, headers = user
    with SessionLocal() as db:
        tracker_store.add_entry(db, user_id, "protein", float("nan"), "g")
        tracker_store.add_entry(db, user_id, "protein", 30, "g")
        db.commit()
    r = client.get("/api/tracker/protein/entries", headers=headers)
    assert r.status_code == 200
    assert [e["value"] for e in r.json()["entries"]] == [30]
    r = client.get("/api/widgets/protein_tracker/data", headers=headers)
    assert r.status_code == 200
    assert [e["value"] for e in r.json()["data"]["entries"]] == [30]
    assert client.get("/api/tracker/protein/summary", headers=headers).json() == {"total": 30, "count": 1}
