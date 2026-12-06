"""Per-widget sync between devices (E, M3)."""
import uuid
from datetime import datetime, timedelta, timezone

import pytest
from fastapi.testclient import TestClient

from app import sync_merge
from app.api import dashboard as dashboard_api
from app.auth import create_access_token
from app.main import app
from app.models import Dashboard, SessionLocal, User
from app.sync_merge import merge

client = TestClient(app)
# The endpoint uses the real clock, so the tests do too
NOW = datetime.now(timezone.utc).replace(microsecond=0)


def at(minutes: int) -> str:
    """A timestamp relative to NOW, as the app sends it."""
    return (NOW + timedelta(minutes=minutes)).isoformat(timespec="milliseconds").replace("+00:00", "Z")


def widget(widget_id, minutes=None, **extra):
    entry = {"id": widget_id, "widgetType": "weather", **extra}
    if minutes is not None:
        entry["updatedAt"] = at(minutes)
    return entry


def tombstone(widget_id, minutes):
    return {"id": widget_id, "deleted": True, "updatedAt": at(minutes)}


def ids(layout):
    return [w["id"] for w in layout["widgets"] if not w.get("deleted")]


def deleted(layout):
    return [w["id"] for w in layout["widgets"] if w.get("deleted")]


# --- The merge itself --------------------------------------------------------------------

def test_phone_deletes_one_tablet_changes_another_both_stay():
    server = {"widgets": [widget("a", -60), widget("b", -60), widget("c", -60)]}
    phone = {"widgets": [widget("a", -60), widget("c", -60), tombstone("b", -5)]}
    after_phone = merge(server, phone, NOW)
    tablet = {"widgets": [widget("a", -60), widget("b", -60), widget("c", -2, size="large")]}

    result = merge(after_phone, tablet, NOW)

    assert ids(result) == ["a", "c"]
    assert deleted(result) == ["b"]
    assert next(w for w in result["widgets"] if w["id"] == "c")["size"] == "large"


def test_the_newer_change_of_the_same_widget_wins():
    server = {"widgets": [widget("a", -1, config={"location": "Köln"})]}
    older = {"widgets": [widget("a", -10, config={"location": "Bonn"})]}
    newer = {"widgets": [widget("a", 0, config={"location": "Bonn"})]}
    assert merge(server, older, NOW)["widgets"][0]["config"] == {"location": "Köln"}
    assert merge(server, newer, NOW)["widgets"][0]["config"] == {"location": "Bonn"}


def test_a_widget_restored_by_undo_survives_its_tombstone():
    """Undo stamps the widget again, so it is newer than its deletion."""
    server = {"widgets": [tombstone("a", -5)]}
    restored = {"widgets": [widget("a", -1)]}
    assert ids(merge(server, restored, NOW)) == ["a"]
    # Without a new stamp the deletion wins
    assert ids(merge(server, {"widgets": [widget("a", -10)]}, NOW)) == []


def test_on_a_tie_the_tombstone_wins():
    assert ids(merge({"widgets": [widget("a", 0)]}, {"widgets": [tombstone("a", 0)]}, NOW)) == []
    assert ids(merge({"widgets": [tombstone("a", 0)]}, {"widgets": [widget("a", 0)]}, NOW)) == []


def test_order_comes_from_the_device_that_sorted_last():
    server = {"widgets": [widget(i, -60) for i in "abc"], "orderUpdatedAt": at(-30)}
    resorted = {"widgets": [widget(i, -60) for i in "cab"], "orderUpdatedAt": at(-1)}
    stale = {"widgets": [widget(i, -60) for i in "bca"], "orderUpdatedAt": at(-45)}
    assert ids(merge(server, resorted, NOW)) == ["c", "a", "b"]
    assert ids(merge(server, stale, NOW)) == ["a", "b", "c"]
    assert merge(server, stale, NOW)["orderUpdatedAt"] == at(-30)


