class_name Kristall extends MeshInstance3D
## Cut star made of real shards. Level 3: four points, 4: eight, 5: sixteen with golden rings
const TIEF := {3: Color(.07, .13, .52), 4: Color(.22, .05, .50), 5: Color(.86, .36, .10)}
static var _n := {}
var m: ShaderMaterial; var stufe := 3; var schein: MeshInstance3D; var sm: ShaderMaterial; var ringe := []; var platzt := -1.0; var tempo := 1.0; var rm: StandardMaterial3D
static func neu(s: int, mit_schein := true, f := Color.TRANSPARENT) -> Kristall:
	var k := Kristall.new(); k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; k.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; k.m = ShaderMaterial.new(); k.m.shader = load("res://shaders/kristall.gdshader"); k.material_override = k.m; k.extra_cull_margin = 14.0
	if mit_schein: k.schein = MeshInstance3D.new(); k.schein.mesh = QuadMesh.new(); k.sm = Fx.mat("schein", Color.WHITE); k.schein.material_override = k.sm; k.schein.scale = Vector3.ONE * 7; k.schein.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; k.add_child(k.schein)
	k.werde(s, f); return k
func werde(s: int, f := Color.TRANSPARENT) -> void:
	stufe = s; mesh = netz(s); var c: Color = Daten.SELTEN[s] if f.a == 0 else f; m.set_shader_parameter("farbe", c); m.set_shader_parameter("tief", TIEF[s] if f.a == 0 else f.darkened(.65)); if sm: sm.set_shader_parameter("farbe", c)
	for r: Node3D in ringe: r.queue_free()
	ringe = []
	if s == 5:
		rm = StandardMaterial3D.new(); rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; rm.albedo_color = Color(1.0, .72, .32); rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; rm.disable_fog = true
		for q: Array in [[1.34, .010], [1.42, .004]]: var r := MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = q[0] - q[1]; tm.outer_radius = q[0] + q[1]; tm.rings = 96; tm.ring_segments = 6; r.mesh = tm; r.material_override = rm; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(r); ringe.append(r)
func riss(x: float) -> void: m.set_shader_parameter("riss", x)
func platze(kraft := 1.0, bleib := 2.2) -> void: platzt = 0.0001; m.set_shader_parameter("kraft", kraft); m.set_shader_parameter("bleib", bleib); m.set_shader_parameter("riss", 1.0)
func _process(dt: float) -> void:
	if ruhe > 0:
		if Spiel.ich and Spiel.ich.kam and global_position.distance_squared_to(Spiel.ich.kam.global_position) > 4900.0: return   # far away: nothing to do
		drehe(dt, ruhe)
	for i in ringe.size(): var r: Node3D = ringe[i]; var z := Time.get_ticks_msec() * .001; r.rotation = Vector3(PI / 2 + sin(z * (.7 + .3 * i) + i) * .5, 0, cos(z * .6 + i * 2) * .5); if platzt > 0: r.scale = Vector3.ONE * (1 + 7 * (1 - exp(-3 * platzt)))
	if platzt > 0:
		if schein: schein.global_position = global_position + Vector3(0, 0, -hinter)
		platzt += dt * tempo; m.set_shader_parameter("platz", platzt); if rm: rm.albedo_color.a = clampf(1 - platzt * 1.6, 0, 1)
		if sm: sm.set_shader_parameter("welle", clampf(platzt * 1.5, 0, 1)); sm.set_shader_parameter("st", maxf(0, 1.1 - platzt * 2.6) + maxf(0, .34 - platzt * .16)); sm.set_shader_parameter("strahl", maxf(0, 2.2 - platzt * 1.6)); sm.set_shader_parameter("kreuz", maxf(0, 1 - platzt * 2))
		if platzt > 4.5: queue_free()
## floats with its face to the front: turns in the plane and only tilts slightly
var lauf := 0.0; var ruhe := 0.0; var hinter := 0.0   # how far the glow sits behind the star (Star Call only)
func drehe(dt: float, v: float) -> void: lauf += dt * v; rotation = Vector3(cos(lauf * .47) * .26, sin(lauf * .61) * .46, lauf * .22)
static func netz(s: int) -> ArrayMesh:
	if _n.has(s): return _n[s]
	var la: Array = {3: [1.0], 4: [1.0, .56], 5: [1.10, .44, .76, .44]}[s]; var tal: float = {3: .235, 4: .27, 5: .31}[s]; var di: float = {3: .23, 4: .26, 5: .30}[s]; var n: int = {3: 4, 4: 8, 5: 16}[s]
	var P := PackedVector3Array(); var N := PackedVector3Array(); var K := PackedColorArray(); var U := PackedVector2Array(); var c0 := PackedFloat32Array(); var c1 := PackedFloat32Array(); var g := RandomNumberGenerator.new(); g.seed = 7 + s; var F := Vector3(0, 0, di); var B := Vector3(0, 0, -di); var cut := [0.0, .34, .67, 1.0]
	for i in n:
		var w := i * TAU / n + PI / 2; var T := Vector3(cos(w), sin(w), 0) * float(la[i % la.size()])
		for sd: float in [-1.0, 1.0]:
			var wv := w + sd * PI / n; var V := Vector3(cos(wv), sin(wv), 0) * tal
			for k in 3:
				var a: float = cut[k]; var b: float = cut[k + 1]; var q := [F.lerp(T, a), B.lerp(T, a), V.lerp(T, a), F.lerp(T, b), B.lerp(T, b), V.lerp(T, b)]; var m0 := Vector3.ZERO; for x: Vector3 in q: m0 += x / 6.0
				var zf := g.randf(); var ax := Vector3(g.randfn(), g.randfn(), g.randfn()).normalized(); var sp := g.randf_range(.5, 1.0) * (1 if g.randf() < .5 else -1)
				for fl: Array in [[0, 2, 5, 3, 0], [1, 2, 5, 4, 0], [0, 1, 4, 3, 1], [0, 1, 2, -1, 1], [3, 4, 5, -1, 1]]:
					var e: Array = [[fl[0], fl[1], fl[2]]] if fl[3] < 0 else [[fl[0], fl[1], fl[2]], [fl[0], fl[2], fl[3]]]
					for j in e.size():
						var x: Vector3 = q[e[j][0]]; var y: Vector3 = q[e[j][1]]; var z: Vector3 = q[e[j][2]]; var no := (y - x).cross(z - x); if no.length() < 1e-7: continue
						no = no.normalized(); if no.dot((x + y + z) / 3 - m0) < 0: no = -no
						var ba := [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1)]; if e.size() == 2: ba = [Color(1, 1, 0), Color(0, 1, 0), Color(0, 1, 1)] if j == 0 else [Color(1, 0, 1), Color(0, 1, 1), Color(0, 0, 1)]
						for v in 3: P.append([x, y, z][v]); N.append(no); K.append(ba[v]); U.append(Vector2(fl[4], 0)); c0.append_array([m0.x, m0.y, m0.z, zf]); c1.append_array([ax.x, ax.y, ax.z, sp])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = P; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = K; A[Mesh.ARRAY_TEX_UV2] = U; A[Mesh.ARRAY_CUSTOM0] = c0; A[Mesh.ARRAY_CUSTOM1] = c1
	var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)); _n[s] = am; return am
