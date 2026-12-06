"""Envelope encryption of personal data (C)."""
import os
import uuid

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import text

from app import crypto, tracker_store
from app.auth import create_access_token
from app.crypto import DataUnreadable, EnvMasterKeys
from app.main import app
from app.models import SessionLocal, TrackerEntry, User, UserKey

client = TestClient(app)


def new_user():
    with SessionLocal() as db:
        user = User(email=f"{uuid.uuid4().hex}@example.com", password_hash="x", name="Test")
        db.add(user)
        db.commit()
        return user.id, {"Authorization": f"Bearer {create_access_token({'sub': str(user.id), 'ver': user.token_version})}"}


@pytest.fixture
def restore_master_keys():
    original = crypto.master_keys()
    yield
    crypto.set_master_keys(original)


def test_new_users_get_a_data_key():
    user_id, _ = new_user()
    with SessionLocal() as db:
        key = db.get(UserKey, user_id)
    assert key is not None
    assert key.master_key_id == "test"


def test_tracker_entries_are_stored_encrypted():
    user_id, headers = new_user()
    entry = {"value": 42, "unit": "g", "note": "Geheimer Quark", "meal_name": "Frühstück"}
    assert client.post("/api/tracker/protein/entries", json=entry, headers=headers).status_code == 200

    with SessionLocal() as db:
        raw = db.execute(text("SELECT payload FROM tracker_entries WHERE user_id = :u"), {"u": user_id}).scalar()
        stored = crypto.decrypt_for(db, user_id, raw)
    # A Fernet token (version byte 0x80) that only the user's key opens.
    # Not `"42" not in raw`: random base64 contains "42" in about one run of 20.
    assert raw.startswith("gAAAAA") and "Geheimer" not in raw
    assert stored == {"value": 42, "unit": "g", "note": "Geheimer Quark", "meal_name": "Frühstück"}

    entries = client.get("/api/tracker/protein/entries", headers=headers).json()["entries"]
    assert [(e["value"], e["note"], e["meal_name"]) for e in entries] == [(42, "Geheimer Quark", "Frühstück")]
    assert client.get("/api/tracker/protein/summary", headers=headers).json() == {"total": 42, "count": 1}


def test_users_have_different_data_keys():
    first, _ = new_user()
    second, _ = new_user()
    with SessionLocal() as db:
        token = crypto.encrypt_for(db, first, {"secret": 1})
        with pytest.raises(DataUnreadable):
            crypto.decrypt_for(db, second, token)


def test_deleting_the_user_key_makes_old_copies_unreadable():
    """Crypto-shredding: a backup copy of the row stays unreadable."""
    user_id, _ = new_user()
    with SessionLocal() as db:
        entry = tracker_store.add_entry(db, user_id, "water", 500, "ml", note="Backup-Test")
        db.commit()
        backup_copy = entry.payload
        crypto.delete_user_key(db, user_id)
        db.commit()
        with pytest.raises(DataUnreadable):
            crypto.decrypt_for(db, user_id, backup_copy)


def test_rotation_rewraps_data_keys_with_the_new_master_key(restore_master_keys):
    user_id, _ = new_user()
    with SessionLocal() as db:
        token = crypto.encrypt_for(db, user_id, {"value": 7})
    old_key = os.environ["ENCRYPTION_KEYS"].partition(":")[2]
    new_key = crypto.new_master_key()
    try:
        # New key first, old key still known: rotate
        crypto.set_master_keys(EnvMasterKeys.parse(f"2026-12:{new_key},test:{old_key}"))
        with SessionLocal() as db:
            assert crypto.rotate(db) >= 1
            db.commit()
            assert db.get(UserKey, user_id).master_key_id == "2026-12"
        # Only the new key is left: the data is still readable
        crypto.set_master_keys(EnvMasterKeys.parse(f"2026-12:{new_key}"))
        with SessionLocal() as db:
            assert crypto.decrypt_for(db, user_id, token) == {"value": 7}
    finally:
        # Rotate back, so the other tests keep using the test key
        crypto.set_master_keys(EnvMasterKeys.parse(f"test:{old_key},2026-12:{new_key}"))
        with SessionLocal() as db:
            crypto.rotate(db)
            db.commit()


def test_users_from_before_encryption_get_a_key_on_first_use():
    user_id, _ = new_user()
    with SessionLocal() as db:
        db.query(UserKey).filter_by(user_id=user_id).delete()
        db.commit()
        tracker_store.add_entry(db, user_id, "water", 250, "ml")
        db.commit()
        assert db.get(UserKey, user_id) is not None
        entry = db.query(TrackerEntry).filter_by(user_id=user_id).one()
        assert tracker_store.entry_dict(db, entry)["value"] == 250


@pytest.mark.parametrize("spec, message", [
    ("nokey", "<id>:<fernet key>"),
    ("a:not-a-key", "not a valid Fernet key"),
    (f"a:{crypto.new_master_key()},a:{crypto.new_master_key()}", "twice"),
    (" , ", "empty"),
])
def test_bad_master_key_settings_are_rejected(spec, message):
    with pytest.raises(ValueError, match=message):
        EnvMasterKeys.parse(spec)


def test_production_needs_master_keys(monkeypatch):
    monkeypatch.delenv("ENCRYPTION_KEYS", raising=False)
    monkeypatch.delenv("ENCRYPTION_KEY", raising=False)
    monkeypatch.setenv("ENVIRONMENT", "production")
    with pytest.raises(RuntimeError, match="ENCRYPTION_KEYS"):
        crypto._load_master_keys()


def test_new_key_command_prints_an_entry(capsys):
    assert crypto._main(["new-key", "2027-01"]) == 0
    key_id, _, key = capsys.readouterr().out.strip().partition(":")
    assert key_id == "2027-01"
    EnvMasterKeys.parse(f"{key_id}:{key}")
    assert crypto._main(["new-key", "bad:id"]) == 2


def test_deleting_the_account_removes_all_data_and_the_key():
    from app.account import _USER_TABLES
    from app.models import Base

    password = "richtig-langes-passwort"
    email = f"{uuid.uuid4().hex}@example.com"
    assert client.post("/api/auth/register", json={"email": email, "password": password, "name": "Weg"}).status_code == 200
    token = client.post("/api/auth/login", json={"email": email, "password": password}).json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}
    client.post("/api/tracker/water/entries", json={"value": 300, "unit": "ml", "note": "Backup"}, headers=headers)
    client.post("/api/widgets/weather/schedule", json={"interval_minutes": 60}, headers=headers)
    with SessionLocal() as db:
        user_id = db.query(User).filter_by(email=email).one().id
        backup_copy = db.query(TrackerEntry).filter_by(user_id=user_id).one().payload

    assert client.request("DELETE", "/api/auth/me", json={"password": "falsch"}, headers=headers).status_code == 403
    assert client.request("DELETE", "/api/auth/me", json={"password": password}, headers=headers).status_code == 200

    # Every table with a user_id column is covered
    with_user = {t.name for t in Base.metadata.sorted_tables if "user_id" in t.c} - {"user_keys"}
    assert with_user == {model.__tablename__ for model in _USER_TABLES}
    with SessionLocal() as db:
        for table in with_user:
            count = db.execute(text(f"SELECT count(*) FROM {table} WHERE user_id = :u"), {"u": user_id}).scalar()
            assert count == 0, table
        assert db.get(User, user_id) is None
        with pytest.raises(DataUnreadable):
            crypto.decrypt_for(db, user_id, backup_copy)
    assert client.post("/api/auth/login", json={"email": email, "password": password}).status_code == 401
