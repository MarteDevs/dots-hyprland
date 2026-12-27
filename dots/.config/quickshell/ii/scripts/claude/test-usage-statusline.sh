#!/usr/bin/env bash
# Self-check for usage-statusline.sh; works on a temporary file.
set -eu
dir=$(mktemp -d); export CLAUDE_USAGE_FILE="$dir/usage.json"
run() { printf '%s' "$1" | "$(dirname "$0")/usage-statusline.sh"; }
week() { jq -r '.seven_day.used_percentage' "$CLAUDE_USAGE_FILE"; }
[ -z "$(run '{}')" ] && [ ! -e "$CLAUDE_USAGE_FILE" ]
[ "$(run '{"rate_limits":{"five_hour":{"used_percentage":10,"resets_at":100},"seven_day":{"used_percentage":41.2,"resets_at":900}}}')" = "5 h 10% · semana 41%" ]
run '{"rate_limits":{"seven_day":{"used_percentage":30,"resets_at":900}}}' >/dev/null; [ "$(week)" = 41.2 ]   # idle session
run '{"rate_limits":{"seven_day":{"used_percentage":2,"resets_at":1500}}}' >/dev/null; [ "$(week)" = 2 ]      # new week
echo broken > "$CLAUDE_USAGE_FILE"; run '{"rate_limits":{"seven_day":{"used_percentage":5,"resets_at":1500}}}' >/dev/null; [ "$(week)" = 5 ]
rm "$CLAUDE_USAGE_FILE"; rmdir "$dir"; echo OK
