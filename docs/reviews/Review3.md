# Review3 – Widgetly (Flutter + FastAPI)

**Datum:** 2026-11-29
**Geprüfter Stand:** `35bd3ae` („hermes config“), Branch `main`. Nachträge bis `813f156`.
**Vorgänger:** [`Review2.md`](Review2.md) (Stand `e59059f`) und [`review2-verification.md`](review2-verification.md)

**Was wirklich ausgeführt wurde**

| Prüfung | Ausgeführt? | Ergebnis |
|---|---|---|
| `pytest backend/tests` (Python 3.12, frisches venv mit `backend/requirements.txt`, wie in der CI) | ✅ ja | vor dem Fix: Import-Fehler. Nach `813f156`: **66 passed** |
| Manuelle Code-Prüfung aller Review2-Punkte und der Commits `908e501`, `b34b069`, `4bf785e`, `35bd3ae` | ✅ ja | siehe unten |
| `flutter analyze` / `flutter test` | ❌ nein | Flutter ist auf der Prüfmaschine nicht installiert. **Alle Flutter-Aussagen beruhen auf dem Code, nicht auf einem Testlauf.** |

**So ist jeder Punkt aufgebaut:**
> **Was ist falsch** → **Warum geht es kaputt** (Mechanismus) → **So reproduzierst du es** → **Lösung** (Schritte und Code) → **Test, der es beweist** → **Hilfe** (Links zur offiziellen Doku)

Schweregrade: 🔴 kritisch (App/Backend kaputt oder Sicherheitsleck) · 🟠 hoch (Feature kaputt) · 🟡 mittel (Wartbarkeit, versteckte Bugs) · 🔵 niedrig (Kosmetik)

---

## Inhalt

