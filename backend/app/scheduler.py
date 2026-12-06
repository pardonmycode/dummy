"""Periodic widget refreshes, stored in the database.

A due schedule queues a job (see app/ai/job_queue.py). Instances claim
due schedules with a conditional UPDATE, so a schedule fires once even
with several backend instances. The same loop deletes expired cache
entries, finished jobs, old traces and expired refresh tokens.
"""
import asyncio
import logging
from datetime import datetime, timedelta, timezone
from typing import Dict, List, Optional

from sqlalchemy import func, select, update

from app import push_notifications, refresh_tokens
from app.ai import cache, job_queue as jobs, tracing
from app.models import SessionLocal, WidgetSchedule

logger = logging.getLogger(__name__)

# Each scheduled refresh can call the AI, so cap them per user
MAX_SCHEDULES_PER_USER = 10
TICK_SECONDS = 30
MAINTENANCE_EVERY_TICKS = 10


class ScheduleLimitReached(Exception):
    pass


def _now() -> datetime:
    return datetime.now(timezone.utc)


def schedule_widget_refresh(db, user_id: int, widget_id: str, interval_minutes: int = 30,
                            location: Optional[str] = None) -> WidgetSchedule:
    """Create or change the schedule of a widget.

    Raises ScheduleLimitReached if the user already has
    MAX_SCHEDULES_PER_USER other schedules.
    """
    schedule = db.query(WidgetSchedule).filter_by(user_id=user_id, widget_id=widget_id).first()
    if schedule is None:
        count = db.scalar(select(func.count()).select_from(WidgetSchedule)
                          .where(WidgetSchedule.user_id == user_id)) or 0
        if count >= MAX_SCHEDULES_PER_USER:
            raise ScheduleLimitReached(f"At most {MAX_SCHEDULES_PER_USER} scheduled widgets per user")
        schedule = WidgetSchedule(user_id=user_id, widget_id=widget_id)
        db.add(schedule)
    schedule.interval_minutes = interval_minutes
    schedule.params = {"location": location} if location else {}
    schedule.next_run_at = _now() + timedelta(minutes=interval_minutes)
    db.commit()
    return schedule


def unschedule_widget_refresh(db, user_id: int, widget_id: str) -> bool:
    deleted = db.query(WidgetSchedule).filter_by(user_id=user_id, widget_id=widget_id).delete()
    db.commit()
    return deleted > 0


def list_schedules(db, user_id: int) -> List[Dict]:
    return [{
        "widget_id": s.widget_id,
        "interval_minutes": s.interval_minutes,
        "location": (s.params or {}).get("location"),
        "next_run_at": s.next_run_at.isoformat() if s.next_run_at else None,
    } for s in db.query(WidgetSchedule).filter_by(user_id=user_id).order_by(WidgetSchedule.id)]


def run_due_schedules(now: Optional[datetime] = None) -> int:
    """Queue a job for every due schedule. Returns how many fired."""
    now = now or _now()
    fired = 0
    with SessionLocal() as db:
        due = db.execute(
            select(WidgetSchedule.id, WidgetSchedule.next_run_at, WidgetSchedule.interval_minutes,
                   WidgetSchedule.user_id, WidgetSchedule.widget_id, WidgetSchedule.params)
            .where(WidgetSchedule.next_run_at <= now)
            .order_by(WidgetSchedule.next_run_at)
            .limit(100)
        ).all()
        for row in due:
            # Only the instance that moves next_run_at on queues the job
            claimed = db.execute(
                update(WidgetSchedule)
                .where(WidgetSchedule.id == row.id, WidgetSchedule.next_run_at == row.next_run_at)
                .values(next_run_at=now + timedelta(minutes=row.interval_minutes), last_run_at=now)
            )
            if claimed.rowcount == 1:
                jobs.enqueue(db, row.widget_id, row.user_id, row.params or {})
                fired += 1
            db.commit()
    return fired


def maintenance() -> None:
    cache.purge_expired()
    jobs.prune()
    jobs.recover_stale_jobs()
    tracing.purge_old_traces()
    push_notifications.purge_old_push_logs()
    with SessionLocal() as db:
        refresh_tokens.purge_expired(db)


class Scheduler:
    def __init__(self, tick_seconds: float = TICK_SECONDS):
        self.tick_seconds = tick_seconds
        self._task: Optional[asyncio.Task] = None

    async def start(self):
        if self._task is None:
            self._task = asyncio.create_task(self._loop())

    async def stop(self):
        if self._task is not None:
            self._task.cancel()
            await asyncio.gather(self._task, return_exceptions=True)
            self._task = None

    async def _loop(self):
        ticks = 0
        while True:
            try:
                if await asyncio.to_thread(run_due_schedules):
                    jobs.job_queue.wake()
                if ticks % MAINTENANCE_EVERY_TICKS == 0:
                    await asyncio.to_thread(maintenance)
            except Exception:
                logger.exception("Scheduler tick failed")
            ticks += 1
            await asyncio.sleep(self.tick_seconds)


scheduler = Scheduler()
