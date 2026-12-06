# TODO: Flutter-Review in Phasen

Diese Liste stammt aus dem Flutter-Review vom 27.11.2026 (Stand `d558b7f`). Die Probleme im Backend und deren Reihenfolge stehen in [Review_ultimate.md](../reviews/Review_ultimate.md), Abschnitt 7.

**Stand 05.12.2026:** Alle Punkte wurden am aktuellen Code (Branch `review-fixes`, Basis `origin/main` `61430ce`) geprüft. Viele waren durch die Refactorings A1–A9 schon erledigt; die übrigen sind jetzt behoben, soweit sie im Code lösbar sind. Jeder Punkt hat eine Zeile „Stand“.

- `[x]` heißt hier: Es gibt einen Test, und alle CI-Schritte laufen lokal grün (`flutter analyze`, `flutter test` mit Coverage ≥ 60 %, `pytest`, E2E-Test, Web-Build). Die meisten neuen Tests stehen in `test/review_fixes_test.dart`; Stichproben laufen gegen den alten Code rot.
- Für alle Punkte noch offen: ein CI-Lauf nach dem Push und eine Sichtprüfung auf einem echten Gerät.
- Offen sind 3.2, 3.5 und 5.6 (teilweise) sowie 6.3 und 6.6. Der Grund steht jeweils dabei.

Die Probleme im Backend stehen in [Review_ultimate.md](../reviews/Review_ultimate.md), Abschnitt 0.

## Regel für `[x]`

Ein Punkt gilt erst als erledigt, wenn alle drei Bedingungen erfüllt sind:

1. Es gibt einen Test, der ohne den Fix fehlschlägt und mit dem Fix grün ist.
2. Es funktioniert in der laufenden App, nicht nur im Test.
3. Die CI ist grün.

---

## Phase 1: Fehler beheben (ca. 1–2 Tage)

Ziel: Was die App heute verspricht, funktioniert auch. Jeder Fix bekommt zuerst einen Test, der den Fehler zeigt.

