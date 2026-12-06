# Widgetly: Ultimate Review 2

**Date:** 2026-12-06  
**Scope:** the whole repository on branch `review-fixes` at commit `6f10d3c`: the Flutter app, the FastAPI backend, the fake data API, CI, tooling and the docs. The first review ([Review_ultimate.md](Review_ultimate.md)) is the baseline: its findings are all fixed or decided, so this review looks for what is still wrong after those fixes.  
**Bottom line:** The security basics are now solid: authentication everywhere, encryption, refresh tokens, sync. What is left are bugs at the seams. App and backend disagree on the party data. A single bad tracker entry breaks a tracker for good. A failing job silently kills its worker. On SQLite, a deleted account's token opens the next new account. All of them are small to fix.

---

## 0. Status

All findings are fixed on `review-fixes` (commits `4a959e6` to `39580e2`). How it was verified is at the end of this section.

| ID | Status | What was done / what is open |
|---|---|---|
| R2-H1 | Fixed | The app reads the backend's format (`partiesFromJson`, old keys as a fallback). Events without coordinates are listed but not put on the map. The sample data uses the backend format. One shared example, `contracts/widget_data/parties.json`, is checked by both sides: `backend/tests/test_contracts.py` (schema, sources, same keys as a real pipeline run) and `test/contracts_test.dart` (parser and tile). Also found and fixed: the envelope `sources` of AI widgets were always empty (see the finding). |
| R2-H2 | Fixed | `value` must be finite, above 0 and at most 100,000. The unit must match the tracker (`TRACKER_UNITS`). `note` is limited to 500 characters, `meal_name` to 200, `unit` to 10. A timestamp may be at most one day in the future. A bad entry that is already stored is skipped when reading. 422 answers no longer echo the input; with NaN in it, they failed too. Tests: `tests/test_tracker_validation.py`. |
| R2-H3 | Fixed | The worker catches every error per job, marks the job failed and keeps running. Tests: `tests/test_job_worker.py`. |
| R2-H4 | Fixed | `token_version` starts at a random number. `ENVIRONMENT=production` refuses SQLite. Tests: `tests/test_refresh_tokens.py`. |
| R2-M1 | Fixed | When the failure is temporary (no network, timeout, 5xx, 429, a backend error), the tile shows its cached data as offline, with a cloud icon. A wrong request (4xx) shows the error. Every state offers refresh, configure and open. Riverpod retries failed requests on its own; those retries no longer hide the failure behind a spinner. Tests: `test/review2_app_test.dart`. |
| R2-M2 | Fixed | Widgets without a prompt are answered directly: no pipeline run, no trace. A stored result is used while it is fresh (15 minutes, parties 30). Otherwise the pipeline runs and a valid answer is stored; if the pipeline fails, the stored result comes back marked `stale`. Parties share one cache entry per city. Tests: `tests/test_stored_results.py`. |
| R2-M3 | Fixed | Events are matched by link, else by name, else by name and start. All facts come from the tool, and a fact the tool lacks is left out. Each tool event appears once. The link filter runs again on the tool's links. New eval case `party_facts_come_from_the_tool`; the injection case now also poisons a link in the tool data. Tests: `tests/test_ai_safety.py`. |
| R2-M4 | Fixed | Only offered tools run; any other tool call gets an error result. |
| R2-M5 | Fixed | `get_weather` uses Open-Meteo, like the weather widget. When the service fails, it returns an error instead of made-up values. The OpenWeatherMap path and `OPENWEATHER_API_KEY` are gone, and `open-meteo.com` is now an allowed link domain. Neither the tests nor the scripted eval run (`python -m app.ai.evals`) use the network. |
| R2-M6 | Fixed | ASGI body limit `MAX_REQUEST_BYTES` (1 MB, also for chunked bodies). At most 50 dashboards per user. Length limits on dashboard names, notification fields and device tokens. Tests: `tests/test_limits.py`. |
| R2-M7 | Fixed | The push and trigger routes answer 404 unless `DEV_ENDPOINTS=1` is set, and never in production. The same rule now covers `DEV_OAUTH`, which used to work in production too. |
| R2-M8 | Fixed | `AI_ENABLED=false` turns AI off. `AI_GLOBAL_DAILY_TOKEN_BUDGET` caps the tokens of all users together (default 1,000,000; 0 means no limit). Tests: `tests/test_ai_limits.py`. |
| R2-M9 | Fixed | One `goalProgress` and one `TrendBanner` (`lib/features/widgets/core/goal_trend.dart`) for weight, body fat and heart rate. Progress works for losing and gaining. "Goal reached" appears only once the goal is reached coming from the start, and there is a new "kg to gain" text. Colors: green towards the goal, amber away from it, grey when stable. This differs from section 3: with a weight-gain goal, a falling weight is amber. 18 golden images were regenerated. |
| R2-M10 | Fixed | `openapi.json` is regenerated. `tests/test_openapi.py` fails while it is out of date. |
| R2-M11 | Fixed | New README section "Behind a reverse proxy". The login limiter uses the same address function as the other limits. A test runs it behind uvicorn's `ProxyHeadersMiddleware`. |
| R2-L1 | Fixed | Data keys are created only for existing users. Late writes for a deleted user are dropped: job result, widget result, cache. |
| R2-L2 | Fixed | Unknown emails and OAuth accounts are checked against a dummy hash. The password is limited to 72 bytes, the name to 100 characters. |
| R2-L3 | Fixed | The refresh token is stored first. A test checks the write order. |
| R2-L4 | Fixed | The app treats `invalid` as an error. |
| R2-L5 | Fixed | Removed: `has_sources`, `contains_factual_data`, `validate_quellenpflicht`, the DuckDuckGo search, the OpenWeatherMap path, `GET /widgets/available`, `queue_size`, and the app's `getTemplates` and `applyTemplate`. `repair_json` no longer has a bare `except`. Also found and fixed: `get_route` sent no coordinates to OSRM, so every route failed. |
| R2-L6 | Fixed | The link regex ignores case. |
| R2-L7 | Fixed | The mock FCM service keeps the last 1,000 messages. The scheduler deletes push logs after 30 days. Field limits as in R2-M6. |
| R2-L8 | Fixed | Widgets change only through `/sync`. `PUT /dashboard/{id}` only renames and raises `version`. `POST /dashboard/` creates an empty dashboard. `/templates/{id}/apply` and `/import` are removed; the app does both locally and then syncs. |
| R2-L9 | Fixed | `jobs/stats` shows only the user's own jobs. The job limit is checked under a lock on the user's row, tested on SQLite and Postgres. |
| R2-L10 | Fixed | CI runs with `permissions: contents: read`. |
| R2-L11 | Fixed | The README table now lists `AI_ENABLED`, `AI_GLOBAL_DAILY_TOKEN_BUDGET`, `RATE_LIMIT`, `MAX_REQUEST_BYTES`, `DEV_OAUTH` and `DEV_ENDPOINTS`. |
| R2-L12 | Fixed | Defaults shown after a load error are marked provisional. |
| 3.5 | Decided | The trackers share logic, not a look (R2-M9). |
| Detail view | Built | "Open details" opens `/widget/:id`: full width, the full system text size, all sources, the time of the data, refresh and configure. It uses the same view code and the same data as the tile. Tested at 200 % text. |

