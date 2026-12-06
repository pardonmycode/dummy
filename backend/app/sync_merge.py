"""Merge two versions of a dashboard layout, widget by widget (M3).

Each widget carries its own ``updatedAt``; the newer version wins. A
deleted widget stays as a tombstone ``{"id", "deleted": true, "updatedAt"}``
for TOMBSTONE_DAYS, so a device that still has the widget does not bring
it back. On a tie the tombstone wins, then the incoming version.

The order of the widgets comes from the side that sorted last
(``orderUpdatedAt``); on a tie the stored order stays. Widgets the other
side knows but the winner does not are appended in the other side's order.

A fresh install marks its untouched default widgets ``"provisional": true``.
They are only taken if the stored dashboard is still empty, so a new device
does not add its defaults to a dashboard that already exists.

Old clients send no timestamps. Their widgets count as very old: they never
overwrite a newer version, but widgets the server does not have yet are
added. Timestamps more than MAX_CLOCK_SKEW in the future count as now, so a
device with a wrong clock cannot win every conflict.
"""
from datetime import datetime, timedelta, timezone
from typing import Any, Optional

TOMBSTONE_DAYS = 90
MAX_CLOCK_SKEW = timedelta(minutes=5)
MAX_ID_LENGTH = 100

_EPOCH = datetime(1970, 1, 1, tzinfo=timezone.utc)


def parse_time(value: Any, now: datetime) -> datetime:
    """An ISO timestamp, or the epoch when it is missing or invalid."""
    if not isinstance(value, str):
        return _EPOCH
    try:
        parsed = datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError:
        return _EPOCH
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=timezone.utc)
    return now if parsed > now + MAX_CLOCK_SKEW else parsed


def format_time(value: datetime) -> Optional[str]:
    if value == _EPOCH:
        return None
    return value.astimezone(timezone.utc).isoformat(timespec="milliseconds").replace("+00:00", "Z")


def _entries(widgets: Any, now: datetime) -> tuple[dict[str, dict], list[str]]:
    """Valid entries by id, and the ids in their order. Duplicates: first wins."""
    entries: dict[str, dict] = {}
    order: list[str] = []
    for raw in widgets if isinstance(widgets, list) else []:
        if not isinstance(raw, dict):
            continue
        widget_id = raw.get("id")
        if not isinstance(widget_id, str) or not widget_id or len(widget_id) > MAX_ID_LENGTH:
            continue
        if widget_id in entries:
            continue
        updated = parse_time(raw.get("updatedAt"), now)
        if raw.get("deleted") is True:
            entry = {"id": widget_id, "deleted": True}
        elif isinstance(raw.get("widgetType"), str):
            entry = {k: v for k, v in raw.items() if k not in ("deleted", "updatedAt", "provisional")}
            if raw.get("provisional") is True:
                entry["provisional"] = True
        else:
            continue  # the app cannot show a widget without a type
        entries[widget_id] = {**entry, "updatedAt": updated}
        order.append(widget_id)
    return entries, order


def _winner(server: dict, client: dict) -> dict:
    if server["updatedAt"] != client["updatedAt"]:
        return server if server["updatedAt"] > client["updatedAt"] else client
    if server.get("deleted") != client.get("deleted"):
        return server if server.get("deleted") else client
    return client


def merge(server: Optional[dict], client: dict, now: Optional[datetime] = None) -> dict:
    """Merge the stored layout with the one a device sent.

    Both are ``{"widgets": [...], "orderUpdatedAt": "..."}``. Returns the
    same shape: live widgets in order, then the tombstones.
    """
    now = now or datetime.now(timezone.utc)
    server = server or {}
    server_entries, server_order = _entries(server.get("widgets"), now)
    client_entries, client_order = _entries(client.get("widgets"), now)
    for widget_id in list(client_entries):
        entry = client_entries[widget_id]
        if not entry.pop("provisional", False):
            continue
        if server_entries:  # the dashboard exists, so drop the defaults
            del client_entries[widget_id]
            client_order.remove(widget_id)

    merged: dict[str, dict] = dict(server_entries)
    for widget_id, entry in client_entries.items():
        merged[widget_id] = _winner(merged[widget_id], entry) if widget_id in merged else entry

    server_sorted = parse_time(server.get("orderUpdatedAt"), now)
    client_sorted = parse_time(client.get("orderUpdatedAt"), now)
    if client_sorted > server_sorted:
        first, second = client_order, server_order
    else:
        first, second = server_order, client_order
    order = list(dict.fromkeys(first + second))

    cutoff = now - timedelta(days=TOMBSTONE_DAYS)
    live = [merged[i] for i in order if not merged[i].get("deleted")]
    tombstones = [merged[i] for i in order if merged[i].get("deleted") and merged[i]["updatedAt"] >= cutoff]

    def out(entry: dict) -> dict:
        result = {k: v for k, v in entry.items() if k != "updatedAt"}
        updated = format_time(entry["updatedAt"])
        if updated is not None:
            result["updatedAt"] = updated
        return result

    return {
        "widgets": [out(e) for e in live + tombstones],
        "orderUpdatedAt": format_time(max(server_sorted, client_sorted)),
    }


def live_widgets(layout: Optional[dict]) -> list[dict]:
    """The widgets without tombstones, for clients that do not know them."""
    widgets = (layout or {}).get("widgets") or []
    return [w for w in widgets if isinstance(w, dict) and not w.get("deleted")]
