import secrets
from datetime import datetime, timezone

from sqlalchemy import (
    Boolean, Column, Date, DateTime, ForeignKey, Index, Integer, JSON, String,
    Text, UniqueConstraint, create_engine, event,
)
from sqlalchemy.orm import declarative_base, relationship, sessionmaker

from app.config import settings

Base = declarative_base()


def database_url(url: str) -> str:
    """Use the psycopg 3 driver for plain postgres:// URLs."""
    for prefix in ("postgres://", "postgresql://"):
        if url.startswith(prefix):
            return "postgresql+psycopg://" + url[len(prefix):]
    return url


def make_engine(url: str):
    url = database_url(url)
    if url.startswith("sqlite"):
        # Routes run in a thread pool and background work in worker
        # threads, so one SQLite connection may be used by several threads.
        return create_engine(url, connect_args={"check_same_thread": False, "timeout": 30})
    return create_engine(url, pool_pre_ping=True)


engine = make_engine(settings.DATABASE_URL)
SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False)


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def utcnow() -> datetime:
    return datetime.now(timezone.utc)


def as_utc(value: datetime) -> datetime:
    """SQLite returns naive datetimes; they are stored as UTC."""
    if value.tzinfo is None:
        return value.replace(tzinfo=timezone.utc)
    return value.astimezone(timezone.utc)


__all__ = [
    "Base", "engine", "SessionLocal", "get_db", "utcnow", "as_utc",
    "User", "Dashboard", "WidgetInstance", "TrackerEntry",
    "DeviceToken", "Notification", "PushNotificationLog", "NotificationPreferences",
    "UserKey", "RefreshToken", "AICacheEntry", "AIUsage", "AITrace", "AIJob",
    "WidgetSchedule",
]


def _first_token_version() -> int:
    """A random start, so a token of a deleted account never matches a new
    account that gets the same ID (SQLite reuses IDs, R2-H4). Below 2**30,
    so logging out everywhere can raise it many times within an integer."""
    return secrets.randbelow(2**30)


class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    email = Column(String, unique=True, index=True, nullable=False)
    password_hash = Column(String, nullable=False)
    name = Column(String, nullable=False)
    created_at = Column(DateTime(timezone=True), default=utcnow)
    # Raising it ends every session of the user at once (access tokens carry it)
    token_version = Column(Integer, nullable=False, default=_first_token_version, server_default="0")
    dashboards = relationship("Dashboard", back_populates="user", cascade="all, delete-orphan")
    tracker_entries = relationship("TrackerEntry", back_populates="user", cascade="all, delete-orphan")
    device_tokens = relationship("DeviceToken", back_populates="user", cascade="all, delete-orphan")
    notifications = relationship("Notification", back_populates="user", cascade="all, delete-orphan")
    push_logs = relationship("PushNotificationLog", back_populates="user", cascade="all, delete-orphan")
    notification_preferences = relationship("NotificationPreferences", back_populates="user", uselist=False, cascade="all, delete-orphan")


class Dashboard(Base):
    __tablename__ = "dashboards"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    name = Column(String, nullable=False)
    layout = Column(JSON, default={})
    created_at = Column(DateTime(timezone=True), default=utcnow)
    # Dashboards that the app syncs are found by this key ("default")
    sync_key = Column(String(100), nullable=True)
    updated_at = Column(DateTime(timezone=True), default=utcnow, onupdate=utcnow)
    # Raised on every sync; a sync only writes if nobody else wrote meanwhile
    version = Column(Integer, nullable=False, default=0, server_default="0")
    user = relationship("User", back_populates="dashboards")
    __table_args__ = (UniqueConstraint("user_id", "sync_key", name="uq_dashboards_user_sync_key"),)


class WidgetInstance(Base):
    """The last valid AI result for a widget type and its parameters.

    `params_key` identifies the parameters (such as the location), so two
    widgets of the same type for different cities keep separate results.
    `payload` is the result, encrypted with the user's data key.
    """
    __tablename__ = "widget_instances"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    widget_type = Column(String, nullable=False)
    size = Column(String, default="M")
    config = Column(JSON, default={})
    params_key = Column(String(64), nullable=True, index=True)
    payload = Column(Text, nullable=True)
    generated_at = Column(DateTime(timezone=True))
    expires_at = Column(DateTime(timezone=True))
    user = relationship("User")


class TrackerEntry(Base):
    """A tracker entry. Value, unit, note and meal name are in `payload`,
    encrypted with the user's data key (see app/crypto.py)."""
    __tablename__ = "tracker_entries"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    tracker_type = Column(String, nullable=False)
    timestamp = Column(DateTime(timezone=True), default=utcnow)
    payload = Column(Text, nullable=False)
    user = relationship("User", back_populates="tracker_entries")
    __table_args__ = (
        Index("ix_tracker_entries_user_type_time", "user_id", "tracker_type", "timestamp"),
    )


# Push notification models
class DeviceToken(Base):
    """FCM device token for push notifications."""
    __tablename__ = "device_tokens"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    token = Column(String, unique=True, index=True, nullable=False)
    platform = Column(String, default="unknown")  # android, ios, web
    registered_at = Column(DateTime(timezone=True), default=utcnow)
    last_used_at = Column(DateTime(timezone=True))
    active = Column(Boolean, default=True)
    user = relationship("User", back_populates="device_tokens")


