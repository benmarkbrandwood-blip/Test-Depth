#!/bin/bash
# Tier 2 passages made without the video model (C11 to C15). Output goes to ~/spaceship_test/outputs/clips.
# Usage: tier2_passages.sh   (from the repo root)
O=~/spaceship_test/outputs/clips; T=images/things; V=tools/video
for s in patrol raider; do ffmpeg -y -loglevel error -i $O/passage_vanish_prey-$s.mp4 -vf reverse $O/passage_arrive_prey-$s.mp4; done   # C13 a ship arrives in a flash
$V/flash_out.sh $T/hunter-black.webp /tmp/hv.mp4 vanish && ffmpeg -y -loglevel error -i /tmp/hv.mp4 -vf reverse $O/passage_arrive_hunter.mp4   # C14 the hunter arrives
$V/zoom_still.sh $T/hunter-black.webp $O/passage_hunter-closing.mp4 1.5 193      # C14 closing in
$V/zoom_still.sh $T/drone.webp $O/passage_drone-closing.mp4 1.45 193       # C15
$V/pan_still.sh $T/prey-tanker.webp $O/passage_stalking.mp4 in 193 1.12    # C11 a slow look at the one being followed
python3 $V/heat_vent.py $O/passage_heat-vent.mp4   # C12 the vents glow in a pocket of subspace
