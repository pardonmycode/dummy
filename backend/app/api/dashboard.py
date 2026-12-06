from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel, ConfigDict, Field
from typing import List, Optional, Union
from sqlalchemy import update
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app import sync_merge
from app.models import Dashboard, get_db, utcnow
from app.auth import get_current_user, User

router = APIRouter()

class DashboardCreate(BaseModel):
    name: str
    layout: Optional[dict] = None

class DashboardUpdate(BaseModel):
    name: Optional[str] = None
    layout: Optional[dict] = None

class DashboardResponse(BaseModel):
    id: int
    user_id: int
    name: str
    layout: dict
    created_at: Optional[str] = None

    model_config = ConfigDict(from_attributes=True)

@router.get("/")
def list_dashboards(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    dashboards = db.query(Dashboard).filter(
        Dashboard.user_id == current_user.id
    ).all()
    return {"dashboards": [
        {
            "id": d.id,
            "user_id": d.user_id,
            "name": d.name,
            "layout": d.layout,
            "created_at": d.created_at.isoformat() if d.created_at is not None else None
        }
        for d in dashboards
    ]}

# ":int" keeps this route from catching /sync and /templates
@router.get("/{dashboard_id:int}")
def get_dashboard(
    dashboard_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    dashboard = db.query(Dashboard).filter(
        Dashboard.id == dashboard_id,
        Dashboard.user_id == current_user.id
    ).first()
    if not dashboard:
        raise HTTPException(status_code=404, detail="Dashboard not found")
    return {
        "id": dashboard.id,
        "user_id": dashboard.user_id,
        "name": dashboard.name,
        "layout": dashboard.layout,
        "created_at": dashboard.created_at.isoformat() if dashboard.created_at is not None else None
    }

@router.post("/")
def create_dashboard(
    request: DashboardCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    dashboard = Dashboard(
        user_id=current_user.id,
        name=request.name,
        layout=request.layout or {}
    )
    db.add(dashboard)
    db.commit()
    db.refresh(dashboard)
    return {
        "id": dashboard.id,
        "name": dashboard.name,
        "layout": dashboard.layout,
        "message": "Dashboard created"
    }

@router.put("/{dashboard_id}")
def update_dashboard(
    dashboard_id: int,
    request: DashboardUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    dashboard = db.query(Dashboard).filter(
        Dashboard.id == dashboard_id,
        Dashboard.user_id == current_user.id
    ).first()
    if not dashboard:
        raise HTTPException(status_code=404, detail="Dashboard not found")
    
    if request.name is not None:
        dashboard.name = request.name  # type: ignore[assignment]
    if request.layout is not None:
        dashboard.layout = request.layout  # type: ignore[assignment]
    
    db.commit()
    db.refresh(dashboard)
    return {
        "id": dashboard.id,
        "name": dashboard.name,
        "layout": dashboard.layout,
        "message": "Dashboard updated"
    }

@router.delete("/{dashboard_id}")
def delete_dashboard(
    dashboard_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    dashboard = db.query(Dashboard).filter(
        Dashboard.id == dashboard_id,
        Dashboard.user_id == current_user.id
    ).first()
    if not dashboard:
        raise HTTPException(status_code=404, detail="Dashboard not found")
    
    db.delete(dashboard)
    db.commit()
    return {"message": "Dashboard deleted"}

# Layout sync endpoints

MAX_SYNC_DASHBOARDS = 20
MAX_SYNC_ENTRIES = 500  # widgets plus tombstones per dashboard
SYNC_ATTEMPTS = 5


class SyncDashboard(BaseModel):
    """One dashboard as the app sends it. See app/sync_merge.py."""
    model_config = ConfigDict(extra="ignore")

    sync_key: Optional[str] = Field(None, min_length=1, max_length=100)
    id: Optional[Union[str, int]] = None  # older apps send the key here
    name: str = Field("Unbenannt", max_length=200)
    widgets: List[dict] = Field(default_factory=list, max_length=MAX_SYNC_ENTRIES)
    orderUpdatedAt: Optional[str] = None

    def key(self) -> str:
        if self.sync_key:
            return self.sync_key
        if self.id is not None and str(self.id):
            return str(self.id)[:100]
        return "default"


class SyncRequest(BaseModel):
    dashboards: List[SyncDashboard] = Field(..., max_length=MAX_SYNC_DASHBOARDS)


def _find_synced(db: Session, user_id: int, key: str) -> Optional[Dashboard]:
    row = db.query(Dashboard).filter(Dashboard.user_id == user_id, Dashboard.sync_key == key).first()
    if row is None and key == "default":
        # Synced by an app version before per-widget sync, so it has no key yet
        row = (db.query(Dashboard)
               .filter(Dashboard.user_id == user_id, Dashboard.sync_key.is_(None))
               .order_by(Dashboard.id).first())
        if row is not None and not isinstance((row.layout or {}).get("widgets"), list):
            row = None
    return row


def _sync_one(db: Session, user_id: int, incoming: SyncDashboard) -> dict:
    """Merge one dashboard and store it. Retries when another sync wrote first."""
    key = incoming.key()
    client = {"widgets": incoming.widgets, "orderUpdatedAt": incoming.orderUpdatedAt}
    for _ in range(SYNC_ATTEMPTS):
        row = _find_synced(db, user_id, key)
        merged = sync_merge.merge(row.layout if row is not None else None, client)
        if row is None:
            row = Dashboard(user_id=user_id, name=incoming.name, sync_key=key, layout=merged)
            db.add(row)
            try:
                db.commit()
            except IntegrityError:  # created by a parallel sync
                db.rollback()
                continue
        else:
            written = db.execute(
                update(Dashboard)
                .where(Dashboard.id == row.id, Dashboard.version == row.version)
                .values(layout=merged, name=incoming.name, sync_key=key,
                        version=row.version + 1, updated_at=utcnow())
            ).rowcount
            db.commit()
            if written != 1:
                db.expire_all()
                continue
        return {"id": row.id, "sync_key": key, "name": incoming.name, **merged}
    raise HTTPException(status_code=409, detail="Dashboard is being changed, try again")


@router.post("/sync")
def sync_layouts(
    request: SyncRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Merge the given dashboards with the stored ones, widget by widget.

    Only the dashboards in the request are touched. The answer holds the
    merged state, which the app takes over.
    """
    keys = [d.key() for d in request.dashboards]
    if len(set(keys)) != len(keys):
        raise HTTPException(status_code=422, detail="Duplicate dashboard key")
    merged = [_sync_one(db, current_user.id, d) for d in request.dashboards]
    return {"message": "Layouts synced", "count": len(merged), "dashboards": merged}


@router.get("/sync")
def get_synced_layouts(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """All synced layouts, without tombstones (older apps do not know them)."""
    dashboards = db.query(Dashboard).filter(
        Dashboard.user_id == current_user.id
    ).order_by(Dashboard.id).all()
    return {"dashboards": [
        {
            "id": d.id,
            "sync_key": d.sync_key,
            "name": d.name,
            "widgets": sync_merge.live_widgets(d.layout),
            "orderUpdatedAt": (d.layout or {}).get("orderUpdatedAt"),
            "synced_at": (d.updated_at or d.created_at).isoformat() if (d.updated_at or d.created_at) else None,
        }
        for d in dashboards
    ]}

# Templates

class TemplateResponse(BaseModel):
    id: str
    name: str
    description: str
    widgets: List[dict]

TEMPLATES = {
    "morgen": {
        "id": "morgen",
        "name": "Morgen",
        "description": "Wetter, Briefing und Kalender für deinen Start",
        "widgets": [
            {"widget_type": "weather", "size": "M", "config": {"location": "Berlin"}},
            {"widget_type": "tagesbriefing", "size": "M", "config": {}},
            {"widget_type": "calendar", "size": "M", "config": {}}
        ]
    },
    "fitness": {
        "id": "fitness",
        "name": "Fitness",
        "description": "Schritte, Proteine, Kalorien und Training",
        "widgets": [
            {"widget_type": "steps", "size": "M", "config": {}},
            {"widget_type": "protein_tracker", "size": "M", "config": {"goal": 150}},
            {"widget_type": "calorie_tracker", "size": "M", "config": {"goal": 2000}},
            {"widget_type": "active_minutes_tracker", "size": "M", "config": {"goal": 60}}
        ]
    },
    "wochenende": {
        "id": "wochenende",
        "name": "Wochenende",
        "description": "Parties, Filme und Restaurants in deiner Nähe",
        "widgets": [
            {"widget_type": "parties", "size": "M", "config": {}},
            {"widget_type": "weather", "size": "S", "config": {"location": "Berlin"}},
            {"widget_type": "calendar", "size": "M", "config": {}}
        ]
    }
}

@router.get("/templates")
def list_templates():
    return {"templates": [TEMPLATES[k] for k in TEMPLATES]}

@router.get("/templates/{template_id}")
def get_template(template_id: str):
    if template_id not in TEMPLATES:
        raise HTTPException(status_code=404, detail="Template not found")
    return TEMPLATES[template_id]

@router.post("/templates/{template_id}/apply")
def apply_template(
    template_id: str,
    dashboard_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    if template_id not in TEMPLATES:
        raise HTTPException(status_code=404, detail="Template not found")
    
    dashboard = db.query(Dashboard).filter(
        Dashboard.id == dashboard_id,
        Dashboard.user_id == current_user.id
    ).first()
    if not dashboard:
        raise HTTPException(status_code=404, detail="Dashboard not found")
    
    template = TEMPLATES[template_id]
    dashboard.layout = {"widgets": template["widgets"]}  # type: ignore[assignment]
    db.commit()
    db.refresh(dashboard)
    return {
        "id": dashboard.id,
        "name": dashboard.name,
        "layout": dashboard.layout,
        "message": f"Template '{template_id}' applied"
    }

# Share / Import

class ImportRequest(BaseModel):
    layout: dict

@router.post("/import")
def import_layout(
    request: ImportRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Import a shared layout as a new dashboard."""
    name = request.layout.get("name", "Importiertes Dashboard")
    dashboard = Dashboard(
        user_id=current_user.id,
        name=name,
        layout=request.layout
    )
    db.add(dashboard)
    db.commit()
    db.refresh(dashboard)
    return {
        "id": dashboard.id,
        "name": dashboard.name,
        "layout": dashboard.layout,
        "message": "Layout imported"
    }
