class_name Welt extends Node3D
## The big map: ground in tiles, grass and plants around the camera, water, solid bodies around the hero
const CH := 128
static var N := 5120          # edge length in m, per world
static var HA := 2560.0       # half an edge
var art := "haupt"
## colours per world: meadow (5 regions x 3 shades), path, rock, beach, water, trees
const PAL := {
	"haupt": {wiese = [Vector3(.38, .66, .30), Vector3(.56, .77, .32), Vector3(.74, .82, .38), Vector3(.42, .67, .46), Vector3(.60, .78, .48), Vector3(.90, .72, .74), Vector3(.74, .67, .30), Vector3(.88, .77, .36), Vector3(.90, .61, .30), Vector3(.76, .84, .95), Vector3(.86, .91, .97), Vector3(.93, .95, .98), Vector3(.34, .31, .36), Vector3(.50, .42, .42), Vector3(.74, .53, .38)],
		weg = [Vector3(.86, .76, .58), Vector3(.88, .78, .70), Vector3(.90, .76, .54), Vector3(.76, .80, .88), Vector3(.52, .42, .42)], fels = [Vector3(.66, .63, .60), Vector3(.68, .60, .62), Vector3(.80, .70, .56), Vector3(.58, .66, .80), Vector3(.36, .29, .33)], sand = [Vector3(.97, .90, .74), Vector3(.50, .45, .48)], wasser = [Vector3(.36, .86, .82), Vector3(.14, .62, .78), Vector3(.07, .34, .66)], baum = {}},
	"selun": {wiese = [Vector3(.22, .42, .60), Vector3(.32, .58, .72), Vector3(.52, .80, .86), Vector3(.44, .32, .66), Vector3(.60, .44, .80), Vector3(.88, .68, .94), Vector3(.4, .4, .6), Vector3(.5, .5, .7), Vector3(.6, .6, .8), Vector3(.44, .50, .76), Vector3(.58, .66, .90), Vector3(.80, .88, .99), Vector3(.3, .3, .5), Vector3(.4, .4, .6), Vector3(.5, .5, .7)],
		weg = [Vector3(.70, .74, .92), Vector3(.82, .74, .94), Vector3(.7, .7, .9), Vector3(.80, .86, .98), Vector3(.6, .6, .8)], fels = [Vector3(.46, .50, .72), Vector3(.54, .46, .74), Vector3(.5, .5, .7), Vector3(.50, .58, .86), Vector3(.4, .4, .6)], sand = [Vector3(.78, .80, .96), Vector3(.5, .5, .7)], wasser = [Vector3(.62, .72, 1.0), Vector3(.30, .34, .82), Vector3(.13, .12, .44)],
		baum = {"linde": [Color(.46, .74, .92), Color(.14, .26, .58), Color(.74, .92, 1)], "birke": [Color(.62, .78, .98), Color(.24, .34, .70), Color(.86, .90, 1)], "kirsche": [Color(.88, .70, 1), Color(.46, .28, .78), Color(1, .86, 1)], "tanne": [Color(.56, .74, .98), Color(.14, .20, .52), Color(.80, .90, 1)], "busch": [Color(.44, .70, .88), Color(.16, .24, .54), Color(.80, .70, 1)], "beere": [Color(.72, .96, 1), Color(.20, .28, .58), Color(.9, .8, 1)]}},
	"solmar": {wiese = [Vector3(.52, .62, .28), Vector3(.70, .74, .32), Vector3(.92, .80, .40), Vector3(.6, .6, .3), Vector3(.7, .7, .4), Vector3(.8, .8, .4), Vector3(.90, .62, .30), Vector3(.97, .76, .38), Vector3(1.0, .88, .54), Vector3(.8, .7, .5), Vector3(.8, .7, .5), Vector3(.9, .8, .6), Vector3(.64, .32, .28), Vector3(.80, .44, .32), Vector3(.94, .62, .38)],
		weg = [Vector3(.94, .82, .60), Vector3(.9, .8, .6), Vector3(.98, .86, .62), Vector3(.9, .8, .6), Vector3(.88, .62, .48)], fels = [Vector3(.82, .62, .48), Vector3(.8, .6, .5), Vector3(.92, .62, .44), Vector3(.8, .6, .5), Vector3(.74, .38, .34)], sand = [Vector3(1.0, .88, .64), Vector3(.90, .62, .48)], wasser = [Vector3(1.0, .80, .62), Vector3(.90, .50, .48), Vector3(.48, .24, .44)],
		baum = {"linde": [Color(.80, .82, .34), Color(.36, .46, .22), Color(1, .84, .40)], "birke": [Color(.92, .80, .36), Color(.56, .46, .22), Color(1, .72, .34)], "ginkgo": [Color(1, .66, .30), Color(.72, .28, .20), Color(1, .80, .44)], "dorn": [Color(.74, .34, .26), Color(.34, .14, .16), Color(.9, .5, .3)], "busch": [Color(.94, .74, .34), Color(.54, .38, .20), Color(1, .58, .34)], "beere": [Color(1, .50, .36), Color(.44, .34, .20), Color(1, .80, .40)]}}}
