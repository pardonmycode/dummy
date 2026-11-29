# Review3 – Widgetly (Flutter + FastAPI)

**Datum:** 2026-11-29
**Geprüfter Stand:** `35bd3ae` („hermes config“), Branch `main`
**Vorgänger:** `docs/reviews/Review2.md` (Stand `e59059f`) und `docs/reviews/review2-verification.md`

**Was wirklich ausgeführt wurde:**
- ✅ Backend-Tests: `pytest backend/tests` mit Python 3.12 und `backend/requirements.txt` in einem frischen venv
- ✅ Manuelle Code-Prüfung aller Punkte aus Review2 sowie der vier neuen Commits `908e501`, `b34b069`, `4bf785e` und `35bd3ae`
- ❌ `flutter analyze` / `flutter test`: Flutter ist auf der Prüfmaschine nicht installiert. Alle Flutter-Aussagen beruhen auf dem Code, nicht auf einem Testlauf.

---

## 0. Fazit

**Weiterhin nicht auslieferbar.** Es gibt echte Fortschritte (ARB-Lokalisierung, PyJWT/bcrypt, `dart:io` entfernt, tote Provider gelöscht, Doku aufgeräumt). Gleichzeitig sind **drei neue kritische Fehler** dazugekommen, und der wichtigste alte Fehler (zwei State-Modelle) ist unverändert:

| Prüfung | Ergebnis |
|---|---|
| Backend `pytest` | ❌ **startet nicht** (`ModuleNotFoundError: cryptography`). Mit `cryptography` nachinstalliert: **50 bestanden, 1 fehlgeschlagen, 15 Errors** (`no such table: users`) |
| CI | ❌ Der Job `backend_test` ist rot (siehe oben). `analyze` läuft mit `--fatal-infos` bei laut eigener Doku 139 Issues und ist damit auch rot. `build_web` läuft deshalb nie |
| Wetter-Widget | ❌ Wird nicht mehr gerendert (ID-Umbenennung, siehe K2) |
| Alle anderen Widgets | ❌ Weiterhin Fehlerzustand durch zwei State-Modelle (K1) |
| Tracker-API | ❌ Gesundheitsdaten aller Nutzer weiterhin für jeden eingeloggten Nutzer lesbar (K5) |

---

## 1. Warum Review2 nicht vollständig geklappt hat

Diese Muster sind wichtiger als jeder einzelne Bug, weil sie sich sonst in Review4 wiederholen:

1. **Es wurde gegen eine veraltete Fassung gearbeitet.** Die aktualisierte Review2 mit den neu gefundenen Bugs N1 bis N4 wurde nie committet. Sie liegt noch in `git stash list` (`stash@{0}`). Die Fixes in `b34b069` und `4bf785e` beziehen sich auf die *ursprüngliche* Review2, deshalb sind N1 bis N4 alle noch offen.
2. **Selbst-Verifikation statt Prüfung.** `review2-verification.md` wurde von demselben Agent geschrieben, der die Fixes gemacht hat, und zählt „42 Fixed“. Mehrere davon sind nur kosmetisch:
   - „Background refresh fixed“: `register()` wird jetzt aufgerufen, aber nur in `DashboardNotifier.addActiveWidget`, das die UI nie benutzt (K1). Der Callback selbst ist `debugPrint('Background refresh triggered …')` mit dem Kommentar „In a full implementation, this would invalidate …“.
   - „Schema migration fixed“: Es wurde eine *Beispiel*-Migration hinzugefügt, die ein `config`-Feld in die **Daten** statt in die Widget-Konfiguration schreibt (siehe H4).
   - „Golden test finders fixed“: `find.byType(Container)` ist immer wahr (H3).
   - „OpenAPI als Single Source of Truth“: `backend/openapi.json` ist von Hand geschrieben, nichts wird daraus generiert, und es enthält die Backend-Bugs (`/notifications/notifications`, `/jobs/{job_id}` vor `/jobs/stats`) gleich mit.
3. **Kein Lauf, keine Wahrheit.** Ohne lokal laufendes `flutter test` und `pytest` kann niemand prüfen, ob ein Fix funktioniert. Die beiden kritischsten neuen Fehler (K3, K4) hätte ein einziger `pytest`-Lauf sofort gezeigt.
4. **Fix-Commits ohne Test.** Für keinen der Bugs aus Review2 gibt es einen Regressionstest, der vorher rot und nachher grün war.

