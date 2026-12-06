import asyncio
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.encoders import jsonable_encoder
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from slowapi import Limiter
from slowapi.middleware import SlowAPIMiddleware
from slowapi.errors import RateLimitExceeded
from fastapi.responses import JSONResponse

from app.api import widgets
from app import auth
from app.body_limit import BodySizeLimit
from app.api import dashboard
from app.api import tracker
from app.api import notifications
from app.config import settings
from app.db_migrations import run_migrations
from app.scheduler import scheduler
from app.ai.job_queue import job_queue

# Rate limiter: per user when logged in, otherwise per IP address
limiter = Limiter(key_func=auth.rate_limit_key, default_limits=[settings.RATE_LIMIT])

@asynccontextmanager
async def lifespan(app):
    # Startup: bring the database schema up to date, then start the
    # workers that run queued jobs and due schedules
    if settings.AUTO_MIGRATE:
        await asyncio.to_thread(run_migrations)
    if settings.RUN_BACKGROUND_WORKERS:
        await job_queue.start()
        await scheduler.start()
    yield
    # Shutdown
    await scheduler.stop()
    await job_queue.stop()

app = FastAPI(
    title="Widgetly Backend",
    description="KI-gesteuerte Widget-Plattform",
    version="0.3.0",
    lifespan=lifespan,
)

app.state.limiter = limiter
app.add_middleware(SlowAPIMiddleware)

@app.exception_handler(RateLimitExceeded)
async def rate_limit_handler(request, exc):
    return JSONResponse(
        status_code=429,
        content={"detail": "Rate limit exceeded"}
    )

@app.exception_handler(RequestValidationError)
async def validation_error_handler(request, exc):
    # Without the rejected input: it may be health data, and NaN or Infinity
    # cannot be sent back as JSON at all (R2-H2)
    errors = [{key: value for key, value in error.items() if key != "input"} for error in exc.errors()]
    return JSONResponse(status_code=422, content={"detail": jsonable_encoder(errors)})

# Added before CORS, so a 413 still carries the CORS headers
app.add_middleware(BodySizeLimit, max_bytes=settings.MAX_REQUEST_BYTES)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:8092",
        "http://127.0.0.1:8092",
        "http://localhost:8080",
        "http://127.0.0.1:8080",
        "http://localhost:3000",
        "http://127.0.0.1:3000",
        *settings.CORS_ORIGINS,
    ],
    # `flutter run -d chrome` picks a random port, so allow any local port
    # during development.
    allow_origin_regex=(
        None if settings.IS_PRODUCTION else r"http://(localhost|127\.0\.0\.1)(:\d+)?"
    ),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(widgets.router, prefix="/api/widgets", tags=["widgets"])
app.include_router(auth.router, prefix="/api/auth", tags=["auth"])
app.include_router(dashboard.router, prefix="/api/dashboard", tags=["dashboard"])
app.include_router(tracker.router, prefix="/api/tracker", tags=["tracker"])
app.include_router(notifications.router, prefix="/api/notifications", tags=["notifications"])

@app.get("/")
def root():
    return {"message": "Widgetly Backend API"}

@app.get("/health")
def health():
    return {"status": "ok"}