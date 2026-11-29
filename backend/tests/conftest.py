"""Shared pytest setup for the backend.

The tests must not depend on a pre-existing ``widgetly.db``. Before any app
module is imported, point ``DATABASE_URL`` at a throwaway SQLite file and
create all tables once per test session.
"""
import os
import shutil
import tempfile

import pytest

_TEST_DB_DIR = tempfile.mkdtemp(prefix="widgetly-test-")
os.environ["DATABASE_URL"] = f"sqlite:///{_TEST_DB_DIR}/test.db"
os.environ.setdefault("SECRET_KEY", "test-secret-key-not-for-production")


@pytest.fixture(scope="session", autouse=True)
def _create_test_database():
    from app.models import Base, engine

    Base.metadata.create_all(bind=engine)
    yield
    Base.metadata.drop_all(bind=engine)
    engine.dispose()
    shutil.rmtree(_TEST_DB_DIR, ignore_errors=True)
