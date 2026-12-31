class_name Ruf extends Node
## Star Call: a crystal star falls from the sky -> cracks open, its colour rises -> collapses -> bursts, and a hero or weapon steps out of the light.
## Phases: flug (flight), laden (charge), sog (pull), faecher (fan, ten calls only), kurz (short), zeige (show), liste (list)
const LADEN := {3: 1.2, 4: 2.1, 5: 3.3}   # how long the star charges
const SOG := {3: .24, 4: .34, 5: .62}
const KURZ := {3: .40, 4: .75, 5: 1.7}
const WAFFE := {"shin": "drachenzunge", "selene": "himmelstraene", "arion": "sonnenrichter", "yuna": "frostschwinge", "mira": "mondsichel", "taro": "donnerkeil", "luna": "mondsichel", "emi": "libellenstich", "nival": "sternkralle", "kiro": "donnerzahn"}
const O := Vector3(0, 60, 0)
const VOR := Vector3(0, 0, -1)
var L := []; var v: SubViewport; var kam: Camera3D; var him: Himmel; var sp: Spiel; var phase := ""; var t := 0.0; var best := 3; var i := -1; var st: Kristall; var spur: Spur; var figk: Node3D; var grund: MeshInstance3D; var gm: ShaderMaterial; var fig: Figur; var an: Anim; var wk: MeshInstance3D; var wk_y := 0.0; var hw := []; var fx: Fx; var weiss := 0.0; var dunkel := 0.0; var beb := 0.0; var klein := []; var tag := false; var fertig := false; var ton_s := 0
static func ziehe(n: int) -> Array:
	var S := Daten.S; var o := []
	for _k in n:
		S.zug += 1; S.ohne4 += 1; S.ohne5 += 1; var p := randf(); var s := 5 if p < .02 or S.ohne5 >= 50 else (4 if p < .16 or S.ohne4 >= 10 else 3); if s == 5: S.ohne5 = 0; S.ohne4 = 0
		elif s == 4: S.ohne4 = 0
		var held := s > 3 and randf() < .5; var name: String = Daten.rufheld(s).pick_random() if held else Daten.waffen().filter(func(w: String) -> bool: return Waffe.D[w][2] == s).pick_random(); var sp2 := Spiel.ich; var zur := 0
		if held and S.helden.has(name) and S.helden[name].st >= 6: zur = 400 if s == 5 else 80
		elif not held and S.waffen.has(name) and S.waffen[name].st >= 5: zur = [20, 80, 400][s - 3]
		var neu: bool = sp2.hole_held(name) if held else sp2.hole_waffe(name); S.licht += zur; o.append({held = held, n = name, s = s, neu = neu, zur = zur, st = S.helden[name].st if held else S.waffen[name].st})
	return o
func los(l: Array) -> void:
	L = l; sp = Spiel.ich; get_tree().root.disable_3d = true; for q: Dictionary in L: best = maxi(best, q.s)
	v = SubViewport.new(); v.own_world_3d = true; v.size = Vector2i(sp.hud.S) if sp.hud.S.x > 100 else Vector2i(1600, 900); v.msaa_3d = Viewport.MSAA_4X; add_child(v); him = Himmel.new(); him.stunde = 22.5; v.add_child(him); kam = Camera3D.new(); kam.fov = 50; kam.far = 4000; kam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; v.add_child(kam); kam.make_current(); fx = Fx.new(); v.add_child(fx); Fx.ich = sp.fx
	st = Kristall.neu(3); v.add_child(st); st.position = O; spur = Spur.new(Color(.7, .85, 1)); spur.alt = .75; v.add_child(spur)
	figk = Node3D.new(); v.add_child(figk); figk.position = O + Vector3(0, -.95, 0); grund = MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(17.8, 10) * 1.6; grund.mesh = qm; gm = Fx.mat("ruf", Daten.SELTEN[best]); grund.material_override = gm; figk.add_child(grund); grund.position = Vector3(0, .95, -8); grund.visible = false; _ph("flug"); weiss = 1.15; sp.ton.musik("ruf"); sp.ton.ui("ruf_flug")
