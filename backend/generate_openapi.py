#!/usr/bin/env python3
"""Write the OpenAPI spec of the backend to backend/openapi.json.

Run after changing a route (python generate_openapi.py in backend/).
tests/test_openapi.py fails while the file is out of date.
"""
import json
from pathlib import Path

SPEC_FILE = Path(__file__).resolve().with_name("openapi.json")


def render() -> str:
    from app.main import app

    return json.dumps(app.openapi(), indent=2, ensure_ascii=False) + "\n"


if __name__ == "__main__":
    SPEC_FILE.write_text(render(), encoding="utf-8")
    print(f"OpenAPI spec generated: {SPEC_FILE.name}")
