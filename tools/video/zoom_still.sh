#!/bin/bash
# Programmatic slow push-in on a still (no video model, so nothing can warp). Usage: zoom_still.sh picture.webp out.mp4 [end_zoom=1.15] [frames=73]
# Use for places the video model cannot track (many thin spires, soft ground). 960x540, 24 fps.
pic="$1"; out="$2"; z="${3:-1.15}"; n="${4:-73}"
ffmpeg -y -loglevel error -i "$pic" -vf "scale=3840:2160,zoompan=z='1+($z-1)*on/$n':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=$n:s=960x540:fps=24" -frames:v $n -c:v libx264 -pix_fmt yuv420p "$out"
