# TODO: Was nach dem Review noch offen ist

**Stand 06.12.2026**, Branch `review-fixes` (nach Commit `39580e2`, dem letzten des zweiten Reviews).

Diese Liste sammelt alles, was nach den Reviews noch zu tun ist, zusammen mit den Entscheidungen vom 06.12.2026. Die Herkunft jedes Punkts steht in Klammern: Befunde wie H9 oder M3 aus [Review_ultimate.md](../reviews/Review_ultimate.md), Befunde wie R2-M1 aus [Review_ultimate_2.md](../reviews/Review_ultimate_2.md), Nummern wie 3.2 aus der Flutter-Review (früher `docs/todo/TODO_Review.md`, steht in der Git-Historie).

- `[x]` heißt: erledigt, mit Test, alle Prüfungen lokal grün.
- `[ ]` heißt: offen.

Alles hier ist auf `review-fixes` umgesetzt, auch alle Befunde des zweiten Reviews (Abschnitt M). Offen sind nur noch der Cloud-KMS und Abschnitt L.

---

## Entscheidungen vom 06.12.2026

| Thema | Entscheidung |
|---|---|
| Speicher für Cache, Budget, Jobs, Zeitpläne | Postgres (lokal und in Tests weiter SQLite möglich) |
| Konflikte beim Sync | Pro Widget zusammenführen: Neues von beiden Geräten bleibt, Gelöschtes bleibt gelöscht, beim selben Widget gewinnt die neuere Änderung |
| Schlüsselverwaltung | Envelope-Verschlüsselung: ein Datenschlüssel pro Nutzer, verpackt mit einem Hauptschlüssel. Der Hauptschlüssel kommt jetzt aus einer Umgebungsvariable, später aus einem Cloud-KMS |
| Party-Daten | Kommen später aus einer eigenen API. Bis dahin eine Fake-API für jeden Datenzugriff, der gebraucht wird |
| Crash-Reporting | Vorerst nicht |
| KI-Tests mit echten Antworten | Vorerst mit einer gefakten KI |
| Alte Reviews | Gelöscht |
| Tracker zusammenlegen (3.5) | Gemeinsame Logik, kein gemeinsames Aussehen: ein Ziel-Fortschritt und ein Trend-Banner für Gewicht, Körperfett und Puls. Grün heißt „zum Ziel hin“, Gelb „vom Ziel weg“, Grau „stabil“ |
| Detailansicht | Eine Seite pro Widget (`/widget/:id`) mit voller Schriftgröße, allen Quellen, Datenstand, Aktualisieren und Einstellungen |

---

## A. Aufräumen

- [x] **Alte Reviews gelöscht.**
  - Die 8 alten Dateien in `docs/reviews/` sind weg. `Review_ultimate.md` ist geblieben, weil dort der Stand jedes Befunds steht. Soll sie auch weg, reicht ein kurzes Wort.

## B. Datenbank und Betrieb (H9, M9, M15, L2)

Ziel: Nichts Wichtiges liegt mehr im Arbeitsspeicher. Ein Neustart verliert nichts, und mehrere Backend-Instanzen stören sich nicht.

