class_name Dinge extends Node3D
## Everything you can touch: treasures, wind pillars, star sparks, updrafts, seven kinds of puzzles, berries, villagers
var sp: Spiel; var B: Bauten; var L := []; var winde := []; var nah := {}; var _t := 0.0; var leih := ""; var leih_t := 0.0; var traegt := {}; var funkel: Figur; var fta: TierAnim; var fp := Vector3.ZERO; var leute := {}; var spur_l := []; var lauf := {}; var _wsaeule: MeshInstance3D; var _windrat := false
const EF := ["glut", "frost", "blitz", "wind"]
func neu(art: String, p: Vector3, o := {}) -> Dictionary: var d := {art = art, p = p, da = true}; d.merge(o, true); L.append(d); return d
func teil(n: String, p: Vector3, m: ShaderMaterial = null, s := 1.0, dreh := 0.0, fest := false) -> MeshInstance3D: return B.stell(n, p, dreh, s, m, fest)
func leuchte(f: Color, an: float) -> ShaderMaterial: return B.mat("", {"glanz": Color(f, 1), "an": an})
func auf(x: float, z: float) -> Vector3: return sp.welt.auf(x, z)
func baue() -> void:
	sp = Spiel.ich; B = sp.bauten; var I: Dictionary = sp.welt.info
	for i in I.orte.values().filter(func(q: Dictionary) -> bool: return q.art == "saeule").size(): var o: Dictionary = I.orte["saeule%d" % i]; var m := leuchte(Color(.45, .85, 1), .0); var p := auf(o.x, o.z); teil("windsaeule", p, m, 1, 0, true); neu("saeule", p, {i = i, m = m, name = o.name, r = 3.2})
	for k: String in I.orte: if I.orte[k].art == "tor": _tor(k, I.orte[k])
	for i in I.truhen.size(): var q: Array = I.truhen[i]; truhe(auf(q[0], q[2]), 2 if i % 9 == 4 else (1 if i % 3 == 1 else 0), i)
	for i in I.funken.size():
		var q: Array = I.funken[i]; var p := Vector3(q[0], maxf(q[1], sp.welt.h(q[0], q[2])) + 1.1, q[2]); var mi := teil("funke", p, B.mat("funke", {"glanz": Color(1, .86, .45), "an": 1.0})); neu("funke", p, {i = i, n = mi, r = 1.7})
	for q: Array in I.wind: aufwind_an(auf(q[0], q[2]), 3.6, 46, 8.5)
	for i in I.raetsel.size(): var q: Array = I.raetsel[i]; raetsel(i, auf(q[0], q[2]), q[4])
	var r := RandomNumberGenerator.new(); r.seed = 5
	var fern := sp.welt.art != "haupt"; for i in 60: var w := r.randf() * TAU; var ab := r.randf_range(34, 300 if not fern else 700); var x := (-60 if not fern else 0) + cos(w) * ab; var z := (440 if not fern else 0) + sin(w) * ab; if sp.welt.h(x, z) > 3 and sp.welt.weg(x, z) < .1 and sp.welt.wasser(x, z) < -1e6 and sp.welt.normale(x, z).y > .85: var p := auf(x, z); neu("beere", p, {n = _beere(p), r = 1.8, text = "Pick berries"})
	if not fern: _leute()
	funkel = Figur.new(); add_child(funkel); funkel.baue("funkel"); funkel.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var h := Node3D.new(); h.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(h); funkel.reparent(h); fta = TierAnim.new(funkel)
	if not fern: _wsaeule = _wind(auf(40, -240), 9, GROSS.h); _wsaeule.mesh = _bogenrohr(); _wsaeule.visible = false
func stand() -> void:      # after loading: show what is already done
	var S := Daten.S; leih = ""; traegt = {}; lauf = {}
	for d: Dictionary in L:
		match String(d.art):
			"saeule": (d.m as ShaderMaterial).set_shader_parameter("an", 1.0 if d.i in S.saeulen else .05)
			"truhe": d.da = not d.i in S.truhen; _knospe(d); if d.i >= 1000: d.n.visible = d.i - 1000 in S.raetsel; d.deckel.visible = d.n.visible; d.zu = not d.n.visible; d.ko.collision_layer = 1 if d.n.visible else 0
			"funke": d.da = not d.i in S.funken; d.n.visible = d.da
			"raetsel": d.geloest = d.i in S.raetsel; if d.geloest: _zeige_geloest(d)
			"beere": d.da = true; d.n.visible = true
	S.saeulen = S.saeulen if S.saeulen.size() else [0]; for d: Dictionary in L: if d.art == "saeule" and d.i == 0: (d.m as ShaderMaterial).set_shader_parameter("an", 1.0)
	pruefe_wind(); tore(); fp = sp.held.global_position + Vector3(1, 1.6, 0)
func pruefe_wind() -> void:
	if _wsaeule == null: return
	var an: bool = ["erzmagier", "wolf", "koloss", "glutritter"].all(func(b: String) -> bool: return b in Daten.S.bosse); _wsaeule.visible = an; winde = winde.filter(func(w: Dictionary) -> bool: return not w.has("gross")); if an: winde.append(GROSS.merged({p = auf(40, -240)}))