**How it was verified:**
- Backend: 315 tests pass on SQLite and on Postgres.
- App: `flutter analyze` finds no issues, and 390 Flutter tests pass. Coverage of the critical packages is 88.5 %.
- Golden images in Docker: 146 pass; the 18 of weight, body fat and heart rate were regenerated on purpose.
- Also passed: the E2E test, the scripted evals (13/13) and `flutter build web --release`. `build_runner` reported no changes.
- Every new test was also run against the code with its fix removed, and it failed.
- CI passed on commit `39580e2` (run 47692648588): analyze, Flutter tests with the golden images on Linux, backend tests on SQLite and Postgres, E2E and the web build.

---

## How this review was done

- I read every backend module (API, AI pipeline, tools, grounding, crypto, sync, jobs, scheduler, notifications), the fake data API, and the whole Flutter app except generated files. I compared the app's widget parsers with the backend's schemas and eval answers.
- I ran the baseline: `pytest` 212 passed (SQLite), `flutter analyze` 0 issues. The CI run 47671454970 for `6f10d3c` was green in all six jobs.
- I wrote a probe script and ran it against a throwaway copy of the backend (SQLite, no OpenAI key). It confirmed 8 findings; the output is in Appendix A.
- "Verified" below means the probe or a test reproduced it. The other findings come from reading the code.
- Severity levels are the same as in the first review: **Critical** (exploitable or loses data right now), **High** (a core feature is broken, or a security hole with preconditions), **Medium** (will hurt soon), **Low** (cleanup).

