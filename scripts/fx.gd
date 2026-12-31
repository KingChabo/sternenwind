class_name Fx extends Node3D
## Effects: sparks, blade trails, rings, whirls, lightning, numbers. Everything cleans up after itself
static var ich: Fx
var _pm := {}; var _quad: QuadMesh; var _flach: PlaneMesh; var _gitter: PlaneMesh; var _eism: ShaderMaterial; var _zahl := []; var _teile := {}; var _kegel := {}
func _init() -> void: ich = self
func _ready() -> void: _quad = QuadMesh.new(); _flach = PlaneMesh.new(); _flach.size = Vector2(2, 2); _gitter = PlaneMesh.new(); _gitter.size = Vector2(2, 2); _gitter.subdivide_width = 26; _gitter.subdivide_depth = 26
static func mat(sh: String, f: Color, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); m.set_shader_parameter("farbe", f); m.set_shader_parameter("kern", f.lerp(Color.WHITE, .82))
	for k: String in p: m.set_shader_parameter(k, p[k])
	return m
## Burst of sparks. o: n count, v speed, g size, l life, s spread in degrees, r start radius, auf upward gravity, dir direction, dauer (0 = once)
func funken(p: Vector3, form: int, f: Color, o := {}, an: Node3D = null) -> GPUParticles3D:
	var e: GPUParticles3D; var dauer: float = o.get("dauer", 0.0); var L: Array = _teile.get_or_add(form, [])
	if dauer == 0.0 and an == null:
		for q: GPUParticles3D in L: if not q.emitting and q.get_meta("frei", 0.0) < Time.get_ticks_msec(): e = q; break
	if e == null:
		e = GPUParticles3D.new(); e.process_material = ParticleProcessMaterial.new(); e.draw_pass_1 = _quad; e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; e.visibility_aabb = AABB(Vector3(-9, -6, -9), Vector3(18, 18, 18)); e.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; (an if an else self).add_child(e)
		if dauer == 0.0 and an == null: L.append(e)
	var m: ParticleProcessMaterial = e.process_material; var v: float = o.get("v", 4.0); var l: float = o.get("l", .6); var g: float = o.get("g", .22); e.material_override = mat("teil", f, {"form": form, "deck": o.get("deck", .55)})
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = o.get("r", .15); m.direction = o.get("dir", Vector3.UP); m.spread = o.get("s", 180.0); m.initial_velocity_min = v * .4; m.initial_velocity_max = v; m.gravity = Vector3(0, o.get("auf", -5.0), 0); m.damping_min = v * .8; m.damping_max = v * 1.6; m.scale_min = g * .5; m.scale_max = g * 1.3; m.angle_min = -180 if form in [2, 3, 5] else 0; m.angle_max = 180 if form in [2, 3, 5] else 0; m.angular_velocity_min = -200 if form in [2, 3] else 0; m.angular_velocity_max = 200 if form in [2, 3] else 0
	if m.scale_curve == null: var c := Curve.new(); c.add_point(Vector2(0, .35)); c.add_point(Vector2(.15, 1)); c.add_point(Vector2(1, 0 if form != 5 else 1.3)); var ct := CurveTexture.new(); ct.curve = c; m.scale_curve = ct; var gr := Gradient.new(); gr.set_color(0, Color.WHITE); gr.set_color(1, Color(1, 1, 1, 0)); gr.add_point(.6, Color.WHITE); var gt := GradientTexture1D.new(); gt.gradient = gr; m.color_ramp = gt
	e.amount = maxi(1, o.get("n", 14)); e.lifetime = l; e.one_shot = dauer == 0.0; e.explosiveness = .95 if dauer == 0.0 else 0.0; e.randomness = .4; e.local_coords = o.get("lokal", false)
	if an: e.position = p
	else: e.global_position = p
	e.set_meta("frei", Time.get_ticks_msec() + l * 1000 + 200); e.restart(); e.emitting = true
	if dauer > 0.0: var tw := e.create_tween(); tw.tween_interval(dauer); tw.tween_property(e, "emitting", false, 0.0); tw.tween_interval(l + .1); tw.tween_callback(e.queue_free)
	return e
