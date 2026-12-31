#!/bin/bash
# several test players at once (2 at most, or the graphics card gets too busy): T=60 tools/bots.sh "kraft riku" "kampf"
cd "$(dirname "$0")/.."; F=$(tools/fehler.sh); [ "$F" = OK ] || { echo "$F"; exit 1; }
${GODOT:-godot} --headless --path . --import 2>&1 | grep -E "ERROR|error" | head -4
printf '%s\n' "$@" | xargs -P 2 --process-slot-var=SPUR -I{} sh -c 'L=$(mktemp -p ${TMPDIR:-/tmp}); tools/gpu.sh res://main.tscn -- bot {} >$L 2>&1; echo "== {}"; grep -vE "never freed" $L | cut -c1-230 | uniq -c | sed -E "s/^ +1 //" | head -${Z:-60}; rm $L'
