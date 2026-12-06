"""Limits on what one user can send and store (R2-M6, R2-M7, R2-L2, R2-L7,
R2-L8, R2-L9)."""
import asyncio
import time
import uuid
from datetime import datetime, timedelta, timezone

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import func, select

from app import auth, push_notifications
from app.ai import job_queue as jobs
from app.api import dashboard, widgets
from app.auth import create_access_token, get_password_hash
from app.main import app
from app.models import AIJob, Dashboard, DeviceToken, PushNotificationLog, SessionLocal, User

client = TestClient(app)


def new_user(password_hash="x"):
    with SessionLocal() as db:
        user = User(email=f"{uuid.uuid4().hex}@example.com", password_hash=password_hash, name="Test")
        db.add(user)
        db.commit()
        token = create_access_token({"sub": str(user.id), "ver": user.token_version})
        return user.id, user.email, {"Authorization": f"Bearer {token}"}


# --- R2-M6: body size, number of dashboards, text lengths ------------------------

def test_a_large_body_is_refused_before_it_reaches_a_route():
    _, _, headers = new_user()
    big = {"layout": {"name": "x", "blob": "a" * 1_100_000}}
    response = client.post("/api/dashboard/sync", json=big, headers=headers)
    assert response.status_code == 413


def test_a_large_body_without_content_length_is_refused():
    _, _, headers = new_user()

    def chunks():
        for _ in range(30):
            yield b"a" * 50_000

    response = client.post("/api/dashboard/sync", content=chunks(),
                           headers={**headers, "Content-Type": "application/json"})
    assert response.status_code == 413


def test_a_small_body_without_content_length_still_works():
    _, _, headers = new_user()

    def chunks():
        yield b'{"dashboards": [{"sync_key": "chunked", '
        yield b'"widgets": [{"id": "w1", "widgetType": "tasks"}]}]}'

    response = client.post("/api/dashboard/sync", content=chunks(),
                           headers={**headers, "Content-Type": "application/json"})
    assert response.status_code == 200
    assert response.json()["dashboards"][0]["widgets"][0]["id"] == "w1"


def test_normal_requests_pass_the_size_limit():
    _, _, headers = new_user()
    widgets_ = [{"id": f"w{i}", "widgetType": "tasks", "config": {"note": "x" * 100}} for i in range(400)]
    response = client.post("/api/dashboard/sync", json={"dashboards": [{"widgets": widgets_}]}, headers=headers)
    assert response.status_code == 200


def test_a_user_has_at_most_max_dashboards(monkeypatch):
    monkeypatch.setattr(dashboard, "MAX_DASHBOARDS_PER_USER", 3)
    _, _, headers = new_user()
    for i in range(3):
        assert client.post("/api/dashboard/", json={"name": f"D{i}"}, headers=headers).status_code == 200
    assert client.post("/api/dashboard/", json={"name": "zu viel"}, headers=headers).status_code == 409
    sync = {"dashboards": [{"sync_key": "neu", "widgets": []}]}
    assert client.post("/api/dashboard/sync", json=sync, headers=headers).status_code == 409


@pytest.mark.parametrize("body", [
    {"name": ""}, {"name": "x" * 201}, {"name": "ok", "layout": {"widgets": []}},
])
def test_dashboard_names_are_checked_and_widgets_come_only_with_sync(body):
    _, _, headers = new_user()
    assert client.post("/api/dashboard/", json=body, headers=headers).status_code == 422


# --- R2-L8: the old dashboard routes do not bypass the sync ----------------------

def test_renaming_raises_the_version_and_layouts_cannot_be_replaced():
    _, _, headers = new_user()
    synced = client.post("/api/dashboard/sync", json={"dashboards": [
        {"sync_key": "main", "widgets": [{"id": "w1", "widgetType": "tasks"}]}]}, headers=headers).json()
    dashboard_id = synced["dashboards"][0]["id"]
    with SessionLocal() as db:
        before = db.get(Dashboard, dashboard_id).version

    assert client.put(f"/api/dashboard/{dashboard_id}", json={"name": "Neu"}, headers=headers).status_code == 200
    replace = {"name": "Neu", "layout": {"widgets": [{"widget_type": "weather"}]}}
    assert client.put(f"/api/dashboard/{dashboard_id}", json=replace, headers=headers).status_code == 422
    with SessionLocal() as db:
        row = db.get(Dashboard, dashboard_id)
        assert row.version == before + 1
        assert row.name == "Neu"
    widgets_ = client.get("/api/dashboard/sync", headers=headers).json()["dashboards"][0]["widgets"]
    assert [w["id"] for w in widgets_] == ["w1"]


