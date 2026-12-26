#!/bin/sh
# nod_still.sh face_picture out.mp4 : the head bobs twice (a gentle vertical dip with a slight tilt of scale), no model, so no warped hands.
# Same size as the model face clips (320x480, 73 frames at 24 per second).
pic="$1"; out="$2"
ffmpeg -y -loglevel error -loop 1 -i "$pic" -frames:v 73 -r 24 \
  -vf "scale=352:528:flags=lanczos,crop=320:480:x=16:y='24+12*sin(2*PI*1.1*t)*min(1,t*2)*max(0,min(1,(2.6-t)*3))'" \
  -c:v libx264 -pix_fmt yuv420p -crf 17 "$out"
