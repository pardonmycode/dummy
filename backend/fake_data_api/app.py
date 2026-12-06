"""Fake Data API: events, food and news until the real API exists.

The backend calls it like the real one (app/data_api.py): over HTTP when
DATA_API_URL is set, otherwise in-process. The real API has to implement
the same contract (docs/DATA_API.md). Run it on its own with:

    uvicorn fake_data_api.app:app --port 8100

All answers are made up but deterministic: the same city and date always
give the same events, so tests and evals can rely on them.
"""
import hashlib
import random
from datetime import date, datetime, time, timedelta
from typing import Dict, List, Optional

from fastapi import FastAPI, HTTPException, Query

app = FastAPI(title="Widgetly Data API (Fake)", version="1.0.0")

SOURCE = {"name": "Widgetly Data API (Fake)", "url": "https://data.widgetly.example"}
EVENTS_URL = "https://events.widgetly.example/e/"
NEWS_URL = "https://news.widgetly.example/a/"

CITIES = {
    "berlin": ("Berlin", 52.520, 13.405),
    "hamburg": ("Hamburg", 53.551, 9.993),
    "münchen": ("München", 48.137, 11.575),
    "köln": ("Köln", 50.938, 6.960),
    "frankfurt": ("Frankfurt am Main", 50.110, 8.682),
    "frankfurt am main": ("Frankfurt am Main", 50.110, 8.682),
    "stuttgart": ("Stuttgart", 48.776, 9.183),
    "düsseldorf": ("Düsseldorf", 51.227, 6.773),
    "leipzig": ("Leipzig", 51.340, 12.375),
    "dresden": ("Dresden", 51.051, 13.738),
    "hannover": ("Hannover", 52.376, 9.732),
    "nürnberg": ("Nürnberg", 49.452, 11.077),
    "bremen": ("Bremen", 53.079, 8.802),
    "dortmund": ("Dortmund", 51.514, 7.468),
    "essen": ("Essen", 51.456, 7.012),
    "münster": ("Münster", 51.961, 7.626),
}
_SPELLINGS = {"ue": "ü", "oe": "ö", "ae": "ä"}

GENRES = ["Techno", "House", "Hip-Hop", "80er & 90er", "Indie", "Latin", "Drum & Bass", "Pop"]
VENUES = ["Kesselhaus", "Halle am Fluss", "Bar Nordlicht", "Werkstatt 7", "Dachgarten",
          "Kulturbunker", "Alte Börse", "Hafenkante", "Club Tiefgang", "Lichthof"]
STREETS = ["Hafenstraße", "Gartenweg", "Am Markt", "Industriestraße", "Lindenallee",
           "Bahnhofstraße", "Uferweg", "Schillerplatz"]
NAMES = {
    "party": ["{genre} Night", "{genre} Club", "Late Night {genre}", "{genre} Rooftop", "{genre} Warehouse"],
    "concert": ["{genre} live", "Konzert: {genre} Abend", "{genre} Session"],
    "exhibition": ["Ausstellung: Licht & {genre}", "Kunstnacht {genre}", "Galerie-Abend {genre}"],
}

FOODS = {
    # name: protein, carbs, fat, calories per 100 g
    "Haferflocken": (13.5, 58.7, 7.0, 372),
    "Magerquark": (12.0, 4.0, 0.3, 67),
    "Hähnchenbrust": (23.0, 0.0, 1.5, 110),
    "Reis, gekocht": (2.7, 28.0, 0.3, 130),
    "Vollkornbrot": (7.5, 41.0, 1.5, 215),
    "Banane": (1.1, 20.0, 0.2, 89),
    "Apfel": (0.3, 11.4, 0.2, 52),
    "Ei": (12.6, 0.7, 9.5, 143),
    "Lachs": (20.0, 0.0, 13.0, 206),
    "Linsen, gekocht": (9.0, 17.0, 0.4, 116),
    "Tofu": (15.0, 2.0, 8.0, 144),
    "Mandeln": (21.0, 9.0, 50.0, 579),
    "Joghurt 1,5 %": (3.5, 4.1, 1.5, 46),
    "Kartoffeln": (2.0, 15.0, 0.1, 72),
    "Brokkoli": (2.8, 2.7, 0.4, 34),
    "Nudeln, gekocht": (5.0, 30.0, 0.9, 150),
    "Gouda": (25.0, 0.0, 29.0, 356),
    "Milch 1,5 %": (3.4, 4.8, 1.5, 47),
}

