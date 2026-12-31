#!/bin/bash
# The screen test in seven parts side by side: tests/ui.sh [OUTDIR]. Prints the failures and the count of each part.
cd "$(dirname "$0")/.." || exit 1
GODOT="${GODOT:-$HOME/Applications/godot-4.8/Godot_v4.8-stable_linux.x86_64}"
OUT="${1:-$(mktemp -d)}"; mkdir -p "$OUT"
for part in g0 g1 g2 g3 g4 g5 rest; do
  mkdir -p "$OUT/home-$part"
  UI_PART=$part XDG_DATA_HOME="$OUT/home-$part" nice "$GODOT" --headless --path . -s tests/ui.gd > "$OUT/$part.txt" 2>&1 &
done
wait
bad=0
for part in g0 g1 g2 g3 g4 g5 rest; do
  grep -a "^FAIL\|SCRIPT ERROR\|Parse Error" "$OUT/$part.txt" && bad=1
  grep -a "screen checks" "$OUT/$part.txt" || { echo "$part: FAIL no result"; bad=1; }
done
exit $bad