const ARTEN := {   # mesh, size, range near/middle, far?, trunk radius, colours light/dark/side
	"linde": {netz = ["linde0", "linde1"], g = 1.0, nah = 48.0, mitte = 170.0, fern = true, stamm = .34, farbe = [Color(.58, .79, .33), Color(.17, .43, .30), Color(.80, .86, .42)]},
	"birke": {netz = ["linde1"], g = .85, nah = 48.0, mitte = 170.0, fern = true, stamm = .30, farbe = [Color(.77, .87, .42), Color(.33, .58, .32), Color(.92, .86, .46)]},
	"kirsche": {netz = ["kirsche0", "kirsche1"], g = 1.05, nah = 48.0, mitte = 170.0, fern = true, stamm = .30, farbe = [Color(1, .83, .87), Color(.88, .53, .67), Color(1, .93, .94)]},
	"ginkgo": {netz = ["ginkgo0", "ginkgo1"], g = 1.0, nah = 48.0, mitte = 170.0, fern = true, stamm = .28, farbe = [Color(1, .82, .34), Color(.76, .42, .17), Color(.98, .64, .28)]},
	"tanne": {netz = ["tanne0", "tanne1"], g = 1.1, nah = 48.0, mitte = 170.0, fern = true, stamm = .28, schnee = 1.0, farbe = [Color(.42, .68, .46), Color(.10, .29, .33), Color(.52, .74, .46)]},
	"dorn": {netz = ["dorn0", "dorn1"], g = 1.1, nah = 48.0, mitte = 170.0, fern = true, stamm = .24, farbe = [Color(.5, .4, .4), Color(.2, .15, .2), Color(.5, .3, .3)]},
	"busch": {netz = ["busch0", "busch1"], g = 1.0, nah = 36.0, mitte = 110.0, farbe = [Color(.54, .76, .34), Color(.18, .43, .28), Color(.74, .82, .38)]},
	"beere": {netz = ["busch1"], g = .8, nah = 36.0, mitte = 110.0, farbe = [Color(.96, .42, .40), Color(.22, .42, .26), Color(.98, .60, .36)]},
	"fels": {netz = ["fels0", "fels1", "fels2"], g = 1.0, nah = 60.0, mitte = 170.0, fern = true, fest = true},
	"stein": {netz = ["stein0"], g = 1.0, nah = 26.0, mitte = 80.0},
	"basalt": {netz = ["basalt0"], g = 1.0, nah = 60.0, mitte = 170.0, fern = true, fest = true},
	"kristall": {netz = ["kristall"], g = .8, nah = 40.0, mitte = 150.0, farbe = [Color(.62, .92, 1), Color(.20, .45, .90), Color(.6, .9, 1)]},
	"blume": {netz = ["blume"], g = 1.0, nah = 22.0, mitte = 62.0}}
static var _flora := {}
var H := PackedFloat32Array(); var _reg: PackedByteArray; var _bod: PackedByteArray; var _nor: PackedByteArray
var info := {}
var tex := {}
var mats := {}
var pfl := {}                 # kind -> {start, data}
var dichte := 1.0            # amount of grass (setting)
var _zellen := {}; var _soll := []; var _letzt := Vector2(1e9, 1e9)
var _gras := []              # [mesh node, grid, half count]
var _kacheln := {}; var _pool: Array[StaticBody3D] = []; var _formen := {}; var _fest_bei := Vector3(1e9, 0, 0)
var meer: MeshInstance3D

