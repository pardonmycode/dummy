# Widgetly Development Conventions

## Git Hooks

The repository ships one hook. Git does not enable it automatically:
run this **once per clone**.

```bash
git config core.hooksPath .githooks
git config core.hooksPath   # must print: .githooks
```

### pre-push: `.githooks/pre-push`
- Runs `flutter analyze --no-fatal-infos` (same rule as CI: errors and warnings block, infos do not)
- Runs `flutter test --reporter compact`
- Runs `pytest -q` in the backend directory, using `backend/venv` or `backend/.venv` if present
- Blocks the push if a check fails or if `flutter` or `pytest` is missing

## Quality Gates

| Tool | Command | Where |
|------|---------|-------|
| Flutter Analyzer | `flutter analyze --no-fatal-infos` | Pre-push (if enabled) + CI |
| Flutter Tests | `flutter test` | Pre-push (if enabled) + CI |
| Coverage (critical packages, at least 40%) | `flutter test --coverage && python3 tool/check_coverage.py` | CI |
| Backend Tests | `pytest` (in `backend/`) | Pre-push (if enabled) + CI |
| App + backend together | `tool/run_e2e.sh` | CI |
| Generated code is up to date | `build_runner build` + `git diff --exit-code` | CI |
| Web Build | `flutter build web --release` | CI |

## Conventions

- German UI strings for all user-facing text
- Theme follows the system setting (light and dark)
- Riverpod for state management
- Freezed for immutable data classes
- Always use `package:widgetly/` imports (never relative)
- Generated files in `lib/generated/` are excluded from analyzer

## Environment Variables

The app reads these at build time, not from the shell:

- `--dart-define=USE_API=true` - Use the real backend instead of sample data
- `--dart-define=API_BASE_URL=<url>` - Backend URL including `/api` (debug default: http://localhost:8000/api)
