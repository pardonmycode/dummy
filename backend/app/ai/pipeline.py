"""The AI pipeline: prompt, tools, validation and caching for one widget.

State lives in the database (cache, daily token budget, traces), so it
survives restarts and is shared by all backend instances. Database calls
run in a worker thread (asyncio.to_thread) and never block the event loop.
"""
import asyncio
import json
import logging
from datetime import datetime, timezone
from typing import Any, Dict, List, Optional, Tuple

from app.ai import grounding, usage
from app.ai.cache import get_cached, set_cached
from app.ai.prompts import get_prompt
from app.ai.provider import get_provider
from app.ai.tools import (
    geocode, get_food_nutrition, get_news, get_route, get_tools, get_tracker_data,
    search_events,
)
from app.ai.tracing import save_trace, start_trace
from app.ai.validation import WIDGET_SCHEMAS, repair_json, validate_widget_data
from app.config import settings
from app.security import sanitize_text, validate_url

logger = logging.getLogger(__name__)

ai_killed = False  # Kill switch at runtime; AI_ENABLED=false turns AI off at start

# Frontend widget IDs that map to a backend prompt
WIDGET_ALIASES = {
    'weather': 'weather_summary',
    'parties': 'party_recommendations',
    'calories_tracker': 'calorie_tracker',
}

DEFAULT_MODEL = "gpt-4o-mini"
CACHE_SECONDS = 300
# Events change rarely; the answer is shared by all users of a city
CACHE_SECONDS_BY_WIDGET = {"party_recommendations": 1800}


def canonical_widget_id(widget_id: str) -> str:
    return WIDGET_ALIASES.get(widget_id, widget_id)


def has_ai_data(widget_id: str) -> bool:
    """True if the widget has a prompt, so the pipeline can load its data."""
    return get_prompt(canonical_widget_id(widget_id)) is not None


def no_ai_data_result() -> Dict:
    return _status_result("unavailable", "Für dieses Widget gibt es keine KI-Daten")


def determine_model(widget_id: str, user_context: Dict) -> str:
    """Pick the model configured for the widget's prompt.

    Widgets without a prompt never reach the AI (see run_widget_pipeline),
    so the cheap default only applies to prompts without a model entry.
    """
    if ai_disabled():
        return "fallback"
    prompt = get_prompt(canonical_widget_id(widget_id))
    return (prompt or {}).get("model", DEFAULT_MODEL)


def set_ai_kill_switch(enabled: bool):
    """Enable/disable AI calls entirely."""
    global ai_killed
    ai_killed = enabled


def ai_disabled() -> bool:
    return ai_killed or not settings.AI_ENABLED


def _status_result(status: str, message: str) -> Dict:
    # Same shape as build_widget_json: "unavailable" has empty data,
    # an error carries a message the app can show.
    return {
        "schemaVersion": 1,
        "data": {"error": message} if status == "error" else {},
        "sources": [],
        "generatedAt": datetime.now(timezone.utc).isoformat(),
        "status": status,
    }


def is_valid_result(result: Any) -> bool:
    """True when the result holds real widget data that may be stored.

    Errors and "unavailable" results must never replace the last valid
    data a widget has.
    """
    return (
        isinstance(result, dict)
        and result.get("status") == "ok"
        and isinstance(result.get("data"), dict)
    )


async def _emit(on_progress, status: str, data: Dict):
    """Send a progress event. Works with sync and async callbacks."""
    if on_progress is None:
        return
    outcome = on_progress(status, data)
    if asyncio.iscoroutine(outcome):
        await outcome


RETRY_INSTRUCTION = (
    "Die Antwort war kein gültiges JSON-Objekt nach dem Schema. "
    "Antworte jetzt nur mit dem JSON-Objekt."
)


def _retry_instruction(errors: List[str]) -> str:
    if not errors:
        return RETRY_INSTRUCTION
    return (
        RETRY_INSTRUCTION
        + " Fehler: " + "; ".join(errors[:5])
        + ". Nutze nur Daten aus den Werkzeug-Ergebnissen."
    )


def _output_instruction(canonical_id: str) -> str:
    """Tell the model to answer with the JSON object the widget expects."""
    schema = WIDGET_SCHEMAS.get(canonical_id)
    text = (
        "Antworte ausschließlich mit einem JSON-Objekt, ohne Text davor oder danach."
    )
    if schema:
        text += " Es muss diesem JSON-Schema entsprechen: " + json.dumps(schema, ensure_ascii=False)
    return text + " " + grounding.SYSTEM_TOOL_RULE


