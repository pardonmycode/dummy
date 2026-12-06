"""Login with refresh tokens: rotation, reuse detection, logout (D, L3)."""
import uuid
from datetime import timedelta

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import update

from app import refresh_tokens
from app.auth import create_access_token, decode_token, get_password_hash
from app.main import app
from app.models import RefreshToken, SessionLocal, User, utcnow
from app.scheduler import maintenance

client = TestClient(app)
PASSWORD = "richtig-langes-passwort"


def login():
    email = f"{uuid.uuid4().hex}@example.com"
    with SessionLocal() as db:
        db.add(User(email=email, password_hash=get_password_hash(PASSWORD), name="Test"))
        db.commit()
    response = client.post("/api/auth/login", json={"email": email, "password": PASSWORD})
    assert response.status_code == 200
    return response.json()


def me(access_token):
    return client.get("/api/auth/me", headers={"Authorization": f"Bearer {access_token}"})


def refresh(token):
    return client.post("/api/auth/refresh", json={"refresh_token": token})


def test_login_returns_both_tokens_and_stores_only_the_hash():
    tokens = login()
    assert tokens["token_type"] == "bearer"
    assert tokens["expires_in"] == 30 * 60
    assert me(tokens["access_token"]).status_code == 200
    with SessionLocal() as db:
        rows = db.query(RefreshToken).filter(RefreshToken.token_hash == refresh_tokens._hash(tokens["refresh_token"])).all()
        assert len(rows) == 1
        assert db.query(RefreshToken).filter(RefreshToken.token_hash == tokens["refresh_token"]).count() == 0


def test_refresh_replaces_the_token():
    first = login()
    second = refresh(first["refresh_token"])
    assert second.status_code == 200
    body = second.json()
    assert body["refresh_token"] != first["refresh_token"]
    assert me(body["access_token"]).status_code == 200
    # The new token works once as well
    assert refresh(body["refresh_token"]).status_code == 200


def test_reusing_a_replaced_token_revokes_the_whole_family():
    first = login()
    stolen = first["refresh_token"]
    newer = refresh(stolen).json()["refresh_token"]  # the real app refreshes
    assert refresh(stolen).status_code == 401  # the thief tries the old one
    assert refresh(newer).status_code == 401  # and now the real app is out too


def test_other_logins_survive_a_revoked_family():
    phone, tablet = login(), login()
    refresh(phone["refresh_token"])
    refresh(phone["refresh_token"])  # reuse on the phone
    assert refresh(tablet["refresh_token"]).status_code == 200


def test_unknown_expired_and_garbage_tokens_are_rejected():
    assert refresh("gibt-es-nicht").status_code == 401
    assert refresh("").status_code == 422
    tokens = login()
    with SessionLocal() as db:
        db.execute(update(RefreshToken)
                   .where(RefreshToken.token_hash == refresh_tokens._hash(tokens["refresh_token"]))
                   .values(expires_at=utcnow() - timedelta(seconds=1)))
        db.commit()
    assert refresh(tokens["refresh_token"]).status_code == 401


def test_logout_ends_only_this_session():
    tokens, other = login(), login()
    assert client.post("/api/auth/logout", json={"refresh_token": tokens["refresh_token"]}).status_code == 200
    assert refresh(tokens["refresh_token"]).status_code == 401
    assert refresh(other["refresh_token"]).status_code == 200
    # Logging out twice or with an unknown token is not an error
    assert client.post("/api/auth/logout", json={"refresh_token": "unbekannt"}).status_code == 200


