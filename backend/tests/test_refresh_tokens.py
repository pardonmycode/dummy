"""Login with refresh tokens: rotation, reuse detection, logout (D, L3)."""
import uuid
from datetime import timedelta

from fastapi.testclient import TestClient
from sqlalchemy import update

from app import refresh_tokens
from app.auth import create_access_token, get_password_hash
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
        assert db.get(User, user_id).token_version == 1
    assert me(create_access_token({"sub": str(user_id), "ver": 1})).status_code == 200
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
