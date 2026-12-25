#!/usr/bin/env python3
"""PostToolUse hook: translate UTC timestamps in mail and calendar results to local time.

Mail and calendar connectors return ISO-8601 timestamps with a Z suffix, i.e. UTC.
Read as local time, appointments end up off by the UTC offset (one to several
hours, depending on the zone and daylight saving time).

For Gmail and Calendar tool results, this hook appends a conversion table, so the
local time is in context without anyone having to remember the offset. The local
zone is the system's own, or the one named in $TZ.

Fail-open: any error exits 0 and changes nothing.
"""
import json
import re
import sys
from datetime import datetime

MAXIMUM = 40

# 2026-10-07T08:26:42Z  and  2026-10-07T08:26:42.000Z
UTC_TIMESTAMP = re.compile(r"\b(\d{4}-\d{2}-\d{2})T(\d{2}:\d{2}:\d{2})(?:\.\d+)?Z\b")


def to_local(date, time):
    return datetime.fromisoformat(f"{date}T{time}+00:00").astimezone()


def offset_label(moment):
    total_minutes = int(moment.utcoffset().total_seconds() // 60)
    sign = "+" if total_minutes >= 0 else "-"
    hours, minutes = divmod(abs(total_minutes), 60)
    return f"UTC{sign}{hours}" + (f":{minutes:02d}" if minutes else "")


def main():
    try:
        data = json.load(sys.stdin)
    except Exception:
        return 0

    tool_name = data.get("tool_name") or ""
    if "Gmail" not in tool_name and "Calendar" not in tool_name:
        return 0

    response = data.get("tool_response")
    if not isinstance(response, str):
        try:
            response = json.dumps(response, ensure_ascii=False)
        except Exception:
            return 0

    found = {}
    for date, time in UTC_TIMESTAMP.findall(response):
        raw = f"{date}T{time}Z"
        if raw in found:
            continue
        try:
            found[raw] = to_local(date, time)
        except ValueError:
            continue
        if len(found) >= MAXIMUM:
            break

    if not found:
        return 0

    zone = next(iter(found.values())).tzname()
    lines = [
        "TIME ZONE CONVERSION (automatic, not written by the model)",
        f"The timestamps above are UTC. The local time ({zone}) is what counts:",
        "",
    ]
    for raw, local in sorted(found.items(), key=lambda item: item[1]):
        lines.append(f"  {raw}  ->  {local.strftime('%A, %Y-%m-%d %H:%M:%S')} local ({offset_label(local)})")
    lines += [
        "",
        "Base every statement about times, order and missed appointments on the local",
        "time only, never on the raw UTC values.",
    ]
    print(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "PostToolUse",
            "additionalContext": "\n".join(lines),
        }
    }, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception:
        sys.exit(0)
