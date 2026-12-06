from enum import Enum
from typing import List, Optional
from datetime import datetime, timedelta

from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel, Field, field_validator

from app.auth import get_current_user
from app.models import User, TrackerEntry, as_utc, get_db, utcnow
from app import tracker_store
from app.tracker_store import TRACKER_TYPES, TRACKER_UNITS

router = APIRouter()

# Valid tracker types (the same names as tracker_store.TRACKER_TYPES)
TrackerType = Enum("TrackerType", {name: name for name in TRACKER_TYPES}, type=str)


# Far above any real entry (100 l of water, 100,000 kcal), far below what breaks
MAX_VALUE = 100_000
# A device clock that is a bit ahead is fine; a date next year is not
MAX_FUTURE = timedelta(days=1)


class TrackerEntryRequest(BaseModel):
    # NaN and Infinity are not JSON: stored once, they broke every read (R2-H2)
    value: float = Field(..., gt=0, le=MAX_VALUE, allow_inf_nan=False)
    # Must be the tracker's unit (TRACKER_UNITS); missing means that unit
    unit: Optional[str] = Field(None, max_length=10)
    timestamp: Optional[datetime] = None
    note: Optional[str] = Field(None, max_length=500)
    meal_name: Optional[str] = Field(None, max_length=200)

    @field_validator("timestamp")
    @classmethod
    def not_in_future(cls, value: Optional[datetime]) -> Optional[datetime]:
        if value is not None and as_utc(value) > utcnow() + MAX_FUTURE:
            raise ValueError("timestamp is in the future")
        return value


class TrackerEntryResponse(BaseModel):
    id: int
    user_id: int
    tracker_type: str
    value: float
    unit: str
    timestamp: datetime
    note: Optional[str] = None
    meal_name: Optional[str] = None


class EntriesResponse(BaseModel):
    entries: List[TrackerEntryResponse]


# Routes are plain functions: FastAPI runs them in a thread pool, so the
# blocking database calls never stop the event loop.

@router.get("/{tracker_type}/entries", response_model=EntriesResponse)
def get_entries(tracker_type: TrackerType, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    return {"entries": tracker_store.list_entries(db, current_user.id, tracker_type.value)}


@router.get("/{tracker_type}/summary")
def get_summary(tracker_type: TrackerType, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    entries = tracker_store.list_entries(db, current_user.id, tracker_type.value)
    return {"total": sum(e["value"] or 0 for e in entries), "count": len(entries)}


@router.post("/{tracker_type}/entries")
def add_entry(tracker_type: TrackerType, entry: TrackerEntryRequest, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    unit = TRACKER_UNITS[tracker_type.value]
    if entry.unit not in (None, unit):
        raise HTTPException(status_code=422, detail=f"The unit for {tracker_type.value} is {unit}")
    new_entry = tracker_store.add_entry(
        db, current_user.id, tracker_type.value,
        value=entry.value, unit=unit, timestamp=entry.timestamp,
        note=entry.note, meal_name=entry.meal_name,
    )
    db.commit()
    db.refresh(new_entry)
    return {"id": new_entry.id, "message": "Entry added"}


@router.delete("/{tracker_type}/entries/{entry_id}")
def delete_entry(tracker_type: TrackerType, entry_id: int, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    entry = db.query(TrackerEntry).filter(
        TrackerEntry.id == entry_id,
        TrackerEntry.user_id == current_user.id,
        TrackerEntry.tracker_type == tracker_type.value
    ).first()
    if not entry:
        raise HTTPException(status_code=404, detail="Entry not found")
    db.delete(entry)
    db.commit()
    return {"message": "Entry deleted"}


@router.get("/{tracker_type}/goals")
def get_goals(tracker_type: TrackerType, current_user: User = Depends(get_current_user)):
    # Mock goals
    goals = {
        "protein": {"daily": 150, "unit": "g"},
        "carbs": {"daily": 300, "unit": "g"},
        "water": {"daily": 2000, "unit": "ml"}
    }
    if tracker_type.value not in goals:
        raise HTTPException(status_code=404, detail="Goals not found")
    return goals[tracker_type.value]
