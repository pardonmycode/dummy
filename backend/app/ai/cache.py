"""Cache for AI results, stored in the database.

The database is shared by all backend instances and survives restarts.
Public widgets (weather) are cached per location and shared between users.
Every other widget is cached per user and encrypted with the user's key.
"""
import hashlib
import json
import logging
from datetime import datetime, timedelta, timezone
from typing import Dict, Optional

from sqlalchemy import delete, func, select
from sqlalchemy.exc import IntegrityError

from app import crypto
from app.models import AICacheEntry, SessionLocal, as_utc

logger = logging.getLogger(__name__)

# Widgets whose data depends only on the location, never on the user.
# Only these may share a cache entry between users, so the AI cost grows
# with the number of cities, not of users. Everything else (trackers,
# health insights, meal suggestions...) is cached per user.
SHARED_WIDGETS = frozenset({"weather", "weather_summary", "parties", "party_recommendations"})


def _now() -> datetime:
    return datetime.now(timezone.utc)


def get_shared_cache_key(widget_id: str, location: Optional[str] = None) -> str:
    """Cache key without the user, for location-based widgets."""
    params = {"widget_id": widget_id}
    if location:
        params["location"] = location.lower().strip()
    params_str = json.dumps(params, sort_keys=True)
    return f"shared:{widget_id}:{hashlib.md5(params_str.encode()).hexdigest()}"


def get_cache_key(widget_id: str, params: Dict) -> str:
    """Cache key from widget ID and parameters (including the user)."""
    params_str = json.dumps(params, sort_keys=True)
    return f"{widget_id}:{hashlib.md5(params_str.encode()).hexdigest()}"


def _is_shared(widget_id: str) -> bool:
    return widget_id in SHARED_WIDGETS


def _entry(widget_id: str, params: Dict):
    """(key, user_id) for the entry, or None if it must not be cached."""
    if _is_shared(widget_id):
        return get_shared_cache_key(widget_id, params.get("location")), None
    user_id = params.get("user_id")
    if not user_id:
        return None
    return get_cache_key(widget_id, params), user_id


def get_cached(widget_id: str, params: Dict) -> Optional[Dict]:
    """The cached result if it has not expired."""
    entry = _entry(widget_id, params)
    if entry is None:
        return None
    key, user_id = entry
    with SessionLocal() as db:
        row = db.get(AICacheEntry, key)
        if row is None or as_utc(row.expires_at) <= _now():
            return None
        if user_id is None:
            return json.loads(row.payload)
        try:
            return crypto.decrypt_for(db, user_id, row.payload)
        except crypto.DataUnreadable:
            return None


def set_cached(widget_id: str, params: Dict, data: Dict, ttl: int = 300) -> None:
    """Cache a result for `ttl` seconds (shared for public widgets, else per user)."""
    entry = _entry(widget_id, params)
    if entry is None:
        return
    key, user_id = entry
    now = _now()
    with SessionLocal() as db:
        try:
            payload = json.dumps(data) if user_id is None else crypto.encrypt_for(db, user_id, data)
        except crypto.DataUnreadable:
            return  # the user was deleted meanwhile
        row = db.get(AICacheEntry, key)
        if row is None:
            row = AICacheEntry(key=key, widget_id=widget_id, user_id=user_id)
            db.add(row)
        row.payload = payload
        row.created_at = now
        row.expires_at = now + timedelta(seconds=ttl)
        try:
            db.commit()
        except IntegrityError:
            # Another instance cached the same key at the same moment
            db.rollback()


def clear_cache(widget_id: Optional[str] = None) -> None:
    """Clear the cache for a widget, or all of it."""
    statement = delete(AICacheEntry)
    if widget_id:
        statement = statement.where(AICacheEntry.widget_id == widget_id)
    with SessionLocal() as db:
        db.execute(statement)
        db.commit()


def purge_expired() -> int:
    """Delete expired entries. Returns how many were deleted."""
    with SessionLocal() as db:
        result = db.execute(delete(AICacheEntry).where(AICacheEntry.expires_at <= _now()))
        db.commit()
        return result.rowcount or 0


def get_cache_stats() -> Dict:
    with SessionLocal() as db:
        total = db.scalar(select(func.count()).select_from(AICacheEntry)) or 0
        active = db.scalar(
            select(func.count()).select_from(AICacheEntry).where(AICacheEntry.expires_at > _now())
        ) or 0
    return {"total": total, "active": active, "expired": total - active}
