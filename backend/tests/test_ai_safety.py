"""The model gets facts only from the tools it was offered (R2-M3, R2-M4,
R2-M5, R2-L6)."""
import asyncio

from app import weather
from app.ai import evals, grounding, pipeline
from app.ai.provider import AIResponse
from app.ai.tools import EVENTS_TOOL, WEATHER_TOOL

from conftest import FAKE_FORECAST, UNKNOWN_PLACE

BERGHAIN = {
    "name": "Techno Night", "venue": "Halle", "address": "Am Wriezener Bahnhof, Berlin",
    "start": "2026-12-06T23:00:00", "end": "2026-12-07T06:00:00", "genre": "Techno",
    "price": "20 €", "link": "https://events.widgetly.example/e/1",
    "coordinates": {"lat": 52.51, "lon": 13.44},
}
LATE = {**BERGHAIN, "venue": "Keller", "start": "2026-12-07T01:00:00",
        "link": "https://events.widgetly.example/e/2"}


def _tools(*events):
    return [{"name": "search_events", "result": {"events": list(events)}}]


# --- R2-M3: the facts of an event come from the tool ---------------------------

def test_the_tool_facts_replace_what_the_model_wrote():
    answer = {"events": [{
        "name": "techno night", "location": "Falscher Ort", "start": "2026-12-31T04:00:00",
        "price": "Eintritt frei", "genre": "Schlager", "link": "https://events.widgetly.example/e/1",
        "coordinates": {"lat": 0, "lon": 0}, "confidence": 0.9,
    }], "sources": ["x"]}
    grounded, errors = grounding.ground_events(answer, _tools(BERGHAIN))
    assert errors == []
    assert grounded["events"] == [{
        "name": "Techno Night", "location": "Halle, Am Wriezener Bahnhof, Berlin",
        "start": "2026-12-06T23:00:00", "end": "2026-12-07T06:00:00", "genre": "Techno",
        "price": "20 €", "link": "https://events.widgetly.example/e/1",
        "coordinates": {"lat": 52.51, "lon": 13.44}, "confidence": 0.9,
    }]
    assert grounded["sources"] == ["x"]


def test_a_fact_the_tool_does_not_have_is_left_out():
    sparse = {"name": "Jam", "location": "Park", "start": "2026-12-06T20:00:00"}
    answer = {"events": [{"name": "Jam", "location": "Park", "start": "2026-12-06T20:00:00",
                          "price": "5 €", "link": "https://events.widgetly.example/e/9"}]}
    grounded, _ = grounding.ground_events(answer, _tools(sparse))
    assert grounded["events"] == [sparse]


def test_events_with_the_same_name_are_told_apart_by_link_and_start():
    by_start = {"events": [{"name": "Techno Night", "location": "?", "start": "2026-12-07T01:00:00"}]}
    grounded, _ = grounding.ground_events(by_start, _tools(BERGHAIN, LATE))
    assert grounded["events"][0]["location"].startswith("Keller")

    by_link = {"events": [{"name": "Anders", "location": "?", "start": "?", "link": LATE["link"]}]}
    grounded, _ = grounding.ground_events(by_link, _tools(BERGHAIN, LATE))
    assert grounded["events"][0]["start"] == LATE["start"]


def test_each_tool_event_is_shown_once():
    twice = {"events": [{"name": "Techno Night", "location": "a", "start": BERGHAIN["start"]}] * 2}
    grounded, errors = grounding.ground_events(twice, _tools(BERGHAIN))
    assert errors == [] and len(grounded["events"]) == 1


def test_a_foreign_link_in_the_tool_data_is_removed():
    poisoned = {**BERGHAIN, "link": "https://evil.example/login"}
    answer = {"events": [{"name": "Techno Night", "location": "a", "start": "b"}]}
    grounded, _ = grounding.ground_events(answer, _tools(poisoned))
    assert "link" not in grounded["events"][0]


def test_an_event_the_tool_cannot_place_is_dropped():
    no_start = {"name": "Ohne Zeit", "venue": "Club"}
    answer = {"events": [{"name": "Ohne Zeit", "location": "Club", "start": "2026-12-06T22:00:00"}]}
    _, errors = grounding.ground_events(answer, _tools(no_start))
    assert errors


def test_no_events_is_a_valid_answer():
    grounded, errors = grounding.ground_events({"events": [], "sources": ["x"]}, _tools())
    assert grounded["events"] == [] and errors == []