func h(x: float, z: float) -> float:
	var u := clampf(x + HA, 0, N - 1.001); var v := clampf(z + HA, 0, N - 1.001); var i := int(u); var j := int(v); u -= i; v -= j; var o := j * N + i; return lerpf(lerpf(H[o], H[o + 1], u), lerpf(H[o + N], H[o + N + 1], u), v)
func auf(x: float, z: float) -> Vector3: return Vector3(x, h(x, z), z)
func normale(x: float, z: float) -> Vector3: return Vector3(h(x - 1, z) - h(x + 1, z), 2.0, h(x, z - 1) - h(x, z + 1)).normalized()
## shares of Linden, Rose, Gold, Frost, Ember
func region(x: float, z: float) -> PackedFloat32Array:
	var o := (clampi(int((z + HA) / 4.0), 0, N / 4 - 1) * (N / 4) + clampi(int((x + HA) / 4.0), 0, N / 4 - 1)) * 4; var r := PackedFloat32Array([0, _reg[o] / 255.0, _reg[o + 1] / 255.0, _reg[o + 2] / 255.0, _reg[o + 3] / 255.0]); r[0] = maxf(0.0, 1.0 - r[1] - r[2] - r[3] - r[4]); return r
## sealed regions: share 0 (free) to 1 (deep inside); the wall stands at .5
var zu := PackedInt32Array()
func _sp(i: int, j: int) -> float:
	var a := (clampi(j, 0, N / 4 - 1) * (N / 4) + clampi(i, 0, N / 4 - 1)) * 4; var s := 0; for g in zu: s += _reg[a + g - 1]
	return s / 255.0
func sperre(x: float, z: float) -> float:
	if zu.is_empty(): return 0.0
	var u := (x + HA) / 4.0 - .5; var v := (z + HA) / 4.0 - .5; var i := floori(u); var j := floori(v); return lerpf(lerpf(_sp(i, j), _sp(i + 1, j), u - i), lerpf(_sp(i, j + 1), _sp(i + 1, j + 1), u - i), v - j)
const SFARBE := [Color.WHITE, Color(1, .48, .72), Color(1, .74, .26), Color(.46, .78, 1), Color(1, .40, .22)]
var siegel: MeshInstance3D; var sperrbild: ImageTexture
func versiegele(L: PackedInt32Array, weich := false) -> void:
	zu = L
	var alt := siegel; siegel = null
	if alt and weich:
		var tw := alt.create_tween(); tw.tween_method(func(q: float) -> void: (alt.material_override as ShaderMaterial).set_shader_parameter("an", q), 1.0, 0.0, 5.0); tw.tween_callback(alt.queue_free)
	elif alt: alt.queue_free()
	var m := N / 32; var im := Image.create_empty(m, m, false, Image.FORMAT_RGBA8); if zu.size(): for j in m: for i in m: var s := _sp(i * 8 + 4, j * 8 + 4); im.set_pixel(i, j, Color(.17, .13, .33, smoothstep(.35, .65, s) * .80 * smoothstep(-9.0, 1.0, H[(j * 32 + 16) * N + i * 32 + 16])))
	sperrbild = ImageTexture.create_from_image(im); if zu.is_empty(): return
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := N / 16; var W := PackedFloat32Array(); W.resize((n + 1) * (n + 1)); var lang := 0.0
	for j in n + 1: for i in n + 1: W[j * (n + 1) + i] = _sp(i * 4, j * 4)
	for j in n:
		for i in n:
			var e := [W[j * (n + 1) + i], W[j * (n + 1) + i + 1], W[(j + 1) * (n + 1) + i + 1], W[(j + 1) * (n + 1) + i]]; var k := int(e[0] > .5) + int(e[1] > .5) + int(e[2] > .5) + int(e[3] > .5); if k == 0 or k == 4: continue
			var E := [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 1, j + 1), Vector2(i, j + 1)]; var P := []
			for q in 4: var a: float = e[q]; var b: float = e[(q + 1) % 4]; if (a > .5) != (b > .5): P.append(((E[q] as Vector2).lerp(E[(q + 1) % 4], (.5 - a) / (b - a)) * 16.0) + Vector2.ONE * (2.0 - HA))
			for q in range(0, P.size() - 1, 2): lang = _wand(st, P[q], P[q + 1], lang)
	siegel = MeshInstance3D.new(); siegel.mesh = st.commit(); siegel.material_override = ShaderMaterial.new(); (siegel.material_override as ShaderMaterial).shader = load("res://shaders/siegel.gdshader"); siegel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; siegel.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(siegel)
