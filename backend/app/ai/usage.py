"""Daily AI token budgets, per user and for all users, stored in the database.

Counting happens with one atomic upsert, so parallel requests and several
backend instances never lose an increment.
"""
from datetime import date, datetime, timezone
from typing import Dict, Optional

from sqlalchemy import delete, func, select
from sqlalchemy.dialects.postgresql import insert as postgres_insert
from sqlalchemy.dialects.sqlite import insert as sqlite_insert

from app.config import settings
from app.models import AIUsage, SessionLocal


def _today() -> date:
    return datetime.now(timezone.utc).date()


def daily_budget() -> int:
    return settings.AI_DAILY_TOKEN_BUDGET


def get_token_usage(user_id: int) -> Dict:
    """Tokens and requests of the user today (UTC)."""
    with SessionLocal() as db:
        row = db.execute(
            select(AIUsage.tokens, AIUsage.requests)
            .where(AIUsage.user_id == user_id, AIUsage.day == _today())
        ).first()
    return {"tokens": row.tokens, "requests": row.requests} if row else {"tokens": 0, "requests": 0}


def budget_exceeded(user_id: int) -> Optional[int]:
    """The tokens used today if the budget is used up, else None."""
    used = get_token_usage(user_id)["tokens"]
    return used if used >= daily_budget() else None


def global_budget_exceeded() -> Optional[int]:
    """The tokens all users used today if the global budget is used up,
    else None. A budget of 0 means no limit."""
    budget = settings.AI_GLOBAL_DAILY_TOKEN_BUDGET
    if budget <= 0:
        return None
    with SessionLocal() as db:
        used = db.scalar(select(func.coalesce(func.sum(AIUsage.tokens), 0)).where(AIUsage.day == _today()))
    return used if used >= budget else None


def add_usage(user_id: int, tokens: int, requests: int = 1) -> None:
    with SessionLocal() as db:
        insert = postgres_insert if db.get_bind().dialect.name == "postgresql" else sqlite_insert
        statement = insert(AIUsage).values(
            user_id=user_id, day=_today(), tokens=tokens, requests=requests,
        )
        statement = statement.on_conflict_do_update(
            index_elements=["user_id", "day"],
            set_={
                "tokens": AIUsage.tokens + tokens,
                "requests": AIUsage.requests + requests,
            },
        )
        db.execute(statement)
        db.commit()


def reset_token_usage(user_id: int) -> None:
    with SessionLocal() as db:
        db.execute(delete(AIUsage).where(AIUsage.user_id == user_id))
        db.commit()
