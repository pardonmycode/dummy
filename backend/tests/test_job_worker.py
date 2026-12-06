"""A job worker survives failing jobs (R2-H3), and nothing is stored for a
user who was deleted while their job ran (R2-L1)."""
import asyncio
import uuid

from sqlalchemy import func, select

from app import crypto
from app.account import delete_account
from app.ai import job_queue as jobs, pipeline
from app.ai.provider import AIResponse
from app.models import AICacheEntry, SessionLocal, User, UserKey, WidgetInstance


def new_user() -> int:
    with SessionLocal() as db:
        user = User(email=f"{uuid.uuid4().hex}@example.com", password_hash="x", name="Test")
        db.add(user)
        db.commit()
        return user.id


class Answer:
    async def chat(self, messages, model=None, tools=None, json_output=False):
        return AIResponse(content='{"insights": ["gut"]}', model="fake", tokens_used=5, sources=[], tool_calls=[])


async def wait_for(job_id, statuses=("completed", "failed")):
    for _ in range(200):
        job = jobs.get_job(job_id)
        if job is None or job["status"] in statuses:
            return job
        await asyncio.sleep(0.02)
    return jobs.get_job(job_id)


def test_worker_keeps_running_after_finish_fails(monkeypatch):
    user_id = new_user()
    monkeypatch.setattr(pipeline, "get_provider", lambda: Answer())
    real_finish = jobs.finish
    failures = []

    def finish_fails_once(job, result=None, error=None):
        if not failures:
            failures.append(job["id"])
            raise RuntimeError("database went away")
        return real_finish(job, result, error)

    monkeypatch.setattr(jobs, "finish", finish_fails_once)

    async def scenario():
        queue = jobs.JobQueue(workers=1, poll_seconds=0.02)
        await queue.start()
        try:
            first = await queue.submit("health_insights", user_id)
            first_job = await wait_for(first)
            second = await queue.submit("health_insights", user_id)
            second_job = await wait_for(second)
            alive = [not task.done() for task in queue._tasks]
            return first_job, second_job, alive
        finally:
            await queue.stop()

    first_job, second_job, alive = asyncio.run(scenario())
    assert alive == [True]
    # The failing job is marked failed, the next one runs normally
    assert first_job["status"] == "failed"
    assert second_job["status"] == "completed"


def test_job_of_a_deleted_user_leaves_nothing_behind(monkeypatch):
    user_id = new_user()

    class SlowAnswer(Answer):
        async def chat(self, *args, **kwargs):
            # The account is deleted while the AI answers
            with SessionLocal() as db:
                delete_account(db, user_id)
            return await super().chat(*args, **kwargs)

    monkeypatch.setattr(pipeline, "get_provider", lambda: SlowAnswer())

    async def scenario():
        queue = jobs.JobQueue(workers=1, poll_seconds=0.02)
        await queue.start()
        try:
            job_id = await queue.submit("health_insights", user_id)
            await wait_for(job_id)
            await asyncio.sleep(0.1)
            return [not task.done() for task in queue._tasks]
        finally:
            await queue.stop()

    assert asyncio.run(scenario()) == [True]
    with SessionLocal() as db:
        for model in (UserKey, WidgetInstance, AICacheEntry):
            count = db.scalar(select(func.count()).select_from(model).where(model.user_id == user_id))
            assert count == 0, model.__tablename__


def test_no_data_key_is_created_for_a_missing_user():
    with SessionLocal() as db:
        missing = (db.scalar(select(func.max(User.id))) or 0) + 1000
        try:
            crypto.encrypt_for(db, missing, {"a": 1})
        except crypto.DataUnreadable:
            pass
        else:
            raise AssertionError("encrypted for a user who does not exist")
        assert db.get(UserKey, missing) is None
