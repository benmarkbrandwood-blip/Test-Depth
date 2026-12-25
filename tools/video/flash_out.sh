#!/bin/bash
# A ship is lost in a flash, with no video model. Usage: flash_out.sh ship_picture.webp out.mp4 collapse|vanish [plate.png]
#  collapse: coming out right in front of a ship destroys it: a silent white flash, then empty stars.
#  vanish:   the foe is lost into subspace: a short pale-blue flash, then empty stars.
# 5 s, 960x540. The plate is black with stars (made by the script if not given).
pic="$1"; out="$2"; kind="$3"; plate="${4:-$(dirname "$0")/plate.png}"
if [ ! -f "$plate" ]; then python3 - "$plate" <<'P'
import sys, numpy as np
from PIL import Image
rng = np.random.default_rng(77); a = np.zeros((540, 960, 3), np.uint8); m = rng.random((540, 960)) > 0.9985
a[m] = rng.integers(110, 255, (m.sum(), 1)); Image.fromarray(a).save(sys.argv[1])
P
fi
if [ "$kind" = collapse ]; then col="255:255:255"; rise=0.15; fall=1.4; else col="170:220:255"; rise=0.08; fall=0.7; fi
IFS=: read R G B <<< "$col"
f="if(lt(T,2),0,if(lt(T,2+$rise),(T-2)/$rise,max(0,1-(T-2-$rise)/$fall)))"
ffmpeg -y -loglevel error -loop 1 -framerate 24 -t 5 -i "$pic" -loop 1 -framerate 24 -t 5 -i "$plate" \
 -filter_complex "[0:v]scale=960:540,zoompan=z='1+0.04*on/120':d=1:s=960x540:fps=24,format=gbrp[a];[1:v]scale=960:540,format=gbrp[b];[a][b]blend=c0_expr='(if(lt(T,2+$rise),A,B))*(1-($f))+$G*($f)':c1_expr='(if(lt(T,2+$rise),A,B))*(1-($f))+$B*($f)':c2_expr='(if(lt(T,2+$rise),A,B))*(1-($f))+$R*($f)',format=yuv420p[v]" \
 -map "[v]" -frames:v 120 -c:v libx264 -pix_fmt yuv420p "$out"
