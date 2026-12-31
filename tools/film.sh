#!/bin/bash
# records the Star Call as a film with sound: tools/film.sh -> shots/sternenruf.mp4 (nothing is played through the speakers)
cd "$(dirname "$0")/.."; F=$(mktemp -d -p ${TMPDIR:-/tmp}); T=${T:-110} tools/gpu.sh --write-movie $F/f.avi --fixed-fps 30 res://main.tscn -- bot film | tee $F/log | grep -v "never freed" | cut -c1-200
AB=$(sed -n 's/^.*FILM_AB //p' $F/log); [ -n "$AB" ] && nice ffmpeg -v error -y -ss $(echo "$AB/30" | bc -l) -i $F/f.avi -c:v libx264 -crf 20 -preset veryfast -pix_fmt yuv420p -c:a aac -b:a 160k -movflags +faststart shots/sternenruf.mp4 && ffprobe -v error -show_entries format=duration,size -of csv=p=0 shots/sternenruf.mp4; rm -f $F/f.avi $F/log; rmdir $F
