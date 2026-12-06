"""Shared pytest setup for the backend.

The tests must not depend on a pre-existing ``widgetly.db``. Before any app
module is imported, point ``DATABASE_URL`` at a throwaway SQLite file (or at
``TEST_DATABASE_URL``, for example a Postgres test database) and build the
schema with the Alembic migrations, like the app does on startup.
"""
import os
import shutil
import tempfile

import pytest
from cryptography.fernet import Fernet

_TEST_DB_DIR = tempfile.mkdtemp(prefix="widgetly-test-")
_EXTERNAL_DB = os.environ.get("TEST_DATABASE_URL", "").strip()
os.environ["DATABASE_URL"] = _EXTERNAL_DB or f"sqlite:///{_TEST_DB_DIR}/test.db"
os.environ.setdefault("SECRET_KEY", "test-secret-key-not-for-production")
os.environ["ENCRYPTION_KEYS"] = "test:" + Fernet.generate_key().decode()
os.environ.pop("ENCRYPTION_KEY", None)
# Explicit (even empty) values also override a local backend/.env
os.environ["DATA_API_URL"] = ""
os.environ["ENVIRONMENT"] = ""
os.environ["OPENAI_API_KEY"] = ""
# The demo notification routes are tested (tests/test_notifications.py)
os.environ["DEV_ENDPOINTS"] = "1"


@pytest.fixture(scope="session", autouse=True)
def _create_test_database():
    from sqlalchemy import text

    from app.db_migrations import run_migrations
    from app.models import engine

    if _EXTERNAL_DB:
        # Start from an empty schema, so every run tests the migrations
        with engine.begin() as connection:
            connection.execute(text("DROP SCHEMA public CASCADE"))
            connection.execute(text("CREATE SCHEMA public"))
    run_migrations(engine)
    yield
    engine.dispose()
    shutil.rmtree(_TEST_DB_DIR, ignore_errors=True)


@pytest.fixture(autouse=True)
def _reset_login_rate_limit():
    """/login allows 5 tries a minute per host; tests share one host."""
    from app.auth import auth_limiter

    auth_limiter.reset()


# Weather from Open-Meteo, without the network (the weather widget and the
# get_weather tool). Tests that need other answers patch fetch_json again.
FAKE_FORECAST = {
    "current": {"temperature_2m": 4.5, "weather_code": 61},
    "hourly": {
        "time": ["2026-12-06T18:00", "2026-12-06T19:00"],
        "temperature_2m": [4.5, 4.1],
        "weather_code": [61, 3],
    },
    "daily": {
        "time": ["2026-12-06", "2026-12-07"],
        "weather_code": [61, 3],
        "temperature_2m_max": [6.0, 5.2],
        "temperature_2m_min": [1.0, 0.3],
    },
}
UNKNOWN_PLACE = "Nirgendwo"


@pytest.fixture(autouse=True)
def _weather_without_network(monkeypatch):
    from app import weather

    async def fetch_json(url, params):
        if url == weather.GEOCODING_URL:
            if params["name"] == UNKNOWN_PLACE:
                return {}
            return {"results": [{"name": params["name"], "latitude": 52.4, "longitude": 9.7}]}
        return FAKE_FORECAST

    weather._cache.clear()
    monkeypatch.setattr(weather, "fetch_json", fetch_json)
    yield
    weather._cache.clear()
