"""Client for the Data API (events, food, news).

With DATA_API_URL set, requests go over HTTP to that API. Without it, they
go in-process to the fake (fake_data_api), through the same HTTP client
code, so switching to the real API only changes the URL. Production
refuses to start without DATA_API_URL (see app/config.py).
"""
import logging
from typing import Dict, Optional
from urllib.parse import urlparse

import httpx

from app.config import settings

logger = logging.getLogger(__name__)

FAKE_BASE_URL = "http://fake-data-api"
TIMEOUT_SECONDS = 10


class DataApiError(Exception):
    pass


def _client() -> httpx.AsyncClient:
    if settings.DATA_API_URL:
        headers = {"Authorization": f"Bearer {settings.DATA_API_KEY}"} if settings.DATA_API_KEY else {}
        return httpx.AsyncClient(base_url=settings.DATA_API_URL, headers=headers, timeout=TIMEOUT_SECONDS)
    from fake_data_api.app import app as fake_app

    return httpx.AsyncClient(transport=httpx.ASGITransport(app=fake_app),
                             base_url=FAKE_BASE_URL, timeout=TIMEOUT_SECONDS)


def is_fake() -> bool:
    return not settings.DATA_API_URL


async def _get(path: str, params: Dict) -> Optional[Dict]:
    """GET a JSON object. None for 404; DataApiError for other failures."""
    params = {key: value for key, value in params.items() if value is not None}
    try:
        async with _client() as client:
            response = await client.get(path, params=params)
    except httpx.HTTPError as error:
        raise DataApiError(f"Data API not reachable: {type(error).__name__}") from None
    if response.status_code == 404:
        return None
    if response.status_code != 200:
        raise DataApiError(f"Data API returned {response.status_code}")
    body = response.json()
    if not isinstance(body, dict):
        raise DataApiError("Data API returned no object")
    return body


async def get_events(city: str, date: Optional[str] = None, event_type: Optional[str] = None,
                     limit: int = 8) -> Dict:
    body = await _get("/v1/events", {"city": city, "date": date, "type": event_type or "party", "limit": limit})
    return body or {"city": city, "events": []}


async def get_food(query: str, amount_g: float = 100) -> Optional[Dict]:
    return await _get("/v1/food", {"query": query, "amount_g": amount_g})


async def get_news(topic: str, lang: str = "de", limit: int = 5) -> Dict:
    body = await _get("/v1/news", {"topic": topic, "lang": lang, "limit": limit})
    return body or {"topic": topic, "articles": []}


def link_allowed(url: str) -> bool:
    """True if the link points to an allowed domain (ALLOWED_LINK_DOMAINS)."""
    try:
        parsed = urlparse(url)
    except ValueError:
        return False
    host = (parsed.hostname or "").lower()
    if parsed.scheme != "https" or not host:
        return False
    return any(host == domain or host.endswith("." + domain) for domain in settings.ALLOWED_LINK_DOMAINS)
