# Widgetly Development Conventions

## Git Hooks

One automated quality gate is installed for this project:

### pre-push: `.githooks/pre-push`
- Runs `flutter analyze`
- Runs `flutter test --reporter compact`
- Runs `pytest -q` in the backend directory
- Blocks push if any check fails
- Installed via `core.hooksPath = .githooks`

## Quality Gates

| Tool | Command | Frequency |
|------|---------|-----------|
| Flutter Analyzer | `flutter analyze` | Pre-push (hook) + CI |
| Flutter Tests | `flutter test` | Pre-push (hook) + CI |
| Backend Tests | `pytest tests/` | Pre-push (hook) + CI |
| Web Build | `flutter build web --release` | CI |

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
