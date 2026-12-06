import asyncio
import json
import logging
from datetime import datetime, timedelta, timezone
from typing import Optional

from fastapi import APIRouter, HTTPException, Depends, BackgroundTasks, Query
from fastapi.concurrency import run_in_threadpool
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, Field, field_validator
from sqlalchemy.orm import Session

from app.models import SessionLocal, get_db
from app.api.tracker import TrackerType
from app.weather import LocationNotFound, WeatherError, get_weather_data
from app.auth import get_current_user
from app.ai.pipeline import has_ai_data, is_valid_result, no_ai_data_result, run_widget_pipeline
from app.ai import job_queue as jobs
from app.scheduler import (
    ScheduleLimitReached, list_schedules, schedule_widget_refresh, unschedule_widget_refresh,
)
from app import tracker_store, widget_results

logger = logging.getLogger(__name__)

router = APIRouter()

# Single source of truth for allowed widget types
ALLOWED_WIDGETS = frozenset({
    # Backend canonical names
    'weather_summary', 'party_recommendations', 'health_insights',
    'meal_suggestions', 'protein_tracker', 'carbs_tracker',
    'water_tracker', 'steps_tracker', 'sleep_tracker', 'weight_tracker',
    'body_fat_tracker', 'heart_rate_tracker', 'mood_tracker',
    'stress_tracker', 'screen_time_tracker', 'medications_tracker',
    'tasks', 'calendar', 'quick_notes', 'fat_tracker', 'calorie_tracker',
    'fiber_tracker', 'sugar_tracker', 'caffeine_tracker',
    'active_minutes_tracker', 'distance_tracker', 'custom_tracker',
    'budget', 'stocks', 'opnv', 'news', 'tagesbriefing',
    # Frontend aliases (mapped to canonical names in pipeline)
    'weather', 'parties', 'calories_tracker',
})

# Each job may call the AI; limit how many one user can queue at once
MAX_ACTIVE_JOBS_PER_USER = 5

LocationQuery = Query(None, min_length=1, max_length=100)


class ScheduleRequest(BaseModel):
    # Every refresh can call the AI, so keep the interval reasonable
    interval_minutes: int = Field(30, ge=15, le=1440)
    location: Optional[str] = Field(None, min_length=1, max_length=100)


class ActionRequest(BaseModel):
    action: str = Field(..., min_length=1, max_length=100)
    data: Optional[dict] = None


class WidgetIdRequest(BaseModel):
    """Request model with validated widget_id."""
    widget_id: str = Field(..., min_length=1, max_length=100, pattern=r'^[a-zA-Z0-9_-]+$')

    @field_validator('widget_id')
    @classmethod
    def validate_widget_id(cls, v):
        """Validate widget_id is a known type or matches the pattern."""
        if v not in ALLOWED_WIDGETS:
            raise ValueError(f"Unknown widget type: {v}")
        return v


def validate_widget_type(widget_id: str) -> None:
    """Validate widget_id is a known type."""
    if widget_id not in ALLOWED_WIDGETS:
        raise HTTPException(
            status_code=400,
            detail=f"Unknown widget type: {widget_id}"
        )


# Tracker widgets whose data comes straight from the database
TRACKER_WIDGETS = {f"{t.value}_tracker": t for t in TrackerType}
TRACKER_WIDGETS["calorie_tracker"] = TrackerType.calories
TRACKER_HISTORY_DAYS = 365

# How long GET /data returns a stored AI result without asking the AI again
RESULT_FRESH_SECONDS = 15 * 60
RESULT_FRESH_SECONDS_BY_WIDGET = {"parties": 30 * 60, "party_recommendations": 30 * 60}


def _live_envelope(data: dict, source: str) -> dict:
    """Wrap live data in the format WidgetData.fromJson expects in the app."""
    return {
        "schemaVersion": 2,
        "data": data,
        "sources": [{"name": source}],
        "generatedAt": datetime.now(timezone.utc).isoformat(),
        "expiresAt": None,
        "status": "ok",
    }


def _tracker_data(user_id: int, tracker: TrackerType) -> dict:
    since = datetime.now(timezone.utc) - timedelta(days=TRACKER_HISTORY_DAYS)
    with SessionLocal() as db:
        entries = tracker_store.list_entries(db, user_id, tracker.value, since=since)
    return {
        "entries": [
            {
                "id": e["id"],
                "value": e["value"],
                "unit": e["unit"],
                "timestamp": e["timestamp"].isoformat(),
                "note": e["note"],
            }
            for e in entries
        ]
    }


