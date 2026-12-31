extends SceneTree
## Precompute coarser meshes for the distance (after every rebuild of a big figure):
## godot --headless --path . --script tools/stufen.gd -- luna emi   ->  assets/gen/stufen_<name>.bin
func _init() -> void:
	for n: String in OS.get_cmdline_user_args():
		var m: ArrayMesh = Figur.lade(n)[0]; var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0), [], {}, null, "", m.surface_get_format(0)); im.generate_lods(25, 60, [])
		var d := {}; for i in mini(4, im.get_surface_lod_count(0)): d[im.get_surface_lod_size(0, i)] = im.get_surface_lod_indices(0, i)
		var f := FileAccess.open("res://assets/gen/stufen_%s.bin" % n, FileAccess.WRITE); f.store_var({nv = m.surface_get_array_len(0), nt = m.surface_get_array_index_len(0) / 3, d = d}); f.close(); print(n, " Stufen: ", d.values().map(func(x: PackedInt32Array) -> int: return x.size() / 3))
	quit()
