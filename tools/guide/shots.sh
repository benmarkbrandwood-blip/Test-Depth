#!/bin/bash
# tools/guide/shots.sh   takes the guide's pictures from the real game on an invisible display and files them as lossless WebP in
# game/art/guide/ (960 pixels wide). Needs xvfb-run and ffmpeg. Run `godot --headless --path game --import` afterwards.
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
GODOT="${GODOT:-$HOME/Applications/godot-4.8/Godot_v4.8-stable_linux.x86_64}"
T="$(mktemp -d)"; mkdir -p "$T/png" "$ROOT/game/art/guide"
XDG_DATA_HOME="$T/data" XDG_CONFIG_HOME="$T/cfg" xvfb-run -a -s "-screen 0 1280x720x24" \
  "$GODOT" --path "$ROOT/game" --rendering-driver opengl3 --script "$ROOT/tools/guide/shots.gd" -- out="$T/png" 2>&1 \
  | grep -i "SCRIPT ERROR\|Parse Error\|Invalid" | head -20
for f in "$T"/png/*.png; do
  n="$(basename "$f" .png)"
  ffmpeg -y -loglevel error -i "$f" -vf scale=960:-1 -lossless 1 "$ROOT/game/art/guide/$n.webp"
done
ls -la "$ROOT/game/art/guide"
rm -rf "$T"