def test_logout_everywhere_invalidates_access_and_refresh_tokens():
    tokens = login()
    second_device = refresh(tokens["refresh_token"]).json()
    with SessionLocal() as db:
        user_id = int(db.query(RefreshToken).filter(
            RefreshToken.token_hash == refresh_tokens._hash(second_device["refresh_token"])).one().user_id)
        # A second login of the same user
        other_refresh = refresh_tokens.issue(db, user_id)
        db.commit()

    response = client.post("/api/auth/logout-all", headers={"Authorization": f"Bearer {second_device['access_token']}"})
    assert response.status_code == 200

    assert me(second_device["access_token"]).status_code == 401
    assert me(tokens["access_token"]).status_code == 401
    assert refresh(second_device["refresh_token"]).status_code == 401
    assert refresh(other_refresh).status_code == 401
    # Tokens with the new version work; old ones and those without "ver" do not
    with SessionLocal() as db:
        version = db.get(User, user_id).token_version
    assert version == decode_token(tokens["access_token"])["ver"] + 1
    assert me(create_access_token({"sub": str(user_id), "ver": version})).status_code == 200
    assert me(create_access_token({"sub": str(user_id)})).status_code == 401  # no "ver" counts as 0


def test_two_refreshes_with_the_same_token_let_only_one_through():
    """The conditional update stops a race: the loser counts as reuse."""
    tokens = login()
    with SessionLocal() as db:
        refresh_tokens.rotate(db, tokens["refresh_token"])
        try:
            refresh_tokens.rotate(db, tokens["refresh_token"])
            raise AssertionError("second rotate must fail")
        except refresh_tokens.RefreshError as e:
            assert str(e) == "reused"


def test_maintenance_deletes_long_expired_tokens():
    tokens = login()
    token_hash = refresh_tokens._hash(tokens["refresh_token"])
    with SessionLocal() as db:
        db.execute(update(RefreshToken).where(RefreshToken.token_hash == token_hash)
                   .values(expires_at=utcnow() - timedelta(days=refresh_tokens.KEEP_EXPIRED_DAYS + 1)))
        db.commit()
    maintenance()
    with SessionLocal() as db:
        assert db.query(RefreshToken).filter(RefreshToken.token_hash == token_hash).count() == 0


def test_oauth_token_endpoint_returns_a_refresh_token_too():
    email = f"{uuid.uuid4().hex}@example.com"
    with SessionLocal() as db:
        db.add(User(email=email, password_hash=get_password_hash(PASSWORD), name="Test"))
        db.commit()
    body = client.post("/api/auth/token", data={"username": email, "password": PASSWORD}).json()
    assert body["refresh_token"] and body["access_token"]
    assert refresh(body["refresh_token"]).status_code == 200


def test_token_of_a_deleted_account_does_not_open_a_new_one():
    """SQLite gives the next signup the ID of a deleted account (R2-H4).
    The old access token must not work for the new account."""
    old = login()
    old_id = decode_token(old["access_token"])["sub"]
    password = {"password": PASSWORD}
    response = client.request("DELETE", "/api/auth/me", json=password,
                              headers={"Authorization": f"Bearer {old['access_token']}"})
    assert response.status_code == 200

    new = login()
    if decode_token(new["access_token"])["sub"] == old_id:
        # The case the fix is for: same ID, but a different token version
        assert decode_token(new["access_token"])["ver"] != decode_token(old["access_token"])["ver"]
    assert me(old["access_token"]).status_code == 401
    assert me(new["access_token"]).status_code == 200


def test_new_users_start_with_different_token_versions():
    versions = {decode_token(login()["access_token"])["ver"] for _ in range(5)}
    assert len(versions) == 5


def test_production_refuses_sqlite(monkeypatch):
    import importlib
    import os

    from app import config

    database_url = os.environ["DATABASE_URL"]
    monkeypatch.setenv("ENVIRONMENT", "production")
    monkeypatch.setenv("SECRET_KEY", "x" * 40)
    monkeypatch.setenv("DATABASE_URL", "sqlite:///widgetly.db")
    try:
        with pytest.raises(RuntimeError, match="Postgres"):
            importlib.reload(config)
    finally:
        monkeypatch.setenv("ENVIRONMENT", "")
        monkeypatch.setenv("DATABASE_URL", database_url)
        importlib.reload(config)
