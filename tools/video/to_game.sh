#!/bin/bash
# Convert a finished clip to what the game plays (Ogg Theora) and a check sheet.
# Usage: tools/video/to_game.sh clip.mp4 [out_dir]  -> out_dir/clip.ogv and out_dir/clip-sheet.png
in="$1"; out="${2:-$(dirname "$in")}"; name="$(basename "${in%.*}")"
ffmpeg -y -loglevel error -i "$in" -c:v libtheora -q:v 7 -an "$out/$name.ogv"
ffmpeg -y -loglevel error -i "$in" -vf "select='not(mod(n\,24))',scale=320:-1,tile=6x1" -frames:v 1 "$out/$name-sheet.png"