## length taken from the position, so the pattern lines up across segments
func _wand(st: SurfaceTool, a: Vector2, b: Vector2, lang: float) -> float:
	if maxf(h(a.x, a.y), h(b.x, b.y)) < -30: return lang
	var n := maxi(1, ceili(a.distance_to(b) / 4.0)); var vor := []
	for i in n + 1:
		var p := a.lerp(b, float(i) / n); var y := h(p.x, p.y); var g := 1; var m := 0.0; for q in zu: var w := _reg[(clampi(int((p.y + HA) / 4), 0, N / 4 - 1) * (N / 4) + clampi(int((p.x + HA) / 4), 0, N / 4 - 1)) * 4 + q - 1]; if w > m: m = w; g = q
		var nu := [p, y, (p.x + p.y) if absf((b - a).x + (b - a).y) > absf((b - a).x - (b - a).y) else (p.x - p.y), SFARBE[g]]
		if vor: for c: Array in [[vor, -14.0], [nu, -14.0], [nu, 42.0], [vor, -14.0], [nu, 42.0], [vor, 42.0]]: var o: Array = c[0]; st.set_color(o[3]); st.set_uv(Vector2(o[2], c[1])); st.add_vertex(Vector3(o[0].x, maxf(o[1], -1.0 if c[1] > 0 else -99.0) + c[1], o[0].y))
		vor = nu
	return lang
func region_nr(x: float, z: float) -> int:
	var r := region(x, z); var b := 0
	for i in 5: if r[i] > r[b]: b = i
	return b
func weg(x: float, z: float) -> float: return _bod[(clampi(int((z + HA) / 2.0), 0, N / 2 - 1) * (N / 2) + clampi(int((x + HA) / 2.0), 0, N / 2 - 1)) * 2] / 255.0
func wasser(x: float, z: float) -> float:
	var g := h(x, z)
	for l: Array in info.seen:
		if g < l[3] and Vector2(x - l[0], z - l[1]).length() < l[2]: return l[3]
	return 0.0 if g < 0.0 else -INF
func ordner() -> String: return "res://assets/world/" + ("" if art == "haupt" else art + "/")
func _bin(n: String, gr: int) -> PackedByteArray: return FileAccess.get_file_as_bytes(ordner() + n + ".bin").decompress(gr, FileAccess.COMPRESSION_DEFLATE)
func mat(shader: String, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % shader)
	for k: String in ["hoehe_t", "normal_t", "region_t", "boden_t", "rausch_t", "fels_t", "blatt_t", "wolken_t"]: m.set_shader_parameter(k, tex[k])
	m.set_shader_parameter("pal", _pal)
	for k: String in p: m.set_shader_parameter(k, p[k])
	return m
var _pal := PackedVector3Array()
static func flora() -> Dictionary:
	if not _flora.is_empty(): return _flora
	var f := FileAccess.open("res://assets/gen/flora.bin", FileAccess.READ); var k: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8())
	for n: String in k:
		var nv: int = k[n][0]; var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = f.get_buffer(nv * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(nv * 12).to_vector3_array(); a[Mesh.ARRAY_COLOR] = f.get_buffer(nv * 16).to_color_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(nv * 8).to_vector2_array(); a[Mesh.ARRAY_TEX_UV2] = f.get_buffer(nv * 8).to_vector2_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(int(k[n][1]) * 12).to_int32_array()
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); _flora[n] = m
	return _flora