- [x] **Postgres anbinden.** `DATABASE_URL=postgresql://…` nutzt psycopg 3 ([models.py](../../backend/app/models.py)); SQLite bleibt für Entwicklung und Tests.
- [x] **Migrationen statt `create_all`.** Das Backend migriert beim Start ([db_migrations.py](../../backend/app/db_migrations.py)); alte Datenbanken ohne Versionstabelle werden erst als erste Migration markiert. Neue Migrationen `7c3e2d1f0a42` (neue Tabellen) und `9d4b6a8e2c13` (Daten verschlüsseln). `test_migrations.py` prüft, dass Modelle und Migrationen übereinstimmen, und spielt eine alte Datenbank hoch und wieder runter. Die Tests migrieren wie die App.
- [x] **Cache in der Datenbank** (`ai_cache`, [cache.py](../../backend/app/ai/cache.py)). Wetter wird pro Ort geteilt, alles andere pro Nutzer und verschlüsselt.
- [x] **Tages-Budget für KI-Tokens** (`ai_usage`, [usage.py](../../backend/app/ai/usage.py)). Atomarer Upsert, pro Tag (UTC), `AI_DAILY_TOKEN_BUDGET`.
- [x] **Traces in der Datenbank** (`ai_traces`, [tracing.py](../../backend/app/ai/tracing.py)). Einmal am Ende gespeichert, nach 7 Tagen gelöscht, ohne persönliche Daten.
- [x] **Job-Warteschlange in der Datenbank** (`ai_jobs`, [job_queue.py](../../backend/app/ai/job_queue.py)). Übernahme per bedingtem `UPDATE` (Postgres zusätzlich `SKIP LOCKED`), hängende Jobs nach 10 Minuten zurück (höchstens 3 Versuche).
- [x] **Zeitpläne in der Datenbank statt APScheduler** (`widget_schedules`, [scheduler.py](../../backend/app/scheduler.py)). Nur eine Instanz löst einen fälligen Zeitplan aus. Neu: `GET /api/widgets/schedules` und `DELETE /api/widgets/{id}/schedule`, höchstens 10 Zeitpläne pro Nutzer. `apscheduler` ist raus.
- [x] **Pipeline umstellen.** Budget, Cache und Traces aus der Datenbank, Datenbank-Aufrufe über `asyncio.to_thread`; der Trace wird auch bei Fehlern gespeichert.
- [x] **Blockierende Datenbank-Aufrufe (M15).** Routen ohne `await` sind `def`; ein Test prüft das.
- [x] **Unbenutztes Modell `WidgetRun` entfernt (L2).**
- [x] **Bug: Widget-Aktion `goal_completed` gab Fehler 500.** Sie legt jetzt eine Benachrichtigung an; mit Test.
- [x] **Lock-Datei für die Backend-Pakete (M9).** `requirements.lock` mit Hashes; CI und E2E installieren mit `--require-hashes` daraus.
- [x] **CI: Backend-Tests gegen SQLite und Postgres** (Matrix mit Postgres-Service-Container, `TEST_DATABASE_URL`).

## C. Schlüsselverwaltung (M8)

Ziel: Gesundheitsdaten liegen nur verschlüsselt in der Datenbank. Wird ein Konto gelöscht, sind seine Daten auch in alten Backups unlesbar.

```text
Hauptschlüssel (ENCRYPTION_KEYS jetzt, Cloud-KMS später)
  └─ verpackt einen Datenschlüssel pro Nutzer (Tabelle user_keys)
       └─ verschlüsselt Tracker-Einträge, KI-Ergebnisse, Job-Ergebnisse, persönlichen Cache
```

- [x] **Envelope-Verschlüsselung** ([crypto.py](../../backend/app/crypto.py)). `ENCRYPTION_KEYS="id:schlüssel,…"`, der erste verpackt neue Datenschlüssel. Neue Nutzer bekommen beim Anlegen einen Datenschlüssel. In Produktion startet das Backend nicht ohne Schlüssel.
- [x] **Daten verschlüsselt speichern.** [tracker_store.py](../../backend/app/tracker_store.py) (Wert, Einheit, Notiz, Mahlzeit) und [widget_results.py](../../backend/app/widget_results.py) (KI-Ergebnisse); außerdem Job-Ergebnisse und persönlicher Cache. Klar bleiben nur Nutzer, Typ und Zeit. Die Migration verschlüsselt vorhandene Daten.
- [x] **API auf die neuen Speicher umgestellt** (`api/tracker.py`, `api/widgets.py`).
- [x] **Hauptschlüssel rotieren.** `python -m app.crypto rotate`; ein Test rotiert und liest danach mit nur dem neuen Schlüssel.
- [x] **Konto löschen (Crypto-Shredding, DSGVO Art. 17).** `DELETE /api/auth/me` mit Passwort löscht alle Zeilen des Nutzers und seinen Datenschlüssel; ein Test zeigt, dass eine alte Kopie danach unlesbar ist. In der App: „Konto löschen“ in den Einstellungen mit Passwort-Abfrage; danach sind auch Dashboard und Sync-Daten auf dem Gerät weg (Test und E2E).
- [x] **Doku** im README: Schlüssel erzeugen, rotieren, Backup.
- [ ] **Später, wenn das Hosting feststeht:** einen `MasterKeyProvider` für einen Cloud-KMS bauen (AWS KMS, Google Cloud KMS oder Azure Key Vault, EU-Region). Die gespeicherten Daten bleiben dabei unverändert.

