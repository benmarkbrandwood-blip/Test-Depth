#!/bin/bash
# Contact sheet (one row of 6 frames) for every finished clip, so a batch can be judged at a glance.
# Usage: tools/video/make_review.sh [clips_dir]   -> clips_dir/review/<clip>.png and review/_all.txt
d="${1:-$HOME/spaceship_test/outputs/clips}"; mkdir -p "$d/review"; : > "$d/review/_all.txt"
for f in "$d"/*.mp4; do
  n=$(basename "$f" .mp4); case "$n" in *_fwd) continue;; esac
  fr=$(ffprobe -v error -select_streams v:0 -count_frames -show_entries stream=nb_read_frames -of csv=p=0 "$f")
  ffmpeg -y -loglevel error -i "$f" -vf "select='not(mod(n\,$((fr/6+1))))',scale=256:-1,tile=6x1" -frames:v 1 "$d/review/$n.png"
  echo "$n $fr" >> "$d/review/_all.txt"
done
