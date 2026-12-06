import os
import secrets
import warnings
from dotenv import load_dotenv

load_dotenv()


def _list(name: str, default: str = "") -> list:
    return [item.strip() for item in os.getenv(name, default).split(",") if item.strip()]


class Settings:
    # SQLite for local development and tests, Postgres in production:
    # DATABASE_URL=postgresql://user:password@host:5432/widgetly
    DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///widgetly.db")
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
    ACCESS_TOKEN_EXPIRE_MINUTES = 60 * 24
    
    IS_PRODUCTION = os.getenv("ENVIRONMENT") == "production"

    # Extra allowed web origins, comma-separated
    CORS_ORIGINS = _list("CORS_ORIGINS")

    # AI
    OPENAI_API_KEY = os.getenv("OPENAI_API_KEY", "")
    OPENAI_MODEL = os.getenv("OPENAI_MODEL", "gpt-4o-mini")
    # Tokens one user may spend per day (UTC)
    AI_DAILY_TOKEN_BUDGET = int(os.getenv("AI_DAILY_TOKEN_BUDGET", "50000"))

    # Weather
    OPENWEATHER_API_KEY = os.getenv("OPENWEATHER_API_KEY", "")

    # FCM Push Notifications
    FCM_PROJECT_ID = os.getenv("FCM_PROJECT_ID", "widgetly-project")
    FCM_API_KEY = os.getenv("FCM_API_KEY", "")

    # Rate limiting
    RATE_LIMIT = os.getenv("RATE_LIMIT", "100/minute")

settings = Settings()
