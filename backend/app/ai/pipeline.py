import json
import asyncio
import logging
from typing import Dict, List, Any, Optional

logger = logging.getLogger(__name__)
from app.ai.provider import get_provider, AIResponse
from app.ai.prompts import get_prompt
from app.ai.tools import get_tools, web_search, geocode, get_route, search_events
from app.ai.cache import get_cached, set_cached
from app.ai.validation import WIDGET_SCHEMAS, validate_widget_data, repair_json, validate_quellenpflicht
from app.ai.tracing import start_trace, add_trace_step, complete_trace
from app.security import sanitize_text, validate_url, validate_location_precision, encrypt_data, decrypt_data
from datetime import datetime, timezone

# Token and cost tracking (protected by lock for thread safety)
token_usage: Dict[int, Dict] = {}
_token_usage_lock = asyncio.Lock()

# Budget limits (tokens per user)
USER_TOKEN_BUDGET = 50000
ai_killed = False  # Kill-switch flag

def _evict_old_token_usage():
    """Evict oldest token_usage entries when over 1000."""
    if len(token_usage) > 1000:
        # Remove oldest entries (first 100 inserted)
        keys_to_remove = list(token_usage.keys())[:100]
        for key in keys_to_remove:
            del token_usage[key]

# Frontend widget IDs that map to a backend prompt
WIDGET_ALIASES = {
    'weather': 'weather_summary',
    'parties': 'party_recommendations',
    'calories_tracker': 'calorie_tracker',
}

DEFAULT_MODEL = "gpt-4o-mini"


def canonical_widget_id(widget_id: str) -> str:
    return WIDGET_ALIASES.get(widget_id, widget_id)


def determine_model(widget_id: str, user_context: Dict) -> str:
    """Pick the model configured for the widget's prompt.

    Widgets without a prompt never reach the AI (see run_widget_pipeline),
    so the cheap default only applies to prompts without a model entry.
    """
    if ai_killed:
        return "fallback"
    prompt = get_prompt(canonical_widget_id(widget_id))
    return (prompt or {}).get("model", DEFAULT_MODEL)


def set_ai_kill_switch(enabled: bool):
    """Enable/disable AI calls entirely."""
    global ai_killed
    ai_killed = enabled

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


def _output_instruction(canonical_id: str) -> str:
    """Tell the model to answer with the JSON object the widget expects."""
    schema = WIDGET_SCHEMAS.get(canonical_id)
    text = (
        "Antworte ausschließlich mit einem JSON-Objekt, ohne Text davor oder danach."
    )
    if schema:
        text += " Es muss diesem JSON-Schema entsprechen: " + json.dumps(schema, ensure_ascii=False)
    return text