func _netz(m: Mesh, ma: Material, p: Vector3) -> MeshInstance3D: var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = ma; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(mi); mi.global_position = p; return mi
## flat ring: art 0 shock wave, 2 star circle, 3 sickle; b = orientation
func ring(p: Vector3, r: float, f: Color, dauer := .5, art := 0, b := Basis.IDENTITY, an: Node3D = null) -> MeshInstance3D:
	var m := mat("ring", f, {"art": art, "t": 0.0}); var auf := b == Basis.IDENTITY and r > 1.9 and Spiel.ich and absf(p.y - Spiel.ich.welt.h(p.x, p.z)) < 1.2; var mi := _netz(_gitter if auf else _flach, m, p); mi.basis = b.scaled(Vector3.ONE * r)
	if auf: m.set_shader_parameter("auf_boden", 1.0); m.set_shader_parameter("hoehe_t", Spiel.ich.welt.tex.hoehe_t); mi.extra_cull_margin = 8
	if an: mi.reparent(an)
	var tw := mi.create_tween(); tw.tween_method(func(x: float) -> void: m.set_shader_parameter("t", x), 0.0, 1.0, dauer); tw.tween_callback(mi.queue_free); return mi
## warning area for enemy attacks, follows the terrain
func warn(p: Vector3, r: float, dauer: float, f := Color(1, .28, .22)) -> Node3D:
	var w := Spiel.ich.welt; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var hoch := p.y > w.h(p.x, p.z) + 6.0; var P := func(i: int, j: int) -> void: var a := i * TAU / 28; var q := j / 4.0; var x := cos(a) * q * r; var z := sin(a) * q * r; st.set_uv(Vector2(cos(a), sin(a)) * q * .5 + Vector2(.5, .5)); st.add_vertex(Vector3(x, .10 if hoch else maxf(w.h(p.x + x, p.z + z) - p.y, -2.5) + .12, z))
	for i in 28: for j in 4: for c: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]: P.call(i + c[0], j + c[1])
	var m := mat("ring", f, {"art": 1, "t": 0.0}); var mi := _netz(st.commit(), m, p); var tw := mi.create_tween(); tw.tween_method(func(x: float) -> void: m.set_shader_parameter("t", x), 0.0, 1.0, dauer); tw.tween_callback(mi.queue_free); return mi
func _rohr(k: String) -> ArrayMesh:
	if _kegel.has(k): return _kegel[k]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 40; var R := func(v: float) -> float: return {"wirbel": .13 + .30 * v + .57 * pow(v, 2.6) + .16 * pow(1.0 - v, 5.0), "flamme": 1.0 - .55 * v, "saeule": 1.0, "kugel": sin(v * PI)}[k]
	var P := func(i: int, j: int) -> void: var a := i * TAU / n; var v := j / 12.0; var r: float = R.call(v); var y := v if k != "kugel" else -cos(v * PI); st.set_uv(Vector2(float(i) / n, 1.0 - v)); st.set_normal(Vector3(cos(a), 0 if k != "kugel" else y, sin(a)).normalized()); st.add_vertex(Vector3(cos(a) * r, y, sin(a) * r))
	for i in n: for j in 12: for c: Array in [[0, 0], [1, 1], [1, 0], [0, 0], [0, 1], [1, 1]]: P.call(i + c[0], j + c[1])
	_kegel[k] = st.commit(); return _kegel[k]
## whirl, flame cone, pillar of light, protective sphere
func huelle(k: String, p: Vector3, r: float, h: float, f: Color, dauer: float, an: Node3D = null) -> MeshInstance3D:
	var m := mat("wirbel", f, {"art": {"wirbel": 0, "flamme": 1, "kugel": 2, "saeule": 3}[k], "leben": 0.0}); var mi := _netz(_rohr(k), m, p); mi.scale = Vector3(r, h, r)
	if an: mi.reparent(an)
	var tw := mi.create_tween(); tw.tween_method(func(x: float) -> void: m.set_shader_parameter("leben", x), 0.0, 1.0, minf(.15, dauer * .3)); tw.tween_interval(maxf(dauer * .6 - .15, 0)); tw.tween_method(func(x: float) -> void: m.set_shader_parameter("leben", x), 1.0, 0.0, dauer * .4); tw.tween_callback(mi.queue_free); return mi