# --- R2-L6: links in upper case are filtered too ---------------------------------

def test_links_in_upper_case_are_removed_from_text():
    cleaned, removed = grounding.strip_disallowed_links(
        {"note": "Tickets: HTTPS://EVIL.EXAMPLE/x und Https://evil.example/y"})
    assert removed == 2
    assert "evil" not in cleaned["note"].lower()


# --- R2-M4: only the tools of the widget run --------------------------------------

class AsksFor:
    """Asks for one tool call, then answers with an empty object."""

    def __init__(self, name, arguments):
        self.call = {"id": "call_1", "name": name, "arguments": arguments}
        self.messages = None

    async def chat(self, messages, model=None, tools=None, json_output=False):
        if not any(m.get("role") == "tool" for m in messages):
            return AIResponse(content="", model="fake", tokens_used=1, sources=[], tool_calls=[self.call])
        self.messages = messages
        return AIResponse(content="{}", model="fake", tokens_used=1, sources=[], tool_calls=[])


def test_a_tool_that_was_not_offered_does_not_run(monkeypatch):
    ran = []

    async def execute(name, args, context=None):
        ran.append(name)
        return {"lat": 1, "lon": 2}

    monkeypatch.setattr(pipeline, "execute_tool", execute)
    model = AsksFor("get_tracker_data", {})
    result = asyncio.run(pipeline.call_with_tools(model, [], [EVENTS_TOOL], context={"user_id": 1}))
    assert ran == []
    assert result["tool_results"] == [
        {"name": "get_tracker_data", "result": {"error": "Tool not available: get_tracker_data"}}
    ]


def test_an_offered_tool_runs(monkeypatch):
    ran = []

    async def execute(name, args, context=None):
        ran.append((name, args))
        return {"events": []}

    monkeypatch.setattr(pipeline, "execute_tool", execute)
    model = AsksFor("search_events", {"city": "Berlin"})
    asyncio.run(pipeline.call_with_tools(model, [], [EVENTS_TOOL]))
    assert ran == [("search_events", {"city": "Berlin"})]


# --- R2-M5: the weather tool never makes up weather ------------------------------

def test_the_weather_tool_uses_open_meteo():
    result = asyncio.run(pipeline.execute_tool("get_weather", {"city": "Hannover"}))
    assert result["city"] == "Hannover"
    assert result["temperature"] == FAKE_FORECAST["current"]["temperature_2m"]
    assert result["condition"] == "Regen"
    assert result["daily"] and result["hourly"]
    assert result["sources"] == [{"name": "Open-Meteo", "url": "https://open-meteo.com"}]


def test_the_weather_tool_reports_errors_instead_of_values(monkeypatch):
    assert "error" in asyncio.run(pipeline.execute_tool("get_weather", {"city": UNKNOWN_PLACE}))
    assert "error" in asyncio.run(pipeline.execute_tool("get_weather", {"city": " "}))

    async def broken(url, params):
        raise weather.WeatherError("down")

    weather._cache.clear()
    monkeypatch.setattr(weather, "fetch_json", broken)
    result = asyncio.run(pipeline.execute_tool("get_weather", {"city": "Hannover"}))
    assert set(result) == {"error"}


def test_the_weather_widget_shows_no_weather_when_the_service_is_down(monkeypatch):
    async def broken(url, params):
        raise weather.WeatherError("down")

    weather._cache.clear()
    monkeypatch.setattr(weather, "fetch_json", broken)
    monkeypatch.setattr(pipeline, "get_provider", lambda: evals.ScriptedModel("grounded"))
    result = asyncio.run(pipeline.run_widget_pipeline(
        "weather", {"user_id": 0}, location="Hannover", force_refresh=True))
    assert result["status"] != "ok"
    assert result["data"] == {}


def test_the_weather_widget_shows_the_real_temperature(monkeypatch):
    monkeypatch.setattr(pipeline, "get_provider", lambda: evals.ScriptedModel("grounded"))
    result = asyncio.run(pipeline.run_widget_pipeline(
        "weather", {"user_id": 0}, location="Hannover", force_refresh=True))
    assert result["status"] == "ok"
    assert result["data"]["current"]["temperature"] == FAKE_FORECAST["current"]["temperature_2m"]
    assert result["sources"] == [{"name": "Open-Meteo", "url": "https://open-meteo.com"}]
    assert WEATHER_TOOL["function"]["parameters"]["required"] == ["city"]
