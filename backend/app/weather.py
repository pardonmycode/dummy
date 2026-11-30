"""Weather data from Open-Meteo (no API key, free for non-commercial use).

Docs: https://open-meteo.com/en/docs
"""
import time
from collections import OrderedDict
from datetime import date, datetime
from typing import Any, Dict, Tuple

import httpx

GEOCODING_URL = "https://geocoding-api.open-meteo.com/v1/search"
FORECAST_URL = "https://api.open-meteo.com/v1/forecast"

CACHE_SECONDS = 600
MAX_CACHE_ENTRIES = 500
_cache: "OrderedDict[str, Tuple[float, Dict[str, Any]]]" = OrderedDict()

WEEKDAYS = ("Mo", "Di", "Mi", "Do", "Fr", "Sa", "So")


class WeatherError(Exception):
    """The weather service failed or sent an unexpected response."""


class LocationNotFound(WeatherError):
    """The weather service does not know the location."""


def describe_weather_code(code: int) -> Tuple[str, str]:
    """Map a WMO weather code to (German text, icon name used by the app)."""
    if code == 0:
        return "Klar", "sunny"
    if code in (1, 2):
        return "Teilweise bewölkt", "partly cloudy"
    if code == 3:
        return "Bewölkt", "cloudy"
    if code in (45, 48):
        return "Nebel", "fog"
    if code in (71, 73, 75, 77, 85, 86):
        return "Schnee", "snow"
    if code in (95, 96, 99):
        return "Gewitter", "thunderstorm"
    if 51 <= code <= 67 or 80 <= code <= 82:
        return "Regen", "rain"
    return "Unbekannt", "unknown"


async def fetch_json(url: str, params: Dict[str, Any]) -> Dict[str, Any]:
    async with httpx.AsyncClient(timeout=8) as client:
        response = await client.get(url, params=params)
        response.raise_for_status()
        return response.json()


def _build(name: str, forecast: Dict[str, Any]) -> Dict[str, Any]:
    current = forecast["current"]
    hourly = forecast["hourly"]
    daily = forecast["daily"]
    condition, icon = describe_weather_code(current["weather_code"])
    return {
        "location": name,
        "temperature": current["temperature_2m"],
        "condition": condition,
        "icon": icon,
        "hourly": [
            {
                "time": datetime.fromisoformat(t).strftime("%H:%M"),
                "temp": temp,
                "icon": describe_weather_code(code)[1],
            }
            for t, temp, code in zip(
                hourly["time"], hourly["temperature_2m"], hourly["weather_code"]
            )
        ],
        "daily": [
            {
                "date": WEEKDAYS[date.fromisoformat(d).weekday()],
                "high": high,
                "low": low,
                "icon": describe_weather_code(code)[1],
            }
            for d, high, low, code in zip(
                daily["time"],
                daily["temperature_2m_max"],
                daily["temperature_2m_min"],
                daily["weather_code"],
            )
        ],
    }


async def get_weather_data(location: str) -> Dict[str, Any]:
    """Return current weather and forecast in the app's WeatherData format."""
    key = location.strip().lower()
    cached = _cache.get(key)
    if cached and time.monotonic() - cached[0] < CACHE_SECONDS:
        return cached[1]

    try:
        places = await fetch_json(
            GEOCODING_URL, {"name": location.strip(), "count": 1, "language": "de"}
        )
        if not places.get("results"):
            raise LocationNotFound(location)
        place = places["results"][0]
        forecast = await fetch_json(
            FORECAST_URL,
            {
                "latitude": place["latitude"],
                "longitude": place["longitude"],
                "current": "temperature_2m,weather_code",
                "hourly": "temperature_2m,weather_code",
                "daily": "weather_code,temperature_2m_max,temperature_2m_min",
                "forecast_hours": 6,
                "forecast_days": 7,
                "timezone": "auto",
            },
        )
        data = _build(place["name"], forecast)
    except (httpx.HTTPError, KeyError, TypeError, ValueError) as error:
        raise WeatherError(f"{type(error).__name__}: {error}") from error

    _cache[key] = (time.monotonic(), data)
    _cache.move_to_end(key)
    while len(_cache) > MAX_CACHE_ENTRIES:
        _cache.popitem(last=False)
    return data
