#!/bin/bash
# Slow push-in on a still with a distant ship's flashing lights crossing a dark gap (no video model, so nothing warps).
# Usage: lights_zoom.sh picture out.mp4 end_zoom cx cy x0 x1 y [seconds=8]   (x0, x1, y are fractions of the picture)
pic="$1"; out="$2"; z="$3"; cx="$4"; cy="$5"; x0="$6"; x1="$7"; y="$8"; t="${9:-8}"; n=$((t*24))
W=2880; H=1620
ffmpeg -y -loglevel error -loop 1 -framerate 24 -t "$t" -i "$pic" -vf "scale=${W}:${H},\
drawbox=x='(${x0}+(${x1}-${x0})*t/${t})*${W}':y=${y}*${H}:w=40:h=40:color=red:t=fill:enable='lt(mod(t,1.2),0.6)',\
drawbox=x='(${x0}+(${x1}-${x0})*t/${t})*${W}+160':y=${y}*${H}+6:w=40:h=40:color=lime:t=fill:enable='lt(mod(t,1.2),0.6)',\
drawbox=x='(${x0}+(${x1}-${x0})*t/${t})*${W}+78':y=${y}*${H}-14:w=54:h=54:color=white:t=fill:enable='lt(mod(t,2),0.12)',\
zoompan=z='1+(${z}-1)*on/${n}':x='(iw-iw/zoom)*${cx}':y='(ih-ih/zoom)*${cy}':d=1:s=960x540:fps=24" \
 -frames:v $n -c:v libx264 -pix_fmt yuv420p "$out"
