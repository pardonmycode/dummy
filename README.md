# Widgetly

AI-powered widget dashboard with health tracking, weather, and smart notifications.

## Features

- **Flexible Dashboard**: Drag & drop widgets, resize, multiple dashboards
- **AI-powered Widgets**: Weather, health trackers, events, daily briefing
- **Schema-based Data**: Versioned JSON schemas for each widget
- **Dark/Light Mode**: Automatic theme switching with ColorScheme
- **Localization**: German and English (ARB-based gen-l10n)

## Tech Stack

- **Frontend**: Flutter 3.50+ (iOS, Android, Web)
- **State Management**: Riverpod 3.x
- **Routing**: go_router
- **Backend**: FastAPI (Python) with SQLAlchemy
- **Database**: SQLite (dev) / PostgreSQL (prod)
- **Maps**: OpenStreetMap + flutter_map
- **Localization**: Flutter gen-l10n (ARB)

## Setup

```bash
# Clone repository
git clone https://github.com/pardonmycode/dummy.git
cd widgetly

# Install dependencies
flutter pub get

# Enable the pre-push checks (once per clone)
git config core.hooksPath .githooks

# Run the app with sample data (no backend needed)
flutter run

# Run the app with the real backend (see "Backend")
flutter run --dart-define=USE_API=true
```

With the real backend, `localhost` must point to the computer running it:

- **Web, desktop, iOS simulator:** works as is
- **Android emulator:** add `--dart-define=API_BASE_URL=http://10.0.2.2:8000/api`
- **Android phone over USB:** run `adb reverse tcp:8000 tcp:8000` first

Weather comes from [Open-Meteo](https://open-meteo.com/) (no API key, free for
non-commercial use). Nutrient trackers use the entries in the database.

## Backend

```bash
cd backend
python3 -m venv .venv && source .venv/bin/activate
pip install --require-hashes -r requirements.lock

# Postgres for local development (without DATABASE_URL the backend uses SQLite)
docker run -d --name widgetly-pg -e POSTGRES_USER=widgetly -e POSTGRES_PASSWORD=widgetly \
  -e POSTGRES_DB=widgetly -p 55432:5432 postgres:17-alpine
export DATABASE_URL="postgresql://widgetly:widgetly@127.0.0.1:55432/widgetly"
export SECRET_KEY="your-secret-key"

# Run the server; it applies the database migrations on start
uvicorn app.main:app --reload
```

The backend exposes a REST API documented at `backend/openapi.json`. Without `DATA_API_URL` it uses a built-in fake of the data API (events, nutrition, news); the contract for the real one is in [docs/DATA_API.md](docs/DATA_API.md).

### Database

- The schema changes only through Alembic migrations in `backend/migrations/versions` (`alembic revision --autogenerate -m "..."`, then read and fix the result). A test checks that the models and the migrations match.
- With several backend instances, run `alembic upgrade head` once per deployment and set `AUTO_MIGRATE=false`. Background jobs and scheduled refreshes are claimed through the database, so every instance can run them.

### Encryption keys

Personal data (tracker entries, AI results, jobs, cache) is encrypted with one data key per user. These data keys are encrypted with a master key from `ENCRYPTION_KEYS`. Deleting an account deletes its data key, so copies in backups can no longer be read.

```bash
# Create a master key; the output is one ENCRYPTION_KEYS entry
python -m app.crypto new-key 2026-12
export ENCRYPTION_KEYS="2026-12:<key>"

# Rotate: put the new key first, keep the old one, re-wrap, then drop the old one
export ENCRYPTION_KEYS="2027-06:<new key>,2026-12:<old key>"
python -m app.crypto rotate
```

Keep the master keys in a secrets manager and back them up separately from the database: without them the data cannot be read. Without `ENCRYPTION_KEYS`, development uses a key file in `~/.widgetly/`; production refuses to start.

### Behind a reverse proxy

Rate limits count per user, and requests without a login (such as `/login`) per client address. Behind a load balancer or reverse proxy that address is the proxy's, so all users would share one limit, and 5 failed logins by anyone would lock out everyone. Let uvicorn take the client address from `X-Forwarded-For`, and trust only the proxy:

```bash
uvicorn app.main:app --host 0.0.0.0 --proxy-headers --forwarded-allow-ips="10.0.0.5"
```

`--forwarded-allow-ips` lists the proxy's addresses (comma-separated). Use `"*"` only if the backend cannot be reached except through the proxy; otherwise anyone can send a made-up `X-Forwarded-For` and get a fresh limit with each request.

### Dependencies

