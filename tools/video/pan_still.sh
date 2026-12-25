#!/bin/bash
# Programmatic slow pan on a still (no video model, so nothing morphs or splits). 960x540, 24 fps.
# Usage: pan_still.sh picture.webp out.mp4 left|right|in|loop [frames=97] [zoom=1.15]
pic="$1"; out="$2"; dir="$3"; n="${4:-97}"; z="${5:-1.15}"
case "$dir" in
 left)  x="(iw-iw/zoom)*(1-on/$n)"; zz="$z" ;;
 right) x="(iw-iw/zoom)*(on/$n)"; zz="$z" ;;
 loop)  x="(iw-iw/zoom)*(0.5-0.5*cos(2*PI*on/$n))"; zz="$z" ;;
 in)    x="(iw-iw/zoom)/2"; zz="1+($z-1)*on/$n" ;;
esac
ffmpeg -y -loglevel error -i "$pic" -vf "scale=3840:2160,zoompan=z='$zz':x='$x':y='(ih-ih/zoom)/2':d=$n:s=960x540:fps=24" -frames:v $n -c:v libx264 -pix_fmt yuv420p "$out"
# loop: pans right and back to where it began, so the first and last frames match (the title loop)
