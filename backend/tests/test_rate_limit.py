"""H7: the general rate limit counts per user when logged in, otherwise per
IP address. The login limit stays per IP address (see test_review_fixes)."""
from datetime import timedelta

import jwt
from fastapi import FastAPI
from fastapi.testclient import TestClient
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded
from slowapi.middleware import SlowAPIMiddleware

from app import main
from app.auth import create_access_token, rate_limit_key


def _bearer(user_id, **kwargs):
    token = create_access_token({"sub": str(user_id)}, **kwargs)
    return {"Authorization": f"Bearer {token}"}


def _client(limit="2/minute"):
    """A small app with its own limiter, so no counts are shared with
    other tests. TestClient sends every request from the same address."""
    app = FastAPI()
    app.state.limiter = Limiter(key_func=rate_limit_key, default_limits=[limit])
    app.add_middleware(SlowAPIMiddleware)
    app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

    @app.get("/ping")
    def ping():
        return {"ok": True}

    return TestClient(app)


def test_the_app_limits_logged_in_requests_per_user():
    assert main.limiter._key_func is rate_limit_key


def test_users_behind_one_address_have_their_own_limit():
    client = _client()
    alice, bob = _bearer(1), _bearer(2)

    assert [client.get("/ping", headers=alice).status_code for _ in range(3)] == [200, 200, 429]
    assert client.get("/ping", headers=bob).status_code == 200
    # Requests without a login from the same address have their own limit
    assert client.get("/ping").status_code == 200


def test_invalid_tokens_count_per_address():
    client = _client()
    expired = _bearer(1, expires_delta=timedelta(seconds=-1))
    forged = {"Authorization": "Bearer " + jwt.encode({"sub": "1"}, "not-our-secret", algorithm="HS256")}
    garbage = {"Authorization": "Bearer garbage"}

    statuses = [client.get("/ping", headers=headers).status_code for headers in (expired, forged, garbage)]

    assert statuses == [200, 200, 429]
    # The real user 1 still has their own limit
    assert client.get("/ping", headers=_bearer(1)).status_code == 200
