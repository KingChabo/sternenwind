#!/bin/bash
# run a short script without a window: tools/probe.sh file.gd (extends SceneTree); stops after T seconds
cd "$(dirname "$0")/.."; timeout ${T:-20} ${GODOT:-godot} --headless --path . --script "$1" 2>&1 | grep -vE "^$|^Godot|leaked|still in use|at: (cleanup|clear)" | head -${N:-40}
