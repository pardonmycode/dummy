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
| Coverage (critical packages, at least 60%) | `flutter test --coverage && python3 tool/check_coverage.py` | CI |
| Backend Tests | `pytest` (in `backend/`), SQLite and Postgres | Pre-push (SQLite, if enabled) + CI (both) |
| Golden images per widget, size and theme | part of `flutter test` on Linux; locally `tool/update_goldens.sh --check` (Docker) | CI |
| App + backend together | `tool/run_e2e.sh` | CI |
| Generated code is up to date | `build_runner build` + `git diff --exit-code` | CI |
| Web Build | `flutter build web --release` | CI |

## Conventions

- German UI strings for all user-facing text
- Theme follows the system setting (light and dark). Take colors from the
  theme: `context.colors` (the `ColorScheme`, for example `error` and
  `onSurfaceVariant`) and `context.appColors` (`success`, `warning`). Fixed
  `Colors.*` values are only for a widget's own color (`definition.color`).
- Riverpod 3 for state management (`Notifier`/`AsyncNotifier`, no legacy
  `StateNotifier`/`StateProvider`)
- Freezed for immutable data classes
- Always use `package:widgetly/` imports (never relative)
- Generated files in `lib/generated/` are excluded from analyzer
- Data on the device that belongs to one user is stored per user
  (`DashboardOwner.keyFor`), or deleted at logout like the widget cache. The
  next user on the same device must not see it or sync it into their account.

## Architecture

```text
lib/
  app/                 router (may know every feature)
  core/                config, HTTP, login, storage, theme (knows no feature)
  features/<feature>/
    data/              repositories, storage, backend requests
    application/       Riverpod notifiers and state
    ui/                pages, sheets, dialogs
  features/widgets/
    core/              WidgetDefinition, shared types and shared widget
                       logic (goal_trend.dart: goal progress, trend banner)
    types/<widget>/    one folder per widget: UI, data model, sample data
    registry.dart      the one list of all widgets
```

- Dependencies point down only: `ui` -> `application` -> `data` -> `core`.
  `test/architecture_test.dart` checks the most important import rules.
- Shared objects (config, HTTP client, cache, registry) are Riverpod providers,
  not global variables. Settings come from `appConfigProvider`.
- Logic that several widget types use goes to `features/widgets/core/`;
  widget types must not import `features/widgets/ui/` (the architecture
  test checks this).
- A tile and its detail page (`/widget/:id`) get their data and state from
  `watchShownData` and draw it with `WidgetStateView`. Anything else that
  shows widget data uses them too, so offline and error states look the
  same everywhere.

### Add a widget

1. Add its ID to `WidgetTypeIds`, also to `WidgetTypeIds.all`.
2. Create `types/<widget>/` with a `WidgetDefinition<YourData>`. The data is
   a typed model (Freezed with `fromJson`, `@Default` for every field the
   backend may leave out); `parseData` is
   `parseTyped(data, YourData.fromJson, const YourData())`, so malformed
   data shows the empty widget instead of an error. `sampleData` is
   required and uses the keys that the model reads.
3. Register it in `registry.dart`.
4. Run `tool/update_goldens.sh` and commit the new images.

`test/sample_data_test.dart` then renders it in every supported size, also
with the largest system font. The smallest tile is about 260 × 260 pixels
(three columns at 800 pixels), including a source line below the widget, so
keep small layouts compact. Tiles grow text only up to 135 %
(`WidgetCard.maxTextScale`); the detail page shows the same view at the
full system text size. Put two texts side by side in a `Wrap`, not a
`Row`, so the second one moves down instead of overflowing.
For real data, the backend must also support the ID
(`backend/app/api/widgets.py`). A tracker that saves entries must also be added
to `_trackerTypes` in `api_widget_data_repository.dart` and, with its unit, to
`TRACKER_UNITS` in `backend/app/tracker_store.py`.
If app and backend share a data format that the app's sample data does not
cover, add an example to `contracts/widget_data/` and check it on both sides
(`backend/tests/test_contracts.py`, `test/contracts_test.dart`).

## Backend

- The schema changes only through Alembic migrations
  (`backend/migrations/versions`); never `create_all` or manual SQL.
  `tests/test_migrations.py` fails if models and migrations differ.
- Health and other personal data is stored only through
  `app/tracker_store.py` (tracker entries) and `app/widget_results.py`
  (AI results). Both encrypt with the user's data key (`app/crypto.py`).
  A new table with personal data needs the same, and an entry in
  `app/account.py`, so deleting an account deletes it.
- State that several instances share (cache, budget, jobs, schedules,
  traces) lives in the database, not in process memory.
- Facts for the AI come from the data API (`app/data_api.py`, contract in
  `docs/DATA_API.md`). Tool results go to the model as data, never as
  instructions; answers are checked in `app/ai/grounding.py`. Facts the
  user acts on (place, time, price, link) are copied from the tool data,
  not taken from the model's answer.
- A tool only runs if it was offered for this widget. A tool that cannot
  get its data returns an error, never made-up values.
- Dashboard widgets change only through `POST /dashboard/sync`; the other
  dashboard routes create, rename and delete.
- Routes for demos and manual tests depend on `dev_endpoints_only`
  (`DEV_ENDPOINTS=1`, never in production). Use `dev_switch()` from
  `app/config.py` for any new switch of this kind.
- Every text field a client sends has a maximum length, and every list a
  user can grow has a limit per user.
- After changing routes or models, run `python generate_openapi.py`;
  `tests/test_openapi.py` fails while `openapi.json` is out of date.
- Routes without `await` are plain `def`, so FastAPI runs them in its
  thread pool; async routes call the database through `run_in_threadpool`.

## Environment Variables

The app reads these at build time, not from the shell:

- `--dart-define=USE_API=true` - Use the real backend instead of sample data
- `--dart-define=API_BASE_URL=<url>` - Backend URL including `/api` (debug default: http://localhost:8000/api)