async def run_widget_pipeline(widget_id: str, user_context: Dict, location: Optional[str] = None, force_refresh: bool = False, on_progress=None) -> Dict:
    """
    Run the complete AI pipeline for a widget.
    
    on_progress: Optional callback(status, data), sync or async, for streaming updates.
    
    Returns the widget JSON structure. Its status is "ok" only when the
    data passed validation; see is_valid_result().
    """
    user_id = user_context.get("user_id", 0)
    canonical_id = canonical_widget_id(widget_id)
    
    # Start trace
    trace_id = start_trace(user_id, widget_id, None)
    tokens_used = 0
    
    await _emit(on_progress, "loading", {"widget_id": widget_id})
    
    try:
        # Kill-switch check
        if ai_killed:
            add_trace_step(trace_id, "kill_switch", {})
            return _status_result("error", "AI-Dienst derzeit inaktiv")

        # Widgets without a prompt have no AI data source. Don't spend
        # tokens on a generic prompt for them.
        prompt_config = get_prompt(canonical_id)
        if prompt_config is None:
            add_trace_step(trace_id, "no_prompt", {"widget_id": widget_id})
            return _status_result("unavailable", "Für dieses Widget gibt es keine KI-Daten")
        
        # Budget check (with lock)
        async with _token_usage_lock:
            if user_id in token_usage:
                if token_usage[user_id]["tokens"] >= USER_TOKEN_BUDGET:
                    add_trace_step(trace_id, "budget_exceeded", {"used": token_usage[user_id]["tokens"]})
                    return _status_result(
                        "error",
                        f"Token-Budget überschritten ({token_usage[user_id]['tokens']}/{USER_TOKEN_BUDGET})",
                    )
        
        # Determine model
        model = determine_model(widget_id, user_context)
        
        # Check cache
        cache_key_params = {"location": location, "user_id": user_id}
        if not force_refresh:
            await _emit(on_progress, "checking_cache", {"widget_id": widget_id})
            cached = get_cached(widget_id, cache_key_params)
            if cached:
                add_trace_step(trace_id, "cache_hit", {"widget_id": widget_id})
                complete_trace(trace_id, 0)
                return cached
        
        # Get AI provider
        provider = get_provider()
        
        # Build messages
        messages = [
            {"role": "system", "content": prompt_config["system"] + "\n\n" + _output_instruction(canonical_id)},
        ]
        
        # Add user context
        user_msg = build_user_message(widget_id, user_context, location)
        messages.append({"role": "user", "content": user_msg})
        # Traces must not contain personal data such as tracker values
        add_trace_step(trace_id, "messages", {"user_message_chars": len(user_msg)})
        
        # Get tools for this widget
        tools = get_tools(prompt_config.get("tools", []))
        
        # Call AI
        await _emit(on_progress, "calling_ai", {"widget_id": widget_id, "model": model})
        try:
            result = await call_with_tools(provider, messages, tools, model=model)
            tokens_used = result.get("tokens_used", 0)
            add_trace_step(trace_id, "ai_response", {"tokens": tokens_used})
            
            # Track token usage (with lock)
            async with _token_usage_lock:
                if user_id not in token_usage:
                    token_usage[user_id] = {"tokens": 0, "requests": 0}
                token_usage[user_id]["tokens"] += tokens_used
                token_usage[user_id]["requests"] += 1
                _evict_old_token_usage()
            
        except Exception as e:
            add_trace_step(trace_id, "error", {"error": str(e)})
            logger.warning("AI call failed for %s: %s", widget_id, e)
            return _status_result("error", "KI-Anfrage fehlgeschlagen")
        
        # Validate Quellenpflicht
        await _emit(on_progress, "processing", {"widget_id": widget_id})
        quellen_valid = validate_quellenpflicht(widget_id, result)
        if not quellen_valid["valid"]:
            add_trace_step(trace_id, "quellenpflicht_failed", {"errors": quellen_valid["errors"]})
        
        # Validate and build widget JSON
        widget_json = build_widget_json(widget_id, result, prompt_config)

        # One retry if the answer was not valid JSON for the widget
        if widget_json["status"] in ("invalid", "unavailable") and result.get("content"):
            add_trace_step(trace_id, "retry_invalid_output", {"status": widget_json["status"]})
            messages.append({"role": "assistant", "content": result["content"]})
            messages.append({"role": "user", "content": RETRY_INSTRUCTION})
            try:
                retry = await call_with_tools(provider, messages, tools, model=model)
            except Exception as e:
                add_trace_step(trace_id, "retry_error", {"error": str(e)})
            else:
                extra_tokens = retry.get("tokens_used", 0)
                tokens_used += extra_tokens
                async with _token_usage_lock:
                    token_usage[user_id]["tokens"] += extra_tokens
                    token_usage[user_id]["requests"] += 1
                result = retry
                widget_json = build_widget_json(widget_id, retry, prompt_config)
        
        # Cache only valid data, so a failed answer is retried next time
        if is_valid_result(widget_json):
            set_cached(widget_id, cache_key_params, widget_json, ttl=300)
        
        complete_trace(trace_id, tokens_used)
        return widget_json
        
    except Exception as e:
        add_trace_step(trace_id, "pipeline_error", {"error": str(e)})
        complete_trace(trace_id, 0)
        logger.exception("Pipeline failed for %s", widget_id)
        return _status_result("error", "Interner Fehler beim Laden der Daten")

async def call_with_tools(provider, messages, tools, model: Optional[str] = None, max_iterations: int = 3) -> Dict:
    """
    Call the AI and run the tools it asks for, until it answers without
    tool calls. Each round adds the assistant's tool calls and then one
    "tool" message per call, as the OpenAI API requires.
    """
    total_tokens = 0
    for i in range(max_iterations):
        response = await asyncio.wait_for(
            provider.chat(messages, model=model, tools=tools or None, json_output=True),
            timeout=60,
        )
        total_tokens += response.tokens_used or 0
        
        if not response.tool_calls:
            return {"content": response.content, "sources": response.sources, "tokens_used": total_tokens}
        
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
        # Execute tools and add results to conversation
        for tool_call in response.tool_calls:
            tool_name = tool_call["name"]
            tool_args = tool_call.get("arguments", {})
            result = await execute_tool(tool_name, tool_args)
            messages.append({
                "role": "tool",
                "tool_call_id": tool_call["id"],
                "content": json.dumps(result)
            })
    
    # No final answer: build_widget_json reports this as "unavailable"
    return {"content": "", "sources": [], "tokens_used": total_tokens}

async def execute_tool(tool_name: str, args: Dict) -> Dict:
    """Execute a tool and return its result."""
    try:
        if tool_name == "get_weather":
            return await get_weather(args.get("city", ""), args.get("country", "DE"))
        elif tool_name == "web_search":
            query = args.get("query", "")
            return await web_search(query)
        elif tool_name == "geocode":
            address = args.get("address", "")
            return await geocode(address)
        elif tool_name == "get_route":
            return await get_route(
                args.get("from", ""),
                args.get("to", ""),
                args.get("mode", "car")
            )
        elif tool_name == "search_events":
            return await search_events(
                args.get("city", ""),
                args.get("date"),
                args.get("type")
            )
        elif tool_name == "get_tracker_data":
            return {"data": [], "message": "No tracker data available"}
        elif tool_name == "get_food_nutrition":
            return {"protein": 0, "carbs": 0, "fat": 0, "calories": 0}
        elif tool_name == "get_calendar_events":
            return {"events": [], "message": "No calendar data available"}
        elif tool_name == "get_news":
            return await web_search(args.get("topic", "") + " news")
        else:
            return {"error": f"Unknown tool: {tool_name}"}
    except Exception as e:
        logger.error(f"Tool execution failed: {tool_name} - {e}")
        return {"error": str(e)}

