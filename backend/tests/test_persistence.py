"""AI state in the database: jobs, schedules, budget, traces, cache (B, H9),
results per location (H10) and non-blocking routes (M15)."""
import asyncio
import inspect
import uuid
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta, timezone

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import update

from app import auth, crypto, scheduler, widget_results
from app.ai import cache, job_queue as jobs, pipeline, tracing, usage
from app.ai.provider import AIResponse
from app.api import dashboard, notifications, tracker
from app.auth import create_access_token
from app.main import app
from app.models import AIJob, AITrace, Notification, SessionLocal, User, WidgetSchedule

client = TestClient(app)


def new_user():
    with SessionLocal() as db:
        user = User(email=f"{uuid.uuid4().hex}@example.com", password_hash="x", name="Test")
        db.add(user)
        db.commit()
        return user.id, {"Authorization": f"Bearer {create_access_token({'sub': str(user.id), 'ver': user.token_version})}"}


def ok(data, generated_at=None):
    generated_at = generated_at or datetime.now(timezone.utc)
    return {"schemaVersion": 1, "data": data, "sources": [], "status": "ok",
            "generatedAt": generated_at.isoformat()}


class OneAnswer:
    def __init__(self, content='{"insights": ["gut"]}', tokens=5):
        self.content, self.tokens, self.calls = content, tokens, 0

    async def chat(self, messages, model=None, tools=None, json_output=False):
        self.calls += 1
        return AIResponse(content=self.content, model="fake", tokens_used=self.tokens, sources=[], tool_calls=[])


# --- Jobs -----------------------------------------------------------------------

def test_a_job_is_claimed_only_once():
    user_id, _ = new_user()
    with SessionLocal() as db:
        job_id = jobs.enqueue(db, "health_insights", user_id)
        db.commit()
    claimed = []
    while True:
        job = jobs.claim_next()
        if job is None:
            break
        claimed.append(job["id"])
    assert claimed.count(job_id) == 1
    assert jobs.get_job(job_id)["status"] == "running"


def test_finished_job_stores_an_encrypted_result_and_the_widget_data(monkeypatch):
    user_id, headers = new_user()
    monkeypatch.setattr(pipeline, "get_provider", lambda: OneAnswer())
    with SessionLocal() as db:
        job_id = jobs.enqueue(db, "health_insights", user_id)
        db.commit()
    job = jobs.claim_next()
    while job and job["id"] != job_id:
        job = jobs.claim_next()

    asyncio.run(jobs.JobQueue().run(job))

    status = client.get(f"/api/widgets/jobs/{job_id}", headers=headers).json()
    assert status["status"] == "completed"
    assert status["result"]["data"] == {"insights": ["gut"]}
    with SessionLocal() as db:
        raw = db.get(AIJob, job_id).result
        stored = crypto.decrypt_for(db, user_id, raw)
    # A Fernet token that only the user's key opens (not `"gut" not in raw`:
    # random base64 can contain any short word)
    assert raw.startswith("gAAAAA")
    assert stored["data"] == {"insights": ["gut"]}
    data = client.get("/api/widgets/health_insights/data", headers=headers).json()
    assert data["data"] == {"insights": ["gut"]}


def test_jobs_of_a_crashed_instance_are_retried():
    user_id, _ = new_user()
    long_ago = datetime.now(timezone.utc) - timedelta(hours=1)
    with SessionLocal() as db:
        retry_id = jobs.enqueue(db, "health_insights", user_id)
        give_up_id = jobs.enqueue(db, "health_insights", user_id)
        db.commit()
        db.execute(update(AIJob).where(AIJob.id == retry_id).values(status="running", started_at=long_ago, attempts=1))
        db.execute(update(AIJob).where(AIJob.id == give_up_id).values(
            status="running", started_at=long_ago, attempts=jobs.MAX_ATTEMPTS))
        db.commit()

    jobs.recover_stale_jobs()

    assert jobs.get_job(retry_id)["status"] == "pending"
    assert jobs.get_job(give_up_id)["status"] == "failed"


def test_job_queue_workers_run_submitted_jobs(monkeypatch):
    user_id, _ = new_user()
    monkeypatch.setattr(pipeline, "get_provider", lambda: OneAnswer())

    async def scenario():
        queue = jobs.JobQueue(workers=1, poll_seconds=0.05)
        await queue.start()
        try:
            job_id = await queue.submit("health_insights", user_id)
            for _ in range(100):
                if jobs.get_job(job_id)["status"] in ("completed", "failed"):
                    break
                await asyncio.sleep(0.05)
            return jobs.get_job(job_id)
        finally:
            await queue.stop()

    assert asyncio.run(scenario())["status"] == "completed"


# --- Schedules --------------------------------------------------------------------