func baue(welt := "haupt") -> void:
	art = welt; info = JSON.parse_string(FileAccess.get_file_as_string(ordner() + "welt.json")); N = int(info.n); HA = N / 2.0; RenderingServer.global_shader_parameter_set("welt_n", float(N)); var pa: Dictionary = PAL[art]; for v: Vector3 in pa.wiese + pa.weg + pa.fels + pa.sand: _pal.append(v)
	var raw := _bin("hoehe", N * N * 4); H = raw.to_float32_array(); _nor = _bin("normal", N * N * 2); _reg = _bin("region", N * N / 4); _bod = _bin("boden", N * N / 2); _grasfrei()
	tex.hoehe_t = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RF, raw)); tex.normal_t = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RG8, _nor)); tex.region_t = ImageTexture.create_from_image(Image.create_from_data(N / 4, N / 4, false, Image.FORMAT_RGBA8, _reg)); tex.boden_t = ImageTexture.create_from_image(Image.create_from_data(N / 2, N / 2, false, Image.FORMAT_RG8, _bod))
	for k in ["rausch", "fels", "blatt", "wolken"]: tex[k + "_t"] = load("res://assets/tex/%s.png" % k)
	var b := FileAccess.get_file_as_bytes(ordner() + "pflanzen.bin"); var at := 0; var pk := 4 * ((N / CH) * (N / CH) + 1)
	for k: String in info.pflanzen: var n: int = info.pflanzen[k]; pfl[k] = {start = b.slice(at, at + pk).to_int32_array(), data = b.slice(at + pk, at + pk + n * 20).to_float32_array()}; at += pk + n * 20
	RenderingServer.global_shader_parameter_set("wind_v", Vector3(.85, 0, .45)); flora(); _boden(); _wasser(); _grasnetze(); _fernbaeume()
	for i in 90: var s := StaticBody3D.new(); s.collision_layer = 1; var c := CollisionShape3D.new(); c.disabled = true; s.add_child(c); add_child(s); _pool.append(s)

## no grass under buildings and squares
func _grasfrei() -> void:
	var L := []
	for k: String in info.orte: var o: Dictionary = info.orte[k]; L.append([o.x, o.z, {"dorf": 13.5, "boss": 25.5, "schrein": 0.0, "pavillon": 9.5, "turm": 9.5, "tor": 9.0, "aufwind": 15.0, "saeule": 3.4}.get(o.art, 0.0)])
	for q: Array in info.lager: L.append([q[0], q[2], 5.0])
	for q: Array in info.raetsel: L.append([q[0], q[2], 7.0])
	for q: Array in L:
		var r: float = q[2]; var k := int(r / 2) + 2; var cx := int((q[0] + HA) / 2.0); var cz := int((q[1] + HA) / 2.0)
		if r <= 0: continue
		for j in range(-k, k + 1): for i in range(-k, k + 1): var a := ((cz + j) * (N / 2) + cx + i) * 2 + 1; _bod[a] = int(_bod[a] * smoothstep(r - 1.5, r + 1.0, Vector2(i, j).length() * 2.0))
func _boden() -> void:
	mats.boden = mat("boden"); var ms := []
	for n: int in [128, 64, 32, 16]:
		var v := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array(); var st := float(CH) / n; var sk: float = {128: .8, 64: 2.5, 32: 7.0, 16: 20.0}[n]; var w := n + 3
		for j in range(-1, n + 2): for i in range(-1, n + 2): v.append(Vector3(clampi(i, 0, n) * st, 0, clampi(j, 0, n) * st)); u.append(Vector2(sk if i < 0 or j < 0 or i > n or j > n else 0.0, 0))
		for j in w - 1: for i in w - 1: var a := j * w + i; ix.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); m.surface_set_material(0, mats.boden); ms.append(m)
	var gr := [0.0, 170.0, 440.0, 1000.0, 0.0]
	for cj in N / CH: for ci in N / CH:
		var lo := 1e9; var hi := -1e9
		for b in 17: for a in 17: var y := H[mini(cj * CH + b * 8, N - 1) * N + mini(ci * CH + a * 8, N - 1)]; lo = minf(lo, y); hi = maxf(hi, y)
		if hi < -24.0: continue          # deep sea: the ground is not visible
		for l in 4:
			var mi := MeshInstance3D.new(); mi.mesh = ms[l]; mi.position = Vector3(ci * CH - HA, 0, cj * CH - HA); mi.custom_aabb = AABB(Vector3(0, lo - 10, 0), Vector3(CH, hi - lo + 24, CH)); mi.visibility_range_begin = gr[l]; mi.visibility_range_end = gr[l + 1]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if l < 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(mi)
func _flaeche(r: float, ringe: float) -> ArrayMesh:
	var v := PackedVector3Array(); var ix := PackedInt32Array(); var rs := [0.0]; var q := minf(1.6, r * .1); const S := 96
	while q < r: rs.append(q); q *= ringe; q += .8
	rs.append(r)
	for e: float in rs: for k in S: v.append(Vector3(cos(TAU * k / S) * e, 0, sin(TAU * k / S) * e))
	for i in rs.size() - 1: for k in S: var a := i * S + k; var b := i * S + (k + 1) % S; ix.append_array([a, b, a + S, b, b + S, a + S])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return m
