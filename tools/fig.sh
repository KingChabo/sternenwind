#!/bin/bash
# build figures (four at a time at most) and photograph them: tools/fig.sh kaya [riku ...]
cd "$(dirname "$0")/.."; . tools/umgebung.sh; cd tools
printf '%s\n' "$@" | xargs -P 4 -I{} sh -c '$PY figur.py {} 2>&1 | tail -4'; printf '%s\n' "$@" | xargs -P 6 -I{} sh -c '/usr/bin/python3 stoff.py {} 2>&1 | tail -3; /usr/bin/python3 gesicht.py {} 2>&1 | tail -3'; cd ..
timeout 60 ${GODOT:-godot} --headless --path . --import 2>&1 | grep -iE "error|failed" | head; [ "$FOTO" = 0 ] || T=55 tools/gpu.sh res://studio.tscn -- fig "$@" | head -20