---

## 1. Verdict

| Area | Score /10 | Change since review 1 | Why |
|---|---|---|---|
| Security and privacy | 7 | from 1 | Auth on every route, per-user envelope encryption, rotating refresh tokens, crypto-shredding. Left: token reuse after account deletion on SQLite, no request size limit, demo endpoints with invented content. |
| Backend architecture | 7 | from 4 | State in the database, migrations, claims with conditional updates. Left: a job worker dies on the first failing write. |
| AI pipeline | 6 | from 2 | Real tool calling, JSON output, schema check, source rules, link filter, evals. Left: events are checked by name only, tools that were not offered still run, the weather tool invents data without a key. |
| App | 7 | — | Typed models, per-user storage, token refresh, goldens. Left: the party widget cannot read the backend's answer, offline tiles show errors instead of cached data, progress bars point the wrong way. |
| Tests and CI | 8 | from 3 | 371 Flutter tests, 212 backend tests on two databases, E2E, goldens, coverage gate. Left: no contract test between app and backend for AI widgets, which is how the party mismatch slipped through. |
| Docs | 7 | from 3 | Honest status tables. Left: `openapi.json`, called the "single source of truth", is out of date. |

---

## 2. Findings

### High

**R2-H1. The party widget shows nothing with the real backend.**  
[parties_widget.dart:74](../../lib/features/widgets/types/parties/parties_widget.dart#L74), [validation.py:25](../../backend/app/ai/validation.py#L25)
- The backend schema for `party_recommendations` (and the grounded answers in the evals) has `name`, `location`, `start`, `link` and `coordinates: {lat, lon}`.
- The app reads `venue`, `time` and top-level `lat`/`lng`, and skips every event whose `lat` and `lng` are both 0 ([parties_widget.dart:84](../../lib/features/widgets/types/parties/parties_widget.dart#L84)). Every real event is skipped, so the widget always says "no events".
- The tests did not catch it because the app's sample data uses the app's own keys, and the E2E test does not cover parties.
- Found while fixing it: for every AI widget the envelope `sources` stayed empty, because the model names its sources in `data.sources`, not at the top. The tile reads the top level, so it never showed a source.
- **Fix:** read the backend's format in the app (keep the old keys as a fallback), change the sample data to the backend format, and add one shared example answer that both test suites check: the backend validates it against the schema, the app parses it.

**R2-H2. One bad tracker entry breaks that tracker for good.** Verified.  
[tracker.py:19](../../backend/app/api/tracker.py#L19)
- `value` is any float. Python's JSON parser accepts `NaN` and `Infinity`, so `{"value": NaN}` is stored (encrypted).
- Every later read of that tracker answers 500, because the response cannot be encoded as JSON. That includes `GET /tracker/{type}/entries`, so the user cannot even find the entry to delete it.
- `unit`, `note` and `meal_name` have no length limit. The unit is not checked against the tracker (C3 in review 1 asked for that), and the timestamp may be any date.
- **Fix:** finite values in a sane range, one allowed unit per tracker (the app's units), length limits, timestamps not in the future.

**R2-H3. A failing job silently kills its worker.** Verified.  
[job_queue.py:204](../../backend/app/ai/job_queue.py#L204)
- The worker loop only guards `claim_next`. If `finish()` raises (database error, constraint violation, a key problem), the exception ends the worker task.
- Nothing restarts it. With the default of 3 workers, three such errors and the instance runs no jobs at all, while the API keeps accepting them.
- One way to trigger it: delete an account while one of its jobs runs. `finish()` then tries to create a data key for a user that no longer exists, which fails on Postgres (foreign key) and leaves orphan rows on SQLite (see R2-L1).
- **Fix:** catch everything per job in the loop, mark the job failed, log it, keep going.

**R2-H4. On SQLite, a deleted account's access token opens the next new account.** Verified.  
[auth.py:63](../../backend/app/auth.py#L63), [models.py:71](../../backend/app/models.py#L71)
- SQLite gives a new row `max(id) + 1`. After the newest account is deleted, the next signup gets the same ID.
- Access tokens carry only `sub` (the ID) and `ver` (`token_version`, which starts at 0 for everyone). The deleted user's token still has 30 minutes to live and matches the new account: the probe read the new user's profile with it.
- Postgres sequences never reuse IDs, so production on Postgres is not affected. But `DATABASE_URL` defaults to SQLite, and production does not refuse it.
- **Fix:** start `token_version` at a random number for every new user, so an old token never matches a new account. Refuse SQLite when `ENVIRONMENT=production`.

### Medium

**R2-M1. Offline, every tile shows an error instead of its cached data, and an error tile cannot be fixed.**  
[widget_card_builder.dart:61](../../lib/features/dashboard/ui/widget_card_builder.dart#L61)
- The local cache is only shown while a request is loading. When the request fails (offline, timeout, 5xx), the tile switches to "error" and the cached data disappears. `WidgetDataState.offline` exists for this case but is never used.
- The error tile has no "refresh" and no "configure" action. A weather tile with a misspelled city (the backend answers 404) can only be deleted.
- **Fix:** on an error, show the cached data as "offline"; give the error tile refresh and configure.

**R2-M2. `GET /widgets/{id}/data` uses stored AI results wrongly, and pays for it.** Partly verified.  
[widgets.py:152](../../backend/app/api/widgets.py#L152)
- If a stored result exists (from a schedule, job or stream), it is returned forever and never refreshed by this route.
- If none exists, the route runs the pipeline but never stores the result. So the app (which only uses this route) never gets the "last valid data" fallback that H4 of review 1 promised: when the AI fails, the tile shows an error although a good answer was there 6 minutes ago.
- Widgets without a prompt (tasks, steps, mood, briefing, …) also go through the pipeline and write an AI trace row on every request (probe: 3 requests, 3 traces).
- The party answer depends only on the city, but it is cached per user, so the AI cost grows with the number of users instead of the number of cities (section 4.1 of review 1).
- **Fix:** answer widgets without a prompt directly. Use a stored result only while it is fresh; otherwise run the pipeline, store a valid answer, and fall back to the stored one (marked stale) when the pipeline fails. Share the party cache per city, like weather.

**R2-M3. Party events are checked by name only.**  
[grounding.py:97](../../backend/app/ai/grounding.py#L97)
- An event is kept if its name appears in the tool data. The model can keep the name and change the start time, the venue, the price or the coordinates, and the answer still passes.
- Names repeat (the fake API has 40 names; real listings have many "Techno Night"s), so a name alone does not identify an event.
- **Fix:** match the tool event (by link, else by name and start, else a unique name) and take the facts (start, end, location, coordinates, price, link) from it. The model only picks and describes.

**R2-M4. Tools that were not offered to the model still run.** Verified.  
[pipeline.py:299](../../backend/app/ai/pipeline.py#L299)
- `execute_tool` dispatches any known tool name. The party prompt offers only `search_events`, but a tool call for `geocode`, `get_route` or `web_search` (DuckDuckGo scraping) is executed anyway. The probe did exactly that.
- A model that is confused, or steered by text in tool data, can make the backend call third-party services that review 1 flagged for their terms (M6, M7).
- **Fix:** run only the tools that were offered; answer anything else with an error.

**R2-M5. The weather tool invents data when no OpenWeatherMap key is set.**  
[pipeline.py:329](../../backend/app/ai/pipeline.py#L329)
- Without `OPENWEATHER_API_KEY` it returns 20 °C, "Wolken", with the source "OpenWeatherMap (mock)". Production does not require the key, so `weather_summary` (and the `weather` alias in jobs, schedules and the stream) would present made-up weather as fact.
- The app's weather tile already uses Open-Meteo, which needs no key ([weather.py](../../backend/app/weather.py)).
- **Fix:** the tool uses the same Open-Meteo code; remove the OpenWeatherMap path and its mock.

**R2-M6. Requests have no size limit.** Verified.
- Uvicorn and FastAPI accept any body size. The probe imported a 20 MB dashboard; there is no limit on the number of dashboards either, nor on the size of a widget's config in a sync.
- One logged-in user can fill the database and the memory of the instance.
- **Fix:** a body size limit for the whole API (1 MB is far above what the app sends), a maximum number of dashboards per user, and length limits on the free-text fields.

**R2-M7. Demo endpoints create invented notifications in production.** Verified.  
[notifications.py:328](../../backend/app/api/notifications.py#L328)
- `POST /notifications/push/weather-alert` stores a fixed storm warning for Berlin ("Windböen bis 100 km/h"). `/push/ai-insight` stores "Deine Schlafqualität hat sich verbessert", `/push/party-reminder` a "Silvester-Party", and `/trigger` and `/push` take any text.
- They only reach the caller's own account, but an invented storm warning or health insight breaks the project's own rule that facts must come from a real source.
- **Fix:** only when development endpoints are switched on (`DEV_ENDPOINTS=1`, never in production), like the mock OAuth login.

**R2-M8. The AI kill switch cannot be switched on.**  
[pipeline.py:56](../../backend/app/ai/pipeline.py#L56)
- `set_ai_kill_switch` is never called, and the flag lives in one process. Review 1 (C4) noted this; it is still open.
- There is a budget per user but none for the whole service, so many accounts (or one bug in the scheduler) can still run up the bill.
- **Fix:** `AI_ENABLED=false` switches all AI calls off. `AI_GLOBAL_DAILY_TOKEN_BUDGET` stops AI calls for everyone once the day's total is reached; it is read from the existing `ai_usage` table, so it works across instances.

**R2-M9. Progress and trend in the body trackers are wrong (found while looking at 3.5).**  
[weight_tracker_widget.dart:63](../../lib/features/widgets/types/weight/weight_tracker_widget.dart#L63), [body_fat_tracker_widget.dart:54](../../lib/features/widgets/types/body_fat/body_fat_tracker_widget.dart#L54), [heart_rate_tracker_widget.dart:114](../../lib/features/widgets/types/heart_rate/heart_rate_tracker_widget.dart#L114)
- Weight and body fat compute progress as `(current - start) / (start - goal)`. For a weight loss that is negative, so the bar stays at 0 % although the user is a third of the way there (the sample data shows it).
- Weight says "Ziel erreicht" whenever `current <= goal`, which is wrong for a goal above the start (gaining weight).
- Body fat and resting heart rate show a rising trend as "stabil". Heart rate uses a broken-heart icon for "improving".
- The three trackers each have their own trend code, which is how they drifted apart.
- **Fix:** one shared calculation for goal progress and one shared trend banner (falling, rising, stable) for weight, body fat and heart rate. This also answers the open question 3.5, see section 3.

**R2-M10. `openapi.json` is out of date.** Verified.  
[backend/openapi.json](../../backend/openapi.json)
- The README calls it the "single source of truth", but it lacks `/auth/refresh`, `/auth/logout`, `/auth/logout-all` and `/widgets/schedules`, and other routes changed.
- **Fix:** regenerate it, and add a test that fails when the file and the app differ.

**R2-M11. Behind a reverse proxy, all users share one rate limit.**  
[auth.py:25](../../backend/app/auth.py#L25), [auth.py:61](../../backend/app/auth.py#L61)
- Login limits and limits for requests without a token use `request.client.host`. Behind a load balancer that is the proxy's address, so 5 failed logins per minute by anyone lock out everyone.
- Uvicorn only takes the address from `X-Forwarded-For` when it runs with `--proxy-headers` and trusts the proxy (`--forwarded-allow-ips`). Nothing in the repo says so.
- **Fix:** document how to run the backend behind a proxy, and use the same key function for the login limit.

### Low

- **R2-L1. Keys for deleted users.** `crypto.user_cipher` creates a data key when a user has none ([crypto.py:200](../../backend/app/crypto.py#L200)). A job, cache write or refresh that finishes after the account was deleted therefore creates a key (and rows) for a user who no longer exists. **Fix:** create a key only for an existing user; late writes for a deleted user are dropped.
- **R2-L2. Login details.**
  - An unknown email skips bcrypt, so the response time tells whether an account exists. **Fix:** check against a dummy hash.
  - The password has no maximum length. bcrypt 4.2 cuts it at 72 bytes without a word, bcrypt 5 raises an error (a 500). The name has no limit at all. **Fix:** at most 72 bytes for the password, 100 characters for the name.
- **R2-L3. Token order on the device.** The app stores the new access token before the new refresh token ([auth_service.dart:172](../../lib/core/services/auth_service.dart#L172)). If the app dies in between, the next refresh sends the already used token, the backend sees a reuse and ends the session. **Fix:** store the refresh token first.
- **R2-L4. An invalid AI answer replaces the cached tile.** The app caches every answer that is not `unavailable` ([widget_data_providers.dart:25](../../lib/features/dashboard/application/widget_data_providers.dart#L25)). An `invalid` answer has empty data and overwrites the last good data on the device. **Fix:** treat `invalid` like `error`, so the cached data stays.
- **R2-L5. Dead code.**
  - In the backend: `contains_factual_data`, `validate_quellenpflicht` and `has_sources` in `validation.py` (replaced by `grounding.py`); DuckDuckGo scraping (`web_search`), which no prompt uses; the OpenWeatherMap path (R2-M5); `GET /widgets/available`, which lists 8 of 34 types.
  - In the app: `getTemplates` and `applyTemplate` in `DashboardSyncService` (the template sheet uses local templates).
- **R2-L6. The link filter misses upper-case schemes in text.** The URL pattern in text is case-sensitive ([grounding.py:31](../../backend/app/ai/grounding.py#L31)), so `HTTPS://evil.example` passes. Links in `link`/`url` fields are checked correctly.
- **R2-L7. Things that grow forever.** The mock FCM service keeps every sent message in memory ([push_notifications.py:105](../../backend/app/push_notifications.py#L105)); push logs are never deleted. Notification and device-token fields have no length limits.
- **R2-L8. Old dashboard routes bypass sync.** `PUT /dashboard/{id}`, `POST /templates/{id}/apply` and `POST /import` write layouts without raising `version` and in another format (`widget_type`, no `id`), so a later sync drops those widgets without a word. `/import` also accepts a non-text name (500 on Postgres). The app uses none of them.
- **R2-L9. Job details.** `GET /widgets/jobs/stats` shows every logged-in user the size of the global queue. The "5 active jobs" check and the insert are separate steps, so parallel requests can pass it.
- **R2-L10. CI token.** The workflow does not restrict `GITHUB_TOKEN` (`permissions:`), so it gets the repository default, which may include write access.
- **R2-L11. Docs.** The README's variable table lacks `RATE_LIMIT` and `DEV_OAUTH` (and the new AI switches).
- **R2-L12. Defaults after a load error.** When the stored dashboard cannot be read, the app shows the default widgets but does not mark them as untouched defaults ([dashboard_notifier.dart:77](../../lib/features/dashboard/application/dashboard_notifier.dart#L77)), so the next sync adds them to the dashboard on the server.

---

## 3. Open questions from TODO_Offen.md, with a recommendation

**3.5 Should similar trackers look the same?** Recommendation: **no, but they should share their logic.**
- Weight, body fat, resting heart rate, sleep and distance show different things on purpose: heart rate zones, sleep phases, distance per day. Forcing one layout would drop exactly that information.
- What they share is the same idea, "value, goal, trend", and that is where they drifted apart (R2-M9). So: one function for goal progress and one trend banner, used by weight, body fat and heart rate. The colors mean the same everywhere: falling is green, rising is amber, stable is grey.

**Detail view per widget.** Tiles cap text at 135 %, so someone who needs 200 % cannot read a tile at that size. Recommendation: **build it now.** "Öffnen" in each tile's menu opens the widget on its own page, at full width, with the full system font size and its sources, plus refresh and configure. It uses the same view code as the tile, so no widget needs extra work.

---

## 4. What's good (keep it)

- **The fixes from review 1 are real.** Every finding I re-checked holds: auth on every route, per-user cache, encryption with crypto-shredding, rotating refresh tokens with reuse detection, per-widget sync with tombstones, database claims for jobs and schedules.
- **Tests that test the right thing.** Migration drift tests, model-vs-migration checks, evals that fail without the link filter, goldens per size and theme, E2E with two devices and a forced logout.
- **Careful client state.** The dashboard per user, late sync answers that are dropped, and token refresh shared between parallel requests are all handled with tests.
- **Honest docs.** `TODO_Offen.md` and the status table say what is done and what is not.

---

## 5. Action plan

All of it is small; this is the order I would do it in.

1. **Data safety first:** R2-H2 (tracker validation), R2-H3 (worker), R2-H4 (token after deletion), R2-L1.
2. **Make the party widget work:** R2-H1 with a shared contract example, then R2-M3 (facts from the tool) and R2-M2 (stored results, shared cache).
3. **AI safety and cost:** R2-M4, R2-M5, R2-M8, R2-L6.
4. **Limits and demo endpoints:** R2-M6, R2-M7, R2-L2, R2-L7, R2-L8, R2-L9.
5. **App:** R2-M1, R2-M9 (with 3.5), the detail view, R2-L3, R2-L4, R2-L12.
6. **Docs and CI:** R2-M10, R2-M11, R2-L5, R2-L10, R2-L11.

Not in code: a real device test, a cloud KMS once the hosting is chosen, real push notifications, the real data API and the legal items from review 1 stay as listed in `TODO_Offen.md`.

---

## Appendix A: Probe output

The probe ran against a throwaway copy of the backend: SQLite, no OpenAI key (mock provider), background workers off.

```text
1 POST value NaN, any unit: 200
1 GET /api/widgets/protein_tracker/data -> 500: Out of range float values are not JSON compliant: nan
1 GET /api/tracker/protein/entries -> 500: Out of range float values are not JSON compliant: nan
2 import 20 MB layout: 200
3 fake storm warning stored: 200 ⚠️ Wetterwarnung: Berlin
4 offered: ['search_events'] -> executed: ['geocode'] {'error': 'Empty address', 'lat': None, 'lon': None}
5 worker alive after a failing finish(): [False]
6 deleted user's token after a new signup: 200 {'id': 2, 'email': 'c@example.com', 'name': 'P'}
7 traces written by 3 GET /widgets/tasks/data: 3
8 openapi.json up to date: False missing: ['/api/auth/logout', '/api/auth/logout-all', '/api/auth/refresh', '/api/widgets/schedules']
```
