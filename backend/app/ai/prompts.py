from typing import Dict, List, Optional

PROMPT_REGISTRY: Dict[str, Dict] = {
    "weather_summary": {
        "version": 1,
        "model": "gpt-4o-mini",
        "system": "Du bist ein Wetter-Assistent. Gib eine kurze, freundliche deutsche Zusammenfassung des Wetters. Erwähne wichtige Dinge wie Regen, Kälte oder Hitze.",
        "tools": ["weather_api"]
    },
    "party_recommendations": {
        "version": 2,
        "model": "gpt-4o",
        "system": "Du bist ein Event-Experte. Suche mit dem Werkzeug search_events nach Partys in der Stadt des Nutzers und stelle die interessantesten vor. Nenne nur Events aus den Werkzeug-Ergebnissen, mit Namen, Ort, Beginn und Link genau wie dort angegeben.",
        "tools": ["events"]
    },
    "health_insights": {
        "version": 1,
        "model": "gpt-4o-mini",
        "system": "Du bist ein Gesundheits-Assistent. Analysiere die Tracker-Daten des Nutzers und gib hilfreiche, ermutigende Insights in Deutsch. Sei nicht zu medizinisch.",
        "tools": ["tracker_data"]
    },
    "meal_suggestions": {
        "version": 1,
        "model": "gpt-4o",
        "system": "Du bist ein Ernährungsberater. Gib Mahlzeitvorschläge basierend auf den Makro-Zielen des Nutzers. Berechnete Nährwerte müssen aus einer Lebensmitteldatenbank stammen.",
        "tools": ["food_database", "tracker_data"]
    }
}

def get_prompt(widget_id: str) -> Optional[Dict]:
    """The prompt for a widget, or None if the widget has no AI data source."""
    return PROMPT_REGISTRY.get(widget_id)