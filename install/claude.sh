#!/usr/bin/env bash
# Link the shared Claude Code config into ~/.claude and merge shared settings
# into the machine-local settings.json.
#
# ~/.claude/settings.json is NOT symlinked: Claude Code rewrites it, and
# machine-local keys (permissions, plugins, MCP servers, ...) must stay local.
# The merge starts from the existing local file, sets every top-level key of
# the shared file onto it (shared wins for those keys) and keeps all other keys.
#
# Optional private companion directory (may not exist):
#   ~/.dotfiles-private/claude/{CLAUDE.md,settings.json,hooks/*,skills/*}
# Its CLAUDE.md replaces the public one; its settings are merged after the
# shared ones, `hooks` entries are appended per event.

DOTCLAUDE="$HOME/.dotfiles/claude"
PRIVATE_CLAUDE="$HOME/.dotfiles-private/claude"
TARGET="$HOME/.claude"

GREEN="${GREEN:-$(tput setaf 2 2>/dev/null)}"
YELLOW="${YELLOW:-$(tput setaf 3 2>/dev/null)}"
NORMAL="${NORMAL:-$(tput sgr0 2>/dev/null)}"

echo -e "\n\n${GREEN}Setting up Claude Code"
echo -e "==============================${NORMAL}"

mkdir -p "$TARGET/hooks"

linkInto () {
    local source_path="$1" target_path="$2" backup_path
    if [ -L "$target_path" ]; then
        [ "$(readlink "$target_path")" = "$source_path" ] && return 0
        rm "$target_path"
    elif [ -e "$target_path" ]; then
        backup_path="$target_path.bak"
        [ -e "$backup_path" ] && backup_path="$backup_path.$(date +%Y%m%d%H%M%S)"
        echo "  ~${target_path#$HOME} exists, backing up to ~${backup_path#$HOME}"
        mv -f "$target_path" "$backup_path"
    fi
    ln -s "$source_path" "$target_path"
    echo "  linked ~${target_path#$HOME}"
}

if [ -f "$PRIVATE_CLAUDE/CLAUDE.md" ]; then
    linkInto "$PRIVATE_CLAUDE/CLAUDE.md" "$TARGET/CLAUDE.md"
elif [ -f "$DOTCLAUDE/CLAUDE.md" ]; then
    linkInto "$DOTCLAUDE/CLAUDE.md" "$TARGET/CLAUDE.md"
fi
linkInto "$DOTCLAUDE/statusline-command.sh" "$TARGET/statusline-command.sh"
mkdir -p "$TARGET/skills"
for skill in "$DOTCLAUDE"/skills/* "$PRIVATE_CLAUDE"/skills/*; do
    [ -d "$skill" ] || continue
    linkInto "$skill" "$TARGET/skills/$(basename "$skill")"
done
for hook in "$DOTCLAUDE"/hooks/* "$PRIVATE_CLAUDE"/hooks/*; do
    [ -f "$hook" ] || continue
    chmod +x "$hook"
    linkInto "$hook" "$TARGET/hooks/$(basename "$hook")"
done

if ! command -v python3 >/dev/null 2>&1; then
    echo -e "${YELLOW}  python3 not found — settings.json not merged, hooks will not run${NORMAL}"
    return 0 2>/dev/null || exit 0
fi

python3 - "$TARGET/settings.json" "$DOTCLAUDE/settings.json" "$PRIVATE_CLAUDE/settings.json" <<'PYEOF'
import json
import os
import shutil
import sys
from datetime import datetime

local_path, shared_paths = sys.argv[1], sys.argv[2:]


def load(path):
    try:
        with open(path) as handle:
            data = json.load(handle)
        return data if isinstance(data, dict) else {}
    except (OSError, ValueError):
        return {}


merged = {}
if os.path.exists(local_path):
    backup_path = local_path + ".bak"
    if os.path.exists(backup_path):
        backup_path += "." + datetime.now().strftime("%Y%m%d%H%M%S")
    shutil.copy2(local_path, backup_path)
    merged = load(local_path)

applied = []
for path in shared_paths:
    if not os.path.exists(path):
        continue
    incoming = load(path)
    for key, value in incoming.items():
        if key == "hooks" and isinstance(value, dict) and path != shared_paths[0]:
            # private hooks: append their entries per event to what is there
            hooks = merged.setdefault("hooks", {})
            for event, entries in value.items():
                existing = hooks.setdefault(event, [])
                existing.extend(entry for entry in entries if entry not in existing)
        else:
            merged[key] = value
    applied.append(path)

with open(local_path, "w") as handle:
    json.dump(merged, handle, indent=2)
    handle.write("\n")

print(f"  merged settings.json from {len(applied)} file(s)")
PYEOF