## jagged lightning from a to b
func blitz(a: Vector3, b: Vector3, f: Color, dick := .22, dauer := .22) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var k := Spiel.ich.kam.global_position if Spiel.ich else Vector3.ZERO
	for zweig in 3:
		var n := 12; var L := []; var e := b if zweig == 0 else a.lerp(b, .6) + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * a.distance_to(b) * .25
		for i in n + 1: L.append(a.lerp(e, float(i) / n) + (Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * minf(a.distance_to(b), 9.0) * .075 if i > 0 and i < n else Vector3.ZERO))
		for i in n:
			var p: Vector3 = L[i]; var q: Vector3 = L[i + 1]; var s := (q - p).cross(k - p).normalized() * dick * (1.0 - .45 * float(i) / n) * (1.0 if zweig == 0 else .45)
			for c: Array in [[p - s, 0], [q - s, 0], [q + s, 1], [p - s, 0], [q + s, 1], [p + s, 1]]: st.set_uv(Vector2(c[1], .5)); st.add_vertex(c[0] - a)
	var m := mat("teil", f, {"form": 6}); m.shader = load("res://shaders/strahl.gdshader"); var mi := _netz(st.commit(), m, a); var tw := mi.create_tween(); tw.tween_method(func(x: float) -> void: m.set_shader_parameter("leben", x), 1.0, 0.0, dauer); tw.tween_callback(mi.queue_free)
func zahl(p: Vector3, t: String, f: Color, gross := 1.0) -> void:
	var l: Label3D
	for q: Label3D in _zahl: if not q.visible: l = q; break
	if l == null: l = Label3D.new(); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.fixed_size = true; l.font = Hud.schrift(); l.outline_modulate = Color(.10, .09, .20, .85); l.render_priority = 8; l.outline_render_priority = 7; l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(l); _zahl.append(l)
	l.visible = true; l.text = t; l.modulate = f; l.font_size = int(46 * gross); l.outline_size = 12; l.pixel_size = .00085; l.global_position = p + Vector3(randf_range(-.4, .4), randf_range(0, .4), randf_range(-.4, .4)); l.scale = Vector3.ONE * 1.7
	var tw := l.create_tween().set_parallel(); tw.tween_property(l, "scale", Vector3.ONE, .13).set_ease(Tween.EASE_OUT); tw.tween_property(l, "global_position", l.global_position + Vector3(0, .75, 0), .85).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); tw.tween_property(l, "modulate:a", 0.0, .25).set_delay(.6); tw.tween_property(l, "outline_modulate:a", 0.0, .25).set_delay(.6); tw.chain().tween_callback(func() -> void: l.visible = false; l.outline_modulate.a = .85)
## ice crystals growing out of the ground
## claw marks in the air: n curved rips across the view, w = tilt
func kratz(p: Vector3, f: Color, g: float, w: float, n := 3) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in n:
		var q := (k - (n - 1) * .5) * .34; var l := 1.0 - .16 * absf(k - (n - 1) * .5); var K := 14; var br := .085 if n > 1 else .10
		for i in K:
			var e := []; for j in 2: var u := (i + j) / float(K); var y := (1.0 - 2.0 * u) * l; var x := q + .22 * sin(u * PI); var b := br * pow(sin(minf(u * 1.12, 1.0) * PI), .8) + .002; e.append([Vector3(x - b, y, 0), Vector3(x + b, y, 0), u])
			for c: Array in [[e[0][0], 0.0, e[0][2]], [e[1][0], 0.0, e[1][2]], [e[1][1], 1.0, e[1][2]], [e[0][0], 0.0, e[0][2]], [e[1][1], 1.0, e[1][2]], [e[0][1], 1.0, e[0][2]]]: st.set_uv(Vector2(c[1], c[2])); st.add_vertex(c[0])
	var m := mat("riss", f, {"t": 0.0}); var mi := _netz(st.commit(), m, p); var ka := get_viewport().get_camera_3d(); var b := ka.global_basis if ka else Basis(); mi.global_transform = Transform3D(b * Basis(Vector3.BACK, w) * Basis().scaled(Vector3.ONE * g), p + b.z * .35)
	var tw := mi.create_tween(); tw.tween_method(func(x: float) -> void: m.set_shader_parameter("t", x), 0.0, 1.0, .34); tw.tween_callback(mi.queue_free)
## rows of teeth snapping shut
func biss(p: Vector3, f: Color, g: float, _b: Basis) -> void:
	var ka := get_viewport().get_camera_3d(); var b := ka.global_basis if ka else Basis(); var H := Node3D.new(); H.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(H); H.global_transform = Transform3D(b, p + b.z * .25); var m := mat("riss", f, {"t": .5, "fest": 1.0})
	for s: float in [1.0, -1.0]:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 7:
			var u := (i - 3) / 3.0; var l := (.62 if absi(i - 3) == 2 else .34) * g; var x := u * g; var y := .16 * g * (1.0 - u * u); var h := .15 * g
			for c: Array in [[Vector3(x - h, s * y, 0), 0.0], [Vector3(x + h, s * y, 0), 1.0], [Vector3(x, s * (y - l), 0), .5]]: st.set_uv(Vector2(c[1], .5)); st.add_vertex(c[0])
		var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; H.add_child(mi); mi.position.y = s * g * .85; mi.create_tween().tween_property(mi, "position:y", s * g * .10, .09).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	var tw := H.create_tween(); tw.tween_interval(.14); tw.tween_method(func(x: float) -> void: m.set_shader_parameter("t", x), .5, 1.0, .16); tw.tween_callback(H.queue_free)
