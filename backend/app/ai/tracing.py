"""Traces of pipeline runs, stored in the database.

A trace is collected in memory while the pipeline runs and written once
at the end. Traces hold no personal data: only steps, counts and statuses.
Traces older than TRACE_RETENTION_DAYS are deleted by the scheduler.
"""
import uuid
from datetime import datetime, timedelta, timezone
from typing import Dict, List, Optional

from sqlalchemy import delete, select

from app.models import AITrace, SessionLocal

TRACE_RETENTION_DAYS = 7


def _now() -> datetime:
    return datetime.now(timezone.utc)


class Trace:
    def __init__(self, user_id: int, widget_id: str):
        # Unique even for runs that start in the same millisecond
        self.id = f"trace_{uuid.uuid4().hex}"
        self.user_id = user_id
        self.widget_id = widget_id
        self.started_at = _now()
        self.steps: List[Dict] = []

    def step(self, name: str, data: Optional[Dict] = None) -> None:
        self.steps.append({"step": name, "data": data or {}, "timestamp": _now().isoformat()})


def start_trace(user_id: int, widget_id: str) -> Trace:
    return Trace(user_id, widget_id)


def save_trace(trace: Trace, status: str, tokens_used: int) -> None:
    with SessionLocal() as db:
        db.add(AITrace(
            id=trace.id,
            user_id=trace.user_id,
            widget_id=trace.widget_id,
            status=status,
            steps=trace.steps,
            tokens_used=tokens_used,
            started_at=trace.started_at,
            completed_at=_now(),
        ))
        db.commit()


def get_traces(widget_id: Optional[str] = None, user_id: Optional[int] = None, limit: int = 10) -> List[Dict]:
    """Recent traces, newest first."""
    query = select(AITrace).order_by(AITrace.started_at.desc()).limit(limit)
    if widget_id:
        query = query.where(AITrace.widget_id == widget_id)
    if user_id:
        query = query.where(AITrace.user_id == user_id)
    with SessionLocal() as db:
        return [{
            "id": t.id,
            "widget_id": t.widget_id,
            "user_id": t.user_id,
            "status": t.status,
            "started_at": t.started_at.isoformat() if t.started_at else None,
            "completed_at": t.completed_at.isoformat() if t.completed_at else None,
            "tokens_used": t.tokens_used,
            "steps": t.steps,
        } for t in db.scalars(query)]


def purge_old_traces() -> int:
    cutoff = _now() - timedelta(days=TRACE_RETENTION_DAYS)
    with SessionLocal() as db:
        result = db.execute(delete(AITrace).where(AITrace.started_at < cutoff))
        db.commit()
        return result.rowcount or 0
