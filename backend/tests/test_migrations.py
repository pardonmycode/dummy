"""The Alembic migrations build exactly the schema of the models (B)."""
import json

import sqlalchemy as sa
from alembic import command
from alembic.autogenerate import compare_metadata
from alembic.migration import MigrationContext

from app import crypto
from app.db_migrations import INITIAL_REVISION, alembic_config, run_migrations
from app.models import Base, engine, make_engine


def test_models_and_migrations_match():
    with engine.connect() as connection:
        context = MigrationContext.configure(connection, opts={"compare_type": True})
        differences = compare_metadata(context, Base.metadata)
    assert differences == []


def test_old_create_all_database_is_upgraded_and_encrypted(tmp_path):
    """A database from the old create_all() has no alembic_version table.
    It is marked as the initial schema, upgraded, and its data encrypted."""
    old = make_engine(f"sqlite:///{tmp_path}/old.db")
    with old.begin() as connection:
        command.upgrade(alembic_config(connection), INITIAL_REVISION)
        connection.execute(sa.text("DROP TABLE alembic_version"))
        connection.execute(sa.text(
            "INSERT INTO users (id, email, password_hash, name) VALUES (1, 'a@example.com', 'x', 'A')"))
        connection.execute(sa.text(
            "INSERT INTO tracker_entries (user_id, tracker_type, value, unit, note) "
            "VALUES (1, 'protein', 30.5, 'g', 'Magerquark')"))
        connection.execute(sa.text(
            "INSERT INTO widget_instances (user_id, widget_type, data) VALUES (1, 'health_insights', :data)"),
            {"data": json.dumps({"status": "ok", "data": {"insights": ["gut"]}})})

    run_migrations(old)

    with old.connect() as connection:
        entry = connection.execute(sa.text("SELECT user_id, payload FROM tracker_entries")).one()
        assert "Magerquark" not in entry.payload
        assert crypto.decrypt_for(connection, 1, entry.payload) == {
            "value": 30.5, "unit": "g", "note": "Magerquark", "meal_name": None}
        widget = connection.execute(sa.text("SELECT payload FROM widget_instances")).one()
        assert crypto.decrypt_for(connection, 1, widget.payload)["data"] == {"insights": ["gut"]}
        tables = set(sa.inspect(connection).get_table_names())
    assert {"ai_cache", "ai_jobs", "ai_usage", "ai_traces", "widget_schedules",
            "user_keys", "refresh_tokens"} <= tables
    assert "widget_runs" not in tables
    old.dispose()


def test_migrations_can_be_rolled_back(tmp_path):
    db = make_engine(f"sqlite:///{tmp_path}/roundtrip.db")
    run_migrations(db)
    with db.begin() as connection:
        connection.execute(sa.text(
            "INSERT INTO users (id, email, password_hash, name) VALUES (1, 'a@example.com', 'x', 'A')"))
        crypto.create_user_key(connection, 1)
        payload = crypto.encrypt_for(connection, 1, {"value": 2.0, "unit": "l", "note": None, "meal_name": None})
        connection.execute(sa.text(
            "INSERT INTO tracker_entries (user_id, tracker_type, payload) VALUES (1, 'water', :p)"), {"p": payload})
    with db.begin() as connection:
        command.downgrade(alembic_config(connection), INITIAL_REVISION)
    with db.connect() as connection:
        assert connection.execute(sa.text("SELECT value, unit FROM tracker_entries")).one() == (2.0, "l")
    db.dispose()