## D. Login, Sitzungen und Rate-Limit (L3, H7)

Ziel: Kurze Zugangs-Tokens, und eine gestohlene Sitzung lässt sich beenden.

- [x] **Backend.**
  - Access-Token 30 Minuten (`ACCESS_TOKEN_EXPIRE_MINUTES`), Refresh-Token 30 Tage (`REFRESH_TOKEN_EXPIRE_DAYS`). Gespeichert wird nur der Hash ([backend/app/refresh_tokens.py](../../backend/app/refresh_tokens.py)).
  - Jede Erneuerung ersetzt das Refresh-Token. Wird ein ersetztes Token noch einmal benutzt, sperrt das die ganze Token-Familie, weil das auf Diebstahl hindeutet. Zwei gleichzeitige Erneuerungen mit demselben Token: nur eine kommt durch (bedingtes UPDATE).
  - Neue Endpunkte: `POST /auth/refresh`, `POST /auth/logout`, `POST /auth/logout-all`. Letzterer erhöht `token_version`; damit sind alle Access-Tokens sofort ungültig (Claim `ver`).
  - Abgelaufene Tokens löscht die Wartung nach 7 Tagen.
- [x] **App.**
  - Refresh-Token und Ablaufzeit im Secure Storage.
  - Eine Minute vor Ablauf oder bei einem 401 einmal erneuern und die Anfrage wiederholen. Parallele Anfragen teilen sich eine Erneuerung. Lehnt das Backend ab, wird abgemeldet; offline bleibt die Sitzung.
  - Logout meldet die Sitzung auch beim Backend ab (geht auch offline).
- [x] **Tests:** Backend (`test_refresh_tokens.py`: Rotation, Wiederverwendung, Rennen, Logout, Logout überall, Wartung), Flutter (`auth_client_test.dart`: genau eine Erneuerung, parallel, abgelehnt, offline, vor Ablauf), E2E (abgelehnter Access-Token wird erneuert, Logout macht das Refresh-Token ungültig).
- [x] **Dashboard pro Nutzer auf dem Gerät** (nach dem Review gefunden). Bisher sah der nächste Nutzer nach einem Logout oder einer erzwungenen Abmeldung das Dashboard seines Vorgängers, und der nächste Sync hätte es in sein Konto übernommen.
  - Dashboard und Sync-Daten liegen jetzt pro Nutzer (`dashboard_widgets.user.<id>`, die ID kommt aus dem Access-Token; [dashboard_owner.dart](../../lib/features/dashboard/data/dashboard_owner.dart)). Nach jedem Login und Logout lädt das Dashboard neu.
  - Beim Logout wird nichts gelöscht: Der Vorgänger bekommt beim nächsten Login sein Dashboard zurück, auch Änderungen, die noch nicht synchronisiert waren. Das zählt vor allem bei der erzwungenen Abmeldung.
  - Das Dashboard aus der Zeit vor dem Update übernimmt nur, wer beim Update angemeldet war (die Sitzung kommt beim Start aus dem Secure Storage). Wer damals abgemeldet war, bekommt sein altes Layout nur über den Sync zurück.
  - „Konto löschen“ entfernt nur das eigene Dashboard. Ohne Backend (`USE_API=false`) bleibt alles wie bisher.
  - Eine Sync-Antwort, die erst nach einem Nutzerwechsel ankommt, wird verworfen. Änderungen, während das Dashboard lädt, werden ignoriert, statt das gespeicherte zu überschreiben.
  - Bleibt bewusst so: Das Dashboard eines abgemeldeten Nutzers bleibt in den SharedPreferences des Geräts, bis er sein Konto löscht. Gezeigt wird es niemandem.
  - Tests: `dashboard_owner_test.dart` (Nutzerwechsel, Altdaten, späte Sync-Antwort, Änderung beim Laden), `dashboard_notifier_test.dart` (überholter Ladevorgang), `delete_account_test.dart`; E2E: Nach einer erzwungenen Abmeldung registriert sich ein zweiter Nutzer, sieht und synchronisiert nichts vom ersten, löscht sein Konto, und das Dashboard des ersten bleibt.