func _ph(p: String) -> void: phase = p; t = 0
func _stelle(p: Vector3, z: Vector3, fov: float) -> void: kam.look_at_from_position(p + Vector3(sin(t * 61), sin(t * 73 + 1), 0) * .11 * beb, z, Vector3.UP); kam.fov = fov
## the star climbs one level: new points, new colour, shock wave
func _stufe(s: int) -> void:
	st.werde(s); weiss = maxf(weiss, .34); beb = 1.0; fx.ring(O, 3.4 + s * .4, Daten.SELTEN[s], .7, 0, Basis(Vector3.RIGHT, PI / 2)); fx.funken(O, 1, Daten.SELTEN[s], {"n": 40, "v": 7.0, "g": .20, "l": 1.1, "auf": 0.0}); sp.ton.ui("ruf_%d" % s, .8)
func _drehe(k: Kristall, dt: float, tempo: float) -> void: k.drehe(dt, tempo)
func _process(dt: float) -> void:
	if fertig: return
	t += dt; weiss = maxf(0, weiss - dt * 2.6); beb = maxf(0, beb - dt * 1.7)
	match phase:
		"flug":
			var u := clampf(t / 1.75, 0, 1); var e := 1.0 - pow(1.0 - u, 3.2); var a := O + Vector3(150, 285, -400); var p := a.lerp(O, e); st.position = p; _drehe(st, dt, lerpf(16, 3, u)); var fern := (p - O).length(); st.schein.scale = Vector3.ONE * (7 + fern * .34); st.sm.set_shader_parameter("st", 1.1); var r := Vector3(.6, -.5, 0).normalized() * (.35 + fern * .02); if u < .97: spur.punkt(p - r, p + r)
			fx.funken(p, 1, Color(.75, .88, 1), {"n": 2, "v": 2.0 + fern * .03, "g": .10 + fern * .014, "l": .8, "auf": 0.0}); _stelle(O + Vector3(-1.4 * (1 - u), -2.5, 5.9), p.lerp(O, smoothstep(.55, 1, u)), lerpf(60, 40, u))
			if u >= 1: beb = 1.0; sp.ton.ui("ruf_einschlag", 1.5); fx.ring(O, 4.0, Color(.7, .85, 1), .6, 0, Basis(Vector3.RIGHT, PI / 2)); _ph("laden")
		"laden":
			var d: float = LADEN[best]; var u := clampf(t / d, 0, 1); if best >= 4 and st.stufe < 4 and t > .8: _stufe(4)
			if best == 5 and st.stufe < 5 and t > 1.75: _stufe(5)
			var x := pow(u, 1.7); st.riss(x); st.sm.set_shader_parameter("strahl", .3 + 1.9 * x); st.sm.set_shader_parameter("st", .9 + .5 * x); st.scale = Vector3.ONE * (1 + .05 * sin(t * (8 + 26 * u)) * (.3 + u)); _drehe(st, dt, 1.0 + 6.0 * x); beb = maxf(beb, .30 * x); _stelle(O + Vector3(sin(t * .5) * .5, -2.5, 5.9) * lerpf(1.0, .77, smoothstep(0, 1, u)), O, 40)
			if randf() < dt * (10 + 50 * u): fx.funken(O + Vector3(randfn(0, 1.0), randfn(0, .8), 0), 1, Daten.SELTEN[st.stufe], {"n": 2, "v": 1.6, "g": .10, "l": .9, "auf": 1.0})
			if u >= 1: _ph("sog"); sp.ton.ui("ruf_auf", .8)
		"kurz":   # with ten calls: the next small star moves to the middle and cracks open
			var s: int = L[i].s; var d: float = KURZ[s]; var u := clampf(t / d, 0, 1); var h := smoothstep(0, minf(.34 / d, 1), u); st.position = (st.get_meta("von") as Vector3).lerp(O, h); st.scale = Vector3.ONE * lerpf(.10, .82, h) * (1 + .05 * sin(t * 40) * u); st.riss(pow(u, 1.4)); st.sm.set_shader_parameter("strahl", .3 + 1.8 * u); _drehe(st, dt, 5 + 8 * u); beb = maxf(beb, .22 * u * (s - 3)); _stelle(O + Vector3(0, .1, 4.4), O, 38)
			if u >= 1: _ph("sog")
		"sog":
			var s: int = best if i < 0 else L[i].s; var u := clampf(t / (float(SOG[s]) * (1.0 if i < 0 else .6)), 0, 1); st.scale = Vector3.ONE * lerpf(1.0 if i < 0 else .82, .16, u * u); st.riss(1.0 + u); _drehe(st, dt, 18); dunkel = .72 * smoothstep(0, .8, u); st.sm.set_shader_parameter("st", 1.4 * (1 - .75 * u)); _stelle(O + (Vector3(0, -1.92, 4.54) if i < 0 else Vector3(0, .1, 4.4)), O, lerpf(40, 34, u))
			if u >= 1: _platze(s)
		"faecher":
			for k in klein.size(): var q: Dictionary = klein[k]; var h: float = 1.0 - pow(1.0 - clampf((t - k * .035) / .75, 0, 1), 3.0); var w := PI * (1.08 - 1.16 * k / 9.0); var bo := O + Vector3(cos(w) * 2.55, sin(w) * 1.35 - .35, 0); var e := smoothstep(1.35, 1.95, t - k * .02); q.k.position = O.lerp(bo, h).lerp(_reihe(k), e); q.k.scale = Vector3.ONE * lerpf(.27 * h, .055, e); _drehe(q.k, dt, 2.5)
			_stelle(O + Vector3(0, -1.92, 4.54), O, 40); if t > 2.05: _naechster()
		"zeige":
			var u := 1 - exp(-t * 3.0); var q: Dictionary = L[i]; gm.set_shader_parameter("t", u); gm.set_shader_parameter("fokus", Vector2(.24 * smoothstep(.1, 1.1, t), 0)); var g := clampf(t / .55, 0, 1); var gr := lerpf(.12, 1.0, 1 - pow(1 - g, 3.0)); var hell := clampf((1.35 if q.s == 5 else 1.0) - t * 1.25, 0, 1) * 2.8; var zf: float = .55 * smoothstep(.15, 1.1, t)
			if q.held and fig: var ti := Daten.ist_tier(q.n); var gk: float = 1.0 if not ti else 1.42 / float(fig.info.hoch); fig.scale = Vector3.ONE * gr * gk; fig.position = Vector3(zf, .95 - (1.01 if not ti else .72 * gk) * gr, 0); fig.rotation.y = PI + lerpf(2.6, .22 if not ti else -.62, u); fig.blitz(Color.WHITE, hell); for w2: MeshInstance3D in hw: (w2.material_override as ShaderMaterial).set_shader_parameter("treffer", Color(1, 1, 1, hell))
			if q.held and fig: an.setze(an.bild(Held.pose(q.n)) if t > .28 else an.ziel("stehen", dt, 0), dt, 9); fig.setze("lid", 2.0 if fmod(t, 3.4) > 3.28 else 0.0); fig.setze("mund", 0.0)
			elif wk: wk.scale = Vector3.ONE * float(wk.get_meta("g")) * gr; wk.rotation = Vector3(0, sin(t * .7) * .75 + 7.0 * (1 - u), -.62); wk.position = Vector3(zf, .95 + sin(t * 1.6) * .05, 0) - wk.basis * (wk.mesh.get_aabb().get_center() - Vector3(0, wk_y * .55, 0)); (wk.material_override as ShaderMaterial).set_shader_parameter("treffer", Color(1, 1, 1, hell))
			_stelle(O + Vector3(0, .1, lerpf(4.4, 3.7, u)), O, 35); if randf() < dt * 6: fx.funken(O + Vector3(randf_range(-2, 2), randf_range(-1.1, .4), -.8), 1, Daten.SELTEN[q.s], {"n": 1, "v": .4, "g": .09, "l": 2.4, "auf": .3})
	for k in klein.size(): if klein[k].k and phase in ["kurz", "sog", "zeige"]: klein[k].k.position = _reihe(k); klein[k].k.scale = Vector3.ONE * .055; _drehe(klein[k].k, dt, 1.6)
