# Widgetly Development Conventions

## Git Hooks

Two automated quality gates are installed for this project:

### pre-commit: `hooks/flutter-test-gate.sh`
- Runs `flutter test` before each commit
- Blocks commit if any test fails
- Ensures all unit, widget, and integration tests pass

### pre-push: `hooks/backend-test-gate.sh`
- Runs `pytest tests/` before each push
- Blocks push if any backend test fails
- Activates virtualenv automatically if present

## Quality Gates

| Tool | Command | Frequency |
|------|---------|-----------|
| Flutter Analyzer | `flutter analyze` | Every commit |
| Flutter Tests | `flutter test` | Pre-commit (hook) |
| Backend Tests | `pytest tests/` | Pre-push (hook) |
| Code Format | `flutter format --set-exit-if-changed .` | CI |
| Backend Lint | `pyright app/` | CI |
| Backend Format | `ruff check --diff app/` | CI |

## Conventions

- German UI strings for all user-facing text
- Dark theme as default (light theme optional)
- Riverpod for state management
- Freezed for immutable data classes
- Always use `package:widgetly/` imports (never relative)
- Generated files in `lib/generated/` are excluded from analyzer

## Environment Variables

- `USE_API=1` - Use real API instead of mock data
- `API_BASE_URL` - Override API base URL (default: http://localhost:8000/api)