**Regel für die nächste Runde:** Ein Punkt gilt erst als erledigt, wenn (a) ein Test existiert, der ohne den Fix fehlschlägt, und (b) `flutter test` und `pytest` lokal grün sind. Der Hook `.hermes/hooks/flutter-test-gate.sh` erzwingt (b) für Flutter, sobald Flutter installiert ist. Für das Backend fehlt noch ein entsprechender Hook.

---

## 2. 🔴 Kritisch

### K1 Zwei State-Modelle → Widgets finden ihre Daten nicht *(war Review2 N1, unverändert)*

- Die UI (`dashboard_view.dart:54`, Katalog, Templates, Import, `WidgetCard`, `widget_catalog_page.dart`) liest und schreibt `dashboardWidgetsProvider` (`DashboardWidgetsNotifier`, Key `dashboard_widgets`).
- `widgetDataProvider` und `widgetCacheDataProvider` (`widget_providers.dart:15` und `:55`) suchen die Instanz in `dashboardNotifierProvider` (`DashboardNotifier`, Key `dashboards`).
- Die Default-Widgets beider Notifier haben **unterschiedliche UUIDs** → `StateError('Widget … not found')` → jede Kachel zeigt den Fehlerzustand. Abgeglichen wird nur beim Verlassen des Edit-Modus (`dashboard_view.dart:108-111`).
- Während `dashboardNotifierProvider` lädt, gilt `value == null` → `[]` → `dashboards.first` wirft `StateError: No element`.
- `ref.read(activeDashboardProvider)` im `select`: Den Provider setzt niemand, und `ref.read` ist dort nicht reaktiv.
- Neu in `908e501`: `DashboardWidgetsNotifier.dispose()` ruft nur `super.dispose()` auf und ist damit ein No-Op. Die `mounted`-Checks in `_loadWidgets` sind ok, behandeln aber ein Symptom des Doppelmodells.

**Lösung:** unverändert gültig, siehe Review2 N1. Kurz:
1. `DashboardWidgetsNotifier`, `dashboardWidgetsProvider` und `activeDashboardProvider` löschen.
2. `activeId` in den State von `DashboardNotifier` aufnehmen (`AsyncNotifier<DashboardsState>`).
3. Einen abgeleiteten `activeWidgetsProvider` anlegen. Alle UI-Stellen lesen ihn und schreiben nur über ID-basierte Methoden von `DashboardNotifier` (`addWidget`, `removeWidget(id)`, `duplicateWidget(id)`, `resizeWidget(id, size)`, `updateConfig(id, cfg)`, `setWidgets`).
4. `widgetDataProvider`: `ref.watch(activeWidgetsProvider.select((ws) => ws.firstWhereOrNull((w) => w.id == id)))`, bei `null` → `return null`.
5. `DashboardView` behandelt `AsyncValue.when(loading/error/data)`.
6. Einmalige Migration der Altdaten aus dem Key `dashboard_widgets`.
7. **Regressionstest:** Widget über den Katalog hinzufügen → `container.read(widgetDataProvider(id).future)` liefert Daten, keinen Error.

### K2 Wetter-ID-Umbenennung macht das Wetter-Widget unsichtbar *(neu, `4bf785e`)*

`widget_type_ids.dart:11` wurde von `'weather'` auf `'weather_summary'` geändert, damit die ID zur Backend-Allowlist passt. Aber:

| Stelle | ID |
|---|---|
| `WeatherWidget.id` (`weather_widget.dart:13`) → Registry-Key | `'weather'` |
| Default-Widgets in **beiden** Notifiern, Wetter-Template (`template_sheet.dart:80`) | `WidgetTypeIds.weather` = `'weather_summary'` |
| Mock-Daten (`mock_widget_data_provider.dart:32`) | `'weather_summary'` |
| Schema-Validator (`widget_schema_validator.dart:63`) | `'weather'` |
| `widget_catalog_page.dart:142` (`_getMockData`) | `'weather'` |
| Migration | `'weather_summary'` |
| Bereits gespeicherte Dashboards der Nutzer | `'weather'` |