def test_without_a_newer_sort_the_stored_order_stays():
    server = {"widgets": [widget(i, -60) for i in "abc"]}
    device = {"widgets": [widget("c", -60), widget("a", -60), widget("d", -1)]}
    assert ids(merge(server, device, NOW)) == ["a", "b", "c", "d"]


def test_widgets_unknown_to_the_order_winner_are_appended():
    server = {"widgets": [widget("a", -60), widget("b", -60), widget("new", -3)], "orderUpdatedAt": at(-50)}
    device = {"widgets": [widget("b", -60), widget("a", -60), widget("mine", -2)], "orderUpdatedAt": at(-1)}
    assert ids(merge(server, device, NOW)) == ["b", "a", "mine", "new"]


def test_old_clients_without_timestamps_add_but_never_overwrite():
    server = {"widgets": [widget("a", -5, size="large")]}
    old_client = {"widgets": [widget("a", size="small"), widget("b")]}
    result = merge(server, old_client, NOW)
    assert ids(result) == ["a", "b"]
    assert result["widgets"][0]["size"] == "large"
    # An old client that lost a widget does not delete it on the server
    assert ids(merge(server, {"widgets": []}, NOW)) == ["a"]
    # And it gets back what it sent, without invented timestamps
    assert merge(None, old_client, NOW)["widgets"] == old_client["widgets"]


def test_tombstones_expire_after_90_days():
    old = (NOW - timedelta(days=sync_merge.TOMBSTONE_DAYS + 1)).isoformat()
    fresh = (NOW - timedelta(days=1)).isoformat()
    server = {"widgets": [{"id": "x", "deleted": True, "updatedAt": old},
                          {"id": "y", "deleted": True, "updatedAt": fresh}]}
    assert deleted(merge(server, {"widgets": []}, NOW)) == ["y"]


def test_a_clock_far_in_the_future_does_not_win_forever():
    server = {"widgets": [widget("a", 0, size="large")]}
    future = {"widgets": [{**widget("a", size="small"), "updatedAt": "2099-01-01T00:00:00Z"}]}
    first = merge(server, future, NOW)
    assert first["widgets"][0]["updatedAt"] == at(0)  # clamped to now
    later = merge(first, {"widgets": [widget("a", 1, size="medium")]}, NOW + timedelta(minutes=1))
    assert later["widgets"][0]["size"] == "medium"


def test_invalid_entries_are_ignored():
    garbage = {"widgets": ["x", {"id": ""}, {"id": "n"}, {"id": "a" * 101, "widgetType": "w"},
                           {"id": "ok", "widgetType": "weather", "updatedAt": "kaputt"}, {"id": "ok", "widgetType": "dup"}]}
    result = merge(None, garbage, NOW)
    assert result["widgets"] == [{"id": "ok", "widgetType": "weather"}]


# --- The endpoint ------------------------------------------------------------------------

@pytest.fixture
def headers():
    with SessionLocal() as db:
        user = User(email=f"{uuid.uuid4().hex}@example.com", password_hash="x", name="Sync")
        db.add(user)
        db.commit()
        return {"Authorization": f"Bearer {create_access_token({'sub': str(user.id), 'ver': user.token_version})}"}


def sync(headers, *dashboards):
    response = client.post("/api/dashboard/sync", json={"dashboards": list(dashboards)}, headers=headers)
    assert response.status_code == 200, response.text
    return response.json()["dashboards"]


def test_two_devices_keep_each_others_changes(headers):
    sync(headers, {"sync_key": "default", "widgets": [widget(i, -60) for i in "abc"]})
    sync(headers, {"sync_key": "default", "widgets": [widget("a", -60), widget("c", -60), tombstone("b", -5)]})
    merged = sync(headers, {"sync_key": "default",
                            "widgets": [widget("a", -60), widget("b", -60), widget("c", -2, size="large")]})[0]
    assert ids(merged) == ["a", "c"]
    assert deleted(merged) == ["b"]
    assert merged["widgets"][1]["size"] == "large"

    # Older apps read the result without tombstones
    stored = client.get("/api/dashboard/sync", headers=headers).json()["dashboards"]
    assert [w["id"] for w in stored[0]["widgets"]] == ["a", "c"]
    assert stored[0]["sync_key"] == "default"