@pytest.mark.parametrize("method, path", [
    ("post", "/api/dashboard/import"), ("post", "/api/dashboard/templates/morgen/apply?dashboard_id=1"),
])
def test_layout_writes_outside_the_sync_are_gone(method, path):
    _, _, headers = new_user()
    response = getattr(client, method)(path, json={"layout": {"name": 5}}, headers=headers)
    assert response.status_code in (404, 405)


# --- R2-M7: demo notifications only in development ------------------------------

DEMO_ROUTES = ["/push/weather-alert", "/push/party-reminder", "/push/tracker-goal", "/push/ai-insight"]


@pytest.mark.parametrize("route", DEMO_ROUTES + ["/push", "/trigger"])
@pytest.mark.parametrize("env", [{"DEV_ENDPOINTS": ""}, {"DEV_ENDPOINTS": "1", "ENVIRONMENT": "production"}])
def test_demo_notifications_need_dev_endpoints(monkeypatch, route, env):
    for name, value in env.items():
        monkeypatch.setenv(name, value)
    _, _, headers = new_user()
    body = {"type": "weather_alert", "title": "Sturm", "message": "Erfunden"}
    response = client.post(f"/api/notifications{route}", json=body, headers=headers)
    assert response.status_code == 404
    assert client.get("/api/notifications", headers=headers).json()["notifications"] == []


def test_dev_oauth_is_off_in_production(monkeypatch):
    monkeypatch.setenv("DEV_OAUTH", "1")
    monkeypatch.setenv("ENVIRONMENT", "production")
    response = client.post("/api/auth/oauth/google", json={"provider": "google", "token": "abcdefgh"})
    assert response.status_code == 501


# --- R2-L7: notification fields, push logs, the mock FCM memory -----------------

@pytest.mark.parametrize("body", [
    {"token": "t" * 513, "platform": "android"},
    {"token": "", "platform": "android"},
    {"token": "ok", "platform": "p" * 21},
])
def test_device_token_fields_are_limited(body):
    _, _, headers = new_user()
    assert client.post("/api/notifications/device-tokens", json=body, headers=headers).status_code == 422


@pytest.mark.parametrize("field, length", [("type", 51), ("title", 201), ("message", 2001)])
def test_notification_fields_are_limited(field, length):
    _, _, headers = new_user()
    body = {"type": "weather_alert", "title": "t", "message": "m", field: "x" * length}
    assert client.post("/api/notifications/trigger", json=body, headers=headers).status_code == 422


def test_old_push_logs_are_deleted():
    user_id, _, _ = new_user()
    old = datetime.now(timezone.utc) - timedelta(days=push_notifications.PUSH_LOG_RETENTION_DAYS + 1)
    with SessionLocal() as db:
        db.add_all([
            PushNotificationLog(user_id=user_id, type="x", title="alt", message="m", status="sent", sent_at=old),
            PushNotificationLog(user_id=user_id, type="x", title="neu", message="m", status="sent"),
        ])
        db.commit()
    push_notifications.purge_old_push_logs()
    with SessionLocal() as db:
        titles = db.scalars(select(PushNotificationLog.title).where(PushNotificationLog.user_id == user_id)).all()
    assert titles == ["neu"]


def test_the_mock_fcm_service_keeps_only_the_last_messages():
    service = push_notifications.FCMService()
    for i in range(push_notifications.MAX_KEPT_MESSAGES + 5):
        service.send(push_notifications.build_notification_message(
            token="t", title=f"n{i}", body="b", notification_type="weather_alert"))
    assert service.get_sent_count() == push_notifications.MAX_KEPT_MESSAGES


def test_device_tokens_are_stored_once():
    user_id, _, headers = new_user()
    for _ in range(3):
        client.post("/api/notifications/device-tokens", json={"token": "same", "platform": "ios"}, headers=headers)
    with SessionLocal() as db:
        assert db.scalar(select(func.count()).select_from(DeviceToken).where(DeviceToken.user_id == user_id)) == 1


# --- R2-L2: login ----------------------------------------------------------------

