import json
import re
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
    """Parse JSON with small slips such as trailing commas repaired.

    Returns None when the text is still not JSON.
    """
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        fixed = re.sub(r',\s*([}\]])', r'\1', text.strip())
        try:
            return json.loads(fixed)
        except json.JSONDecodeError:
            return None
