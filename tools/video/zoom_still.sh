#!/bin/bash
# Programmatic slow push-in on a still (no video model, so nothing can warp).
# Usage: zoom_still.sh picture.webp out.mp4 [end_zoom=1.15] [frames=73] [cx=0.5] [cy=0.5]
# cx, cy (0 to 1) say where in the picture the push-in leans: 0.5 is the centre, 0.2 leans left. 960x540, 24 fps.
pic="$1"; out="$2"; z="${3:-1.15}"; n="${4:-73}"; cx="${5:-0.5}"; cy="${6:-0.5}"
ffmpeg -y -loglevel error -i "$pic" -vf "scale=3840:2160,zoompan=z='1+($z-1)*on/$n':x='(iw-iw/zoom)*$cx':y='(ih-ih/zoom)*$cy':d=$n:s=960x540:fps=24" -frames:v $n -c:v libx264 -pix_fmt yuv420p "$out"
