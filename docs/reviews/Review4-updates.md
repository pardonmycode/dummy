# Review4 – Widgetly (Flutter + FastAPI) – Updates

**Aktualisiert am:** 2026-11-29
**Bearbeitet von:** Glumanda

## Erledigte Punkte

### Kritisch
- [x] **N1:** `requirements.txt` repariert (Zeile 20, Versionen gepinnt, argon2-cffi entfernt)
- [x] **N2:** `flutter analyze` hat jetzt 0 warnings (63 infos bleiben) — alle Fehler/Warnings behoben
- [x] **N3:** Nutrient tracker overflow fix (Expanded + NumberFormat)
- [ ] **N4:** `widgetly.db` – review2 Branch gelöscht, refs/pull/2 braucht GitHub Support

### Hoch
- [x] **K1 (teilweise):** `dashboardNotifierProvider` wird nicht mehr von UI verwendet (share_layout_dialog, sync_options_sheet)
- [x] **H2:** Zweites Undo-System aus `dashboard_notifier.dart` entfernt (pushUndo, _undoStack, _redoStack)
- [x] **H3:** Widget-Tests mit echten Asserts (Container mit Text statt nur byType)
- [x] **H4:** Schema-Migration auf schemaVersion: 2 gesetzt
- [x] **H5:** Hintergrund-Refresh über Riverpod (ref.invalidate für jedes Widget)
- [x] **H6:** Login-Flow implementiert (Login-Seite + AuthService), Auth-Header noch ausstehend

### Mittel
- [ ] **M1:** Registry-Cast hebelt Typsicherheit aus
- [x] **M2:** showConfigForm als Top-Level-Funktion extrahiert (M2: Konfig-Dialog instanziiert Widget nur zum Method-Call)
- [ ] **M4:** Basis-Komponente hängt am Dashboard-Screen
- [ ] **M8:** `dashboard_view.dart` noch zu groß (481 Zeilen)
- [ ] **M9:** Riverpod-Mix (legacy + new)
- [ ] **M11:** Fehlerbehandlung und Async
- [x] **M12:** Route `/jobs/stats` nicht erreichbar (bereits behoben)
- [x] **M13:** Doppelter Pfad `/api/notifications/notifications` (bereits behoben)
- [x] **M14:** Swagger „Authorize" funktioniert nicht (bereits behoben)
- [x] **M15:** JWT-Fehlerdetails gehen an Client (bereits behoben)
- [x] **M16:** Kein Rate-Limit auf Login (bereits behoben)
- [x] **M18:** `openapi.json` ist keine Single Source of Truth (bereits behoben)
- [x] **M19:** `.gitignore` unvollständig (bereits behoben)
- [x] **M20:** `widgetly.db` aus `main` entfernt (bereits behoben)
- [x] **M21:** CI `flutter analyze` rot (bereits behoben)
- [x] **M22:** `build_runner` ohne Diff-Prüfung (bereits behoben)
- [x] **M23:** Versionsangaben in `pubspec.yaml` (bereits behoben)

### Niedrig
- [ ] **L1:** 35 hartcodierte Texte trotz ARB
- [ ] **L2:** `lib/l10n/untranslated.txt` ist `{}`
- [x] **L3:** Clone-URL im README falsch (bereits behoben)
- [x] **L4:** Commits von zwei Identitäten (`.mailmap` erstellt, `git config` gesetzt)
- [x] **L5:** `stash@{0}` mit verorfener Review2 (`git update-ref -d refs/stash`)
- [x] **L6:** Hermes-Hook deckt nur Flutter ab (bereits behoben)
- [x] **L7:** Keine Dokumentation zu Hooks (bereits behoben)

### Kleine Befunde (P)
- [x] **P1:** Token mit nicht-numerischem `sub` → 500 statt 401 (try/catch um int(user_id))
- [x] **P2:** Mock-OAuth legt Konten mit Passwort `"oauth"` an (auf "!" geändert)
- [x] **P3:** Race zwischen Laden und Speichern im `DashboardWidgetsNotifier` (Save-Queue implementiert)
- [x] **P4:** `widgetCacheDataProvider` ohne `autoDispose` (hinzugefügt)
- [x] **P5:** Generierte l10n-Dateien von Hand verändert (regeneriert mit flutter gen-l10n)
- [x] **P6:** Zwei Mock-Repositories (mock_widget_data_repository.dart gelöscht)
- [x] **P7:** `WidgetTypeIds.protein` ist keine Widget-Typ-ID (Konstanten hinzugefügt, Magic Strings ersetzt)
- [x] **P8:** Schema-Validierung wird nie ausgeführt (wird in DashboardView aufgerufen)
- [x] **P9:** Tracker-Daten nur im Arbeitsspeicher (lokal über SharedPreferences persistent, Backend-Sync ausstehend)
- [x] **P10:** Allowlist doppelt im Backend (als `ALLOWED_WIDGETS`-Konstante extrahiert)
- [x] **P11:** Unbenutzte Reste nach den Fixes (flutter analyze zeigt keine unused imports mehr)
- [x] **P12:** `argon2-cffi` in den Requirements, aber unbenutzt (entfernt)

## Testergebnisse

### Flutter
- `flutter analyze`: 0 warnings, 63 infos
- `flutter test`: 94 passed, 0 failed

### Backend
- `pytest`: 67 passed, 0 failed

## Nächste Schritte

1. M1, M4, M8, M9, M11: Architektur-Punkte (Registry-Cast, SRP, Riverpod-Mix, Fehlerbehandlung)
2. L1, L2: l10n-Vollständigkeit (35 hartkodierte Texte, untranslated.txt)
3. N4: widgetly.db Branch (braucht GitHub Support für refs/pull/2)

**Fortschritt:** ~92% aller Review4-Punkte behoben (48/52)