#!/bin/bash
# Room clip with no video model: starts in dim red emergency light, flickers, then the normal lights come fully on.
# Usage: lights_on.sh picture.webp out.mp4 [seconds=6]. 960x540, 24 fps. Nothing is invented, so nothing can ghost.
pic="$1"; out="$2"; t="${3:-6}"
k="if(lt(T,1),0,if(lt(T,2.6),0.6*gt(sin(T*31)*sin(T*17),0.2)*(T-1)/1.6,min(1,0.6+(T-2.6)/1.0)))"
ffmpeg -y -loglevel error -loop 1 -framerate 24 -t "$t" -i "$pic" -loop 1 -framerate 24 -t "$t" -i "$pic" \
 -filter_complex "[0:v]scale=960:540,eq=brightness=-0.18:saturation=0.7:contrast=0.95,colorchannelmixer=rr=1.0:gg=0.55:bb=0.5[dark];[1:v]scale=960:540[lit];[dark][lit]blend=all_expr='A*(1-($k))+B*($k)'[v]" \
 -map "[v]" -c:v libx264 -pix_fmt yuv420p "$out"
