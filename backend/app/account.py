"""Delete an account with all its data (GDPR Art. 17).

The user's data key is deleted as well, so encrypted copies of their data
in backups can no longer be read (crypto-shredding).
"""
from sqlalchemy import delete
from sqlalchemy.orm import Session

from app import crypto
from app.models import (
    AICacheEntry, AIJob, AITrace, AIUsage, Dashboard, DeviceToken, Notification,
    NotificationPreferences, PushNotificationLog, RefreshToken, TrackerEntry, User,
    WidgetInstance, WidgetSchedule,
)

# Order matters: push logs point to device tokens
_USER_TABLES = (
    PushNotificationLog, DeviceToken, Notification, NotificationPreferences,
    TrackerEntry, WidgetInstance, Dashboard, WidgetSchedule, RefreshToken,
    AICacheEntry, AIJob, AITrace, AIUsage,
)


def delete_account(db: Session, user_id: int) -> None:
    """Delete the user, all their rows and their data key (committed)."""
    for model in _USER_TABLES:
        db.execute(delete(model).where(model.user_id == user_id))
    crypto.delete_user_key(db, user_id)
    db.execute(delete(User).where(User.id == user_id))
    db.commit()