def test_only_the_given_dashboards_are_touched(headers):
    sync(headers, {"sync_key": "home", "widgets": [widget("a", 0)]},
         {"sync_key": "work", "widgets": [widget("b", 0)]})
    sync(headers, {"sync_key": "home", "widgets": [widget("c", 1)]})
    stored = {d["sync_key"]: d for d in client.get("/api/dashboard/sync", headers=headers).json()["dashboards"]}
    assert [w["id"] for w in stored["work"]["widgets"]] == ["b"]
    assert [w["id"] for w in stored["home"]["widgets"]] == ["a", "c"]


def test_older_apps_sync_into_the_default_dashboard(headers):
    sync(headers, {"id": "default", "name": "Mein Dashboard", "widgets": [widget("a")]})
    sync(headers, {"name": "Ohne Schlüssel", "widgets": [widget("b")]})
    stored = client.get("/api/dashboard/sync", headers=headers).json()["dashboards"]
    assert len(stored) == 1
    assert [w["id"] for w in stored[0]["widgets"]] == ["a", "b"]


def test_dashboards_from_before_sync_keys_are_taken_over(headers):
    user_id = int(client.get("/api/auth/me", headers=headers).json()["id"])
    with SessionLocal() as db:
        db.add(Dashboard(user_id=user_id, name="Alt", layout={"widgets": [widget("legacy")]}))
        db.commit()
    merged = sync(headers, {"sync_key": "default", "widgets": [widget("new", 0)]})[0]
    assert ids(merged) == ["legacy", "new"]
    assert len(client.get("/api/dashboard/sync", headers=headers).json()["dashboards"]) == 1


def test_bad_requests_are_rejected(headers):
    def post(body):
        return client.post("/api/dashboard/sync", json=body, headers=headers).status_code

    assert post({"dashboards": [{"sync_key": "a"}, {"sync_key": "a"}]}) == 422
    assert post({"dashboards": [{"sync_key": "a", "widgets": [widget("x")] * 501}]}) == 422
    assert post({"dashboards": [{"sync_key": ""}]}) == 422
    assert post({"dashboards": [{"sync_key": str(i)} for i in range(21)]}) == 422


def test_a_parallel_sync_is_not_lost(headers, monkeypatch):
    """Optimistic locking: if another sync writes between read and write, merge again."""
    user_id = int(client.get("/api/auth/me", headers=headers).json()["id"])
    sync(headers, {"sync_key": "default", "widgets": [widget("a", 0)]})
    original_merge = sync_merge.merge
    calls = []

    def merge_with_interference(server, client_layout, now=None):
        calls.append(1)
        result = original_merge(server, client_layout, now)
        if len(calls) == 1:
            # Another device syncs between our read and our write
            with SessionLocal() as db:
                row = db.query(Dashboard).filter(Dashboard.user_id == user_id,
                                                 Dashboard.sync_key == "default").one()
                row.layout = original_merge(row.layout, {"widgets": [widget("other", 1)]})
                row.version += 1
                db.commit()
        return result

    monkeypatch.setattr(dashboard_api.sync_merge, "merge", merge_with_interference)
    merged = sync(headers, {"sync_key": "default", "widgets": [widget("a", 0), widget("mine", 2)]})[0]

    assert len(calls) == 2  # merged again after the conflict
    assert set(ids(merged)) == {"a", "other", "mine"}


def test_defaults_of_a_new_device_do_not_join_an_existing_dashboard():
    existing = {"widgets": [widget("a", -60)]}
    new_device = {"widgets": [widget("d1", provisional=True), widget("d2", provisional=True)]}
    assert ids(merge(existing, new_device, NOW)) == ["a"]


def test_the_first_device_uploads_its_defaults_with_its_changes():
    first = {"widgets": [widget("d1", provisional=True), widget("d2", -1, size="large")]}
    result = merge(None, first, NOW)
    assert ids(result) == ["d1", "d2"]
    assert all("provisional" not in w for w in result["widgets"])
