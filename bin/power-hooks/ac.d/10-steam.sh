#!/usr/bin/env bash
# On AC: ensure Steam is running silently for downloads / friends list.
set -euo pipefail

if pgrep -x steam >/dev/null 2>&1; then
	exit 0
fi

echo "power-hooks/steam: starting on AC"
notify-send -a power-hooks -u low "Steam" "Starting (AC connected)" 2>/dev/null || true

if command -v uwsm >/dev/null 2>&1; then
	uwsm app -- steam -silent >/dev/null 2>&1 &
else
	nohup steam -silent >/dev/null 2>&1 &
fi
disown || true