class Notification(Base):
    """Stored notification for a user."""
    __tablename__ = "notifications"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    type = Column(String, nullable=False)  # weather_alert, party_reminder, tracker_goal, etc.
    title = Column(String, nullable=False)
    message = Column(String, nullable=False)
    data = Column(JSON, default={})
    read = Column(Boolean, default=False)
    created_at = Column(DateTime(timezone=True), default=utcnow)
    user = relationship("User", back_populates="notifications")


class PushNotificationLog(Base):
    """History of push notifications sent via FCM."""
    __tablename__ = "push_notification_logs"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=True, index=True)
    device_token_id = Column(Integer, ForeignKey("device_tokens.id"), nullable=True)
    type = Column(String, nullable=False)
    title = Column(String, nullable=False)
    message = Column(String, nullable=False)
    data = Column(JSON, default={})
    status = Column(String, default="sent")  # sent, failed, delivered
    fcm_message_id = Column(String)
    error = Column(String)
    sent_at = Column(DateTime(timezone=True), default=utcnow)
    user = relationship("User", back_populates="push_logs")


class NotificationPreferences(Base):
    """User notification preferences."""
    __tablename__ = "notification_preferences"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), unique=True, nullable=False, index=True)
    weather_warnings = Column(Boolean, default=True)
    goal_achievements = Column(Boolean, default=True)
    data_refreshes = Column(Boolean, default=False)
    ai_insights = Column(Boolean, default=True)
    email_notifications = Column(Boolean, default=False)
    push_notifications = Column(Boolean, default=True)
    user = relationship("User", back_populates="notification_preferences")


# --- Keys and sessions -------------------------------------------------------

class UserKey(Base):
    """The user's data key, encrypted ("wrapped") with a master key.

    Deleting this row makes the user's encrypted data unreadable, also in
    backups (crypto-shredding).
    """
    __tablename__ = "user_keys"
    user_id = Column(Integer, ForeignKey("users.id"), primary_key=True)
    wrapped_key = Column(Text, nullable=False)
    master_key_id = Column(String(64), nullable=False)
    created_at = Column(DateTime(timezone=True), default=utcnow)
    rotated_at = Column(DateTime(timezone=True))


class RefreshToken(Base):
    """A refresh token. Only its SHA-256 hash is stored.

    Every refresh replaces the token with a new one of the same family.
    Using a replaced token again revokes the whole family (token theft).
    """
    __tablename__ = "refresh_tokens"
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    token_hash = Column(String(64), nullable=False, unique=True)
    family_id = Column(String(32), nullable=False, index=True)
    created_at = Column(DateTime(timezone=True), default=utcnow)
    expires_at = Column(DateTime(timezone=True), nullable=False)
    used_at = Column(DateTime(timezone=True))
    revoked_at = Column(DateTime(timezone=True))


# --- AI state that must survive restarts and work with several instances -----

class AICacheEntry(Base):
    """Cached AI result. Personal entries are encrypted with the user's key;
    shared entries (weather by location) have no user and are plain JSON."""
    __tablename__ = "ai_cache"
    key = Column(String(200), primary_key=True)
    widget_id = Column(String(100), nullable=False, index=True)
    user_id = Column(Integer, nullable=True, index=True)
    payload = Column(Text, nullable=False)
    expires_at = Column(DateTime(timezone=True), nullable=False, index=True)
    created_at = Column(DateTime(timezone=True), default=utcnow)


class AIUsage(Base):
    """Tokens and requests per user and day (UTC), for the daily budget."""
    __tablename__ = "ai_usage"
    user_id = Column(Integer, primary_key=True)
    day = Column(Date, primary_key=True)
    tokens = Column(Integer, nullable=False, default=0)
    requests = Column(Integer, nullable=False, default=0)


class AITrace(Base):
    """One pipeline run. Holds no personal data (only counts and statuses)."""
    __tablename__ = "ai_traces"
    id = Column(String(64), primary_key=True)
    user_id = Column(Integer, index=True)
    widget_id = Column(String(100), index=True)
    status = Column(String(20))
    steps = Column(JSON, default=list)
    tokens_used = Column(Integer, default=0)
    started_at = Column(DateTime(timezone=True), default=utcnow, index=True)
    completed_at = Column(DateTime(timezone=True))


class AIJob(Base):
    """A queued widget refresh. Workers claim pending jobs through the
    database, so a job runs once even with several backend instances."""
    __tablename__ = "ai_jobs"
    id = Column(String(36), primary_key=True)
    user_id = Column(Integer, nullable=False, index=True)
    widget_id = Column(String(100), nullable=False)
    params = Column(JSON, default=dict)
    status = Column(String(20), nullable=False, default="pending", index=True)
    # The pipeline result, encrypted with the user's key
    result = Column(Text)
    error = Column(String)
    attempts = Column(Integer, nullable=False, default=0)
    created_at = Column(DateTime(timezone=True), default=utcnow, index=True)
    started_at = Column(DateTime(timezone=True))
    completed_at = Column(DateTime(timezone=True))


class WidgetSchedule(Base):
    """Refresh a widget every `interval_minutes`. Due schedules queue a job."""
    __tablename__ = "widget_schedules"
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    widget_id = Column(String(100), nullable=False)
    params = Column(JSON, default=dict)
    interval_minutes = Column(Integer, nullable=False)
    next_run_at = Column(DateTime(timezone=True), nullable=False, index=True)
    last_run_at = Column(DateTime(timezone=True))
    __table_args__ = (UniqueConstraint("user_id", "widget_id", name="uq_widget_schedules_user_widget"),)


@event.listens_for(User, "after_insert")
def _create_user_key(mapper, connection, user):
    """Every new user gets a data key in the same transaction."""
    from app import crypto

    crypto.create_user_key(connection, user.id)
