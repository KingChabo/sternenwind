class_name Bauten extends Node3D
## Buildings from tools/bauten.py: load, place, solid bodies. Places are laid out from welt.json
static var _netze := {}
static var _formen := {}
var w: Welt
var mats := {}
var dreher := []            # [node, axis, speed]
var gehen := []             # free spots in the village for its people
var lichter := []           # spots for lantern light
var rng := RandomNumberGenerator.new()
const WEIT := {"haus0": 1100, "haus1": 1100, "haus2": 1100, "halle": 1500, "muehle": 1800, "fluegel": 1800, "tor": 900, "mondtor": 1100, "weltentor": 1600, "schrein": 1800, "schrein_klein": 700, "pavillon": 2200, "sternwarte": 3200, "arena": 900, "windsaeule": 900, "bogen": 600, "saeule": 700, "saeule_bruch": 500, "wachturm": 600, "zelt": 420, "totem": 400, "schmiede": 1500, "insel_gross": 6000, "insel_mittel": 6000, "insel_klein": 5000, "tempel": 5000, "mauer0": 450, "mauer1": 450, "palisade": 300, "banner": 350, "steg": 400, "platz": 400}
const LUFT := ["laterne", "zaun", "banner", "fluegel", "steinlaterne", "faesser", "tafel", "ring", "kristall", "feuerstelle"]      # no exact shape

static func netz(n: String) -> ArrayMesh:
	if _netze.is_empty():
		var f := FileAccess.open("res://assets/gen/bauten.bin", FileAccess.READ); var k: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8())
		for q: String in k:
			var nv := int(k[q]); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = f.get_buffer(nv * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(nv * 12).to_vector3_array(); a[Mesh.ARRAY_COLOR] = f.get_buffer(nv * 16).to_color_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(nv * 8).to_vector2_array(); a[Mesh.ARRAY_TEX_UV2] = f.get_buffer(nv * 8).to_vector2_array()
			var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); _netze[q] = m
	return _netze[n]
static func form(n: String, s := 1.0) -> Shape3D:
	var k := "%s_%.2f" % [n, s]
	if not _formen.has(k):
		var p: PackedVector3Array = netz(n).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		if s != 1.0: for i in p.size(): p[i] *= s
		var c := ConcavePolygonShape3D.new(); c.set_faces(p); c.backface_collision = true; _formen[k] = c
	return _formen[k]
func mat(art := "", p := {}) -> ShaderMaterial:
	if art != "" and mats.has(art): return mats[art]
	var m := w.mat("bau", p)
	if art != "": mats[art] = m
	return m
