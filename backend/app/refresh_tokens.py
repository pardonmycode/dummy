"""Refresh tokens with rotation and reuse detection (L3).

A refresh token is a random string. The database stores only its SHA-256
hash. Every refresh marks the old token as used and issues a new one of the
same family. If a used token comes back, someone else has a copy of it, so
the whole family is revoked and both the thief and the real user have to
log in again.
"""
import hashlib
import secrets
from datetime import timedelta
from typing import Optional

from sqlalchemy import delete, update
from sqlalchemy.orm import Session

from app.config import settings
from app.models import RefreshToken, as_utc, utcnow

# Expired tokens stay this long, so a late reuse is still recognised as one
KEEP_EXPIRED_DAYS = 7


class RefreshError(Exception):
    """The token is unknown, expired, revoked or was used before."""


def _hash(token: str) -> str:
    return hashlib.sha256(token.encode("utf-8")).hexdigest()


def issue(db: Session, user_id: int, family_id: Optional[str] = None) -> str:
    """Create a refresh token (not committed) and return it in plain text."""
    token = secrets.token_urlsafe(32)
    db.add(RefreshToken(
        user_id=user_id,
        token_hash=_hash(token),
        family_id=family_id or secrets.token_hex(16),
        expires_at=utcnow() + timedelta(days=settings.REFRESH_TOKEN_EXPIRE_DAYS),
    ))
    return token


def rotate(db: Session, token: str) -> tuple[int, str]:
    """Use a refresh token once. Returns (user_id, new token); committed.

    Raises RefreshError. A second use of the same token revokes its family.
    """
    row = db.query(RefreshToken).filter(RefreshToken.token_hash == _hash(token)).first()
    if row is None:
        raise RefreshError("unknown")
    if row.revoked_at is not None:
        raise RefreshError("revoked")
    if as_utc(row.expires_at) <= utcnow():
        raise RefreshError("expired")
    # Conditional update: of two requests with the same token only one wins
    claimed = db.execute(
        update(RefreshToken)
        .where(RefreshToken.id == row.id, RefreshToken.used_at.is_(None), RefreshToken.revoked_at.is_(None))
        .values(used_at=utcnow())
    ).rowcount
    if claimed != 1:
        db.rollback()
        revoke_family(db, row.family_id)
        raise RefreshError("reused")
    new_token = issue(db, row.user_id, row.family_id)
    db.commit()
    return row.user_id, new_token


def revoke_family(db: Session, family_id: str) -> None:
    """Revoke all tokens of one login (committed)."""
    db.execute(
        update(RefreshToken)
        .where(RefreshToken.family_id == family_id, RefreshToken.revoked_at.is_(None))
        .values(revoked_at=utcnow())
    )
    db.commit()


def revoke_token(db: Session, token: str) -> None:
    """Log out: revoke the family of this token, if it exists (committed)."""
    row = db.query(RefreshToken).filter(RefreshToken.token_hash == _hash(token)).first()
    if row is not None:
        revoke_family(db, row.family_id)


def revoke_user(db: Session, user_id: int) -> None:
    """Revoke every refresh token of a user (not committed)."""
    db.execute(
        update(RefreshToken)
        .where(RefreshToken.user_id == user_id, RefreshToken.revoked_at.is_(None))
        .values(revoked_at=utcnow())
    )


def purge_expired(db: Session) -> int:
    """Delete tokens that expired more than KEEP_EXPIRED_DAYS ago (committed)."""
    cutoff = utcnow() - timedelta(days=KEEP_EXPIRED_DAYS)
    count = db.execute(delete(RefreshToken).where(RefreshToken.expires_at < cutoff)).rowcount
    db.commit()
    return count