## waiting stars: a small row at the top left
func _reihe(k: int) -> Vector3: return O + Vector3(-1.92 + k * .155, 1.0, 0)
func _platze(s: int) -> void:
	dunkel = 0; weiss = [.8, .95, 1.2][s - 3]; beb = [.8, 1.1, 1.6][s - 3]; var f: Color = Daten.SELTEN[s]; st.scale = Vector3.ONE * (1.0 if i < 0 else .82); st.tempo = 1.0; st.platze([.75, .9, 1.1][s - 3], [1.5, 2.0, 2.9][s - 3]); if s == 5: st.create_tween().tween_property(st, "tempo", 1.0, .9).from(.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	st.hinter = 1.6; fx.ring(O, 5.0 + s, f, .9, 0, Basis(Vector3.RIGHT, PI / 2)); fx.funken(O, 1, f, {"n": 30 * (s - 2), "v": 11.0, "g": .26, "l": 1.5, "auf": -1.0}); fx.funken(O, 0, f.lerp(Color.WHITE, .5), {"n": 24 * (s - 2), "v": 7.0, "g": .14, "l": 1.8, "auf": .4}); sp.ton.ui("ruf_einschlag", 1.0 if i < 0 else 1.25); st = null
	if L.size() > 1 and i < 0:
		for k in L.size(): var q := Kristall.neu(L[k].s); q.schein.scale = Vector3.ONE * 5; q.position = O; q.scale = Vector3.ONE * .01; v.add_child(q); klein.append({k = q})
		_ph("faecher")
	else: i = maxi(i, 0); _zeige()
func _naechster() -> void:
	i += 1; if fig: fig.queue_free(); fig = null
	if wk: wk.queue_free(); wk = null
	st = klein[i].k; klein[i].k = null; gm.set_shader_parameter("fokus", Vector2.ZERO); st.set_meta("von", st.position); _ph("kurz"); sp.ton.ui("ruf_%d" % L[i].s, 1.3)
func _zeige() -> void:
	if not tag: tag = true; spur.visible = false; grund.visible = true; him.stelle(10.0)
	if fig: fig.queue_free(); fig = null
	if wk: wk.queue_free(); wk = null
	var q: Dictionary = L[i]; var f: Color = Daten.SELTEN[q.s]; gm.set_shader_parameter("farbe", f); gm.set_shader_parameter("farbe2", Daten.FARBE[Daten.HELD[q.n].e] if q.held else f.lerp(Color(.25, .3, .8), .55)); gm.set_shader_parameter("zacken", {3: 4.0, 4: 8.0, 5: 8.0}[q.s]); sp.ton.ui("ruf_%d" % q.s)
	if q.held:
		fig = Figur.new(); figk.add_child(fig); fig.baue(q.n); an = Held.regie(fig, q.n); hw = Held.ruest(fig, q.n, WAFFE.get(q.n, Daten.HELD[q.n].wa))
	else: wk = Waffe.knoten(q.n); figk.add_child(wk); var ho := wk.mesh.get_aabb().size.y; wk.set_meta("g", (1.75 if ho < 1.7 else 2.15) / ho); wk_y = 0.0
	_ph("zeige")
func weiter() -> void:
	match phase:
		"flug": t = maxf(t, 1.7)
		"laden": t = maxf(t, float(LADEN[best]) - .35)
		"faecher": t = maxf(t, 1.4)
		"kurz": t = maxf(t, float(KURZ[L[i].s]) - .1)
		"zeige":
			if t < .5: return
			if i + 1 < L.size(): _naechster()
			elif L.size() > 1: _liste()
			else: ende()
func eingabe(ev: InputEvent) -> void:
	if (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		var h := sp.hud; if h._druecke(h.C.get_local_mouse_position()): return
		weiter()
	elif ev.is_action_pressed("aktion") or ev.is_action_pressed("springen") or ev.is_action_pressed("ui_accept"): (ende if phase == "liste" else weiter).call()
	elif ev.is_action_pressed("pause"): _alles()
	get_viewport().set_input_as_handled()
func _liste() -> void:
	for q: Dictionary in klein: if q.k: q.k.queue_free(); q.k = null
	if st: st.queue_free(); st = null
	if fig: fig.queue_free(); fig = null
	if wk: wk.queue_free(); wk = null
	spur.visible = false; grund.visible = true; dunkel = 0; gm.set_shader_parameter("farbe", Daten.SELTEN[best]); gm.set_shader_parameter("farbe2", Color(.22, .28, .75)); gm.set_shader_parameter("fokus", Vector2.ZERO); gm.set_shader_parameter("licht", .45); gm.set_shader_parameter("t", 1.0); kam.look_at_from_position(O + Vector3(0, 0, 3.7), O, Vector3.UP); kam.fov = 35; weiss = .8; _ph("liste"); sp.ton.ui("ruf_%d" % best)
func _alles() -> void:
	if phase == "liste": ende()
	elif L.size() > 1: _liste()
	elif phase != "zeige":
		if st: st.queue_free(); st = null
		dunkel = 0; weiss = .8; i = 0; _zeige()
	else: ende()
func ende() -> void:
	if fertig: return
	fertig = true; get_tree().root.disable_3d = false; sp.himmel.stelle(sp.himmel.stunde); sp.hud.ruf_ende.call_deferred()
func male(h: Hud) -> void:
	var S := h.S; h.C.draw_texture_rect(v.get_texture(), Rect2(Vector2.ZERO, S), false)
	if dunkel > 0: h.C.draw_rect(Rect2(Vector2.ZERO, S), Color(.01, .01, .04, dunkel * .6))
	if phase == "zeige": _male_fund(h, S)
	elif phase == "liste": _male_liste(h, S)
	if weiss > 0: h.C.draw_rect(Rect2(Vector2.ZERO, S), Color(1, 1, 1, minf(weiss, 1)))
	if phase != "liste": h.kristallknopf(Rect2(S.x - 214, 26, 182, 44), "Skip", "", _alles, 2)
## name with star sign: every rarity is a line of cut stars
func _male_fund(h: Hud, S: Vector2) -> void:
	var q: Dictionary = L[i]; var a := smoothstep(.55, 1.1, t); var x := S.x * .085; var y := S.y * .63; var f: Color = Daten.SELTEN[q.s]; var D: Variant = Daten.HELD[q.n] if q.held else Waffe.D[q.n]
	h.schatten(Rect2(-S.x * .42, y - S.y * .46, S.x * 1.06, S.y * 1.0), .80 * a)
	h.txt(Vector2(x - 40 * (1 - a), y), D.n if q.held else D[0], 88, Color(1, 1, 1, a), 0, 14); var P := []; var zz := [0.0, -20.0, 5.0, -15.0, 9.0]
	for k in q.s: P.append(Vector2(x + 22 + k * 74, y + 56 + zz[k]))
	for k in q.s:
		var z := clampf((t - .85 - k * .13) * 5, 0, 1); if k > 0 and z > 0: h.C.draw_line(P[k - 1], (P[k - 1] as Vector2).lerp(P[k], z), Color(f.lerp(Color.WHITE, .5), .75), 1.6, true)
	for k in q.s: var z := clampf((t - .85 - k * .13) * 5, 0, 1); if z > .02: h.kristall(P[k], 24 * z * (1 + 1.1 * (1 - z)), f, 4 if q.s < 5 else 8, .5 * (1 - z), .5)
	var yy := y + 118; var xx := x; if q.held: h.bild("e_" + D.e, Rect2(x - 4, yy - 28, 40, 40), Color(1, 1, 1, a)); xx += 46
	h.txt(Vector2(xx, yy), Daten.KLASSE[D.w if q.held else D[1]], 24, Color(1, 1, 1, a), 0, 5, "Bold"); h.txt(Vector2(x, yy + 36), D.t if q.held else D[6], 21, Color(1, .95, .82, .92 * a), 0, 5, "Semibold")
	var n := "New" if q.neu else ("Starlight +%d" % q.zur if q.zur else ("Star sign %d" % int(q.st) if q.held else "Tempering %d" % int(q.st))); if a > 0: h.kristall(Vector2(x + 10, y - 106), 13, Color(1, .84, .42) if q.neu else f, 4, t * .8, .4); h.txt(Vector2(x + 32, y - 98), n, 24, Color(1, .92, .66, a) if q.neu else Color(1, 1, 1, a), 0, 6)
## ten shards of light, the rarest in the middle
func _male_liste(h: Hud, S: Vector2) -> void:
	var Q := L.duplicate(); Q.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return [a.s, int(a.held)] > [b.s, int(b.held)]); var platz := []; platz.resize(Q.size()); var mi := (Q.size() - 1) / 2
	for k in Q.size(): platz[clampi(mi + ((k + 1) / 2) * (1 if k % 2 else -1), 0, Q.size() - 1)] = Q[k]
	var b := minf(S.x * .088, 150.0); var c := Vector2(S.x / 2, S.y * .468)
	for k in platz.size():
		var q: Dictionary = platz[k]; var ab := absf(k - mi); var z := clampf(t * 3.2 - ab * .22, 0, 1); z = 1 - pow(1 - z, 3); var ho: float = S.y * (.330 - .011 * ab) * (1.0 + .05 * (q.s - 3)); h.lichtsplitter(c + Vector2((k - (platz.size() - 1) / 2.0) * b * 1.06, (14.0 if k % 2 else -14.0) + 70 * (1 - z)), b * .5, ho, q, z, t)
	h.kristallknopf(Rect2(S.x / 2 - 140, S.y - 92, 280, 58), "Next", "", ende, 1)
