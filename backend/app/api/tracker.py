import uuid
from enum import Enum
from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel, ConfigDict
from typing import Optional, List
from datetime import datetime, timezone

from app.auth import get_current_user
from app.models import User, TrackerEntry, get_db

router = APIRouter()

class TrackerType(str, Enum):
    """Valid tracker types."""
    protein = "protein"
    carbs = "carbs"
    fat = "fat"
    calories = "calories"
    fiber = "fiber"
    sugar = "sugar"
    caffeine = "caffeine"
    water = "water"

class TrackerEntryRequest(BaseModel):
    value: float
    unit: str
    timestamp: Optional[datetime] = None
    note: Optional[str] = None
    meal_name: Optional[str] = None

class TrackerEntryResponse(BaseModel):
    id: int
    user_id: int
    tracker_type: str
    value: float
    unit: str
    timestamp: datetime
    note: Optional[str] = None
    meal_name: Optional[str] = None

    model_config = ConfigDict(from_attributes=True)

class EntriesResponse(BaseModel):
    entries: List[TrackerEntryResponse]

    model_config = ConfigDict(from_attributes=True)

@router.get("/{tracker_type}/entries", response_model=EntriesResponse)
async def get_entries(tracker_type: TrackerType, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    entries = db.query(TrackerEntry).filter(
        TrackerEntry.user_id == current_user.id,
        TrackerEntry.tracker_type == tracker_type.value
    ).order_by(TrackerEntry.timestamp.desc()).all()
    return {"entries": entries}

@router.get("/{tracker_type}/summary")
async def get_summary(tracker_type: TrackerType, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    entries = db.query(TrackerEntry).filter(
        TrackerEntry.user_id == current_user.id,
        TrackerEntry.tracker_type == tracker_type.value
    ).all()
    total = sum(e.value for e in entries)
    return {"total": total, "count": len(entries)}

@router.post("/{tracker_type}/entries")
async def add_entry(tracker_type: TrackerType, entry: TrackerEntryRequest, current_user: User = Depends(get_current_user), db=Depends(get_db)):
    entry_dict = entry.model_dump()
    timestamp = entry_dict["timestamp"] or datetime.now(timezone.utc)
    # SQLite drops the offset, so always store UTC (naive input counts as UTC).
    if timestamp.tzinfo is None:
        timestamp = timestamp.replace(tzinfo=timezone.utc)
    entry_dict["timestamp"] = timestamp.astimezone(timezone.utc)
    entry_dict["user_id"] = current_user.id
    entry_dict["tracker_type"] = tracker_type.value
    new_entry = TrackerEntry(**entry_dict)
    db.add(new_entry)
    db.commit()
    db.refresh(new_entry)
    return {"id": new_entry.id, "message": "Entry added"}

@router.delete("/{tracker_type}/entries/{entry_id}")
async def delete_entry(tracker_type: TrackerType, entry_id: int, current_user: User = Depends(get_current_user), db=Depends(get_db)):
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
async def get_goals(tracker_type: TrackerType, current_user: User = Depends(get_current_user)):
    # Mock goals
    goals = {
        "protein": {"daily": 150, "unit": "g"},
        "carbs": {"daily": 300, "unit": "g"},
        "water": {"daily": 2000, "unit": "ml"}
    }
    if tracker_type.value not in goals:
        raise HTTPException(status_code=404, detail="Goals not found")
    return goals[tracker_type.value]