class _Run:
    """What one pipeline run has used so far."""

    def __init__(self):
        self.tokens = 0
        self.status = "error"


async def run_widget_pipeline(widget_id: str, user_context: Dict, location: Optional[str] = None, force_refresh: bool = False, on_progress=None) -> Dict:
    """
    Run the complete AI pipeline for a widget.

    on_progress: Optional callback(status, data), sync or async, for streaming updates.

    Returns the widget JSON structure. Its status is "ok" only when the
    data passed validation; see is_valid_result().
    """
    user_id = user_context.get("user_id", 0)
    trace = start_trace(user_id, widget_id)
    run = _Run()
    await _emit(on_progress, "loading", {"widget_id": widget_id})
    try:
        result = await _run_pipeline(widget_id, user_id, user_context, location,
                                     force_refresh, on_progress, trace, run)
        run.status = result.get("status", "error")
        return result
    except Exception as e:
        trace.step("pipeline_error", {"error": type(e).__name__})
        logger.exception("Pipeline failed for %s", widget_id)
        return _status_result("error", "Interner Fehler beim Laden der Daten")
    finally:
        try:
            await asyncio.to_thread(save_trace, trace, run.status, run.tokens)
        except Exception:
            logger.exception("Could not save the trace of %s", widget_id)


async def _run_pipeline(widget_id, user_id, user_context, location, force_refresh, on_progress, trace, run) -> Dict:
    canonical_id = canonical_widget_id(widget_id)

    if ai_disabled():
        trace.step("kill_switch")
        return _status_result("error", "AI-Dienst derzeit inaktiv")

    # Widgets without a prompt have no AI data source. Don't spend
    # tokens on a generic prompt for them.
    prompt_config = get_prompt(canonical_id)
    if prompt_config is None:
        trace.step("no_prompt", {"widget_id": widget_id})
        return no_ai_data_result()

    if user_id:
        used = await asyncio.to_thread(usage.budget_exceeded, user_id)
        if used is not None:
            trace.step("budget_exceeded", {"used": used})
            return _status_result(
                "error", f"Tages-Budget für KI-Anfragen aufgebraucht ({used}/{usage.daily_budget()})",
            )
    # All users together: a cap on the daily cost (R2-M8)
    used_by_all = await asyncio.to_thread(usage.global_budget_exceeded)
    if used_by_all is not None:
        trace.step("global_budget_exceeded", {"used": used_by_all})
        logger.warning("The global daily AI budget is used up (%d tokens)", used_by_all)
        return _status_result("error", "KI-Dienst für heute ausgelastet, bitte morgen erneut versuchen")

    model = determine_model(widget_id, user_context)

    cache_key_params = {"location": location, "user_id": user_id}
    if not force_refresh:
        await _emit(on_progress, "checking_cache", {"widget_id": widget_id})
        cached = await asyncio.to_thread(get_cached, widget_id, cache_key_params)
        if cached:
            trace.step("cache_hit")
            run.status = "cache_hit"
            return cached

    provider = get_provider()
    messages = [
        {"role": "system", "content": prompt_config["system"] + "\n\n" + _output_instruction(canonical_id)},
    ]
    user_msg = build_user_message(widget_id, user_context, location)
    messages.append({"role": "user", "content": user_msg})
    # Traces must not contain personal data such as tracker values
    trace.step("messages", {"user_message_chars": len(user_msg)})
    tools = get_tools(prompt_config.get("tools", []))
    context = {"user_id": user_id, "location": location}

    await _emit(on_progress, "calling_ai", {"widget_id": widget_id, "model": model})
    try:
        result = await call_with_tools(provider, messages, tools, model=model, context=context)
    except Exception as e:
        trace.step("error", {"error": type(e).__name__})
        logger.warning("AI call failed for %s: %s", widget_id, e)
        return _status_result("error", "KI-Anfrage fehlgeschlagen")
    await _record_tokens(user_id, result, trace, run)

    await _emit(on_progress, "processing", {"widget_id": widget_id})
    tool_results = list(result.get("tool_results", []))
    widget_json, errors = _build(widget_id, result, tool_results)

    # One retry if the answer was not valid JSON for the widget
    if widget_json["status"] in ("invalid", "unavailable") and result.get("content"):
        trace.step("retry_invalid_output", {"status": widget_json["status"], "errors": len(errors)})
        messages.append({"role": "assistant", "content": result["content"]})
        messages.append({"role": "user", "content": _retry_instruction(errors)})
        try:
            retry = await call_with_tools(provider, messages, tools, model=model, context=context)
        except Exception as e:
            trace.step("retry_error", {"error": type(e).__name__})
        else:
            await _record_tokens(user_id, retry, trace, run)
            tool_results += retry.get("tool_results", [])
            widget_json, errors = _build(widget_id, retry, tool_results)

    if errors:
        trace.step("validation_failed", {"errors": errors[:5]})

    # Cache only valid data, so a failed answer is retried next time
    if is_valid_result(widget_json):
        ttl = CACHE_SECONDS_BY_WIDGET.get(canonical_id, CACHE_SECONDS)
        await asyncio.to_thread(set_cached, widget_id, cache_key_params, widget_json, ttl)
    return widget_json


