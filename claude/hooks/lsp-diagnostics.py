#!/usr/bin/env python3
"""Stop hook: refuse to end a turn whose edits left language-server errors behind.

Works for every project and every language that has a Claude Code LSP plugin
enabled (php-lsp, typescript-lsp, lua-lsp, pyright-lsp, ...). The plugin keeps
the language server running for the whole session and Claude Code records each
batch of NEW diagnostics in the transcript as an attachment:

    {"type": "attachment", "attachment": {"type": "diagnostics", "files": [
        {"uri": "/abs/file.php", "diagnostics": [
            {"message": "...", "severity": "Error",
             "range": {"start": {"line": 9, ...}}, "source": "intelephense"}]}]}}

So this hook starts no server and takes milliseconds. It reads this turn's
part of the transcript and blocks once when an Error was reported

  * for a file this turn edited,
  * on a line the working tree changes against HEAD (old complaints in a file
    are never a reason to block),
  * outside test folders (type checkers misread test helpers often enough),
  * and that file was not edited again after the report (an edit after the
    report is taken as the fix; the server reports only NEW errors, so a fixed
    error produces no "all clear" record).

Known gap: Claude Code delivers diagnostics with the NEXT model call. Errors that
arrive after the turn's last reply are not seen here; the model gets them with
the next prompt.

Escapable: `stop_hook_active` means Claude has seen the block once already, so
the gate cannot deadlock. Fail-open: any internal error exits 0.
"""
import json
import os
import re
import subprocess
import sys

EDIT_TOOLS = {"Edit", "Write", "MultiEdit", "NotebookEdit"}
TEST_PATH = re.compile(r"(^|/)(tests?|__tests__|spec)/")
MAX_BYTES = 4_000_000
MAX_LISTED = 20


def read_tail(path):
    """The transcript's last MAX_BYTES as parsed records, oldest first."""
    size = os.path.getsize(path)
    with open(path, "r", errors="ignore") as handle:
        if size > MAX_BYTES:
            handle.seek(size - MAX_BYTES)
            handle.readline()
        records = []
        for line in handle:
            try:
                records.append(json.loads(line))
            except ValueError:
                continue
    return records


def is_user_prompt(record):
    """A prompt the person typed, not a tool result Claude Code sends back."""
    if record.get("type") != "user" or record.get("isMeta"):
        return False
    content = (record.get("message") or {}).get("content")
    if isinstance(content, str):
        return True
    if isinstance(content, list):
        return not any(isinstance(part, dict) and part.get("type") == "tool_result" for part in content)
    return False


def this_turn(records):
    for index in range(len(records) - 1, -1, -1):
        if is_user_prompt(records[index]):
            return records[index + 1:]
    return records


def last_edit_positions(turn):
    """file path -> index of its last edit in this turn."""
    positions = {}
    for index, record in enumerate(turn):
        if record.get("type") != "assistant":
            continue
        for part in (record.get("message") or {}).get("content") or []:
            if isinstance(part, dict) and part.get("type") == "tool_use" and part.get("name") in EDIT_TOOLS:
                path = (part.get("input") or {}).get("file_path") or (part.get("input") or {}).get("notebook_path")
                if path:
                    positions[os.path.realpath(path)] = index
    return positions


def reported_errors(turn):
    """(position, file path, line, message, source) for every Error reported this turn."""
    errors = []
    for index, record in enumerate(turn):
        attachment = record.get("attachment")
        if record.get("type") != "attachment" or not isinstance(attachment, dict):
            continue
        if attachment.get("type") != "diagnostics":
            continue
        for entry in attachment.get("files") or []:
            uri = entry.get("uri") or ""
            path = os.path.realpath(uri[7:] if uri.startswith("file://") else uri)
            for diagnostic in entry.get("diagnostics") or []:
                if diagnostic.get("severity") != "Error":
                    continue
                line = ((diagnostic.get("range") or {}).get("start") or {}).get("line")
                if isinstance(line, int):
                    errors.append((index, path, line + 1, diagnostic.get("message", ""), diagnostic.get("source", "")))
    return errors


def changed_lines(path):
    """1-based line numbers the working tree changes against HEAD; None = whole file is new."""
    directory = os.path.dirname(path)
    try:
        tracked = subprocess.run(
            ["git", "ls-files", "--error-unmatch", path],
            cwd=directory, capture_output=True, text=True, timeout=10,
        )
        if tracked.returncode != 0:
            return None
        diff = subprocess.run(
            ["git", "diff", "-U0", "--no-color", "HEAD", "--", path],
            cwd=directory, capture_output=True, text=True, timeout=10,
        )
    except (subprocess.TimeoutExpired, OSError):
        return set()
    lines = set()
    for match in re.finditer(r"^@@ -\S+ \+(\d+)(?:,(\d+))? @@", diff.stdout, re.MULTILINE):
        start, count = int(match.group(1)), int(match.group(2) or "1")
        lines.update(range(start, start + count))
    return lines


def main():
    try:
        data = json.load(sys.stdin)
    except Exception:
        return 0
    if data.get("stop_hook_active"):
        return 0
    transcript = data.get("transcript_path")
    if not transcript or not os.path.isfile(transcript):
        return 0

    turn = this_turn(read_tail(transcript))
    edits = last_edit_positions(turn)
    if not edits:
        return 0

    findings = []
    changed_cache = {}
    for position, path, line, message, source in reported_errors(turn):
        if path not in edits or edits[path] > position or TEST_PATH.search(path):
            continue
        if path not in changed_cache:
            changed_cache[path] = changed_lines(path)
        changed = changed_cache[path]
        if changed is not None and line not in changed:
            continue
        findings.append(f"{path}:{line}  {message}" + (f"  [{source}]" if source else ""))

    findings = list(dict.fromkeys(findings))
    if not findings:
        return 0

    listed = "\n".join(findings[:MAX_LISTED])
    more = f"\n... and {len(findings) - MAX_LISTED} more" if len(findings) > MAX_LISTED else ""
    print(
        "The language server reported errors on lines this turn changed, and the files "
        f"were not edited again afterwards:\n\n{listed}{more}\n\n"
        "An undefined variable or a missing method fails at runtime; a passing test suite "
        "only means the branch is not covered. Fix them, or say in one line why the "
        "diagnostic is wrong.",
        file=sys.stderr,
    )
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception:
        sys.exit(0)
