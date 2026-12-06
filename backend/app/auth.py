from datetime import datetime, timedelta, timezone
from functools import lru_cache
from typing import Optional
from fastapi import APIRouter, HTTPException, Depends, Form, Request
from fastapi.security import OAuth2PasswordBearer
from pydantic import BaseModel, EmailStr, Field, field_validator
import jwt
from jwt.exceptions import InvalidTokenError
import bcrypt
from sqlalchemy.orm import Session
import logging
from slowapi import Limiter
from slowapi.util import get_remote_address

from app import refresh_tokens
from app.config import dev_switch, settings
from app.models import User, get_db

logger = logging.getLogger(__name__)

router = APIRouter()
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/api/auth/token")

# Rate limiter for auth endpoints
# Login tries per client address, the same address as in rate_limit_key.
# Behind a proxy, uvicorn needs --proxy-headers (see README, R2-M11).
auth_limiter = Limiter(key_func=get_remote_address)

def verify_password(plain_password: str, hashed_password: str) -> bool:
    try:
        return bcrypt.checkpw(plain_password.encode('utf-8'), hashed_password.encode('utf-8'))
    except Exception:
        return False

def get_password_hash(password: str) -> str:
    return bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')


# bcrypt uses only the first 72 bytes; newer versions refuse longer ones
MAX_PASSWORD_BYTES = 72


@lru_cache(maxsize=1)
def _dummy_hash() -> str:
    return get_password_hash("no-account-has-this-password")


def authenticate(db: Session, email: str, password: str) -> Optional[User]:
    """The user with this email and password, or None.

    Without an account (or with an OAuth account, which has no password)
    the password is still checked against a dummy hash, so the response
    time does not tell whether the email is registered (R2-L2).
    """
    user = db.query(User).filter(User.email == email).first()
    if user is None or not (user.password_hash or "").startswith("$2"):
        verify_password(password, _dummy_hash())
        return None
    return user if verify_password(password, user.password_hash) else None

def create_access_token(data: dict, expires_delta: Optional[timedelta] = None) -> str:
    to_encode = data.copy()
    expire = datetime.now(timezone.utc) + (expires_delta or timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES))
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, settings.SECRET_KEY, algorithm=settings.ALGORITHM)

def decode_token(token: str) -> dict:
    try:
        return jwt.decode(token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM])
    except InvalidTokenError as e:
        logger.warning(f"JWT decode error: {e}")
        raise HTTPException(status_code=401, detail="Invalid token")

def rate_limit_key(request: Request) -> str:
    """Rate limit key (H7): logged-in requests count per user, so users
    behind one IP address (office, mobile network) do not share a limit.
    Requests without a valid access token count per IP address."""
    scheme, _, token = request.headers.get("authorization", "").partition(" ")
    if scheme.lower() == "bearer" and token:
        try:
            payload = jwt.decode(token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM])
        except InvalidTokenError:
            payload = {}
        if payload.get("sub"):
            return f"user:{payload['sub']}"
    return f"ip:{get_remote_address(request)}"

def get_current_user(token: str = Depends(oauth2_scheme), db: Session = Depends(get_db)) -> User:
    payload = decode_token(token)
    user_id = payload.get("sub")
    if not user_id:
        raise HTTPException(status_code=401, detail="Invalid token")
    try:
        uid = int(user_id)
    except (TypeError, ValueError):
        raise HTTPException(status_code=401, detail="Invalid token")
    user = db.query(User).filter(User.id == uid).first()
    if not user:
        raise HTTPException(status_code=401, detail="User not found")
    # Tokens from before a logout everywhere carry an older version
    if payload.get("ver", 0) != user.token_version:
        raise HTTPException(status_code=401, detail="Token revoked")
    return user

class LoginRequest(BaseModel):
    email: EmailStr
    password: str

class RegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(..., min_length=8)
    name: str = Field(..., max_length=100)

    @field_validator("password")
    @classmethod
    def password_fits_bcrypt(cls, value: str) -> str:
        if len(value.encode("utf-8")) > MAX_PASSWORD_BYTES:
            raise ValueError(f"Password must be at most {MAX_PASSWORD_BYTES} bytes")
        return value

class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    refresh_token: str
    expires_in: int  # seconds until the access token expires


class RefreshRequest(BaseModel):
    refresh_token: str = Field(..., min_length=1, max_length=200)