- [x] **Rate-Limit pro Nutzer (H7).** Angemeldete Anfragen zählen pro Nutzer-ID aus dem Access-Token, alle anderen pro IP-Adresse (`rate_limit_key` in [auth.py](../../backend/app/auth.py)). Nutzer hinter einer gemeinsamen IP (Büro, Mobilfunk) teilen sich kein Limit mehr.
  - Ein ungültiges oder abgelaufenes Token zählt pro IP; mit erfundenen Tokens bekommt niemand neue Limits.
  - Login bleibt bei 5 pro Minute und IP. Die Registrierung hat kein Token und zählt deshalb pro IP.
  - Kompromiss: Wer viele Konten anlegt, hat entsprechend viele Limits.
  - Test: `test_rate_limit.py` (zwei Nutzer hinter einer IP, ungültige Tokens).

## E. Sync pro Widget (M3)

Ziel: Zwei Geräte überschreiben sich nicht mehr gegenseitig.

- [x] **Backend** ([backend/app/sync_merge.py](../../backend/app/sync_merge.py)).
  - `POST /dashboard/sync` führt zusammen, statt alles zu löschen:
    - Jedes Widget hat `id` und `updatedAt`. Gelöschte Widgets kommen als Löschmarke (`deleted: true`); bei Gleichstand gewinnt die Löschmarke.
    - Pro Widget gewinnt der neuere Stand. Zeitstempel mehr als 5 Minuten in der Zukunft zählen als „jetzt“.
    - Die Reihenfolge kommt von dem Gerät, das zuletzt sortiert hat (`orderUpdatedAt`); sonst bleibt die gespeicherte, neue Widgets kommen ans Ende.
    - Unberührte Standard-Widgets einer frischen Installation (`provisional: true`) übernimmt das Backend nur, wenn das Dashboard noch leer ist. So landen die Standard-Widgets eines neuen Geräts nicht im bestehenden Dashboard.
  - Die Antwort enthält den zusammengeführten Stand. `GET /dashboard/sync` liefert ihn ohne Löschmarken (für alte App-Versionen).
  - Nur die übergebenen Dashboards werden geändert (Schlüssel `sync_key`, alte Apps landen in `default`). Löschmarken verfallen nach 90 Tagen.
  - Zwei gleichzeitige Syncs gehen nicht verloren: Spalte `dashboards.version`, geschrieben wird nur, wenn sich die Version nicht geändert hat, sonst neu zusammenführen.
- [x] **App.**
  - Zeitstempel pro Widget, Löschmarken, `orderUpdatedAt` und die unberührten Standard-Widgets stehen in einem eigenen Speicher ([sync_metadata.dart](../../lib/features/dashboard/data/sync_metadata.dart)), nicht im `WidgetInstance`. Layout und Undo-Verlauf bleiben so, wie sie sind.
  - Jede Änderung setzt die Zeitstempel durch Vergleich von vorher und nachher, auch Undo und Redo. Zeitstempel steigen streng, also ist ein Undo immer neuer als die Löschung.
  - Statt „Hochladen“ und „Herunterladen“ gibt es einen Knopf „Synchronisieren“. Ändert der Nutzer während des Syncs etwas, wird erneut synchronisiert statt überschrieben.
- [x] **Tests.**
  - Backend (`test_sync_merge.py`): Handy löscht, Tablet ändert, beide Änderungen bleiben; neuere Änderung gewinnt; Undo überlebt die Löschmarke; Reihenfolge; alte Clients; Uhr in der Zukunft; Standard-Widgets; nur übergebene Dashboards; Übernahme alter Dashboards; paralleler Sync.
  - Flutter (`test/features/dashboard/sync_test.dart`, `review_fixes_test.dart` 1.5): Zeitstempel, Löschmarken, Undo/Redo, Anfrage und Antwort, Änderung während des Syncs, Fehler.
  - E2E: Zweites Gerät ändert das Protein-Ziel, die App löscht das Wetter-Widget; danach sind beide Änderungen in App und Backend.

