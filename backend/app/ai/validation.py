import json
from typing import Dict, Any, Optional

# Widget schema definitions
WIDGET_SCHEMAS: Dict[str, Dict] = {
    "weather_summary": {
        "type": "object",
        "required": ["location", "current", "sources"],
        "properties": {
            "location": {"type": "string"},
            "current": {
                "type": "object",
                "required": ["temperature", "condition"],
                "properties": {
                    "temperature": {"type": "number"},
                    "feelsLike": {"type": "number"},
                    "condition": {"type": "string"},
                    "humidity": {"type": "number"},
                    "windSpeed": {"type": "number"}
                }
            },
            "sources": {"type": "array"}
        }
    },
    "party_recommendations": {
        "type": "object",
        "required": ["events", "sources"],
        "properties": {
            "events": {
                "type": "array",
                "items": {
                    "type": "object",
                    "required": ["name", "location", "start"],
                    "properties": {
                        "name": {"type": "string"},
                        "location": {"type": "string"},
                        "coordinates": {"type": "object"},
                        "start": {"type": "string"},
                        "end": {"type": "string"},
                        "genre": {"type": "string"},
                        "price": {"type": "string"},
                        "link": {"type": "string"},
                        "source": {"type": "string"},
                        "confidence": {"type": "number"}
                    }
                }
            },
            "sources": {"type": "array"}
        }
    }
}

_TYPES = {
    "object": dict, "array": list, "string": str,
    "number": (int, float), "integer": int, "boolean": bool,
}


def _check(schema: Dict, value: Any, path: str, errors: list) -> None:
    """Check type, required fields, properties and list items, recursively."""
    expected = schema.get("type")
    if expected in _TYPES:
        is_number = expected in ("number", "integer")
        if not isinstance(value, _TYPES[expected]) or (is_number and isinstance(value, bool)):
            errors.append(f"{path or 'data'}: expected {expected}")
            return
    if isinstance(value, dict):
        prefix = f"{path}." if path else ""
        for field in schema.get("required", []):
            if field not in value:
                errors.append(f"Missing required field: {prefix}{field}")
        for name, child in schema.get("properties", {}).items():
            if value.get(name) is not None:
                _check(child, value[name], prefix + name, errors)
    if isinstance(value, list) and "items" in schema:
        for index, item in enumerate(value[:100]):
            _check(schema["items"], item, f"{path}[{index}]", errors)


def validate_widget_data(widget_id: str, data: Any) -> Dict:
    """Validate widget data against its schema (types, required fields, list items)."""
    if not isinstance(data, dict):
        return {"valid": False, "errors": ["Data must be a JSON object"]}
    schema = WIDGET_SCHEMAS.get(widget_id)
    if not schema:
        return {"valid": True, "errors": []}
    errors: list = []
    _check(schema, data, "", errors)
    return {"valid": not errors, "errors": errors}

def repair_json(text: str) -> Optional[Dict]:
    """Try to repair malformed JSON."""
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        # Try to fix common issues
        fixed = text.strip()
        # Remove trailing commas
        import re
        fixed = re.sub(r',\s*}', '}', fixed)
        fixed = re.sub(r',\s*]', ']', fixed)
        try:
            return json.loads(fixed)
        except json.JSONDecodeError:
            # Try wrapping in quotes for string values
            try:
                return json.loads('{"data": "' + fixed.replace('"', '\\"') + '"}')
            except:
                return None

def has_sources(data: Dict) -> bool:
    """Check if data has required sources field."""
    return isinstance(data.get("sources"), list) and len(data["sources"]) > 0

import re

# Patterns indicating factual data that requires sourcing
FACTUAL_PATTERNS = [
    r'\d{1,2}\.\s+\d{1,2}\.',          # German date format (DD. MM.)
    r'\d{4}-\d{2}-\d{2}',              # ISO date
    r'\d{1,2}[:.]?\d{2}\s*(Uhr|h)',    # Time expressions
    r'\d+,\d+\s*°C',                    # Temperature
    r'\d+\s*(€|EUR|DM)',               # Prices in EUR
    r'https?://\S+',                    # URLs
    r'[-+]?[0-9]*\.?[0-9]+%?',          # Percentages/numbers
]

def contains_factual_data(text: str) -> bool:
    """Check if text contains factual data (dates, times, prices, locations, links)."""
    if not isinstance(text, str):
        return False
    for pattern in FACTUAL_PATTERNS:
        if re.search(pattern, text, re.IGNORECASE):
            return True
    return False

def validate_quellenpflicht(widget_id: str, result: Dict) -> Dict:
    """
    Enforce Quellenpflicht: check that factual data includes sources.
    
    Returns validation result with 'valid' and 'errors' keys.
    """
    errors = []
    content = result.get("content", "")
    sources = result.get("sources", [])
    
    if contains_factual_data(content):
        if not has_sources(result):
            errors.append("Faktische Daten enthalten, aber keine Quellen angegeben")
        elif not isinstance(sources, list) or len(sources) == 0:
            errors.append("Quellen-Pflicht verletzt: sources-Feld ist leer")
    
    return {"valid": len(errors) == 0, "errors": errors}