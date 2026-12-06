"""Queue for widget refresh jobs, stored in the database.

Jobs survive restarts and are shared by all backend instances. A worker
claims a pending job with a conditional UPDATE (plus SKIP LOCKED on
Postgres), so every job runs once even with several instances. Jobs that
were running when an instance died go back to "pending" after
STALE_JOB_MINUTES.
"""
import asyncio
import logging
import uuid
from datetime import datetime, timedelta, timezone
from enum import Enum
from typing import Dict, List, Optional

from sqlalchemy import delete, func, select, update

from app import crypto
from app.models import AIJob, SessionLocal, User

logger = logging.getLogger(__name__)


class JobStatus(str, Enum):
    PENDING = "pending"
    RUNNING = "running"
    COMPLETED = "completed"
    FAILED = "failed"


ACTIVE = (JobStatus.PENDING.value, JobStatus.RUNNING.value)
FINISHED = (JobStatus.COMPLETED.value, JobStatus.FAILED.value)
FINISHED_JOB_SECONDS = 3600
STALE_JOB_MINUTES = 10
MAX_ATTEMPTS = 3


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _iso(value: Optional[datetime]) -> Optional[str]:
    return value.isoformat() if value else None


def _job_dict(db, job: AIJob) -> Dict:
    result = None
    if job.result:
        try:
            result = crypto.decrypt_for(db, job.user_id, job.result)
        except crypto.DataUnreadable:
            result = None
    return {
        "job_id": job.id,
        "widget_id": job.widget_id,
        "user_id": job.user_id,
        "status": job.status,
        "result": result,
        "error": job.error,
        "created_at": _iso(job.created_at),
        "started_at": _iso(job.started_at),
        "completed_at": _iso(job.completed_at),
    }


def enqueue(db, widget_id: str, user_id: int, params: Optional[Dict] = None) -> str:
    """Add a pending job to the session (the caller commits)."""
    job_id = str(uuid.uuid4())
    db.add(AIJob(id=job_id, widget_id=widget_id, user_id=user_id, params=params or {},
                 status=JobStatus.PENDING.value, created_at=_now()))
    return job_id


class TooManyJobs(Exception):
    """The user already has the allowed number of queued or running jobs."""


def prune(max_age_seconds: float = FINISHED_JOB_SECONDS) -> int:
    """Delete finished jobs after an hour, so the table can't grow forever."""
    cutoff = _now() - timedelta(seconds=max_age_seconds)
    with SessionLocal() as db:
        result = db.execute(delete(AIJob).where(AIJob.status.in_(FINISHED), AIJob.completed_at < cutoff))
        db.commit()
        return result.rowcount or 0


def recover_stale_jobs() -> int:
    """Put jobs back that were running when an instance stopped."""
    cutoff = _now() - timedelta(minutes=STALE_JOB_MINUTES)
    with SessionLocal() as db:
        stale = (AIJob.status == JobStatus.RUNNING.value) & (AIJob.started_at < cutoff)
        retried = db.execute(update(AIJob).where(stale, AIJob.attempts < MAX_ATTEMPTS)
                             .values(status=JobStatus.PENDING.value, started_at=None))
        db.execute(update(AIJob).where(stale).values(
            status=JobStatus.FAILED.value, error="Abgebrochen", completed_at=_now()))
        db.commit()
        return retried.rowcount or 0


def claim_next() -> Optional[Dict]:
    """Take the oldest pending job, or None. Safe with several workers."""
    with SessionLocal() as db:
        query = (select(AIJob.id).where(AIJob.status == JobStatus.PENDING.value)
                 .order_by(AIJob.created_at).limit(1))
        if db.get_bind().dialect.name == "postgresql":
            query = query.with_for_update(skip_locked=True)
        job_id = db.scalar(query)
        if job_id is None:
            return None
        claimed = db.execute(
            update(AIJob)
            .where(AIJob.id == job_id, AIJob.status == JobStatus.PENDING.value)
            .values(status=JobStatus.RUNNING.value, started_at=_now(), attempts=AIJob.attempts + 1)
        )
        db.commit()
        if claimed.rowcount != 1:
            return None  # another worker was faster
        job = db.get(AIJob, job_id)
        return {"id": job.id, "user_id": job.user_id, "widget_id": job.widget_id, "params": job.params or {}}


