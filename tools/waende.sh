#!/bin/bash
# climbing test: 4 test players without a picture at once, N walls each: tools/waende.sh [N]
cd "$(dirname "$0")/.."; for s in 1 2 3 4; do timeout 75 ${GODOT:-godot} --headless --path . res://main.tscn -- bot wand ${1:-6} $s 2>&1 | grep -aE "Wall |SCRIPT|BOT|climbed" | cut -c1-190 & done; wait