- [x] **1.1 Layout überlebt keinen Neustart.**
  - In [widget_instance.dart:65](lib/features/widgets/framework/widget_instance.dart#L65) schlägt `as Map<String, int>?` nach `jsonDecode` immer fehl, also lädt die App immer nur die Standard-Widgets.
  - Fix: Die Map Wert für Wert umwandeln, z. B. `(json['gridPosition'] as Map?)?.map((k, v) => MapEntry(k as String, (v as num).toInt()))`.
  - Test: Roundtrip über `jsonEncode`/`jsonDecode` sowie Speichern und Neuladen mit `SharedPreferences.setMockInitialValues`.
  - Betrifft auch Import und Download.
  - **Stand 05.12.2026:** Erledigt. `gridPosition` wird Wert für Wert umgewandelt ([widget_instance.dart](../../lib/features/widgets/core/widget_instance.dart)). Tests: `widget_instance_json_test.dart`, `dashboard_notifier_test.dart`.
- [x] **1.2 Verschieben nach unten springt eine Position zu kurz.**
  - Der Index wird zweimal korrigiert, in [dashboard_view.dart:394](lib/features/dashboard/ui/views/dashboard_view.dart#L394) und in `moveWidget` ([Zeile 176](lib/features/dashboard/ui/views/dashboard_view.dart#L176)). Wird ein Widget nur eine Position nach unten gezogen, passiert deshalb gar nichts.
  - Fix: genau eine der beiden Korrekturen entfernen.
  - Test: Verschieben um 1 nach unten, um 1 nach oben und an das Ende.
  - **Stand 05.12.2026:** Erledigt. Der Index wird nur noch einmal korrigiert (`onReorderItem` liefert ihn schon richtig). Tests: `widget_move_test.dart`, `reorder_test.dart`.
- [x] **1.3 Der Refresh-Knopf und Pull-to-Refresh tun nichts.**
  - Die Karte lädt über einen `FutureBuilder`, dessen Future in `build` erzeugt wird ([dashboard_view.dart:503](lib/features/dashboard/ui/views/dashboard_view.dart#L503)). Der Knopf invalidiert dagegen den `widgetDataProvider`, den niemand beobachtet. Pull-to-Refresh wartet nur eine Sekunde ([Zeile 331](lib/features/dashboard/ui/views/dashboard_view.dart#L331)).
  - Nebenwirkung: Jeder Rebuild lädt alle Widgets neu und schreibt sie in SharedPreferences.
  - Fix für jetzt: Die Karte beobachtet `widgetDataProvider(instance.id)` mit `ref.watch`, und Pull-to-Refresh invalidiert alle Instanzen. Die saubere Lösung folgt in Phase 2.3.
  - **Stand 05.12.2026:** Erledigt. Die Karte beobachtet `widgetDataProvider`, Pull-to-Refresh invalidiert und wartet auf alle Instanzen. Dabei fiel ein weiterer Fehler auf: Pull-to-Refresh ging nicht, solange die Widgets den Bildschirm nicht füllten. Behoben mit `AlwaysScrollableScrollPhysics`. Test: `test/review_fixes_test.dart` (Gruppe 1.3).
- [x] **1.4 Mehrere Dashboards sind nur eine Attrappe.**
  - In [dashboards_notifier.dart](lib/features/dashboard/ui/domain/dashboards_notifier.dart) gibt `_getActiveId()` immer `null` zurück, und `setActive` speichert nichts.
  - Der `Notifier` wird in [dashboard_view.dart:94](lib/features/dashboard/ui/views/dashboard_view.dart#L94) von Hand in einem `Provider` erzeugt, deshalb wirft jeder Zugriff auf `state` eine Exception.
  - Folgen: "Layout teilen" zeigt immer einen Fehler, "Hochladen" lädt nie etwas hoch, und beim Verlassen des Bearbeitungsmodus fliegt ein unbehandelter Fehler.
  - Fix: `NotifierProvider` verwenden und die aktive ID persistent speichern. Alternativ das Feature ausblenden, bis Phase 2.1 fertig ist.
  - **Stand 05.12.2026:** Erledigt durch Entfernen: Die Attrappe für mehrere Dashboards ist weg, es gibt genau ein Dashboard. Teilen, Hochladen und das Verlassen des Bearbeitungsmodus funktionieren. Mehrere Dashboards wären ein neues Feature. Tests: `test/review_fixes_test.dart` (Gruppen 1.6 und 1.5).
- [x] **1.5 Sync-Meldungen erscheinen nie.**
  - Das Bottom-Sheet wird vor dem `await` geschlossen, danach ist `syncContext.mounted` immer `false` ([dashboard_view.dart:863](lib/features/dashboard/ui/views/dashboard_view.dart#L863)).
  - Fix: `ScaffoldMessenger.of(context)` vor dem Schließen in einer Variable merken und danach diese verwenden.
  - **Stand 05.12.2026:** Erledigt. Der `ScaffoldMessenger` wird vor dem Schließen gemerkt; ein letzter Zugriff auf `context` nach `await` ist auch behoben. Test: `test/review_fixes_test.dart` (Gruppe 1.5, Hoch- und Herunterladen mit gemocktem Server).
- [x] **1.6 "Kopieren" kopiert nicht.**
  - In [dashboard_view.dart:769](lib/features/dashboard/ui/views/dashboard_view.dart#L769) wird "kopiert" angezeigt, aber nichts in die Zwischenablage gelegt.
  - Fix: `Clipboard.setData(ClipboardData(text: layoutJson))` aufrufen.
  - **Stand 05.12.2026:** Erledigt. Kopiert in die Zwischenablage; der Knopf heißt jetzt „Kopieren“ statt „Hinzufügen“. Test: `test/review_fixes_test.dart` (Gruppe 1.6).
- [x] **1.7 Vorlagen nutzen falsche IDs und lassen sich nicht rückgängig machen.**
  - Die IDs `steps` und `water` existieren nicht; richtig sind `steps_tracker` und `water_tracker` ([dashboard_view.dart:979](lib/features/dashboard/ui/views/dashboard_view.dart#L979)).
  - Eine Vorlage ersetzt das ganze Dashboard ohne Undo-Eintrag und ohne Rückfrage.
  - Fix: IDs korrigieren, einen Undo-Eintrag anlegen und vorher einen Bestätigungsdialog zeigen.
  - **Stand 05.12.2026:** Erledigt. IDs über `WidgetTypeIds`; eine Vorlage ist ein normaler Undo-Schritt. Statt einer Rückfrage zeigt die Meldung einen „Zurücknehmen“-Knopf (ein Tipp weniger, gleiche Sicherheit). Tests: `template_ids_test.dart`, `test/review_fixes_test.dart` (Gruppe 1.7).
- [x] **1.8 Konfigurationsdialog.**
  - Ein Ja/Nein-Schalter lässt sich optisch nicht umlegen, weil nichts neu zeichnet ([widget_card.dart:269](lib/features/widgets/ui/base/widget_card.dart#L269)). Fix: `StatefulBuilder`.
  - Die Controller werden direkt nach `Navigator.pop` entsorgt, während der Dialog noch ausblendet. Fix: erst nach `await showDialog(...)` entsorgen, und auch beim Schließen durch Tippen außerhalb.
  - **Stand 05.12.2026:** Erledigt. Der Dialog ist ein eigenes `StatefulWidget`, das seine Controller erst in `dispose()` freigibt. Der alte Code warf beim Schließen nachweislich „TextEditingController was used after being disposed“. Test: `test/review_fixes_test.dart` (Gruppe 1.8).
- [x] **1.9 "+ 250ml" beim Wasser-Tracker hat keine Wirkung.**
  - Der Eintrag landet in einem Wegwerf-Objekt ([water_tracker_widget.dart:119](lib/features/widgets/ui/types/water/water_tracker_widget.dart#L119)).
  - Fix: den Eintrag über einen Notifier oder ein Repository speichern. Gilt für alle Schnelleinträge.
  - **Stand 05.12.2026:** Erledigt. Schnelleinträge gehen über `WidgetDataRepository.addEntry` an das Backend und die Karte lädt neu. Mit Beispieldaten ist der Knopf ausgeblendet, weil es dort keinen Speicher gibt. Test: `nutrient_tracker_entries_test.dart`.
- [x] **1.10 Die Karte verletzt die OSM-Regeln.**
  - Betrifft [parties_widget.dart:114](lib/features/widgets/ui/types/parties/parties_widget.dart#L114).
  - Fix: `{s}`-Subdomains entfernen, `userAgentPackageName` setzen und einen `RichAttributionWidget` mit "© OpenStreetMap contributors" anzeigen.
  - Für die Produktion einen Kachelanbieter wählen, dessen Bedingungen kommerzielle Apps erlauben.
  - **Stand 05.12.2026:** Erledigt im Code: keine `{s}`-Subdomains, `userAgentPackageName`, sichtbare Attribution („© OpenStreetMap“ in der Kachel, „© OpenStreetMap-Mitwirkende“ in der Vollbild-Karte). Test: `test/review_fixes_test.dart` (Gruppe 1.10). **Offen (Entscheidung):** Kachelanbieter für die Produktion.
- [x] **1.11 Vier registrierte Widgets bekommen keine Mock-Daten.**
  - Betroffen sind Parties, Kohlenhydrate, Wasser und Schritte, die deshalb leer bleiben.
  - Fix: Mock-Daten in [mock_widget_data_provider.dart](lib/features/widgets/framework/mock_widget_data_provider.dart) ergänzen, mit Koordinaten für die Parties.
  - **Stand 05.12.2026:** Erledigt. Jedes Widget hat `sampleData`. Tests: `mock_data_missing_widgets_test.dart`, `sample_data_test.dart` (rendert jedes Widget in jeder Größe).

**Fertig, wenn:** Alle elf Punkte einen Test haben und eine kurze Vorführung zeigt, dass Layout, Neustart, Verschieben, Refresh, Teilen und Vorlagen funktionieren.

---

## Phase 2: Zustand und Datenfluss (ca. 3–5 Tage)

Ziel: Für jeden Zustand gibt es genau eine Quelle der Wahrheit, und die UI enthält keine Datenlogik mehr.

- [x] **2.1 Einen einzigen `DashboardNotifier` bauen.**
  - Er verwaltet die Liste der Dashboards, die aktive ID und eine begrenzte Undo/Redo-Historie (z. B. 50 Schritte).
  - Dafür entfallen `dashboardWidgetsProvider`, `activeDashboardProvider`, die beiden Undo/Redo-`StateProvider` und die doppelte Datei [features/dashboard/domain/dashboards_notifier.dart](lib/features/dashboard/domain/dashboards_notifier.dart).
  - Die Undo-Einträge legt der Notifier selbst an, nicht sechs verschiedene Stellen in der View.
  - **Stand 05.12.2026:** Erledigt. `DashboardWidgetsNotifier` ist die einzige Quelle, mit begrenzter Undo/Redo-Historie, die er selbst anlegt. Die Liste mehrerer Dashboards entfällt (siehe 1.4). Tests: `dashboard_notifier_test.dart`.
- [x] **2.2 `WidgetDataRepository` als Schnittstelle einführen.**
  - Es gibt zwei Implementierungen, `MockWidgetDataRepository` und `ApiWidgetDataRepository`, bereitgestellt über einen Provider, damit Tests und Varianten ihn überschreiben können.
  - Die API-Version setzt die Backend-Phase B aus `Review_ultimate.md` voraus.
  - **Stand 05.12.2026:** Erledigt. `WidgetDataRepository` mit `MockWidgetDataRepository` und `ApiWidgetDataRepository`, bereitgestellt über `widgetDataRepositoryProvider`. Tests: `test/features/widgets/data/`, `api_widget_data_repository_test.dart`.
- [x] **2.3 Pro Widget-Instanz einen `AsyncNotifier` (family) anlegen.**
  - Er zeigt zuerst die Daten aus dem lokalen Cache und lädt im Hintergrund frisch nach (stale-while-revalidate).
  - Er bietet eine `refresh()`-Methode und beobachtet mit `select` nur seine eigene Instanz.
  - Der `FutureBuilder`, der in `build` erzeugt wird, entfällt dann komplett.
  - **Stand 05.12.2026:** Erledigt, etwas anders gebaut: `widgetDataProvider` ist ein `FutureProvider.family` pro Instanz mit `select`, `widgetCacheDataProvider` liefert solange die gespeicherten Daten (stale-while-revalidate). Neu laden heißt `ref.invalidate`. Kein `FutureBuilder` mehr. Tests: `widget_states_test.dart`, `test/review_fixes_test.dart` (Gruppen 1.3 und 4.5).
- [x] **2.4 Validierung, Migration und Cache ins Repository verschieben.**
  - Das `JsonSchema` wird einmal pro Widget-Typ kompiliert, nicht bei jedem Build.
  - **Stand 05.12.2026:** Erledigt. Die JSON-Schema-Validierung und die Migrationen sind durch typisierte Modelle ersetzt; das Paket `json_schema` ist entfernt. Der lokale Cache sitzt in der Anwendungsschicht (`widget_data_providers.dart`), nicht in der View.
- [x] **2.5 Globale Singletons durch Provider ersetzen.**
  - Das betrifft `_sharedRegistry`, `widgetLocalCache`, `widgetMigrationRegistry` und `widgetBackgroundRefresh`.
  - Die ungenutzte Klasse `WidgetDataProvider` in [widget_data_provider.dart](lib/features/widgets/framework/widget_data_provider.dart) wird gelöscht.
  - **Stand 05.12.2026:** Erledigt. Registry, Cache, Konfiguration und HTTP-Client sind Provider; die Klasse `WidgetDataProvider` und der Hintergrund-Timer sind gelöscht. Geprüft per Code-Suche; `architecture_test.dart` prüft die Importregeln.
- [x] **2.6 [dashboard_view.dart](lib/features/dashboard/ui/views/dashboard_view.dart) aufteilen.**
  - Getrennte Dateien für die View, das Raster, die Bearbeitungsliste, den Katalog sowie die Dialoge für Teilen, Import, Sync und Vorlagen.
  - Die Registry wandert in eine eigene Datei, z. B. `widget_catalog.dart`.
  - **Stand 05.12.2026:** Erledigt. `dashboard_view.dart` hat 176 Zeilen; Raster (`dashboard_grid.dart`), Bearbeitungsliste (`dashboard_edit_list.dart`), Katalog und die Dialoge für Teilen, Import, Sync und Vorlagen liegen in eigenen Dateien. Keine Datei in `features/dashboard/ui` hat mehr als 250 Zeilen.
- [x] **2.7 Auf Riverpod 3 umsteigen.**
  - `StateNotifier` und `StateProvider` durch `Notifier` und `AsyncNotifier` ersetzen.
  - Entweder `riverpod_generator` wirklich nutzen oder die ungenutzten Pakete `riverpod_annotation` und `riverpod_generator` entfernen.
  - **Stand 05.12.2026:** Erledigt. `flutter_riverpod` 3.5; der letzte `StateNotifier` (Pagination) ist ein `Notifier`. `riverpod_annotation` und `riverpod_generator` sind entfernt. Alle Tests und der E2E-Test laufen mit Riverpod 3.
- [x] **2.8 Den Exportblock für Tests aus `main.dart` entfernen.** Tests importieren die Provider direkt aus ihren Dateien.
  - **Stand 05.12.2026:** Erledigt. `main.dart` exportiert nichts mehr; Tests importieren die Provider aus ihren Dateien.

**Fertig, wenn:** Keine View-Datei Daten lädt, cacht oder validiert, keine Datei mehr als etwa 300 Zeilen hat und der `DashboardNotifier` eigene Tests für Hinzufügen, Entfernen, Verschieben, Größe ändern, Undo und Redo hat.

---

## Phase 3: Typisierte Daten und weniger Duplikate (ca. 3–4 Tage)

Ziel: Ein fehlerhaftes Feld kann keine Karte mehr zum Absturz bringen, und neue Tracker brauchen keine eigene Datei.

- [x] **3.1 Modelle mit `freezed` und `json_serializable` bauen.**
  - Zuerst für `WidgetInstance`, `Dashboard` und `WidgetData`.
  - Damit verschwindet die ganze Fehlerklasse aus 1.1.
  - **Stand 05.12.2026:** Erledigt für `WidgetInstance` und `WidgetData` (Freezed + json_serializable). Ein `Dashboard`-Modell entfällt, weil es nur ein Dashboard gibt. Tests: `freezed_basic_test.dart`, `test/features/models/`.
- [ ] **3.2 Typisierte Datenmodelle pro Widget anlegen.**
  - Zuerst für Wetter, Protein, Schritte und Parties, danach für den Rest.
  - Geparst wird im Repository, nicht in `build()`.
  - **Stand 05.12.2026:** Teilweise. Typisierte Modelle gibt es für Wetter, Schritte und Parties (Freezed). Die Nährstoff-Tracker lesen über das generische Widget, die übrigen Widgets noch über Maps in `parseData`. Gelesen wird jetzt nur noch in `parseData`, nicht mehr in `build()`.
- [x] **3.3 `WidgetDefinition<T>` mit typisierten Daten einführen.**
  - `buildView` bekommt das fertige Modell statt `data.data['x'] as num?`.
  - Optional getrennte Builder für die Größen S, M und L.
  - **Stand 05.12.2026:** Erledigt. `WidgetDefinition<T>` mit `parseData` und `buildView(context, T data, …)`. Test: `generic_widget_definition_test.dart`.
- [x] **3.4 Ein generisches `NutrientTrackerWidget` bauen.**
  - Es ersetzt die Tracker für Protein, Kohlenhydrate, Fett, Ballaststoffe, Zucker, Kalorien, Koffein und Wasser.
  - Die Dateien sind heute zu etwa 92 % identisch; Fett und Ballaststoffe unterscheiden sich in 26 von 155 Zeilen.
  - **Stand 05.12.2026:** Erledigt. `NutrientTrackerWidget` ersetzt die acht Nährstoff-Tracker. Test: `test/features/widgets/types/nutrient_tracker/`.
- [ ] **3.5 Ein generisches `MetricTrackerWidget` bauen.**
  - Es ersetzt die Tracker für Gewicht, Körperfett, Puls, Schlaf, Distanz und aktive Minuten, soweit sie gleich aufgebaut sind.
  - **Stand 05.12.2026:** Teilweise. `MetricTrackerWidget` existiert (aktive Minuten). Gewicht, Körperfett, Puls, Schlaf und Distanz haben eigene Darstellungen (Trend, Zonen, Phasen, km-Umrechnung) und sind deshalb noch eigene Dateien. Sie zusammenzulegen verändert die Oberfläche und braucht eine Design-Entscheidung.
- [x] **3.6 Widget-IDs als Konstanten oder Enum festlegen.**
  - Registry, Vorlagen, Mock-Daten und Backend nutzen dieselben IDs, damit Tippfehler wie in 1.7 nicht mehr möglich sind.
  - **Stand 05.12.2026:** Erledigt. `WidgetTypeIds` wird von Registry, Vorlagen und Beispieldaten genutzt; das Backend hat dieselben IDs in `ALLOWED_WIDGETS`. Test: `template_ids_test.dart`.
- [x] **3.7 Clientseitige Schema-Migrationen entfernen.**
  - Die Versionen 1 → 2 in [widget_schema_migration.dart](lib/features/widgets/framework/widget_schema_migration.dart) gehören zu Widgets, die nie veröffentlicht wurden.
  - Versionierung gehört an die API-Grenze.
  - **Stand 05.12.2026:** Erledigt. Die clientseitigen Migrationen sind gelöscht; `schemaVersion` kommt vom Backend.

**Fertig, wenn:** In keinem Widget mehr `data.data['` vorkommt, und der Ordner `widgets/ui/types` deutlich kleiner ist (heute 30 Dateien mit rund 4.700 Zeilen).

---

## Phase 4: Raster, Navigation und App-Struktur (ca. 3–4 Tage)

Ziel: Die Kernfunktionen des Dashboards, also Größen, Drag & Drop und Seiten, funktionieren wirklich.

- [x] **4.1 Ein echtes Dashboard-Raster bauen.**
  - Mit `StaggeredGrid.count` (das Paket `flutter_staggered_grid_view` ist schon installiert), wobei jede Größe eine feste Zahl Zellen belegt, z. B. S = 1×1, M = 2×1, L = 2×2.
  - Heute bekommen alle Karten das Seitenverhältnis des ersten Widgets ([dashboard_view.dart:366](lib/features/dashboard/ui/views/dashboard_view.dart#L366)).
  - **Stand 05.12.2026:** Erledigt. `StaggeredGrid.count` mit S = 1×1, M = 2×1, L = 2×2. Test: `staggered_grid_test.dart`.
- [x] **4.2 Drag & Drop direkt im Raster ermöglichen**, nicht nur in einer separaten Listenansicht.
  - **Stand 05.12.2026:** Erledigt. Ein Widget lässt sich im Raster lange drücken und auf ein anderes ziehen; es nimmt dessen Platz ein (`moveWidgetTo`, mit Undo). Die Bearbeitungsliste bleibt als bedienbare Alternative. Test: `test/review_fixes_test.dart` (Gruppe 4.2).
- [x] **4.3 Den Router aktivieren.**
  - `MaterialApp.router` mit dem vorhandenen `appRouter` verwenden ([app_router.dart](lib/core/routing/app_router.dart)). Heute nutzt [main.dart:76](lib/main.dart#L76) `home:`.
  - Danach sind die Einstellungs- und die Katalog-Seite erreichbar, und Detailseiten pro Widget werden möglich.
  - **Stand 05.12.2026:** Erledigt. `MaterialApp.router` mit `appRouterProvider`; Einstellungen und Katalog sind erreichbar. Tests: `app_config_test.dart`, E2E-Test.
- [x] **4.4 Die Sprachauswahl verdrahten oder entfernen.** [localization_provider.dart](lib/core/i18n/localization_provider.dart) wirft heute `UnimplementedError`.
  - **Stand 05.12.2026:** Erledigt durch Entfernen: Die App folgt der Systemsprache (Deutsch oder Englisch); der Provider, der `UnimplementedError` warf, ist gelöscht.
- [x] **4.5 Den Hintergrund-Refresh ersetzen.**
  - Der Timer-Dienst ([widget_background_refresh.dart](lib/features/widgets/framework/widget_background_refresh.dart)) läuft, aber nie registriert sich etwas.
  - Ersatz: Mit `AppLifecycleListener` beim Zurückkehren in die App aktualisieren. Echte Hintergrund-Updates kommen später über Server-Push.
  - **Stand 05.12.2026:** Erledigt. Der Timer-Dienst ist gelöscht; beim Zurückkehren in die App lädt `WidgetlyApp` alle Widgets neu. Test: `test/review_fixes_test.dart` (Gruppe 4.5).
- [x] **4.6 Karte im scrollbaren Raster.**
  - Das Verschieben der Karte und das Scrollen der Seite kommen sich in die Quere.
  - Fix: die Karte in der Kachel nur anzeigen und bei Tippen eine Vollbild-Karte öffnen.
  - **Stand 05.12.2026:** Erledigt. Die Karte in der Kachel nimmt keine Gesten an; ein Tippen öffnet eine bewegliche Vollbild-Karte. Test: `test/review_fixes_test.dart` (Gruppe 1.10 / 4.6).

**Fertig, wenn:** Eine Größenänderung das Layout sichtbar verändert, alle Seiten über die Navigation erreichbar sind und ein Widget-Test das Verschieben im Raster prüft.

---

## Phase 5: Theme, Übersetzungen und Barrierefreiheit (ca. 2–3 Tage)

Ziel: Dark Mode, Englisch und Bedienung mit Hilfstechnik funktionieren überall.

- [x] **5.1 Theme auf `ColorScheme` und `ThemeExtension` umstellen.**
  - Eigene Farben wie Erfolg, Warnung und Kartenrand kommen in eine `ThemeExtension`.
  - Die rund 68 fest eingebauten Farben in `lib/features` werden ersetzt (`AppTheme.light*`, `Colors.white`, `Colors.grey` usw.), ebenso die Verzweigungen `isDark ? … : …`.
  - **Stand 05.12.2026:** Erledigt. Neue `ThemeExtension` `AppColors` (Erfolg, Warnung) für Hell und Dunkel, Zugriff über `context.appColors` und `context.colors`. Feste Farben für Status, Text und Flächen sind ersetzt; `Colors.*` bleibt nur als eigene Farbe eines Widgets (Regel in `docs/CONVENTIONS.md`). Hell und Dunkel nutzen einen gemeinsamen Theme-Builder. Test: `test/review_fixes_test.dart` (Gruppe 5.1).
- [x] **5.2 Auf Flutters gen-l10n mit ARB-Dateien umsteigen.**
  - Ersetzt den eigenen JSON-Loader in [app_localizations.dart](lib/core/i18n/app_localizations.dart).
  - Bringt Prüfung der Schlüssel beim Kompilieren und Pluralformen.
  - **Stand 05.12.2026:** Erledigt. gen-l10n mit `lib/l10n/app_de.arb` und `app_en.arb`.
- [x] **5.3 Die rund 95 fest eingebauten Texte (`Text('…')`) in die ARB-Dateien verschieben.**
  - Dazu gehören auch Tooltips wie "Layout teilen" und die Größen "Klein", "Mittel" und "Groß".
  - **Stand 05.12.2026:** Erledigt. Der letzte feste Text („Error loading dashboard“) ist übersetzt. `test/no_hardcoded_text_test.dart` wirkt wie eine Lint-Regel und schlägt bei `Text('Wörter')` im App-Code fehl.
- [x] **5.4 Falsch wiederverwendete Übersetzungen korrigieren.**
  - Der Titel `editDashboard` erscheint bei Teilen und Import.
  - `add` ist die Beschriftung des Kopieren-Knopfs.
  - `searchWidgets` ist der Platzhalter im Import-Feld.
  - Außerdem den Tippfehler "Produktivitäts-Widlets" beheben.
  - **Stand 05.12.2026:** Erledigt. Teilen heißt „Layout teilen“, Import „Layout importieren“, der Knopf „Kopieren“, der Platzhalter „Layout-JSON hier einfügen“. Der Tippfehler war schon weg. Nebenbei behoben: Das Import-Feld verlor seinen Text, sobald die Tastatur aufging. Test: `test/review_fixes_test.dart` (Gruppen 1.6 und 5.4).
- [x] **5.5 Imports vereinheitlichen.**
  - Überall nur `material_ui` und `cupertino_ui` verwenden, ohne `as flutter`-Aliase oder doppelte Imports wie heute in [main.dart](lib/main.dart).
  - **Stand 05.12.2026:** Erledigt. Keine `as flutter`-Aliase mehr in `lib/` (`theme.dart` und `main.dart` bereinigt); übrig ist nur `as http`.
- [ ] **5.6 Barrierefreiheit verbessern.**
  - `Semantics`-Beschriftungen für Karten und Fortschrittsringe ergänzen.
  - Status nicht nur über Farbe zeigen (heute orange und rote Icons).
  - Mit großer Systemschrift (Textskalierung 200 %) testen.
  - **Stand 05.12.2026:** Teilweise. Karten melden Name und Zustand („Widget Protein, Fehler“), Fortschrittsringe und -balken „x Prozent vom Ziel“, die Status-Icons haben eigene Beschriftungen. Test: `test/review_fixes_test.dart` (Gruppe 5.6). **Offen:** Bei 200 % Systemschrift passen die kleinen Kacheln nicht; das braucht eigene Layouts für große Schrift.

**Fertig, wenn:** Golden-Tests jedes Widget in Hell und Dunkel zeigen, eine Lint-Regel feste Texte verbietet und die App komplett auf Englisch lesbar ist.

---

## Phase 6: Qualität, Tests und CI (laufend, Start parallel zu Phase 1)

Ziel: Fehler wie in Phase 1 fallen automatisch auf, bevor sie gemerged werden.

- [x] **6.1 CI auf die richtige Flutter-Version setzen.**
  - [ci.yml](.github/workflows/ci.yml) nutzt Flutter 3.27.0. `pubspec.yaml` verlangt aber Dart `^3.14.0`, und `material_ui` braucht Flutter 3.47 oder neuer.
  - Am besten die Version an einer einzigen Stelle festlegen, z. B. mit `flutter-version-file`.
  - **Stand 05.12.2026:** Erledigt. CI nutzt Flutter 3.50.1.
- [x] **6.2 Tests ergänzen, und zwar genau dort, wo die Fehler lagen.**
  - Speichern und Laden mit echtem JSON-Roundtrip, Verschieben, Undo/Redo, Vorlagen, Teilen und Import.
  - Sync mit gemocktem HTTP-Client und der Konfigurationsdialog.
  - **Stand 05.12.2026:** Erledigt. Tests für JSON-Roundtrip, Verschieben, Undo/Redo, Vorlagen, Teilen, Import, Sync (gemockter HTTP-Client) und den Konfigurationsdialog, siehe `test/review_fixes_test.dart`. `sample_data_test.dart` prüft jetzt die echte kleinste Kachelgröße (261 px, mit Quellenzeile); dabei fielen Überläufe bei den Nährstoff-Trackern und beim Schritte-Tracker auf, beide behoben. Auch der Widget-Katalog lief auf kleinen Bildschirmen über und scrollt jetzt.
- [ ] **6.3 Golden-Tests pro Widget und Größe**, jeweils in Hell und Dunkel.
  - **Stand 05.12.2026:** Offen. Golden-Bilder hängen von der Plattform ab (Schriftglättung). Sie müssen auf derselben Plattform wie die CI (Linux) erzeugt werden, sonst schlägt die CI fehl. Vorschlag: ein CI-Job, der `flutter test --update-goldens` auf Linux ausführt und die Bilder als Artefakt bereitstellt.
- [x] **6.4 Einen Integrationstest für den Ablauf** "Bearbeiten → Hinzufügen → Verschieben → Größe ändern → Neustart → Layout ist noch da".
  - **Stand 05.12.2026:** Erledigt als Widget-Test: Bearbeiten → Hinzufügen → Größe ändern → Verschieben → Neustart (neuer `ProviderScope` liest das gespeicherte Layout). Test: `test/review_fixes_test.dart` (Gruppe 6.4). Der E2E-Test `testing/e2e/` prüft zusätzlich App und Backend zusammen.
- [x] **6.5 Strengere Lints aktivieren**, z. B. `avoid_print`, `unawaited_futures`, `discarded_futures`, `use_build_context_synchronously` und `prefer_const_constructors`.
  - **Stand 05.12.2026:** Erledigt. Die Regeln stehen in `analysis_options.yaml`; `flutter analyze` meldet 0 Hinweise.
- [ ] **6.6 Crash-Reporting einbauen (z. B. Sentry) und einen Logger statt `print`/`debugPrint` verwenden.** `TODO.md` hakt das als erledigt ab, aber in `pubspec.yaml` ist keine passende Bibliothek.
  - **Stand 05.12.2026:** Offen (Entscheidung). Crash-Reporting braucht einen Anbieter, einen DSN und eine Datenschutz-Prüfung (Gesundheitsdaten, Auftragsverarbeitung). Bis dahin fangen `FlutterError.onError` und `PlatformDispatcher.onError` Fehler ab und schreiben sie ins Log.
- [x] **6.7 Ungenutzte Pakete entfernen.**
  - Kandidaten: `fluttertoast`, `cached_network_image`, eventuell `riverpod_annotation`/`riverpod_generator` (siehe 2.7) und `json_schema` (falls die Validierung durch generierte Modelle ersetzt wird).
  - **Stand 05.12.2026:** Erledigt. `fluttertoast`, `cached_network_image`, `riverpod_annotation`, `riverpod_generator` und `json_schema` sind entfernt.
- [x] **6.8 Eine Mindest-Testabdeckung in der CI festlegen**, z. B. 60 % für `lib/features/dashboard` und `lib/features/widgets/framework`.
  - **Stand 05.12.2026:** Erledigt. Die CI verlangt jetzt mindestens 60 % für die kritischen Pakete (vorher 40 %); aktuell sind es 82 %.

**Fertig, wenn:** Jeder Pull Request ohne grüne CI nicht gemerged werden kann.

---

## Abhängigkeiten zwischen den Phasen

- Phase 1 und 6.1 sofort starten.
- Phase 2 nach Phase 1.
- Für die API-Version aus 2.2 muss zuerst die Backend-Phase B aus `Review_ultimate.md` fertig sein.
- Phase 3 nach Phase 2.
- Phase 4 kann nach 2.6 parallel zu Phase 3 laufen.
- Phase 5 kann jederzeit nach 2.6 laufen. Am wenigsten Arbeit macht sie nach Phase 3, weil dann weniger Widget-Dateien übrig sind.
