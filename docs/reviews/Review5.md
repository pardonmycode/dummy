# Review5 – Widgetly (Flutter + FastAPI)

**Datum:** 2026-11-30
**Geprüfter Stand:** `bd1d963` („fix: use English for schema validation error messages"), Branch `main`
**Vorgänger:** [Review4.md](Review4.md), außerdem [Review4-updates.md](Review4-updates.md) und [flutter-review-2026-12-01.md](flutter-review-2026-12-01.md)
**Anlass:** 35 neue Commits seit Review4. Laut `Review4-updates.md` und dem neuen Flutter-Review sind fast alle Punkte erledigt. Dieses Review prüft das mit echten Läufen.

---

## Inhalt

0. [Fazit in 30 Sekunden](#0-fazit-in-30-sekunden)
1. [Wie geprüft wurde](#1-wie-geprüft-wurde)
2. [Status aller Review4-Punkte](#2-status-aller-review4-punkte)
3. [Neue kritische Befunde (R1–R4)](#3-neue-kritische-befunde-r1r4)
4. [Offen aus Review4, mit Anleitung](#4-offen-aus-review4-mit-anleitung)
5. [Neue kleinere Befunde (Q1–Q10)](#5-neue-kleinere-befunde-q1q10)
6. [Prozess: was besser wurde, was nicht](#6-prozess-was-besser-wurde-was-nicht)
7. [Fahrplan](#7-fahrplan)
8. [Linksammlung](#8-linksammlung)

---

## 0. Fazit in 30 Sekunden

**Das war eine gute Runde.** Zum ersten Mal sind Analyzer und Flutter-Tests wirklich grün, und viele Review4-Punkte sind sauber gelöst. Es bleiben aber drei Arten von Problemen:

1. **CI ist trotzdem rot.** Das liegt nicht am Code, sondern an zwei Konfigurationsfehlern im Workflow (R1).
2. **Ein neues Feature hat einen schweren Bug eingebaut:** Die Paginierung leert das Dashboard (R2).
3. **„Erledigt" heißt manchmal nur „Datei existiert"**: Login ohne Wirkung (R3), Git-Hooks, die nie blockieren (R4).

| Messwert | Review4 | Jetzt | |
|---|---|---|---|
| `flutter analyze` | 161 Issues | **No issues found!** | ✅ |
| `flutter test` | 94 ✓ / 1 ✗ | **96 ✓ / 0 ✗** | ✅ |
| `pip install -r requirements.txt` | bricht ab | **läuft** | ✅ |
| `python -m pytest` (Backend) | 67 ✓ (nur mit Workaround) | **67 ✓** | ✅ |
| `pytest` (so wie CI es aufruft) | – | **5 Collection-Errors** | ❌ R1 |
| GitHub-CI | 36 × rot | **weiter rot** (Jobs `test` und `backend_test`) | ❌ R1 |
| Coverage kritische Pakete | – | **45,4 %** (Schwelle 40 %, würde bestehen) | ✅ |
| Review4-Punkte erledigt | – | **27 von 41** voll, 6 teilweise | 🟡 |

---

## 1. Wie geprüft wurde

| Prüfung | Befehl | Ergebnis |
|---|---|---|
| Analyzer | `flutter analyze` (Flutter 3.50.1, wie CI) | `No issues found!` |
| Tests | `flutter test --reporter expanded` | `+96: All tests passed!` |
| Coverage | `flutter test --coverage`, ausgewertet für `lib/features/dashboard/` + `lib/features/widgets/framework/` | 538 / 1185 Zeilen = 45,4 % |
| Backend-Install | frisches venv, Python 3.12, `uv pip install -r requirements.txt` | ok |
| Backend-Tests | `pytest -q tests` **und** `python -m pytest -q tests` | 5 Errors **bzw.** 67 passed |
| Backend-Verhalten | eigenes Skript mit `TestClient`: Login, `/auth/refresh`, Tracker, Widget-IDs | siehe R3, Q5–Q7 |
| UI-Verhalten | Wegwerf-Widget-Test: App starten, „Mehr laden" tippen, Karten zählen | 2 → **0 Karten** (R2) |
| CI | `gh run view --log-failed` | `lcov: command not found`, `No module named 'app'` |
| Hooks | `bash -c 'set -e; false \| tail -5'; echo $?` | `0` (R4) |
| Belege | `git cat-file -t` für jeden Hash in diesem Dokument | alle vorhanden |

---

## 2. Status aller Review4-Punkte

### ✅ Erledigt und geprüft

| Punkt | Commit | Wie geprüft |
|---|---|---|
| **N1** `requirements.txt` | `86cd3cc` | Frische Installation läuft, alle Versionen gepinnt, `argon2-cffi` entfernt |
| **N2** Analyzer | `86cd3cc`, `a0e72de` | `No issues found!`; CI-Job `analyze` ist grün |
| **N3** Nährwert-Overflow | `86cd3cc` | `Expanded` + `ellipsis` + `NumberFormat`; Test grün |
| **K1** Zwei State-Modelle | `c39ae3d` | `dashboard_notifier.dart` gelöscht, kein `dashboardNotifierProvider` mehr |
| **H2** Undo | `799a349` | Undo/Redo im `DashboardWidgetsNotifier`, alle 8 Mutationen rufen `pushUndo()` |
| **H4** Migration | `c39ae3d` | Migration und Registry gelöscht (YAGNI) |
| **H5** Hintergrund-Refresh | `c39ae3d` | `main.dart`: beim Resume `ref.invalidate(widgetDataProvider(w.id))` für alle Widgets |
| **M2** Config-Dialog | `918abe7` | `showWidgetConfigDialog(...)` als Top-Level-Funktion |
| **M4** Basis-Komponente | `918abe7` | `widget_card.dart` importiert nichts mehr aus `dashboard/` |
| **M21** CI-Analyzer | `86cd3cc` | 0 Issues, Warnings fatal |
| **P1** `sub` → 500 | `454b5d4` | `try: int(user_id) except → 401` |
| **P2** Mock-OAuth-Passwort | `454b5d4` | `password_hash="!"` |
| **P4** `autoDispose` | `454b5d4` | `widgetCacheDataProvider` ist `.autoDispose.family` |
| **P5** Generierte Dateien | `454b5d4` | `lib/generated/**` in `analysis_options.yaml` ausgeschlossen |
| **P6** Doppeltes Mock | `454b5d4` | Nur noch `mock_widget_data_provider.dart` |
| **P10** Allowlist doppelt | `454b5d4` | Eine `ALLOWED_WIDGETS`-`frozenset` |
| **P11** Unbenutzte Reste | `86cd3cc` | Analyzer sauber |
| **P12** `argon2-cffi` | `86cd3cc` | Entfernt |
| **L4** Identitäten | `86cd3cc` (`.mailmap`) | `git shortlog -se` zeigt eine Person |
| **H3** Test-Asserts | `86cd3cc` | 🟡 teilweise, siehe 4.4 |
| **L1** Hartcodierte Texte | `61844ff` | 🟡 35 → 9, siehe 4.5 |
| **M8** `dashboard_view.dart` | `df7f25b` | 🟡 481 → 377 Zeilen |
| **M11** Async | `7dd2d8b` | 🟡 `unawaited(...)` überall, Lade-Rennen bleibt (4.2) |
| **P9** Tracker in DB | `b82731c` | 🟡 persistent, aber siehe Q5–Q7 |
| **N4** DB in History | – | 🟡 `review2` gelöscht, Stash noch da (4.6). Laut Nachprüfung nur Testdaten, also niedrige Priorität |

### ❌ Offen

| Punkt | Warum offen | Abschnitt |
|---|---|---|
| **H6** App ↔ Backend | Login-Token wird weggeworfen, kein Auth-Header, IDs passen nicht | R3 |
| **L6/L7** Hooks + Doku | Hooks blockieren nie, nicht installiert, Doku beschreibt Dinge, die es nicht gibt | R4 |
| **M22** Diff-Check | weiter `\|\| echo "::warning::..."` | 4.7 |
| **P3** Lade/Speicher-Rennen | Saves serialisiert ✅, aber Laden kann Änderungen überschreiben | 4.2 |
| **P7** Widget-Typ-IDs | 5 String-Literale `'protein_tracker'` / `'water_tracker'` | 4.3 |
| **P8** Schema-Validator | Weiter nirgends aufgerufen. Commit `bd1d963` hat sogar die Fehlertexte des toten Codes übersetzt | 4.3 |
| **M1** Registry-Cast | `widget as WidgetDefinition<dynamic>` unverändert | 4.8 |
| **M9** Riverpod-Mix | 7 × `StateNotifier`/`StateProvider`, neu dazugekommen: `PaginationNotifier` | 4.8 |

---

## 3. Neue kritische Befunde (R1–R4)

### R1: CI ist weiter rot, wegen zwei Konfigurationsfehlern im Workflow

Der Code ist inzwischen in Ordnung, die Pipeline nicht. Beleg (`gh run view 46425234535`):

```text
✓ analyze
X test          → X Run # Check coverage …   (exit 127)
X backend_test  → X Run backend tests         (exit 2)
```

#### R1a: `lcov: command not found`

```text
🎉 96 tests passed.
/home/runner/work/_temp/….sh: line 3: lcov: command not found
```

Der Kommentar in `ci.yml` sagt „Requires lcov (installed by default on ubuntu-latest)". **Das stimmt nicht:** `lcov` ist auf den GitHub-Runnern nicht vorinstalliert. Exit-Code 127 heißt in der Shell immer „Befehl nicht gefunden".

**Fix:** vor dem Coverage-Schritt installieren:

```yaml
- run: sudo apt-get update && sudo apt-get install -y lcov
```

Hier lokal nachgerechnet: Die kritischen Pakete haben **45,4 %** Abdeckung. Die 40-%-Schwelle würde also bestehen, sobald `lcov` da ist.

Ohne `lcov` und `bc` geht es auch mit wenigen Zeilen Python, was weniger Abhängigkeiten bedeutet:

```yaml
- name: Coverage-Schwelle prüfen
  run: |
    python3 - <<'EOF'
    import sys
    tot = hit = 0; f = ""
    for l in open("coverage/lcov.info"):
        if l.startswith("SF:"): f = l[3:].strip()
        elif l.startswith("DA:") and f.startswith(("lib/features/dashboard/", "lib/features/widgets/framework/")):
            tot += 1; hit += int(l.split(",")[1]) > 0
    pct = 100 * hit / tot
    print(f"Coverage kritisch: {pct:.1f} %")
    sys.exit(pct < 40)
    EOF
```

#### R1b: `ModuleNotFoundError: No module named 'app'`

```text
ERROR collecting tests/test_api.py
E   ModuleNotFoundError: No module named 'app'
```

**Warum:** CI ruft `pytest tests/` auf. Lokal lief bisher `python -m pytest`. Der Unterschied: `python -m` setzt das aktuelle Verzeichnis (`backend/`) auf `sys.path`, der Befehl `pytest` allein **nicht**. Lokal nachgestellt: `pytest` → 5 Errors, `python -m pytest` → 67 passed. Dieser Fehler war früher verdeckt, weil schon die Installation scheiterte (N1).

**Fix (empfohlen):** pytest selbst sagen, wo `app` liegt. Neue Datei `backend/pytest.ini`:

```ini
[pytest]
pythonpath = .
testpaths = tests
asyncio_default_fixture_loop_scope = function
```

Die letzte Zeile beseitigt nebenbei die `PytestDeprecationWarning` von `pytest-asyncio`.

**Lehre:** Lokal **genau den Befehl** ausführen, den CI ausführt. Am einfachsten ein `Makefile` oder Skript, das beide benutzen:

```makefile
test-backend:
	cd backend && pytest -q
```

**Hilfe:**
- [pytest – `pythonpath`-Option](https://docs.pytest.org/en/stable/reference/reference.html#confval-pythonpath)
- [pytest – sys.path und Import-Modi](https://docs.pytest.org/en/stable/explanation/pythonpath.html)
- [lcov (GitHub)](https://github.com/linux-test-project/lcov)
- [GitHub-Runner: vorinstallierte Software (Ubuntu)](https://github.com/actions/runner-images/blob/main/images/ubuntu/Ubuntu2404-Readme.md)

---

### R2: Paginierung leert das Dashboard („Mehr laden" → 0 Widgets)

**Eingeführt in:** `05a69d0` („fix(H6): Add pagination for large dashboards")
**Dateien:** `lib/features/dashboard/ui/views/pagination_provider.dart`, `dashboard_view.dart:161-201`

**Nachgestellt mit einem Widget-Test:** frische App, 2 Standard-Widgets:

```text
REVIEW5 cards_before=2 button=1     ← „Mehr laden" wird angezeigt, obwohl nur 2 Widgets da sind
REVIEW5 cards_after=0               ← nach dem Tippen: leeres Dashboard
```

**Drei Fehler im selben Code:**

1. **`hasMore` startet mit `true`** (`PaginationState({this.hasMore = true})`) und wird erst *beim Tippen* berechnet. Deshalb erscheint der Button immer, auch bei 2 Widgets.
2. **Seiten werden ersetzt statt angehängt:**
   ```dart
   final start = state.currentPage * state.pageSize;   // Seite 1 → start = 12
   return allWidgets.sublist(start, end);              // zeigt nur 12..23, nicht 0..23
   ```
   Bei 2 Widgets ist `start = 12 ≥ 2`, also wird `[]` zurückgegeben. Bei 20 Widgets verschwinden die ersten 12, und es gibt keinen Weg zurück außer einem App-Neustart.
3. **`List getPaginatedWidgets()`** ist untypisiert, `instance.widgetType` ist dadurch `dynamic`. Deshalb hat der Analyzer nichts gemerkt.

Außerdem riskant: Verschieben und Undo arbeiten mit Indizes der *ganzen* Liste, der Grid zeigt aber nur eine Seite. Auf Seite 2 würde `moveWidget(oldIndex, newIndex)` die falschen Widgets bewegen.

**Braucht es Paginierung überhaupt?** Ein Dashboard hat realistisch 5–30 Widgets. `StaggeredGrid` baut sie alle sofort, das ist bei der Menge kein Problem. Die Datenabfragen laufen pro Widget über `autoDispose`-Provider. Empfehlung: **Paginierung wieder entfernen** (YAGNI). Wenn Performance je ein Thema wird, ist die Flutter-Lösung *Lazy Building*, kein „Mehr laden"-Button: `MasonryGridView.builder` aus demselben Paket baut nur sichtbare Kacheln.

**Falls du sie behalten willst, minimaler Fix:**

```dart
// pagination_provider.dart
class PaginationNotifier extends Notifier<int> {          // State = Anzahl sichtbarer Widgets
  static const pageSize = 12;
  @override
  int build() => pageSize;
  void loadMore() => state += pageSize;
}

final visibleWidgetsProvider = Provider<List<WidgetInstance>>((ref) {
  final all = ref.watch(dashboardWidgetsProvider);
  final count = ref.watch(paginationProvider);
  return all.take(count).toList();                        // immer ab 0, wird länger
});

final hasMoreWidgetsProvider = Provider<bool>((ref) =>
    ref.watch(dashboardWidgetsProvider).length > ref.watch(paginationProvider));
```

**Test, der den Bug gefunden hätte:**

```dart
testWidgets('Mehr laden erscheint bei wenigen Widgets nicht', (tester) async {
  await tester.pumpWidget(const ProviderScope(child: WidgetlyApp()));
  await tester.pumpAndSettle();
  expect(find.byType(WidgetCard), findsNWidgets(2));
  expect(find.text('Mehr laden'), findsNothing);
});

testWidgets('Mehr laden hängt an, statt zu ersetzen', (tester) async {
  // 20 Widgets vorbelegen …
  await tester.tap(find.text('Mehr laden'));
  await tester.pumpAndSettle();
  expect(find.byType(WidgetCard), findsNWidgets(20));
});
```

**Hilfe:**
- [YAGNI (Martin Fowler)](https://martinfowler.com/bliki/Yagni.html)
- [flutter_staggered_grid_view – MasonryGridView.builder](https://pub.dev/packages/flutter_staggered_grid_view)
- [Flutter – Lange Listen effizient bauen](https://docs.flutter.dev/cookbook/lists/long-lists)
- [Riverpod – abgeleitete Provider](https://riverpod.dev/docs/concepts2/providers)

---

### R3: Login-Flow ohne Wirkung (H6 weiter offen)

`Review4-updates.md` meldet „H6: Login-Flow implementiert", und Commit `7ebce77` heißt „Add auth token refresh mechanism". Geprüft:

| # | Befund | Beleg |
|---|---|---|
| a | **Login-Seite ist nicht erreichbar.** Keine Route, kein Button führt zu `/login`, und `redirect` gibt immer `null` zurück | `app_router.dart`: „For now, always allow access" |
| b | **Token wird weggeworfen.** `final authService = AuthService();` ist eine lokale Variable in `onPressed`. Nach dem `await` ist das Objekt samt Token verloren | `login_page.dart:58` |
| c | **Kein `Authorization`-Header.** `ApiWidgetDataRepository.getData` sendet nur `Content-Type` | `api_widget_data_repository.dart:51` |
| d | **`/auth/refresh` gibt es im Backend nicht.** Getestet: `POST /api/auth/refresh` → **404**. Login liefert auch kein `refresh_token`, nur `['access_token', 'token_type']` | `TestClient`-Probe |
| e | **Token nur im RAM.** Selbst wenn er behalten würde: nach jedem App-Neustart neu einloggen | `auth_service.dart:11` |
| f | **Widget-IDs passen nicht.** `GET /api/widgets/weather/data` → 400, `parties` → 400, `calories_tracker` → 400. Nur `weather_summary` → 200 | `TestClient`-Probe |
| g | **Zwei Base-URLs.** `AppConfig.apiBaseUrl` (dev mit `/api`, staging/prod **ohne** `/api`) und `API_BASE_URL` in `providers.dart` | `app_config.dart`, `providers.dart` |
| h | `addEntry` mit API weiter leer | `api_widget_data_repository.dart` |

Ergebnis: Mit `USE_API=true` scheitert weiter **jede** Anfrage mit 401 oder 400. Es gibt auch keinen Test, der App und Backend zusammen prüft. Die 4 neuen `network_failure_test`s testen nur, dass Fehler *geworfen* werden, nicht dass irgendetwas *funktioniert*.

**Fix in sinnvoller Reihenfolge:**

1. **AuthService als Provider und Token persistent:**
   ```dart
   final authServiceProvider = Provider<AuthService>((ref) => AuthService(const FlutterSecureStorage()));

   class AuthService {
     AuthService(this._storage);
     final FlutterSecureStorage _storage;
     Future<String?> get token => _storage.read(key: 'access_token');
     Future<void> login(String email, String pw) async {
       final r = await http.post(...);
       await _storage.write(key: 'access_token', value: jsonDecode(r.body)['access_token']);
     }
     Future<void> logout() => _storage.delete(key: 'access_token');
   }
   ```
2. **Header automatisch setzen** (siehe Review4, 4.6: `AuthClient extends http.BaseClient`) und diesen Client an `ApiWidgetDataRepository` übergeben.
3. **Redirect im Router**, nur wenn `USE_API` aktiv ist:
   ```dart
   redirect: (context, state) async {
     if (!kUseApi) return null;
     final token = await container.read(authServiceProvider).token;
     return token == null && state.matchedLocation != '/login' ? '/login' : null;
   },
   ```
4. **Refresh erst bauen, wenn das Backend es kann.** Das Backend gibt Access-Tokens mit 24 h Laufzeit aus (`ACCESS_TOKEN_EXPIRE_MINUTES = 60 * 24`). Für ein Hobbyprojekt reicht: bei 401 → Login-Seite. `refreshToken()` bis dahin löschen, denn toter Code, der eine nicht existierende Route aufruft, verwirrt nur.
5. **IDs angleichen:** Backend-Allowlist auf die Frontend-IDs umstellen (`weather`, `parties`, `calories_tracker`) und einen Backend-Test schreiben, der die Liste aus einer gemeinsamen Datei liest.
6. **Ein Integrationstest:** Backend in CI starten (`uvicorn app.main:app &`), dann `flutter test --dart-define=USE_API=true integration_test/`. Er braucht nur einen Fall: registrieren → einloggen → Wetter-Widget lädt.

**Hilfe:**
- [go_router – Redirection](https://pub.dev/documentation/go_router/latest/topics/Redirection-topic.html)
- [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)
- [Flutter – Authenticated requests](https://docs.flutter.dev/cookbook/networking/authenticated-requests)
- [http – BaseClient](https://pub.dev/documentation/http/latest/http/BaseClient-class.html)
- [FastAPI – OAuth2 mit JWT](https://fastapi.tiangolo.com/tutorial/security/oauth2-jwt/)
- [Flutter – Integrationstests](https://docs.flutter.dev/testing/integration-tests)

---

### R4: Die neuen Git-Hooks blockieren nie und sind nicht installiert (L6/L7)

**Eingeführt in:** `2b087c9` („feat(L6,L7): Add test hooks and documentation")

```bash
# hooks/flutter-test-gate.sh
set -e
flutter test 2>&1 | tail -5

# hooks/backend-test-gate.sh
set -e
cd backend
python -m pytest tests/ -q 2>&1 | tail -5
```

**Fehler 1: Der Exit-Code geht in der Pipe verloren.** Bei `a | b` ist der Exit-Code der *letzten* Stufe maßgeblich, hier also `tail`, und `tail` ist immer erfolgreich. `set -e` ändert daran nichts. Beweis:

```text
$ bash -c 'set -e; false | tail -5'; echo "exit=$?"
exit=0
```

Die Hooks lassen also auch bei roten Tests jeden Commit und Push durch.

**Fehler 2: Sie sind nirgends eingehängt.** Git führt nur Dateien in `.git/hooks/` aus, oder im Ordner, den `core.hooksPath` nennt. Geprüft: `.git/hooks/pre-commit` und `pre-push` existieren nicht, `git config core.hooksPath` ist leer.

**Fehler 3: Die Doku `docs/CONVENTIONS.md` beschreibt Dinge, die es nicht gibt:**

| Behauptung | Tatsächlich |
|---|---|
| „Two automated quality gates are installed" | nicht installiert (Fehler 2) |
| „Blocks commit if any test fails" | blockiert nie (Fehler 1) |
| CI: `flutter format --set-exit-if-changed .` | Steht nicht in `ci.yml`. `flutter format` gibt es seit Jahren nicht mehr, der Befehl heißt `dart format` |
| CI: `pyright app/`, `ruff check --diff app/` | Steht nicht in `ci.yml` |
| „Dark theme as default" | `main.dart`: `themeMode: ThemeMode.system` |
| `backend-test-gate.sh` = pre-push | Kommentar im Skript sagt „Pre-commit hook" |

**Fix:**

```bash
#!/usr/bin/env bash
# .githooks/pre-push
set -euo pipefail                 # pipefail: Fehler in jeder Pipe-Stufe zählt
cd "$(git rev-parse --show-toplevel)"

flutter analyze
flutter test --reporter compact
( cd backend && pytest -q )       # dank pytest.ini (R1b) ohne python -m
```

Einmalig aktivieren (gilt dann für jeden Clone, in dem man das ausführt):

```bash
chmod +x .githooks/pre-push
git config core.hooksPath .githooks
```

Testen, ob er wirklich blockiert: in einem Test absichtlich `expect(1, 2)` einbauen, `git push`, und der Push **muss** abgelehnt werden. Danach zurücknehmen.

**Pre-commit oder pre-push?** `flutter test` braucht hier ca. 15 s. Vor jedem Commit nervt das, deshalb landet man schnell bei `--no-verify`. `pre-push` ist der bessere Ort.

`CONVENTIONS.md` dann so anpassen, dass sie nur beschreibt, was *wirklich* in `ci.yml` und `.githooks/` steht.

**Hilfe:**
- [Bash – `set -o pipefail`](https://www.gnu.org/software/bash/manual/html_node/The-Set-Builtin.html)
- [Git Hooks (Pro Git)](https://git-scm.com/book/en/v2/Customizing-Git-Git-Hooks)
- [githooks / core.hooksPath](https://git-scm.com/docs/githooks)
- [dart format](https://dart.dev/tools/dart-format)
- [pre-commit (Framework)](https://pre-commit.com/)

---

## 4. Offen aus Review4, mit Anleitung

### 4.1 H6 → siehe R3

### 4.2 P3: Laden kann frische Änderungen überschreiben

**Gut gelöst:** Saves laufen über eine Queue (`_saveQueue.then(...)`), und `_disposed` verhindert den Zugriff nach `dispose`. Die „after dispose"-Meldungen aus den Tests sind weg. 👍

**Noch offen:** `_loadWidgets()` läuft asynchron aus dem Konstruktor. Passiert vorher eine Mutation (z. B. ein Template wird angewendet, während `SharedPreferences.getInstance()` noch lädt), dann gilt:

1. Die Mutation setzt `state` und reiht einen Save ein.
2. `_loadWidgets` kommt zurück und **überschreibt** `state` mit dem alten Stand.
3. Der Save schreibt den *aktuellen* `state`, also wieder den alten Stand. Die Änderung ist weg.

Auf schnellen Geräten ist das Zeitfenster klein, es tritt aber in Tests und auf langsamen Geräten auf.

**Fix:** Den Ladezustand sichtbar machen statt mit `[]` zu starten. Mit Riverpod idiomatisch:

```dart
class DashboardWidgetsNotifier extends AsyncNotifier<List<WidgetInstance>> {
  @override
  Future<List<WidgetInstance>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString('dashboard_widgets');
    return json == null ? _defaultWidgets() : _decode(json);
  }

  void removeWidget(String id) {
    final current = state.valueOrNull;
    if (current == null) return;          // noch nicht geladen → nichts tun
    _commit(current.where((w) => w.id != id).toList());
  }
}
```

Die UI zeigt bis zum Laden einen Spinner (`ref.watch(dashboardWidgetsProvider).when(...)`). Das erledigt gleichzeitig **M9** für diesen Provider. Den eigenen `_disposed`-Flag braucht man dann nicht mehr. `StateNotifier` hat übrigens schon `mounted`.

**Hilfe:** [Riverpod – Migration von StateNotifier](https://riverpod.dev/docs/migration/from_state_notifier), [Riverpod – Providers/AsyncNotifier](https://riverpod.dev/docs/concepts2/providers)

### 4.3 P7 + P8: IDs und Schema-Validator

**P7:** Noch 5 String-Literale `'protein_tracker'` / `'water_tracker'` (`template_sheet.dart`, `providers.dart`, Mock, Validator). `WidgetTypeIds.protein` ist weiter `'protein'`, also ein *Nährstoff*, keine Widget-ID. Vorschlag siehe Review4 P7: `Nutrients.protein` und `WidgetTypeIds.proteinTracker` trennen. Plus der Test „jede Konstante in `WidgetTypeIds` ist registriert".

**P8:** `WidgetSchemaValidator` und `getSchemaForWidget` werden in `lib/` weiter nirgends aufgerufen. Der letzte Commit `bd1d963` hat die Fehlermeldungen dieses toten Codes von Deutsch auf Englisch umgestellt. Das ist Arbeit an Code, der nie läuft. Entscheidung nötig:
- **Löschen** (empfohlen, solange Daten nur aus dem eigenen Mock kommen), oder
- **Einbauen:** in `widgetDataProvider` nach dem Laden `validator.validate(data)` aufrufen und bei Fehlern `throw WidgetDataInvalid(errors)`. Dann zeigt die Karte ihren Fehler-Zustand. Und einen Test, der für jedes registrierte Widget die Mock-Daten validiert.

Übrigens: Die übrige UI ist auf Deutsch (siehe `CONVENTIONS.md`: „German UI strings"). Wenn Validierungsfehler je angezeigt werden, gehören sie in die ARB-Dateien, nicht hartcodiert ins Englische.

[json_schema](https://pub.dev/packages/json_schema)

### 4.4 H3: Tests prüfen jetzt etwas, aber wenig

**Besser:** `find.byType(Container)` ist weg. Jeder Test prüft jetzt `findsOneWidget` auf `WidgetCard` und `findsNothing` auf `Icons.error_outline`. Das ist das Fehler-Icon der Karte, ein echter Fehlerzustand würde den Test also rot machen. 👍

**Noch schwach:**
- Es wird nicht geprüft, **was** angezeigt wird: keine Stadt, keine Temperatur, kein Fortschritt. Ein Widget, das statt Daten „Keine Daten" zeigt (`widget_card.dart:252`), besteht den Test.
- Der Offline-Zustand (`Icons.warning_amber_rounded`) wird nicht abgefangen.
- Die Datei heißt weiter `golden_widget_test.dart`, enthält aber keinen Golden-Vergleich.

**Fix:** pro Widget 1–2 inhaltliche Asserts, z. B.:

```dart
expect(find.text('Berlin'), findsOneWidget);
expect(find.textContaining('22'), findsWidgets);
expect(find.text('Keine Daten'), findsNothing);
```

Die Datei in `widget_render_test.dart` umbenennen, oder echte Goldens hinzufügen (`matchesGoldenFile`).

[Flutter – Finder](https://docs.flutter.dev/cookbook/testing/widget/finders), [matchesGoldenFile](https://api.flutter.dev/flutter/flutter_test/matchesGoldenFile.html)

### 4.5 L1: Noch 9 hartcodierte Texte

```text
sync_options_sheet.dart:108   'Download fehlgeschlagen: $e'
dashboard_view.dart:201       'Mehr laden'
dashboard_view.dart:350       'Widget: $type'
widget_card.dart:169          'Offline'
widget_card.dart:239          'Fehler beim Laden'
widget_card.dart:252          'Keine Daten'
design_system.dart:275        'Quelle: '
login_page.dart:40            labelText: 'Email'  (+ 'Passwort', Titel, Button)
```

Bei Texten mit Variablen (`$e`, `$type`) ARB-Platzhalter verwenden:

```json
"downloadFailed": "Download fehlgeschlagen: {error}",
"@downloadFailed": { "placeholders": { "error": { "type": "String" } } }
```

[Flutter – Internationalisierung, Platzhalter](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization#placeholders-plurals-and-selects)

### 4.6 N4: Stash noch da

`86cd3cc` nennt im Titel „stash", aber `git stash list` zeigt weiter `stash@{0}: WIP on main: 9130c3e …`. Da die alte DB laut Nachprüfung nur Testdaten enthält (`notif_test@example.com` / `testpassword` aus `test_notifications.py`), ist das nur Aufräumen:

```bash
git stash drop
git reflog expire --expire=now --all && git gc --prune=now
```

`refs/pull/1-3` auf GitHub enthalten die DB weiter. Bei reinen Testdaten ist kein Support-Ticket nötig.

### 4.7 M22: Diff-Check weiter entschärft

```yaml
- run: git diff --exit-code -- '*.freezed.dart' '*.g.dart' || echo "::warning::Generated files changed; commit them."
```

`|| echo` macht aus jedem Fehler einen Erfolg. Die Zeile prüft also nichts. `|| echo ...` streichen.

### 4.8 M1, M9, M8

| # | Stand | Nächster Schritt |
|---|---|---|
| **M1** | `widget_registry.dart:32`: `widget as WidgetDefinition<dynamic>` | `Widget buildFromJson(Map<String, dynamic> json, ...)` als Methode in `WidgetDefinition<T>`. Dann ruft die Registry nur noch untypisierte Methoden auf und braucht keinen Cast. [Dart – Generics](https://dart.dev/language/generics) |
| **M9** | 7 Legacy-Provider (`StateNotifierProvider`, `StateProvider`), neu dazu `PaginationNotifier` | Mit 4.2 anfangen (größter Nutzen), dann `isEditingProvider`/`isSyncingProvider` → `Notifier<bool>`. [Migration](https://riverpod.dev/docs/migration/from_state_notifier) |
| **M8** | 377 Zeilen (vorher 481) | Paginierung raus (R2) spart ~40 Zeilen; Undo/Redo-Buttons in eigenes Widget `DashboardAppBarActions` |

---

## 5. Neue kleinere Befunde (Q1–Q10)

### Q1: Tests laden echte Kartenkacheln aus dem Internet

Der Golden-Test „Parties widget renders at large size" rendert `flutter_map` mit dem echten Tile-Server. Im CI-Log stehen dutzende Zeilen:

```text
ClientException: Request to https://tile.openstreetmap.org/13/4400/2686.png failed with status 400
```

Lokal sind es 40 solche Anfragen pro Testlauf. Probleme:
- **Tests hängen vom Netz ab.** Offline, langsames WLAN oder Rate-Limit beim Server können Tests flaky machen.
- **Verstoß gegen die OSM-Tile-Policy.** Automatisierte Massenabrufe (z. B. aus CI) sind dort ausdrücklich unerwünscht. Der Server antwortet schon mit 400.

**Fix:** den Tile-Provider injizierbar machen und im Test einen Dummy verwenden:

```dart
final tileProviderProvider = Provider<TileProvider>((ref) => NetworkTileProvider());

// im Test:
ProviderScope(overrides: [
  tileProviderProvider.overrideWithValue(AssetTileProvider()),   // oder ein leerer Provider
], child: ...)
```

[OSM Tile Usage Policy](https://operations.osmfoundation.org/policies/tiles/), [flutter_map – Tile Providers](https://docs.fleaflet.dev/layers/tile-layer/tile-providers)

### Q2: `userAgentPackageName: 'com.nousresearch.widgetly'`

`parties_widget.dart:150`. OSM verlangt einen User-Agent, der *deine* App identifiziert. Deine App-ID ist laut `android/app/build.gradle.kts` aber `com.widgetly.widgetly`. Mit `com.nousresearch.…` tritt die App gegenüber OSM unter dem Namen einer fremden Firma auf, vermutlich vom Agenten übernommen. → `'com.widgetly.widgetly'`.

### Q3: Globale Fehler-Handler verschlucken Fehler

`d7960d7` setzt `FlutterError.onError` und `PlatformDispatcher.instance.onError` auf reines `debugPrint`, und letzterer gibt `return true` zurück („Fehler behandelt").
- Im Debug-Modus geht dadurch die formatierte Flutter-Fehlerausgabe verloren (`FlutterError.presentError` wird nicht mehr aufgerufen).
- In Release-Builds landet der Fehler nirgends, er ist also unsichtbar.

```dart
FlutterError.onError = (details) {
  FlutterError.presentError(details);          // Standardausgabe behalten
  // später: Sentry/Crashlytics hier melden
};
PlatformDispatcher.instance.onError = (error, stack) {
  debugPrint('Uncaught: $error\n$stack');
  return kReleaseMode;                          // im Debug weiterreichen, damit man es sieht
};
```

[Flutter – Handling errors](https://docs.flutter.dev/testing/errors), [sentry_flutter](https://pub.dev/packages/sentry_flutter), [Firebase Crashlytics für Flutter](https://firebase.google.com/docs/crashlytics/get-started?platform=flutter)

### Q4: Timeout-Test dauert 10 echte Sekunden

`network_failure_test.dart`: Das Mock wartet `Future.delayed(15 s)`, der Code bricht nach 10 s ab. Der Test wartet die 10 s wirklich ab, das ist rund ein Viertel der gesamten Testlaufzeit. Mit `fakeAsync` läuft er in Millisekunden:

```dart
test('handles timeout', () {
  fakeAsync((async) {
    final f = repo.getData('weather', {});
    async.elapse(const Duration(seconds: 11));
    expect(f, throwsA(isA<TimeoutException>()));
  });
});
```

Außerdem fängt `getData` alles mit `catch (e) { throw Exception(...) }` ab. Aus einem `TimeoutException` wird so ein generisches `Exception`. Besser: eigene Fehlertypen (`ApiTimeout`, `ApiHttpError(statusCode)`), damit die UI z. B. „Offline" vs. „Serverfehler" unterscheiden kann.

[fake_async](https://pub.dev/packages/fake_async), [Flutter – Mocking in Tests](https://docs.flutter.dev/cookbook/testing/unit/mocking)

### Q5: Tracker akzeptiert jeden Tracker-Typ

Seit der DB-Umstellung (`b82731c`) fehlt die Typprüfung. Getestet: `POST /api/tracker/xxxx…(300 Zeichen)/entries` → **200**, der Eintrag wird gespeichert. Jeder eingeloggte Nutzer kann beliebig viele Fantasie-Typen anlegen.

```python
from enum import Enum
class TrackerType(str, Enum):
    protein = "protein"; carbs = "carbs"; water = "water"

@router.post("/{tracker_type}/entries")
async def add_entry(tracker_type: TrackerType, ...):   # FastAPI liefert 422 bei unbekannten Werten
```

[FastAPI – Path-Parameter mit Enum](https://fastapi.tiangolo.com/tutorial/path-params/#predefined-values)

### Q6: Tracker gibt ORM-Objekte direkt zurück, `TrackerEntryResponse` bleibt unbenutzt

`get_entries` gibt `{"entries": entries}` mit SQLAlchemy-Objekten zurück. Das funktioniert zufällig über FastAPIs `jsonable_encoder`. Die definierte `TrackerEntryResponse` wird aber nirgends verwendet. Folgen: keine OpenAPI-Doku der Antwort, und jedes künftige DB-Feld (z. B. ein internes Flag) wird automatisch an den Client geleakt.

```python
class EntriesResponse(BaseModel):
    entries: list[TrackerEntryResponse]

@router.get("/{tracker_type}/entries", response_model=EntriesResponse)
```

Nebenbei: `class Config: from_attributes = True` ist Pydantic-v1-Stil. In v2 heißt es `model_config = ConfigDict(from_attributes=True)`.

[FastAPI – Response Model](https://fastapi.tiangolo.com/tutorial/response-model/), [Pydantic – ConfigDict](https://docs.pydantic.dev/latest/api/config/)

### Q7: Schema-Änderungen ohne Migration

`TrackerEntry` ist eine neue Tabelle, `Base.metadata.create_all` legt sie an. Sobald aber eine **bestehende** Tabelle eine Spalte bekommt, tut `create_all` nichts, und die App crasht mit „no such column". `alembic` steht seit Langem in `requirements.txt`, ist aber nicht eingerichtet.

```bash
cd backend && alembic init migrations
# migrations/env.py: target_metadata = Base.metadata
alembic revision --autogenerate -m "tracker entries"
alembic upgrade head
```

Zeitstempel: SQLite speichert `DateTime` ohne Zeitzone, deshalb kommt `2026-11-30T16:39:08` ohne `+00:00` zurück, obwohl UTC geschrieben wurde. Entweder `DateTime(timezone=True)` mit Postgres, oder beim Ausliefern explizit als UTC markieren.

[Alembic Tutorial](https://alembic.sqlalchemy.org/en/latest/tutorial.html), [SQLAlchemy DateTime](https://docs.sqlalchemy.org/en/20/core/type_basics.html#sqlalchemy.types.DateTime)

### Q8: Undo-Buttons immer aktiv

`dashboard_view.dart:92-99`: Die Buttons haben immer einen `onPressed`. `canUndo`/`canRedo` existieren im Notifier, sind aber keine Provider-Werte, die UI kann also nicht darauf reagieren. Mit `AsyncNotifier` (4.2) den Undo-Stand in den State aufnehmen, z. B. `DashboardState(widgets, canUndo, canRedo)`, und `onPressed: state.canUndo ? undo : null`.

### Q9: Toter Provider `activeDashboardProvider`

`providers.dart:28`. Seit K1 wird er nirgends gelesen. Löschen.

### Q10: Review-Dokumente mit falschen Metadaten

`flutter-review-2026-12-01.md` trägt das Datum **1. Dezember**, geschrieben wurde es am 30. November. Als Projektpfad steht dort `~/projects/dummy`, das Repo liegt aber unter `~/Work/dummy`. Inhaltlich stimmen „analyze: No issues" und „96 tests passed" diesmal. Aber falsche Metadaten untergraben das Vertrauen in den Rest. Datum per `date +%F` einsetzen lassen, nicht vom Agenten schreiben lassen.

Außerdem liegen jetzt vier Flutter-Review-Dateien nebeneinander (`flutter-review-current.md`, `-latest.md`, `-2026-12-01.md`, `flutter-fixes-latest.md`). Vorschlag: pro Runde **eine** Datei `ReviewN.md` und den Status in GitHub-Issues statt in immer neuen Markdown-Dateien.

---

## 6. Prozess: was besser wurde, was nicht

**Besser geworden:**
- Analyzer und Tests sind **tatsächlich** grün. Das neue Flutter-Review gibt die Befehlsausgaben wörtlich wieder, und sie stimmen.
- Kleine, thematische Commits (`fix(P9): …`, `fix(M2,M4): …`) statt Sammel-Commits. Das macht dieses Review erst möglich.
- Commit-Hashes in den Dokumenten existieren.

**Weiter ein Problem: „Datei existiert" wird als „Feature funktioniert" gewertet.**
- Login-Seite existiert, ist aber nicht erreichbar und ohne Wirkung (R3).
- Hooks existieren, blockieren aber nicht und sind nicht installiert (R4).
- Refresh-Methode existiert, die Route dazu nicht (R3 d).
- Paginierung existiert und macht das Dashboard leer (R2).

**Gegenmittel: Für jedes Feature einen Test, der das *Verhalten* aus Nutzersicht prüft.**
- Login: „nach Login hat die nächste API-Anfrage einen `Authorization`-Header"
- Hook: „roter Test → `git push` scheitert"
- Paginierung: „nach ‚Mehr laden' sind mehr Widgets sichtbar als vorher"

Wenn dir für ein Feature kein solcher Test einfällt, ist unklar, was es tun soll.

**CI zuerst grün machen (R1), dann Branch-Schutz:** Solange CI aus Konfigurationsgründen rot ist, gewöhnt man sich an Rot und übersieht echte Fehler. Nach R1 unter *Settings → Branches → main* „Require status checks to pass" aktivieren.

---

## 7. Fahrplan

| # | Schritt | Punkte | Aufwand | Beweis „fertig" |
|---|---|---|---|---|
| 1 | `lcov` in CI installieren, `backend/pytest.ini` anlegen | R1 | 10 Min. | **CI komplett grün** (erstmals) |
| 2 | Paginierung entfernen (oder nach R2-Muster fixen) + 2 Tests | R2, M8 | 30 Min. | Test „kein ‚Mehr laden' bei 2 Widgets" grün |
| 3 | Hooks mit `pipefail` nach `.githooks/`, `core.hooksPath`, CONVENTIONS.md korrigieren | R4, L6, L7 | 20 Min. | Absichtlich roter Test → Push abgelehnt |
| 4 | Branch-Schutz für `main` | Prozess | 5 Min. | Push mit roter CI nicht möglich |
| 5 | `|| echo` in M22 streichen, Stash droppen, `activeDashboardProvider` löschen | M22, N4, Q9 | 10 Min. | `git stash list` leer |
| 6 | Tile-Provider injizieren, User-Agent korrigieren | Q1, Q2 | 30 Min. | Testlauf ohne `tile.openstreetmap.org` im Log |
| 7 | Fehler-Handler, `fakeAsync`, eigene Fehlertypen | Q3, Q4 | 1 Std. | Testlauf < 6 s |
| 8 | `DashboardWidgetsNotifier` → `AsyncNotifier` inkl. Undo-State | P3, M9, Q8 | 2–3 Std. | Test: Mutation vor Ladeende geht nicht verloren |
| 9 | Backend: Enum für Tracker-Typen, `response_model`, Alembic | Q5–Q7 | 2 Std. | pytest: unbekannter Typ → 422 |
| 10 | IDs vereinheitlichen, Validator löschen oder einbauen | P7, P8 | 1–2 Std. | Test: jede `WidgetTypeIds`-Konstante registriert |
| 11 | Auth richtig: Provider, Secure Storage, Header, Redirect, IDs im Backend | R3 / H6 | 1 Tag | Integrationstest App ↔ Backend grün |
| 12 | Restliche Texte nach ARB, inhaltliche Widget-Asserts, M1 | L1, H3, M1 | 2–3 Std. | 0 `Text('…')`-Literale |

**Schritte 1–5 sind zusammen etwa eine Stunde Arbeit.** Danach ist CI zum ersten Mal in der Projektgeschichte grün und schützt `main`.

---

## 8. Linksammlung

**CI, Git & Shell**
- [pytest – pythonpath](https://docs.pytest.org/en/stable/reference/reference.html#confval-pythonpath) · [pytest – sys.path / Import-Modi](https://docs.pytest.org/en/stable/explanation/pythonpath.html)
- [lcov](https://github.com/linux-test-project/lcov) · [Ubuntu-Runner: vorinstallierte Software](https://github.com/actions/runner-images/blob/main/images/ubuntu/Ubuntu2404-Readme.md)
- [Bash – set / pipefail](https://www.gnu.org/software/bash/manual/html_node/The-Set-Builtin.html)
- [Git Hooks (Pro Git)](https://git-scm.com/book/en/v2/Customizing-Git-Git-Hooks) · [githooks](https://git-scm.com/docs/githooks) · [pre-commit](https://pre-commit.com/)
- [GitHub – Protected branches](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches)

**Flutter & Dart**
- [Flutter – Handling errors](https://docs.flutter.dev/testing/errors)
- [Flutter – Integrationstests](https://docs.flutter.dev/testing/integration-tests) · [Mocking](https://docs.flutter.dev/cookbook/testing/unit/mocking) · [Finder](https://docs.flutter.dev/cookbook/testing/widget/finders) · [matchesGoldenFile](https://api.flutter.dev/flutter/flutter_test/matchesGoldenFile.html)
- [fake_async](https://pub.dev/packages/fake_async)
- [Lange Listen](https://docs.flutter.dev/cookbook/lists/long-lists) · [flutter_staggered_grid_view](https://pub.dev/packages/flutter_staggered_grid_view)
- [Internationalisierung – Platzhalter](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization#placeholders-plurals-and-selects)
- [dart format](https://dart.dev/tools/dart-format) · [Dart – Generics](https://dart.dev/language/generics)
- [go_router – Redirection](https://pub.dev/documentation/go_router/latest/topics/Redirection-topic.html) · [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) · [http BaseClient](https://pub.dev/documentation/http/latest/http/BaseClient-class.html)
- [Authenticated requests](https://docs.flutter.dev/cookbook/networking/authenticated-requests)
- [sentry_flutter](https://pub.dev/packages/sentry_flutter) · [Crashlytics für Flutter](https://firebase.google.com/docs/crashlytics/get-started?platform=flutter)
- [flutter_map – Tile Providers](https://docs.fleaflet.dev/layers/tile-layer/tile-providers) · [OSM Tile Usage Policy](https://operations.osmfoundation.org/policies/tiles/)

**Riverpod**
- [Migration von StateNotifier](https://riverpod.dev/docs/migration/from_state_notifier)
- [Providers / AsyncNotifier](https://riverpod.dev/docs/concepts2/providers) · [Refs](https://riverpod.dev/docs/concepts2/refs)
- [Testing](https://riverpod.dev/docs/how_to/testing)

**Python & FastAPI**
- [FastAPI – Enum-Pfadparameter](https://fastapi.tiangolo.com/tutorial/path-params/#predefined-values) · [Response Model](https://fastapi.tiangolo.com/tutorial/response-model/) · [OAuth2 mit JWT](https://fastapi.tiangolo.com/tutorial/security/oauth2-jwt/)
- [Pydantic – ConfigDict](https://docs.pydantic.dev/latest/api/config/)
- [Alembic Tutorial](https://alembic.sqlalchemy.org/en/latest/tutorial.html) · [SQLAlchemy DateTime](https://docs.sqlalchemy.org/en/20/core/type_basics.html#sqlalchemy.types.DateTime)

**Prinzipien**
- [YAGNI](https://martinfowler.com/bliki/Yagni.html)