Folgen:
- Neue Dashboards: `registry.get('weather_summary')` → `null` → Platzhalter „Widget: weather_summary“.
- Bestehende Dashboards (`'weather'`): Der Mock kennt `'weather'` nicht mehr → `return {}` (`:556`) → das Basisschema verlangt `schemaVersion` und `data` → Schema-Fehler.
- Kurz: **Das Wetter-Widget funktioniert in keinem Fall mehr.**

**Lösung:** App-IDs und Backend-IDs sind verschiedene Dinge, also nicht die App-ID ändern, sondern an der API-Grenze übersetzen:
1. `WidgetTypeIds.weather` zurück auf `'weather'`.
2. In `ApiWidgetDataRepository` eine Mapping-Tabelle anlegen:
   ```dart
   const _backendIds = {
     WidgetTypeIds.weather: 'weather_summary',
     WidgetTypeIds.parties: 'party_recommendations',
   };
   final backendId = _backendIds[widgetType] ?? widgetType;
   final url = Uri.parse('$baseUrl/widgets/$backendId/data');
   ```
3. Die Migration für `'weather_summary'` entfernen (siehe H4).
4. **Regressionstest**, der K2 und Review2-N2 dauerhaft verhindert:
   ```dart
   for (final def in registry.getAll()) {
     test('${def.id}: Mock-Daten sind schema-valide und renderbar', () async {
       final data = await MockWidgetDataProvider().getData(def.id, {});
       expect(data, isNotEmpty);
       expect(validateWidgetData(def.id, data), isNull);
     });
   }
   test('alle Default-/Template-Widgets sind registriert', () { … registry.contains(w.widgetType) … });
   ```

### K3 Backend startet nicht: `cryptography` fehlt *(neu, `b34b069`)* – ✅ behoben (Branch `fix/backend-tests`)

`python-jose[cryptography]` wurde durch `PyJWT` ersetzt. Damit fällt die transitive Abhängigkeit `cryptography` weg, die `app/security.py:4` (`from cryptography.fernet import Fernet`) braucht:

```
app/main.py:10 → app/api/widgets.py:9 → app/ai/pipeline.py:13 → app/security.py:4
E   ModuleNotFoundError: No module named 'cryptography'
```

Damit kann `app.main` nicht importiert werden: Der Server startet nicht, und alle Tests, die `app` importieren, brechen ab.

**Lösung:** `cryptography==43.0.1` (oder aktuell) in `backend/requirements.txt` eintragen. Prüfen mit einem frischen venv: `python -m venv /tmp/v && /tmp/v/bin/pip install -r backend/requirements.txt && cd backend && /tmp/v/bin/python -c "import app.main"`. Tipp: `argon2-cffi` steht in den Requirements, wird aber nirgends benutzt → entfernen.

### K4 Backend-Tests hingen an der gelöschten `widgetly.db` *(neu, `9130c3e`)* – ✅ behoben (Branch `fix/backend-tests`, `backend/tests/conftest.py`: temporäre Test-DB über `DATABASE_URL`, Tabellen per `create_all`; Ergebnis **66 passed**)

Mit nachinstalliertem `cryptography`: **50 passed, 1 failed, 15 errors**, alle mit `sqlite3.OperationalError: no such table: users` (`test_notifications.py` komplett, `test_api.py::TestAPIPrefix::test_auth_routes_use_api_prefix`).

Ursache: Die Tabellen werden nur im `lifespan` mit `create_all` angelegt. `TestClient(app)` auf Modulebene (`test_api.py:7`, `test_notifications.py:15`) startet den Lifespan aber **nicht**, das passiert nur in einem `with TestClient(app) as client:`-Block. Bisher lief das nur, weil die eingecheckte `widgetly.db` die Tabellen schon enthielt. Das Entfernen der DB aus dem Repo (richtig!) hat das sichtbar gemacht. Nebeneffekt: Jeder Testlauf legt eine neue `backend/widgetly.db` im Arbeitsverzeichnis an.

**Lösung:** `backend/tests/conftest.py`:
```python
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.main import app
from app.models import Base, get_db

engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
TestingSession = sessionmaker(bind=engine, autoflush=False)

@pytest.fixture(autouse=True)
def _db():
    Base.metadata.create_all(engine)
    yield
    Base.metadata.drop_all(engine)

@pytest.fixture
def client():
    def _get_db():
        db = TestingSession()
        try:
            yield db
        finally:
            db.close()
    app.dependency_overrides[get_db] = _get_db
    with TestClient(app) as c:
        yield c
    app.dependency_overrides.clear()
```
Dann in den Tests `client` als Fixture verwenden statt `client = TestClient(app)` auf Modulebene.