func _wasser() -> void:
	var wf: Array = PAL[art].wasser; mats.meer = mat("wasser", {"was0": wf[0], "was1": wf[1], "was2": wf[2]}); mats.see = mat("wasser", {"see": 1.0, "was0": wf[0], "was1": wf[1], "was2": wf[2]}); meer = MeshInstance3D.new(); meer.mesh = _flaeche(9000.0, 1.11); meer.material_override = mats.meer; meer.custom_aabb = AABB(Vector3(-9000, -3, -9000), Vector3(18000, 6, 18000)); meer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; meer.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(meer)
	for l: Array in info.seen: var s := MeshInstance3D.new(); s.mesh = _flaeche(l[2], 1.25); s.material_override = mats.see; s.position = Vector3(l[0], l[3], l[1]); s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(s)
# ---- Grass: moving blocks; the shader puts every tuft on the ground
func _bueschel(halme: int, st: int, b: float, ho: float, streu_: float, saat: int) -> ArrayMesh:
	var r := RandomNumberGenerator.new(); r.seed = saat; var v := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array()
	for i in halme:
		var w := r.randf() * TAU; var o := Vector3(cos(w * 3.1), 0, sin(w * 3.1)) * r.randf() * streu_; var d := Vector3(cos(w), 0, sin(w)); var q := Vector3(-d.z, 0, d.x); var hh := ho * r.randf_range(.65, 1.1); var nb := r.randf_range(.10, .26); var a := v.size()
		for k in st: var t := float(k) / st; var c := o + d * nb * t * t + Vector3.UP * hh * t; var br := b * (1.0 - t * .55); v.append(c - q * br); v.append(c + q * br); u.append(Vector2(0, t)); u.append(Vector2(1, t))
		v.append(o + d * nb + Vector3.UP * hh); u.append(Vector2(.5, 1))
		for k in st - 1: var e := a + k * 2; ix.append_array([e, e + 1, e + 2, e + 1, e + 3, e + 2])
		var e2 := a + (st - 1) * 2; ix.append_array([e2, e2 + 1, e2 + 2])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return m
func _grasnetze() -> void:
	for q: Array in [[8.0, 4, 14.0, 0.0, 31.0, _bueschel(6, 2, .0125, .27, .15, 1)], [20.0, 4, 3.6, 29.0, 84.0, _bueschel(5, 1, .040, .33, .28, 2)]]:
		var b: float = q[0]; var hz: int = q[1]; var n := int(b * b * q[2] * dichte); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q[5]; mm.instance_count = n; var k := ceili(sqrt(n)); var r := RandomNumberGenerator.new(); r.seed = 5
		for i in n: mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU), Vector3((i % k + r.randf()) * b / k, 0, (i / k + r.randf()) * b / k)))
		var m := mat("gras", {"von": q[3], "bis": q[4]}); var L := []
		for i in (hz * 2 + 1) ** 2: var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(mi); L.append(mi)
		_gras.append([L, b, hz, Vector2i(1 << 20, 0)])
func _setze_gras(p: Vector2) -> void:
	for g: Array in _gras:
		var b: float = g[1]; var hz: int = g[2]; var c := Vector2i(floori(p.x / b), floori(p.y / b))
		if c == g[3]: continue
		g[3] = c; var w := hz * 2 + 1
		for j in range(-hz, hz + 1): for i in range(-hz, hz + 1):
			var z := c + Vector2i(i, j); var mi: MultiMeshInstance3D = g[0][posmod(z.y, w) * w + posmod(z.x, w)]; var o := Vector3(z.x * b, 0, z.y * b)
			if mi.position == o and mi.has_meta("da"): continue
			mi.set_meta("da", 1); mi.position = o; var lo := 1e9; var hi := -1e9
			for q in 5: for e in 5: var y := h(o.x + e * b / 4, o.z + q * b / 4); lo = minf(lo, y); hi = maxf(hi, y)
			mi.custom_aabb = AABB(Vector3(-1, lo - 1, -1), Vector3(b + 2, hi - lo + 3, b + 2))