## F. Daten-API: erst Fake, später die echte (M6, M4)

Ziel: Die KI bekommt ihre Fakten aus einer festen Quelle mit festem Vertrag. Die echte API muss später nur diesen Vertrag erfüllen.

- [x] **Fake-API** ([fake_data_api/app.py](../../backend/fake_data_api/app.py)): `GET /v1/events` (15 Städte), `GET /v1/food`, `GET /v1/news`; gleiche Eingaben liefern dieselben Daten. Läuft auch allein: `uvicorn fake_data_api.app:app --port 8100`.
- [x] **Client** ([data_api.py](../../backend/app/data_api.py)). Mit `DATA_API_URL` per HTTP (`DATA_API_KEY` als Bearer), sonst in-process an die Fake-API über denselben Code. In Produktion Pflicht.
- [x] **KI-Werkzeuge umgestellt.** `search_events`, `get_food_nutrition` und `get_news` nutzen die Daten-API; `get_tracker_data` liefert die echten, entschlüsselten Einträge des Nutzers. Der Party-Prompt nutzt nur `events`.
- [x] **Quellenpflicht durchgesetzt (M4).** Ohne Quellen ist das Ergebnis ungültig; Party-Events, die nicht aus den Werkzeug-Daten stammen, fallen raus, und bleibt keins übrig, ist es ungültig. Der zweite Versuch sagt der KI, was falsch war.
- [x] **Vertrag dokumentiert** in [docs/DATA_API.md](../DATA_API.md).

## G. KI-Sicherheit (M10)

- [x] **Werkzeug-Ergebnisse sind nur Daten** ([grounding.py](../../backend/app/ai/grounding.py)). Hülle mit Hinweis, gekürzte Texte, keine Steuerzeichen; der Systemprompt sagt, dass Anweisungen darin nicht gelten.
- [x] **Links nur auf erlaubte Domains** (`ALLOWED_LINK_DOMAINS`, https, Subdomains eingeschlossen). Andere Links entfernt das Backend, auch aus Fließtext.
- [x] **Tests** mit eingeschleuster Anweisung und fremden Links (`test_data_api.py`, Evals).

## H. Evals mit gefakter KI (M5)

Ziel: Prüfen, dass die Pipeline schlechte KI-Antworten erkennt, ohne API-Key und ohne Kosten.

- [x] **Skriptbare Fake-KI** ([evals.py](../../backend/app/ai/evals.py)): richtig mit Werkzeugen, erfundenes Event, Text statt JSON, Schema verletzt, eingeschleuste Anweisung, fremde Links, Korrektur im zweiten Versuch.
- [x] **Eval-Suite** über die echte Pipeline und die Fake-API: 13 Fälle, Bericht per `python -m app.ai.evals` (ohne Netz, auch das Wetter ist gefakt); `--real` nutzt OpenAI für die „richtig“-Fälle (braucht `OPENAI_API_KEY`).
- [x] **pytest führt die Suite aus** und prüft, dass sie ohne Link-Filter oder Event-Prüfung fehlschlägt.

## I. KI-Ergebnisse pro Ort statt pro Widget-Typ (H10)

Heute liefert das Backend ein gespeichertes Ergebnis für jeden Ort aus: Zwei Party-Widgets für Berlin und Hamburg zeigen dieselben Daten.

- [x] [widget_results.py](../../backend/app/widget_results.py) speichert pro Nutzer, Typ und Ort (`params_key`). Daten abrufen, Stream, Aktualisieren, Zeitpläne und Jobs nehmen den Ort mit. Test mit Berlin und Hamburg.

## J. Flutter

- [x] **3.2 Typisierte Datenmodelle für alle Widgets.** Jedes Widget hat ein eigenes Modell (Freezed mit `fromJson`; Metrik- und Nährstoff-Tracker eigene Klassen, weil ihre Schlüssel variieren). `parseTyped` zeigt bei kaputten Daten das leere Widget statt eines Fehlers. Ein Test verhindert neue Widgets mit `Map`-Daten und prüft, dass alle Beispieldaten ohne Rückfall gelesen werden.
- [x] **3.5 Ähnliche Tracker zusammenlegen** (entschieden im zweiten Review, R2-M9).
  - Gewicht, Körperfett und Puls teilen sich `goalProgress` und `TrendBanner` ([goal_trend.dart](../../lib/features/widgets/core/goal_trend.dart)). Schlaf und Distanz behalten ihre eigene Darstellung (Phasen, Strecken).
  - Der Fortschritt stimmt jetzt auch beim Zunehmen; „Ziel erreicht“ erscheint erst, wenn das Ziel wirklich erreicht ist.
