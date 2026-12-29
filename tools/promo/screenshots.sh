#!/bin/bash
# Pulls full-size itch.io screenshots out of the captured films (tools/promo/capture.sh first). Output: dist/promo/screenshots/NN-name.png
# (These were the 1280x720 pictures up to 0.1.6; the page now uses tools/promo/itch_shots.sh.)
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
C="$ROOT/dist/promo/cap"; O="$ROOT/dist/promo/screenshots"; mkdir -p "$O"
shot() { ffmpeg -y -loglevel error -ss "$3" -i "$C/$2.avi" -frames:v 1 "$O/$1-$2.png"; }
shot 01 title 4
shot 02 ship 5
shot 03 map 6
shot 04 dock 2
shot 05 market 2
shot 06 bar 1.5
shot 07 scanner 5
shot 12 scanner 9
shot 08 silent 5
shot 09 duel 2
shot 10 boarding 5
shot 11 fight 5