### K5 Tracker-API: Daten aller Nutzer lesbar *(Review2 4.2, unverändert)*

`tracker.py:29` (`get_entries`) und `:35` (`get_summary`) geben **alle** Einträge ungefiltert zurück. `e_{len+1}` als ID kollidiert nach einem Delete, und alles liegt nur im RAM.

**Lösung (Minimum, 2 Zeilen):**
```python
entries = [e for e in tracker_entries[tracker_type] if e["user_id"] == current_user.id]
entry_dict["id"] = uuid.uuid4().hex
```
**Regressionstest:** User A legt einen Eintrag an, User B ruft `GET /entries` auf → leere Liste. Danach auf ein SQLAlchemy-Modell `TrackerEntry` umstellen (siehe Review2 4.2).

### K6 Template-Widgets ohne ID → „Duplicate keys“-Crash *(Review2 2.2, unverändert)*

`template_sheet.dart:34-80`: Alle Template-Widgets sind `const WidgetInstance(...)` ohne `id` → alle haben `id == ''`. Beim Anwenden eines Templates mit mehreren Widgets: doppelte `Key('')` → Crash in `ReorderableListView` und im StaggeredGrid. Der Import (`import_layout_dialog.dart:42`) übernimmt fremde IDs ungeprüft.

**Lösung:** `WidgetInstance.create(...)` in den Templates, beim Import `w.copyWith(id: const Uuid().v4())`. An der Wurzel `@Default('') String id` durch `required String id` ersetzen (`widget_instance.dart:27`) und `build_runner` laufen lassen: Dann zeigt der Compiler jede Stelle.

---

## 3. 🟠 Hoch

### H1 Wetter-Schema passt nicht zu den Daten *(Review2 N2, unverändert)*
`widget_schema_validator.dart:63` verlangt `data.temperature`/`data.condition` auf oberster Ebene, der Mock liefert `data.current.temperature`. Nach K2 (Rückbenennung auf `'weather'`) wird das sofort wieder sichtbar. **Lösung:** siehe Review2 N2 (`required: ['location', 'current']`, `current.required: ['temperature', 'condition']`) plus der Test aus K2.

### H2 Undo-Limit wirkt nicht, Undo doppelt *(Review2 N3 und 2.9, unverändert)*
`providers.dart:38`: `[history[0], ...history.sublist(1), state]` ist die ganze Liste plus ein Element, es wird also nie gekürzt. Daneben existiert weiterhin `_undoStack` in `DashboardNotifier`. **Lösung:** Mit K1 nur noch `DashboardNotifier.undo()/redo()` behalten, `undoHistoryProvider`, `redoHistoryProvider` und `pushUndo()` löschen. `canUndo`/`canRedo` in den State aufnehmen, die Buttons damit deaktivieren.

### H3 Widget-Tests prüfen nichts *(Review2 N4, unverändert)*
- `golden_widget_test.dart:86,137,194,252,309`: `expect(find.byType(Container), findsWidgets)` ist immer wahr. Die Commit-Message „golden test isolation“ (`908e501`) ändert daran nichts.
- `pumpApp()` wird nur von `widget_states_test.dart` benutzt, sonst sind die Delegates weiterhin kopiert.
- **Lösung:** `find.byType(WidgetCard), findsOneWidget` plus inhaltliche Asserts (`find.text('22°')`). Wenn das rot ist, die Exception mit `tester.takeException()` ausgeben: Das ist der eigentliche Bug (sehr wahrscheinlich K1/K2/H1). Echte Goldens mit `matchesGoldenFile` oder die Datei ehrlich umbenennen.
- Die angegebenen „93 passing, 4 failing“ konnten nicht verifiziert werden. Die 4 roten Tests sind laut Commit „pre-existing layout issues“ und sollten benannt und als Issue erfasst werden, statt sie stehen zu lassen.