def test_a_due_schedule_fires_once_and_queues_a_job():
    user_id, headers = new_user()
    response = client.post("/api/widgets/parties/schedule",
                           json={"interval_minutes": 30, "location": "Hamburg"}, headers=headers)
    assert response.status_code == 200
    later = datetime.now(timezone.utc) + timedelta(minutes=31)

    assert scheduler.run_due_schedules(now=later) >= 1
    # A second instance at the same moment finds nothing due
    with SessionLocal() as db:
        schedule = db.query(WidgetSchedule).filter_by(user_id=user_id).one()
        assert schedule.next_run_at.replace(tzinfo=timezone.utc) > later
        queued = db.query(AIJob).filter_by(user_id=user_id).all()
    assert [(j.widget_id, j.params) for j in queued] == [("parties", {"location": "Hamburg"})]


def test_schedules_can_be_listed_and_deleted():
    _, headers = new_user()
    client.post("/api/widgets/weather/schedule", json={"interval_minutes": 60}, headers=headers)
    listed = client.get("/api/widgets/schedules", headers=headers).json()["schedules"]
    assert [(s["widget_id"], s["interval_minutes"]) for s in listed] == [("weather", 60)]
    assert client.delete("/api/widgets/weather/schedule", headers=headers).status_code == 200
    assert client.get("/api/widgets/schedules", headers=headers).json()["schedules"] == []
    assert client.delete("/api/widgets/weather/schedule", headers=headers).status_code == 404


# --- Budget, traces, cache ------------------------------------------------------------

def test_usage_counts_parallel_requests_without_losing_any():
    user_id, _ = new_user()
    with ThreadPoolExecutor(max_workers=8) as pool:
        list(pool.map(lambda _: usage.add_usage(user_id, 5), range(20)))
    assert usage.get_token_usage(user_id) == {"tokens": 100, "requests": 20}


def test_used_up_budget_stops_ai_calls(monkeypatch):
    user_id, _ = new_user()
    provider = OneAnswer()
    monkeypatch.setattr(pipeline, "get_provider", lambda: provider)
    usage.add_usage(user_id, usage.daily_budget())

    result = asyncio.run(pipeline.run_widget_pipeline("health_insights", {"user_id": user_id}))

    assert result["status"] == "error"
    assert "Budget" in result["data"]["error"]
    assert provider.calls == 0


def test_every_run_leaves_a_trace_and_old_traces_are_deleted(monkeypatch):
    user_id, _ = new_user()
    asyncio.run(pipeline.run_widget_pipeline("budget", {"user_id": user_id}))  # no prompt
    traces = tracing.get_traces(user_id=user_id)
    assert [(t["widget_id"], t["status"]) for t in traces] == [("budget", "unavailable")]

    with SessionLocal() as db:
        db.execute(update(AITrace).where(AITrace.user_id == user_id)
                   .values(started_at=datetime.now(timezone.utc) - timedelta(days=30)))
        db.commit()
    tracing.purge_old_traces()
    assert tracing.get_traces(user_id=user_id) == []


def test_expired_cache_entries_are_not_served_and_get_deleted():
    user_id, _ = new_user()
    params = {"location": None, "user_id": user_id}
    cache.set_cached("health_insights", params, {"data": {"x": 1}}, ttl=-1)
    assert cache.get_cached("health_insights", params) is None
    assert cache.purge_expired() >= 1


# --- H10: stored results per location ------------------------------------------------

def test_stored_results_are_kept_per_location():
    user_id, headers = new_user()
    with SessionLocal() as db:
        widget_results.store_result(db, user_id, "parties", ok({"events": [], "city": "Berlin"}),
                                    location="Berlin", create=True)
        widget_results.store_result(db, user_id, "parties", ok({"events": [], "city": "Hamburg"}),
                                    location="Hamburg", create=True)
    hamburg = client.get("/api/widgets/parties/data?location=hamburg", headers=headers).json()
    berlin = client.get("/api/widgets/parties/data?location=Berlin", headers=headers).json()
    assert hamburg["data"]["city"] == "Hamburg"
    assert berlin["data"]["city"] == "Berlin"


def test_results_without_location_ignore_the_location():
    user_id, headers = new_user()
    with SessionLocal() as db:
        widget_results.store_result(db, user_id, "health_insights", ok({"insights": ["x"]}), create=True)
    body = client.get("/api/widgets/health_insights/data?location=Hamburg", headers=headers).json()
    assert body["data"] == {"insights": ["x"]}


# --- Bug: the goal_completed action crashed with a 500 ----------------------------------

def test_goal_completed_action_creates_a_notification():
    user_id, headers = new_user()
    response = client.post("/api/widgets/steps_tracker/action",
                           json={"action": "goal_completed"}, headers=headers)
    assert response.status_code == 200
    with SessionLocal() as db:
        notification = db.query(Notification).filter_by(user_id=user_id).one()
    assert notification.type == "tracker_goal"
    assert notification.data["widget_id"] == "steps_tracker"


# --- M15: routes without awaits run in the thread pool -----------------------------------

@pytest.mark.parametrize("module", [auth, dashboard, notifications, tracker])
def test_routes_that_use_the_database_are_not_coroutines(module):
    routes = [r for r in app.routes if getattr(r, "endpoint", None) and r.endpoint.__module__ == module.__name__]
    assert routes
    blocking = [r.path for r in routes if inspect.iscoroutinefunction(r.endpoint)]
    assert blocking == []
