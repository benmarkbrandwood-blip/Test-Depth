#!/bin/sh
# Starts the game. GODOT can point at another Godot 4.8 binary.
GODOT="${GODOT:-$HOME/Applications/godot-4.8/Godot_v4.8-stable_linux.x86_64}"
cd "$(dirname "$0")" || exit 1
"$GODOT" --headless --path . --import >/dev/null 2>&1
exec "$GODOT" --path .