## World gate: a stone circle with a swirl of stars; sleeps until the right boss has fallen
func _tor(k: String, o: Dictionary) -> void:
	var p := auf(o.x, o.z); var f: Color = Daten.WELTEN[o.nach].farbe; var d := B._ein(Vector2(o.x, o.z), 13); var w := atan2(d.x, d.y); var m := leuchte(f, .1); teil("weltentor", p, m, 1, w, true)
	var mi := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(5.4, 5.4); mi.mesh = q; mi.material_override = Fx.mat("portal", f, {"an": 0.0}); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.position = p + Vector3(0, 3.55, 0); mi.rotation.y = w; mi.visibility_range_end = 1600; add_child(mi)
	var fu := sp.fx.funken(Vector3.ZERO, 1, f, {"n": 26, "v": 1.6, "g": .30, "l": 2.2, "auf": .5, "dauer": 1e6, "r": 2.6}, mi); fu.visibility_range_end = 160; fu.emitting = false; var li := OmniLight3D.new(); li.light_color = f; li.omni_range = 15; li.light_energy = 0.0; li.shadow_enabled = false; li.distance_fade_enabled = true; li.distance_fade_begin = 90; add_child(li); li.position = p + Vector3(d.x * 2, 3.4, d.y * 2)
	neu("tor", p, {nach = o.nach, name = o.name, m = m, pm = mi.material_override, funken = fu, li = li, offen = false, r = 4.9, k = k, text = "The gate is asleep"})
func tore() -> void:
	for d: Dictionary in L:
		if d.art != "tor" or d.offen or not Daten.tor_offen(d.nach): continue
		d.offen = true; d.text = "Travel to %s" % Daten.WELTEN[d.nach].n if d.nach != "haupt" else "Back to the Valley of Aeris"; d.funken.emitting = true; var tw := create_tween(); tw.tween_method(func(x: float) -> void: d.m.set_shader_parameter("an", .1 + .9 * x); d.pm.set_shader_parameter("an", x); d.li.light_energy = 2.2 * x, 0.0, 1.0, 2.5)
func _wind(p: Vector3, r: float, h: float) -> MeshInstance3D: var mi := MeshInstance3D.new(); mi.mesh = sp.fx._rohr("saeule"); mi.material_override = Fx.mat("wirbel", Color(.78, 1, .95, .42), {"art": 0, "leben": .8, "dicht": .60, "dreh": .5}); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.position = p; mi.scale = Vector3(r, h, r); mi.visibility_range_end = 420 if h < 100 else 3000; add_child(mi); return mi
func aufwind_an(p: Vector3, r: float, h: float, v: float) -> Dictionary: var d := {p = p, r = r, h = h, v = v, n = _wind(p, r * .8, h * .8)}; winde.append(d); return d
## The great updraft: Aeris is solid, so the wind rises in a curve around the southern rim and ends 50 m above the meadow
const GROSS := {r = 9.0, h = 436.0, v = 19.0, bogen = Vector3(0, 0, 104), gross = true}
static func _achse(w: Dictionary, y: float) -> Vector3: return w.get("bogen", Vector3.ZERO) * smoothstep(.045, .64, y / w.h)
static func _bogenrohr() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 32; var m := 64
	var P := func(i: int, j: int) -> void: var a := i * TAU / n; var v := float(j) / m; var b := _achse(GROSS, v * GROSS.h) / GROSS.r; st.set_uv(Vector2(float(i) / n, 1.0 - v)); st.set_normal(Vector3(cos(a), 0, sin(a))); st.add_vertex(Vector3(cos(a) + b.x, v, sin(a) + b.z))
	for i in n: for j in m: for c: Array in [[0, 0], [1, 1], [1, 0], [0, 0], [0, 1], [1, 1]]: P.call(i + c[0], j + c[1])
	return st.commit()
func aufwind(p: Vector3) -> float:
	for w: Dictionary in winde:
		var q: Vector3 = p - w.p; if q.y <= -3 or q.y >= w.h: continue
		q -= _achse(w, q.y); if Vector2(q.x, q.z).length() < w.r: return w.v * clampf((w.h - q.y) / 6.0, .1, 1.0)
	return 0.0
## Way to the centre of the updraft: whoever lets go of the keys is held in the middle and carried along
func aufwind_mitte(p: Vector3) -> Vector3:
	for w: Dictionary in winde:
		var q: Vector3 = p - w.p; if q.y <= -3 or q.y >= w.h: continue
		var a := q - _achse(w, q.y); if Vector2(a.x, a.z).length() < w.r: var z := _achse(w, q.y + w.v * .75) - q; return Vector3(z.x, 0, z.z)
	return Vector3.ZERO
## Star bud: metal petals hold a crystal star. When opened they fold out, the star rises and bursts
const BLATT := [5, 6, 8]
const KNOSPE := [1.0, 1.12, 1.3]
func truhe(p: Vector3, stufe: int, i: int) -> Dictionary:
	var dr := i * 1.7; var g: float = KNOSPE[stufe]; var n := teil("truhe%d" % stufe, p, B.mat("truhe%d" % stufe, {"glanz": Color([Color(.6, .8, 1), Color(.8, .6, 1), Color(1, .8, .4)][stufe], 1)}), 1, dr); var ko := StaticBody3D.new(); ko.add_to_group("bau"); var cs := CollisionShape3D.new(); var zy := CylinderShape3D.new(); zy.radius = .55 * g; zy.height = 1.0 * g; cs.shape = zy; cs.position.y = .5 * g; ko.add_child(cs); add_child(ko); ko.position = p
	var de := Node3D.new(); de.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(de); de.position = p; de.rotation.y = dr; var bl := []
	for k: int in BLATT[stufe]: var a := Node3D.new(); de.add_child(a); a.rotation.y = k * TAU / BLATT[stufe]; var x := B.teil("deckel%d" % stufe, n.material_override, 120); a.add_child(x); x.position = Vector3(0, .30, .24) * g; bl.append(x)
	var d := neu("truhe", p, {i = i, stufe = stufe, n = n, deckel = de, blatt = bl, stern = null, ko = ko, r = 2.3, text = "Open star bud", dr = dr}); _knospe(d); return d