async def get_weather(city: str, country: str) -> Dict:
    """Get weather from OpenWeatherMap API with location precision validation."""
    import httpx
    from app.config import settings
    
    # Sanitize location input
    city = sanitize_text(city)
    
    if not settings.OPENWEATHER_API_KEY:
        return {
            "city": city,
            "temperature": 20,
            "feels_like": 21,
            "condition": "Wolken",
            "humidity": 50,
            "wind_speed": 10,
            "sources": ["OpenWeatherMap (mock)"]
        }
    
    url = "https://api.openweathermap.org/data/2.5/weather"
    # Validate URL before using
    if not validate_url(url):
        raise ValueError(f"Invalid weather API URL: {url}")
    
    params = {
        "q": f"{city},{country}",
        "appid": settings.OPENWEATHER_API_KEY,
        "units": "metric",
        "lang": "de"
    }
    
    async with httpx.AsyncClient() as client:
        response = await client.get(url, params=params, timeout=10)
        if response.status_code == 200:
            data = response.json()
            return {
                "city": data.get("name", city),
                "temperature": data["main"]["temp"],
                "feels_like": data["main"].get("feels_like", data["main"]["temp"]),
                "condition": data["weather"][0]["description"],
                "humidity": data["main"].get("humidity", 0),
                "wind_speed": data["wind"].get("speed", 0),
                "sources": ["OpenWeatherMap API"]
            }
        else:
            return {"error": "Weather API error", "status_code": response.status_code}

def _sanitize_input(text: str, max_length: int = 1000) -> str:
    """Sanitize user input: escape backticks, trim, limit length."""
    if not isinstance(text, str):
        text = str(text)
    text = text.strip()
    text = text.replace("`", "\\`")
    if len(text) > max_length:
        text = text[:max_length] + "..."
    return text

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
        tracker_data = user_context.get('tracker', {})
        tracker_json = json.dumps(tracker_data)
        if len(tracker_json) >= 5000:
            tracker_json = tracker_json[:5000] + "..."
        return f"Einsichten für meine Tracker-Daten: {tracker_json}"
    elif canonical_id == "meal_suggestions":
        goals = user_context.get('goals', {})
        goals_json = json.dumps(goals)
        if len(goals_json) >= 5000:
            goals_json = goals_json[:5000] + "..."
        return f"Mahlzeitvorschläge für meine Ziele: {goals_json}"
    else:
        return "Aktualisiere deine Daten."

def build_widget_json(widget_id: str, result: Dict, prompt_config: Dict) -> Dict:
    """Build the final widget JSON structure with URL validation for sources."""
    sources = result.get("sources", [])
    validated_sources = []
    for source in sources:
        if isinstance(source, str):
            # Validate if it looks like a URL
            if source.startswith("http://") or source.startswith("https://"):
                if validate_url(source):
                    validated_sources.append(source)
                else:
                    logger.warning(f"Invalid source URL: {source}")
            else:
                validated_sources.append(source)
        else:
            validated_sources.append(source)
    
    # The app needs an object. Plain text (such as the mock provider's reply)
    # is not widget data, so report it as unavailable instead of "ok".
    content = result.get("content", "")
    if isinstance(content, str):
        content = _parse_json_object(content)
    has_data = isinstance(content, dict)

    status = "ok"
    if not has_data:
        status = "unavailable"
    else:
        validation = validate_widget_data(canonical_widget_id(widget_id), content)
        if not validation["valid"]:
            logger.warning("Invalid data for %s: %s", widget_id, validation["errors"])
            status = "invalid"

    return {
        "schemaVersion": 1,
        "data": content if status == "ok" else {},
        "sources": [
            s if isinstance(s, dict) else {"name": str(s)} for s in validated_sources
        ],
        "generatedAt": datetime.now(timezone.utc).isoformat(),
        "expiresAt": None,
        "status": status,
    }


def _parse_json_object(text: str) -> Optional[Dict]:
    """Parse the model's answer. Small slips such as trailing commas are repaired."""
    try:
        value = json.loads(text)
    except json.JSONDecodeError:
        value = repair_json(text)
        # repair_json wraps unparseable text as {"data": "<text>"}: that is not data
        if isinstance(value, dict) and list(value) == ["data"] and isinstance(value["data"], str):
            return None
    return value if isinstance(value, dict) else None

def get_token_usage(user_id: int) -> Dict:
    """Get token usage for a user."""
    return dict(token_usage.get(user_id, {"tokens": 0, "requests": 0}))

def reset_token_usage(user_id: int):
    """Reset token usage for a user."""
    if user_id in token_usage:
        del token_usage[user_id]