def issue_tokens(db: Session, user: User, family_id: Optional[str] = None,
                 refresh_token: Optional[str] = None) -> dict:
    """An access token plus a refresh token; commits the new refresh token."""
    if refresh_token is None:
        refresh_token = refresh_tokens.issue(db, user.id, family_id)
        db.commit()
    access = create_access_token(data={"sub": str(user.id), "email": user.email, "ver": user.token_version})
    return {
        "access_token": access,
        "token_type": "bearer",
        "refresh_token": refresh_token,
        "expires_in": settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
    }

@router.post("/register", response_model=dict)
def register(request: RegisterRequest, db: Session = Depends(get_db)):
    existing = db.query(User).filter(User.email == request.email).first()
    if existing:
        raise HTTPException(status_code=400, detail="Email already registered")
    
    user = User(
        email=request.email,
        password_hash=get_password_hash(request.password),
        name=request.name
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return {"message": "User registered", "user_id": user.id}

@router.post("/token")
@auth_limiter.limit("5/minute")
def oauth_token(
    request: Request,
    username: str = Form(...),
    password: str = Form(...),
    db: Session = Depends(get_db),
):
    """OAuth2-compatible token endpoint for Swagger UI."""
    user = authenticate(db, username, password)
    if user is None:
        raise HTTPException(status_code=401, detail="Invalid credentials")
    return issue_tokens(db, user)

@router.post("/login", response_model=TokenResponse)
@auth_limiter.limit("5/minute")
def login(
    request: Request,
    request_body: LoginRequest,
    db: Session = Depends(get_db),
):
    user = authenticate(db, request_body.email, request_body.password)
    if user is None:
        raise HTTPException(status_code=401, detail="Invalid credentials")
    return TokenResponse(**issue_tokens(db, user))


@router.post("/refresh", response_model=TokenResponse)
def refresh(request_body: RefreshRequest, db: Session = Depends(get_db)):
    """Swap a refresh token for a new pair. Each refresh token works once."""
    try:
        user_id, new_refresh = refresh_tokens.rotate(db, request_body.refresh_token)
    except refresh_tokens.RefreshError as e:
        if str(e) == "reused":
            logger.warning("Refresh token reused; family revoked")
        raise HTTPException(status_code=401, detail="Invalid refresh token")
    user = db.get(User, user_id)
    if user is None:
        raise HTTPException(status_code=401, detail="Invalid refresh token")
    return TokenResponse(**issue_tokens(db, user, refresh_token=new_refresh))


@router.post("/logout")
def logout(request_body: RefreshRequest, db: Session = Depends(get_db)):
    """End this session. Works without a valid access token."""
    refresh_tokens.revoke_token(db, request_body.refresh_token)
    return {"message": "Logged out"}


@router.post("/logout-all")
def logout_all(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """End every session: all refresh tokens and all access tokens."""
    refresh_tokens.revoke_user(db, current_user.id)
    current_user.token_version += 1
    db.commit()
    return {"message": "Logged out everywhere"}

@router.get("/me", response_model=dict)
def get_me(current_user: User = Depends(get_current_user)):
    return {"id": current_user.id, "email": current_user.email, "name": current_user.name}

# OAuth endpoints (mock) — only active when DEV_OAUTH=1
class OAuthLoginRequest(BaseModel):
    provider: str
    token: str

def _is_dev_oauth():
    return dev_switch("DEV_OAUTH")

@router.post("/oauth/{provider}")
def oauth_login(provider: str, request: OAuthLoginRequest, db: Session = Depends(get_db)):
    """Mock OAuth login for Apple and Google (DEV ONLY)."""
    if not _is_dev_oauth():
        raise HTTPException(status_code=501, detail="OAuth login not configured")
    # In real implementation, verify the provider token
    # For now, just create/find a user
    email = f"oauth_{provider}_{request.token[:8]}@example.com"
    user = db.query(User).filter(User.email == email).first()
    
    if not user:
        user = User(
            email=email,
            password_hash="!",
            name=f"OAuth User ({provider})"
        )
        db.add(user)
        db.commit()
        db.refresh(user)
    
    return {**issue_tokens(db, user), "provider": provider}


class DeleteAccountRequest(BaseModel):
    password: str


@router.delete("/me")
def delete_me(
    request_body: DeleteAccountRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Delete the account and all its data. Needs the password again."""
    from app.account import delete_account

    if not verify_password(request_body.password, current_user.password_hash):
        raise HTTPException(status_code=403, detail="Wrong password")
    delete_account(db, current_user.id)
    return {"message": "Account deleted"}