`requirements.txt` lists the direct dependencies, `requirements.lock` pins everything with hashes. After changing `requirements.txt`, generate the lock file on Linux like CI. pip-compile only locks what the current platform needs; on a Mac it leaves out `greenlet`, which SQLAlchemy needs on Linux, and CI fails.

```bash
docker run --rm --platform linux/amd64 -v "$PWD":/work -w /work python:3.12-slim \
  sh -c "pip install -q pip-tools && pip-compile --generate-hashes --allow-unsafe --strip-extras -o requirements.lock requirements.txt"
```

## Build

```bash
# Web
flutter build web --release

# iOS
flutter build ios --release

# Android
flutter build apk --release
```

## Tests

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Analyze code
flutter analyze

# Golden images (rendered on Linux in Docker, like CI)
tool/update_goldens.sh

# End-to-end test: the real app against the real backend
tool/run_e2e.sh

# Backend tests (SQLite; set TEST_DATABASE_URL for Postgres)
cd backend && pytest tests/
TEST_DATABASE_URL=postgresql://widgetly:widgetly@127.0.0.1:55432/widgetly_test pytest tests/

# AI evals with a scripted model (add --real to use OpenAI)
cd backend && python -m app.ai.evals
```

## Project Structure

```
lib/
├── app/            # Router
├── core/           # Configuration, login, HTTP, storage, theme
├── features/       # Feature modules (auth, dashboard, settings, widgets)
├── generated/      # Generated localization files (do not edit)
├── l10n/           # ARB localization source files
└── main.dart       # App entry point

backend/
├── app/            # FastAPI application
├── fake_data_api/  # Fake of the data API, used until the real one exists
├── migrations/     # Alembic migrations
├── tests/          # Backend tests
├── openapi.json    # API specification (single source of truth)
├── requirements.txt
└── requirements.lock
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `SECRET_KEY` | JWT secret (required in production) | - |
| `DATABASE_URL` | Database connection string, SQLite or Postgres | `sqlite:///widgetly.db` |
| `ENVIRONMENT` | `production` requires `SECRET_KEY`, `ENCRYPTION_KEYS` and `DATA_API_URL`, and stops allowing every localhost port | - |
| `CORS_ORIGINS` | Extra allowed web origins, comma-separated | - |
| `ENCRYPTION_KEYS` | Master keys as `id:key,id:key`; the first one encrypts (see "Encryption keys") | development key file |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | Lifetime of an access token | `30` |
| `REFRESH_TOKEN_EXPIRE_DAYS` | Lifetime of a refresh token; each one works once | `30` |
| `AUTO_MIGRATE` | `false` skips the migrations on start | `true` |
| `RUN_BACKGROUND_WORKERS` | `false` runs no job workers and no scheduler in this instance | `true` |
| `OPENAI_API_KEY` | Key for the AI widgets; without it they show no AI data | - |
| `AI_ENABLED` | `false` turns all AI calls off (kill switch; restart needed) | `true` |
| `AI_DAILY_TOKEN_BUDGET` | AI tokens per user and day (UTC) | `50000` |
| `AI_GLOBAL_DAILY_TOKEN_BUDGET` | AI tokens of all users together per day (UTC); `0` means no limit | `1000000` |
| `RATE_LIMIT` | Requests per user (or per address without login), like `100/minute`; `/login` allows 5 a minute per address | `100/minute` |
| `MAX_REQUEST_BYTES` | Largest request body; larger requests get 413 | `1000000` |
| `DATA_API_URL` | Base URL of the data API; empty uses the built-in fake | - |
| `DATA_API_KEY` | Sent to the data API as `Authorization: Bearer` | - |
| `ALLOWED_LINK_DOMAINS` | Domains links in AI answers may point to, comma-separated (subdomains included) | `widgetly.example,openstreetmap.org,open-meteo.com` |
| `DEV_OAUTH` | `1` turns on the mock Apple/Google login (development only; ignored in production) | - |
| `DEV_ENDPOINTS` | `1` turns on the demo push and notification routes, which send made-up content (development only; ignored in production) | - |

The app reads its settings at build time, via `--dart-define=NAME=value`:

| Setting | Description | Default |
|---------|-------------|---------|
| `USE_API` | `true` uses the real backend and requires login | `false` (sample data) |
| `API_BASE_URL` | Backend URL including `/api` | debug: `http://localhost:8000/api`, release: `https://api.widgetly.app/api` |

## Documentation

- API spec: `backend/openapi.json`
- Data API contract: `docs/DATA_API.md`; data formats app and backend share: `contracts/widget_data/`
- Reviews: `docs/reviews/Review_ultimate.md`, `docs/reviews/Review_ultimate_2.md`, open items: `docs/todo/TODO_Offen.md`
- Architecture and how to add a widget: `docs/CONVENTIONS.md`

## License

MIT