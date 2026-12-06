import json
import hashlib
import time
from collections import OrderedDict
from typing import Dict, List, Any, Optional
from dataclasses import dataclass

# Simple in-memory cache with max 500 entries
cache: OrderedDict[str, Any] = OrderedDict()
MAX_CACHE_SIZE = 500

# Request batching: track in-flight requests for deduplication
pending_requests: Dict[str, Any] = {}

def get_shared_cache_key(widget_id: str, location: Optional[str] = None) -> str:
    """Generate a shared cache key (no user_id) for location-based widgets."""
    params = {"widget_id": widget_id}
    if location:
        params["location"] = location.lower().strip()
    params_str = json.dumps(params, sort_keys=True)
    return f"shared:{widget_id}:{hashlib.md5(params_str.encode()).hexdigest()}"

def get_cache_key(widget_id: str, params: Dict) -> str:
    """Generate cache key from widget ID and parameters."""
    params_str = json.dumps(params, sort_keys=True)
    return f"{widget_id}:{hashlib.md5(params_str.encode()).hexdigest()}"

# Widgets whose data depends only on the location, never on the user.
# Only these may share a cache entry between users. Everything else
# (trackers, health insights, meal suggestions...) is cached per user.
SHARED_WIDGETS = frozenset({"weather", "weather_summary"})


def _is_shared(widget_id: str) -> bool:
    return widget_id in SHARED_WIDGETS


def _read(key: str) -> Optional[Dict]:
    entry = cache.get(key)
    if entry and time.time() < entry["expires"]:
        return entry["data"]
    return None


def _write(key: str, data: Dict, ttl: int):
    now = time.time()
    cache[key] = {"data": data, "expires": now + ttl, "created": now}
    cache.move_to_end(key)


def get_cached(widget_id: str, params: Dict) -> Optional[Dict]:
    """Get cached data if not expired.

    Public widgets are looked up by location only, so users in the same
    city share one entry. All other widgets are looked up per user.
    """
    if _is_shared(widget_id):
        return _read(get_shared_cache_key(widget_id, params.get("location")))
    return _read(get_cache_key(widget_id, params))


def set_cached(widget_id: str, params: Dict, data: Dict, ttl: int = 300):
    """Cache data with TTL (shared entry for public widgets, else per user)."""
    if _is_shared(widget_id):
        _write(get_shared_cache_key(widget_id, params.get("location")), data, ttl)
    else:
        _write(get_cache_key(widget_id, params), data, ttl)

    # Evict oldest entries if over max size
    while len(cache) > MAX_CACHE_SIZE:
        cache.popitem(last=False)

def register_pending_request(widget_id: str, location: Optional[str], request_id: str):
    """Register an in-flight request for deduplication."""
    key = get_shared_cache_key(widget_id, location)
    pending_requests[key] = {
        "request_id": request_id,
        "registered_at": time.time()
    }

def get_pending_request(widget_id: str, location: Optional[str]) -> Optional[str]:
    """Check if another request for same widget/location is already in-flight."""
    key = get_shared_cache_key(widget_id, location)
    if key in pending_requests:
        entry = pending_requests[key]
        if time.time() - entry["registered_at"] < 5:  # Within 5 seconds
            return entry["request_id"]
    return None

def complete_pending_request(widget_id: str, location: Optional[str]):
    """Mark an in-flight request as complete."""
    key = get_shared_cache_key(widget_id, location)
    if key in pending_requests:
        del pending_requests[key]

def clear_cache(widget_id: Optional[str] = None):
    """Clear cache for a widget or all."""
    if widget_id:
        prefixes = (f"{widget_id}:", f"shared:{widget_id}:")
        keys_to_remove = [k for k in cache if k.startswith(prefixes)]
        for k in keys_to_remove:
            del cache[k]
    else:
        cache.clear()

def get_cache_stats():
    """Get cache statistics."""
    now = time.time()
    active = sum(1 for entry in cache.values() if now < entry["expires"])
    expired = len(cache) - active
    return {"total": len(cache), "active": active, "expired": expired, "max_size": MAX_CACHE_SIZE}