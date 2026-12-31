class_name Geschoss extends Node3D
## Things that fly: arrows, fireballs, rocks
var v := Vector3.ZERO; var e := ""; var r := .3; var x := 1.0; var an := 0.0; var gut := true; var schwer := 0.0; var leben := 3.0; var ziel: Feind; var wucht := 1.0; var durch := false; var knall := 0.0; var bei := Callable(); var _hit := []; var sp: Spiel
static func los(p: Vector3, vel: Vector3, o := {}) -> Geschoss:
	var g := Geschoss.new(); g.sp = Spiel.ich; g.v = vel; g.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for k: String in o: if k in g: g.set(k, o[k])
	g.sp.add_child(g); g.global_position = p; var f: Color = o.get("farbe", Daten.FARBE[g.e]); var art: String = o.get("art", "pfeil")
	match art:
		"pfeil":
			var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for ax: Vector3 in [Vector3.RIGHT, Vector3.UP]:
				for q: Array in [[-.055, .5, 0], [.055, .5, 1], [.055, -.7, 1], [-.055, .5, 0], [.055, -.7, 1], [-.055, -.7, 0]]: st.set_uv(Vector2(q[2], .5)); st.add_vertex(ax * q[0] * 1.3 + Vector3(0, 0, q[1]))
			var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = Fx.mat("strahl", f, {"leben": 1.0}); g.add_child(mi); g.sp.fx.funken(Vector3(0, 0, .4), 0, f, {"n": 12, "v": .3, "g": .16, "l": .25, "auf": 0.0, "dauer": g.leben, "r": .03}, g)
		"kugel":
			var m := SphereMesh.new(); m.radius = g.r * .55; m.height = g.r * 1.1; m.radial_segments = 16; m.rings = 8; var mi := MeshInstance3D.new(); mi.mesh = m; var ma := StandardMaterial3D.new(); ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ma.albedo_color = f.lerp(Color.WHITE, .7) * 1.2; ma.disable_fog = true; mi.material_override = ma; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(mi)
			var h := g.sp.fx.huelle("kugel", p, g.r, g.r, f, g.leben * 2.2, g); h.position = Vector3.ZERO; g.sp.fx.funken(Vector3.ZERO, 4 if g.e == "glut" else 0, f, {"n": 18, "v": .6, "g": g.r * 1.1, "l": .35, "auf": .5, "dauer": g.leben, "r": g.r * .3}, g)
		"messer":
			var w := Waffe.knoten(o.get("netz", "schnitzmesser")); w.basis = Basis(Vector3.BACK, randf() * TAU) * Basis(Vector3.RIGHT, -PI / 2); w.scale = Vector3.ONE * 1.25; g.add_child(w); g.sp.fx.funken(Vector3(0, 0, .3), 0, f, {"n": 14, "v": .4, "g": .20, "l": .28, "auf": 0.0, "dauer": g.leben, "r": .05}, g)
		"stein":
			var mi := g.sp.bauten.teil("kristall" if g.e == "frost" else "wuerfel", null); mi.scale = Vector3.ONE * g.r * .9; g.add_child(mi); g.set_meta("dreh", mi)
	if vel.length() > .1: g.look_at(p + vel, Vector3.UP if absf(vel.normalized().y) < .98 else Vector3.RIGHT)
	return g
func _physics_process(dt: float) -> void:
	if sp.halt > 0.0 and not gut: return
	leben -= dt; v.y -= schwer * dt
	if ziel and is_instance_valid(ziel) and ziel.lp > 0: var d := (ziel.mitte() - global_position); v = v.lerp(d.normalized() * v.length(), minf(1, 7 * dt))
	elif not gut and not schwer and has_meta("sucht"): var d := sp.held.mitte() - global_position; v = v.lerp(d.normalized() * v.length(), minf(1, float(get_meta("sucht")) * dt))
	var a := global_position; var b := a + v * dt
	if has_meta("dreh"): (get_meta("dreh") as Node3D).rotate_x(dt * 6)
	elif v.length() > .1 and absf(v.normalized().y) < .98: look_at(b + v, Vector3.UP)
	if gut:
		for f: Feind in sp.feinde.duplicate():
			if f in _hit or f.lp <= 0: continue
			var c := Geometry3D.get_closest_point_to_segment(f.mitte(), a, b); var w := Vector2(c.x - f.global_position.x, c.z - f.global_position.z).length()
			if w < f.d.r * f.skala + r and c.y > f.global_position.y - .3 and c.y < f.global_position.y + f.d.h * f.skala + r:
				_hit.append(f); global_position = c; sp.schaden(f, an * x, e, wucht, c); if knall > 0: sp.flaeche(c, knall, an * x * .6, e, wucht * .5, [f])
				if bei.is_valid(): bei.call(f)
				if not durch: _weg(c); return
		for q: Object in sp.dinge.schuss(a, b, e, r): _weg(b); return
	else:
		var c := Geometry3D.get_closest_point_to_segment(sp.held.mitte(), a, b)
		if c.distance_to(sp.held.mitte()) < r + .55: sp.hieb_auf_held(an * x, a, wucht, e); _weg(c); return
	var hit := sp.strahl(a, b)
	if hit or b.y < sp.welt.h(b.x, b.z) or leben <= 0: _weg(hit.position if hit else b); return
	global_position = b
func _weg(p: Vector3) -> void:
	var f: Color = Daten.FARBE[e]
	if knall > 0 or has_meta("dreh"): sp.fx.elementstoss(p, e, maxf(knall, 1.4)); sp.fx.funken(p, 5, Color(.8, .76, .7, .6), {"n": 6, "v": 2.5, "g": .8})
	else: sp.fx.funken(p, 0, f, {"n": 9, "v": 4.0, "g": .16, "l": .3})
	if not gut and knall > 0 and sp.held.mitte().distance_to(p) < knall + .4: sp.hieb_auf_held(an * x, p, wucht, e)
	queue_free()