def _load_result(user_id: int, widget_id: str, location: Optional[str]):
    with SessionLocal() as db:
        return widget_results.load_result(db, user_id, widget_id, location)


def _is_fresh(result: dict, widget_id: str) -> bool:
    try:
        generated = datetime.fromisoformat(result["generatedAt"])
    except (KeyError, TypeError, ValueError):
        return False
    if generated.tzinfo is None:
        generated = generated.replace(tzinfo=timezone.utc)
    age = datetime.now(timezone.utc) - generated
    return age.total_seconds() < RESULT_FRESH_SECONDS_BY_WIDGET.get(widget_id, RESULT_FRESH_SECONDS)


def _store_result(user_id: int, widget_id: str, result, location: Optional[str], create: bool) -> bool:
    """Store a result in its own session (callers run after the request ended)."""
    with SessionLocal() as db:
        return widget_results.store_result(db, user_id, widget_id, result, location=location, create=create)


@router.get("/{widget_id}/data")
async def get_widget_data(
    widget_id: str,
    location: str = Query("Berlin", min_length=1, max_length=100),
    user=Depends(get_current_user),
):
    """Return widget data. `data` is always an object, never plain text."""
    validate_widget_type(widget_id)

    if widget_id == "weather":
        try:
            return _live_envelope(await get_weather_data(location), "Open-Meteo")
        except LocationNotFound:
            raise HTTPException(status_code=404, detail="Location not found")
        except WeatherError as error:
            logger.warning("Weather request failed: %s", error)
            raise HTTPException(status_code=502, detail="Weather service unavailable")

    if widget_id in TRACKER_WIDGETS:
        data = await run_in_threadpool(_tracker_data, user.id, TRACKER_WIDGETS[widget_id])
        return _live_envelope(data, "Widgetly")

    # Widgets without a prompt have no AI data: no pipeline run, no trace
    if not has_ai_data(widget_id):
        return no_ai_data_result()

    # The last valid result for these parameters (H10: per location),
    # while it is fresh (R2-M2)
    stored = await run_in_threadpool(_load_result, user.id, widget_id, location)
    if stored is not None and _is_fresh(stored, widget_id):
        return stored

    result = await run_widget_pipeline(widget_id, {"user_id": user.id}, location=location)
    if is_valid_result(result):
        await run_in_threadpool(_store_result, user.id, widget_id, result, location, True)
        return result
    if stored is not None:
        # The AI failed: the last valid data is better than an error
        return {**stored, "status": "stale"}
    return result


@router.get("/{widget_id}/data/stream")
async def stream_widget_data(
    widget_id: str,
    location: Optional[str] = LocationQuery,
    user=Depends(get_current_user),
):
    """Stream widget data with SSE, sending progress events (loading, processing, complete)."""
    validate_widget_type(widget_id)
    user_id = user.id

    # Use a queue to communicate progress events from the pipeline
    event_queue = asyncio.Queue()

    async def on_progress(status, data):
        """Callback called by the pipeline with progress updates."""
        await event_queue.put({
            "status": status,
            "widget_id": widget_id,
            "data": data
        })

    async def run_pipeline():
        """Run the pipeline and signal completion."""
        try:
            result = await run_widget_pipeline(
                widget_id,
                {"user_id": user_id},
                location=location,
                on_progress=on_progress
            )
            # Store only valid data; an error keeps the last valid data
            await asyncio.to_thread(_store_result, user_id, widget_id, result, location, True)
            await event_queue.put({
                "status": "complete",
                "data": result
            })
        except Exception:
            logger.exception("Streaming %s failed", widget_id)
            await event_queue.put({
                "status": "error",
                "error": "Interner Fehler beim Laden der Daten"
            })
        finally:
            # Signal that we're done
            await event_queue.put(None)

    pipeline_task = asyncio.create_task(run_pipeline())

    async def generate():
        yield f"data: {json.dumps({'status': 'starting', 'widget_id': widget_id})}\n\n"
        try:
            while True:
                event = await event_queue.get()
                if event is None:
                    break
                yield f"data: {json.dumps(event)}\n\n"
        finally:
            if not pipeline_task.done():
                pipeline_task.cancel()

    return StreamingResponse(generate(), media_type="text/event-stream")


