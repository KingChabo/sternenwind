#!/bin/bash
# test players without a picture, up to P (5) at once: T=120 tools/kopf.sh "raetsel 0 1" "raetsel 2 3" ; writes no pictures
cd "$(dirname "$0")/.."; F=$(tools/fehler.sh); [ "$F" = OK ] || { echo "$F"; exit 1; }
printf '%s\n' "$@" | xargs -P ${P:-5} -I{} sh -c 'L=$(mktemp -p ${TMPDIR:-/tmp}); timeout -k 3 ${T:-100} nice ${GODOT:-godot} --headless --audio-driver Dummy --path . res://main.tscn -- bot {} >$L 2>&1 || echo "(abgebrochen)" >>$L; echo "== {}"; grep -vE "never freed|^$|leaked|^Godot|still in use|^ +at: |backtrace|^ +\[[0-9]+\]" $L | cut -c1-230 | uniq -c | sed -E "s/^ +1 //" | head -${Z:-60}; rm $L'
