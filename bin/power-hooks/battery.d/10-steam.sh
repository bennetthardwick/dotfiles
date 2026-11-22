#!/usr/bin/env bash
# On battery: shut Steam down when it is only running in the background
# (silent/tray). Leave it alone if a game is running or a Steam window is open.
set -euo pipefail

if ! pgrep -x steam >/dev/null 2>&1; then
	exit 0
fi

if steam-is-active; then
	echo "power-hooks/steam: in use — leaving running on battery"
	exit 0
fi

echo "power-hooks/steam: idle — shutting down on battery"
steam -shutdown >/dev/null 2>&1 || true

# Graceful shutdown can take a few seconds; force leftovers if needed.
for _ in $(seq 1 20); do
	if ! pgrep -x steam >/dev/null 2>&1; then
		exit 0
	fi
	sleep 0.25
done

pkill -x steam >/dev/null 2>&1 || true
pkill -x steamwebhelper >/dev/null 2>&1 || true
