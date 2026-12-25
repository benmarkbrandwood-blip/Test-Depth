#!/bin/bash
# Tier 2 passages made without the video model (C11 to C15). Output goes to ~/spaceship_test/outputs/clips.
# Usage: tier2_passages.sh   (from the repo root)
O=~/spaceship_test/outputs/clips; T=images/things; V=tools/video
for s in patrol raider; do ffmpeg -y -loglevel error -i $O/passage_vanish_prey-$s.mp4 -vf reverse $O/passage_arrive_prey-$s.mp4; done   # C13 a ship arrives in a flash
$V/flash_out.sh $T/hunter.webp /tmp/hv.mp4 vanish && ffmpeg -y -loglevel error -i /tmp/hv.mp4 -vf reverse $O/passage_arrive_hunter.mp4   # C14 the hunter arrives
$V/zoom_still.sh $T/hunter.webp $O/passage_hunter-closing.mp4 1.5 193      # C14 closing in
$V/zoom_still.sh $T/drone.webp $O/passage_drone-closing.mp4 1.45 193       # C15
$V/pan_still.sh $T/prey-tanker.webp $O/passage_stalking.mp4 in 193 1.12    # C11 a slow look at the one being followed
ffmpeg -y -loglevel error -i images/ship/right.webp -f lavfi -i "color=c=0xff6a10:s=960x540:r=24" -filter_complex "[0:v]scale=1920:1080,zoompan=z='1+0.08*on/144':x='(iw-iw/zoom)/2':y='(ih-ih/zoom)/2':d=144:s=960x540:fps=24,format=gbrp[a];[1:v]format=gbrp[b];[a][b]blend=all_expr='clip(A*(1-0.15*(0.5+0.5*sin(T*4)))+B*0.45*(0.5+0.5*sin(T*4))*min(1\,A/110)\,0\,255)',format=yuv420p" -frames:v 144 -c:v libx264 $O/passage_heat-vent.mp4   # C12 the hull glows as heat is vented
