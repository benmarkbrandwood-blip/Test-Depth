#!/bin/bash
# tools/promo/capture.sh SHOT [seconds]   records dist/promo/cap/SHOT.avi (and a still) on an invisible display, with a throwaway save folder.
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
GODOT="${GODOT:-$HOME/Applications/godot-4.8/Godot_v4.8-stable_linux.x86_64}"
shot="$1"
T="$(mktemp -d)"
mkdir -p "$ROOT/dist/promo/cap"
XDG_DATA_HOME="$T/data" XDG_CONFIG_HOME="$T/cfg" xvfb-run -a -s "-screen 0 1280x720x24" \
  "$GODOT" --path "$ROOT/game" --rendering-driver opengl3 --write-movie "$ROOT/dist/promo/cap/$shot.avi" --fixed-fps 30 \
  --script "$ROOT/tools/promo/capture.gd" -- shot="$shot" still="$ROOT/dist/promo/cap/$shot.png" 2>&1 | grep -i "SCRIPT ERROR\|Parse Error\|Invalid\|^CHIP" | head -40
rm -rf "$T"
