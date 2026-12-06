import logging
from apscheduler.schedulers.asyncio import AsyncIOScheduler
from app.models import get_db
from app.ai.pipeline import run_widget_pipeline

logger = logging.getLogger(__name__)

scheduler = AsyncIOScheduler()

# Each scheduled refresh can call the AI, so cap them per user
MAX_SCHEDULES_PER_USER = 10


class ScheduleLimitReached(Exception):
    pass


def store_widget_result(db, user_id: int, widget_id: str, result, create: bool = False) -> bool:
    """Save a pipeline result, but only if it holds valid data.

    An error or "unavailable" result never replaces the last valid data.
    Returns True if the result was saved.
    """
    from app.ai.pipeline import is_valid_result
    from app.models import WidgetInstance

    if not is_valid_result(result):
        logger.info("Not storing %s result for %s", (result or {}).get("status"), widget_id)
        return False
    widget = db.query(WidgetInstance).filter(
        WidgetInstance.user_id == user_id,
        WidgetInstance.widget_type == widget_id
    ).first()
    if widget:
        widget.data = result
    elif create:
        db.add(WidgetInstance(user_id=user_id, widget_type=widget_id, data=result))
    else:
        return False
    db.commit()
    return True

async def scheduled_widget_refresh(widget_id: str, user_id: int):
    """Scheduled refresh for a widget."""
    db = get_db().__next__()
    try:
        from app.models import WidgetInstance
        widget = db.query(WidgetInstance).filter(
            WidgetInstance.user_id == user_id,
            WidgetInstance.widget_type == widget_id
        ).first()
        
        if widget:
            data = await run_widget_pipeline(widget_id, {"user_id": user_id})
            store_widget_result(db, user_id, widget_id, data)
    except Exception as e:
        logger.error(f"Scheduled refresh error for {widget_id}: {e}")
    finally:
        db.close()

def schedule_widget_refresh(widget_id: str, user_id: str, interval_minutes: int = 30):
    """Schedule a widget to refresh periodically.

    Raises ScheduleLimitReached if the user already has
    MAX_SCHEDULES_PER_USER other schedules.
    """
    job_id = f"refresh_{user_id}_{widget_id}"
    prefix = f"refresh_{user_id}_"
    others = [j for j in scheduler.get_jobs() if j.id.startswith(prefix) and j.id != job_id]
    if len(others) >= MAX_SCHEDULES_PER_USER:
        raise ScheduleLimitReached(f"At most {MAX_SCHEDULES_PER_USER} scheduled widgets per user")
    scheduler.add_job(
        scheduled_widget_refresh,
        'interval',
        minutes=interval_minutes,
        args=[widget_id, int(user_id)],
        id=job_id,
        replace_existing=True
    )

def start_scheduler():
    scheduler.start()

def shutdown_scheduler():
    scheduler.shutdown()