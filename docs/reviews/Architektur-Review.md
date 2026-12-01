# Architektur-Review – Widgetly

**Datum:** 2026-11-30
**Geprüfter Stand:** `bd1d963`, Branch `main`
**Fokus:** Nicht „Ist das ein Bug?", sondern: **Ist der Code so aufgebaut, dass er sich leicht ändern, testen und erweitern lässt?**
**Ergänzt:** [Review5.md](Review5.md). Dort stehen Bugs und CI-Probleme, hier geht es um Struktur.


> **Stand 2026-12-01:** Die Stufen 0–5 aus [Abschnitt 4](#4-umbau-in-sicheren-schritten) sind umgesetzt, die Stufen 6–11 noch offen. Die Befunde unten beschreiben den Stand **vor** dem Umbau. Die aktuelle Struktur steht in [CONVENTIONS.md](../CONVENTIONS.md#architecture).
>
> Abweichungen vom Plan:
> - Die Katalog-Seite liegt in `features/dashboard/ui/`, weil sie Widgets zum Dashboard hinzufügt.
> - Der Widget-Cache liegt in `core/storage/`, weil er beim Abmelden geleert wird und `core` keine Features kennen darf.
> - Ein neues Widget braucht in der App drei Stellen statt zwei: ID, Widget-Ordner und Registry. Für echte Daten kommt das Backend dazu, für Tracker mit eigenen Einträgen auch `_trackerTypes`.

---

## Inhalt

0. [Fazit und Bewertung](#0-fazit-und-bewertung)
1. [Das Zielbild in einem Diagramm](#1-das-zielbild-in-einem-diagramm)
2. [Befunde A1–A12](#2-befunde-a1a12)
3. [Zielstruktur der Ordner](#3-zielstruktur-der-ordner)
4. [Umbau in sicheren Schritten](#4-umbau-in-sicheren-schritten)
5. [Architektur-Regeln automatisch prüfen](#5-architektur-regeln-automatisch-prüfen)
6. [Linksammlung](#6-linksammlung)

---

## 0. Fazit und Bewertung

Widgetly hat eine **gute Grundidee**: Widgets als Plugins (`WidgetDefinition`) hinter einer Registry, Daten über ein austauschbares `WidgetDataRepository`, State in Riverpod, Modelle mit `freezed`. Diese Idee ist aber nur zur Hälfte umgesetzt. Mehrere Reviews hintereinander haben Fixes auf eine unklare Struktur gesetzt. Deshalb entstehen Fehler wie K1 (zwei State-Modelle), K2 (ID-Umbenennung) oder R2 (Paginierung) immer wieder neu: Die Architektur macht es leicht, etwas an einer Stelle zu ändern und drei andere zu vergessen.

| Bereich | Note | Kurzbegründung |
|---|---|---|
| Plugin-Idee (WidgetDefinition + Registry) | 🟢 gut | Richtige Abstraktion, Basis zum Weiterbauen |
| Schichtentrennung (UI / Logik / Daten) | 🔴 schwach | Provider im UI-Ordner, HTTP im „domain"-Ordner, Notifier spricht direkt mit SharedPreferences (A2) |
| Ordnerstruktur | 🟠 uneinheitlich | Drei Benennungsschemata parallel (A1) |
| Erweiterbarkeit (neues Widget) | 🔴 schwach | Ein neues Widget berührt **7 Stellen** in Frontend und Backend (A5) |
| Typsicherheit | 🟠 Fassade | Generics vorhanden, 17 von 20 Widgets nutzen `Map<String, dynamic>` (A4, A7) |
| Single Source of Truth | 🔴 schwach | Zwei Registries mit schon abweichendem Inhalt, zwei Configs, global + Provider (A3, A8) |
| Fehlermodell | 🟠 halb | `Result` existiert, Repositories werfen trotzdem `Exception('…')` (A10) |
| Toter Code | 🟠 ~1 000 Zeilen | alte i18n, Logger, Validator, ungenutzte Modelle (A9) |
| Backend-Schichten | 🟠 flach | Routen enthalten DB-Zugriff und Fachlogik direkt (A11) |
| Vertrag App ↔ Backend | 🔴 fehlt | IDs, Größen, Antwortformate von Hand doppelt gepflegt (A12) |

**Die drei wichtigsten Hebel:**
1. **Ein Widget = ein Modul** (A5): alles, was ein Widget ausmacht, an einer Stelle, eine Registry.
2. **Klare Schichten** (A2): UI → Notifier → Repository → Datenquelle, Abhängigkeiten nur nach unten.
3. **Ein Vertrag mit dem Backend** (A12): IDs und Typen aus `openapi.json` generieren statt abschreiben.

---

## 1. Das Zielbild in einem Diagramm

Angelehnt an den offiziellen [Flutter App Architecture Guide](https://docs.flutter.dev/app-architecture/guide), der genau diese Schichten empfiehlt:

```text
┌──────────────────────────── UI-Schicht ───────────────────────────┐
│  Views (Widgets)            liest State, ruft Methoden auf          │
│     │  ref.watch / ref.read                                          │
│     ▼                                                                │
│  ViewModels = Riverpod Notifier   (DashboardNotifier, AuthNotifier)   │
└─────┬──────────────────────────────────────────────────────────────┘
      │ kennt nur Interfaces
┌─────▼──────────────────── Daten-Schicht ───────────────────────────┐
│  Repositories (Interfaces + Implementierungen)                       │
│    DashboardRepository   WidgetDataRepository   AuthRepository        │
│     │                         │                      │                │
│  Services / Datenquellen                                              │
│    LocalStore(SharedPrefs)  ApiClient(http+Token)  SecureStorage      │
└──────────────────────────────────────────────────────────────────────┘

Regel: Pfeile zeigen nur nach unten. Eine View kennt kein http, kein
SharedPreferences, kein JSON. Ein Repository kennt kein BuildContext.
```

Widgets (Wetter, Tracker, …) sind **Plugins**, die quer dazu liegen:

```text
features/widgets/types/weather/
  weather_widget.dart      ← WidgetDefinition<WeatherData>  (UI)
  weather_data.dart        ← freezed-Modell                 (Daten)
  weather_sample.dart      ← Mock-Daten für Dev + Tests
                ▲
                │ einmal registriert in
features/widgets/registry.dart   ← die EINE Liste aller Widgets
```

---

## 2. Befunde A1–A12

Jeder Befund hat dieselbe Gliederung: **Ist** (mit Beleg), **Warum das ein Problem ist** (mit Prinzip), **Ziel** (mit Code) und **Hilfe**.

---

### A1: Drei Ordnerschemata nebeneinander

**Ist:**

```text
features/dashboard/domain/                 ← "domain"
features/dashboard/ui/views/               ← "ui/views"  (11 Dateien, inkl. Provider!)
features/settings/presentation/pages/      ← "presentation/pages"
features/widgets/presentation/pages/       ← "presentation/pages"
features/widgets/ui/types/weather/         ← UI eines Widgets
features/widgets/weather/data/             ← Modell desselben Widgets, ganz woanders
features/widgets/framework/                ← "framework"
features/auth/ui/                          ← "ui" ohne Unterordner
```

**Warum das ein Problem ist:** Wer eine Datei sucht oder anlegt, muss raten. Zusammengehöriges liegt getrennt: Das Wetter-Widget steckt in `ui/types/weather/`, sein Modell in `weather/data/`. Neue Dateien landen dadurch zufällig irgendwo, so ist `providers.dart` mit Repository-Verdrahtung in `ui/views/` gelandet. Die Struktur sagt nichts über die Architektur aus.

**Ziel:** *ein* Schema, feature-first, innen nach Schicht (vollständiger Baum in [Abschnitt 3](#3-zielstruktur-der-ordner)):

```text
features/<feature>/
  data/          Repositories, Datenquellen, DTOs
  application/   Notifier (ViewModels)              ← optional, sonst in ui/
  ui/            Screens und Widgets
```

**Hilfe:** [Flutter – Architecture case study (Ordnerstruktur)](https://docs.flutter.dev/app-architecture/case-study), [Andrea Bizzotto – Flutter Project Structure: Feature-first or Layer-first?](https://codewithandrea.com/articles/flutter-project-structure/)

---

### A2: Schichten vermischt

**Ist, drei konkrete Stellen:**

1. **`dashboard/ui/views/providers.dart`** (221 Zeilen, im UI-Ordner) enthält:
   - die Repository-Auswahl Mock/API (`widgetDataRepositoryProvider`),
   - den `DashboardWidgetsNotifier` mit **direktem** `SharedPreferences`- und `jsonEncode`-Zugriff,
   - Undo/Redo, Default-Widgets und einen toten `activeDashboardProvider`.
2. **`dashboard/domain/dashboard_sync_service.dart`** importiert `package:http` und `AppConfig`. „Domain" sollte fachliche Regeln enthalten, kein HTTP.
3. **`widgets/presentation/pages/widget_catalog_page.dart`** importiert `dashboard/ui/views/providers.dart`. Eine Seite des Widgets-Features hängt am Inneren des Dashboard-Features.

**Warum das ein Problem ist:**
- **Testbarkeit:** Um Undo zu testen, muss man `SharedPreferences` mocken, weil Logik und Speicher in derselben Klasse stecken. Genau dort entstanden die Rennbedingungen (P3 in Review4/5).
- **Austauschbarkeit:** Will man Dashboards später im Backend speichern (`/api/dashboard/sync` existiert ja), muss man den Notifier umschreiben statt nur ein Repository auszutauschen.
- **Prinzip:** *Separation of Concerns* und die *Dependency Rule*: Höhere Schichten (UI) dürfen von niedrigeren (Daten) abhängen, nie umgekehrt, und keine Schicht überspringt die nächste.

**Ziel:**

```dart
// features/dashboard/data/dashboard_repository.dart
abstract interface class DashboardRepository {
  Future<List<WidgetInstance>> load();
  Future<void> save(List<WidgetInstance> widgets);
}

class LocalDashboardRepository implements DashboardRepository {
  LocalDashboardRepository(this._prefs);
  final SharedPreferencesAsync _prefs;
  static const _key = 'dashboard_widgets';

  @override
  Future<List<WidgetInstance>> load() async {
    final json = await _prefs.getString(_key);
    if (json == null) return defaultWidgets();
    return (jsonDecode(json) as List)
        .map((e) => WidgetInstance.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> save(List<WidgetInstance> w) =>
      _prefs.setString(_key, jsonEncode(w.map((e) => e.toJson()).toList()));
}

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => LocalDashboardRepository(SharedPreferencesAsync()),
);
```

```dart
// features/dashboard/application/dashboard_notifier.dart
class DashboardNotifier extends AsyncNotifier<DashboardState> {
  DashboardRepository get _repo => ref.read(dashboardRepositoryProvider);

  @override
  Future<DashboardState> build() async => DashboardState(widgets: await _repo.load());

  void remove(String id) => _commit(
      state.requireValue.widgets.where((w) => w.id != id).toList());

  void _commit(List<WidgetInstance> next) {
    final s = state.requireValue;
    state = AsyncData(s.pushHistory(next));   // Undo-Logik im State-Objekt, rein & testbar
    unawaited(_repo.save(next));
  }
}
```

Im Test wird einfach das Repository ersetzt, ohne SharedPreferences-Mock:

```dart
final container = ProviderContainer(overrides: [
  dashboardRepositoryProvider.overrideWithValue(InMemoryDashboardRepository()),
]);
```

**Hilfe:**
- [Flutter – Architecture guide (UI- und Daten-Schicht)](https://docs.flutter.dev/app-architecture/guide)
- [Flutter – Architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations)
- [Martin Fowler – Presentation Domain Data Layering](https://martinfowler.com/bliki/PresentationDomainDataLayering.html)
- [Martin Fowler – Repository](https://martinfowler.com/eaaCatalog/repository.html)
- [Riverpod – Testing / Overrides](https://riverpod.dev/docs/how_to/testing)
- [shared_preferences – SharedPreferencesAsync](https://pub.dev/packages/shared_preferences)

---

### A3: Zwei Widget-Registries, die schon auseinanderlaufen

**Ist:** Es gibt **zwei** vollständige Registrierungslisten mit je 26 Einträgen:

| Datei | Verwendet für |
|---|---|
| `dashboard/ui/views/widget_catalog.dart` (`_sharedRegistry`) | Dashboard-Anzeige |
| `widgets/presentation/pages/widget_catalog_page.dart` (eigene `WidgetRegistry()`) | Katalog-Seite |

**Sie unterscheiden sich bereits** (per `diff` geprüft):

```text
widget_catalog.dart:       register(MetricTrackerWidget(id: WidgetTypeIds.activeMinutesTracker, …))
widget_catalog_page.dart:  register(ActiveMinutesTrackerWidget())
```

Dasselbe Widget `active_minutes_tracker` wird also im Katalog mit **einer anderen Implementierung** gezeigt als auf dem Dashboard. Vorschau und Ergebnis sehen verschieden aus, und ein Bugfix in der einen Klasse wirkt nur an einer Stelle.

**Warum das ein Problem ist:** Das ist das Paradebeispiel für die Verletzung von **DRY / Single Source of Truth**. Jede Änderung an Widgets muss doppelt passieren, und irgendwann wird es vergessen. Hier ist das schon geschehen.

**Ziel:** *eine* Registry als Provider, beide Seiten lesen sie:

```dart
// features/widgets/registry.dart
final widgetRegistryProvider = Provider<WidgetRegistry>((ref) => WidgetRegistry([
  WeatherWidget(),
  StepsWidget(),
  ...nutrientTrackers,          // aus der Nährwert-Datei exportiert
  ...metricTrackers,
]));
```

`widget_catalog_page.dart` ruft dann nur `ref.watch(widgetRegistryProvider).getAll()` auf. Danach `ActiveMinutesTrackerWidget` **oder** die `MetricTrackerWidget`-Variante löschen.

**Test, der Drift künftig verhindert:**

```dart
test('jede WidgetTypeIds-Konstante ist genau einmal registriert', () {
  final ids = container.read(widgetRegistryProvider).getAll().map((d) => d.id).toList();
  expect(ids.toSet().length, ids.length, reason: 'doppelte IDs');
  for (final id in WidgetTypeIds.all) {
    expect(ids, contains(id));
  }
});
```

**Hilfe:** [The Pragmatic Programmer – DRY (Wikipedia)](https://en.wikipedia.org/wiki/Don%27t_repeat_yourself), [Refactoring Guru – Duplicate Code](https://refactoring.guru/smells/duplicate-code)

---

### A4: Generics nur als Fassade

**Ist:** `WidgetDefinition<T>` hat einen Typparameter für das Datenmodell, mit `T parseData(...)` und `buildView(context, T data, ...)`. Verwendet wird er so:

```text
17 × extends WidgetDefinition<Map<String, dynamic>>
 1 × extends WidgetDefinition<WeatherData>
 1 × extends WidgetDefinition<StepsData>
 1 × extends WidgetDefinition<PartiesData>
```

Dazu gibt es freezed-Modelle `ProteinData` und `WaterData`, die **nur in Tests** importiert werden. Das Nährwert-Widget liest weiter `data['meals'] as List? ?? []`. Und die Registry speichert alles als `WidgetDefinition<dynamic>` mit einem Cast (M1).

**Warum das ein Problem ist:** Man bezahlt die Komplexität von Generics, bekommt aber kaum Sicherheit. Bei 17 von 20 Widgets fällt ein Tippfehler im Map-Schlüssel (`data['consumd']`) erst zur Laufzeit auf und zeigt dann leise „0" an. Genau diese Klasse von Fehlern (Feldnamen passen nicht zu Daten) hatte H1.

**Ziel:** Entweder **konsequent typisiert** oder **bewusst untypisiert**, nicht halb.

Empfehlung: konsequent, aber billig. Ein Modell pro Widget-*Familie*, nicht pro Widget:

```dart
@freezed
abstract class NutrientData with _$NutrientData {
  const factory NutrientData({
    required double consumed,
    required double goal,
    @Default([]) List<Meal> meals,
  }) = _NutrientData;
  factory NutrientData.fromJson(Map<String, dynamic> j) => _$NutrientDataFromJson(j);
}

class NutrientTrackerWidget extends WidgetDefinition<NutrientData> {
  @override
  NutrientData parseData(WidgetData? d) => NutrientData.fromJson(d!.data);
  ...
}
```

Das sind 3 Familien (Nährwert, Metrik, Liste wie Tasks/Notizen) plus die 3 Spezial-Widgets, also ~6 Modelle statt 20. Und M1 löst sich mit, wenn die Registry nur noch eine typunabhängige Methode aufruft:

```dart
abstract class WidgetDefinition<T> {
  T parseData(WidgetData? data);
  Widget buildView(BuildContext c, T data, WidgetConfig cfg);

  /// Typunabhängiger Einstieg für Registry und Dashboard. Kein Cast nötig.
  Widget build(BuildContext c, WidgetData? raw, WidgetConfig cfg) =>
      buildView(c, parseData(raw), cfg);
}
```

**Hilfe:** [Dart – Generics](https://dart.dev/language/generics), [freezed](https://pub.dev/packages/freezed), [Refactoring Guru – Primitive Obsession](https://refactoring.guru/smells/primitive-obsession)

---

### A5: Ein neues Widget berührt 7 Stellen (Shotgun Surgery)

**Ist:** Wer heute ein neues Widget „Blutdruck" hinzufügen will, muss ändern:

| # | Datei | Was |
|---|---|---|
| 1 | `widget_type_ids.dart` | Konstante |
| 2 | `ui/types/blood_pressure/…_widget.dart` | Definition |
| 3 | `dashboard/ui/views/widget_catalog.dart` | registrieren |
| 4 | `widgets/presentation/pages/widget_catalog_page.dart` | **nochmal** registrieren (A3) |
| 5 | `framework/mock_widget_data_provider.dart` | einen weiteren der **26** `if (widgetType == …)`-Zweige in einer 565-Zeilen-Datei |
| 6 | `framework/widget_schema_validator.dart` | weiterer `case` im `switch` (auch wenn der Validator tot ist, P8) |
| 7 | `backend/app/api/widgets.py` | `ALLOWED_WIDGETS` |

Plus ggf. Templates, ARB-Texte und das KI-Prompt im Backend.

**Warum das ein Problem ist:** Das Code-Smell heißt *Shotgun Surgery*: Eine fachliche Änderung erfordert viele kleine Änderungen an verstreuten Stellen. Es verletzt das **Open/Closed-Prinzip**: Das System sollte für Erweiterung offen sein (neues Widget hinzufügen), ohne dass bestehender Code geändert werden muss (Mock-`if`-Kette, `switch`). Die K2- und P7-Bugs (IDs passen nicht zusammen) sind direkte Folgen davon.

**Ziel:** Jedes Widget bringt alles mit, was es braucht:

```dart
abstract class WidgetDefinition<T> {
  String get id;
  ...
  /// Beispieldaten für Mock-Modus, Katalog-Vorschau und Tests.
  Map<String, dynamic> get sampleData;

  /// Optional: JSON-Schema der Daten.
  Map<String, dynamic>? get schema => null;
}
```

Das Mock-Repository schrumpft von 565 Zeilen auf wenige:

```dart
class MockWidgetDataRepository implements WidgetDataRepository {
  MockWidgetDataRepository(this._registry);
  final WidgetRegistry _registry;

  @override
  Future<Map<String, dynamic>> getData(String type, Map<String, dynamic> config) async {
    final def = _registry.get(type) ?? (throw UnknownWidgetType(type));
    return {'schemaVersion': 1, 'data': def.sampleData};
  }
}
```

Damit bleiben für ein neues Widget **2 Stellen**: die eigene Datei und die eine Registry-Zeile. Die Backend-Allowlist kommt aus dem Vertrag (A12).

**Bonus:** Ein einziger generischer Test deckt automatisch jedes neue Widget ab:

```dart
for (final def in registry.getAll()) {
  testWidgets('${def.id} rendert seine sampleData ohne Fehler', (t) async {
    for (final size in def.supportedSizes) {
      await t.pumpWidget(wrap(def.build(ctx, WidgetData.from(def.sampleData), cfg)));
      expect(t.takeException(), isNull);
    }
  });
}
```

**Hilfe:** [Refactoring Guru – Shotgun Surgery](https://refactoring.guru/smells/shotgun-surgery), [Open/Closed Principle (Wikipedia)](https://en.wikipedia.org/wiki/Open%E2%80%93closed_principle), [Refactoring Guru – Replace Conditional with Polymorphism](https://refactoring.guru/replace-conditional-with-polymorphism)

---

### A6: `WidgetCard` macht zu viel, `WidgetDefinition` verlangt zu viel

**Ist, `widget_card.dart` (402 Zeilen):**
- Karten-Rahmen (Header, Footer, Größe),
- Datenladen (`ref.watch(widgetDataProvider)`, Cache-Fallback, Offline-Erkennung),
- alle sechs Lade-/Fehler-/Leer-Zustände,
- Quick-Add-Logik (`repository.addEntry`),
- **und** der komplette Konfigurationsdialog `showWidgetConfigDialog` (Formular, Validierung, Speichern).

**`WidgetDefinition.buildView`** bekommt zusätzlich `WidgetDataState state` und einen optionalen `onQuickAdd`-Callback. Diesen brauchen aber nur Tracker-Widgets. Jedes andere Widget muss den Parameter trotzdem in seiner Signatur haben.

**Warum das ein Problem ist:**
- **Single Responsibility:** Eine Änderung am Konfig-Dialog und eine am Lade-Spinner landen in derselben Datei. Die Datei wächst mit jedem Feature, und Merge-Konflikte häufen sich.
- **Interface Segregation:** Ein Interface sollte niemanden zwingen, Dinge zu implementieren, die er nicht braucht (`onQuickAdd` für das Wetter).
- **Doppelte Zustandslogik:** Wenn sowohl `WidgetCard` als auch `buildView` den `state` behandeln, ist unklar, wer den Fehler-Zustand zeichnet.

**Ziel:**

```text
widgets/ui/card/
  widget_card.dart            Rahmen + Zustandsweiche (loading/error/empty → Standard-UI,
                              data → definition.build(...))      ~120 Zeilen
  widget_card_header.dart
  widget_card_states.dart     LoadingView, ErrorView, EmptyView, OfflineBadge
widgets/ui/config/
  widget_config_dialog.dart   Formular aus configFields
```

Quick-Add als **optionale Fähigkeit** statt Pflichtparameter:

```dart
abstract interface class SupportsQuickAdd {
  List<QuickAddAction> quickAddActions(WidgetConfig cfg);
}

class NutrientTrackerWidget extends WidgetDefinition<NutrientData> implements SupportsQuickAdd { … }

// in WidgetCard:
if (definition case SupportsQuickAdd q) QuickAddBar(actions: q.quickAddActions(cfg), onAdd: …)
```

`buildView` bekommt dann nur noch Daten im Erfolgsfall. Lade- und Fehlerzustände zeichnet ausschließlich die Karte, an einer Stelle und einheitlich.

**Hilfe:** [Single-Responsibility-Prinzip (Wikipedia)](https://en.wikipedia.org/wiki/Single-responsibility_principle), [Interface-Segregation-Prinzip (Wikipedia)](https://en.wikipedia.org/wiki/Interface_segregation_principle), [Refactoring Guru – Large Class](https://refactoring.guru/smells/large-class), [Dart – Patterns (`case`)](https://dart.dev/language/patterns)

---

### A7: „Stringly typed": Strings, wo Typen hingehören

**Ist:**

| Stelle | Typ heute | Problem |
|---|---|---|
| `WidgetConfigField.type` | `String` (`'string'`, `'number'`, `'bool'`, `'select'`) | Tippfehler `'nubmer'` kompiliert und zeigt dann ein falsches Formularfeld |
| `WidgetConfigField.options` | `List<Map<String, dynamic>>?` | Struktur unbekannt, nur für `select` sinnvoll, aber immer vorhanden |
| `WidgetInstance.config` | `Map<String, dynamic>` | Kein Schutz vor falschen Keys/Typen |
| Widget-IDs | `String` überall, auch im Backend | siehe K2, P7, R3 f |
| Größen | Frontend `WidgetSize.small`, Backend-Templates `"S"`, `"M"` | Zwei Darstellungen desselben Begriffs |

**Warum das ein Problem ist:** Der Compiler ist der billigste Tester. Jede Information, die als `String` oder `Map` herumgereicht wird, entzieht sich ihm. Das Code-Smell dazu heißt *Primitive Obsession*.

**Ziel, Beispiel Konfig-Felder als sealed class:**

```dart
sealed class ConfigField {
  const ConfigField(this.key, this.label);
  final String key, label;
}
final class TextField  extends ConfigField { const TextField(super.key, super.label, {this.initial = ''}); final String initial; }
final class NumberField extends ConfigField { const NumberField(super.key, super.label, {required this.min, required this.max, this.unit}); final num min, max; final String? unit; }
final class BoolField  extends ConfigField { const BoolField(super.key, super.label, {this.initial = false}); final bool initial; }
final class SelectField<T> extends ConfigField { const SelectField(super.key, super.label, {required this.options}); final List<(T value, String label)> options; }

// Dialog – der Compiler prüft, dass jeder Fall behandelt ist:
Widget buildField(ConfigField f) => switch (f) {
  TextField()   => TextFormField(...),
  NumberField() => Slider(min: f.min.toDouble(), max: f.max.toDouble(), ...),
  BoolField()   => SwitchListTile(...),
  SelectField() => DropdownButtonFormField(...),
};
```

Kommt ein neuer Feldtyp dazu, meldet der Compiler jede Stelle, die ihn noch nicht behandelt.

**Hilfe:** [Dart – sealed classes](https://dart.dev/language/class-modifiers#sealed), [Dart – Records](https://dart.dev/language/records), [Refactoring Guru – Primitive Obsession](https://refactoring.guru/smells/primitive-obsession)

---

### A8: Globale Singletons parallel zu Providern

**Ist:**

| Global | Zusätzlich als Provider |
|---|---|
| `final widgetLocalCache = WidgetLocalCache();` (`widget_local_cache.dart:118`) | `widgetLocalCacheProvider` erzeugt eine **zweite** Instanz |
| `final _sharedRegistry = WidgetRegistry()…` | `widgetRegistryProvider` gibt das globale Objekt zurück |
| `static http.Client? _sharedClient` in `ApiWidgetDataRepository` | – |
| `AppConfig.apiBaseUrl` (statisch, nach Build-Modus) | `_apiBaseUrl = String.fromEnvironment('API_BASE_URL')` in `providers.dart` |

**Warum das ein Problem ist:**
- **Zwei Instanzen, zwei Zustände:** Wer `widgetLocalCache` direkt nutzt, sieht einen anderen Cache als der Provider.
- **Tests beeinflussen sich:** Globale Objekte überleben zwischen Tests. Der statische HTTP-Client wird von einem Test geschlossen, und der nächste scheitert. Das war im Commit `fed01b2` („reverse `_ownsClient` logic") schon einmal ein Thema.
- **Zwei Configs:** `AppConfig` liefert für staging/prod URLs **ohne** `/api`, `providers.dart` mit. Welche gilt, hängt davon ab, wer fragt.

**Ziel:** Riverpod *ist* der Dependency-Injection-Container. Alles, was geteilt wird, ist ein Provider, und es gibt keine globalen Instanzen:

```dart
final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.fromEnvironment());
final httpClientProvider = Provider<http.Client>((ref) {
  final c = http.Client();
  ref.onDispose(c.close);                 // Lebensdauer klar geregelt
  return c;
});
final apiClientProvider = Provider((ref) => ApiClient(
  ref.watch(httpClientProvider), ref.watch(appConfigProvider).apiBaseUrl, ref.watch(authRepositoryProvider)));
```

`AppConfig` dann **eine** Quelle (z. B. `--dart-define-from-file=config/dev.json`).

**Hilfe:** [Riverpod – Providers](https://riverpod.dev/docs/concepts2/providers), [Riverpod – Refs/onDispose](https://riverpod.dev/docs/concepts2/refs), [Flutter – `--dart-define-from-file`](https://docs.flutter.dev/deployment/flavors), [Dependency Injection (Martin Fowler)](https://martinfowler.com/articles/injection.html)

---

### A9: ~1 000 Zeilen toter Code als Architektur-Rauschen

| Datei | Zeilen | Status |
|---|---|---|
| `lib/core/i18n/app_localizations.dart` | 446 | Alte, handgeschriebene i18n, **0 Importe**, gleicher Klassenname wie die generierte, also verwechslungsgefährlich |
| `lib/core/logging/app_logger.dart` | 16 | **0 Importe** |
| `widget_schema_validator.dart` + `widget_schema_cache.dart` | ~280 | Nur Tests (P8) |
| `widgets/protein/data/`, `widgets/water/data/` (+ generierte) | ~150 | Nur `typed_data_models_test.dart` |
| `ActiveMinutesTrackerWidget` *oder* `MetricTrackerWidget(activeMinutes)` | ~100 | Eine von beiden ist überflüssig (A3) |
| `activeDashboardProvider`, `PaginationNotifier` | ~90 | tot bzw. fehlerhaft (Review5 R2) |

**Warum das ein Problem ist:** Toter Code ist nicht harmlos. Er wird mitgepflegt (Commit `bd1d963` übersetzte die Fehlermeldungen des toten Validators), er wird von Agenten als Vorlage kopiert, und er macht Architektur-Entscheidungen unsichtbar. Wer `core/i18n/app_localizations.dart` sieht, glaubt, es gäbe zwei i18n-Systeme.

**Ziel:** Löschen. Git vergisst nichts. Für die Zukunft prüft CI ungenutzte Dateien, z. B. mit `dart run dart_code_linter:metrics check-unused-files lib` (das Paket aus Review3 M5).

**Hilfe:** [dart_code_linter – check-unused-files](https://pub.dev/packages/dart_code_linter), [Refactoring Guru – Dead Code](https://refactoring.guru/smells/dead-code)

---

### A10: Zwei Fehlermodelle

**Ist:**
- `core/models/result.dart`: sealed `Result` mit `Ok`/`Err`, verwendet im `DashboardSyncService` und in Dialogen. 👍
- `ApiWidgetDataRepository.getData` **wirft** `Exception('Failed to fetch $widgetType data: $e')`. Jeder Fehler wird zu einem String verpackt, auch Timeouts, 401, 500 und kaputtes JSON.
- `AuthService` wirft `Exception('Login failed: ${response.body}')`. Der rohe Server-Body landet so potenziell in der UI.

**Warum das ein Problem ist:** Die UI kann nicht unterscheiden, *was* schiefging. „Offline" (Cache zeigen), „401" (zum Login), „Serverfehler" (später erneut) und „Bug" (melden) erfordern verschiedene Reaktionen. Heute sieht der Nutzer bei allem dasselbe „Fehler beim Laden".

**Ziel:** Eine **typisierte Fehlerhierarchie** an der Repository-Grenze, und eine Entscheidung, ob `Result` oder Exceptions (nicht beides gemischt). Bei Riverpod sind Exceptions plus `AsyncValue.error` idiomatisch, `Result` ist dann überflüssig:

```dart
sealed class AppFailure implements Exception {}
final class Offline        extends AppFailure {}
final class Unauthorized   extends AppFailure {}
final class ServerError    extends AppFailure { ServerError(this.status); final int status; }
final class InvalidData    extends AppFailure { InvalidData(this.details); final String details; }

// in WidgetCard:
error: (e, _) => switch (e) {
  Offline()      => const OfflineView(),
  Unauthorized() => const LoginPrompt(),
  ServerError()  => RetryView(onRetry: refresh),
  _              => const GenericErrorView(),
},
```

**Hilfe:** [Flutter – Result pattern (Design patterns)](https://docs.flutter.dev/app-architecture/design-patterns/result), [Dart – Error handling](https://dart.dev/language/error-handling), [Riverpod – AsyncValue](https://pub.dev/documentation/riverpod/latest/riverpod/AsyncValue-class.html)

---

### A11: Backend: Routen machen alles selbst

**Ist:**

| Datei | Zeilen | DB-Aufrufe direkt in Routen |
|---|---|---|
| `api/notifications.py` | 529 | **39** |
| `api/dashboard.py` | 288 | 16 |
| `api/widgets.py` | 259 | 6 |
| `api/tracker.py` | 84 | 6 |

Weitere Beobachtungen:
- `models.py` enthält alle ORM-Modelle, Pydantic-Schemas liegen verstreut in den Routen-Dateien.
- Die Tracker-Ziele sind fest in der Route codiert (`goals = {"protein": {"daily": 150}, …}`).
- `config.py` wirft beim **Import** ggf. `RuntimeError` und erzeugt bei jedem Import einen neuen Zufalls-`SECRET_KEY`. Seiteneffekte auf Modulebene erschweren Tests.
- `push_notifications.py`: `FCMService.sent_messages` ist eine Liste, die **unbegrenzt wächst** (bei echtem Betrieb ein Speicherleck). Und `send()` ist synchron, wird aber aus `async`-Routen aufgerufen. Sobald dort echtes HTTP stattfindet, blockiert es den Event-Loop.

**Warum das ein Problem ist:** Wenn Fachlogik („Nutzer darf nur eigene Einträge sehen", „Ziel erreicht → Push senden") in HTTP-Handlern steckt, kann man sie nicht ohne HTTP testen und nicht wiederverwenden. Der Scheduler und die KI-Pipeline brauchen dieselbe Logik, ohne Request. BOLA-Fehler wie K5 entstehen genau dort, wo jede Route ihre eigene Query baut.

**Ziel: drei dünne Schichten, wie es die FastAPI-Doku und „Cosmic Python" zeigen:**

```text
backend/app/
  api/            Routen: nur HTTP ↔ Schemas, Depends, Statuscodes
  schemas/        Pydantic-Modelle (Request/Response)
  services/       Fachlogik: tracker_service.add_entry(user, type, value)
  repositories/   DB-Zugriff: TrackerRepository(db).for_user(user_id)
  models/         SQLAlchemy-Modelle, eine Datei pro Aggregat
  core/           config (pydantic-settings), security, db-session
```

```python
# repositories/tracker.py
class TrackerRepository:
    def __init__(self, db: Session, user_id: int):
        self.db, self.user_id = db, user_id           # jede Query automatisch auf den Nutzer beschränkt
    def list(self, type_: TrackerType) -> list[TrackerEntry]:
        return self.db.scalars(select(TrackerEntry).where(
            TrackerEntry.user_id == self.user_id, TrackerEntry.tracker_type == type_)).all()

# api/tracker.py
@router.get("/{tracker_type}/entries", response_model=EntriesOut)
def get_entries(tracker_type: TrackerType, repo: TrackerRepository = Depends(tracker_repo)):
    return EntriesOut(entries=repo.list(tracker_type))
```

Weil das Repository die `user_id` im Konstruktor bekommt, **kann** eine Route die Nutzerprüfung gar nicht mehr vergessen. So ist BOLA strukturell ausgeschlossen statt per Disziplin.

Config: [`pydantic-settings`](https://docs.pydantic.dev/latest/concepts/pydantic_settings/) statt eigener Klasse mit Import-Seiteneffekten. Sync-I/O in async-Routen: Route als `def` statt `async def` deklarieren (FastAPI führt sie dann im Threadpool aus) oder einen async-Client nutzen.

**Hilfe:**
- [FastAPI – Bigger Applications](https://fastapi.tiangolo.com/tutorial/bigger-applications/)
- [FastAPI – Dependencies](https://fastapi.tiangolo.com/tutorial/dependencies/)
- [FastAPI – async/await, wann `def`, wann `async def`](https://fastapi.tiangolo.com/async/)
- [Cosmic Python – Repository Pattern](https://www.cosmicpython.com/book/chapter_02_repository.html) · [Service Layer](https://www.cosmicpython.com/book/chapter_04_service_layer.html)
- [pydantic-settings](https://docs.pydantic.dev/latest/concepts/pydantic_settings/)

---

### A12: Kein gemeinsamer Vertrag zwischen App und Backend

**Ist:** Das Backend erzeugt bereits ein korrektes `openapi.json` (M18 ✅). Die App ignoriert es und pflegt alles von Hand:

| Begriff | Frontend | Backend | Passt? |
|---|---|---|---|
| Wetter-Widget | `weather` | `weather_summary` | ❌ |
| Partys | `parties` | `party_recommendations` | ❌ |
| Kalorien | `calories_tracker` | `calorie_tracker` | ❌ |
| Größen | `small/medium/large` | `"S"/"M"/"L"` | ❌ |
| Antwort Widget-Daten | erwartet `{schemaVersion, data}` | liefert Pipeline-Ergebnis, App packt `data` aus | ❓ ungetestet |
| Refresh-Token | `POST /auth/refresh` | existiert nicht | ❌ |

**Warum das ein Problem ist:** Jede Abweichung ist ein Laufzeitfehler, den erst ein Nutzer findet. Mit `USE_API=true` funktioniert heute **kein einziges** Widget außer `weather_summary`, und das auch nur ohne Auth.

**Ziel:** Das Backend ist die Quelle, die App generiert ihren Client daraus:

1. Im Backend Widget-Typen und Größen als `Enum` modellieren. Dann stehen sie im `openapi.json`.
2. Dart-Client generieren:
   ```bash
   dart run build_runner build   # mit openapi_generator-Annotation
   # oder einmalig:
   npx @openapitools/openapi-generator-cli generate -i backend/openapi.json -g dart -o packages/widgetly_api
   ```
3. `WidgetTypeIds` aus dem generierten Enum ableiten. Ein Tippfehler ist dann ein Compile-Fehler.
4. In CI: `generate_openapi.py` ausführen und `git diff --exit-code backend/openapi.json`. Dann fällt jede ungeplante API-Änderung auf.

**Hilfe:** [OpenAPI Generator – Dart](https://openapi-generator.tech/docs/generators/dart/), [openapi_generator (pub)](https://pub.dev/packages/openapi_generator), [FastAPI – Enum in Pfaden/Schemas](https://fastapi.tiangolo.com/tutorial/path-params/#predefined-values), [Consumer-Driven Contracts (Martin Fowler)](https://martinfowler.com/articles/consumerDrivenContracts.html)

---

## 3. Zielstruktur der Ordner

```text
lib/
  main.dart                        nur: ProviderScope + App
  app/
    app.dart                       MaterialApp.router, Theme, Lokalisierung
    router.dart                    GoRouter (Composition Root darf Features kennen)
    config.dart                    AppConfig (eine Quelle)
  core/                            KEIN Import aus features/
    network/   api_client.dart, auth_client.dart, failures.dart
    storage/   local_store.dart
    theme/     theme.dart, design_system.dart
    l10n/      app_localizations_extension.dart
  features/
    auth/
      data/         auth_repository.dart
      application/  auth_notifier.dart
      ui/           login_page.dart
    dashboard/
      data/         dashboard_repository.dart, sync_repository.dart
      application/  dashboard_notifier.dart, dashboard_state.dart (inkl. Undo)
      ui/           dashboard_page.dart, dashboard_grid.dart, sheets/…
    widgets/                       ← das Plugin-System
      core/         widget_definition.dart, widget_instance.dart, registry.dart,
                    widget_data_repository.dart, config_field.dart
      data/         api_widget_data_repository.dart, mock_widget_data_repository.dart,
                    widget_cache.dart
      ui/           card/…, config/…, catalog_page.dart
      types/                       ← je Widget ein Ordner mit ALLEM
        weather/    weather_widget.dart, weather_data.dart, weather_sample.dart
        nutrient/   nutrient_widget.dart, nutrient_data.dart, nutrients.dart (Liste)
        metric/     …
    settings/
      ui/           settings_page.dart
  generated/                       nur Generiertes (l10n, ggf. API-Client)
```

**Abhängigkeitsregeln:**
- `core/` importiert nie aus `features/`.
- `features/X/ui` → `features/X/application` → `features/X/data` → `core/`. Nie rückwärts.
- Ein Feature importiert aus einem anderen nur dessen **öffentliche** Datei (z. B. `features/widgets/widgets.dart`), nie Interna wie `…/ui/views/providers.dart`.
- `widgets/types/*` kennt nur `widgets/core/` und `core/theme/`. Damit kann ein Widget-Typ nicht versehentlich das Dashboard anfassen.

---

## 4. Umbau in sicheren Schritten

Kein Big-Bang. Jede Stufe ist einzeln mergebar, und nach jeder müssen `flutter analyze` und `flutter test` grün sein. Das Prinzip heißt *Strangler Fig*: Das Neue wächst neben dem Alten, das Alte wird Stück für Stück entfernt.

| Stufe | Inhalt | Befunde | Aufwand | Gate (muss grün sein) |
|---|---|---|---|---|
| 0 | Toten Code löschen | A9 | 30 Min. | analyze + test |
| 1 | **Eine** Registry als Provider, Katalog-Seite darauf umstellen, Duplikat-Widget löschen | A3 | 1 Std. | Test „jede ID genau einmal registriert" |
| 2 | `sampleData` in `WidgetDefinition`, Mock-Repository auf Registry umstellen, `if`-Kette löschen | A5 | 2–3 Std. | Generischer Test „jedes Widget rendert seine sampleData" |
| 3 | `DashboardRepository` herausziehen, Notifier → `AsyncNotifier` + `DashboardState` mit Undo | A2 (+ P3, M9, Q8) | 3–4 Std. | Notifier-Tests mit `InMemoryDashboardRepository` |
| 4 | Ordner nach Abschnitt 3 verschieben (rein mechanisch, IDE „Move file") | A1 | 1–2 Std. | analyze + test, **keine Logik-Änderung im selben Commit** |
| 5 | Globale Singletons → Provider, eine `AppConfig` | A8 | 1–2 Std. | Tests laufen auch in zufälliger Reihenfolge (`flutter test --test-randomize-ordering-seed random`) |
| 6 | `WidgetCard` aufteilen, `SupportsQuickAdd` | A6 | 2–3 Std. | keine Datei in `widgets/ui/` > 200 Zeilen |
| 7 | `ConfigField` als sealed class | A7 | 1–2 Std. | Konfig-Dialog-Test für jeden Feldtyp |
| 8 | Familien-Modelle (Nutrient, Metric, List), Registry ohne Cast | A4, M1 | 3–4 Std. | `grep "WidgetDefinition<Map"` → 0 |
| 9 | Fehlerhierarchie `AppFailure` | A10 | 2 Std. | Test: 401 → Login-Hinweis, Timeout → Offline |
| 10 | Backend: `schemas/`, `repositories/`, `services/`, `pydantic-settings` | A11 | 1 Tag | pytest grün; Routen-Dateien < 150 Zeilen |
| 11 | Vertrag: Enums im Backend, Dart-Client generieren, OpenAPI-Diff in CI | A12 | 1 Tag | Integrationstest App ↔ Backend |

**Tipp für die Arbeit mit Agenten:** Gib einem Agenten immer **genau eine** Stufe, zusammen mit dem Gate als Abnahmekriterium. „Stufe 2 umsetzen, fertig ist es, wenn der Test X grün ist und `mock_widget_data_provider.dart` keine `if (widgetType ==` mehr enthält." Das verhindert die Sammel-Commits und „✅ erledigt"-Meldungen der letzten Runden.

Für Entscheidungen wie „Exceptions oder Result" (A10) oder „Typisiert oder Map" (A4) lohnt sich je eine kurze **Architecture Decision Record** (ADR) in `docs/adr/`. Dann muss die Diskussion nicht in jedem Review neu geführt werden.

**Hilfe:** [Strangler Fig Application (Martin Fowler)](https://martinfowler.com/bliki/StranglerFigApplication.html), [Architecture Decision Records](https://adr.github.io/)

---

## 5. Architektur-Regeln automatisch prüfen

Regeln, die nur in einem Dokument stehen, werden gebrochen, siehe `CONVENTIONS.md`. Deshalb als Test:

**Flutter: ein einfacher Import-Regel-Test, ohne Zusatzpaket:**

```dart
// test/architecture_test.dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

Iterable<(String file, String import)> imports(String dir) sync* {
  for (final f in Directory(dir).listSync(recursive: true).whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.contains('.g.') && !f.path.contains('.freezed.'))) {
    for (final m in RegExp(r"import 'package:widgetly/([^']+)'").allMatches(f.readAsStringSync())) {
      yield (f.path, m.group(1)!);
    }
  }
}

void main() {
  test('core importiert nichts aus features', () {
    final bad = imports('lib/core').where((e) => e.$2.startsWith('features/')).toList();
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('Widget-Typen kennen das Dashboard nicht', () {
    final bad = imports('lib/features/widgets').where((e) => e.$2.startsWith('features/dashboard/')).toList();
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('UI spricht nicht direkt mit http oder SharedPreferences', () {
    for (final f in Directory('lib/features').listSync(recursive: true).whereType<File>()
        .where((f) => f.path.contains('/ui/'))) {
      final src = f.readAsStringSync();
      expect(src.contains('package:http/'), isFalse, reason: f.path);
      expect(src.contains('shared_preferences'), isFalse, reason: f.path);
    }
  });
}
```

Heute würden alle drei Tests rot: `core/routing/app_router.dart` → `features/…` (Lösung: Router nach `lib/app/` verschieben, siehe Abschnitt 3), `widget_catalog_page.dart` → `dashboard/…` und `providers.dart` (in `ui/`) → `shared_preferences`. Das ist der Sinn: Sie zeigen, wo die Arbeit liegt, und verhindern Rückschritte.

**Backend:** [import-linter](https://import-linter.readthedocs.io/) mit einer *Layers*-Regel:

```ini
# backend/.importlinter
[importlinter]
root_package = app

[importlinter:contract:layers]
name = Schichten
type = layers
layers =
    app.api
    app.services
    app.repositories
    app.models
```

In CI: `lint-imports`.

**Größenbudgets** (einfach, wirksam): CI-Schritt, der Dateien über 300 Zeilen in `lib/` meldet.

```bash
find lib -name '*.dart' ! -path 'lib/generated/*' ! -name '*.g.dart' ! -name '*.freezed.dart' \
  -exec wc -l {} + | awk '$1 > 300 && $2 != "total" { print; bad=1 } END { exit bad }'
```

**Hilfe:** [import-linter](https://import-linter.readthedocs.io/), [custom_lint (eigene Dart-Lints)](https://pub.dev/packages/custom_lint), [Architecture Fitness Functions (Thoughtworks)](https://www.thoughtworks.com/radar/techniques/architectural-fitness-function)

---

## 6. Linksammlung

**Flutter-Architektur (offiziell)**
- [App Architecture Guide](https://docs.flutter.dev/app-architecture/guide)
- [Architecture Recommendations](https://docs.flutter.dev/app-architecture/recommendations)
- [Architecture Case Study](https://docs.flutter.dev/app-architecture/case-study)
- [Design Pattern: Result](https://docs.flutter.dev/app-architecture/design-patterns/result)
- [Flavors / `--dart-define-from-file`](https://docs.flutter.dev/deployment/flavors)

**Riverpod**
- [Providers](https://riverpod.dev/docs/concepts2/providers) · [Refs](https://riverpod.dev/docs/concepts2/refs) · [Testing/Overrides](https://riverpod.dev/docs/how_to/testing) · [Migration von StateNotifier](https://riverpod.dev/docs/migration/from_state_notifier)
- [AsyncValue](https://pub.dev/documentation/riverpod/latest/riverpod/AsyncValue-class.html)

**Dart-Sprachmittel**
- [sealed classes](https://dart.dev/language/class-modifiers#sealed) · [Patterns](https://dart.dev/language/patterns) · [Records](https://dart.dev/language/records) · [Generics](https://dart.dev/language/generics) · [Error handling](https://dart.dev/language/error-handling)
- [freezed](https://pub.dev/packages/freezed)

**Prinzipien & Code-Smells**
- [Single Responsibility](https://en.wikipedia.org/wiki/Single-responsibility_principle) · [Open/Closed](https://en.wikipedia.org/wiki/Open%E2%80%93closed_principle) · [Interface Segregation](https://en.wikipedia.org/wiki/Interface_segregation_principle) · [DRY](https://en.wikipedia.org/wiki/Don%27t_repeat_yourself)
- [Shotgun Surgery](https://refactoring.guru/smells/shotgun-surgery) · [Large Class](https://refactoring.guru/smells/large-class) · [Primitive Obsession](https://refactoring.guru/smells/primitive-obsession) · [Duplicate Code](https://refactoring.guru/smells/duplicate-code) · [Dead Code](https://refactoring.guru/smells/dead-code)
- [Replace Conditional with Polymorphism](https://refactoring.guru/replace-conditional-with-polymorphism)
- [Presentation Domain Data Layering](https://martinfowler.com/bliki/PresentationDomainDataLayering.html) · [Repository](https://martinfowler.com/eaaCatalog/repository.html) · [Dependency Injection](https://martinfowler.com/articles/injection.html)
- [Strangler Fig](https://martinfowler.com/bliki/StranglerFigApplication.html) · [Consumer-Driven Contracts](https://martinfowler.com/articles/consumerDrivenContracts.html)
- [Feature-first vs. Layer-first (Andrea Bizzotto)](https://codewithandrea.com/articles/flutter-project-structure/)

**Backend**
- [FastAPI – Bigger Applications](https://fastapi.tiangolo.com/tutorial/bigger-applications/) · [Dependencies](https://fastapi.tiangolo.com/tutorial/dependencies/) · [async/await](https://fastapi.tiangolo.com/async/)
- [Cosmic Python – Repository](https://www.cosmicpython.com/book/chapter_02_repository.html) · [Service Layer](https://www.cosmicpython.com/book/chapter_04_service_layer.html)
- [pydantic-settings](https://docs.pydantic.dev/latest/concepts/pydantic_settings/)

**Verträge & Werkzeuge**
- [OpenAPI Generator – Dart](https://openapi-generator.tech/docs/generators/dart/) · [openapi_generator (pub)](https://pub.dev/packages/openapi_generator)
- [import-linter](https://import-linter.readthedocs.io/) · [custom_lint](https://pub.dev/packages/custom_lint) · [dart_code_linter](https://pub.dev/packages/dart_code_linter)
- [Architecture Decision Records](https://adr.github.io/) · [Fitness Functions](https://www.thoughtworks.com/radar/techniques/architectural-fitness-function)
