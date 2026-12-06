"""Test that tracker entries are isolated per user (BOLA fix)."""
import uuid
import pytest
from fastapi.testclient import TestClient
from app.main import app
from app.auth import create_access_token
from app.models import User, SessionLocal

def setup_test_user(db, email):
    user = User(email=email, password_hash="test", name="Test User")
    db.add(user)
    db.commit()
    db.refresh(user)
    return user

@pytest.fixture
def db_session():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

def test_user_b_does_not_see_user_a_data(db_session):
    """Test that user B cannot see user A's tracker entries (BOLA fix)."""
    user_a = setup_test_user(db_session, f"test_a_{uuid.uuid4().hex[:8]}@example.com")
    user_b = setup_test_user(db_session, f"test_b_{uuid.uuid4().hex[:8]}@example.com")

    # Create tokens using user IDs (as the auth system does)
    token_a = create_access_token({"sub": str(user_a.id), "ver": user_a.token_version})
    token_b = create_access_token({"sub": str(user_b.id), "ver": user_b.token_version})

    with TestClient(app) as client:
        # User A adds an entry
        r = client.post(
            "/api/tracker/protein/entries",
            json={"value": 30, "unit": "g"},
            headers={"Authorization": f"Bearer {token_a}"}
        )
        assert r.status_code == 200, f"Failed to add entry: {r.text}"

        # User A should see their entry
        r = client.get(
            "/api/tracker/protein/entries",
            headers={"Authorization": f"Bearer {token_a}"}
        )
        assert r.status_code == 200
        assert len(r.json()["entries"]) == 1, "User A should see their own entry"

        # User B should NOT see user A's entry
        r = client.get(
            "/api/tracker/protein/entries",
            headers={"Authorization": f"Bearer {token_b}"}
        )
        assert r.status_code == 200
        assert r.json()["entries"] == [], "User B should not see user A's entry"

        # User B summary should be empty
        r = client.get(
            "/api/tracker/protein/summary",
            headers={"Authorization": f"Bearer {token_b}"}
        )
        assert r.status_code == 200
        assert r.json()["total"] == 0, "User B's total should be 0"
        assert r.json()["count"] == 0, "User B's count should be 0"