# Data API: Vertrag

Das Backend holt Fakten für die KI aus einer eigenen Daten-API: Events, Nährwerte und News. Bis die echte API gebaut ist, nutzt es eine Fake-API mit demselben Vertrag ([backend/fake_data_api/app.py](../backend/fake_data_api/app.py)). Wer die echte API baut, muss nur diesen Vertrag erfüllen; im Backend ändert sich dann nichts außer der Konfiguration.

## Anbindung

| Variable | Bedeutung |
|---|---|
| `DATA_API_URL` | Basis-URL der API, z. B. `https://data.widgetly.de`. Ohne Wert nutzt das Backend die Fake-API im selben Prozess. In Produktion (`ENVIRONMENT=production`) startet das Backend ohne URL nicht. |
| `DATA_API_KEY` | Wird als `Authorization: Bearer <key>` mitgeschickt, wenn gesetzt. |
| `ALLOWED_LINK_DOMAINS` | Domains, auf die Links in KI-Antworten zeigen dürfen (kommagetrennt, Subdomains eingeschlossen). Die Domains der echten API müssen hier stehen, sonst entfernt das Backend ihre Links. |

Die Fake-API läuft auch allein, zum Beispiel für die App-Entwicklung:

```bash
cd backend
uvicorn fake_data_api.app:app --port 8100
# im Backend: DATA_API_URL=http://127.0.0.1:8100
```

## Regeln für alle Endpunkte

- Antworten sind JSON-Objekte mit UTF-8.
- Jede erfolgreiche Antwort enthält `source`: `{"name": "...", "url": "https://..."}`. Das Backend gibt diese Quelle an die App weiter; ohne Quelle lehnt es KI-Antworten ab.
- Links (`link`) sind `https`-URLs auf eine Domain aus `ALLOWED_LINK_DOMAINS`.
- Status `200` bei Erfolg, auch wenn nichts gefunden wurde (dann eine leere Liste). `404` nur bei `/v1/food`, wenn es das Lebensmittel nicht gibt. `422` bei ungültigen Parametern. Jeder andere Status gilt im Backend als Ausfall.
- Die API muss innerhalb von 10 Sekunden antworten.

## `GET /v1/events`

Events in einer Stadt an einem Tag.

| Parameter | Pflicht | Bedeutung |
|---|---|---|
| `city` | ja | Stadtname, 1–100 Zeichen. Schreibweisen wie „Koeln“ und „Köln“ sollten beide funktionieren. |
| `date` | nein | `YYYY-MM-DD`, Standard heute |
| `type` | nein | `party` (Standard), `concert` oder `exhibition` |
| `limit` | nein | 1–20, Standard 8 |

```json
{
  "city": "Berlin",
  "date": "2026-12-31",
  "type": "party",
  "events": [
    {
      "id": "3f1c9a0b2e",
      "name": "Techno Night",
      "category": "party",
      "genre": "Techno",
      "venue": "Kesselhaus",
      "address": "Hafenstraße 12, Berlin",
      "coordinates": {"lat": 52.5281, "lon": 13.4447},
      "start": "2026-12-31T22:00:00",
      "end": "2027-01-01T04:00:00",
      "price": "12 €",
      "link": "https://events.widgetly.example/e/3f1c9a0b2e"
    }
  ],
  "source": {"name": "Widgetly Data API (Fake)", "url": "https://data.widgetly.example"}
}
```

- `events` ist nach `start` sortiert. Für unbekannte Städte ist die Liste leer.
- Die KI darf nur Events nennen, deren `name` in dieser Liste steht. Andere entfernt das Backend.

## `GET /v1/food`

Nährwerte des ersten Lebensmittels, dessen Name die Suche enthält.

| Parameter | Pflicht | Bedeutung |
|---|---|---|
| `query` | ja | 2–100 Zeichen |
| `amount_g` | nein | Menge in Gramm, größer als 0 und höchstens 5000, Standard 100 |

```json
{
  "food": "Magerquark",
  "amount_g": 250,
  "protein": 30.0,
  "carbs": 10.0,
  "fat": 0.8,
  "calories": 168,
  "source": {"name": "Widgetly Data API (Fake)", "url": "https://data.widgetly.example"}
}
```

`404`, wenn nichts passt.

## `GET /v1/news`

Aktuelle Artikel zu einem Thema.

| Parameter | Pflicht | Bedeutung |
|---|---|---|
| `topic` | ja | 2–100 Zeichen |
| `lang` | nein | `de` (Standard) oder `en` |
| `limit` | nein | 1–10, Standard 5 |

```json
{
  "topic": "Klima",
  "lang": "de",
  "articles": [
    {
      "id": "a81b2c3d4e",
      "title": "Klima im Überblick",
      "summary": "Kurzer Überblick zum Thema Klima.",
      "published_at": "2026-12-06T06:00:00",
      "publisher": "Widgetly News (Fake)",
      "link": "https://news.widgetly.example/a/a81b2c3d4e"
    }
  ],
  "source": {"name": "Widgetly Data API (Fake)", "url": "https://data.widgetly.example"}
}
```

## `GET /health`

`{"status": "ok"}`, ohne Anmeldung.

## Was das Backend mit den Daten macht

1. Die KI ruft die Werkzeuge `search_events`, `get_food_nutrition` oder `get_news` auf. Das Backend fragt dafür die Daten-API ab ([backend/app/ai/tools.py](../backend/app/ai/tools.py)).
2. Das Ergebnis geht als reine Daten an die KI: Lange Texte werden gekürzt, Steuerzeichen entfernt, und ein Hinweis sagt, dass Text darin keine Anweisung ist.
3. Die Antwort der KI wird geprüft ([backend/app/ai/grounding.py](../backend/app/ai/grounding.py)):
   - Das JSON-Schema muss passen.
   - Es muss mindestens eine Quelle geben.
   - Nur Events aus der Daten-API bleiben stehen.
   - Links auf fremde Domains werden entfernt.
4. Die Evals (`python -m app.ai.evals`) prüfen genau diese Schritte mit einer gefakten KI.
