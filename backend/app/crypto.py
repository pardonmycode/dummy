"""Envelope encryption for personal data.

Every user has their own data key. Tracker entries and stored AI results
are encrypted with it (Fernet: AES-128-CBC with HMAC-SHA256). The data key
itself is stored in `user_keys`, encrypted ("wrapped") with a master key.

    master key (ENCRYPTION_KEYS now, a cloud KMS later)
        └─ wraps one data key per user (table user_keys)
              └─ encrypts the user's tracker entries and AI results

Why this layout:

- Rotating the master key only re-wraps the small data keys
  (`python -m app.crypto rotate`), not all the data.
- Deleting a user's key row makes all their data unreadable, also in old
  backups (crypto-shredding, see delete_user_key).
- Moving the master key into a KMS later only needs another
  MasterKeyProvider; the stored data stays as it is.

Master keys come from ENCRYPTION_KEYS, a comma-separated list of
`<id>:<fernet key>` entries. The first entry wraps new data keys; the
others are only kept to unwrap data keys that were not rotated yet.
Create a key with `python -m app.crypto new-key <id>`.
"""
import json
import logging
import os
import sys
import threading
import time
import warnings
from datetime import datetime, timezone
from typing import Any, Dict, Optional, Protocol, Tuple

import sqlalchemy as sa
from cryptography.fernet import Fernet, InvalidToken

logger = logging.getLogger(__name__)

# Lightweight table definition, so migrations can use these functions too
_user_keys = sa.table(
    "user_keys",
    sa.column("user_id", sa.Integer),
    sa.column("wrapped_key", sa.Text),
    sa.column("master_key_id", sa.String),
    sa.column("created_at", sa.DateTime(timezone=True)),
    sa.column("rotated_at", sa.DateTime(timezone=True)),
)

_users = sa.table("users", sa.column("id", sa.Integer))

_DEV_KEY_FILE = os.path.expanduser("~/.widgetly/encryption.key")


class DataUnreadable(Exception):
    """The data cannot be decrypted: the user's key is gone or the data was changed."""


class MasterKeyProvider(Protocol):
    """Wraps and unwraps data keys. A KMS-backed provider implements the same
    three members (for example with AWS KMS Encrypt/Decrypt)."""

    @property
    def primary_key_id(self) -> str: ...

    def wrap(self, data_key: bytes) -> Tuple[str, str]:
        """Return the wrapped key and the ID of the master key that wrapped it."""

    def unwrap(self, wrapped: str, key_id: str) -> bytes: ...


class EnvMasterKeys:
    """Master keys from the environment (ENCRYPTION_KEYS)."""

    def __init__(self, keys: Dict[str, Fernet], primary_key_id: str):
        self._keys = keys
        self._primary = primary_key_id

    @classmethod
    def parse(cls, spec: str) -> "EnvMasterKeys":
        keys: Dict[str, Fernet] = {}
        order = []
        for entry in (part.strip() for part in spec.split(",")):
            if not entry:
                continue
            key_id, sep, key = entry.partition(":")
            key_id, key = key_id.strip(), key.strip()
            if not sep or not key_id or not key:
                raise ValueError("ENCRYPTION_KEYS entries must look like <id>:<fernet key>")
            if key_id in keys:
                raise ValueError(f"ENCRYPTION_KEYS uses the ID {key_id!r} twice")
            try:
                keys[key_id] = Fernet(key.encode())
            except Exception:
                raise ValueError(f"ENCRYPTION_KEYS: key {key_id!r} is not a valid Fernet key") from None
            order.append(key_id)
        if not order:
            raise ValueError("ENCRYPTION_KEYS is empty")
        return cls(keys, order[0])

    @property
    def primary_key_id(self) -> str:
        return self._primary

    @property
    def key_ids(self):
        return list(self._keys)

    def wrap(self, data_key: bytes) -> Tuple[str, str]:
        return self._keys[self._primary].encrypt(data_key).decode(), self._primary

    def unwrap(self, wrapped: str, key_id: str) -> bytes:
        fernet = self._keys.get(key_id)
        if fernet is None:
            raise DataUnreadable(f"Master key {key_id!r} is not configured in ENCRYPTION_KEYS")
        try:
            return fernet.decrypt(wrapped.encode())
        except InvalidToken:
            raise DataUnreadable(f"Data key does not match master key {key_id!r}") from None


def _load_master_keys() -> MasterKeyProvider:
    spec = os.getenv("ENCRYPTION_KEYS", "").strip()
    if spec:
        return EnvMasterKeys.parse(spec)
    single = os.getenv("ENCRYPTION_KEY", "").strip()
    if single:
        return EnvMasterKeys.parse(f"default:{single}")
    if os.getenv("ENVIRONMENT") == "production":
        raise RuntimeError("ENCRYPTION_KEYS must be set in production")
    # Development only: a key file in the home directory
    if os.path.exists(_DEV_KEY_FILE):
        with open(_DEV_KEY_FILE) as f:
            key = f.read().strip()
    else:
        key = Fernet.generate_key().decode()
        os.makedirs(os.path.dirname(_DEV_KEY_FILE), exist_ok=True)
        with open(_DEV_KEY_FILE, "w") as f:
            f.write(key)
        os.chmod(_DEV_KEY_FILE, 0o600)
    warnings.warn(f"ENCRYPTION_KEYS not set; using the development key in {_DEV_KEY_FILE}", stacklevel=2)
    return EnvMasterKeys.parse(f"dev:{key}")


_provider: Optional[MasterKeyProvider] = None
_lock = threading.Lock()

