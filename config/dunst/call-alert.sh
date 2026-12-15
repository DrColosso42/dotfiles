#!/usr/bin/env bash
exec 9>/tmp/call-alert.lock
flock -n 9 || exit 0
CALLER="${2% (via Meet)}"
DETAIL=$(printf '%s\n' "$3" | sed 's/<[^>]*>//g' | grep -v '^[[:space:]]*$' | tail -n 1)
python3 -I ~/.config/dunst/call-banner.py "$CALLER" "${DETAIL:-zove}"
