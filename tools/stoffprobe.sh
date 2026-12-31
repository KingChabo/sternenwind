#!/bin/bash
# check the skirt cloth without a picture, at 24, 60 and 144 frames per second at once: stoffprobe.sh [luna] [emi]
cd "$(dirname "$0")/.."; T=$(mktemp -d)
for N in ${@:-luna emi}; do for F in 24 60 144; do (timeout 55 ${GODOT:-godot} --headless --path . --fixed-fps $F --script tests/tuchprobe.gd -- $N 2>&1 | grep "ok:\|FAILED\|CLOTH\|rror" | sed "s/^/$N $F fps /" > $T/$N$F) & done; wait; done; cat $T/*; rm -r $T
