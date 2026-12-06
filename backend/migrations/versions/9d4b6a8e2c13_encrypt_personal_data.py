"""encrypt tracker entries and stored AI results

Every existing user gets a data key. Tracker values, units, notes and meal
names, and the stored AI results, are moved into an encrypted `payload`
column. Needs the master keys (ENCRYPTION_KEYS) that the app will use.

Revision ID: 9d4b6a8e2c13
Revises: 7c3e2d1f0a42
Create Date: 2026-12-06 10:05:00
"""
import hashlib
import json
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "9d4b6a8e2c13"
down_revision: Union[str, None] = "7c3e2d1f0a42"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

_users = sa.table("users", sa.column("id", sa.Integer))
_keys = sa.table("user_keys", sa.column("user_id", sa.Integer))
_tracker = sa.table(
    "tracker_entries",
    sa.column("id", sa.Integer),
    sa.column("user_id", sa.Integer),
    sa.column("value", sa.Float),
    sa.column("unit", sa.String),
    sa.column("note", sa.String),
    sa.column("meal_name", sa.String),
    sa.column("payload", sa.Text),
)
_widgets = sa.table(
    "widget_instances",
    sa.column("id", sa.Integer),
    sa.column("user_id", sa.Integer),
    sa.column("data", sa.JSON),
    sa.column("params_key", sa.String),
    sa.column("payload", sa.Text),
)

# Results stored so far had no location (see app/widget_results.py)
_NO_LOCATION_KEY = hashlib.sha256(json.dumps({"location": None}, sort_keys=True).encode()).hexdigest()


def upgrade() -> None:
    from app import crypto

    conn = op.get_bind()
    with_key = {row.user_id for row in conn.execute(sa.select(_keys.c.user_id))}
    for row in conn.execute(sa.select(_users.c.id)).all():
        if row.id not in with_key:
            crypto.create_user_key(conn, row.id)

    with op.batch_alter_table("tracker_entries") as batch:
        batch.add_column(sa.Column("payload", sa.Text(), nullable=True))
    rows = conn.execute(sa.select(
        _tracker.c.id, _tracker.c.user_id, _tracker.c.value, _tracker.c.unit,
        _tracker.c.note, _tracker.c.meal_name,
    )).all()
    for row in rows:
        payload = crypto.encrypt_for(conn, row.user_id, {
            "value": row.value, "unit": row.unit, "note": row.note, "meal_name": row.meal_name,
        })
        conn.execute(sa.update(_tracker).where(_tracker.c.id == row.id).values(payload=payload))
    with op.batch_alter_table("tracker_entries") as batch:
        batch.alter_column("payload", existing_type=sa.Text(), nullable=False)
        batch.drop_column("value")
        batch.drop_column("unit")
        batch.drop_column("note")
        batch.drop_column("meal_name")
        batch.create_index("ix_tracker_entries_user_type_time", ["user_id", "tracker_type", "timestamp"])

    for row in conn.execute(sa.select(_widgets.c.id, _widgets.c.user_id, _widgets.c.data)).all():
        data = row.data
        if isinstance(data, dict) and isinstance(data.get("data"), dict):
            conn.execute(sa.update(_widgets).where(_widgets.c.id == row.id).values(
                payload=crypto.encrypt_for(conn, row.user_id, data),
                params_key=_NO_LOCATION_KEY,
            ))
    with op.batch_alter_table("widget_instances") as batch:
        batch.drop_column("data")


def downgrade() -> None:
    from app import crypto

    conn = op.get_bind()
    with op.batch_alter_table("widget_instances") as batch:
        batch.add_column(sa.Column("data", sa.JSON(), nullable=True))
    for row in conn.execute(sa.select(_widgets.c.id, _widgets.c.user_id, _widgets.c.payload)).all():
        if row.payload:
            conn.execute(sa.update(_widgets).where(_widgets.c.id == row.id).values(
                data=crypto.decrypt_for(conn, row.user_id, row.payload), payload=None,
            ))

    with op.batch_alter_table("tracker_entries") as batch:
        batch.drop_index("ix_tracker_entries_user_type_time")
        batch.add_column(sa.Column("value", sa.Float(), nullable=True))
        batch.add_column(sa.Column("unit", sa.String(), nullable=True))
        batch.add_column(sa.Column("note", sa.String(), nullable=True))
        batch.add_column(sa.Column("meal_name", sa.String(), nullable=True))
    for row in conn.execute(sa.select(_tracker.c.id, _tracker.c.user_id, _tracker.c.payload)).all():
        fields = crypto.decrypt_for(conn, row.user_id, row.payload)
        conn.execute(sa.update(_tracker).where(_tracker.c.id == row.id).values(
            value=fields.get("value"), unit=fields.get("unit"),
            note=fields.get("note"), meal_name=fields.get("meal_name"),
        ))
    with op.batch_alter_table("tracker_entries") as batch:
        batch.alter_column("value", existing_type=sa.Float(), nullable=False)
        batch.alter_column("unit", existing_type=sa.String(), nullable=False)
        batch.drop_column("payload")
