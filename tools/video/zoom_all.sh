#!/bin/bash
# Baseline clips for existing pictures: a slow push-in on each (no video model). Usage: zoom_all.sh dir [dir...]  (under images/)
# Output: ~/spaceship_test/outputs/clips/still_<dir>_<name>.mp4 (97 frames, about 4 s, 960x540). Existing files are kept.
HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$HERE/../.."
OUT="${VIDEO_HOME:-$HOME/spaceship_test}/outputs/clips"
for d in "$@"; do for f in "$ROOT"/images/$d/*.webp; do
  n=$(basename "$f" .webp); o="$OUT/still_${d}_$n.mp4"
  [ -f "$o" ] || "$HERE/zoom_still.sh" "$f" "$o" 1.12 97
done; done
