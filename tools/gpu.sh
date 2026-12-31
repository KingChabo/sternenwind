#!/bin/bash
# silent run on the real GPU: tools/gpu.sh [scene] -- args ; stops at once when a script cannot be loaded
# tools/lokal.sh (not tracked) may define "fenster <log> <args...>" to open the window somewhere out of the way
cd "$(dirname "$0")/.."; tools/pruef.sh || exit 1; . tools/umgebung.sh
L=$(mktemp); exec 9>"${TMPDIR:-/tmp}/sternenwind-gpu${SPUR:-0}.lock"; flock 9
if ! declare -F fenster >/dev/null; then fenster() { local l=$1; shift; { nice ${GODOT:-godot} --audio-driver Dummy --path . --windowed --resolution 1600x900 "$@" >"$l" 2>&1 & echo $! >"$l.pid"; wait; echo END >>"$l"; } 9>&- & }; fi
fenster "$L" "$@"
for i in $(seq $((${T:-50}*4))); do sleep .25; grep -q "^END" $L && break; grep -qE "Parse Error|Compile Error|Failed to load script|SHADER ERROR" $L && { sleep .5; break; }; done
grep -q "^END" $L || { kill $(cat $L.pid) 2>/dev/null; echo "(stopped)"; }; grep -vE "^$|leaked|clean|clear|^Godot|^Vulkan|still in use|^END|SCRIPT ERROR|^ +at: |^ +GDScript backtrace|^ +\[[0-9]+\]" $L; grep -A1 "SCRIPT ERROR" $L | paste - - - | sed -E "s/[ \t]+/ /g; s/ --//" | sort | uniq -c | sort -rn | head -${N:-12}; rm -f $L $L.pid