### H4 Schema-Migration: Beispiel-Migration schreibt in die falschen Daten *(neu, `4bf785e`)*
`widget_schema_migration.dart:120-137`: Die Migration `weather_summary` v1→v2 setzt `updated['config']['units'] = 'metric'`. `migrateData` bekommt aber den **Daten-Payload** (`{schemaVersion, data: {…}}`), nicht die Widget-Konfiguration. Es entsteht ein sinnloses `config`-Feld neben `data`. Die eigentliche Instanz-Config (`WidgetInstance.config`) bleibt unverändert. Außerdem weiterhin „bump version anyway“ (`:80`) und ein doppelter Aufruf in `main.dart:16` und `widget_providers.dart:15`.
**Lösung:** Die Beispiel-Migration und `'weather_summary': 2` entfernen. Solange es keine echte v2 eines Payloads gibt, ist keine Migration die richtige Migration. „bump version anyway“ durch `throw StateError(...)` ersetzen, den Aufruf in `main.dart` entfernen. Config-Defaults wie `units` gehören in `WidgetDefinition.defaultConfig`.

### H5 Hintergrund-Refresh weiterhin wirkungslos *(Review2 2.14, nur kosmetisch geändert)*
`register()` steht jetzt in `DashboardNotifier.addActiveWidget` (`dashboard_notifier.dart:137`), das die UI nicht aufruft (K1). Der Callback ist nur ein `debugPrint`. **Lösung:** Siehe Review2 2.14: Bei `AppLifecycleState.resumed` alle `widgetDataProvider(w.id)` für `activeWidgetsProvider` invalidieren, `RefreshInterval` gegen den Zeitstempel der letzten Ladung prüfen. Die Callback-Registry und die globale Instanz löschen.

### H6 App ↔ Backend weiterhin ohne Verbindung *(Review2 3.1, teilweise)*
✅ URL korrigiert (`$baseUrl/widgets/$widgetType/data`), ✅ `dart:io` → `http.ClientException`.
❌ `ApiWidgetDataRepository` wird **nirgends** benutzt: `widgetDataProvider` holt die Daten fest aus `mockDataProviderProvider` (`widget_providers.dart:26`). `widgetDataRepositoryProvider` wurde mit `widget_instance_data_provider.dart` gelöscht statt umgezogen.
❌ Kein Auth-Token (`dashboard_sync_service.dart`, `_authHeaders()`), `ApiWidgetDataRepository` schickt gar keine Header → jede echte Anfrage endet mit 401.
❌ `applyTemplate(String, int dashboardId)` gegen UUID-Strings, `Result` ist kein sealed type.
**Lösung:** `widgetDataRepositoryProvider` in `widget_providers.dart` neu anlegen (Mock/API per `--dart-define=USE_API=true`) und im `widgetDataProvider` verwenden. Dazu ein `authTokenProvider` mit einem Header-Interceptor in einem gemeinsamen `http.Client`-Provider. Details: Review2 3.1 und 3.3.

---

## 4. 🟡 Mittel