# Unwrapped data keys, keyed by the wrapped key, so a row needs no new
# unwrap for a few minutes (important once unwrapping is a KMS call).
# Keyed by the stored value, never by user ID: a key from a transaction
# that was rolled back can never be returned for another row.
_DATA_KEY_SECONDS = 300
_DATA_KEY_MAX = 1000
_data_keys: Dict[str, Tuple[Fernet, float]] = {}


def master_keys() -> MasterKeyProvider:
    global _provider
    with _lock:
        if _provider is None:
            _provider = _load_master_keys()
        return _provider


def set_master_keys(provider: Optional[MasterKeyProvider]) -> None:
    """Replace the master key provider (tests, KMS). None reloads from the environment."""
    global _provider
    with _lock:
        _provider = provider
        _data_keys.clear()


def new_master_key() -> str:
    return Fernet.generate_key().decode()


def _now() -> datetime:
    return datetime.now(timezone.utc)


def create_user_key(conn, user_id: int) -> None:
    """Create and store a data key for a new user. `conn` is a Connection or Session."""
    wrapped, key_id = master_keys().wrap(Fernet.generate_key())
    conn.execute(sa.insert(_user_keys).values(
        user_id=user_id, wrapped_key=wrapped, master_key_id=key_id, created_at=_now(),
    ))


def _unwrap(wrapped: str, key_id: str) -> Fernet:
    with _lock:
        entry = _data_keys.get(wrapped)
        if entry and entry[1] > time.monotonic():
            return entry[0]
    fernet = Fernet(master_keys().unwrap(wrapped, key_id))
    with _lock:
        if len(_data_keys) >= _DATA_KEY_MAX:
            _data_keys.pop(next(iter(_data_keys)))
        _data_keys[wrapped] = (fernet, time.monotonic() + _DATA_KEY_SECONDS)
    return fernet


def _user_exists(conn, user_id: int) -> bool:
    return conn.execute(sa.select(_users.c.id).where(_users.c.id == user_id)).first() is not None


def user_cipher(conn, user_id: int, create: bool = True) -> Fernet:
    """The user's data key. Created on first use for users from before
    encryption (new users get one when they are inserted).

    Never for a user who does not exist (any more): a job that finishes
    after the account was deleted must not leave a key behind (R2-L1).
    """
    row = conn.execute(
        sa.select(_user_keys.c.wrapped_key, _user_keys.c.master_key_id)
        .where(_user_keys.c.user_id == user_id)
    ).first()
    if row is None:
        if not create or not _user_exists(conn, user_id):
            raise DataUnreadable(f"User {user_id} has no data key")
        create_user_key(conn, user_id)
        return user_cipher(conn, user_id, create=False)
    return _unwrap(row.wrapped_key, row.master_key_id)


def encrypt_for(conn, user_id: int, value: Any) -> str:
    """Encrypt a JSON value with the user's data key."""
    plaintext = json.dumps(value, ensure_ascii=False, separators=(",", ":")).encode()
    return user_cipher(conn, user_id).encrypt(plaintext).decode()


def decrypt_for(conn, user_id: int, token: str) -> Any:
    """Decrypt a value from encrypt_for. Raises DataUnreadable."""
    try:
        cipher = user_cipher(conn, user_id, create=False)
        return json.loads(cipher.decrypt(token.encode()))
    except InvalidToken:
        raise DataUnreadable(f"Data of user {user_id} cannot be decrypted") from None


def delete_user_key(conn, user_id: int) -> None:
    """Delete the user's data key: their encrypted data becomes unreadable."""
    wrapped = conn.execute(
        sa.select(_user_keys.c.wrapped_key).where(_user_keys.c.user_id == user_id)
    ).scalar()
    conn.execute(sa.delete(_user_keys).where(_user_keys.c.user_id == user_id))
    with _lock:
        _data_keys.pop(wrapped, None)


def rotate(conn) -> int:
    """Re-wrap every data key that is not wrapped with the primary master key.

    Run it after putting a new key first in ENCRYPTION_KEYS. Afterwards the
    old master key can be removed. Returns the number of re-wrapped keys.
    """
    provider = master_keys()
    rows = conn.execute(
        sa.select(_user_keys.c.user_id, _user_keys.c.wrapped_key, _user_keys.c.master_key_id)
        .where(_user_keys.c.master_key_id != provider.primary_key_id)
    ).all()
    for row in rows:
        data_key = provider.unwrap(row.wrapped_key, row.master_key_id)
        wrapped, key_id = provider.wrap(data_key)
        conn.execute(
            sa.update(_user_keys)
            .where(_user_keys.c.user_id == row.user_id)
            .values(wrapped_key=wrapped, master_key_id=key_id, rotated_at=_now())
        )
    with _lock:
        _data_keys.clear()
    return len(rows)


def _main(argv) -> int:
    usage = (
        "usage: python -m app.crypto new-key <id>   print an ENCRYPTION_KEYS entry\n"
        "       python -m app.crypto rotate         re-wrap data keys with the first key"
    )
    if len(argv) == 2 and argv[0] == "new-key":
        if ":" in argv[1] or "," in argv[1]:
            print("The key ID must not contain ':' or ','", file=sys.stderr)
            return 2
        print(f"{argv[1]}:{new_master_key()}")
        return 0
    if argv == ["rotate"]:
        from app.models import engine

        with engine.begin() as conn:
            count = rotate(conn)
        print(f"Re-wrapped {count} data key(s) with master key {master_keys().primary_key_id!r}")
        return 0
    print(usage, file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(_main(sys.argv[1:]))
