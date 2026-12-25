#!/usr/bin/env python3
"""
Frontend-design gate (Artem, 2026-11-25): no edit of a UI file before the frontend-design skill ran in this session.

    frontend-design-gate.py mark   PostToolUse on Skill: the skill ran, remember it for this session
    frontend-design-gate.py check  PreToolUse on Edit|Write|MultiEdit|NotebookEdit|Bash: refuse UI edits without it
    frontend-design-gate.py clear  SessionStart after compaction: forget it, the process starts over

The marker lives in ~/.claude/state/frontend-design/<session_id>. A rule in CLAUDE.md was not enough: the skill was
skipped repeatedly, most often after a compaction.
"""
import json
import os
import re
import sys

STATE_DIRECTORY = os.path.expanduser('~/.claude/state/frontend-design')
UI_EXTENSIONS = r'(vue|pug|sass|scss|css|less|tsx|jsx|svelte|html)'
UI_FILE = re.compile(r'\.' + UI_EXTENSIONS + r'$', re.IGNORECASE)
UI_FILE_IN_COMMAND = re.compile(r'[\w./@~-]+\.' + UI_EXTENSIONS + r'\b', re.IGNORECASE)
# a Bash command that writes files: in-place edits, redirections, copies, scripted writes
WRITING_COMMAND = re.compile(r"(sed\s+-i|perl\s+-[a-z]*i|\btee\b|>\s*[^&\s]|\bcp\b|\bmv\b|\binstall\b|open\([^)]*['\"][wa]['\"]|write_text|writeFileSync|\.write\()")


def marker_path(payload):
    session = re.sub(r'[^A-Za-z0-9_-]', '', str(payload.get('session_id') or 'unknown'))

    return os.path.join(STATE_DIRECTORY, session)


def is_ui_path(path):
    if not path or '/node_modules/' in path:
        return False

    return bool(UI_FILE.search(path))


def touched_ui_files(payload):
    tool = payload.get('tool_name', '')
    tool_input = payload.get('tool_input') or {}

    if tool in ('Edit', 'Write', 'MultiEdit', 'NotebookEdit'):
        path = tool_input.get('file_path') or tool_input.get('notebook_path') or ''
        return [path] if is_ui_path(path) else []

    if tool == 'Bash':
        command = tool_input.get('command') or ''
        if not WRITING_COMMAND.search(command):
            return []
        return [match.group(0) for match in UI_FILE_IN_COMMAND.finditer(command) if '/node_modules/' not in match.group(0)]

    return []


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else 'check'
    try:
        payload = json.load(sys.stdin)
    except Exception:
        return 0

    if mode == 'mark':
        skill = str((payload.get('tool_input') or {}).get('skill') or '')
        if 'frontend-design' in skill:
            os.makedirs(STATE_DIRECTORY, exist_ok=True)
            open(marker_path(payload), 'w').close()
        return 0

    if mode == 'clear':
        try:
            os.remove(marker_path(payload))
        except FileNotFoundError:
            pass
        return 0

    files = touched_ui_files(payload)
    if not files or os.path.exists(marker_path(payload)):
        return 0

    reason = (
        'UI file edit blocked: ' + ', '.join(sorted(set(files))[:5]) + '. '
        'Invoke the frontend-design skill first (Skill tool, "frontend-design:frontend-design") and follow its process: '
        'state who sees the screen, what they must understand at a glance and the one action, write the design plan, '
        'critique it, then edit, then screenshot desktop and phone and rate every element. '
        'Required for every UI change (global CLAUDE.md "UI Work: Seen, Rated, Understood").'
    )
    print(json.dumps({
        'hookSpecificOutput': {
            'hookEventName': 'PreToolUse',
            'permissionDecision': 'deny',
            'permissionDecisionReason': reason,
        }
    }))
    return 0


if __name__ == '__main__':
    sys.exit(main())
