"""Tracker entries, stored encrypted with the user's data key.

Only user, tracker type and time are stored in clear text, because the
queries filter by them. Value, unit, note and meal name are encrypted.
"""
import logging
import math
from datetime import datetime, timezone
from typing import Dict, List, Optional

from sqlalchemy.orm import Session

from app import crypto
from app.models import TrackerEntry, as_utc

logger = logging.getLogger(__name__)

# Trackers whose entries the backend stores (also the API path names), with
# the one unit each accepts. The app uses the same units.
TRACKER_UNITS = {
    "protein": "g",
    "carbs": "g",
    "fat": "g",
    "calories": "kcal",
    "fiber": "g",
    "sugar": "g",
    "caffeine": "mg",
    "water": "ml",
}
TRACKER_TYPES = tuple(TRACKER_UNITS)


def add_entry(
    db: Session,
    user_id: int,
    tracker_type: str,
    value: float,
    unit: str,
    timestamp: Optional[datetime] = None,
    note: Optional[str] = None,
    meal_name: Optional[str] = None,
) -> TrackerEntry:
    """Add an entry (not committed). A naive timestamp counts as UTC."""
    timestamp = as_utc(timestamp or datetime.now(timezone.utc))
    payload = crypto.encrypt_for(db, user_id, {
        "value": value, "unit": unit, "note": note, "meal_name": meal_name,
    })
    entry = TrackerEntry(
        user_id=user_id, tracker_type=tracker_type, timestamp=timestamp, payload=payload,
    )
    db.add(entry)
    return entry


def entry_dict(db: Session, entry: TrackerEntry) -> Dict:
    """The entry with its decrypted fields."""
    fields = crypto.decrypt_for(db, entry.user_id, entry.payload)
    return {
        "id": entry.id,
        "user_id": entry.user_id,
        "tracker_type": entry.tracker_type,
        "timestamp": as_utc(entry.timestamp),
        "value": fields.get("value"),
        "unit": fields.get("unit"),
        "note": fields.get("note"),
        "meal_name": fields.get("meal_name"),
    }


def list_entries(
    db: Session, user_id: int, tracker_type: str, since: Optional[datetime] = None,
) -> List[Dict]:
    """The user's entries of one tracker, newest first.

    Entries without a finite number (stored before values were checked)
    are left out: JSON cannot carry them, so one would break every read.
    """
    query = db.query(TrackerEntry).filter(
        TrackerEntry.user_id == user_id,
        TrackerEntry.tracker_type == tracker_type,
    )
    if since is not None:
        query = query.filter(TrackerEntry.timestamp >= since)
    entries = []
    for row in query.order_by(TrackerEntry.timestamp.desc()).all():
        entry = entry_dict(db, row)
        value = entry["value"]
        if not isinstance(value, (int, float)) or isinstance(value, bool) or not math.isfinite(value):
            logger.warning("Skipping tracker entry %s without a finite value", row.id)
            continue
        entries.append(entry)
    return entries