func eis(p: Vector3, r: float, n: int, dauer: float, f := Color(.62, .88, 1)) -> void:
	for i in n:
		var a := i * 2.4; var q := r * sqrt((i + .5) / n); var x := p + Vector3(cos(a) * q, 0, sin(a) * q); x.y = maxf(p.y - 1.5, Spiel.ich.welt.h(x.x, x.z)) if absf(Spiel.ich.welt.h(x.x, x.z) - p.y) < 4 else p.y; var mi := _eis(); add_child(mi); mi.global_position = x; mi.rotation = Vector3(sin(a) * .45 * q / r, a, -cos(a) * .45 * q / r); var s := randf_range(.7, 1.35) * (1.25 - .5 * q / r); mi.scale = Vector3(.01, .01, .01)
		var tw := mi.create_tween(); tw.tween_interval(.02 * i); tw.tween_property(mi, "scale", Vector3(s * .85, s * 1.9, s * .85), .16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); tw.tween_interval(dauer); tw.tween_property(mi, "scale", Vector3(.01, .01, .01), .25); tw.tween_callback(mi.queue_free)
	funken(p + Vector3(0, .4, 0), 3, f, {"n": 26, "v": 6.0, "g": .24, "r": r * .5, "l": .8}); funken(p, 5, Color(.9, .97, 1, .6), {"n": 14, "v": 3.0, "g": 1.3, "r": r * .6, "l": .9, "auf": .4})
func _eis() -> MeshInstance3D:
	if _eism == null: _eism = ShaderMaterial.new(); _eism.shader = load("res://shaders/eis.gdshader")
	var mi := MeshInstance3D.new(); mi.mesh = Spiel.ich.bauten.netz("kristall"); mi.material_override = _eism; mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; return mi
func elementstoss(p: Vector3, e: String, r: float) -> void:
	var f: Color = Daten.FARBE[e]; ring(p + Vector3(0, .25, 0), r, f, .5)
	match e:
		"glut": huelle("flamme", p, r * .55, r * .8, Color(1, .42, .14), .5); funken(p + Vector3(0, .6, 0), 4, Color(1, .56, .2), {"n": 26, "v": 7.0, "g": .7, "r": r * .3, "auf": 3.0, "l": .7}); funken(p, 5, Color(.25, .18, .20, .5), {"n": 8, "v": 3.0, "g": 1.4, "auf": 2.0, "l": 1.0})
		"frost": funken(p + Vector3(0, .6, 0), 3, f, {"n": 26, "v": 7.0, "g": .3, "l": .7}); funken(p + Vector3(0, .4, 0), 5, Color(.88, .96, 1, .5), {"n": 10, "v": 3.0, "g": 1.2, "l": .9})
		"blitz":
			for i in 4: var a := randf() * TAU; blitz(p + Vector3(0, .8, 0), p + Vector3(cos(a), randf_range(-.1, .8), sin(a)) * r * .8, f, .12)
			funken(p + Vector3(0, .6, 0), 1, f, {"n": 18, "v": 8.0, "g": .4, "l": .45})
		"wind": huelle("wirbel", p, r * .6, r * .7, f, .5); funken(p + Vector3(0, .5, 0), 2, Color(.75, 1, .85), {"n": 18, "v": 6.0, "g": .28, "auf": 1.0, "l": .8})
		_: funken(p + Vector3(0, .6, 0), 1, f, {"n": 12, "v": 6.0, "g": .3, "l": .4})
func licht(p: Vector3, f: Color, st := 3.0, r := 8.0, dauer := .3) -> void: var l := OmniLight3D.new(); l.light_color = f; l.light_energy = st; l.omni_range = r; l.shadow_enabled = false; add_child(l); l.global_position = p; var tw := l.create_tween(); tw.tween_property(l, "light_energy", 0.0, dauer); tw.tween_callback(l.queue_free)