- [x] **5.6 Kacheln bei 200 % Systemschrift.** Der Beispieldaten-Test rendert jedes Widget in jeder Größe auch mit Textfaktor 2.0 ohne Überlauf.
  - Kacheln lassen Text nur bis 135 % wachsen (`WidgetCard.maxTextScale`), wie iOS-Home-Widgets; der Rest der App skaliert voll. Darunter überliefen schon 8 Kacheln; die sind repariert (Zeilen mit zwei Texten umbrechen jetzt, die Wetter-Vorhersage hat keine feste Höhe mehr).
  - Wer 200 % braucht, sieht in Kacheln 135 % und öffnet für mehr die Detailansicht ([widget_detail_page.dart](../../lib/features/dashboard/ui/widget_detail_page.dart), „Details öffnen“ im Kachelmenü). Sie skaliert voll; ein Test prüft 200 % ohne Überlauf.
- [x] **6.3 Golden-Tests pro Widget und Größe, hell und dunkel** ([test/goldens](../../test/goldens)). 146 Referenzbilder, erzeugt unter Linux mit derselben Flutter-Version wie die CI (`tool/update_goldens.sh`, Docker). Auf macOS werden sie übersprungen; in der CI laufen sie mit `flutter test`.
- [x] **App-Teile zu C, D und E:** „Konto löschen“, automatische Token-Erneuerung, Knopf „Synchronisieren“.

## K. Doku und Abschluss

- [x] **README:** Postgres lokal (Docker), Installation aus `requirements.lock`, Migrationen, Schlüssel erzeugen und rotieren, alle Umgebungsvariablen, Golden- und E2E-Tests, Evals.
- [x] **CONVENTIONS.md:** Personendaten nur über `tracker_store` und `widget_results` (verschlüsselt, mit Eintrag in `account.py`); Schemaänderungen nur per Alembic; geteilter Zustand in der Datenbank; typisierte Widget-Daten; `Wrap` statt `Row` für zwei Texte nebeneinander; neue Golden-Bilder.
- [x] **Stand nachgetragen** in `Review_ultimate.md` (Abschnitt 0).
- [x] **Alle Prüfungen grün** (lokal, 06.12.2026, nach dem zweiten Review):
  - `flutter analyze`: keine Befunde
  - `flutter test`: 390 bestanden; Coverage der kritischen Pakete 88,5 % (Minimum 60 %)
  - Golden-Tests unter Linux (Docker, Flutter 3.50.2): 146; die 18 Bilder von Gewicht, Körperfett und Puls sind bewusst neu erzeugt
  - `pytest`: 315 auf SQLite, 315 auf Postgres 17
  - E2E-Test: bestanden
  - Evals: 13 von 13
  - `build_runner`: keine Änderungen
  - Web-Build: bestanden

## M. Zweites Review ([Review_ultimate_2.md](../reviews/Review_ultimate_2.md))

Alle Befunde sind umgesetzt, jeder mit Test. Jeder neue Test schlägt fehl, wenn man die Korrektur wieder entfernt. Die Einzelheiten stehen in Abschnitt 0 des Reviews.

