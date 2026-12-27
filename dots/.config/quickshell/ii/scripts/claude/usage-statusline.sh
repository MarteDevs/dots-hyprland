#!/usr/bin/env bash
# Claude Code status line: prints the plan limits and saves them for the background widget.
# Reads only what Claude Code sends on stdin; it never touches the credentials.
out="${CLAUDE_USAGE_FILE:-${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/user/claude-usage.json}"
old=$(jq -ce 'objects' "$out" 2>/dev/null) || old='{}'

# Several sessions write here and an idle one reports old numbers, so keep the newest window and its highest use.
# shortcut: a limit reset early by Anthropic shows only once its old window ends
new=$(jq -ce --argjson old "$old" '
    .rate_limits | objects
    | {five_hour, seven_day}
    | with_entries(.key as $k | .value = ([$old[$k], .value] | map(objects) | max_by([.resets_at, .used_percentage])))
' 2>/dev/null) || exit 0

if [ "$new" != "$old" ]; then
    mkdir -p "$(dirname "$out")"
    tmp=$(mktemp "$out.XXXXXX") && printf '%s\n' "$new" > "$tmp" && mv "$tmp" "$out"
fi
jq -r '[(.five_hour | objects | "5 h \(.used_percentage | round)%"), (.seven_day | objects | "semana \(.used_percentage | round)%")] | join(" · ")' <<< "$new"
