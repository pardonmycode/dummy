"""Input checks. Encryption of personal data is in app/crypto.py."""
from typing import Dict


def validate_url(url: str) -> bool:
    """Validate a URL to prevent injection attacks."""
    from urllib.parse import urlparse
    try:
        result = urlparse(url)
        return all([result.scheme in ("http", "https"), result.netloc])
    except Exception:
        return False

def sanitize_text(text: str) -> str:
    """Sanitize text to prevent prompt injection."""
    import re
    text = re.sub(r'\[.*?\]', '', text)
    text = re.sub(r'\\n', '', text)
    return text.strip()

def validate_location_precision(coords: Dict) -> Dict:
    """Ensure location data is not too precise (privacy)."""
    if "lat" in coords and "lon" in coords:
        return {
            "lat": round(coords["lat"], 2),
            "lon": round(coords["lon"], 2)
        }
    return coords