NEWS_TEMPLATES = [
    "{topic}: Was diese Woche wichtig ist",
    "Neue Zahlen zu {topic}",
    "{topic} im Überblick",
    "Fünf Fragen zu {topic}",
    "Wie {topic} den Alltag verändert",
]


def _rng(*parts: str) -> random.Random:
    seed = hashlib.sha256("|".join(parts).encode()).hexdigest()
    return random.Random(int(seed[:16], 16))


def _city(name: str):
    key = name.strip().lower()
    for plain, umlaut in _SPELLINGS.items():
        if key not in CITIES:
            key = key.replace(plain, umlaut)
    return CITIES.get(key)


def _date(value: Optional[str]) -> date:
    if not value:
        return date.today()
    try:
        return date.fromisoformat(value)
    except ValueError:
        raise HTTPException(status_code=422, detail="date must be YYYY-MM-DD")


@app.get("/health")
def health() -> Dict:
    return {"status": "ok"}


@app.get("/v1/events")
def events(
    city: str = Query(..., min_length=1, max_length=100),
    date: Optional[str] = Query(None, description="YYYY-MM-DD, default today"),
    type: str = Query("party", pattern="^(party|concert|exhibition)$"),
    limit: int = Query(8, ge=1, le=20),
) -> Dict:
    """Events in a city on a day. Unknown cities have no events."""
    day = _date(date)
    found = _city(city)
    if found is None:
        return {"city": city, "date": day.isoformat(), "type": type, "events": [], "source": SOURCE}
    city_name, lat, lon = found
    rng = _rng(city_name, day.isoformat(), type)
    result: List[Dict] = []
    for index in range(rng.randint(4, 8)):
        genre = rng.choice(GENRES)
        start = datetime.combine(day, time(hour=rng.randint(19, 23), minute=rng.choice([0, 30])))
        event_id = hashlib.sha1(f"{city_name}|{day}|{type}|{index}".encode()).hexdigest()[:10]
        result.append({
            "id": event_id,
            "name": rng.choice(NAMES[type]).format(genre=genre),
            "category": type,
            "genre": genre,
            "venue": rng.choice(VENUES),
            "address": f"{rng.choice(STREETS)} {rng.randint(1, 120)}, {city_name}",
            "coordinates": {
                "lat": round(lat + rng.uniform(-0.03, 0.03), 5),
                "lon": round(lon + rng.uniform(-0.05, 0.05), 5),
            },
            "start": start.isoformat(),
            "end": (start + timedelta(hours=rng.randint(3, 6))).isoformat(),
            "price": rng.choice(["Eintritt frei", "8 €", "12 €", "15 €", "20 €"]),
            "link": EVENTS_URL + event_id,
        })
    result.sort(key=lambda event: event["start"])
    return {"city": city_name, "date": day.isoformat(), "type": type,
            "events": result[:limit], "source": SOURCE}


@app.get("/v1/food")
def food(
    query: str = Query(..., min_length=2, max_length=100),
    amount_g: float = Query(100, gt=0, le=5000),
) -> Dict:
    """Nutrition facts of the first food whose name contains the query."""
    needle = query.strip().lower()
    for name, (protein, carbs, fat, calories) in FOODS.items():
        if needle in name.lower():
            factor = amount_g / 100
            return {
                "food": name,
                "amount_g": amount_g,
                "protein": round(protein * factor, 1),
                "carbs": round(carbs * factor, 1),
                "fat": round(fat * factor, 1),
                "calories": round(calories * factor),
                "source": SOURCE,
            }
    raise HTTPException(status_code=404, detail="Food not found")


@app.get("/v1/news")
def news(
    topic: str = Query(..., min_length=2, max_length=100),
    lang: str = Query("de", pattern="^(de|en)$"),
    limit: int = Query(5, ge=1, le=10),
) -> Dict:
    """Recent articles on a topic."""
    today = date.today()
    rng = _rng(topic.strip().lower(), today.isoformat(), lang)
    articles = []
    for index, template in enumerate(rng.sample(NEWS_TEMPLATES, k=min(limit, len(NEWS_TEMPLATES)))):
        article_id = hashlib.sha1(f"{topic}|{today}|{index}".encode()).hexdigest()[:10]
        articles.append({
            "id": article_id,
            "title": template.format(topic=topic.strip()),
            "summary": f"Kurzer Überblick zum Thema {topic.strip()}.",
            "published_at": datetime.combine(today, time(hour=6 + index)).isoformat(),
            "publisher": "Widgetly News (Fake)",
            "link": NEWS_URL + article_id,
        })
    return {"topic": topic, "lang": lang, "articles": articles, "source": SOURCE}