func _knospe(d: Dictionary) -> void:
	for x: Node3D in d.blatt: x.rotation.x = .10 if d.da else 1.22
	var da := is_instance_valid(d.stern); if da and not d.da: d.stern.queue_free(); d.stern = null
	elif d.da and not da: var g: float = KNOSPE[d.stufe]; var s := Kristall.neu(3 + int(d.stufe)); s.scale = Vector3.ONE * .31 * g; s.position.y = .76 * g; s.ruhe = .7; s.visibility_range_end = 110; s.schein.visibility_range_end = 110; s.sm.set_shader_parameter("st", .55); s.sm.set_shader_parameter("strahl", .12); (d.deckel as Node3D).add_child(s); d.stern = s; for r: Node3D in s.ringe: r.visible = false
func lagertruhe(i: int, p: Vector3) -> void:
	var id := 2000 + i; if id in Daten.S.truhen: return
	for d: Dictionary in L: if d.art == "truhe" and d.i == id: return
	var q := p + Vector3(1.8, 0, 1.2); q.y = sp.welt.h(q.x, q.z); var d := truhe(q, 1 if i % 4 == 0 else 0, id); for x: Node3D in [d.n, d.deckel]: x.scale = Vector3.ONE * .1; x.create_tween().tween_property(x, "scale", Vector3.ONE, .4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	sp.fx.ring(q + Vector3(0, .2, 0), 2, Color(1, .85, .5), .7)
func _beere(p: Vector3) -> MeshInstance3D:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var s := SphereMesh.new(); s.radius = .10; s.height = .19; s.radial_segments = 10; s.rings = 6; var bl := PrismMesh.new(); bl.size = Vector3(.16, .34, .02)
	var F := func(m: Mesh, t: Transform3D, f: Color, ma: float) -> void: var a := m.surface_get_arrays(0); for k: int in a[Mesh.ARRAY_INDEX]: st.set_color(f); st.set_uv2(Vector2(ma, 0)); st.set_uv(Vector2.ZERO); st.set_normal((t.basis * (a[Mesh.ARRAY_NORMAL][k] as Vector3)).normalized()); st.add_vertex(t * (a[Mesh.ARRAY_VERTEX][k] as Vector3))
	for i in 7: var w := i * TAU / 7; F.call(bl, Transform3D(Basis(Vector3.UP, w) * Basis(Vector3.RIGHT, -.75), Vector3(sin(w) * .14, .14, cos(w) * .14)), Color(.34, .62, .36), 7)
	for q: Vector3 in [Vector3(.08, .30, 0), Vector3(-.07, .27, .06), Vector3(0, .24, -.10), Vector3(.02, .42, .02)]: F.call(s, Transform3D(Basis(), q), Color(1, .36, .42), 6)
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = B.mat("n"); mi.position = p; mi.visibility_range_end = 90; add_child(mi); return mi
func _leute() -> void:
	var o: Dictionary = sp.welt.info.orte.windheim; var G: Array = B.gehen; var P := [["bram", Vector2(o.x + 3.6, o.z + 5.2)], ["mei", Vector2(o.x - 6.2, o.z + 4.0)]]
	for q: Array in P: var f := Figur.new(); add_child(f); f.baue(q[0]); var p := auf(q[1].x, q[1].y); f.position = p; f.rotation.y = randf() * TAU; f.mi.visibility_range_end = 90; var b := StaticBody3D.new(); var c := CollisionShape3D.new(); var k := CapsuleShape3D.new(); k.radius = .3; k.height = 1.6; c.shape = k; c.position.y = .8; b.add_child(c); f.add_child(b); leute[q[0]] = {f = f, a = Anim.new(f), p = p, yaw = f.rotation.y}; neu("person", p, {wer = q[0], r = 2.6, text = "Talk to %s" % {"bram": "Bram", "mei": "Mei"}[q[0]]})
	if G.size() > 3: pass
# ------------------------------------------------------------ Puzzles
func raetsel(i: int, p: Vector3, typ: String) -> void:
	var d := neu("raetsel", p, {i = i, typ = typ, r = 0.0, geloest = false, t = []}); var P := func(w: float, r: float) -> Vector3: return auf(p.x + cos(w) * r, p.z + sin(w) * r)
	var kr := truhe(P.call(1.1, 1.4) if typ != "ringe" else p + Vector3(2, 0, 2), 1 if i % 4 else 2, 1000 + i); kr.p.y = sp.welt.h(kr.p.x, kr.p.z); d.truhe = kr
	match typ:
		"fackeln":
			for k in 4: var q: Vector3 = P.call(k * TAU / 4 + .6, 4.6); var m := leuchte(Color(1, .62, .25), 0); teil("fackel", q, m, 1, 0, true); d.t.append({p = q, m = m, an = false, e = "glut"})
			_blume(P.call(2.4, 7.4), "glut")
		"saeulen":
			var n := 2 + i % 2
			for k in n: var e: String = EF[(i + k * (1 + i % 2)) % 4]; var q: Vector3 = P.call(k * TAU / n + .4, 4.0); var m := leuchte(Daten.FARBE[e], .12); teil("elementsaeule", q, m, 1, 0, true); d.t.append({p = q, m = m, an = false, e = e}); _blume(P.call(k * TAU / n + 1.2, 7.6), e)
		"klang":
			d.folge = []; var r := RandomNumberGenerator.new(); r.seed = i + 3; for k in 3 + i % 3: d.folge.append(r.randi() % 5)
			for k in 5: var q: Vector3 = P.call(k * TAU / 5 - PI / 2, 4.2); var m := leuchte([Color(.55, .85, 1), Color(1, .75, .4), Color(.7, 1, .6), Color(1, .55, .75), Color(.8, .65, 1)][k], .12); teil("klangstein", q, m, .85 + k * .08, -k * TAU / 5, true); d.t.append({p = q, m = m, k = k})
			teil("sockel", p, B.mat("n"), .8, 0, true); d.mitte = neu("horch", p, {r = 2.2, text = "Listen to the melody", rt = d}); d.bei = 0; d.spielt = false
		"spiegel":
			var F: Array = [[Vector2(-5.5, -2.5), Vector2(0, -2.5), Vector2(0, 3), Vector2(5.5, 3)], [Vector2(-5.5, 0), Vector2(-1, 0), Vector2(-1, -4), Vector2(4, -4), Vector2(4, 2)]][i % 2]; d.weg = F
			for k in F.size():
				var q := auf(p.x + F[k].x, p.z + F[k].y)
				if k == 0: var m := leuchte(Color(1, .92, .6), 1); var dir: Vector2 = F[1] - F[0]; teil("lichtziel", q, m, 1, atan2(dir.x, dir.y), true)
				elif k == F.size() - 1: d.zm = leuchte(Color(1, .92, .6), .08); var dir: Vector2 = F[k - 1] - F[k]; teil("lichtziel", q, d.zm, 1, atan2(dir.x, dir.y), true)
				else:
					teil("spiegelfuss", q, B.mat("n"), 1, 0, true); var a: Vector2 = (F[k - 1] - F[k]).normalized(); var b: Vector2 = (F[k + 1] - F[k]).normalized(); var n := (a + b).normalized(); var soll := posmod(roundi(atan2(n.x, n.y) / (PI / 4)), 8); var ist := posmod(soll + 2 + (i + k) % 5, 8); var mi := teil("spiegel", q, B.mat("spiegel", {"glanz": Color(.7, .9, 1, 1)}), 1, ist * PI / 4); var t := {p = q, n = mi, soll = soll, ist = ist}; d.t.append(t); neu("spiegel", q, {r = 2.1, text = "Turn mirror", rt = d, t = t})
			d.licht = []; for k in F.size(): var mi := MeshInstance3D.new(); mi.material_override = Fx.mat("strahl", Color(1, .9, .5), {"leben": .85}); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 120; add_child(mi); d.licht.append(mi)
			_strahle(d)
		"platten":
			for k in 3: var q: Vector3 = P.call(k * TAU / 3 + .2, 3.4); var m := leuchte(Color(.5, .9, 1), .1); teil("plattenrahmen", q, B.mat("n")); var pl := teil("platte", q, m); d.t.append({p = q, m = m, n = pl, an = false})
			for k in 3: var q: Vector3 = P.call(k * TAU / 3 + 1.1, 8.0 + k * 1.6); var mi := teil("wuerfel", q, B.mat("wuerfel", {"glanz": Color(.5, .9, 1, 1)})); neu("wuerfel", q, {n = mi, r = 2.0, text = "Pick up cube", rt = d})
		"irrlicht":
			var ps := [p]; var r := RandomNumberGenerator.new(); r.seed = i * 5 + 1; var w := r.randf() * TAU; var q := p
			for k in 5: for v in 20: var w2 := w + r.randf_range(-.9, .9) * (1 + v * .15); var z := auf(q.x + cos(w2) * 15, q.z + sin(w2) * 15); if sp.welt.wasser(z.x, z.z) < -1e6 and sp.welt.normale(z.x, z.z).y > .84 and absf(z.y - q.y) < 6: q = z; w = w2; ps.append(z); break
			d.ps = ps; d.k = 0; var n := Node3D.new(); n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(n); n.position = p + Vector3(0, 1.3, 0); d.n = n; var e: Vector3 = ps[-1]; _ruecke(kr, e.x + 1.6, e.z); d.zm = leuchte(Color(.6, .95, 1), .1); teil("steinlaterne", e, d.zm, 1, 0, false)
			_kugel(n, .16, Color(.55, .95, 1))
		"ringe":
			var best := 0.0; var bh := 1e9
			for k in 16:
				var w := k * TAU / 16; var hh := -1e9; for s in 7: hh = maxf(hh, sp.welt.h(p.x + cos(w) * (8 + s * 13), p.z + sin(w) * (8 + s * 13)) + s * 1.9)
				if hh < bh: bh = hh; best = w
			d.w = aufwind_an(p, 3.0, 22, 8.0); d.k = -1; d.zeit = 0.0; var y0 := maxf(p.y + 15, bh + 5)
			for k in 6: var ab := 9.0 + k * 13.0; var q := Vector3(p.x + cos(best) * ab, y0 - k * 2.1, p.z + sin(best) * ab); q.y = maxf(q.y, sp.welt.h(q.x, q.z) + 3.0); var m := leuchte(Color(1, .84, .45) if k else Color(.5, 1, .85), .25); var mi := teil("windring", q, m, 1.25, PI / 2 - best); d.t.append({p = q, m = m, n = mi})
			d.w.h = maxf(22, y0 - p.y + 4); var hi := Vector2(cos(best), sin(best))
			for ab: float in [82, 88, 76, 94, 70, 64]:   # the treasure waits where you land
				if sp.welt.wasser(p.x + hi.x * ab, p.z + hi.y * ab) < -1e6 and sp.welt.normale(p.x + hi.x * ab, p.z + hi.y * ab).y > .84: _ruecke(kr, p.x + hi.x * ab, p.z + hi.y * ab); break
	d.kiste = kr
func _ruecke(k: Dictionary, x: float, z: float) -> void: var p := auf(x, z); k.p = p; k.n.position = p; k.deckel.position = p; k.ko.position = p
func _kugel(n: Node3D, r: float, f: Color) -> void: var m := SphereMesh.new(); m.radius = r; m.height = r * 2; var mi := MeshInstance3D.new(); mi.mesh = m; var ma := StandardMaterial3D.new(); ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ma.albedo_color = f.lerp(Color.WHITE, .6) * 1.3; ma.disable_fog = true; mi.material_override = ma; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 160; n.add_child(mi); var g := sp.fx.funken(Vector3.ZERO, 0, f, {"n": 14, "v": .5, "g": r * 3.0, "l": .8, "auf": .3, "dauer": 1e6, "r": r}, n); g.visibility_range_end = 110
func _blume(p: Vector3, e: String) -> void: var m := leuchte(Daten.FARBE[e], .9); teil("bluete", p, m); neu("blume", p, {e = e, m = m, r = 0.0, t = 0.0})
func _zeige_geloest(d: Dictionary) -> void:
	for t: Dictionary in d.t: t.an = true; if t.has("m"): t.m.set_shader_parameter("an", 1.0)
	if d.has("zm"): d.zm.set_shader_parameter("an", 1.0)
	if d.typ == "spiegel":
		for t: Dictionary in d.t: t.ist = t.soll; t.n.rotation.y = t.soll * PI / 4
		_strahle(d, false)
	if d.typ == "irrlicht": d.k = d.ps.size() - 1; d.n.position = d.ps[-1] + Vector3(0, 1.75, 0)
func geloest(d: Dictionary) -> void:
	if d.geloest: return
	d.geloest = true; Daten.S.raetsel.append(d.i); _zeige_geloest(d); var k: Dictionary = d.kiste; k.zu = false; k.ko.collision_layer = 1; k.n.visible = true; k.deckel.visible = true; k.deckel.scale = Vector3.ONE * .05; k.n.scale = Vector3.ONE * .05
	for n: Node3D in [k.n, k.deckel]: n.create_tween().tween_property(n, "scale", Vector3.ONE, .5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	sp.fx.huelle("saeule", k.p, .8, 9, Color(1, .88, .5), 1.4); sp.fx.funken(k.p + Vector3(0, .6, 0), 1, Color(1, .88, .5), {"n": 26, "v": 5.0, "g": .4, "l": 1.1, "auf": 1.0}); sp.hud.hinweis("Puzzle solved"); sp.ton.spiele("geschafft", k.p); sp.belohne({"xp": 45 + 11 * Daten.S.rang}, sp.held.mitte()); sp.melde("raetsel"); Daten.speichern()
func _strahle(d: Dictionary, pruefe := true) -> void:
	var F: Array = d.weg; var o: Vector2 = F[0]; var r: Vector2 = (F[1] - F[0]).normalized(); var k := 1; var ok := true; var seg := []
	while true:
		if k == F.size() - 1: seg.append([o, F[k]]); break
		var a: Vector2 = F[k]; seg.append([o, a]); var w: float = d.t[k - 1].ist * PI / 4; var n := Vector2(sin(w), cos(w))
		if r.dot(n) > -.05: ok = false; break
		var r2 := r - 2 * r.dot(n) * n; o = a; if r2.normalized().dot((F[k + 1] - a).normalized()) < .99: seg.append([a, a + r2.normalized() * 7]); ok = false; break
		r = r2.normalized(); k += 1
	for i in d.licht.size():
		var mi: MeshInstance3D = d.licht[i]; mi.visible = i < seg.size(); if not mi.visible: continue
		var p0: Vector2 = seg[i][0]; var p1: Vector2 = seg[i][1]; var a := auf(d.p.x + p0.x, d.p.z + p0.y) + Vector3(0, 1.32, 0); var b := auf(d.p.x + p1.x, d.p.z + p1.y) + Vector3(0, 1.32, 0); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var s := (b - a).cross(Vector3.UP).normalized() * .09
		for ax: Vector3 in [s, Vector3(0, .09, 0)]: for c: Array in [[a - ax, 0], [b - ax, 0], [b + ax, 1], [a - ax, 0], [b + ax, 1], [a + ax, 1]]: st.set_uv(Vector2(c[1], .5)); st.add_vertex(c[0])
		mi.mesh = st.commit()
	if ok and pruefe and not d.geloest: geloest(d)
func _klinge(d: Dictionary, k: int, laut := true) -> void: var t: Dictionary = d.t[k]; t.m.set_shader_parameter("an", 1.6); var tw := create_tween(); tw.tween_method(func(x: float) -> void: t.m.set_shader_parameter("an", x), 1.6, .12 if not d.geloest else 1.0, .6); sp.fx.ring(t.p + Vector3(0, 1.0, 0), 1.6, Color(1, .95, .8), .5); if laut: sp.ton.spiele("klang%d" % k, t.p)
func _melodie(d: Dictionary) -> void:
	if d.spielt or d.geloest: return
	d.spielt = true; d.bei = 0; for k: int in d.folge: _klinge(d, k); await get_tree().create_timer(.62, false).timeout
	d.spielt = false
func _schlag_klang(d: Dictionary, k: int) -> void:
	if d.spielt or d.geloest: return
	_klinge(d, k)
	if d.folge[d.bei] == k:
		d.bei += 1; if d.bei >= d.folge.size(): geloest(d)
	else: d.bei = 1 if d.folge[0] == k else 0; if d.bei == 0: sp.ton.spiele("falsch", d.p)
## a blade, arrow or skill hits things
func _beruehre(p: Vector3, r: float, e: String, mitklang: bool) -> int:
	var n := 0; if e == "" and leih_t > 0: e = leih
	for d: Dictionary in L:
		if d.art == "blume" and mitklang and Vector2(d.p.x - p.x, d.p.z - p.z).length() < r + .5 and absf(d.p.y - p.y) < 3 and d.t <= 0: d.t = 1.0; leih = d.e; leih_t = 14; n += 1; sp.fx.elementstoss(d.p + Vector3(0, .6, 0), d.e, 1.6); sp.hud.hinweis("Your blade now carries " + Daten.ENAME[d.e]); sp.ton.spiele("kraft_" + d.e, d.p, 1.3); return n
		if d.art != "raetsel" or d.geloest or d.p.distance_to(p) > r + 14: continue
		if d.typ in ["fackeln", "saeulen"] and e != "":
			for t: Dictionary in d.t: if not t.an and t.e == e and Vector2(t.p.x - p.x, t.p.z - p.z).length() < r + .5 and absf(t.p.y - p.y) < 4: t.an = true; n += 1; t.m.set_shader_parameter("an", 1.0); sp.fx.elementstoss(t.p + Vector3(0, 1.6, 0), e, 1.5); sp.ton.spiele("zuendet", t.p); if d.t.all(func(x: Dictionary) -> bool: return x.an): geloest(d)
		elif d.typ == "klang" and mitklang:
			var b := -1; var bd := r + .4; for t: Dictionary in d.t: var ab := Vector2(t.p.x - p.x, t.p.z - p.z).length(); if ab < bd: bd = ab; b = t.k
			if b >= 0: _schlag_klang(d, b); n += 1
	return n
func hieb(p: Vector3, r: float, v: Vector3, e: String) -> int: return _beruehre(p + v * r * .36, r * .72, "" if leih_t > 0 else e, true)
func schuss(a: Vector3, b: Vector3, e: String, r: float) -> Array:
	for d: Dictionary in L:
		if d.art == "raetsel" and not d.geloest and d.typ in ["fackeln", "saeulen", "klang"] and d.p.distance_to(a) < 60: for t: Dictionary in d.t: var m: Vector3 = t.p + Vector3(0, 1.3, 0); if Geometry3D.get_closest_point_to_segment(m, a, b).distance_to(m) < r + .8 and not t.get("an", false): _beruehre(t.p, .3, e, true); return [self]
	return []
func element(p: Vector3, r: float, e: String) -> void: if e != "": _beruehre(p, r, e, false)
# ------------------------------------------------------------ every frame
func naechstes() -> Dictionary:
	if traegt: return {text = "Put down cube", art = "ablegen", p = sp.held.global_position}
	var h := sp.held.global_position; var b := {}; var bd := 1e9
	for d: Dictionary in L: if d.da and d.has("text") and not d.get("zu", false): var a: float = d.p.distance_to(h); if a < d.r and a < bd and not (d.has("rt") and d.rt.geloest): b = d; bd = a
	return b
func _process(dt: float) -> void:
	if not sp or not sp.laeuft: return
	var h := sp.held.global_position; _t += dt; leih_t -= dt; var jt := Time.get_ticks_msec() * .001
	for d: Dictionary in L:
		if absf(d.p.x - h.x) > 90 or absf(d.p.z - h.z) > 90: continue
		match String(d.art):
			"funke": if d.da: d.n.rotation.y = jt * 1.6; d.n.position.y = d.p.y + sin(jt * 2 + d.i) * .16; if d.p.distance_to(sp.held.mitte()) < d.r: d.da = false; d.n.visible = false; Daten.S.funken.append(d.i); sp.held.ausd = Daten.ausdauer(); sp.fx.funken(d.p, 1, Color(1, .88, .5), {"n": 24, "v": 5.0, "g": .4, "l": .9}); sp.ton.spiele("funke", d.p); sp.belohne({"licht": 5, "xp": 12}); sp.hud.hinweis("Star spark %d of %d: more stamina" % [Daten.S.funken.size(), sp.welt.info.funken.size()])
			"saeule": if d.p.distance_to(h) < 6.5 and not d.i in Daten.S.saeulen: Daten.S.saeulen.append(d.i); _saeule_an(d)
			"blume": if d.t > 0: d.t -= dt
			"splitter": d.n.rotation.y = jt * 1.2; d.n.position.y = d.p.y + 1.6 + sin(jt * 1.8) * .2; if d.da and d.p.distance_to(h) < 2.8: d.da = false; d.n.visible = false; sp.ton.spiele("splitter", d.p); sp.fx.funken(d.p + Vector3(0, 1.5, 0), 1, Color(1, .9, .6), {"n": 50, "v": 9.0, "g": .5, "l": 1.4}); sp.hud.splitter(); pruefe_wind()
			"raetsel": if not d.geloest: _raetsel_schritt(d, h, dt)
	if traegt: traegt.n.global_position = sp.held.global_position + Vector3(0, sp.held.hoehe + .25, 0); if sp.held.zu in ["klettern", "schwimmen", "gleiten", "tot"]: _ablegen()
	for k: String in leute: var q: Dictionary = leute[k]; var ab: float = q.p.distance_to(h); if ab < 60: (q.a as Anim).setze(q.a.ziel("stehen", dt, 0), dt, 10); if ab < 6: var z: Vector3 = h - q.p; q.f.rotation.y = lerp_angle(q.f.rotation.y, atan2(-z.x, -z.z), 1 - exp(-4 * dt)); q.f.setze("lid", 2.0 if fmod(jt + q.p.x, 3.7) < .12 else 0.0)
	var o := sp.held; var z := o.global_position + Vector3(0, o.hoehe * .92 + sin(jt * 1.6) * .12, 0) + Basis(Vector3.UP, sp.kamyaw) * Vector3(-.95, 0, .15); if z.distance_to(fp) > 14: fp = z
	fp = fp.lerp(z, 1 - exp(-3.5 * dt)); var P: Node3D = funkel.get_parent(); var v := z - fp; P.global_position = fp; P.rotation.y = lerp_angle(P.rotation.y, o.yaw if v.length() < .4 else atan2(-v.x, -v.z), 1 - exp(-5 * dt)); fta.schritt(dt, v.length()); P.visible = sp.kamart == "spiel" and sp._qt <= 0
	if _wsaeule and _wsaeule.visible and not _windrat and o.zu == "boden" and h.y < 380 and Vector2(h.x - 40, h.z + 240).length() < 9: _windrat = true; sp.hud.hinweis("Press Space twice, then let go: the wind will carry you to Aeris")
	nah = naechstes() if o.zu in ["boden", "schwimmen"] else {}; if nah and Input.is_action_just_pressed("aktion") and o.steuer and not sp.hud.offen(): benutze(nah)
func _saeule_an(d: Dictionary) -> void: var tw := create_tween(); tw.tween_method(func(x: float) -> void: d.m.set_shader_parameter("an", x), .05, 1.0, 1.2); sp.fx.huelle("saeule", d.p, 1.6, 30, Color(.5, .9, 1), 2.0); sp.fx.ring(d.p + Vector3(0, .3, 0), 7, Color(.5, .9, 1), 1.0); sp.ton.spiele("saeule", d.p); sp.hud.hinweis("Wind pillar awakened: " + d.name); sp.heile(1.0); sp.belohne({"licht": 20, "xp": 30}); Daten.speichern()
func _raetsel_schritt(d: Dictionary, h: Vector3, dt: float) -> void:
	match String(d.typ):
		"irrlicht":
			var z: Vector3 = d.ps[d.k] + Vector3(0, 1.4 + sin(Time.get_ticks_msec() * .002) * .25, 0); d.n.position = d.n.position.move_toward(z, dt * 10.5)
			if d.n.position.distance_to(z) < .5 and d.n.position.distance_to(h) < 4.6:
				if d.k < d.ps.size() - 1: d.k += 1; sp.ton.spiele("irrlicht", d.n.position, .9 + d.k * .08)
				else: geloest(d)
		"ringe":
			var n: int = d.k
			if n >= 0:
				d.zeit -= dt; sp.hud.uhr = d.zeit; if d.zeit <= 0: d.k = -1; sp.hud.uhr = 0.0; sp.ton.spiele("falsch"); for t: Dictionary in d.t: t.m.set_shader_parameter("an", .25)
				if d.zeit <= 0: return
			var z: Dictionary = d.t[maxi(n, 0)]; z.m.set_shader_parameter("an", 1.0 + .4 * sin(Time.get_ticks_msec() * .008))
			if z.p.distance_to(sp.held.mitte()) < 3.0:
				if n < 0: d.k = 0; d.zeit = 24.0; n = 0; lauf = d
				z.m.set_shader_parameter("an", .05); sp.fx.ring(z.p, 3, Color(1, .9, .5), .5, 0, (z.n as Node3D).basis.orthonormalized() * Basis(Vector3.RIGHT, PI / 2)); sp.ton.spiele("funke", z.p, .8 + n * .1); if sp.held.zu == "gleiten": var sv := sp.held.velocity; sp.held.velocity = Vector3(sv.x * 1.45, maxf(sv.y, 0) + 1.8, sv.z * 1.45)
				d.k += 1; if d.k >= d.t.size(): sp.hud.uhr = 0.0; d.k = -1; geloest(d)
		"platten": pass
func benutze(d: Dictionary) -> void:
	match String(d.art):
		"truhe": oeffne(d)
		"person": sp.hud.rede(d.wer)
		"tor":
			if d.offen: sp.reise(d.nach)
			else: sp.hud.hinweis("The %s is asleep. It wakes when %s falls." % [d.name, Daten.DER[Daten.TOR[d.nach]]]); sp.ton.spiele("falsch", d.p)
		"beere": d.da = false; d.n.visible = false; Daten.S.beeren += 1; sp.ton.spiele("pflueck", d.p); sp.fx.funken(d.p + Vector3(0, .4, 0), 2, Color(.5, .8, .4), {"n": 8, "v": 2.5, "g": .2}); sp.hud.gewinn("beere", 1); sp.melde("beeren")
		"horch": _melodie(d.rt)
		"spiegel": var t: Dictionary = d.t; t.ist = posmod(t.ist + 1, 8); sp.ton.spiele("stein", t.p, 1.4); (t.n as Node3D).create_tween().tween_property(t.n, "rotation:y", t.n.rotation.y + PI / 4, .18); _strahle(d.rt)
		"wuerfel": traegt = d; d.da = false; sp.ton.spiele("sprung", d.p); for t: Dictionary in d.rt.t: if t.get("w") == d: t.w = null; t.an = false; t.m.set_shader_parameter("an", .1)
		"ablegen": _ablegen()
func _ablegen() -> void:
	var d := traegt; traegt = {}; d.da = true; var p := sp.held.global_position + sp.held.vorn() * 1.0; p.y = sp.boden(p + Vector3(0, .5, 0)); for t: Dictionary in d.rt.t: if not t.an and Vector2(t.p.x - p.x, t.p.z - p.z).length() < 1.5: p = t.p + Vector3(0, .12, 0); t.an = true; t.w = d; t.m.set_shader_parameter("an", 1.0); sp.fx.ring(p + Vector3(0, .1, 0), 1.6, Color(.5, .9, 1), .5); sp.ton.spiele("zuendet", p); break
	d.p = p; (d.n as Node3D).create_tween().tween_property(d.n, "global_position", p, .12); sp.ton.spiele("landung", p); if d.rt.t.all(func(t: Dictionary) -> bool: return t.an): geloest(d.rt)
func oeffne(d: Dictionary) -> void:
	d.da = false; var g: float = KNOSPE[d.stufe]; var s: Kristall = d.stern; sp.ton.spiele("truhe", d.p); sp.fx.licht(d.p + Vector3(0, 1.4, 0), Daten.SELTEN[3 + d.stufe], 3, 7, 1.6)
	for k: int in d.blatt.size(): var b: Node3D = d.blatt[k]; var tb := b.create_tween(); tb.tween_interval(k * .03); tb.tween_property(b, "rotation:x", 1.22, .5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not is_instance_valid(s): _fund(d); return
	s.ruhe = 6.0; for r: Node3D in s.ringe: r.visible = true
	var tw := s.create_tween(); tw.tween_property(s, "position:y", 1.62 * g, .52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); tw.parallel().tween_method(func(x: float) -> void: s.riss(x); s.sm.set_shader_parameter("strahl", .2 + 1.8 * x); s.sm.set_shader_parameter("st", .55 + .7 * x), 0.0, 1.0, .52).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); tw.tween_callback(_fund.bind(d))
## the find and its marker belong together, or quitting in between would lose the find
func _fund(d: Dictionary) -> void:
	Daten.S.truhen.append(d.i)
	var p: Vector3 = d.p + Vector3(0, 1.62 * float(KNOSPE[d.stufe]), 0); var f: Color = Daten.SELTEN[3 + d.stufe]; if is_instance_valid(d.stern): (d.stern as Kristall).ruhe = 0.0; (d.stern as Kristall).platze([.8, 1.0, 1.25][d.stufe], [1.1, 1.4, 1.9][d.stufe])
	sp.fx.ring(p, 1.8 + .7 * d.stufe, f, .6, 0, Basis(Vector3.RIGHT, PI / 2).rotated(Vector3.UP, sp.kamyaw)); sp.fx.ring(d.p + Vector3(0, .25, 0), 2.0 + .8 * d.stufe, f, .7); sp.fx.funken(p, 1, f, {"n": 20 + 16 * int(d.stufe), "v": 6.0, "g": .30, "l": 1.2, "auf": -3.0})
	var l := {"licht": [10, 20, 45][d.stufe], "taler": [90, 200, 500][d.stufe] + 12 * Daten.S.rang, "xp": [20, 45, 90][d.stufe] + 4 * Daten.S.rang}; if d.i % 3 == 0: l.essen = 1 + d.stufe
	if d.stufe == 2: var W := Daten.waffen().filter(func(n: String) -> bool: return Waffe.D[n][2] == 4 and not Daten.S.waffen.has(n)); if W.size(): var n: String = W[absi(int(d.i)) % W.size()]; l.waffe = n; sp.hud.fund(n)
	sp.belohne(l); sp.melde("truhen"); Daten.speichern()
func splitter(p: Vector3, art: String) -> void:
	if not art in ["erzmagier", "wolf", "koloss", "glutritter"]: return
	var q := p + Vector3(0, .2, 0); var n := teil("splitter", q, B.mat("splitter", {"glanz": Color(1, .9, .6, 1)}), 1.2); neu("splitter", q, {n = n, r = 0.0}); sp.fx.huelle("saeule", q, 1.4, 40, Color(1, .9, .6), 5.0)
