#!/bin/bash
# load all scripts without a window: syntax errors in about a second
cd "$(dirname "$0")/.."
# Godot has to register new classes (class_name) first
for k in $(grep -hoP "^class_name \K\w+" scripts/*.gd); do grep -q "&\"$k\"" .godot/global_script_class_cache.cfg 2>/dev/null || { timeout 60 ${GODOT:-godot} --headless --path . --import >/dev/null 2>&1; break; }; done
cat > ${TMPDIR:-/tmp}/pruef_$$.gd <<'G'
extends SceneTree
func _init() -> void:
	var ok := true
	for f in DirAccess.get_files_at("res://scripts"):
		if f.ends_with(".gd"): var s: GDScript = load("res://scripts/" + f); ok = ok and s != null and s.can_instantiate()
	print("SKRIPTE ", "OK" if ok else "FEHLER"); quit(0 if ok else 1)
G
O=$(timeout 40 ${GODOT:-godot} --headless --path . --script ${TMPDIR:-/tmp}/pruef_$$.gd 2>&1); R=$?; rm -f ${TMPDIR:-/tmp}/pruef_$$.gd; [ $R = 0 ] || echo "$O" | grep -A1 "SCRIPT ERROR" | paste - - - | sed -E 's/SCRIPT ERROR: (Parse Error: )?//; s/at: GDScript::reload//; s/\t--//' | sort -u | head -${1:-24}; exit $R