func teil(n: String, m: ShaderMaterial = null, weit := -1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = netz(n); mi.material_override = m if m else mat("n"); mi.visibility_range_end = weit if weit > 0 else WEIT.get(n, 220.0); mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if mi.visibility_range_end > 1000: mi.extra_cull_margin = 4.0
	return mi
## place something; dreh in radians. fest: with a solid shape
func stell(n: String, p: Vector3, dreh := 0.0, s := 1.0, m: ShaderMaterial = null, fest := true) -> MeshInstance3D:
	var mi := teil(n, m); mi.position = p; mi.rotation.y = dreh; mi.scale = Vector3.ONE * s; add_child(mi)
	if fest and not n in LUFT:
		var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("bau"); var c := CollisionShape3D.new(); c.shape = form(n, s); b.add_child(c); b.position = p; b.rotation.y = dreh; add_child(b)
	if n == "laterne": lichter.append(p + Basis(Vector3.UP, dreh) * Vector3(0, 2.2, .65))
	elif n == "steinlaterne": lichter.append(p + Vector3(0, 1.7, 0))
	return mi
func an(n: String, x: float, z: float, dreh := 0.0, s := 1.0, m: ShaderMaterial = null, dy := 0.0) -> MeshInstance3D: return stell(n, w.auf(x, z) + Vector3(0, dy, 0), dreh, s, m)
var _wp := {}               # path points in cells of 32 m
func _wegab(x: float, z: float) -> float:
	if _wp.is_empty():
		for g: Array in w.info.wege: for q: Array in g: var k := Vector2i(floori(float(q[0]) / 32), floori(float(q[1]) / 32)); _wp.get_or_add(k, []).append(Vector2(q[0], q[1]))
	var b := 32.0; var c := Vector2i(floori(x / 32), floori(z / 32))
	for j in range(-1, 2): for i in range(-1, 2): for q: Vector2 in _wp.get(c + Vector2i(i, j), []): b = minf(b, q.distance_to(Vector2(x, z)))
	return b
func _frei(x: float, z: float, r: float) -> bool: return _wegab(x, z) > r + 2.6 and w.wasser(x, z) < -1e6
func _zu(p: Vector2, c: Vector2) -> float: return atan2(c.x - p.x, c.y - p.y)

func baue(welt: Welt) -> void:
	w = welt; rng.seed = 7; mat("n"); mat("alt", {"moos": 1.0}); mat("insel", {"moos": 2.0})
	for k: String in w.info.orte:
		var o: Dictionary = w.info.orte[k]; var c := Vector2(o.x, o.z)
		match String(o.art):
			"dorf": _dorf(c, o)
			"baum": _baum(c)
			"schrein": _schrein(c, o)
			"pavillon": _pavillon(c, o)
			"turm": _sternwarte(c, o)
			"boss": _arena(c, o)
			"ruine": (_schmiede if k == "schmiede" else _ruine).call(c, o)
			"insel": _aeris(Vector3(o.x, o.y, o.z))
			"aufwind": _aufwind(c)
	for q: Array in w.info.lager: _lager(Vector3(q[0], q[1], q[2]))

## points where paths leave a circle around c: [spot, outward direction]
func _wege(c: Vector2, r: float) -> Array:
	var L := []
	for g: Array in w.info.wege:
		for i in range(1, g.size()):
			var a := Vector2(g[i - 1][0], g[i - 1][1]); var b := Vector2(g[i][0], g[i][1])
			if (a.distance_to(c) < r) != (b.distance_to(c) < r): L.append([b, (b - a).normalized() * (1.0 if b.distance_to(c) > a.distance_to(c) else -1.0)])
	return L
func _dorf(c: Vector2, o: Dictionary) -> void:
	an("platz", c.x, c.y, 0, .86, null, -.12); an("brunnen", c.x, c.y, .4, 1.15, null, .15); var L := _wege(c, float(o.r) - 6)
	for q: Array in L:
		var d: Vector2 = q[1]; an("tor", q[0].x, q[0].y, atan2(d.x, d.y)); var s := Vector2(-d.y, d.x)
		for v: int in [-1, 1]: an("banner", q[0].x + s.x * v * 6.5 - d.x * 3, q[0].y + s.y * v * 6.5 - d.y * 3, atan2(d.x, d.y) + (PI if v < 0 else 0.0))
	var H := ["haus0", "haus1", "haus2"]; var n := 0
	var ha := -.9
	for k in 60: if not _frei(c.x + cos(ha) * 33, c.y + sin(ha) * 33, 7.0): ha += .1
	var hp := c + Vector2(cos(ha), sin(ha)) * 33; an("halle", hp.x, hp.y, _zu(hp, c)); var haus := [hp]
	for ring: Array in [[31.0, 12], [52.0, 18], [72.0, 20]]:
		for i in int(ring[1]):
			var a: float = TAU * i / ring[1] + ring[0] * .13; var p: Vector2 = c + Vector2(cos(a), sin(a)) * (float(ring[0]) + rng.randf_range(-2.5, 2.5)); var ok := _frei(p.x, p.y, 5.6)
			for q: Vector2 in haus: ok = ok and q.distance_to(p) > 14.5
			if not ok: continue
			haus.append(p); var z := _zu(p, c) + rng.randf_range(-.18, .18); an(H[n % 3], p.x, p.y, z, 1.0, null, .1); n += 1; var v := Vector2(sin(z), cos(z)); var s := Vector2(v.y, -v.x)
			an("faesser", p.x + s.x * 4.6 + v.x * 2.2, p.y + s.y * 4.6 + v.y * 2.2, z + rng.randf() * 3) if n % 2 else null
			if ring[0] > 45: for k in 3: an("zaun", p.x - v.x * 6.5 + s.x * (k - 1) * 3.0, p.y - v.y * 6.5 + s.y * (k - 1) * 3.0, z)
			gehen.append(w.auf(p.x + v.x * 5.5, p.y + v.y * 5.5))
	for i in 3: var a := 1.1 + i * 2.1; var p := c + Vector2(cos(a), sin(a)) * 16.5; an("stand%d" % i, p.x, p.y, _zu(p, c)); gehen.append(w.auf(p.x - cos(a) * 3, p.y - sin(a) * 3))
	for i in 8: var a := i * PI / 4 + .2; if _wegab(c.x + cos(a) * 13.4, c.y + sin(a) * 13.4) > 3.0: an("laterne", c.x + cos(a) * 13.4, c.y + sin(a) * 13.4, _zu(c + Vector2(cos(a), sin(a)), c))
	for g: Array in w.info.wege:
		for i in range(3, g.size() - 1, 3):
			var a := Vector2(g[i][0], g[i][1])
			if a.distance_to(c) < o.r + 30 and a.distance_to(c) > 18: var d := (Vector2(g[i + 1][0], g[i + 1][1]) - a).normalized(); var s := Vector2(-d.y, d.x) * (1.0 if i % 2 else -1.0); an("laterne", a.x + s.x * 3.9, a.y + s.y * 3.9, atan2(-s.x, -s.y))
	for i in 3:
		var best := Vector2.ZERO; var by := -1e9
		for k in 40: var a := i * 2.1 + k * .05; var p := c + Vector2(cos(a), sin(a)) * (float(o.r) + 6 + i * 4); var y := w.h(p.x, p.y); if y > by and _frei(p.x, p.y, 6) and w.normale(p.x, p.y).y > .93: best = p; by = y
		if by > -1e8: var z := _zu(best, c) + .5; an("muehle", best.x, best.y, z); var f := stell("fluegel", w.auf(best.x, best.y) + Vector3(sin(z), 0, cos(z)) * 3.9 + Vector3(0, 8.7, 0), z); dreher.append([f, Vector3(0, 0, 1), .5]); haus.append(best)
func _baum(c: Vector2) -> void:
	var mi := MeshInstance3D.new(); mi.mesh = Welt.flora()["linde1_0"]; mi.material_override = w.mat("flora", {"hell": Vector3(.72, .88, .46), "dunkel": Vector3(.24, .52, .40), "neben": Vector3(.92, .94, .55)}); mi.position = w.auf(c.x, c.y) - Vector3(0, 1.0, 0); mi.scale = Vector3.ONE * 4.6; mi.extra_cull_margin = 10; add_child(mi)
	var b := StaticBody3D.new(); b.collision_layer = 1; var k := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = 1.9; cy.height = 22; k.shape = cy; b.add_child(k); b.position = w.auf(c.x, c.y) + Vector3(0, 9, 0); add_child(b)
	for i in 6: var a := i * TAU / 6 + .3; an("steinlaterne", c.x + cos(a) * 9, c.y + sin(a) * 9, -a)
	for i in 3: var a := i * TAU / 3 + 1; an("saeule_stumpf", c.x + cos(a) * 14, c.y + sin(a) * 14, a, 1, mats.alt)
func _ein(c: Vector2, r: float) -> Vector2:
	var L := _wege(c, r); return L[0][1] if L.size() else (Vector2(-120, 560) - c).normalized()
func _schrein(c: Vector2, _o: Dictionary) -> void:
	var d := _ein(c, 30); var s := Vector2(-d.y, d.x); var z := atan2(d.x, d.y); var p := c - d * 14; an("schrein", p.x, p.y, z, 1.15)
	for i in 3: var q := c + d * (6 + i * 16); an("mondtor", q.x, q.y, z)
	for i in 7: for v: int in [-1, 1]: var q := c + d * (2 + i * 7.5) + s * v * 5.4; an("steinlaterne", q.x, q.y, z)
	for v: int in [-1, 1]: var q := c - d * 6 + s * v * 20; an("schrein_klein", q.x, q.y, z - v * .5)
func _pavillon(c: Vector2, _o: Dictionary) -> void:
	var d := _ein(c, 26); var z := atan2(d.x, d.y); an("pavillon", c.x, c.y, z)
	for i in 8: var a := i * PI / 4 + PI / 8; an("steinlaterne", c.x + cos(a) * 13.5, c.y + sin(a) * 13.5, -a)
	for v: int in [-1, 1]: var q := c + d * 15 + Vector2(-d.y, d.x) * v * 6; an("banner", q.x, q.y, z)
func _sternwarte(c: Vector2, _o: Dictionary) -> void:
	var d := _ein(c, 30); an("sternwarte", c.x, c.y, atan2(d.x, d.y))
	for i in 9: var a := i * TAU / 9; var p := c + Vector2(cos(a), sin(a)) * 21; if _frei(p.x, p.y, 1.5): an(["saeule", "saeule_bruch", "saeule_stumpf"][i % 3], p.x, p.y, a, 1.0, mats.alt)
	for i in 4: var a := i * TAU / 4 + .6; an("steinlaterne", c.x + cos(a) * 12, c.y + sin(a) * 12, -a)
func _arena(c: Vector2, o: Dictionary) -> void:
	an("arena", c.x, c.y, 0, 1, mats.alt)
	for i in 12:
		var a := i * TAU / 12 + .13; var p := c + Vector2(cos(a), sin(a)) * 27.5
		if _frei(p.x, p.y, 1.0): an(["saeule", "saeule_bruch", "saeule", "saeule_stumpf"][i % 4] if o.boss != "glutritter" else ["saeule_bruch", "saeule_stumpf"][i % 2], p.x, p.y, a, 1.25, mats.alt)
	var d := _ein(c, 28); var q := c + d * 31; an("bogen", q.x, q.y, atan2(d.x, d.y), 1.35, mats.alt)
func _ruine(c: Vector2, _o: Dictionary) -> void:
	for i in 7:
		var a := i * TAU / 7 + rng.randf() * .3; var p := c + Vector2(cos(a), sin(a)) * rng.randf_range(7, 13)
		if w.wasser(p.x, p.y) < -1e6: an(["saeule_bruch", "mauer0", "saeule", "bogen", "mauer1", "saeule_stumpf", "saeule"][i], p.x, p.y, -a + PI / 2, 1, mats.alt)
func _schmiede(c: Vector2, o: Dictionary) -> void:
	an("schmiede", c.x, c.y, atan2(_ein(c, 20).x, _ein(c, 20).y), 1.2); _ruine(c + Vector2(4, 3), o)
func _aufwind(c: Vector2) -> void:
	an("platz", c.x, c.y, 0, 1.0, mats.alt)
	for i in 6: var a := i * TAU / 6; an("saeule" if i % 2 else "saeule_bruch", c.x + cos(a) * 17, c.y + sin(a) * 17, a, 1.2, mats.alt)
func _aeris(p: Vector3) -> void:
	var m: ShaderMaterial = mats.insel; stell("insel_gross", p, 0, 1, m); stell("arena", p + Vector3(0, -.1, 22), 0, 1.15, null); stell("tempel", p + Vector3(0, 0, -48), 0, 1.2, null)
	for i in 10: var a := -2.4 + i * .53; stell("saeule", p + Vector3(cos(a) * 34, 0, 22 + sin(a) * 34), a, 1.4, null) if absf(a + PI / 2) > .5 else null
	for q: Array in [["insel_mittel", 128, 18, 40, 1.0], ["insel_mittel", -124, 30, -38, 1.1], ["insel_mittel", -70, 14, 118, .8], ["insel_klein", 96, 44, -76, 1.0], ["insel_klein", -96, 52, 60, 1.2], ["insel_klein", 60, -14, 122, 1.3], ["insel_klein", 8, 34, -132, 1.5]]: stell(q[0], p + Vector3(q[1], q[2], q[3]), q[1], q[4], m)
	var f := Welt.flora(); var i := 0
	for q: Array in [[-52, 0, .95], [-60, 30, 1.1], [58, -8, 1.0], [62, 28, .9], [-40, 62, 1.0], [38, 66, 1.05], [-48, -34, 1.1], [50, -40, 1.0], [-14, 76, .8], [16, -78, .9], [-22, -76, .9]]:
		var mi := MeshInstance3D.new(); mi.mesh = f["kirsche%d_0" % (i % 2)] if i % 3 else f["linde%d_0" % (i % 2)]; mi.material_override = _bm("k" if i % 3 else "l"); mi.position = p + Vector3(q[0], -.2, q[1]); mi.rotation.y = i * 1.7; mi.scale = Vector3.ONE * float(q[2]) * 1.4; mi.extra_cull_margin = 4; add_child(mi); i += 1
func _bm(k: String) -> ShaderMaterial:
	if not mats.has("b" + k): mats["b" + k] = w.mat("flora", {"hell": Vector3(1, .83, .87), "dunkel": Vector3(.88, .53, .67), "neben": Vector3(1, .93, .94)} if k == "k" else {"hell": Vector3(.66, .84, .44), "dunkel": Vector3(.24, .50, .36), "neben": Vector3(.86, .90, .50)})
	return mats["b" + k]
func _lager(p: Vector3) -> void:
	var a0 := rng.randf() * TAU
	for i in 3: var a := a0 + 1.0 + i * 1.5; var q := Vector2(p.x + cos(a) * 7.2, p.z + sin(a) * 7.2); if w.wasser(q.x, q.y) < -1e6: an("zelt" if i < 2 else "wachturm", q.x, q.y, _zu(q, Vector2(p.x, p.z)) - .5)
	for i in 5: var a := a0 + i * .75 + .6; var q := Vector2(p.x + cos(a) * 11.5, p.z + sin(a) * 11.5); if _frei(q.x, q.y, .5): an("palisade", q.x, q.y, -a + PI / 2)
	an("feuerstelle", p.x, p.z); an("totem", p.x + cos(a0 - .5) * 6, p.z + sin(a0 - .5) * 6, _zu(Vector2(cos(a0 - .5), sin(a0 - .5)), Vector2.ZERO) + PI)
func _process(d: float) -> void:
	for q: Array in dreher: q[0].rotate_object_local(q[1], q[2] * d)
