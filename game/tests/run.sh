#!/bin/sh
# Runs the game's tests headless. GODOT can point at another Godot 4.8 binary.
GODOT="${GODOT:-$HOME/Applications/godot-4.8/Godot_v4.8-stable_linux.x86_64}"
cd "$(dirname "$0")/.." || exit 1
timeout 120 "$GODOT" --headless --path . --import >/dev/null 2>&1
status=0
log=""
for script in tests/run.gd tests/ui.gd; do
	part=$(timeout 1500 "$GODOT" --headless --path . -s "$script" 2>&1) || status=$?
	log="$log
$part"
done
printf '%s\n' "$log"
if printf '%s' "$log" | grep -q "SCRIPT ERROR\|Parse Error"; then echo "FAILED: script error"; exit 1; fi
if [ "$status" -ne 0 ]; then echo "FAILED (exit $status)"; exit 1; fi
echo "PASSED"