def test_an_unknown_email_costs_a_password_check_too(monkeypatch):
    checked = []
    real = auth.verify_password
    monkeypatch.setattr(auth, "verify_password", lambda plain, hashed: checked.append(hashed) or real(plain, hashed))
    _, oauth_email, _ = new_user(password_hash="!")

    for email in (f"{uuid.uuid4().hex}@example.com", oauth_email):
        response = client.post("/api/auth/login", json={"email": email, "password": "irgendwas-langes"})
        assert response.status_code == 401
    assert checked == [auth._dummy_hash()] * 2
    assert checked[0].startswith("$2")


@pytest.mark.parametrize("password, status", [
    ("ä" * 36, 200),   # 72 bytes
    ("ä" * 37, 422),   # 74 bytes
    ("a" * 73, 422),
])
def test_passwords_fit_bcrypt(password, status):
    body = {"email": f"{uuid.uuid4().hex}@example.com", "password": password, "name": "N"}
    assert client.post("/api/auth/register", json=body).status_code == status


def test_a_long_name_is_refused():
    body = {"email": f"{uuid.uuid4().hex}@example.com", "password": "richtig-lang", "name": "n" * 101}
    assert client.post("/api/auth/register", json=body).status_code == 422


def test_login_still_works():
    password = "richtig-langes-passwort"
    _, email, _ = new_user(password_hash=get_password_hash(password))
    assert client.post("/api/auth/login", json={"email": email, "password": password}).status_code == 200
    assert client.post("/api/auth/login", json={"email": email, "password": "falsch-falsch"}).status_code == 401


# --- R2-L9: job details -----------------------------------------------------------

def test_job_stats_show_only_the_users_own_jobs():
    user_id, _, headers = new_user()
    other, _, _ = new_user()
    with SessionLocal() as db:
        for owner in (user_id, other, other):
            jobs.enqueue(db, "health_insights", owner)
        db.commit()
    stats = client.get("/api/widgets/jobs/stats", headers=headers).json()
    assert stats == {"active_jobs": 1, "max_active_jobs": widgets.MAX_ACTIVE_JOBS_PER_USER}


def test_parallel_submits_cannot_pass_the_job_limit(monkeypatch):
    user_id, _, _ = new_user()
    queue = jobs.JobQueue()
    real_enqueue = jobs.enqueue

    def slow_enqueue(*args, **kwargs):
        # Between counting and inserting: without a lock, all requests
        # would have counted 0 by now
        time.sleep(0.05)
        return real_enqueue(*args, **kwargs)

    monkeypatch.setattr(jobs, "enqueue", slow_enqueue)

    async def submit_many():
        async def one():
            try:
                return await queue.submit("health_insights", user_id, max_active=2)
            except jobs.TooManyJobs:
                return None
        return await asyncio.gather(*(one() for _ in range(6)))

    results = asyncio.run(submit_many())
    assert sum(r is not None for r in results) == 2
    with SessionLocal() as db:
        assert db.scalar(select(func.count()).select_from(AIJob).where(AIJob.user_id == user_id)) == 2


def test_the_job_route_answers_429_at_the_limit(monkeypatch):
    monkeypatch.setattr(widgets, "MAX_ACTIVE_JOBS_PER_USER", 1)
    _, _, headers = new_user()
    assert client.post("/api/widgets/jobs/health_insights", headers=headers).status_code == 200
    assert client.post("/api/widgets/jobs/health_insights", headers=headers).status_code == 429


# --- R2-M11: behind a proxy, each client has its own login limit -----------------

def test_behind_a_proxy_failed_logins_lock_out_only_that_client():
    """Run like `uvicorn --proxy-headers --forwarded-allow-ips=<proxy>` (README)."""
    from uvicorn.middleware.proxy_headers import ProxyHeadersMiddleware

    behind_proxy = TestClient(ProxyHeadersMiddleware(app, trusted_hosts=["testclient"]))
    wrong = {"email": "niemand@example.com", "password": "falsch-falsch"}

    def login(address):
        return behind_proxy.post("/api/auth/login", json=wrong, headers={"X-Forwarded-For": address})

    assert [login("203.0.113.1").status_code for _ in range(5)] == [401] * 5
    assert login("203.0.113.1").status_code == 429
    assert login("203.0.113.2").status_code == 401