@router.post("/{widget_id}/refresh")
def refresh_widget(
    widget_id: str,
    background_tasks: BackgroundTasks,
    location: Optional[str] = LocationQuery,
    user=Depends(get_current_user)
):
    validate_widget_type(widget_id)
    background_tasks.add_task(refresh_widget_task, user.id, widget_id, location)
    return {"status": "refreshing", "widget_id": widget_id}


async def refresh_widget_task(user_id: int, widget_id: str, location: Optional[str] = None):
    """Background task to refresh widget data."""
    try:
        data = await run_widget_pipeline(widget_id, {"user_id": user_id}, location=location, force_refresh=True)
        # Keep the last valid data if the refresh failed
        await asyncio.to_thread(_store_result, user_id, widget_id, data, location, False)
    except Exception:
        logger.exception("Error refreshing widget %s", widget_id)


@router.get("/schedules")
def get_schedules(db: Session = Depends(get_db), user=Depends(get_current_user)):
    """The user's scheduled refreshes."""
    return {"schedules": list_schedules(db, user.id)}


@router.post("/{widget_id}/schedule")
def schedule_refresh(
    widget_id: str,
    request: ScheduleRequest,
    db: Session = Depends(get_db),
    user=Depends(get_current_user)
):
    """Schedule periodic refresh for a widget."""
    validate_widget_type(widget_id)
    try:
        schedule_widget_refresh(db, user.id, widget_id, request.interval_minutes, request.location)
    except ScheduleLimitReached as error:
        raise HTTPException(status_code=429, detail=str(error))
    return {
        "status": "scheduled",
        "widget_id": widget_id,
        "interval_minutes": request.interval_minutes
    }


@router.delete("/{widget_id}/schedule")
def delete_schedule(widget_id: str, db: Session = Depends(get_db), user=Depends(get_current_user)):
    """Stop the scheduled refresh of a widget."""
    validate_widget_type(widget_id)
    if not unschedule_widget_refresh(db, user.id, widget_id):
        raise HTTPException(status_code=404, detail="Schedule not found")
    return {"status": "unscheduled", "widget_id": widget_id}


@router.post("/{widget_id}/action")
def widget_action(
    widget_id: str,
    request: ActionRequest,
    db: Session = Depends(get_db),
    user=Depends(get_current_user)
):
    validate_widget_type(widget_id)
    if request.action == "goal_completed":
        from app.api.notifications import create_notification

        create_notification(
            db, user.id,
            type="tracker_goal",
            title="Ziel erreicht!",
            message="Du hast dein Ziel erreicht.",
            data={"widget_id": widget_id, "action": request.action},
        )

    return {
        "status": "action_received",
        "widget_id": widget_id,
        "action": request.action
    }


@router.get("/available")
def list_available_widgets(user=Depends(get_current_user)):
    return {
        "widgets": [
            "weather_summary",
            "party_recommendations",
            "health_insights",
            "meal_suggestions",
            "protein_tracker",
            "carbs_tracker",
            "water_tracker",
            "steps_tracker"
        ]
    }


@router.post("/jobs/{widget_id}")
async def submit_widget_job(widget_id: str, location: Optional[str] = LocationQuery,
                            user=Depends(get_current_user)):
    """Submit a widget refresh job to the queue."""
    validate_widget_type(widget_id)
    if await run_in_threadpool(jobs.active_jobs_for, user.id) >= MAX_ACTIVE_JOBS_PER_USER:
        raise HTTPException(status_code=429, detail="Too many jobs in progress")
    params = {"location": location} if location else {}
    job_id = await jobs.job_queue.submit(widget_id, user.id, params)
    return {"job_id": job_id, "status": "submitted"}


@router.get("/jobs")
def list_user_jobs(user=Depends(get_current_user)):
    """List recent jobs for the user."""
    return {"jobs": jobs.get_user_jobs(user.id)}


@router.get("/jobs/stats")
def get_queue_stats(user=Depends(get_current_user)):
    """Get queue statistics."""
    return {"pending_jobs": jobs.queue_size()}


@router.get("/jobs/{job_id}")
def get_job_status(job_id: str, user=Depends(get_current_user)):
    """Get the status of a widget job."""
    job = jobs.get_job(job_id)
    # Another user's job is reported as missing, so job IDs can't be probed
    if not job or job["user_id"] != user.id:
        raise HTTPException(status_code=404, detail="Job not found")
    return job
