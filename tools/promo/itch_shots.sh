#!/bin/bash
# tools/promo/itch_shots.sh   takes the itch.io screenshots (1920x1080) from the real game on an invisible display.
# The chosen ones go, numbered in the order for the page, to dist/promo/screenshots/ (git-ignored; same names are replaced). KEEP=DIR also keeps every candidate there.
# Needs xvfb-run. The scenes are in itch_shots.gd. (capture.sh is for films.)
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
GODOT="${GODOT:-$HOME/Applications/godot-4.8/Godot_v4.8-stable_linux.x86_64}"
CHOSEN="title night-okoye market-6 map silent boarding diary-23 case hunt dock lanes duel night-kovac night-teller crew bar"
OUT="$ROOT/dist/promo/screenshots"; mkdir -p "$OUT"
T="$(mktemp -d)"; ALL="${KEEP:-$T/png}"; mkdir -p "$ALL"
XDG_DATA_HOME="$T/data" XDG_CONFIG_HOME="$T/cfg" xvfb-run -a -s "-screen 0 1920x1080x24" \
  "$GODOT" --path "$ROOT/game" --rendering-driver opengl3 --audio-driver Dummy --script "$ROOT/tools/promo/itch_shots.gd" -- out="$ALL" 2>&1 \
  | grep "SCRIPT ERROR\|Parse Error\|^MISSING" | head -20
n=0
for shot in $CHOSEN; do
  n=$((n + 1))
  cp "$ALL/$shot.png" "$OUT/$(printf %02d $n)-$(echo "$shot" | sed 's/-[0-9]*$//').png" || echo "no $shot"
done
ls -la "$OUT"
rm -rf "${T:?}"
