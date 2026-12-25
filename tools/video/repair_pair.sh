#!/bin/bash
# G, faults and repairs: a before picture and an after picture, with no video model. A slow push-in on the broken one, a bright sweep of light
# crosses and the repaired one is revealed, then it holds. 6 s, 960x540.
# Usage: repair_pair.sh broken.webp patched.webp out.mp4
b="$1"; a="$2"; out="$3"
ffmpeg -y -loglevel error -loop 1 -framerate 24 -t 6 -i "$b" -loop 1 -framerate 24 -t 6 -i "$a" \
 -filter_complex "[0:v]scale=2880:1620,zoompan=z='1+0.06*on/144':x='(iw-iw/zoom)/2':y='(ih-ih/zoom)/2':d=1:s=960x540:fps=24,format=gbrp[x];\
[1:v]scale=2880:1620,zoompan=z='1.06-0.0*on':x='(iw-iw/zoom)/2':y='(ih-ih/zoom)/2':d=1:s=960x540:fps=24,format=gbrp[y];\
[x][y]blend=all_expr='A*(1-clip((X/W-(T-2.4)/1.2*1.4+0.2)*5+0.5,0,1))*0+if(gt(X/W,(T-2.2)/1.4*1.5-0.25),A,B)+255*exp(-pow((X/W-((T-2.2)/1.4*1.5-0.25))*14,2))*0.55*gt(T,2.2)*lt(T,3.6)',format=yuv420p[v]" \
 -map "[v]" -frames:v 144 -c:v libx264 -pix_fmt yuv420p "$out"
