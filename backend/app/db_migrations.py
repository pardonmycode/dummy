"""Apply the Alembic migrations (instead of Base.metadata.create_all).

Databases created by the old create_all() have tables but no
alembic_version: they are marked as the initial schema first, then
upgraded like every other database.
"""
from pathlib import Path

from alembic import command
from alembic.config import Config
from sqlalchemy import inspect

BACKEND_DIR = Path(__file__).resolve().parent.parent
INITIAL_REVISION = "6a9b77af0536"


def alembic_config(connection=None) -> Config:
    config = Config(str(BACKEND_DIR / "alembic.ini"))
    config.set_main_option("script_location", str(BACKEND_DIR / "migrations"))
    # Keep the app's logging setup when migrating on startup
    config.attributes["configure_logger"] = False
    if connection is not None:
        config.attributes["connection"] = connection
    return config


def run_migrations(engine=None, revision: str = "head") -> None:
    if engine is None:
        from app.models import engine
    with engine.begin() as connection:
        tables = set(inspect(connection).get_table_names())
        config = alembic_config(connection)
        if "users" in tables and "alembic_version" not in tables:
            command.stamp(config, INITIAL_REVISION)
        command.upgrade(config, revision)