# ---- Plants
func _pmat(k: String, von: float, bis: float) -> ShaderMaterial:
	var s := "%s%.0f" % [k, von]
	if not mats.has(s):
		var a: Dictionary = ARTEN[k]; var f: Array = PAL[art].baum.get(k, a.get("farbe", [Color.WHITE, Color.GRAY, Color.WHITE])); var v := []
		for c: Color in f: v.append(Vector3(c.r, c.g, c.b))
		mats[s] = mat("flora", {"von": von, "bis": bis, "hell": v[0], "dunkel": v[1], "neben": v[2], "schnee": a.get("schnee", 0.0) if art == "haupt" else 0.0})
	return mats[s]
func _lage(k: String, d: PackedFloat32Array, o: int) -> Transform3D:
	var g: float = d[o + 3] * ARTEN[k].g; var b := Basis(Vector3.UP, d[o + 4]); var at := Vector3(d[o], d[o + 1], d[o + 2])
	if k in ["fels", "stein", "basalt", "kristall"]: b = Basis(Quaternion(Vector3.UP, normale(at.x, at.z).lerp(Vector3.UP, .4).normalized())) * b; at.y -= .12 * g
	return Transform3D(b.scaled(Vector3.ONE * g), at)
func _gruppe(k: String, netz: String, L: Array, von: float, bis: float, wurzel: Node3D, schatten: bool) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = _flora[netz]; mm.instance_count = L.size(); var bb := AABB(L[0].origin, Vector3.ZERO)
	for i in L.size(): mm.set_instance_transform(i, L[i]); bb = bb.expand(L[i].origin)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.custom_aabb = bb.grow(11.0 if ARTEN[k].has("stamm") else 4.0); mi.material_override = _pmat(k, von, bis); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if schatten else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; mi.visibility_range_end = bis + 80.0 if bis < 5000 else 0.0; wurzel.add_child(mi)
func _fernbaeume() -> void:
	for k: String in ARTEN:
		var a: Dictionary = ARTEN[k]
		if not a.get("fern", false): continue
		var q: Dictionary = pfl[k]; var z := {}; var nn: int = a.netz.size()
		for i: int in int(q.data.size() / 5): var o: int = i * 5; var s := Vector3i(int((q.data[o] + HA) / 256), int((q.data[o + 2] + HA) / 256), i % nn); z.get_or_add(s, []).append(_lage(k, q.data, o))
		for s: Vector3i in z: _gruppe(k, a.netz[s.z] + ("_2" if a.has("stamm") else "_1"), z[s], a.mitte, 1e6, self, false)
func _zelle(c: Vector2i) -> Node3D:
	var w := Node3D.new(); add_child(w); var lo := Vector2(c) * 64.0 - Vector2(HA, HA); var g := (c.y / 2) * (N / CH) + c.x / 2
	for k: String in ARTEN:
		var a: Dictionary = ARTEN[k]; var q: Dictionary = pfl[k]; var L := []; var nn: int = a.netz.size()
		for i in nn: L.append([])
		for i in range(q.start[g], q.start[g + 1]):
			var o: int = i * 5; var x: float = q.data[o] - lo.x; var z: float = q.data[o + 2] - lo.y
			if x >= 0 and z >= 0 and x < 64 and z < 64: L[i % nn].append(_lage(k, q.data, o))
		for i in nn: if L[i].size(): _gruppe(k, a.netz[i] + "_0", L[i], 0.0, a.nah, w, k != "blume"); _gruppe(k, a.netz[i] + "_1", L[i], a.nah, a.mitte, w, a.has("stamm") or a.has("fest"))
	return w
func _plane(p: Vector2, sofort := false) -> void:
	if p.distance_to(_letzt) > 14.0:
		_letzt = p; _soll.clear(); var c := Vector2i((p + Vector2(HA, HA)) / 64.0)
		for j in range(-4, 5): for i in range(-4, 5):
			var z := c + Vector2i(i, j); var d := (Vector2(z) * 64.0 - Vector2(HA - 32, HA - 32)).distance_to(p)
			if z.x >= 0 and z.y >= 0 and z.x < N / 64 and z.y < N / 64 and d < 215.0 and not _zellen.has(z): _soll.append([d, z])
		_soll.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		for z: Vector2i in _zellen.keys():
			if (Vector2(z) * 64.0 - Vector2(HA - 32, HA - 32)).distance_to(p) > 270.0: _zellen[z].queue_free(); _zellen.erase(z)
	var n := 999 if sofort else 1
	while n > 0 and _soll.size(): var z: Vector2i = _soll.pop_front()[1]; _zellen[z] = _zelle(z); n -= 1
