#!/bin/bash
# Starts the built Linux game without a window for a few seconds and fails on any script error or a missing data file.
# (No window is opened: --headless. The Windows and macOS builds cannot be run here.)
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
BIN="$ROOT/dist/linux/TestDepth/TestDepth.x86_64"
[ -x "$BIN" ] || { echo "no Linux build: run tools/release/build.sh linux"; exit 1; }
log=$(cd /tmp && timeout 60 "$BIN" --headless --quit-after 240 2>&1)
status=$?
printf '%s\n' "$log" | grep -v "Cannot represent" | tail -15
if printf '%s' "$log" | grep -qi "SCRIPT ERROR\|Parse Error\|missing res://\|Failed loading\|Cannot open file"; then echo "SMOKE FAILED: errors above"; exit 1; fi
[ $status -eq 0 ] || { echo "SMOKE FAILED: exit $status"; exit 1; }
echo "SMOKE OK"