async def _record_tokens(user_id: int, result: Dict, trace, run: _Run) -> None:
    tokens = result.get("tokens_used", 0) or 0
    run.tokens += tokens
    trace.step("ai_response", {"tokens": tokens, "tool_calls": len(result.get("tool_results", []))})
    if user_id:
        await asyncio.to_thread(usage.add_usage, user_id, tokens)


async def call_with_tools(provider, messages, tools, model: Optional[str] = None, max_iterations: int = 3,
                          context: Optional[Dict] = None) -> Dict:
    """
    Call the AI and run the tools it asks for, until it answers without
    tool calls. Each round adds the assistant's tool calls and then one
    "tool" message per call, as the OpenAI API requires. Tool results are
    passed as data (see grounding.tool_message) and returned in
    "tool_results" for the source checks.
    """
    total_tokens = 0
    tool_results: List[Dict] = []
    offered = {(tool.get("function") or {}).get("name") for tool in tools or []}
    for _ in range(max_iterations):
        response = await asyncio.wait_for(
            provider.chat(messages, model=model, tools=tools or None, json_output=True),
            timeout=60,
        )
        total_tokens += response.tokens_used or 0

        if not response.tool_calls:
            return {"content": response.content, "sources": response.sources,
                    "tokens_used": total_tokens, "tool_results": tool_results}

        messages.append({
            "role": "assistant",
            "content": response.content or None,
            "tool_calls": [
                {
                    "id": call["id"],
                    "type": "function",
                    "function": {
                        "name": call["name"],
                        "arguments": json.dumps(call.get("arguments", {})),
                    },
                }
                for call in response.tool_calls
            ],
        })
        for tool_call in response.tool_calls:
            tool_name = tool_call["name"]
            if tool_name in offered:
                result = await execute_tool(tool_name, tool_call.get("arguments", {}), context or {})
            else:
                # The model may only use the tools of its widget (R2-M4)
                logger.warning("The model asked for a tool it was not offered: %s", tool_name)
                result = {"error": f"Tool not available: {tool_name}"}
            tool_results.append({"name": tool_name, "result": result})
            messages.append({
                "role": "tool",
                "tool_call_id": tool_call["id"],
                "content": json.dumps(grounding.tool_message(tool_name, result), ensure_ascii=False),
            })

    # No final answer: build_widget_json reports this as "unavailable"
    return {"content": "", "sources": [], "tokens_used": total_tokens, "tool_results": tool_results}


async def execute_tool(tool_name: str, args: Dict, context: Optional[Dict] = None) -> Dict:
    """Execute a tool and return its result. `context` holds the user ID."""
    context = context or {}
    try:
        if tool_name == "get_weather":
            return await get_weather(args.get("city", ""))
        elif tool_name == "geocode":
            return await geocode(args.get("address", ""))
        elif tool_name == "get_route":
            return await get_route(args.get("from", ""), args.get("to", ""), args.get("mode", "car"))
        elif tool_name == "search_events":
            return await search_events(args.get("city", ""), args.get("date"), args.get("type"))
        elif tool_name == "get_tracker_data":
            return await get_tracker_data(context.get("user_id"), args.get("type"))
        elif tool_name == "get_food_nutrition":
            return await get_food_nutrition(args.get("food", ""), args.get("amount_g", 100))
        elif tool_name == "get_calendar_events":
            # The calendar lives on the device; the backend has no access to it
            return {"events": [], "message": "No calendar data available"}
        elif tool_name == "get_news":
            return await get_news(args.get("topic", ""), args.get("language", "de"))
        else:
            return {"error": f"Unknown tool: {tool_name}"}
    except Exception as e:
        logger.error("Tool execution failed: %s - %s", tool_name, type(e).__name__)
        return {"error": "Tool failed"}


