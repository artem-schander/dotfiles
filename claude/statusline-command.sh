#!/usr/bin/env bash

input=$(cat)

current_dir=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
model_name=$(echo "$input" | jq -r '.model.display_name // empty')
context_used=$(echo "$input" | jq -r '
  if .context_window.used_percentage != null then
    .context_window.used_percentage
  elif .context_window.current_usage != null then
    (.context_window.current_usage.input_tokens
     + (.context_window.current_usage.cache_creation_input_tokens // 0)
     + (.context_window.current_usage.cache_read_input_tokens // 0))
    / .context_window.context_window_size * 100
  else
    empty
  end
')
five_hour_used=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
seven_day_used=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
# the latest usage, readable outside the status line (`claude-usage`): five hours and seven days, with when it was read
if [ -n "$seven_day_used$five_hour_used" ]; then
    printf '{"five_hour":%s,"seven_day":%s,"read_at":"%s"}\n' "${five_hour_used:-null}" "${seven_day_used:-null}" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$HOME/.claude/usage-latest.json" 2>/dev/null
fi

# Picks an ANSI color code based on usage severity (green/yellow/red)
severity_color() {
    local pct_int
    pct_int=$(printf '%.0f' "$1")
    if [ "$pct_int" -ge 80 ]; then
        echo '0;31' # red
    elif [ "$pct_int" -ge 50 ]; then
        echo '0;33' # yellow
    else
        echo '0;32' # green
    fi
}

# Git branch, and in a linked worktree the short place: repository ⑂ worktree instead of the full path
git_branch=""
place=$(echo "$current_dir" | sed "s|^$HOME|~|")
if [ -n "$current_dir" ] && git -C "$current_dir" rev-parse --git-dir > /dev/null 2>&1; then
    git_branch=$(git -C "$current_dir" symbolic-ref --short HEAD 2>/dev/null || git -C "$current_dir" rev-parse --short HEAD 2>/dev/null)
    git_dir=$(git -C "$current_dir" rev-parse --path-format=absolute --git-dir)
    common_dir=$(git -C "$current_dir" rev-parse --path-format=absolute --git-common-dir)
    if [ "$git_dir" != "$common_dir" ]; then
        repository=$(dirname "$common_dir")
        # api/src is the repository "api"
        [ "$(basename "$repository")" = "src" ] && repository=$(dirname "$repository")
        worktree=$(basename "$(git -C "$current_dir" rev-parse --show-toplevel)")
        place="$(basename "$repository") ⑂ $worktree"
        # session/<worktree> says nothing new
        [ "${git_branch##*/}" = "$worktree" ] && git_branch=""
    fi
fi

# Order: context | 5 hours | 7 days | model | place | branch. A narrow window cuts off the end, never the limits
parts=()

add_usage() { # label, percentage
    [ -n "$2" ] && parts+=("$(printf '\033[%sm%s%.0f%%\033[0m' "$(severity_color "$2")" "$1" "$2")")
}

add_text() { # color, text
    [ -n "$2" ] && parts+=("$(printf '\033[%sm%s\033[0m' "$1" "$2")")
}

add_usage "" "$context_used"
add_usage "5h:" "$five_hour_used"
add_usage "7d:" "$seven_day_used"
add_text '0;33' "$model_name"
add_text '0;34' "$place"
add_text '0;35' "${git_branch:+ $git_branch}"

echo "${parts[*]}"