- [x] **Party-Vertrag (R2-H1).** App und Backend lesen dasselbe Format, geprüft an einem gemeinsamen Beispiel in [contracts/widget_data/](../../contracts/widget_data/). Dabei gefunden: KI-Widgets lieferten nie Quellen in der Hülle.
- [x] **Tracker-Einträge prüfen (R2-H2).** Wert endlich und im Bereich, Einheit passend zum Tracker, Längen begrenzt, Zeit höchstens einen Tag in der Zukunft.
- [x] **Worker, Token-Version, SQLite in Produktion (R2-H3, R2-H4).** Ein kaputter Job stoppt den Worker nicht mehr; `token_version` startet zufällig; Produktion verweigert SQLite.
- [x] **Offline-Kacheln (R2-M1).** Bei einem vorübergehenden Fehler zeigt die Kachel die gespeicherten Daten mit Wolken-Symbol, sonst den Fehler. Aktualisieren, Einstellungen und Details gehen in jedem Zustand.
- [x] **Gespeicherte Ergebnisse nutzen (R2-M2).** Frisch (15 Minuten, Partys 30) direkt ausliefern, sonst neu erzeugen; scheitert das, das alte Ergebnis als `stale`. Widgets ohne Prompt kosten nichts.
- [x] **KI-Sicherheit (R2-M3 bis R2-M5, R2-L6).** Party-Fakten kommen nur aus den Werkzeug-Daten; nur angebotene Werkzeuge laufen; Wetter über Open-Meteo, ohne erfundene Werte; Links unabhängig von Groß- und Kleinschreibung geprüft.
- [x] **Grenzen (R2-M6, R2-L7 bis R2-L9).** Höchstens 1 MB pro Anfrage, 50 Dashboards pro Nutzer, Längen für Namen und Benachrichtigungen, Push-Protokoll nach 30 Tagen gelöscht. Widgets ändern sich nur noch über `/sync`. Job-Grenze pro Nutzer sicher bei parallelen Anfragen.
- [x] **Test-Endpunkte (R2-M7).** Push- und Trigger-Routen nur mit `DEV_ENDPOINTS=1` und nie in Produktion. Dabei gefunden: `DEV_OAUTH` ging auch in Produktion; jetzt nicht mehr.
- [x] **KI-Kosten (R2-M8).** Notschalter `AI_ENABLED` und ein Tages-Budget für alle Nutzer zusammen (`AI_GLOBAL_DAILY_TOKEN_BUDGET`).
- [x] **Login (R2-L2, R2-L3).** Gleiche Antwortzeit für unbekannte E-Mails; Passwort höchstens 72 Byte; die App speichert das Refresh-Token zuerst.
- [x] **Aufgeräumt (R2-L5).** Unbenutzte Prüfungen, DuckDuckGo-Suche, OpenWeatherMap, `/widgets/available`, Vorlagen-Endpunkte. Dabei gefunden: Die Routen-Funktion schickte keine Koordinaten an OSRM und schlug immer fehl.
- [x] **Doku und CI (R2-M10, R2-M11, R2-L10, R2-L11).** `openapi.json` aktuell und per Test geprüft; README mit Reverse-Proxy und allen neuen Umgebungsvariablen; CI nur mit Leserechten.
- [x] **CI grün.** Lauf 47692648588 auf Commit `39580e2`: alle 6 Jobs bestanden (Analyse, Flutter-Tests mit Golden-Bildern, Backend auf SQLite und Postgres, E2E, Web-Build).

## L. Bewusst nicht jetzt

- **Crash-Reporting (6.6):** laut Entscheidung später.
- **Echte Push-Benachrichtigungen (L7):** braucht Konten bei FCM und APNs.
- **Cloud-KMS:** sobald das Hosting feststeht (siehe C).
- **Echte Daten-API:** wird später gebaut; der Vertrag steht dann in `docs/DATA_API.md`.
- **Kartenanbieter für Produktion (M7):** Kacheln, Geocoding und Routing.
- **Nicht im Code lösbar:** Auftragsverarbeitungsvertrag mit dem KI-Anbieter, Datenschutz-Folgenabschätzung, HealthKit und Health Connect auf einem echten Gerät.

---

## Reihenfolge

1. B und C fertig machen, bis die Backend-Tests wieder grün sind (Pipeline, API, Tests, Migrationstest).
2. F, G, H und I: Daten-API, Quellenpflicht, KI-Sicherheit, Evals, Ergebnisse pro Ort.
3. D und E: Refresh-Tokens und Sync, jeweils Backend und App.
4. J: Flutter-Punkte 5.6, 6.3 und 3.2. 3.5 erst nach der Design-Entscheidung.
5. K: Doku, CI mit Postgres, alle Prüfungen.