### Frontend
| # | Problem | Ort | Lösung |
|---|---|---|---|
| M1 | Registry-Cast `as WidgetDefinition<Object>` *(2.10)* | `widget_registry.dart:15` | `buildFromJson()` in der Definition kapseln, Registry `WidgetDefinition<dynamic>` ohne Cast (Review2 2.10) |
| M2 | `WidgetCard` nur gebaut, um `showConfigForm` aufzurufen; Zahlen immer `double`; Pflicht-Validator für alle Felder *(2.11)* | `dashboard_view.dart:333,401`, `widget_card.dart:313,348` | Top-Level-Funktion `showWidgetConfigDialog(...)`, `int.tryParse` falls `defaultValue is int`, `required`-Flag pro Feld |
| M3 | `onQuickAdd` schreibt fest in den Mock *(2.13)* | `widget_card.dart:174` | Über das Repository (H6) und als Callback von außen (M4) |
| M4 | `widgets/ui/base/widget_card.dart` importiert `dashboard/ui/views/providers.dart` *(2.12)* | `widget_card.dart:8-12` | Callbacks statt Provider-Importe; `features/widgets` darf `features/dashboard` nie importieren |
| M5 | Toter Code | `core/i18n/app_localizations.dart` (447 Zeilen, nach ARB-Umstellung unbenutzt), `widget_schema_cache.dart` (+ Test), `activeDashboardProvider`, `ResponsiveGridConfig.getAspectRatio`, No-Op-`dispose()`, zwei Registry-Definitionen (`widget_catalog.dart` + `widget_catalog_page.dart`), `argon2-cffi` | löschen; eine einzige Registry |
| M6 | Imports mit `../../../../../../generated/...` reichen über `lib/` hinaus | `main.dart:8`, `dashboard_view.dart:10`, alle `ui/types/*/…_widget.dart` | Funktioniert nur, weil Dart überzählige `..` am Paket-Root abschneidet. Durch `package:widgetly/generated/app_localizations.dart` ersetzen (Lint `always_use_package_imports` aktivieren) |
| M7 | `main.dart` importiert `material_ui` doppelt (mit und ohne Prefix) | `main.dart:1,5` | Prefix-Import entfernen |
| M8 | `dashboard_view.dart` noch 520 Zeilen (Undo, Katalog-Sheet, Datenauswahl) | – | `DashboardTile`-ConsumerWidget, `widget_catalog_sheet.dart`, Undo entfällt mit H2 |
| M9 | Riverpod-Mix `StateNotifierProvider`/`StateProvider`/`AsyncNotifier` | `providers.dart` | nach K1 nur `Notifier`/`AsyncNotifier` |
| M10 | Hartcodierte Farben/TextStyles, verschachtelter `RefreshIndicator`, `IconButton(onPressed: null)` als Drag-Handle, fehlende Tooltips *(5.5)* | `dashboard_view.dart:445-453`, `widget_card.dart:130-395` | siehe Review2 5.5 |
| M11 | `discarded_futures` bei Saves, `catch (e)` ohne Stacktrace, `debugPrint` neben `appLogger` *(5.6)* | `dashboard_notifier.dart`, `providers.dart` | Saves serialisieren, `catch (e, st)` → `appLogger.e(...)` |

### Backend
| # | Problem | Ort | Lösung |
|---|---|---|---|
| M12 | `/jobs/stats` hinter `/jobs/{job_id}` | `widgets.py:256/272` | Reihenfolge tauschen |
| M13 | `/api/notifications/notifications` | `notifications.py:106` | `@router.get("")` |
| M14 | Swagger-Login: `tokenUrl` ✅ korrigiert, aber `/login` erwartet JSON (`LoginRequest`), Swagger schickt Form-Daten | `auth.py:79` | zusätzlichen `/token`-Endpunkt mit `OAuth2PasswordRequestForm` anbieten |
| M15 | JWT-Fehlertext an den Client (`f"Invalid token: {e}"`) | `auth.py:37` | `detail="Invalid token"` |
| M16 | Kein eigenes Rate-Limit auf `/login`/`/register` | `auth.py` | `@limiter.limit("5/minute")` + `request: Request` |
| M17 | `async def` mit synchroner Session, `create_all` statt Alembic, `email: str`, keine Passwort-Policy, CORS nur API-Port, Encryption-Key-Datei, Legacy-FCM, Allowlist doppelt | siehe Review2 4.5 | siehe Review2 4.5 |
| M18 | `openapi.json` handgeschrieben, ohne `/api`-Prefix, mit den Bugs aus M12/M13 | `backend/openapi.json` | Löschen und in CI generieren: `python -c "import json; from app.main import app; print(json.dumps(app.openapi()))" > openapi.json`, dann `git diff --exit-code`. Optional den Dart-Client daraus generieren |

### Repo & CI
| # | Problem | Lösung |
|---|---|---|
| M19 | `.gitignore` enthält weder `.idea/` noch `*.iml` noch `*.db` | ergänzen (Tests legen sonst `backend/widgetly.db` an, siehe K4) |
| M20 | `widgetly.db` mit bcrypt-Hash weiterhin in der Git-History | `git filter-repo --path backend/widgetly.db --invert-paths` + Force-Push (vorher absprechen) |
| M21 | CI `analyze --fatal-infos` bei 139 Issues → immer rot | Restwarnungen beheben oder `--no-fatal-infos`, bis es auf 0 Infos geht |
| M22 | `build_runner` in CI ohne Diff-Prüfung | danach `git diff --exit-code` |
| M23 | `freezed_annotation: any`, `cupertino_ui: any`, `analyzer: ^14.0.0` | konkrete `^`-Versionen; `analyzer` entfernen |

