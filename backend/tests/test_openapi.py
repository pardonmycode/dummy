"""backend/openapi.json matches the routes (R2-M10)."""
import json

from generate_openapi import SPEC_FILE, render


def test_openapi_json_is_up_to_date():
    stored = json.loads(SPEC_FILE.read_text(encoding="utf-8"))
    assert stored == json.loads(render()), "Run `python generate_openapi.py` in backend/"
