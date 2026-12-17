#!/usr/bin/env sh
set -eu

rules_json=$(yabai -m rule --list)
rules=$(printf '%s\n' "$rules_json" | jq -er '[.[] | select((.label | startswith("route-")) and .label != "route-mail" and .space > 0) | .label] | if length > 0 then .[] else error("no active yabai routing rules") end')

status=0
while IFS= read -r rule; do
    if ! yabai -m rule --apply "$rule"; then
        printf 'Could not reapply %s\n' "$rule" >&2
        status=1
    fi
done <<EOF
$rules
EOF

if ! pgrep -x Mail >/dev/null; then
    exit "$status"
fi

viewers=$(osascript -e 'with timeout of 5 seconds' -e 'tell application "Mail" to get id of window of every message viewer' -e 'end timeout')
viewer_ids=$(printf '%s\n' "$viewers" | tr ',' '\n')
while IFS= read -r id; do
    id=$(printf '%s' "$id" | tr -d '[:space:]')
    case "$id" in
        ''|*[!0-9]*) continue ;;
    esac
    if window=$(yabai -m query --windows --window "$id") &&
        printf '%s\n' "$window" | jq -e '.app == "Mail"' >/dev/null &&
        yabai -m window "$id" --space mail; then
        continue
    fi
    printf 'Could not route Mail viewer %s\n' "$id" >&2
    status=1
done <<EOF
$viewer_ids
EOF

exit "$status"
