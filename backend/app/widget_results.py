"""The last valid AI result per user, widget type and parameters.

Results are encrypted with the user's data key. They are keyed by their
parameters (the location), so two widgets of the same type for different
cities never show each other's data.
"""
import hashlib
import json
import logging
from datetime import datetime, timezone
from typing import Dict, Optional

from sqlalchemy.orm import Session

from app import crypto
from app.models import WidgetInstance

logger = logging.getLogger(__name__)


# Only these widgets depend on the location; for all others it is ignored
LOCATION_WIDGETS = frozenset({"weather", "weather_summary", "parties", "party_recommendations"})


def params_key(widget_type: str, location: Optional[str] = None) -> str:
    """Stable key for the parameters a result depends on."""
    if widget_type not in LOCATION_WIDGETS:
        location = None
    params = {"location": location.strip().lower() if location else None}
    return hashlib.sha256(json.dumps(params, sort_keys=True).encode()).hexdigest()


def _find(db: Session, user_id: int, widget_type: str, location: Optional[str]):
    return db.query(WidgetInstance).filter(
        WidgetInstance.user_id == user_id,
        WidgetInstance.widget_type == widget_type,
        WidgetInstance.params_key == params_key(widget_type, location),
    ).first()


def has_result(db: Session, user_id: int, widget_type: str, location: Optional[str] = None) -> bool:
    return _find(db, user_id, widget_type, location) is not None


def load_result(db: Session, user_id: int, widget_type: str, location: Optional[str] = None) -> Optional[Dict]:
    """The stored result, or None if there is none or it cannot be read."""
    row = _find(db, user_id, widget_type, location)
    if row is None or not row.payload:
        return None
    try:
        result = crypto.decrypt_for(db, user_id, row.payload)
    except crypto.DataUnreadable:
        logger.warning("Stored %s result of user %s cannot be decrypted", widget_type, user_id)
        return None
    return result if isinstance(result, dict) and isinstance(result.get("data"), dict) else None


def store_result(
    db: Session,
    user_id: int,
    widget_type: str,
    result,
    location: Optional[str] = None,
    create: bool = False,
) -> bool:
    """Save a pipeline result, but only if it holds valid data.

    An error or "unavailable" result never replaces the last valid data.
    Without `create`, only an existing result is replaced.
    Returns True if the result was saved (and committed).
    """
    from app.ai.pipeline import is_valid_result

    if not is_valid_result(result):
        logger.info("Not storing %s result for %s", (result or {}).get("status"), widget_type)
        return False
    row = _find(db, user_id, widget_type, location)
    if row is None and not create:
        return False
    try:
        payload = crypto.encrypt_for(db, user_id, result)
    except crypto.DataUnreadable:
        logger.info("Not storing %s result: user %s has no data key", widget_type, user_id)
        return False
    if row is None:
        row = WidgetInstance(user_id=user_id, widget_type=widget_type, params_key=params_key(widget_type, location))
        db.add(row)
    row.payload = payload
    row.generated_at = datetime.now(timezone.utc)
    db.commit()
    return True
