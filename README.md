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
- **State Management**: Riverpod 2.x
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
pip install -r requirements.txt

# Set required environment variables
export SECRET_KEY="your-secret-key"
export DATABASE_URL="sqlite:///widgetly.db"

# Run the server
uvicorn app.main:app --reload
```

The backend exposes a REST API documented at `backend/openapi.json`.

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

# Backend tests
cd backend && pytest tests/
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
├── tests/          # Backend tests
├── openapi.json    # API specification (single source of truth)
└── requirements.txt
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `SECRET_KEY` | JWT secret (required in production) | - |
| `DATABASE_URL` | Database connection string | `sqlite:///widgetly.db` |
| `ENVIRONMENT` | `production` requires `SECRET_KEY` and stops allowing every localhost port | - |
| `CORS_ORIGINS` | Extra allowed web origins, comma-separated | - |

The app reads its settings at build time, via `--dart-define=NAME=value`:

| Setting | Description | Default |
|---------|-------------|---------|
| `USE_API` | `true` uses the real backend and requires login | `false` (sample data) |
| `API_BASE_URL` | Backend URL including `/api` | debug: `http://localhost:8000/api`, release: `https://api.widgetly.app/api` |

## Documentation

- API spec: `backend/openapi.json`
- Review history: `docs/reviews/`
- Architecture and how to add a widget: `docs/CONVENTIONS.md`

## License

MIT