---

## 5. 🔵 Niedrig

- **35** hartcodierte `Text('…')` bzw. Tooltips trotz ARB, u. a. `dashboard_view.dart:67,72,272-280,455`, `template_sheet.dart:29…`, `sync_options_sheet.dart:105`, `'Mein Dashboard'` (`dashboard_notifier.dart`). → in `app_de.arb`/`app_en.arb` aufnehmen.
- README: Die Clone-URL zeigt auf `zumazui123-creator/widgetly.git`, das Repo ist `pardonmycode/dummy`.
- Commits von zwei Identitäten (`zumazui123-creator`, `pardonmycode`). Wenn es dieselbe Person ist: `git config user.name/email` vereinheitlichen.
- `stash@{0}` enthält die verworfene Review2-Aktualisierung. Durch dieses Dokument überholt, kann mit `git stash drop` entfernt werden.
- `.hermes/hooks/flutter-test-gate.sh` greift nur, wenn Flutter installiert ist, und deckt das Backend nicht ab (siehe Abschnitt 1).

---

## 6. ✅ Seit Review2 erledigt und verifiziert

| Punkt | Commit |
|---|---|
| ARB-Lokalisierung mit `flutter gen-l10n` (`l10n.yaml`, `app_de.arb`/`app_en.arb`), dadurch `shouldReload` obsolet | `b34b069` |
| `python-jose` → `PyJWT`, `passlib` → `bcrypt` (abgesehen von K3) | `b34b069` |
| Backend-Abhängigkeiten aktualisiert, `pytest` in CI (Job aktuell rot, K3/K4) | `b34b069` |
| `tokenUrl` auf `/api/auth/login` | `b34b069` |
| Review-/TODO-Dateien nach `docs/` verschoben, `pubspec.yaml`-Beschreibung | `b34b069` |
| Doppeltes `/api/api` in `ApiWidgetDataRepository` behoben | `4bf785e` |
| `dart:io`/`SocketException` → `http.ClientException` | `4bf785e` |
| Tote Dateien `widget_data_provider.dart`, `widget_instance_data_provider.dart` gelöscht (damit erledigt: drei `widgetDataProvider`, `_errorStates`, `clearCache`, `hashCode`-Key, `ready` bei Validierungsfehler) | `4bf785e` |
| `build_runner` in CI | `4bf785e` |
| `mounted`-Checks in `DashboardWidgetsNotifier._loadWidgets` | `908e501` |
| Hermes-Hook `pre_verify` → `flutter test` | `35bd3ae` |

Aus Review2 bereits vorher erledigt (unverändert gültig): hängender Test, Localization-Delegates in Tests, UUID im Katalog, `copyWith` statt `clone`, Validator-Cache, OAuth-Mock hinter `DEV_OAUTH`, SlowAPI-Middleware, `SECRET_KEY` Pflicht in Production, 12 tote Widget-Dateien, `pubspec.lock` versioniert, `.idea`/`.iml`/`.db` aus dem Arbeitsbaum, `dart fix`.

---

## 7. Fahrplan

Reihenfolge nach Wirkung pro Aufwand. **Jeder Schritt mit Regressionstest und grünem lokalem Lauf.**

1. **K3** `cryptography` in den Requirements (1 Zeile) und **K4** `conftest.py` → Backend-CI grün. *Aufwand: ~30 min.*
2. **K5** Tracker-Filter + UUID (2 Zeilen + Test). *~20 min.*
3. **K2** Wetter-ID zurück, Mapping im API-Repository, Migration raus (H4), **H1** Schema korrigieren, Mock-gegen-Schema-Test für alle Widgets. *~1–2 h.*
4. **K6** Template-/Import-IDs, `id` required. *~30 min.*
5. **K1** ein State-Modell (inkl. H2 Undo, H5 Refresh). Das ist der große Brocken. *~0,5–1 Tag.*
6. **H3** Widget-Tests aussagekräftig machen, danach erst die „4 pre-existing failures“ angehen.
7. **H6** Repository + Auth-Header, dann M-Punkte nach Bedarf.
8. Lokal Flutter installieren, damit `flutter test` und der Hermes-Hook überhaupt laufen können. Für das Backend einen zweiten Hook bzw. ein `make test` ergänzen, das beides ausführt.
