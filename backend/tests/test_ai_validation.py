"""Tests for AI validation functions."""
import pytest
from app.ai.validation import (
    validate_widget_data,
    repair_json,
    WIDGET_SCHEMAS,
)


class TestWidgetValidation:
    """Tests for widget data validation against schemas."""

    def test_valid_weather_data(self):
        """Valid weather data should pass validation."""
        data = {
            "location": "San Francisco, CA",
            "current": {"temperature": 65, "condition": "Partly cloudy"},
            "sources": [{"name": "OpenWeatherMap"}]
        }
        result = validate_widget_data("weather_summary", data)
        assert result["valid"] is True

    def test_missing_required_field(self):
        """Data missing required fields should fail validation."""
        data = {"location": "San Francisco, CA"}
        result = validate_widget_data("weather_summary", data)
        assert result["valid"] is False
        assert any("current" in error for error in result["errors"])

    def test_non_dict_data(self):
        """Non-dict data should fail validation."""
        result = validate_widget_data("weather_summary", "not a dict")
        assert result["valid"] is False

    def test_unknown_widget_id(self):
        """Unknown widget ID should pass validation (no schema)."""
        data = {"anything": "goes"}
        result = validate_widget_data("unknown_widget", data)
        assert result["valid"] is True

    def test_party_events_validation(self):
        """Party events should validate against schema."""
        data = {
            "events": [
                {
                    "name": "Tech Meetup",
                    "location": "Downtown SF",
                    "start": "2025-01-15T18:00:00Z"
                }
            ],
            "sources": [{"name": "Eventbrite"}]
        }
        result = validate_widget_data("party_recommendations", data)
        assert result["valid"] is True


class TestJSONRepair:
    """Tests for JSON repair functionality."""

    def test_valid_json(self):
        """Valid JSON should parse correctly."""
        json_str = '{"name": "test", "value": 42}'
        result = repair_json(json_str)
        assert result is not None
        assert result["name"] == "test"
        assert result["value"] == 42

    def test_trailing_comma_object(self):
        """JSON with trailing comma in object should be repaired."""
        json_str = '{"name": "test", "value": 42,}'
        result = repair_json(json_str)
        assert result is not None
        assert result["name"] == "test"

    def test_trailing_comma_array(self):
        """JSON with trailing comma in array should be repaired."""
        json_str = '{"items": [1, 2, 3,]}'
        result = repair_json(json_str)
        assert result is not None
        assert len(result["items"]) == 3

    def test_whitespace_handling(self):
        """JSON with extra whitespace should be parsed."""
        json_str = '  {"name": "test"}  '
        result = repair_json(json_str)
        assert result is not None
        assert result["name"] == "test"

    def test_unparseable_text_is_not_data(self):
        """Text that is still not JSON after the repair gives None."""
        assert repair_json('this is not json at all {{{') is None
        assert repair_json('{"a": "unterminated') is None


class TestWidgetSchemas:
    """Tests for schema definitions."""

    def test_weather_schema_exists(self):
        """Weather summary schema should be defined."""
        assert "weather_summary" in WIDGET_SCHEMAS
        schema = WIDGET_SCHEMAS["weather_summary"]
        assert "required" in schema
        assert "location" in schema["required"]

    def test_party_schema_exists(self):
        """Party recommendations schema should be defined."""
        assert "party_recommendations" in WIDGET_SCHEMAS
        schema = WIDGET_SCHEMAS["party_recommendations"]
        assert "events" in schema["required"]