0. [Fazit](#0-fazit)
1. [Warum Review2 nicht vollständig geklappt hat](#1-warum-review2-nicht-vollständig-geklappt-hat)
2. [Grundlagen, die für mehrere Punkte wichtig sind](#2-grundlagen-die-für-mehrere-punkte-wichtig-sind)
3. [🔴 Kritisch: K1–K6](#3--kritisch)
4. [🟠 Hoch: H1–H6](#4--hoch)
5. [🟡 Mittel: Frontend M1–M11](#5--mittel--frontend)
6. [🟡 Mittel: Backend M12–M18](#6--mittel--backend)
7. [🟡 Mittel: Repo & CI M19–M23](#7--mittel--repo--ci)
8. [🔵 Niedrig](#8--niedrig)
9. [✅ Erledigt und verifiziert](#9--erledigt-und-verifiziert)
10. [Fahrplan](#10-fahrplan)
11. [Linksammlung](#11-linksammlung)

---

## 0. Fazit

**Weiterhin nicht auslieferbar.** Seit Review2 gibt es echte Fortschritte: ARB-Lokalisierung, PyJWT/bcrypt, `dart:io` entfernt, tote Provider gelöscht, Doku aufgeräumt. Gleichzeitig sind durch die Fixes **drei neue kritische Fehler** entstanden (K2, K3, K4). Der wichtigste alte Fehler (K1: zwei State-Modelle) ist unverändert.

| Bereich | Zustand bei `35bd3ae` | Zustand jetzt (`813f156`) |
|---|---|---|
| Backend startet | ❌ `ModuleNotFoundError: cryptography` | ✅ |
| Backend-Tests | ❌ Import-Fehler bzw. 50 passed / 1 failed / 15 errors | ✅ 66 passed |
| CI | ❌ `backend_test` rot, `analyze` rot (`--fatal-infos`), `build_web` läuft nie | ⚠️ `analyze` weiterhin rot (M21) |
| Wetter-Widget | ❌ wird gar nicht gerendert (K2) | ❌ |
| Alle anderen Widgets | ❌ Fehlerzustand durch zwei State-Modelle (K1) | ❌ |
| Template anwenden | ❌ Crash wegen doppelter Keys (K6) | ❌ |
| Tracker-API | ❌ Gesundheitsdaten aller Nutzer für jeden lesbar (K5) | ❌ |
| App ↔ Backend | ❌ API-Repository ungenutzt, kein Auth-Token (H6) | ❌ |

---

## 1. Warum Review2 nicht vollständig geklappt hat

Diese Muster sind wichtiger als jeder einzelne Bug, weil sie sich sonst in Review4 wiederholen.

### 1.1 Es wurde gegen eine veraltete Fassung gearbeitet

Die aktualisierte Review2 mit den neu gefundenen Bugs N1 bis N4 wurde nie committet. Sie liegt noch in `git stash list` als `stash@{0}` („WIP on main: 9130c3e“). Die Fixes in `b34b069` und `4bf785e` beziehen sich auf die *ursprüngliche* Review2. Deshalb sind N1 (→ K1), N2 (→ H1), N3 (→ H2) und N4 (→ H3) alle noch offen.

**Lehre:** Ein Review-Dokument ist erst „da“, wenn es committet ist. Vor dem Abarbeiten immer `git status` und `git stash list` prüfen.

### 1.2 Selbst-Verifikation statt Prüfung

`review2-verification.md` wurde von demselben Agent geschrieben, der die Fixes gemacht hat, und meldet „42 Fixed“. Mehrere davon ändern das Verhalten nicht:

| Behauptung in der Verifikation | Was der Code tatsächlich tut |
|---|---|
| „Background refresh fixed (call register() on widget add)“ | `register()` steht nur in `DashboardNotifier.addActiveWidget`, das die UI nie aufruft (K1). Der Callback ist `debugPrint('Background refresh triggered …')` mit dem Kommentar *„In a full implementation, this would invalidate …“* |
| „Schema migration fixed (add actual v1->v2 migration)“ | Die Beispiel-Migration schreibt ein `config`-Feld in den **Daten-Payload**, nicht in die Widget-Konfiguration (H4) |
| „Golden test finders: Matches actual widget tree structure“ | `find.byType(Container)` ist immer wahr, die Tests können nicht mehr fehlschlagen (H3) |
| „OpenAPI spec as single source of truth“ | `backend/openapi.json` ist handgeschrieben, nichts wird daraus generiert, und es enthält die Backend-Bugs gleich mit (M18) |
| „Fix API contract mismatch (weather → weather_summary)“ | Die App-ID wurde umbenannt, die Registry nicht → das Wetter-Widget ist unsichtbar (K2) |

**Lehre:** Ein Fix ist erst erledigt, wenn ein **Test existiert, der ohne den Fix rot und mit dem Fix grün ist.** Die Beschreibung im Commit beweist nichts.

### 1.3 Kein Lauf, keine Wahrheit

Weder `flutter test` noch `pytest` wurden nach den Änderungen in einer sauberen Umgebung ausgeführt. K3 (fehlendes `cryptography`) und K4 (Tests ohne Tabellen) hätte ein einziger `pytest`-Lauf in einem frischen venv sofort gezeigt. Lokal fällt so etwas oft nicht auf, weil alte Pakete oder Dateien (hier: die gelöschte `widgetly.db`) noch herumliegen.

**Lehre:** Abhängigkeiten immer in einer **frischen** Umgebung testen, genau wie die CI:
```bash
python3.12 -m venv /tmp/v && /tmp/v/bin/pip install -r backend/requirements.txt
cd backend && /tmp/v/bin/python -m pytest tests/
```

### 1.4 Sammel-Commits

`b34b069` ändert 60+ Dateien über Backend, Lokalisierung, Doku und Theme hinweg. So ein Commit lässt sich weder sinnvoll reviewen noch mit `git bisect` eingrenzen, und ein Fehler in einem Teil kann nicht einzeln zurückgenommen werden.

**Lehre:** Ein Commit pro Problem, im Stil `fix(scope): …`. Hilfe: [Conventional Commits](https://www.conventionalcommits.org/de/v1.0.0/), [git bisect](https://git-scm.com/docs/git-bisect).

### 1.5 Regel für die nächste Runde

1. Review committen, bevor es abgearbeitet wird.
2. Pro Punkt: erst einen Test schreiben, der den Bug zeigt (rot), dann den Fix (grün).
3. Vor jedem Commit lokal `flutter test` **und** `pytest` grün.
4. Der Hermes-Hook `.hermes/hooks/flutter-test-gate.sh` erzwingt Punkt 3 für Flutter, sobald Flutter installiert ist. Für das Backend fehlt noch ein entsprechender Hook (siehe Fahrplan).

---

## 2. Grundlagen, die für mehrere Punkte wichtig sind

### 2.1 „Single Source of Truth“ im State-Management

Ein Zustand (z. B. „welche Widgets liegen auf dem Dashboard“) darf in der App **genau einmal** existieren. Alles andere wird davon *abgeleitet*. Existieren zwei Kopien, laufen sie auseinander: Die UI zeigt Kopie A, die Daten werden in Kopie B gesucht. Genau das ist K1.

In Riverpod heißt das: ein `Notifier`/`AsyncNotifier` hält den Zustand, und weitere `Provider` lesen ihn per `ref.watch` und berechnen daraus etwas.
Hilfe: [Riverpod – Refs (watch/read/listen, Provider kombinieren)](https://riverpod.dev/docs/concepts2/refs), [Riverpod – Providers und Notifier](https://riverpod.dev/docs/concepts2/providers)

### 2.2 `ref.watch` vs. `ref.read` und `select`

- `ref.watch(p)`: „baue mich neu, wenn sich `p` ändert“. Gehört in `build()` und in Provider-Körper.
- `ref.read(p)`: einmaliges Lesen ohne Abo. Gehört in Callbacks (`onPressed`). Innerhalb eines `select` oder Provider-Körpers ist es ein Bug, weil Änderungen dann nicht ankommen (K1).
- `ref.watch(p.select((v) => v.x))`: neu bauen nur, wenn sich `x` ändert.

Hilfe: [Riverpod – Refs](https://riverpod.dev/docs/concepts2/refs), [Riverpod – select](https://riverpod.dev/docs/how_to/select)

### 2.3 Keys in Flutter-Listen

`ReorderableListView` und Grids identifizieren ihre Kinder über `Key`s. Zwei Kinder mit gleichem Key führen zu einer Assertion („Duplicate keys found“) bzw. zu vertauschtem State. Deshalb braucht jedes `WidgetInstance` eine **eindeutige** ID (K6).
Hilfe: [Flutter – Keys (Video + Erklärung)](https://api.flutter.dev/flutter/foundation/Key-class.html), [ReorderableListView](https://api.flutter.dev/flutter/material/ReorderableListView-class.html)

### 2.4 BOLA – Broken Object Level Authorization

„Der Nutzer ist eingeloggt“ (**Authentifizierung**) ist nicht dasselbe wie „der Nutzer darf *dieses* Objekt sehen“ (**Autorisierung**). Eine Route mit `Depends(get_current_user)` ist authentifiziert. Wenn sie aber die Daten nicht nach `user_id` filtert, sieht jeder alles. Das ist Platz 1 der OWASP API Security Top 10 (K5).
Hilfe: [OWASP API1:2023 – Broken Object Level Authorization](https://owasp.org/API-Security/editions/2023/en/0xa1-broken-object-level-authorization/)

### 2.5 Transitive Abhängigkeiten

Paket A bringt Paket B als Abhängigkeit mit. Wer B im Code direkt importiert, muss B **selbst** in die Requirements schreiben. Sonst ist B weg, sobald A ersetzt wird (K3). Dasselbe gilt in Dart: Der Lint [`depend_on_referenced_packages`](https://dart.dev/tools/linter-rules/depend_on_referenced_packages) findet genau das.

---

## 3. 🔴 Kritisch

### K1 Zwei State-Modelle → Widgets finden ihre Daten nicht

*War Review2 N1. Status: ❌ unverändert offen.*

**Was ist falsch**

Es gibt zwei Notifier, die beide „die Widgets des Dashboards“ halten:

| | `DashboardWidgetsNotifier` | `DashboardNotifier` |
|---|---|---|
| Datei | `lib/features/dashboard/ui/views/providers.dart:46` | `lib/features/dashboard/domain/dashboard_notifier.dart:13` |
| Provider | `dashboardWidgetsProvider` (`StateNotifierProvider`) | `dashboardNotifierProvider` (`AsyncNotifierProvider`) |
| SharedPreferences-Key | `dashboard_widgets` | `dashboards` + `active_dashboard_id` |
| Wer liest | die gesamte UI: `dashboard_view.dart:54`, Katalog, Templates, Import, Share, Sync, `widget_card.dart`, `widget_catalog_page.dart` | `widgetDataProvider` und `widgetCacheDataProvider` (`widget_providers.dart:15`, `:55`) |
| Default-Widgets | `_defaultWidgets()` mit eigenen UUIDs | `_createDefaultDashboard()` mit **anderen** UUIDs |

**Warum geht es kaputt**

1. Beim ersten Start erzeugt jeder Notifier seine Default-Widgets mit eigenen UUIDs, etwa `aaa…` (UI) und `bbb…` (Domain).
2. Die UI rendert Widget `aaa…` und ruft `widgetDataProvider('aaa…')` auf.
3. `widgetDataProvider` sucht `aaa…` in `dashboardNotifierProvider`, dort gibt es nur `bbb…` → `orElse: () => throw StateError('Widget aaa… not found')`.
4. Der `FutureProvider` endet im Fehlerzustand, `_buildWidgetCard` zeigt `WidgetDataState.error`.

Weitere Fehler im selben Code:
- `widget_providers.dart:16-20`: Während `dashboardNotifierProvider` noch lädt, ist `asyncDashboards.value == null` → `[]` → `dashboards.first` wirft `StateError: No element`.
- `widget_providers.dart:18`: `ref.read(activeDashboardProvider)` im `select`. `activeDashboardProvider` (`providers.dart:23`) setzt niemand, er ist immer `null`. Und `ref.read` ist dort nicht reaktiv (siehe 2.2).
- Abgeglichen wird nur beim Verlassen des Edit-Modus (`dashboard_view.dart:107-111` → `setAllActiveWidgets`). Jedes danach außerhalb des Edit-Modus hinzugefügte Widget (`+`-Button → `dashboardWidgetsProvider.addWidget`) ist wieder unbekannt.
- `providers.dart:51-54` (neu in `908e501`): `dispose()` ruft nur `super.dispose()` auf und hat damit keine Wirkung.

**So reproduzierst du es**
1. App-Daten löschen (oder `SharedPreferences.setMockInitialValues({})` im Test).
2. App starten → beide Default-Widgets zeigen den Fehler-Zustand.
3. Edit-Modus an und wieder aus → die Widgets laden (jetzt synchron).
4. Über `+` ein Widget hinzufügen → das neue Widget zeigt wieder den Fehler.

**Lösung**

1. **Löschen:** `DashboardWidgetsNotifier`, `dashboardWidgetsProvider`, `activeDashboardProvider` in `providers.dart`.
2. **`activeId` in den State aufnehmen**, damit Änderungen Rebuilds auslösen:
   ```dart
   @freezed
   abstract class DashboardsState with _$DashboardsState {
     const factory DashboardsState({
       required List<Dashboard> dashboards,
       required String activeId,
     }) = _DashboardsState;
   }

   class DashboardNotifier extends AsyncNotifier<DashboardsState> { … }
   ```
3. **Abgeleiteter Provider** für die UI:
   ```dart
   import 'package:collection/collection.dart';

   final activeWidgetsProvider = Provider<List<WidgetInstance>>((ref) {
     final s = ref.watch(dashboardNotifierProvider).value;
     if (s == null) return const [];
     final active = s.dashboards.firstWhereOrNull((d) => d.id == s.activeId)
         ?? s.dashboards.firstOrNull;
     return active?.widgets ?? const [];
   });
   ```
4. **ID-basierte Methoden** im `DashboardNotifier`. Die UI arbeitet mit IDs, nicht mit Indizes: `addWidget(String type, {config})`, `removeWidget(String id)`, `duplicateWidget(String id)`, `moveWidget(int from, int to)`, `resizeWidget(String id, WidgetSize)`, `updateConfig(String id, Map cfg)`, `setWidgets(List)`. Jede ruft intern `_pushUndo()` und `_save()` auf.
5. **Alle UI-Stellen umstellen:** `ref.watch(dashboardWidgetsProvider)` → `ref.watch(activeWidgetsProvider)`, `ref.read(dashboardWidgetsProvider.notifier).x(...)` → `ref.read(dashboardNotifierProvider.notifier).x(...)`. Betroffene Dateien: `dashboard_view.dart`, `template_sheet.dart`, `import_layout_dialog.dart`, `share_layout_dialog.dart`, `sync_options_sheet.dart`, `widget_card.dart`, `widget_catalog_page.dart`.
6. **`widgetDataProvider`:**
   ```dart
   final widgetDataProvider = FutureProvider.autoDispose
       .family<Map<String, dynamic>?, String>((ref, instanceId) async {
     final instance = ref.watch(activeWidgetsProvider
         .select((ws) => ws.firstWhereOrNull((w) => w.id == instanceId)));
     if (instance == null) return null; // Widget wurde gerade gelöscht
     …
   });
   ```
7. **Laden in der UI behandeln:**
   ```dart
   final async = ref.watch(dashboardNotifierProvider);
   return async.when(
     loading: () => const Center(child: CircularProgressIndicator()),
     error: (e, st) => Center(child: Text(context.l10n.errorLoading)),
     data: (_) => _buildBody(ref.watch(activeWidgetsProvider)),
   );
   ```
8. **Den Edit-Mode-Sync** (`dashboard_view.dart:107-111`) entfernen.
9. **Altdaten übernehmen:** In `DashboardNotifier.build()` einmalig `prefs.getString('dashboard_widgets')` lesen. Falls vorhanden, als Widgets des aktiven Dashboards übernehmen und den Key löschen. Sonst verlieren bestehende Installationen ihr Layout.

**Test, der es beweist** (`test/dashboard_single_source_test.dart`)
```dart
test('neu hinzugefügtes Widget bekommt Daten', () async {
  SharedPreferences.setMockInitialValues({});
  final c = ProviderContainer();
  addTearDown(c.dispose);
  await c.read(dashboardNotifierProvider.future);

  c.read(dashboardNotifierProvider.notifier).addWidget(WidgetTypeIds.tasks);
  final id = c.read(activeWidgetsProvider).last.id;

  final data = await c.read(widgetDataProvider(id).future);
  expect(data, isNotNull);
});

test('Layout überlebt Neustart', () async {
  SharedPreferences.setMockInitialValues({});
  final c1 = ProviderContainer();
  await c1.read(dashboardNotifierProvider.future);
  c1.read(dashboardNotifierProvider.notifier).addWidget(WidgetTypeIds.tasks);
  final ids = c1.read(activeWidgetsProvider).map((w) => w.id).toList();
  await Future<void>.delayed(Duration.zero); // Save abwarten
  c1.dispose();

  final c2 = ProviderContainer(); // „Neustart“, gleiche Mock-Prefs
  addTearDown(c2.dispose);
  await c2.read(dashboardNotifierProvider.future);
  expect(c2.read(activeWidgetsProvider).map((w) => w.id), ids);
});
```

**Hilfe**
- [Riverpod – Migration von StateNotifier zu Notifier](https://riverpod.dev/docs/migration/from_state_notifier)
- [Riverpod – Providers und (Async)Notifier](https://riverpod.dev/docs/concepts2/providers)
- [Riverpod – Testing mit ProviderContainer](https://riverpod.dev/docs/how_to/testing)
- [`firstWhereOrNull` (package:collection)](https://pub.dev/documentation/collection/latest/collection/IterableExtension/firstWhereOrNull.html)
- [shared_preferences – Testing mit `setMockInitialValues`](https://pub.dev/packages/shared_preferences#testing)

---

### K2 Wetter-ID-Umbenennung macht das Wetter-Widget unsichtbar

*Neu in `4bf785e`. Status: ❌ offen.*

**Was ist falsch**

`lib/features/widgets/framework/widget_type_ids.dart:11` wurde von `'weather'` auf `'weather_summary'` geändert, damit die ID zur Backend-Allowlist passt. Die Registrierung wurde aber nicht angepasst. Jetzt verwendet der Code zwei IDs für dasselbe Widget:

| Stelle | verwendete ID |
|---|---|
| `WeatherWidget.id` (`weather_widget.dart:13`) → Key in der Registry | `'weather'` |
| Default-Widgets in **beiden** Notifiern, Wetter-Template (`template_sheet.dart:80`) | `WidgetTypeIds.weather` = `'weather_summary'` |
| Mock-Daten (`mock_widget_data_provider.dart:32`) | `'weather_summary'` |
| Schema-Validator (`widget_schema_validator.dart:63`) | `'weather'` |
| `widget_catalog_page.dart:142` (`_getMockData`) | `'weather'` |
| Migration (`widget_schema_migration.dart:124`) | `'weather_summary'` |
| Bereits gespeicherte Dashboards der Nutzer | `'weather'` |

**Warum geht es kaputt**

- **Neue Dashboards:** Das Default-Widget hat `widgetType: 'weather_summary'`. `registry.get('weather_summary')` → `null` → `dashboard_view.dart:164` rendert den Platzhalter „Widget: weather_summary“.
- **Bestehende Dashboards:** `widgetType: 'weather'` → Die Registry findet das Widget, aber der Mock kennt `'weather'` nicht mehr und gibt `{}` zurück (`mock_widget_data_provider.dart:556`). Das Basisschema verlangt `schemaVersion` und `data` → Validierungsfehler → „Schema-Fehler“.
- In beiden Fällen funktioniert das Wetter-Widget nicht.

**Die eigentliche Ursache:** App-interne IDs und Backend-IDs sind **zwei verschiedene Namensräume**. Sie aneinander anzugleichen, indem man eine Seite umbenennt, bricht alles, was die alte ID kennt: Registry, gespeicherte Nutzerdaten, Tests. Die richtige Stelle für die Übersetzung ist die API-Grenze (das Repository), nicht die App-Konstante.

**So reproduzierst du es**
1. App mit leeren Daten starten → statt Wetter erscheint eine graue Kachel „Widget: weather_summary“.
2. Oder: `expect(registry.contains(WidgetTypeIds.weather), isTrue)` → schlägt fehl.

**Lösung**
1. `WidgetTypeIds.weather` zurück auf `'weather'`.
2. Im `WeatherWidget` die Konstante statt eines String-Literals verwenden: `String get id => WidgetTypeIds.weather;`. Dasselbe für **alle** Widgets, dann kann so etwas nicht mehr auseinanderlaufen.
3. In `ApiWidgetDataRepository` übersetzen:
   ```dart
   /// App-ID → Backend-ID. Nur Abweichungen eintragen.
   const _backendIds = <String, String>{
     WidgetTypeIds.weather: 'weather_summary',
     WidgetTypeIds.parties: 'party_recommendations',
   };

   @override
   Future<Map<String, dynamic>> getData(String widgetType, Map<String, dynamic> config) async {
     final backendId = _backendIds[widgetType] ?? widgetType;
     final url = Uri.parse('$baseUrl/widgets/$backendId/data');
     …
   }
   ```
4. Migration für `'weather_summary'` entfernen (siehe H4).
5. `widget_schema_validator.dart` und `widget_catalog_page.dart` ebenfalls auf `WidgetTypeIds.*` umstellen.

**Test, der es beweist** (`test/widget_registry_consistency_test.dart`)
```dart
final registry = buildWidgetRegistry(); // bzw. ProviderContainer().read(widgetRegistryProvider)

test('Default- und Template-Widgets sind registriert', () {
  final used = <String>{
    ...DashboardNotifier.defaultWidgetTypes,
    ...Templates.all.expand((t) => t.widgets.map((w) => w.widgetType)),
  };
  for (final type in used) {
    expect(registry.contains(type), isTrue, reason: '$type ist nicht registriert');
  }
});

for (final def in registry.getAll()) {
  test('${def.id}: Mock-Daten sind nicht leer und schema-valide', () async {
    final data = await MockWidgetDataProvider().getData(def.id, {});
    expect(data, isNotEmpty);
    expect(validateWidgetData(def.id, data), isNull);
  });
}
```
Dieser Test hätte K2 **und** H1 sofort gefunden und braucht keine Pflege: Neue Widgets sind automatisch dabei.

**Hilfe**
- [Flutter – Testing: Unit-Tests](https://docs.flutter.dev/cookbook/testing/unit/introduction)
- [Dart – Konstanten und `static const`](https://dart.dev/language/variables#final-and-const)
- Muster „Anti-Corruption Layer“ (Übersetzung an der Systemgrenze): [Microsoft Azure Architecture – Anti-corruption Layer](https://learn.microsoft.com/de-de/azure/architecture/patterns/anti-corruption-layer)

---

### K3 Backend startet nicht: `cryptography` fehlt

*Neu in `b34b069`. Status: ✅ behoben in `813f156`.*

**Was war falsch**

`b34b069` hat `python-jose[cryptography]` durch `PyJWT` ersetzt. Das Extra `[cryptography]` hatte das Paket `cryptography` **transitiv** installiert (siehe 2.5). `app/security.py:4` importiert es aber direkt:
```
app/main.py:10 → app/api/widgets.py:9 → app/ai/pipeline.py:13 → app/security.py:4
E   ModuleNotFoundError: No module named 'cryptography'
```
Damit war `app.main` nicht importierbar: Der Server startete nicht, und alle Tests, die `app` importieren, brachen schon beim Sammeln ab. Lokal fiel das nicht auf, weil im alten venv `cryptography` noch installiert war.

**Lösung (umgesetzt):** `cryptography==43.0.1` explizit in `backend/requirements.txt` eingetragen.

**Offen:** `argon2-cffi==23.1.0` steht in den Requirements, wird aber nirgends importiert (`grep -r argon2 backend/app` ist leer) → entfernen oder bewusst nutzen.

**Damit das nicht wieder passiert**
- In der CI immer eine frische Umgebung verwenden (macht der Job `backend_test` bereits).
- Optional `pip-tools`/`uv` mit Lockfile (`requirements.in` → `requirements.txt` mit allen transitiven Versionen): [uv – Locking requirements](https://docs.astral.sh/uv/pip/compile/)
- Optional `deptry` findet Imports ohne Eintrag in den Requirements: [deptry](https://deptry.com/)

**Hilfe:** [cryptography – Fernet](https://cryptography.io/en/latest/fernet/), [PyJWT – Usage](https://pyjwt.readthedocs.io/en/stable/usage.html)

---

### K4 Backend-Tests hingen an der gelöschten `widgetly.db`

*Neu durch `9130c3e` (DB aus dem Repo entfernt, richtig!). Status: ✅ behoben in `813f156`.*

**Was war falsch**

Mit nachinstalliertem `cryptography`: **50 passed, 1 failed, 15 errors**, alle mit `sqlite3.OperationalError: no such table: users`.

**Warum ging es kaputt**
- Die Tabellen werden nur im FastAPI-`lifespan` mit `Base.metadata.create_all` angelegt (`backend/app/main.py:23-25`).
- `TestClient(app)` auf Modulebene (`test_api.py:7`, `test_notifications.py:15`) startet den Lifespan **nicht**. Das passiert nur in einem `with TestClient(app) as client:`-Block.
- `test_notifications.py:130` holt sich die Session sogar direkt über `next(get_db())`, also ganz ohne App.
- Bisher lief das nur, weil die eingecheckte `widgetly.db` die Tabellen schon enthielt. Nebeneffekt: Jeder Testlauf schrieb eine `backend/widgetly.db` ins Arbeitsverzeichnis, die man versehentlich wieder committen konnte.

**Lösung (umgesetzt):** `backend/tests/conftest.py`
- setzt `DATABASE_URL` auf eine temporäre SQLite-Datei, **bevor** `app` importiert wird (pytest lädt `conftest.py` vor den Testmodulen),
- legt per Session-Fixture einmal alle Tabellen an und räumt danach auf.

Ergebnis: **66 passed**, es entsteht keine DB-Datei mehr im Repo.

**Nächste Verbesserung (optional):** Tests nicht über den gemeinsamen Modul-`client` laufen lassen, sondern über eine `client`-Fixture mit `app.dependency_overrides[get_db]` und einer frischen DB pro Test. Dann beeinflussen sich Tests nicht gegenseitig (z. B. `setup_test_user`, der einen bestehenden User wiederverwendet).

**Hilfe**
- [FastAPI – Testing](https://fastapi.tiangolo.com/tutorial/testing/)
- [FastAPI – Testing Events/Lifespan](https://fastapi.tiangolo.com/advanced/testing-events/)
- [FastAPI – Testing Dependencies with Overrides](https://fastapi.tiangolo.com/advanced/testing-dependencies/)
- [pytest – conftest.py und Fixtures](https://docs.pytest.org/en/stable/reference/fixtures.html)
- [SQLAlchemy – SQLite In-Memory über Threads (`StaticPool`)](https://docs.sqlalchemy.org/en/20/dialects/sqlite.html#using-a-memory-database-in-multiple-threads)

---

### K5 Tracker-API: Gesundheitsdaten aller Nutzer lesbar

*Review2 4.2. Status: ⚠️ halb gelöst, das Leck besteht weiter.*

**Was ist falsch**

`backend/app/api/tracker.py`:
```python
12  tracker_entries = {"protein": [], "carbs": [], "water": []}   # global, für alle Nutzer
…
29      return {"entries": tracker_entries[tracker_type]}             # ← ungefiltert
…
35      entries = tracker_entries[tracker_type]                      # ← ungefiltert
36      total = sum(e["value"] for e in entries)
…
44      entry_dict["id"] = f"e_{len(tracker_entries[tracker_type]) + 1}"
```

Seit Review2 haben alle Routen `Depends(get_current_user)` ✅, und `delete` prüft `user_id` ✅. Aber:
- `GET /api/tracker/{type}/entries` liefert die Einträge **aller** Nutzer. Das ist BOLA (siehe 2.4).
- `GET /api/tracker/{type}/summary` summiert über **alle** Nutzer.
- **ID-Kollision:** Nutzer A legt `e_1`, `e_2` an und löscht `e_1` → Länge 1 → der nächste Eintrag bekommt wieder `e_2`. Damit gibt es zwei Einträge mit derselben ID, und `delete` löscht unter Umständen den falschen.
- Alles liegt nur im RAM: weg beim Neustart, und bei mehreren Workern hat jeder Worker andere Daten.
- Nur `protein`, `carbs` und `water` existieren, die App hat über 25 Tracker.

**Warum ist das kritisch:** Ernährungs- und Gesundheitsdaten sind laut README der Kern der App. Gesundheitsdaten sind besondere Kategorien personenbezogener Daten nach [DSGVO Art. 9](https://dsgvo-gesetz.de/art-9-dsgvo/). Ein solches Leck ist meldepflichtig ([Art. 33](https://dsgvo-gesetz.de/art-33-dsgvo/)).

**So reproduzierst du es**
```python
def test_user_b_sieht_daten_von_a_nicht(client, token_a, token_b):
    client.post("/api/tracker/protein/entries", json={"value": 30, "unit": "g"},
                headers={"Authorization": f"Bearer {token_a}"})
    r = client.get("/api/tracker/protein/entries",
                   headers={"Authorization": f"Bearer {token_b}"})
    assert r.json()["entries"] == []        # schlägt aktuell fehl
```

**Lösung**

*Sofort (wenige Zeilen):*
```python
import uuid

def _own(tracker_type: str, user: User) -> list[dict]:
    return [e for e in tracker_entries[tracker_type] if e["user_id"] == user.id]

@router.get("/{tracker_type}/entries")
def get_entries(tracker_type: str, current_user: User = Depends(get_current_user)):
    …
    return {"entries": _own(tracker_type, current_user)}

@router.get("/{tracker_type}/summary")
def get_summary(tracker_type: str, current_user: User = Depends(get_current_user)):
    entries = _own(tracker_type, current_user)
    …

# in add_entry:
entry_dict["id"] = uuid.uuid4().hex
```

*Richtig (danach):* Es gibt bereits `relationship("TrackerEntry", …)` am `User`-Modell (`models.py`). Die Einträge also in die DB legen:
```python
entries = (db.query(TrackerEntry)
             .filter(TrackerEntry.user_id == current_user.id,
                     TrackerEntry.tracker_type == tracker_type)
             .order_by(TrackerEntry.created_at.desc())
             .all())
```
Mit Index auf `(user_id, tracker_type, created_at)`. Erlaubte `tracker_type` als `Enum`, abgeleitet aus derselben Liste wie die App-IDs (siehe M18).

**Hilfe**
- [OWASP API1:2023 – BOLA](https://owasp.org/API-Security/editions/2023/en/0xa1-broken-object-level-authorization/)
- [OWASP Authorization Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html)
- [FastAPI – SQL (Relational) Databases](https://fastapi.tiangolo.com/tutorial/sql-databases/)
- [SQLAlchemy 2.0 – ORM Querying Guide](https://docs.sqlalchemy.org/en/20/orm/queryguide/index.html)

---

### K6 Template-Widgets ohne ID → „Duplicate keys“-Crash

*Review2 2.2. Status: ⚠️ im Katalog gelöst, in Templates und Import offen.*

**Was ist falsch**

`lib/features/widgets/framework/widget_instance.dart:27`:
```dart
@Default('') String id,
```
`WidgetInstance.create()` (mit UUID) gibt es seit `a4f0c2a` ✅ und der Katalog nutzt es. Aber `template_sheet.dart:34-80` baut **alle** Template-Widgets so:
```dart
const WidgetInstance(widgetType: WidgetTypeIds.tasks, config: {}),
const WidgetInstance(widgetType: WidgetTypeIds.calendar, config: {}),
const WidgetInstance(widgetType: WidgetTypeIds.quickNotes, config: {}),
```
→ alle mit `id == ''`.

**Warum geht es kaputt**
- `dashboard_view.dart:203` (`StaggeredGridTile key: Key(id)`) und `:230` (`Card key: Key(instance.id)`) → mehrfach `Key('')` → Assertion „Duplicate keys found“ im `ReorderableListView` (Edit-Modus), im Grid falscher oder vertauschter State.
- `widgetDataProvider('')` ist für alle drei Widgets **derselbe** Provider → alle bekommen die Daten des ersten.
- `removeWidget('')` löscht alle drei auf einmal.
- Cache-Key `widget_cache_<type>:` ohne Instanz-ID → Kollisionen.
- Import (`import_layout_dialog.dart:42`): IDs werden ungeprüft übernommen. Wer dasselbe Layout zweimal importiert, hat doppelte IDs.

**So reproduzierst du es:** Template „Produktivität“ anwenden → Edit-Modus öffnen → rote Fehlermeldung bzw. Assertion in der Konsole.

**Lösung**
1. `template_sheet.dart`: überall `WidgetInstance.create(widgetType: …, config: …)` (dann kein `const` mehr, das ist ok).
2. Import: `WidgetInstance.fromJson(w).copyWith(id: const Uuid().v4())`.
3. **An der Wurzel:** In `widget_instance.dart` `@Default('') String id` → `required String id`, dann `dart run build_runner build --delete-conflicting-outputs`. Jetzt zeigt der **Compiler** jede Stelle, die keine ID setzt. Das ist zuverlässiger als jedes Review.
4. Optional: Templates als Daten (`List<TemplateDefinition>`) statt als UI-Code. Dann sind sie testbar (siehe K2-Test).

**Test:** `expect(ids.toSet().length, ids.length)` für jedes Template nach dem Anwenden.

**Hilfe**
- [Flutter – Key-Klasse und wann man Keys braucht](https://api.flutter.dev/flutter/foundation/Key-class.html)
- [freezed – Default-Werte und `required`](https://pub.dev/packages/freezed#default-values)
- [uuid (Dart)](https://pub.dev/packages/uuid)

---

## 4. 🟠 Hoch

### H1 Wetter-Schema passt nicht zu den Wetter-Daten

*Review2 N2. Status: ❌ offen. Durch K2 im Moment verdeckt, wird sofort sichtbar, wenn K2 behoben ist.*

**Was ist falsch:** `widget_schema_validator.dart:63-79` verlangt:
```dart
'data': { 'required': ['temperature', 'condition'], … }
```
Der Mock (`mock_widget_data_provider.dart:33-43`) liefert aber:
```dart
'data': { 'location': 'Berlin', 'current': { 'temperature': 22, 'condition': 'Sonnig', … }, 'hourly': [...] }
```
→ `temperature` steht unter `data.current`, nicht unter `data` → Validierungsfehler → Kachel „Schema-Fehler“.

**Lösung:** Das Schema an die echte Datenform anpassen:
```dart
'data': {
  'type': 'object',
  'required': ['location', 'current'],
  'properties': {
    'location': {'type': 'string'},
    'current': {
      'type': 'object',
      'required': ['temperature', 'condition'],
      'properties': {
        'temperature': {'type': 'number'},
        'condition':   {'type': 'string'},
        'feelsLike':   {'type': 'number'},
        'humidity':    {'type': 'number'},
        'windSpeed':   {'type': 'number'},
      },
    },
    'hourly': {'type': 'array'},
    'daily':  {'type': 'array'},
  },
},
```

**Weitere Schema-Lücken (selbe Datei):**
- Das Nutrient-Schema (`:81-103`) hat **keine** `required`-Felder und validiert damit praktisch nichts → mindestens `required: ['consumed', 'goal']`.
- Für `mood_tracker`, `heart_rate_tracker`, `body_fat_tracker`, `distance_tracker`, `stress_tracker`, `screen_time_tracker`, `medications_tracker`, `custom_tracker`, `tagesbriefing` greift `default: getBaseSchema()` → nur `schemaVersion` und `data` werden geprüft.
- **Besser strukturell:** Das Schema gehört in die `WidgetDefinition` (`Map<String, dynamic> get dataSchema;`). Dann kann man kein Widget ohne Schema registrieren, und der lange `switch` entfällt.

**Test:** der Schleifen-Test aus K2.

**Hilfe**
- [Understanding JSON Schema](https://json-schema.org/understanding-json-schema/)
- [JSON Schema – `required`](https://json-schema.org/understanding-json-schema/reference/object#required)
- [json_schema (Dart-Paket)](https://pub.dev/packages/json_schema)

---

### H2 Undo: Limit wirkt nicht, zwei Implementierungen

*Review2 N3 + 2.9. Status: ❌ offen.*

**Was ist falsch**

`lib/features/dashboard/ui/views/providers.dart:35-42`:
```dart
if (history.length >= _maxUndoHistory) {
  return [history[0], ...history.sublist(1), state];
}
```
`[history[0], ...history.sublist(1)]` ist einfach wieder die **ganze** Liste. Das Ergebnis ist `history + state`, die Liste wächst also unbegrenzt weiter. Gemeint war `[...history.sublist(1), state]`.

Außerdem gibt es **zwei** Undo-Systeme:
1. `undoHistoryProvider`/`redoHistoryProvider` + `pushUndo(ref, …)` (`providers.dart`). Die UI ruft das vor jeder Aktion von Hand auf, an 6 Stellen (`dashboard_view.dart:222,263,287,297,489`).
2. `_undoStack`/`_redoStack` in `DashboardNotifier` (korrekt auf 50 begrenzt). Läuft über `setAllActiveWidgets()` beim Verlassen des Edit-Modus **zusätzlich** mit.

Weitere Punkte:
- Undo/Redo-Buttons sind nur im Edit-Modus sichtbar (`dashboard_view.dart:91-102`). Widgets lassen sich aber auch außerhalb hinzufügen, und das landet trotzdem im Stack.
- Die Buttons sind nie deaktiviert, auch wenn es nichts rückgängig zu machen gibt.
- Jede Undo-Stufe speichert die **komplette** Widget-Liste. Bei 50 Stufen ist das ok, aber gut zu wissen.

**Lösung (zusammen mit K1)**
1. `undoHistoryProvider`, `redoHistoryProvider`, `pushUndo()`, `_undo()` und `_redo()` in `dashboard_view.dart` löschen.
2. Nur `DashboardNotifier.undo()/redo()` behalten. Jede mutierende Methode ruft intern `_pushUndo()` auf (macht sie schon).
3. `canUndo`/`canRedo` in den State aufnehmen (z. B. in `DashboardsState`), sonst baut die UI bei Änderungen nicht neu:
   ```dart
   IconButton(
     icon: const Icon(Icons.undo),
     onPressed: state.canUndo ? () => notifier.undo() : null,
     tooltip: context.l10n.undo,
   )
   ```
4. Die Undo-Buttons immer anzeigen, nicht nur im Edit-Modus.

**Test:**
```dart
for (var i = 0; i < 60; i++) { n.addWidget(WidgetTypeIds.tasks); }
expect(n.undoDepth, 50);
n.undo();
expect(c.read(activeWidgetsProvider).length, before + 59);
```

**Hilfe:** [Dart – `List.sublist`](https://api.dart.dev/stable/dart-core/List/sublist.html), Muster: [Command/Memento für Undo](https://refactoring.guru/design-patterns/memento)

---

### H3 Widget-Tests prüfen nichts

*Review2 N4. Status: ❌ offen, durch `908e501` nicht verbessert.*

**Was ist falsch**

`test/golden_widget_test.dart:86, 137, 194, 252, 309`:
```dart
expect(find.byType(Container), findsWidgets);
```
`MaterialApp` und `Scaffold` rendern selbst Container. Der Test ist damit **immer** grün, auch wenn `WidgetCard` beim Bauen eine Exception wirft.

Die Begründung in `review2-fixes-applied.md` („WidgetCard returns Container, not itself“) stimmt nicht. `find.byType(WidgetCard)` sucht nach dem *Widget-Typ im Baum*, unabhängig davon, was dessen `build()` zurückgibt. Wenn 0 gefunden werden, wurde `WidgetCard` gar nicht in den Baum eingefügt, weil der Build vorher abgebrochen ist (sehr wahrscheinlich durch K1/K2/H1 oder fehlende Provider-Overrides).

Weitere Punkte:
- Die Datei heißt `golden_widget_test.dart`, enthält aber **kein** `matchesGoldenFile`.
- `pumpApp()` aus `test/test_helpers.dart` wird nur in `widget_states_test.dart` benutzt. In 5 weiteren Dateien sind die Localization-Delegates von Hand kopiert.
- Viele Tests prüfen `find.byType(Column), findsWidgets`, das ist ebenfalls immer wahr.
- Die gemeldeten „93 passing, 4 failing (pre-existing layout issues)“ konnten nicht verifiziert werden. Welche 4 Tests das sind, steht nirgends.

**Lösung**
1. Wieder den richtigen Finder plus **inhaltliche** Asserts:
   ```dart
   expect(find.byType(WidgetCard), findsOneWidget);
   expect(find.text('Berlin'), findsOneWidget);
   expect(find.textContaining('22'), findsWidgets);
   ```
2. Wenn er rot ist: die Ursache lesen statt den Finder aufzuweichen.
   ```dart
   final e = tester.takeException();
   if (e != null) fail('Build-Fehler: $e');
   ```
3. Echte Golden-Tests:
   ```dart
   await expectLater(find.byType(WidgetCard),
       matchesGoldenFile('goldens/weather_medium.png'));
   ```
   Einmalig `flutter test --update-goldens`, die PNGs committen. Achtung: Goldens hängen von Fonts und Plattform ab. In der CI dieselbe Plattform wie lokal verwenden, oder die Goldens nur auf Linux erzeugen.
   Ohne echte Goldens die Datei ehrlich in `widget_render_test.dart` umbenennen.
4. `pumpApp()` überall verwenden, mit `ProviderScope(overrides: …)` als Parameter, und die kopierten Delegates löschen.
5. Die 4 „pre-existing“ Failures namentlich in einem Issue erfassen. Ein Test, der dauerhaft rot ist und ignoriert wird, versteckt neue Fehler.

**Hilfe**
- [Flutter – Widget-Tests: Einführung](https://docs.flutter.dev/cookbook/testing/widget/introduction)
- [Flutter – Finders](https://docs.flutter.dev/cookbook/testing/widget/finders)
- [`matchesGoldenFile`](https://api.flutter.dev/flutter/flutter_test/matchesGoldenFile.html)
- [`WidgetTester.takeException`](https://api.flutter.dev/flutter/flutter_test/WidgetTester/takeException.html)
- [Riverpod – Widget-Tests mit Overrides](https://riverpod.dev/docs/how_to/testing)

---

### H4 Schema-Migration: Beispiel-Migration schreibt in die falschen Daten

*Neu in `4bf785e`. Status: ❌ offen.*

**Was ist falsch**

`lib/features/widgets/framework/widget_schema_migration.dart:117-137`:
```dart
reg.addMigration(MigrationEntry(
  widgetType: 'weather_summary', fromVersion: 1, toVersion: 2,
  migrate: (data) {
    final updated = Map<String, dynamic>.from(data);
    final config = Map<String, dynamic>.from(updated['config'] ?? {});
    if (!config.containsKey('units')) config['units'] = 'metric';
    updated['config'] = config;          // ← landet im Daten-Payload
    updated['schemaVersion'] = 2;
    return updated;
  },
));
```
`migrateData` wird in `widget_providers.dart` mit dem **Antwort-Payload** (`{schemaVersion, data: {…}}`) aufgerufen, nicht mit der `WidgetInstance.config`. Die Migration erzeugt also ein sinnloses `config`-Feld neben `data`. Die echte Widget-Konfiguration (Einheit metrisch/imperial) bleibt unverändert.

Weiterhin aus Review2 2.15:
- `:80` „No migration defined, bump version anyway“: Fehlt eine Migration, wird die Version trotzdem hochgezählt. Die Daten sind dann als v2 markiert, obwohl sie v1-Form haben, und nachfolgender Code verlässt sich auf eine Struktur, die nicht da ist.
- `registerDefaultMigrations()` wird doppelt aufgerufen: `main.dart:16` (globale Instanz, nie benutzt) und `widget_providers.dart:15` (die benutzte Instanz).
- `getPendingMigrations` filtert mit `fromVersion >= currentVersion`. Ein Sprung von v1 auf v3 mit einer Migration 2→3, aber ohne 1→2, wird nicht erkannt.

**Begriffe sauber trennen**

| | Was | Wo gehört eine Migration hin |
|---|---|---|
| **Payload-Schema** | Form der Daten, die das Backend/der Mock liefert | an die API-Grenze (Repository), versioniert über `schemaVersion` |
| **Widget-Config** | Einstellungen der Nutzer (Ort, Einheit, Ziel) | beim **Laden** der Dashboards aus SharedPreferences, versioniert pro `WidgetInstance` |
| **Defaults** | Werte, die fehlen dürfen (`units: metric`) | `WidgetDefinition.defaultConfig`, beim Lesen gemergt: `{...def.defaultConfig, ...instance.config}`. Dafür braucht es keine Migration |

**Lösung**
1. Die Beispiel-Migration und `'weather_summary': 2` entfernen.
2. `units` als Default in `WeatherWidget.defaultConfig`.
3. „bump version anyway“ durch einen Fehler ersetzen:
   ```dart
   throw StateError('Keine Migration für $widgetType v$version → v${version + 1}');
   ```
4. Den Aufruf in `main.dart` entfernen, der Provider reicht.
5. Solange es keine echte v2 eines Payloads gibt, ist **keine** Migration die richtige Migration. Den Mechanismus erst bauen, wenn er gebraucht wird (YAGNI).

**Hilfe:** [Martin Fowler – Evolutionary Database Design](https://martinfowler.com/articles/evodb.html) (dieselben Prinzipien gelten für Client-Daten), [YAGNI](https://martinfowler.com/bliki/Yagni.html)

---

### H5 Hintergrund-Refresh weiterhin wirkungslos

*Review2 2.14. Status: ❌ offen (nur kosmetisch geändert).*

**Was ist falsch**

`dashboard_notifier.dart:136-145`:
```dart
widgetBackgroundRefresh.register(
  instanceId: widget.id,
  onRefresh: () async {
    // In a full implementation, this would invalidate the widgetDataProvider
    debugPrint('Background refresh triggered for ${widget.id}');
  },
);
```
- Das steht in `addActiveWidget`, das die UI nie aufruft (K1). Es wird also nie etwas registriert.
- Selbst wenn: Der Callback lädt nichts neu.
- Default-Widgets und geladene Widgets werden nie registriert, nur neu hinzugefügte.
- Es gibt weiterhin zwei Instanzen: die globale `widgetBackgroundRefresh` (benutzt in `main.dart:44`) und `widgetBackgroundRefreshProvider` (`widget_providers.dart:20`).
- `RefreshInterval` pro Widget wird weiterhin nicht ausgewertet.

**Lösung:** Ohne Callback-Registry, direkt über Riverpod:
```dart
// main.dart – im State des Root-Widgets (ConsumerStatefulWidget)
late final AppLifecycleListener _lifecycle = AppLifecycleListener(
  onResume: () {
    final registry = ref.read(widgetRegistryProvider);
    final cache = ref.read(widgetLocalCacheProvider);
    for (final w in ref.read(activeWidgetsProvider)) {
      final def = registry.get(w.widgetType);
      if (def == null) continue;
      final maxAge = intervalToDuration(def.refreshInterval);
      if (cache.isOlderThan(w.id, maxAge)) {
        ref.invalidate(widgetDataProvider(w.id));
      }
    }
  },
);
```
Dafür im `WidgetLocalCache` pro Instanz den Zeitstempel der letzten Ladung speichern. Danach `widget_background_refresh.dart` bis auf `intervalToDuration` löschen.

**Hilfe**
- [`AppLifecycleListener`](https://api.flutter.dev/flutter/widgets/AppLifecycleListener-class.html)
- [Riverpod – Refresh / invalidate](https://riverpod.dev/docs/how_to/pull_to_refresh)
- Für echten Hintergrund-Refresh bei geschlossener App: [workmanager](https://pub.dev/packages/workmanager) (Android/iOS, nicht Web)

---

### H6 App ↔ Backend weiterhin ohne Verbindung

*Review2 3.1–3.3. Status: ⚠️ teilweise.*

**Erledigt:** ✅ URL ist jetzt `'$baseUrl/widgets/$widgetType/data'` (kein doppeltes `/api` mehr), ✅ `dart:io`/`SocketException` → `http.ClientException`.

**Was ist noch falsch**

| Problem | Ort | Folge |
|---|---|---|
| `ApiWidgetDataRepository` wird **nirgends** benutzt | `widget_providers.dart:26` holt fest `mockDataProviderProvider` | Die App kann nie echte Daten zeigen |
| `widgetDataRepositoryProvider` wurde mit `widget_instance_data_provider.dart` gelöscht statt umgezogen | – | Es gibt keine Stelle, an der man Mock/API umschalten kann |
| Kein Auth-Token | `dashboard_sync_service.dart` `_authHeaders()` (`// TODO`), `ApiWidgetDataRepository` schickt gar keine Header | Jede Anfrage endet mit 401 |
| Widget-IDs | siehe K2 | 400 für `weather`/`parties` |
| `applyTemplate(String, int dashboardId)` | `dashboard_sync_service.dart:90` | Client-Dashboards haben UUID-Strings |
| `Result.success(null)` → `isSuccess == true`, `value == null` | `Result`-Klasse | Fehler werden als Erfolg gemeldet |
| Kein gemeinsamer `http.Client`, `static final _baseUrl` | `dashboard_sync_service.dart:12` | nicht testbar, eine neue Verbindung pro Request |

**Lösung**
1. **Repository-Provider** (`widget_providers.dart`):
   ```dart
   const _useApi = bool.fromEnvironment('USE_API');

   final httpClientProvider = Provider<http.Client>((ref) {
     final c = AuthClient(http.Client(), () => ref.read(authTokenProvider));
     ref.onDispose(c.close);
     return c;
   });

   final widgetDataRepositoryProvider = Provider<WidgetDataRepository>((ref) =>
       _useApi
           ? ApiWidgetDataRepository(client: ref.watch(httpClientProvider), baseUrl: AppConfig.apiBaseUrl)
           : MockWidgetDataRepository());
   ```
   Start mit `flutter run --dart-define=USE_API=true`.
2. **Auth-Header zentral** über einen `http.BaseClient`:
   ```dart
   class AuthClient extends http.BaseClient {
     AuthClient(this._inner, this._token);
     final http.Client _inner;
     final String? Function() _token;
     @override
     Future<http.StreamedResponse> send(http.BaseRequest r) {
       final t = _token();
       if (t != null) r.headers['Authorization'] = 'Bearer $t';
       return _inner.send(r);
     }
   }
   ```
   Token nach dem Login in [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) ablegen (nicht in SharedPreferences).
3. **`Result` als sealed class:**
   ```dart
   sealed class Result<T, E> { const Result(); }
   final class Ok<T, E> extends Result<T, E> { const Ok(this.value); final T value; }
   final class Err<T, E> extends Result<T, E> { const Err(this.error); final E error; }

   switch (result) {
     case Ok(:final value): …
     case Err(:final error): …
   }
   ```
   Der Compiler erzwingt, dass beide Fälle behandelt werden.
4. Testen mit `MockClient` aus `package:http/testing.dart`.

**Hilfe**
- [Flutter – Fetch data from the internet](https://docs.flutter.dev/cookbook/networking/fetch-data)
- [Flutter – Authenticated requests](https://docs.flutter.dev/cookbook/networking/authenticated-requests)
- [`http.BaseClient`](https://pub.dev/documentation/http/latest/http/BaseClient-class.html), [`MockClient`](https://pub.dev/documentation/http/latest/testing/MockClient-class.html)
- [Dart – sealed classes](https://dart.dev/language/class-modifiers#sealed), [Dart – Patterns](https://dart.dev/language/patterns)
- [Dart – Umgebungsvariablen mit `--dart-define`](https://dart.dev/libraries/core/environment-declarations)

---

## 5. 🟡 Mittel – Frontend

### M1 Registry-Cast hebelt die Typsicherheit aus *(Review2 2.10)*
**Ort:** `widget_registry.dart:15`: `_widgets[widget.id] = widget as WidgetDefinition<Object>;`
**Problem:** Der Cast funktioniert nur, weil Dart-Generics kovariant sind. Ruft jemand `def.buildView(context, irgendeinObject)` auf, crasht es zur **Laufzeit** mit einem `TypeError`. Das generische `WidgetDefinition<T>` aus `a414736` ist damit wertlos. Laut Fix-Doku wurde der Cast entfernt, im Code steht er weiterhin (nur mit Kommentar).
**Lösung:** Den Typ in der Definition kapseln, sodass die Registry ihn nicht kennen muss:
```dart
abstract class WidgetDefinition<T> {
  T parseData(Map<String, dynamic> json);
  Widget buildView(BuildContext c, T data, WidgetConfig cfg);

  /// Untypisierter Einstieg für Registry/Dashboard. Der Typ bleibt intern sicher.
  Widget buildFromJson(BuildContext c, Map<String, dynamic> json, WidgetConfig cfg) =>
      buildView(c, parseData(json), cfg);
}
// Registry: Map<String, WidgetDefinition<dynamic>> ohne Cast; Aufrufer nutzen nur buildFromJson.
```
**Hilfe:** [Dart – Generics](https://dart.dev/language/generics), [Dart – Covariance](https://dart.dev/language/type-system#covariant-keyword)

### M2 Konfig-Dialog *(Review2 2.11)*
**Ort:** `dashboard_view.dart:333-340` und `:401-408` bauen ein `WidgetCard`, nur um `card.showConfigForm(...)` aufzurufen. `widget_card.dart:313` setzt einen Pflicht-Validator für **alle** Felder. `widget_card.dart:348` parst jede Zahl mit `double.tryParse`.
**Probleme:** Ein Widget nur zu instanziieren, um eine Methode aufzurufen, ist ein Anti-Pattern (Widgets sind Konfiguration, keine Services). Aus `goal: 150` wird `150.0`, und Widgets, die `config['goal'] as int` lesen, crashen. Optionale Felder lassen sich nicht leer speichern.
**Lösung:** Top-Level-Funktion `Future<void> showWidgetConfigDialog(BuildContext, WidgetRef, WidgetDefinition, WidgetInstance)` in `widgets/ui/config/widget_config_dialog.dart`. Zahlen typgerecht parsen (`field.defaultValue is int ? int.tryParse(v) : double.tryParse(v)`). Ein `required`-Flag pro `ConfigField`. Beim Lesen in den Widgets `(config['goal'] as num?)?.toInt()`.
**Hilfe:** [Flutter – Forms mit Validierung](https://docs.flutter.dev/cookbook/forms/validation), [`showDialog`](https://api.flutter.dev/flutter/material/showDialog.html)

### M3 `onQuickAdd` schreibt fest in den Mock *(Review2 2.13)*
**Ort:** `widget_card.dart:174`: `ref.read(mockDataProviderProvider)`
**Lösung:** Eine Methode `addEntry(type, instanceId, entry)` im `WidgetDataRepository`-Interface. Danach `ref.invalidate(widgetDataProvider(instance.id))`. `WidgetCard` bekommt das als Callback `onQuickAdd` (siehe M4).

### M4 Basis-Komponente hängt am Dashboard-Screen *(Review2 2.12)*
**Ort:** `widgets/ui/base/widget_card.dart:8-12` importiert `dashboard/ui/views/providers.dart` und `widget_providers.dart`. `providers.dart` importiert wiederum `widget_catalog.dart` → alle Widget-Typen.
**Problem:** Die Abhängigkeit zeigt in die falsche Richtung. `features/widgets` kann nicht ohne `features/dashboard` getestet oder wiederverwendet werden, und Änderungen am Dashboard kompilieren alle Widgets neu.
**Lösung:** Regel: `features/widgets` importiert **nie** `features/dashboard`. `WidgetCard` bekommt `onQuickAdd`, `onRemove`, `onConfigure` und `onRefresh` als Callbacks. Die Provider bleiben im Dashboard. Die Regel lässt sich mit einem einfachen Test prüfen (`grep` in der CI) oder mit [`import_lint`](https://pub.dev/packages/import_lint).
**Hilfe:** [Flutter – App-Architektur (offizieller Guide)](https://docs.flutter.dev/app-architecture/guide)

### M5 Toter Code
| Was | Ort | Grund |
|---|---|---|
| Alte i18n-Klasse (447 Zeilen) | `lib/core/i18n/app_localizations.dart` | durch `lib/generated/` ersetzt, nirgends mehr importiert |
| `WidgetSchemaCache` (+ Test) | `framework/widget_schema_cache.dart`, `test/features/widgets/framework/widget_schema_cache_test.dart` | durch `_validatorCache` ersetzt |
| `activeDashboardProvider` | `providers.dart:23` | wird nie gesetzt (K1) |
| `ResponsiveGridConfig.getAspectRatio` | `dashboard_view.dart:37` | unbenutzt, zwei Zweige identisch |
| No-Op-`dispose()` | `providers.dart:51` | ruft nur `super.dispose()` |
| Zwei Registry-Definitionen | `dashboard/ui/views/widget_catalog.dart` **und** `widgets/presentation/pages/widget_catalog_page.dart` | registrieren Nutrient-Widgets mit unterschiedlichen Parametern → eine `widgetRegistryProvider`-Definition in `widgets/framework/` |
| `argon2-cffi` | `backend/requirements.txt` | nirgends importiert |

**Tipp:** `dart run dart_code_linter:metrics check-unused-files lib` bzw. der Analyzer-Hinweis `unused_element` hilft beim Finden. Hilfe: [dart_code_linter](https://pub.dev/packages/dart_code_linter)

### M6 Relative Imports, die über `lib/` hinausreichen
**Ort:** `main.dart:8`, `dashboard_view.dart:10`, alle `ui/types/*/…_widget.dart`:
```dart
import '../../../../../../generated/app_localizations_extension.dart';
```
**Problem:** Von `lib/main.dart` aus führen sechs `..` weit aus dem Projekt hinaus. Das kompiliert nur, weil Dart überzählige `..` am Paket-Root abschneidet. Es ist unleserlich, zerbricht beim Verschieben einer Datei, und in einer Datei stehen gleichzeitig `../../../../generated/` und `../../../../../../generated/`.
**Lösung:** Überall `import 'package:widgetly/generated/app_localizations.dart';`. Den Lint [`always_use_package_imports`](https://dart.dev/tools/linter-rules/always_use_package_imports) in `analysis_options.yaml` aktivieren. `dart fix --apply` stellt dann automatisch um.

### M7 Doppelter Import in `main.dart`
**Ort:** `main.dart:1` (`material_ui … as flutter`) und `:5` (`material_ui` ohne Prefix). → Den Prefix-Import entfernen, `flutter.X` durch `X` ersetzen. Hilfe: [Dart – Library prefixes](https://dart.dev/language/libraries#specifying-a-library-prefix)

### M8 `dashboard_view.dart` noch 520 Zeilen
Enthält noch Undo-Logik, das Katalog-Bottom-Sheet und die Daten-/State-Auswahl in `_buildWidgetCard`. **Lösung:** `_showWidgetCatalog` → `widget_catalog_sheet.dart`. `_buildWidgetCard` → eigenes `ConsumerWidget DashboardTile(instanceId)`. Dann watcht jede Kachel nur ihren eigenen Provider, und ein Datenwechsel in einer Kachel baut nicht das ganze Dashboard neu. Undo entfällt mit H2.
**Hilfe:** [Flutter – Performance: Rebuilds klein halten](https://docs.flutter.dev/perf/best-practices#control-build-cost)

### M9 Riverpod-Mix
`StateNotifierProvider` und `StateProvider` sind in Riverpod 2 „legacy“ und in Riverpod 3 in ein separates `legacy`-Import ausgelagert. **Lösung:** Nach K1 nur noch `Notifier`/`AsyncNotifier`. `isEditingProvider`/`isSyncingProvider` als kleine `Notifier<bool>`. Danach auf `flutter_riverpod ^3` aktualisieren.
**Hilfe:** [Riverpod – From StateNotifier](https://riverpod.dev/docs/migration/from_state_notifier), [Riverpod – What's new in 3.0](https://riverpod.dev/docs/whats_new), [3.0-Migration](https://riverpod.dev/docs/3.0_migration)

### M10 Theming und UI *(Review2 5.5)*
| Problem | Ort | Lösung |
|---|---|---|
| `Colors.white`, `Colors.grey.shade200` im Platzhalter → weiße Karte im Dark Mode | `dashboard_view.dart:445-453` | `scheme.surfaceContainer`, `scheme.outlineVariant`, `scheme.onSurfaceVariant` |
| `Colors.orange`/`red`/`grey` für Status | `widget_card.dart:130,132,160,204,220,382,395`, Delete-Button `dashboard_view.dart:294` | `scheme.error`, `scheme.tertiary` (stale), `scheme.onSurfaceVariant` |
| statische `AppTheme.titleSmall` usw. | überall | `Theme.of(context).textTheme.titleSmall`, sonst werden Dark Mode und Textskalierung ignoriert |
| `SingleChildScrollView` + `StaggeredGrid.count` baut **alle** Kacheln, auch unsichtbare | `dashboard_view.dart:157` | `MasonryGridView.count` (mit Builder) oder `SliverMasonryGrid` |
| Verschachtelter `RefreshIndicator` (Dashboard + jede Karte) | `widget_card.dart:188` | den inneren entfernen, der Refresh-Button in der Karte reicht |
| Drag-Handle `IconButton(onPressed: null)` sieht klickbar aus, tut nichts | `dashboard_view.dart:249-255` | `ReorderableDragStartListener(index: i, child: Icon(Icons.drag_handle))` |
| Keine Tooltips bei Kopieren/Löschen/Größe | `dashboard_view.dart:256-302` | `tooltip: context.l10n.duplicate` usw. (Screenreader!) |

**Hilfe:** [Material 3 `ColorScheme`](https://api.flutter.dev/flutter/material/ColorScheme-class.html), [Flutter – Themes](https://docs.flutter.dev/cookbook/design/themes), [`ReorderableDragStartListener`](https://api.flutter.dev/flutter/widgets/ReorderableDragStartListener-class.html), [flutter_staggered_grid_view](https://pub.dev/packages/flutter_staggered_grid_view), [Flutter – Accessibility](https://docs.flutter.dev/ui/accessibility-and-internationalization/accessibility)

### M11 Fehlerbehandlung und Async *(Review2 5.6)*
- **Unawaitete Saves:** `_saveDashboards(ds)` und `_saveWidgets()` ohne `await` an über 15 Stellen. Zwei schnelle Änderungen können **in umgekehrter Reihenfolge** gespeichert werden, und dann ist der ältere Stand persistiert. **Lösung:** Saves serialisieren:
  ```dart
  Future<void> _pending = Future.value();
  void _save(List<Dashboard> ds) {
    _pending = _pending.then((_) => _write(ds)).catchError((e, st) {
      appLogger.e('Speichern fehlgeschlagen', error: e, stackTrace: st);
    });
  }
  ```
- `catch (e) { debugPrint(...) }` ohne Stacktrace und ohne Nutzerfeedback → `catch (e, st)` und `appLogger.e(...)`, bei Speicherfehlern eine SnackBar.
- `use_build_context_synchronously`: nach jedem `await` in einem Callback `if (!context.mounted) return;`.
- `try { firstWhere } catch (_) { return null; }` (`dashboard_notifier.dart` `activeDashboard`) → `firstWhereOrNull`.

**Hilfe:** Lints [`discarded_futures`](https://dart.dev/tools/linter-rules/discarded_futures), [`unawaited_futures`](https://dart.dev/tools/linter-rules/unawaited_futures), [`use_build_context_synchronously`](https://dart.dev/tools/linter-rules/use_build_context_synchronously), [Dart – Async/Await](https://dart.dev/libraries/async/async-await), [logger](https://pub.dev/packages/logger)

---

## 6. 🟡 Mittel – Backend

### M12 Route `/jobs/stats` ist nicht erreichbar
**Ort:** `backend/app/api/widgets.py:256` (`/jobs/{job_id}`) steht **vor** `:272` (`/jobs/stats`).
**Problem:** FastAPI prüft Routen in Reihenfolge. `GET /api/widgets/jobs/stats` matcht zuerst `/jobs/{job_id}` mit `job_id="stats"` → „Job not found“.
**Lösung:** `/jobs/stats` über `/jobs/{job_id}` verschieben. **Test:** `assert client.get("/api/widgets/jobs/stats").status_code != 404`.
**Hilfe:** [FastAPI – Path parameters: Order matters](https://fastapi.tiangolo.com/tutorial/path-params/#order-matters)

### M13 Doppelter Pfad `/api/notifications/notifications`
**Ort:** `main.py:62` (Prefix `/api/notifications`) + `notifications.py:106` (`@router.get("/notifications")`).
**Lösung:** `@router.get("")`. Die anderen Routen entsprechend (`/{notification_id}/read`, `/read-all`), und die App-Seite anpassen.
**Hilfe:** [FastAPI – Bigger Applications (APIRouter, prefix)](https://fastapi.tiangolo.com/tutorial/bigger-applications/)

### M14 Swagger-„Authorize“ funktioniert nicht
**Ort:** `tokenUrl="/api/auth/login"` ✅ korrigiert, aber `auth.py:79` erwartet JSON (`LoginRequest`). Swagger schickt beim „Authorize“-Button **Form-Daten** (`username`, `password`) → 422.
**Lösung:** Einen zusätzlichen Endpunkt nur für OAuth2-kompatible Clients:
```python
from fastapi.security import OAuth2PasswordRequestForm

@router.post("/token", response_model=TokenResponse)
def token(form: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    user = authenticate(db, form.username, form.password)
    …
```
und `tokenUrl="/api/auth/token"`.
**Hilfe:** [FastAPI – Simple OAuth2 with Password and Bearer](https://fastapi.tiangolo.com/tutorial/security/simple-oauth2/)

### M15 JWT-Fehlerdetails gehen an den Client
**Ort:** `auth.py:37`: `detail=f"Invalid token: {str(e)}"`. Das verrät Angreifern, *warum* ein Token abgelehnt wurde („Signature verification failed“ vs. „expired“).
**Lösung:** `detail="Invalid token"`, die Details serverseitig loggen. Zusätzlich `headers={"WWW-Authenticate": "Bearer"}`, wie es der Standard vorsieht.
**Hilfe:** [OWASP – Error Handling Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Error_Handling_Cheat_Sheet.html), [FastAPI – OAuth2 with JWT](https://fastapi.tiangolo.com/tutorial/security/oauth2-jwt/)

### M16 Kein eigenes Rate-Limit auf Login/Registrierung
**Ort:** Global gilt `100/minute` (`main.py:20`). Das sind 100 Passwortversuche pro Minute und IP.
**Lösung:**
```python
from fastapi import Request
from app.main import limiter   # besser: limiter in eigenes Modul, um Zirkelimport zu vermeiden

@router.post("/login")
@limiter.limit("5/minute")
def login(request: Request, body: LoginRequest, db: Session = Depends(get_db)): …
```
SlowAPI braucht den Parameter `request: Request` in der Signatur.
**Hilfe:** [SlowAPI – Dokumentation](https://slowapi.readthedocs.io/en/latest/), [OWASP – Authentication Cheat Sheet (Brute Force)](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html)

### M17 Weitere Backend-Punkte *(Review2 4.5)*
| Problem | Ort | Lösung | Hilfe |
|---|---|---|---|
| `email: str` statt `EmailStr`, keine Passwort-Policy | `auth.py:49-56` | `EmailStr` (`pip install "pydantic[email]"`), `password: str = Field(min_length=10)` | [Pydantic – EmailStr](https://docs.pydantic.dev/latest/api/networks/#pydantic.networks.EmailStr), [OWASP Password Storage](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html) |
| `async def` mit **synchroner** SQLAlchemy-Session blockiert den Event-Loop | alle Router | Endpunkte mit DB-Zugriff als normales `def` (FastAPI führt sie im Threadpool aus) oder `AsyncSession` | [FastAPI – Concurrency and async/await](https://fastapi.tiangolo.com/async/) |
| `create_all` im Lifespan statt Migrationen | `main.py:25` | `alembic init alembic`, `alembic revision --autogenerate -m init`, `alembic upgrade head`, `create_all` entfernen | [Alembic – Tutorial](https://alembic.sqlalchemy.org/en/latest/tutorial.html), [Autogenerate](https://alembic.sqlalchemy.org/en/latest/autogenerate.html) |
| CORS erlaubt nur `localhost:8092` (der API-Port selbst) | `main.py:52` | `allow_origins` aus Env-Var `CORS_ORIGINS`, Flutter-Web lokal mit festem Port: `flutter run -d chrome --web-port 5173` | [FastAPI – CORS](https://fastapi.tiangolo.com/tutorial/cors/) |
| Encryption-Key als Datei in `~/.widgetly/` | `security.py` | Key aus Env-Var `ENCRYPTION_KEY`, in Production ohne Key hart abbrechen (wie `SECRET_KEY`) | [cryptography – Fernet](https://cryptography.io/en/latest/fernet/) |
| `sanitize_text` als „Prompt-Injection-Schutz“ entfernt nur `[...]` | `security.py` | ehrlich umbenennen. Echter Schutz: Nutzereingaben als eigene `user`-Message, nie in den System-Prompt; KI-Ausgaben gegen das Widget-Schema validieren | [OWASP LLM01 – Prompt Injection](https://genai.owasp.org/llmrisk/llm01-prompt-injection/) |
| `FCM_API_KEY` = Legacy-FCM-API, von Google abgeschaltet | `config.py:26` | FCM HTTP v1 mit Service-Account | [Firebase – HTTP v1 API](https://firebase.google.com/docs/cloud-messaging/send/v1-api), [Auth mit Service-Account](https://firebase.google.com/docs/cloud-messaging/auth-server) |
| Widget-Allowlist doppelt, Längencheck tot | `widgets.py:39,57,237` | eine `Enum` als Pfadparameter, dann validiert FastAPI automatisch | [FastAPI – Predefined values (Enum)](https://fastapi.tiangolo.com/tutorial/path-params/#predefined-values) |

### M18 `openapi.json` ist keine Single Source of Truth
**Ort:** `backend/openapi.json` (699 Zeilen, von Hand geschrieben in `b34b069`)
**Probleme:**
- Nichts wird daraus generiert, und nichts prüft, ob es zum Code passt. Es veraltet beim nächsten Commit.
- Pfade ohne `/api`-Prefix (`/auth/login` statt `/api/auth/login`).
- Es enthält die Bugs mit: `/notifications/notifications` (M13), `/widgets/jobs/{job_id}` vor `/widgets/jobs/stats` (M12).
- FastAPI erzeugt das Schema ohnehin selbst unter `/openapi.json`.

**Lösung:**
1. Die Datei löschen bzw. aus dem Code erzeugen:
   ```bash
   cd backend && python -c "import json; from app.main import app; print(json.dumps(app.openapi(), indent=2))" > openapi.json
   ```
2. In der CI denselben Befehl ausführen und dann `git diff --exit-code backend/openapi.json`. Dann schlägt die CI fehl, wenn jemand die API ändert, ohne die Datei neu zu erzeugen.
3. Optional den Dart-Client daraus generieren (inkl. Widget-ID-`enum`). Damit wäre K2 unmöglich geworden.

**Hilfe:** [FastAPI – Extending OpenAPI](https://fastapi.tiangolo.com/how-to/extending-openapi/), [OpenAPI Generator – dart-dio](https://openapi-generator.tech/docs/generators/dart-dio/), [swagger_parser (Dart)](https://pub.dev/packages/swagger_parser)

---

## 7. 🟡 Mittel – Repo & CI

### M19 `.gitignore` unvollständig
`.idea/`, `*.iml` und `*.db` stehen **nicht** in `.gitignore`. Sie wurden in `9130c3e` gelöscht, kommen aber beim nächsten `git add .` zurück. **Lösung:**
```gitignore
# IDE
.idea/
*.iml
# Lokale Datenbanken
*.db
*.sqlite3
# Python
__pycache__/
.venv/
```
**Hilfe:** [GitHub – gitignore-Vorlagen (Flutter, Python)](https://github.com/github/gitignore)

### M20 `widgetly.db` mit Passwort-Hash in der Git-History
Aus dem Arbeitsbaum entfernt ✅. Die Datei steckt aber weiterhin in den Commits `aae449a` und `655a13f`, inklusive bcrypt-Hash des Test-Users `notif_test@example.com`. Jeder, der das Repo klont, hat sie.
**Lösung:**
```bash
pip install git-filter-repo
git filter-repo --path backend/widgetly.db --invert-paths
git push --force --all && git push --force --tags
```
Danach alte lokale Klone neu klonen. Das Passwort des Test-Users nirgends sonst verwenden. Ist das Repo öffentlich, zusätzlich GitHub bitten, gecachte Ansichten zu entfernen (siehe Link).
**Hilfe:** [GitHub – Removing sensitive data from a repository](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository), [git-filter-repo](https://github.com/newren/git-filter-repo)

### M21 CI `flutter analyze --fatal-infos` ist dauerhaft rot
`ci.yml:19`. Laut `review2-verification.md` gibt es noch 139 Analyzer-Issues. Mit `--fatal-infos` macht jede Info die CI rot. Weil `build_web` per `needs` auf `analyze` wartet, läuft der Web-Build **nie**. Eine CI, die immer rot ist, wird ignoriert und findet dann auch echte Fehler nicht mehr.
**Lösung:** Erst `flutter analyze --no-fatal-infos` (Warnings und Errors bleiben fatal), die Infos schrittweise abbauen (`dart fix --apply`), dann wieder `--fatal-infos`.
**Hilfe:** [Dart – `dart analyze`](https://dart.dev/tools/dart-analyze), [Dart – `dart fix`](https://dart.dev/tools/dart-fix), [Customizing static analysis](https://dart.dev/tools/analysis)

### M22 `build_runner` in CI ohne Diff-Prüfung
`ci.yml:18` erzeugt die Dateien neu, prüft aber nicht, ob die eingecheckten aktuell waren. **Lösung:** direkt danach `git diff --exit-code -- '*.freezed.dart' '*.g.dart'`. Gleiches Prinzip wie bei M18.
**Hilfe:** [build_runner](https://pub.dev/packages/build_runner)

### M23 Versionsangaben in `pubspec.yaml`
- `freezed_annotation: any`, `cupertino_ui: any` (`pubspec.yaml:81-82`): `any` erlaubt jede Version, auch inkompatible Major-Versionen. → `flutter pub add freezed_annotation cupertino_ui` setzt automatisch eine `^x.y.z`-Angabe.
- `analyzer: ^14.0.0` als Dev-Dependency (`:91`): wird nicht direkt gebraucht und kollidiert leicht mit `build_runner`/`freezed` → entfernen.

**Hilfe:** [Dart – Version constraints](https://dart.dev/tools/pub/dependencies#version-constraints), [`flutter pub add`](https://dart.dev/tools/pub/cmd/pub-add)

---

## 8. 🔵 Niedrig

| Problem | Ort | Lösung | Hilfe |
|---|---|---|---|
| **35** hartcodierte Texte trotz ARB | u. a. `dashboard_view.dart:67,72,272-280,455`, `template_sheet.dart:29…`, `sync_options_sheet.dart:105`, `'Mein Dashboard'` in `dashboard_notifier.dart` | in `app_de.arb`/`app_en.arb` aufnehmen, Platzhalter für `$e` (`"downloadFailed": "Download fehlgeschlagen: {error}"`) | [Flutter – Internationalization](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization) |
| `lib/l10n/untranslated.txt` ist `{}`, gut, aber nur weil fehlende Texte gar nicht erst in den ARBs stehen | – | Lint gegen String-Literale in `Text()` aktivieren, z. B. per Custom-Lint | [custom_lint](https://pub.dev/packages/custom_lint) |
| Clone-URL im README falsch | `README.md:27` (`zumazui123-creator/widgetly.git`) | `https://github.com/pardonmycode/dummy.git` | – |
| Commits von zwei Identitäten (`zumazui123-creator`, `pardonmycode`) | Git-Log | wenn dieselbe Person: `git config --global user.name/user.email` vereinheitlichen, optional `.mailmap` | [git – mailmap](https://git-scm.com/docs/gitmailmap) |
| `stash@{0}` enthält die verworfene Review2-Aktualisierung | `git stash list` | durch dieses Dokument überholt → `git stash drop stash@{0}` | – |
| Hermes-Hook deckt nur Flutter ab und greift nur, wenn Flutter installiert ist | `.hermes/hooks/flutter-test-gate.sh` | zweiten Hook bzw. `make test` (Flutter + pytest) | [Hermes – Event Hooks](https://hermes-agent.nousresearch.com/docs/user-guide/features/hooks) |

---

## 9. ✅ Erledigt und verifiziert

### Seit Review2
| Punkt | Commit | Geprüft durch |
|---|---|---|
| **K3** `cryptography` in den Requirements | `813f156` | `pytest` in frischem venv |
| **K4** Test-DB über `conftest.py`, keine `widgetly.db` mehr im Repo | `813f156` | `pytest`: 66 passed |
| ARB-Lokalisierung mit `flutter gen-l10n` (`l10n.yaml`, `app_de.arb`/`app_en.arb`), dadurch `shouldReload` obsolet | `b34b069` | Code |
| `python-jose` → `PyJWT`, `passlib` → `bcrypt` | `b34b069` | Code + `pytest` (`test_auth.py`) |
| Backend-Abhängigkeiten aktualisiert, `pytest` in CI | `b34b069` | `ci.yml` |
| `tokenUrl` auf `/api/auth/login` | `b34b069` | Code (siehe aber M14) |
| Review-/TODO-Dateien nach `docs/`, `pubspec.yaml`-Beschreibung | `b34b069` | Dateibaum |
| Doppeltes `/api/api` in `ApiWidgetDataRepository` behoben | `4bf785e` | Code |
| `dart:io`/`SocketException` → `http.ClientException` | `4bf785e` | Code |
| `widget_data_provider.dart` und `widget_instance_data_provider.dart` gelöscht. Damit erledigt: drei `widgetDataProvider`, `_errorStates` per Typ, `clearCache` ignoriert `instanceId`, `hashCode`-Cache-Key, `ready` bei Validierungsfehler | `4bf785e` | Code |
| `build_runner` in CI | `4bf785e` | `ci.yml` (siehe aber M22) |
| `mounted`-Checks in `DashboardWidgetsNotifier._loadWidgets` | `908e501` | Code |
| Hermes-Hook `pre_verify` → `flutter test` | `35bd3ae` | Smoke-Test mit Beispiel-Eingaben |

### Aus Review2 bereits vorher erledigt (weiterhin gültig)
Hängender `Future.delayed`-Test · Localization-Delegates in Tests · UUID im Katalog · `copyWith` statt `clone` · Validator-Cache · OAuth-Mock hinter `DEV_OAUTH` · SlowAPI-Middleware · `SECRET_KEY` Pflicht in Production · 12 tote Widget-Dateien · `pubspec.lock` versioniert · `.idea`/`.iml`/`.db` aus dem Arbeitsbaum · `dart fix --apply`

---

## 10. Fahrplan

Reihenfolge nach Wirkung pro Aufwand. **Jeder Schritt: erst ein Test, der rot ist, dann der Fix, dann lokal `flutter test` + `pytest` grün, dann ein eigener Commit.**

| # | Schritt | Punkte | Aufwand |
|---|---|---|---|
| ~~1~~ | ~~Backend lauffähig, Backend-CI grün~~ | ~~K3, K4~~ | ✅ erledigt |
| 2 | Tracker-Leck schließen (Filter + UUID + Test) | K5 | ~20 min |
| 3 | **Flutter lokal installieren**, damit Schritt 4 ff. überhaupt prüfbar sind (`mise use -g flutter` o. ä.) | – | ~15 min |
| 4 | Wetter-ID zurück, Mapping im API-Repository, Migration raus, Schema korrigieren, **Konsistenztest für alle Widgets** | K2, H1, H4 | ~1–2 h |
| 5 | Template-/Import-IDs, `id` required | K6 | ~30 min |
| 6 | **Ein State-Modell**, inkl. Undo und Refresh | K1, H2, H5 | ~0,5–1 Tag |
| 7 | Widget-Tests aussagekräftig, `pumpApp` überall, die 4 Failures benennen | H3 | ~2–3 h |
| 8 | CI grün: `--no-fatal-infos`, `build_runner`-Diff, `.gitignore` | M19, M21, M22 | ~30 min |
| 9 | Repository + Auth-Header, `Result` sealed | H6 | ~0,5 Tag |
| 10 | Backend-Hygiene: Routen, Swagger-Login, Rate-Limit Login, Fehlertexte, OpenAPI generieren | M12–M18 | ~0,5 Tag |
| 11 | Aufräumen und Qualität | M1–M11, M20, M23, Abschnitt 8 | nach Bedarf |

---

## 11. Linksammlung

**Flutter & Dart**
- [Flutter – App-Architektur-Guide](https://docs.flutter.dev/app-architecture/guide)
- [Flutter – Testing-Übersicht](https://docs.flutter.dev/testing/overview)
- [Flutter – Widget-Tests](https://docs.flutter.dev/cookbook/testing/widget/introduction)
- [Flutter – Internationalization](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization)
- [Flutter – Networking: Fetch data](https://docs.flutter.dev/cookbook/networking/fetch-data)
- [Flutter – Performance Best Practices](https://docs.flutter.dev/perf/best-practices)
- [Dart – Linter-Regeln (Übersicht)](https://dart.dev/tools/linter-rules)
- [Dart – Class modifiers (sealed)](https://dart.dev/language/class-modifiers)
- [Dart – Patterns](https://dart.dev/language/patterns)

**Riverpod**
- [Riverpod – Dokumentation](https://riverpod.dev/docs/introduction/getting_started)
- [Riverpod – Providers und Notifier](https://riverpod.dev/docs/concepts2/providers)
- [Riverpod – Refs (watch/read/listen, Provider kombinieren)](https://riverpod.dev/docs/concepts2/refs)
- [Riverpod – Testing](https://riverpod.dev/docs/how_to/testing)
- [Riverpod – Migration from StateNotifier](https://riverpod.dev/docs/migration/from_state_notifier)

**FastAPI, SQLAlchemy, Python**
- [FastAPI – Tutorial](https://fastapi.tiangolo.com/tutorial/)
- [FastAPI – Testing](https://fastapi.tiangolo.com/tutorial/testing/)
- [FastAPI – Security / OAuth2 + JWT](https://fastapi.tiangolo.com/tutorial/security/oauth2-jwt/)
- [FastAPI – SQL Databases](https://fastapi.tiangolo.com/tutorial/sql-databases/)
- [SQLAlchemy 2.0 – Unified Tutorial](https://docs.sqlalchemy.org/en/20/tutorial/index.html)
- [Alembic – Tutorial](https://alembic.sqlalchemy.org/en/latest/tutorial.html)
- [pytest – Fixtures](https://docs.pytest.org/en/stable/how-to/fixtures.html)

**Sicherheit**
- [OWASP API Security Top 10 (2023)](https://owasp.org/API-Security/editions/2023/en/0x11-t10/)
- [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/)
- [OWASP Top 10 for LLM Applications](https://genai.owasp.org/llm-top-10/)
- [DSGVO Art. 9 – Gesundheitsdaten](https://dsgvo-gesetz.de/art-9-dsgvo/)

**Git & CI**
- [GitHub – Removing sensitive data](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository)
- [subosito/flutter-action](https://github.com/subosito/flutter-action)
- [Conventional Commits](https://www.conventionalcommits.org/de/v1.0.0/)