# ---- Solid bodies
func _kachel(c: Vector2i) -> StaticBody3D:
	const S := 48; var s := HeightMapShape3D.new(); s.map_width = S + 1; s.map_depth = S + 1; var d := PackedFloat32Array(); var o := c * S + Vector2i(int(HA), int(HA))
	for j in S + 1: d.append_array(H.slice(clampi(o.y + j, 0, N - 1) * N + clampi(o.x, 0, N - S - 2), clampi(o.y + j, 0, N - 1) * N + clampi(o.x, 0, N - S - 2) + S + 1))
	s.map_data = d; var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("boden"); var cs := CollisionShape3D.new(); cs.shape = s; b.add_child(cs); b.position = Vector3(c.x * S + S * .5, 0, c.y * S + S * .5); add_child(b); return b
func fest(p: Vector3) -> void:
	var c := Vector2i(floori(p.x / 48.0), floori(p.z / 48.0)); var da := {}
	for j in range(-1, 2): for i in range(-1, 2): da[c + Vector2i(i, j)] = true
	for k: Vector2i in _kacheln.keys():
		if not da.has(k): _kacheln[k].queue_free(); _kacheln.erase(k)
	for k: Vector2i in da:
		if not _kacheln.has(k): _kacheln[k] = _kachel(k)
	if p.distance_to(_fest_bei) < 5.0: return
	_fest_bei = p; var L := []; var g0 := Vector2i(int((p.x + HA) / 128), int((p.z + HA) / 128))
	for k: String in ARTEN:
		if not (ARTEN[k].has("stamm") or ARTEN[k].has("fest")): continue
		var q: Dictionary = pfl[k]
		for j in range(-1, 2): for i in range(-1, 2):
			var a := g0 + Vector2i(i, j)
			if a.x < 0 or a.y < 0 or a.x > N / CH - 1 or a.y > N / CH - 1: continue
			for e in range(q.start[a.y * (N / CH) + a.x], q.start[a.y * (N / CH) + a.x + 1]):
				var dd := Vector2(q.data[e * 5] - p.x, q.data[e * 5 + 2] - p.z).length()
				if dd < 38.0: L.append([dd, k, e])
	L.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for i in _pool.size():
		var b := _pool[i]; var cs: CollisionShape3D = b.get_child(0); cs.disabled = i >= L.size()
		if cs.disabled: continue
		var k: String = L[i][1]; var e: int = L[i][2]; var a: Dictionary = ARTEN[k]; var t := _lage(k, pfl[k].data, e * 5); var g := t.basis.get_scale().x; b.scale = Vector3.ONE
		if a.has("fest"):
			var n: String = a.netz[(e - 0) % a.netz.size()] + "_1"; var s := "%s_%.1f" % [n, g]
			if not _formen.has(s):
				var pts := PackedVector3Array()
				for v: Vector3 in _flora[n].surface_get_arrays(0)[Mesh.ARRAY_VERTEX]: pts.append(v * snappedf(g, .1))
				var cv := ConvexPolygonShape3D.new(); cv.points = pts; _formen[s] = cv
			cs.shape = _formen[s]; cs.position = Vector3.ZERO; b.transform = Transform3D(t.basis.orthonormalized(), t.origin); b.add_to_group("fels")
		else:
			var s := "stamm%.1f" % (a.stamm * g)
			if not _formen.has(s): var cy := CylinderShape3D.new(); cy.radius = a.stamm * g; cy.height = 6.0; _formen[s] = cy
			cs.shape = _formen[s]; cs.position = Vector3(0, 2.6, 0); b.transform = Transform3D(Basis(), t.origin); b.remove_from_group("fels")
		b.reset_physics_interpolation()
func folge(kam: Vector3, sofort := false) -> void:
	RenderingServer.global_shader_parameter_set("kam_pos", kam); var p := Vector2(kam.x, kam.z); _setze_gras(p); _plane(p, sofort); meer.position = Vector3(snappedf(kam.x, 8), 0, snappedf(kam.z, 8))
