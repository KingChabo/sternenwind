#!/bin/bash
# load all scripts, show real errors (follow-up errors only if there is nothing else)
cd "$(dirname "$0")/.."; tools/pruef.sh 1 >/dev/null; [ $? = 0 ] && { echo OK; exit; }
S=$(mktemp --suffix=.gd -p ${TMPDIR:-/tmp}); cat > $S <<'G'
extends SceneTree
func _init() -> void:
	for n in ["daten","fx","ton","hud","held","feind","kraft","dinge","ruf","spiel","geschoss","tieranim","anim","heldtier","studio"]: load("res://scripts/%s.gd" % n)
	quit()
G
O=$(timeout 40 ${GODOT:-godot} --headless --path . --script $S 2>&1 | grep -A1 "SCRIPT ERROR" | paste - - - | sed -E 's/SCRIPT ERROR: (Parse Error: )?//; s/at: GDScript::reload//; s/\t--//; s/[ \t]+/ /g' | sort -u); rm -f $S
E=$(echo "$O" | grep -vE "Could not (parse|resolve)|Failed to compile dep|Cannot infer the type"); [ -z "$E" ] && E="$O"; echo "$E" | head -${1:-30}
