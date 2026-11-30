#!/usr/bin/env python3
"""Start the real backend for the e2e test.

Only Open-Meteo is replaced, so an outage there cannot fail the test.
Run it through tool/run_e2e.sh, which sets up a throwaway database.
"""
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "backend"))

import uvicorn  # noqa: E402

from app import weather  # noqa: E402
from app.main import app  # noqa: E402


async def fake_fetch_json(url, params):
    if url == weather.GEOCODING_URL:
        return {"results": [{"name": params["name"], "latitude": 1, "longitude": 2}]}
    return {
        "current": {"temperature_2m": 17.5, "weather_code": 3},
        "hourly": {
            "time": ["2026-01-01T10:00"],
            "temperature_2m": [17.5],
            "weather_code": [3],
        },
        "daily": {
            "time": ["2026-01-01"],
            "weather_code": [61],
            "temperature_2m_max": [19],
            "temperature_2m_min": [9],
        },
    }


weather.fetch_json = fake_fetch_json

if __name__ == "__main__":
    uvicorn.run(app, host="127.0.0.1", port=int(os.environ["E2E_PORT"]))
