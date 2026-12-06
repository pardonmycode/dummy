"""persistent AI state, data keys, sessions and sync keys

Cache, token usage, traces, jobs and schedules move from memory into the
database. Adds the user data keys, refresh tokens, the sync key of
dashboards and the parameter key of stored widget results. Drops the
unused widget_runs table.

Revision ID: 7c3e2d1f0a42
Revises: 6a9b77af0536
Create Date: 2026-12-06 10:00:00
"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "7c3e2d1f0a42"
down_revision: Union[str, None] = "6a9b77af0536"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    with op.batch_alter_table("users") as batch:
        batch.add_column(sa.Column("token_version", sa.Integer(), nullable=False, server_default="0"))

    with op.batch_alter_table("dashboards") as batch:
        batch.add_column(sa.Column("sync_key", sa.String(length=100), nullable=True))
        batch.add_column(sa.Column("updated_at", sa.DateTime(timezone=True), nullable=True))
        batch.add_column(sa.Column("version", sa.Integer(), nullable=False, server_default="0"))
        batch.create_unique_constraint("uq_dashboards_user_sync_key", ["user_id", "sync_key"])

    op.drop_index("ix_widget_runs_id", table_name="widget_runs")
    op.drop_table("widget_runs")

    with op.batch_alter_table("widget_instances") as batch:
        batch.add_column(sa.Column("params_key", sa.String(length=64), nullable=True))
        batch.add_column(sa.Column("payload", sa.Text(), nullable=True))
        batch.create_index("ix_widget_instances_params_key", ["params_key"])

    op.create_table(
        "user_keys",
        sa.Column("user_id", sa.Integer(), nullable=False),
        sa.Column("wrapped_key", sa.Text(), nullable=False),
        sa.Column("master_key_id", sa.String(length=64), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("rotated_at", sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"]),
        sa.PrimaryKeyConstraint("user_id"),
    )

    op.create_table(
        "refresh_tokens",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("user_id", sa.Integer(), nullable=False),
        sa.Column("token_hash", sa.String(length=64), nullable=False),
        sa.Column("family_id", sa.String(length=32), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("expires_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("used_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("revoked_at", sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"]),
        sa.PrimaryKeyConstraint("id"),
        sa.UniqueConstraint("token_hash"),
    )
    op.create_index("ix_refresh_tokens_user_id", "refresh_tokens", ["user_id"])
    op.create_index("ix_refresh_tokens_family_id", "refresh_tokens", ["family_id"])

    op.create_table(
        "ai_cache",
        sa.Column("key", sa.String(length=200), nullable=False),
        sa.Column("widget_id", sa.String(length=100), nullable=False),
        sa.Column("user_id", sa.Integer(), nullable=True),
        sa.Column("payload", sa.Text(), nullable=False),
        sa.Column("expires_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=True),
        sa.PrimaryKeyConstraint("key"),
    )
    op.create_index("ix_ai_cache_widget_id", "ai_cache", ["widget_id"])
    op.create_index("ix_ai_cache_user_id", "ai_cache", ["user_id"])
    op.create_index("ix_ai_cache_expires_at", "ai_cache", ["expires_at"])

    op.create_table(
        "ai_usage",
        sa.Column("user_id", sa.Integer(), nullable=False),
        sa.Column("day", sa.Date(), nullable=False),
        sa.Column("tokens", sa.Integer(), nullable=False),
        sa.Column("requests", sa.Integer(), nullable=False),
        sa.PrimaryKeyConstraint("user_id", "day"),
    )

    op.create_table(
        "ai_traces",
        sa.Column("id", sa.String(length=64), nullable=False),
        sa.Column("user_id", sa.Integer(), nullable=True),
        sa.Column("widget_id", sa.String(length=100), nullable=True),
        sa.Column("status", sa.String(length=20), nullable=True),
        sa.Column("steps", sa.JSON(), nullable=True),
        sa.Column("tokens_used", sa.Integer(), nullable=True),
        sa.Column("started_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("completed_at", sa.DateTime(timezone=True), nullable=True),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index("ix_ai_traces_user_id", "ai_traces", ["user_id"])
    op.create_index("ix_ai_traces_widget_id", "ai_traces", ["widget_id"])
    op.create_index("ix_ai_traces_started_at", "ai_traces", ["started_at"])

    op.create_table(
        "ai_jobs",
        sa.Column("id", sa.String(length=36), nullable=False),
        sa.Column("user_id", sa.Integer(), nullable=False),
        sa.Column("widget_id", sa.String(length=100), nullable=False),
        sa.Column("params", sa.JSON(), nullable=True),
        sa.Column("status", sa.String(length=20), nullable=False),
        sa.Column("result", sa.Text(), nullable=True),
        sa.Column("error", sa.String(), nullable=True),
        sa.Column("attempts", sa.Integer(), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("started_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("completed_at", sa.DateTime(timezone=True), nullable=True),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index("ix_ai_jobs_user_id", "ai_jobs", ["user_id"])
    op.create_index("ix_ai_jobs_status", "ai_jobs", ["status"])
    op.create_index("ix_ai_jobs_created_at", "ai_jobs", ["created_at"])

    op.create_table(
        "widget_schedules",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("user_id", sa.Integer(), nullable=False),
        sa.Column("widget_id", sa.String(length=100), nullable=False),
        sa.Column("params", sa.JSON(), nullable=True),
        sa.Column("interval_minutes", sa.Integer(), nullable=False),
        sa.Column("next_run_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("last_run_at", sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"]),
        sa.PrimaryKeyConstraint("id"),
        sa.UniqueConstraint("user_id", "widget_id", name="uq_widget_schedules_user_widget"),
    )
    op.create_index("ix_widget_schedules_user_id", "widget_schedules", ["user_id"])
    op.create_index("ix_widget_schedules_next_run_at", "widget_schedules", ["next_run_at"])


def downgrade() -> None:
    op.drop_table("widget_schedules")
    op.drop_table("ai_jobs")
    op.drop_table("ai_traces")
    op.drop_table("ai_usage")
    op.drop_table("ai_cache")
    op.drop_table("refresh_tokens")
    op.drop_table("user_keys")

    with op.batch_alter_table("widget_instances") as batch:
        batch.drop_index("ix_widget_instances_params_key")
        batch.drop_column("payload")
        batch.drop_column("params_key")

    op.create_table(
        "widget_runs",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("user_id", sa.Integer(), nullable=False),
        sa.Column("widget_id", sa.Integer(), nullable=False),
        sa.Column("status", sa.String(), nullable=True),
        sa.Column("prompt", sa.Text(), nullable=True),
        sa.Column("response", sa.Text(), nullable=True),
        sa.Column("sources", sa.JSON(), nullable=True),
        sa.Column("tokens_used", sa.Integer(), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("completed_at", sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"]),
        sa.ForeignKeyConstraint(["widget_id"], ["widget_instances.id"]),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index("ix_widget_runs_id", "widget_runs", ["id"])

    with op.batch_alter_table("dashboards") as batch:
        batch.drop_constraint("uq_dashboards_user_sync_key", type_="unique")
        batch.drop_column("version")
        batch.drop_column("updated_at")
        batch.drop_column("sync_key")

    with op.batch_alter_table("users") as batch:
        batch.drop_column("token_version")
