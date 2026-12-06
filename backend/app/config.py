import os
import secrets
import warnings
from dotenv import load_dotenv

load_dotenv()


def _list(name: str, default: str = "") -> list:
    return [item.strip() for item in os.getenv(name, default).split(",") if item.strip()]


def dev_switch(name: str) -> bool:
    """A development switch such as DEV_OAUTH or DEV_ENDPOINTS: on only with
    the value "1", and never in production. Read on every call, so tests
    can change it."""
    return os.getenv(name) == "1" and os.getenv("ENVIRONMENT") != "production"


class Settings:
    # SQLite for local development and tests, Postgres in production:
    # DATABASE_URL=postgresql://user:password@host:5432/widgetly
    DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///widgetly.db")
    # SQLite reuses the IDs of deleted rows and has one writer at a time
    if os.getenv("ENVIRONMENT") == "production" and DATABASE_URL.startswith("sqlite"):
        raise RuntimeError("Production needs Postgres: set DATABASE_URL=postgresql://...")
    # Apply database migrations on startup. Turn off when the deployment
    # runs `alembic upgrade head` itself.
    AUTO_MIGRATE = os.getenv("AUTO_MIGRATE", "true").lower() != "false"
    # Run the job workers and the refresh scheduler in this process.
    # With several instances, all of them may run workers: jobs and
    # schedules are claimed through the database, so none runs twice.
    RUN_BACKGROUND_WORKERS = os.getenv("RUN_BACKGROUND_WORKERS", "true").lower() != "false"

    secret_from_env = os.getenv("SECRET_KEY")
    SECRET_KEY = secret_from_env or secrets.token_urlsafe(48)
    if not secret_from_env and os.getenv("ENVIRONMENT") == "production":
        raise RuntimeError("SECRET_KEY must be set in production")
    if not secret_from_env:
        warnings.warn("SECRET_KEY not set; using random default that changes on restart", stacklevel=2)
    ALGORITHM = "HS256"
    # Short-lived access tokens; the app renews them with a refresh token
    ACCESS_TOKEN_EXPIRE_MINUTES = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "30"))
    REFRESH_TOKEN_EXPIRE_DAYS = int(os.getenv("REFRESH_TOKEN_EXPIRE_DAYS", "30"))

    IS_PRODUCTION = os.getenv("ENVIRONMENT") == "production"

    # Largest request body in bytes; larger requests get 413
    MAX_REQUEST_BYTES = int(os.getenv("MAX_REQUEST_BYTES", "1000000"))

    # Extra allowed web origins, comma-separated
    CORS_ORIGINS = _list("CORS_ORIGINS")

    # AI
    OPENAI_API_KEY = os.getenv("OPENAI_API_KEY", "")
    OPENAI_MODEL = os.getenv("OPENAI_MODEL", "gpt-4o-mini")
    # Tokens one user may spend per day (UTC)
    AI_DAILY_TOKEN_BUDGET = int(os.getenv("AI_DAILY_TOKEN_BUDGET", "50000"))
    # Tokens all users together may spend per day (UTC); 0 means no limit
    AI_GLOBAL_DAILY_TOKEN_BUDGET = int(os.getenv("AI_GLOBAL_DAILY_TOKEN_BUDGET", "1000000"))
    # AI_ENABLED=false turns all AI calls off (kill switch, needs a restart)
    AI_ENABLED = os.getenv("AI_ENABLED", "true").strip().lower() not in ("0", "false", "no", "off")

    # Data API for events, food and news. Without a URL the backend uses
    # the built-in fake (fake_data_api), which is not allowed in production.
    DATA_API_URL = os.getenv("DATA_API_URL", "").rstrip("/")
    DATA_API_KEY = os.getenv("DATA_API_KEY", "")
    if IS_PRODUCTION and not DATA_API_URL:
        raise RuntimeError("DATA_API_URL must be set in production")
    # Links in AI answers must point to one of these domains (or a subdomain)
    ALLOWED_LINK_DOMAINS = _list("ALLOWED_LINK_DOMAINS", "widgetly.example,openstreetmap.org,open-meteo.com")

    # FCM Push Notifications
    FCM_PROJECT_ID = os.getenv("FCM_PROJECT_ID", "widgetly-project")
    FCM_API_KEY = os.getenv("FCM_API_KEY", "")

    # Rate limiting
    RATE_LIMIT = os.getenv("RATE_LIMIT", "100/minute")

settings = Settings()