def finish(job: Dict, result: Optional[Dict] = None, error: Optional[str] = None) -> None:
    """Save the outcome. A valid result also becomes the widget's stored data."""
    from app.widget_results import store_result

    with SessionLocal() as db:
        values = {"completed_at": _now()}
        if error is None:
            try:
                encrypted = crypto.encrypt_for(db, job["user_id"], result)
            except crypto.DataUnreadable:
                # The account was deleted while the job ran: keep nothing
                logger.info("Dropping the result of job %s: the user is gone", job["id"])
                return
            values.update(status=JobStatus.COMPLETED.value, result=encrypted)
        else:
            values.update(status=JobStatus.FAILED.value, error=error)
        db.execute(update(AIJob).where(AIJob.id == job["id"]).values(**values))
        db.commit()
        if error is None:
            store_result(db, job["user_id"], job["widget_id"], result,
                         location=job["params"].get("location"), create=True)


def active_jobs_for(user_id: int) -> int:
    """Number of the user's jobs that are queued or running."""
    with SessionLocal() as db:
        return db.scalar(select(func.count()).select_from(AIJob)
                         .where(AIJob.user_id == user_id, AIJob.status.in_(ACTIVE))) or 0


def get_job(job_id: str) -> Optional[Dict]:
    with SessionLocal() as db:
        job = db.get(AIJob, job_id)
        return _job_dict(db, job) if job else None


def get_user_jobs(user_id: int, limit: int = 10) -> List[Dict]:
    """The user's most recent jobs."""
    with SessionLocal() as db:
        jobs = db.scalars(select(AIJob).where(AIJob.user_id == user_id)
                          .order_by(AIJob.created_at.desc()).limit(limit))
        return [_job_dict(db, job) for job in jobs]


class JobQueue:
    """Worker tasks that run queued jobs in this process."""

    def __init__(self, workers: int = 3, poll_seconds: float = 2.0):
        self.worker_count = workers
        self.poll_seconds = poll_seconds
        self._tasks: List[asyncio.Task] = []
        self._wake: Optional[asyncio.Event] = None

    async def start(self):
        if self._tasks:
            return
        self._wake = asyncio.Event()
        await asyncio.to_thread(recover_stale_jobs)
        self._tasks = [asyncio.create_task(self._worker()) for _ in range(self.worker_count)]

    async def stop(self):
        for task in self._tasks:
            task.cancel()
        await asyncio.gather(*self._tasks, return_exceptions=True)
        self._tasks = []

    def wake(self):
        """Start looking for jobs now instead of at the next poll."""
        if self._wake is not None:
            self._wake.set()

    async def submit(self, widget_id: str, user_id: int, params: Optional[Dict] = None,
                     max_active: Optional[int] = None) -> str:
        """Queue a job and return its ID.

        With `max_active`, raises TooManyJobs if the user already has that
        many active jobs. A no-op write locks the user's row first (a row
        lock in Postgres, the write lock in SQLite), so parallel requests
        count one after the other and cannot both pass the check (R2-L9).
        """
        def add():
            with SessionLocal() as db:
                if max_active is not None:
                    db.execute(update(User).where(User.id == user_id).values(id=User.id))
                    active = db.scalar(select(func.count()).select_from(AIJob)
                                       .where(AIJob.user_id == user_id, AIJob.status.in_(ACTIVE)))
                    if active >= max_active:
                        raise TooManyJobs()
                job_id = enqueue(db, widget_id, user_id, params)
                db.commit()
                return job_id

        await asyncio.to_thread(prune)
        job_id = await asyncio.to_thread(add)
        self.wake()
        return job_id

    async def _worker(self):
        while True:
            try:
                job = await asyncio.to_thread(claim_next)
            except Exception:
                logger.exception("Could not claim a job")
                job = None
            if job is None:
                try:
                    await asyncio.wait_for(self._wake.wait(), timeout=self.poll_seconds)
                except asyncio.TimeoutError:
                    pass
                self._wake.clear()
                continue
            # One failing job must not end the worker (R2-H3): it would not
            # come back, and the instance would stop running jobs
            try:
                await self.run(job)
            except Exception:
                logger.exception("Job %s could not be finished", job["id"])
                await self._mark_failed(job)

    @staticmethod
    async def _mark_failed(job: Dict) -> None:
        """Best effort; if this fails too, the job counts as stale later."""
        try:
            await asyncio.to_thread(finish, job, None, "Interner Fehler")
        except Exception:
            logger.exception("Job %s could not be marked as failed", job["id"])

    async def run(self, job: Dict):
        from app.ai.pipeline import run_widget_pipeline

        try:
            result = await run_widget_pipeline(
                job["widget_id"],
                {"user_id": job["user_id"]},
                location=job["params"].get("location"),
                force_refresh=job["params"].get("force", False),
            )
        except Exception:
            logger.exception("Job %s failed", job["id"])
            await asyncio.to_thread(finish, job, None, "Interner Fehler")
            return
        await asyncio.to_thread(finish, job, result)


job_queue = JobQueue()