async def get_weather(city: str) -> Dict:
    """Current weather and forecast from Open-Meteo, the same source as
    GET /api/widgets/weather/data. Never made up: without data the tool
    returns an error and the widget shows no weather (R2-M5)."""
    from app import weather

    city = sanitize_text(city).strip()
    if not city:
        return {"error": "No city given"}
    try:
        data = await weather.get_weather_data(city)
    except weather.LocationNotFound:
        return {"error": f"Unknown location: {city}"}
    except weather.WeatherError:
        return {"error": "Weather service not available"}
    return {
        "city": data["location"],
        "temperature": data["temperature"],
        "condition": data["condition"],
        "hourly": data["hourly"],
        "daily": data["daily"],
        "sources": [{"name": "Open-Meteo", "url": "https://open-meteo.com"}],
    }


def build_user_message(widget_id: str, user_context: Dict, location: Optional[str]) -> str:
    """Build the user message for the AI with security sanitization."""
    canonical_id = canonical_widget_id(widget_id)

    if canonical_id == "weather_summary":
        loc = sanitize_text(location or user_context.get('location', 'Berlin'))
        return f"Wetter in {loc} bitte."
    elif canonical_id == "party_recommendations":
        loc = sanitize_text(location or user_context.get('location', 'Berlin'))
        return f"Partys in {loc} heute Abend."
    elif canonical_id == "health_insights":
        return "Gib mir Einsichten zu meinen Tracker-Daten der letzten Woche."
    elif canonical_id == "meal_suggestions":
        goals = user_context.get('goals', {})
        goals_json = json.dumps(goals)
        if len(goals_json) >= 5000:
            goals_json = goals_json[:5000] + "..."
        return f"Mahlzeitvorschläge für meine Ziele: {goals_json}"
    else:
        return "Aktualisiere deine Daten."


def _validated_sources(sources: List) -> List[Dict]:
    """Sources as `{"name", "url"}` objects, at most 5."""
    validated = []
    for source in sources if isinstance(sources, list) else []:
        if isinstance(source, str) and source.startswith(("http://", "https://")) and not validate_url(source):
            logger.warning("Invalid source URL dropped")
            continue
        if isinstance(source, dict):
            entry = {key: str(source[key])[:200] for key in ("name", "url") if source.get(key)}
            if entry:
                validated.append(entry)
        elif source:
            validated.append({"name": str(source)[:200]})
    return validated[:5]


def _build(widget_id: str, result: Dict, tool_results: List[Dict]) -> Tuple[Dict, List[str]]:
    """The widget JSON and the reasons why it is not "ok" (if any)."""
    canonical_id = canonical_widget_id(widget_id)
    # The app needs an object. Plain text (such as the mock provider's reply)
    # is not widget data, so report it as unavailable instead of "ok".
    content = result.get("content", "")
    if isinstance(content, str):
        content = _parse_json_object(content)

    errors: List[str] = []
    status = "ok"
    if not isinstance(content, dict):
        status = "unavailable"
    else:
        # Links to unknown domains are removed before anything else (M10)
        content, removed = grounding.strip_disallowed_links(content)
        if removed:
            logger.warning("Removed %d link(s) to domains that are not allowed", removed)
        validation = validate_widget_data(canonical_id, content)
        errors += validation["errors"]
        schema = WIDGET_SCHEMAS.get(canonical_id)
        errors += grounding.check_sources(schema, content)
        if canonical_id == "party_recommendations" and not errors:
            content, grounding_errors = grounding.ground_events(content, tool_results)
            errors += grounding_errors
        if errors:
            logger.warning("Invalid data for %s: %s", widget_id, errors[:5])
            status = "invalid"

    # The tile shows the sources of the envelope. Models name them in the
    # data (the schema asks for it there), after the link filter above.
    sources = result.get("sources") or []
    if status == "ok" and not sources:
        sources = content.get("sources") or []
    return {
        "schemaVersion": 1,
        "data": content if status == "ok" else {},
        "sources": _validated_sources(sources),
        "generatedAt": datetime.now(timezone.utc).isoformat(),
        "expiresAt": None,
        "status": status,
    }, errors


def build_widget_json(widget_id: str, result: Dict, prompt_config: Optional[Dict] = None) -> Dict:
    """Build the final widget JSON (validated, sources checked, links filtered)."""
    return _build(widget_id, result, result.get("tool_results", []))[0]


def _parse_json_object(text: str) -> Optional[Dict]:
    """Parse the model's answer. Small slips such as trailing commas are repaired."""
    try:
        value = json.loads(text)
    except json.JSONDecodeError:
        value = repair_json(text)
    return value if isinstance(value, dict) else None


def get_token_usage(user_id: int) -> Dict:
    """Tokens and requests of the user today."""
    return usage.get_token_usage(user_id)


def reset_token_usage(user_id: int):
    usage.reset_token_usage(user_id)
