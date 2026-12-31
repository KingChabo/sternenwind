class_name Feind extends CharacterBody3D
## Enemies and bosses: search, announce, strike, recover
const G := 22.0
# a movement, typ, d duration, t hit point (share), r reach/radius, w angle, x factor, von/bis distance, cd pause, p from phase
const ATT := {
	"tropf": [{a = "sprung", typ = "sprung", d = 1.15, t = .54, r = 1.5, x = 1.0, von = 0, bis = 5.0, cd = 2.6}],
	"wurzling": [{a = "hieb", typ = "nah", d = 1.15, t = .50, r = 2.1, w = 110, x = 1.0, von = 0, bis = 2.0, cd = 1.6}, {a = "doppel", typ = "sprung", d = 1.5, t = .52, r = 1.7, x = 1.3, von = 3.0, bis = 6.5, cd = 6.0}],
	"wurfling": [{a = "wurf", typ = "schuss", d = 1.3, t = .50, r = .42, x = 1.0, v = 13.0, art = "stein", schwer = 9.0, von = 4, bis = 17, cd = 2.6}, {a = "faust", typ = "nah", d = 1.1, t = .50, r = 1.9, w = 100, x = .7, von = 0, bis = 1.8, cd = 2}],
	"dornwolf": [{a = "biss", typ = "nah", d = .85, t = .50, r = 2.3, w = 90, x = .8, von = 0, bis = 2.2, cd = 1.4}, {a = "sprung", typ = "sprung", d = 1.1, t = .56, r = 1.5, x = 1.1, von = 3, bis = 8.5, cd = 4.5}],
	"waechter": [{a = "hieb", typ = "nah", d = 1.7, t = .49, r = 3.8, w = 130, x = 1.0, von = 0, bis = 3.2, cd = 1.8}, {a = "doppel", typ = "kreis", d = 2.0, t = .51, r = 3.4, vor = 2.2, x = 1.5, von = 0, bis = 4.0, cd = 5.0}, {a = "kreisel", typ = "wirbel", d = 2.8, t = .28, r = 3.3, x = .55, von = 0, bis = 6, cd = 9.0}],
	"magier": [{a = "wurf", typ = "schuss", d = 1.5, t = .50, r = .45, x = .9, v = 10.0, art = "kugel", n = 1, sucht = 1.1, von = 2.5, bis = 18, cd = 2.6}, {a = "ruf", typ = "regen", d = 2.0, t = .35, r = 1.9, x = 1.1, n = 3, von = 0, bis = 16, cd = 7.0}],
	"titan": [{a = "tritt", typ = "kreis", d = 2.1, t = .51, r = 5.2, vor = 1.4, x = 1.0, von = 0, bis = 5.0, cd = 2.5}, {a = "doppel", typ = "kreis", d = 2.5, t = .51, r = 6.4, vor = 4.6, x = 1.5, von = 2, bis = 9, cd = 5.0}, {a = "wurf", typ = "schuss", d = 2.2, t = .50, r = 1.1, x = 1.2, v = 17.0, art = "stein", schwer = 11.0, n = 1, knall = 3.0, von = 8, bis = 34, cd = 3.5}, {a = "kreisel", typ = "wirbel", d = 3.4, t = .28, r = 6.4, x = .7, von = 0, bis = 9, cd = 13, p = 1}, {a = "ruf", typ = "regen", d = 2.4, t = .3, r = 2.6, x = 1.0, n = 6, von = 0, bis = 40, cd = 14, p = 1}],
	"wolf": [{a = "biss", typ = "nah", d = .95, t = .50, r = 3.6, w = 100, x = .8, von = 0, bis = 3.2, cd = 1.2}, {a = "sprung", typ = "sprung", d = 1.2, t = .56, r = 2.8, x = 1.2, von = 4, bis = 15, cd = 3.5}, {a = "schwanz", typ = "kreis", d = 1.4, t = .50, r = 4.0, vor = 0, x = .9, von = 0, bis = 4, cd = 6}, {a = "ruf", typ = "rudel", d = 2.0, t = .4, r = 0, x = 0, von = 0, bis = 40, cd = 22}, {a = "sprung", typ = "kette", d = 1.0, t = .56, r = 2.6, x = 1.0, n = 3, von = 3, bis = 20, cd = 12, p = 1}],
	"erzmagier": [{a = "wurf", typ = "schuss", d = 1.4, t = .48, r = .5, x = .8, v = 12.0, art = "kugel", n = 3, sucht = 1.0, von = 2, bis = 30, cd = 2.0}, {a = "ruf", typ = "regen", d = 2.0, t = .3, r = 2.3, x = 1.1, n = 6, von = 0, bis = 34, cd = 6.5}, {a = "ruf", typ = "sprungweg", d = 1.0, t = .5, r = 2.4, x = .8, von = 0, bis = 4, cd = 5.0}, {a = "ruf", typ = "stern", d = 2.6, t = .35, r = .45, x = .8, v = 9.0, art = "kugel", n = 14, von = 0, bis = 30, cd = 10, p = 1}],
	"koloss": [{a = "biss", typ = "nah", d = 1.4, t = .50, r = 5.4, w = 100, x = 1.0, von = 0, bis = 5.0, cd = 1.8}, {a = "stampf", typ = "kreis", d = 2.0, t = .51, r = 6.0, vor = 1.0, x = 1.3, von = 0, bis = 7, cd = 5.0}, {a = "atem", typ = "atem", d = 3.2, t = .36, bis_t = .80, r = 13.0, w = 46, x = .42, von = 3, bis = 14, cd = 8.0}, {a = "sprung", typ = "sprung", d = 1.6, t = .56, r = 4.2, x = 1.4, von = 8, bis = 24, cd = 7.0}, {a = "ruf", typ = "regen", d = 2.2, t = .3, r = 2.6, x = 1.0, n = 8, von = 0, bis = 40, cd = 13, p = 1}],
	"glutritter": [{a = "s0", typ = "nah", d = 1.25, t = .44, r = 4.3, w = 170, x = .9, von = 0, bis = 3.6, cd = .5, folgt = 1}, {a = "s1", typ = "nah", d = 1.2, t = .42, r = 4.3, w = 170, x = .9, von = 0, bis = 4.4, cd = .9, folgt = 2}, {a = "s2", typ = "sprung", d = 1.55, t = .48, r = 3.4, x = 1.5, von = 3.5, bis = 13, cd = 4.0}, {a = "s0", typ = "welle", d = 1.35, t = .44, r = 1.2, x = 1.0, v = 17.0, von = 5, bis = 26, cd = 5.0}, {a = "ruf", typ = "regen", d = 2.2, t = .35, r = 2.4, x = 1.1, n = 7, von = 0, bis = 40, cd = 13, p = 1}],
	"nyxar": [{a = "biss", typ = "nah", d = 1.4, t = .50, r = 7.6, w = 70, x = 1.0, von = 0, bis = 7.4, cd = 1.6}, {a = "klaue", typ = "kreis", d = 1.5, t = .50, r = 5.2, vor = 3.2, x = 1.1, von = 0, bis = 6.5, cd = 3.0}, {a = "schwanz", typ = "kreis", d = 1.9, t = .52, r = 8.4, vor = 0, x = 1.0, von = 0, bis = 8, cd = 8.0}, {a = "atem", typ = "atem", d = 3.4, t = .38, bis_t = .80, r = 17.0, w = 44, x = .45, von = 4, bis = 19, cd = 8.0}, {a = "ruf", typ = "sturz", d = 4.6, t = .80, r = 7.0, x = 1.7, von = 6, bis = 60, cd = 13.0}, {a = "ruf", typ = "regen", d = 2.6, t = .3, r = 2.9, x = 1.1, n = 10, von = 0, bis = 60, cd = 12, p = 1}, {a = "ruf", typ = "stern", d = 2.8, t = .35, r = .6, x = .8, v = 11.0, art = "kugel", n = 20, von = 0, bis = 60, cd = 14, p = 2}],
	"mondriese": [{a = "tritt", typ = "kreis", d = 2.0, t = .51, r = 5.2, vor = 1.4, x = 1.0, von = 0, bis = 5.0, cd = 2.6}, {a = "doppel", typ = "kreis", d = 2.4, t = .51, r = 6.8, vor = 4.6, x = 1.4, von = 2, bis = 9, cd = 5.5}, {a = "wurf", typ = "schuss", d = 2.0, t = .50, r = .7, x = .8, v = 11.0, art = "kugel", n = 3, sucht = .9, von = 6, bis = 34, cd = 3.2}, {a = "ruf", typ = "stern", d = 2.6, t = .35, r = .5, x = .8, v = 9.0, art = "kugel", n = 16, von = 0, bis = 34, cd = 11}, {a = "ruf", typ = "regen", d = 2.4, t = .3, r = 2.6, x = 1.0, n = 7, von = 0, bis = 40, cd = 12, p = 1}],
	"sonnenkoloss": [{a = "biss", typ = "nah", d = 1.35, t = .50, r = 5.4, w = 100, x = 1.0, von = 0, bis = 5.0, cd = 1.8}, {a = "stampf", typ = "welle", d = 1.8, t = .51, r = 1.3, x = 1.0, v = 16.0, von = 4, bis = 24, cd = 5.0}, {a = "atem", typ = "atem", d = 3.2, t = .36, bis_t = .80, r = 13.0, w = 46, x = .42, von = 3, bis = 14, cd = 8.0}, {a = "sprung", typ = "kette", d = 1.4, t = .56, r = 3.8, x = 1.2, n = 2, von = 6, bis = 24, cd = 8.0}, {a = "ruf", typ = "regen", d = 2.2, t = .3, r = 2.6, x = 1.0, n = 9, von = 0, bis = 40, cd = 13, p = 1}]}
const TON := {"selun": Color(.62, .72, 1, .55), "solmar": Color(1, .66, .40, .50)}
const FIGUR := {"mondriese": ["titan", 1.0], "sonnenkoloss": ["koloss", 1.0], "wolf": ["dornwolf", 2.05], "erzmagier": ["magier", 1.75], "glutritter": ["glutritter", 1.35], "titan": ["titan", 1.0], "nyxar": ["nyxar", 1.0], "koloss": ["koloss", 1.0]}
var art := ""; var d := {}; var e := ""; var lv := 1; var lp := 1.0; var lpm := 1.0; var an := 1.0; var skala := 1.0; var boss := false; var aura := ""; var aura_t := 0.0; var weich := 0.0; var eis := 0.0
var fig: Figur; var ta: TierAnim; var heim := Vector3.ZERO; var zu := "ruhe"; var zt := 0.0; var akt := {}; var au := 0.0; var schlug := false; var cd := {}; var pause := 0.0; var haltung := 0.0; var phase := 0; var gier := Vector3.ZERO; var yaw := 0.0; var sp: Spiel; var gruppe := []; var ziel := Vector3.ZERO; var start := Vector3.ZERO; var takt := 0.0; var wegt := 0.0; var schild := 0.0; var schildm := 0.0; var tot_t := 0.0; var kreis := 1.0; var waffe: MeshInstance3D; var rest := 0; var ring_t := 0.0; var fern := false; var gesehen := 0.0; var schub := Vector3.ZERO; var luft := 0.0
static func mach(a: String, el: String, stufe: int, p: Vector3) -> Feind:
	var f := Feind.new(); f.art = a; f.e = el; f.lv = stufe; f.d = Daten.FEIND[a]; f.sp = Spiel.ich; f.heim = p; f.boss = f.d.has("boss"); f.lpm = f.d.lp * (1.0 + .13 * (stufe - 1)); f.lp = f.lpm; f.an = f.d.an * (1.0 + .10 * (stufe - 1)) * 1.35
	var fn: String = FIGUR[a][0] if FIGUR.has(a) else ("tropf_" + el if a == "tropf" else a); f.skala = FIGUR[a][1] if FIGUR.has(a) else (randf_range(.9, 1.2) if not a in ["waechter"] else 1.0)
	f.fig = Figur.new(); var dr := Node3D.new(); dr.name = "D"; dr.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; f.add_child(dr); dr.add_child(f.fig); f.fig.baue(fn); dr.scale = Vector3.ONE * f.skala; f.ta = TierAnim.new(f.fig); if TON.has(f.sp.welt.art): f.fig.setze("toenung", TON[f.sp.welt.art] if a != "sonnenkoloss" else Color(1, .52, .14, .80)); f.fig.mi.visibility_range_end = 420 if f.boss else 130
	if a == "glutritter": f.waffe = Waffe.knoten("glutzahn"); var b := BoneAttachment3D.new(); f.fig.skel.add_child(b); b.bone_name = "handR"; b.add_child(f.waffe); f.waffe.transform = Held.griff(false).scaled_local(Vector3.ONE * 1.6)
	var c := CollisionShape3D.new(); var k := CapsuleShape3D.new(); k.radius = f.d.r * (f.skala if not f.boss else 1.0); k.height = maxf(f.d.h * (f.skala if not f.boss else 1.0), k.radius * 2); c.shape = k; c.position.y = k.height / 2; f.add_child(c); f.collision_layer = 4; f.collision_mask = 1; f.floor_max_angle = 1.0; f.floor_snap_length = .6
	if a in ["magier", "erzmagier"]: f.schildm = f.lpm * (.35 if a == "magier" else .22); f.schild = f.schildm
	f.yaw = randf() * TAU; f.position = p; f.pause = randf() * 1.5; f.kreis = -1.0 if randf() < .5 else 1.0; return f
func mitte() -> Vector3: return global_position + Vector3(0, d.h * (skala if not boss else 1.0) * .5 + ta.flug, 0)
func kopf() -> Vector3: return global_position + Vector3(0, d.h * (skala if not boss else 1.0) + .25 + ta.flug, 0)
func rr() -> float: return d.r * (skala if not boss else 1.0)
func blick() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
func wecke() -> void:
	if zu != "ruhe" or lp <= 0: return
	zu = "wach"; pause = randf_range(.3, .9) + (1.0 if boss else 0.0); sp.fx.zahl(kopf() + Vector3(0, .3, 0), "!", Color(1, .75, .25), 1.5)
	if boss: sp.boss_an(self)
	for g: Feind in gruppe: if is_instance_valid(g) and g.zu == "ruhe": g.wecke()
func _physics_process(dt: float) -> void:
	if sp.halt > 0.0: velocity = Vector3.ZERO; return
	var h := sp.held.global_position; var zuh := h - global_position; zuh.y = 0; var ab := zuh.length() - rr(); var dy := absf(h.y - global_position.y); fern = ab > 44
	if fern and lp > 0:
		velocity = Vector3.ZERO
		if zu != "ruhe" and ab > 60: _heim()
		return
	zt += dt; aura_t -= dt; weich -= dt; pause -= dt; wegt -= dt; haltung = maxf(0, haltung - dt * 7); schub = schub.move_toward(Vector3.ZERO, dt * 22)
	for k: int in cd: cd[k] -= dt
	if aura_t <= 0 and aura != "" and not (art == "tropf"): aura = ""
	var v := Vector3.ZERO
	if eis > 0.0:
		eis -= dt
		if eis <= 0: fig.blitz(Color.WHITE, 0.0); sp.fx.funken(mitte(), 3, Daten.FARBE.frost, {"n": 16, "v": 5.0, "g": .25})
		velocity.x = 0; velocity.z = 0; velocity.y -= G * dt; move_and_slide(); return
	match zu:
		"ruhe":
			if ab < (32.0 if boss else 15.0) and dy < 12 and sp.held.zu != "tot" and not sp.friede: gesehen += dt * (2.5 if ab < 7 else 1.0)
			if gesehen > .5: wecke()
			if gier == Vector3.ZERO or zt > 5: zt = randf() * 2; gier = heim + Vector3(randf_range(-5, 5), 0, randf_range(-5, 5)) if randf() < .6 and not boss else Vector3.ZERO
			if gier != Vector3.ZERO:
				var q := gier - global_position; q.y = 0; if q.length() < .6: gier = Vector3.ZERO
				else: v = q.normalized() * d.v * .32; _dreh(q, dt, 3)
		"wach":
			var lim := 60.0 if boss else 42.0
			if global_position.distance_to(heim) > lim or sp.held.zu == "tot" or dy > 26: _heim(); return
			_dreh(zuh, dt, 5.0 if not boss else 3.2); var w := _waehle(ab, dy)
			if pause <= 0 and w >= 0 and (boss or sp.frei_marke(self)): _beginne(w)
			else:
				var nah := 1.4 if not art in ["wurfling", "magier", "erzmagier"] else 7.5
				if ab > nah + 1.2: v = zuh.normalized() * d.v * (1.0 if ab > 5 else .75) * (1.2 if phase else 1.0)
				elif ab < nah - 1.0 and not boss: v = -zuh.normalized() * d.v * .5
				else: v = Vector3(zuh.z, 0, -zuh.x).normalized() * kreis * d.v * .28
				if randf() < dt * .3: kreis = -kreis
				for g: Feind in sp.feinde: if g != self and g.lp > 0: var q := global_position - g.global_position; q.y = 0; var l := q.length(); if l < rr() + g.rr() + .5 and l > .01: v += q / l * 2.0
		"angriff": v = _angriff(dt, ab)
		"taumel":
			if zt > (3.2 if boss else 1.6): zu = "wach"; haltung = 0; pause = .4
		"zuck":
			if zt > .34: zu = "wach"; pause = maxf(pause, .15)
		"heim":
			var q := heim - global_position; q.y = 0; v = q.normalized() * d.v * 1.2; _dreh(q, dt, 6); lp = minf(lpm, lp + lpm * dt * .3)
			if q.length() < 1.5 or zt > 14: zu = "ruhe"; global_position = heim if zt > 14 else global_position; lp = lpm; schild = schildm; gesehen = 0; phase = 0; if boss: sp.boss_aus(self)
		"tot":
			tot_t += dt; fig.loese(clampf(tot_t * (.55 if boss else 1.3) - .15, 0, 1)); v = Vector3.ZERO
			if tot_t > (2.4 if boss else 1.1): sp.feinde.erase(self); queue_free(); return
	if ta.flug > .3 or luft > 0: luft -= dt
	velocity.x = v.x + schub.x; velocity.z = v.z + schub.z
	velocity.y = velocity.y - G * dt if not is_on_floor() or velocity.y > 0 else -1.0
	move_and_slide(); var b := sp.welt.h(position.x, position.z)
	if position.y < b - .5 and heim.y < b + 60: position.y = b + .05; velocity.y = 0
	if position.y < heim.y - 40: _sturz()
func _sturz() -> void: global_position = heim + Vector3(0, .4, 0); velocity = Vector3.ZERO; if not boss: sp.schaden(self, lpm, "", 0, heim)
func _heim() -> void: zu = "heim"; zt = 0; akt = {}; sp.marken.erase(self); ta.flug = 0
func _process(dt: float) -> void:
	if fern and not boss: return
	if sp.halt > 0.0: return
	var v2 := Vector2(velocity.x - schub.x, velocity.z - schub.z).length(); ta.kampf = zu in ["wach", "angriff", "zuck"]
	if eis <= 0.0: ta.schritt(dt, v2 if zu != "angriff" else minf(v2, 1.0) * 0.0, akt.get("a", "") if zu == "angriff" else "", au, 1.0 if zu == "taumel" else (.55 if zu == "zuck" else (1.0 if zu == "tot" else 0.0)))
	($D as Node3D).rotation.y = yaw; $D.rotation.x = 0.0
func _dreh(z: Vector3, dt: float, k: float) -> void: if z.length() > .05: yaw = lerp_angle(yaw, atan2(-z.x, -z.z), 1.0 - exp(-k * dt))
func _waehle(ab: float, dy: float) -> int:
	var L: Array = ATT[art]; var gut := []
	for i in L.size():
		var a: Dictionary = L[i]
		if cd.get(i, 0.0) > 0 or a.get("p", 0) > phase or ab < a.von or ab > a.bis or (dy > 3.5 and a.typ in ["nah", "kreis", "wirbel"] and not boss): continue
		for _k in (3 if a.cd > 4 else 2): gut.append(i)
	return gut.pick_random() if gut else -1
func _beginne(i: int) -> void:
	akt = ATT[art][i]; cd[i] = akt.cd * randf_range(.85, 1.2) * (.75 if phase else 1.0); zu = "angriff"; au = 0; schlug = false; zt = 0; takt = 0; rest = akt.get("n", 1); start = global_position; var h := sp.held.boden_p(); var b := blick(); var dauer: float = akt.d * akt.t; ziel = global_position + b * float(akt.get("vor", 0)); ton_an()
	match String(akt.typ):
		"kreis": sp.fx.warn(ziel, akt.r, dauer)
		"sprung", "kette": ziel = h - (h - global_position).normalized() * .4; sp.fx.warn(ziel, akt.r, dauer)
		"nah": if not boss: sp.fx.funken(kopf(), 1, Color(1, .5, .3), {"n": 1, "v": 0.0, "g": .5, "l": .3, "auf": 0.0})
		"wirbel": sp.fx.warn(global_position, akt.r, dauer)
		"sturz": sp.fx.funken(mitte(), 5, Color(.4, .3, .6, .5), {"n": 24, "v": 8.0, "g": 2.0, "l": 1.0})
		"atem": sp.fx.funken(mitte() + b * rr(), 0, Daten.FARBE[e], {"n": 20, "v": 1.0, "g": .4, "l": .7, "r": 1.6})
		"ruf", "regen", "stern", "rudel": sp.fx.ring(global_position + Vector3(0, .2, 0), rr() + 1.6, Daten.FARBE[e], dauer + .4, 2)
func ton_an() -> void: if boss or randf() < .5: sp.ton.spiele("knurr" if d.h > 2 else "quiek", global_position, 1.0 if not boss else .75)
func _angriff(dt: float, _ab: float) -> Vector3:
	var u0 := au; au += dt / float(akt.d) * (1.18 if phase else 1.0); var t: float = akt.t; var h := sp.held.boden_p(); var v := Vector3.ZERO; var tr := u0 < t and au >= t; var typ: String = akt.typ
	if au < t - .12: _dreh(h - global_position if not typ in ["sprung", "kette", "sturz"] else ziel - global_position, dt, 4.0 if typ != "kreis" else .6)
	match typ:
		"nah":
			if au > t - .12 and au < t + .02: v = blick() * d.v * 1.1
			if tr: _nah(akt.r, akt.w, akt.x); sp.fx.ring(mitte() + blick() * rr(), akt.r * .8, Daten.FARBE[e].lerp(Color.WHITE, .3), .28, 3, Basis(Vector3.UP, yaw + PI / 2))
		"kreis": if tr: _wumm(ziel, akt.r, akt.x)
		"sprung", "kette":
			var a := t - .16
			if au > a and au < t: var k := (au - a) / .16; var z := start.lerp(ziel, k); v = (z - global_position) / dt; v.y = 0; v = v.limit_length(40); fig.position.y = sin(k * PI) * (1.2 + d.h * .3)
			elif au <= a: start = global_position
			if tr:
				_wumm(ziel, akt.r, akt.x)
				if typ == "kette" and rest > 1: rest -= 1; au = .20; start = global_position; ziel = h; sp.fx.warn(ziel, akt.r, akt.d * (t - .2))
		"wirbel":
			if au > t and au < .8:
				takt -= dt; v = (h - global_position).normalized() * d.v * 1.1; v.y = 0; ring_t -= dt
				if ring_t <= 0: ring_t = .22; sp.fx.ring(global_position + Vector3(0, d.h * .4, 0), akt.r, Color(.95, .9, .8), .3, 3, Basis(Vector3.UP, randf() * TAU))
				if takt <= 0 and _dist(global_position, h) < akt.r + .3 and absf(h.y - global_position.y) < 3: takt = .45; sp.hieb_auf_held(an * akt.x, global_position, 1.5, e)
		"schuss":
			if tr:
				for i in rest:
					var p := mitte() + blick() * (rr() + .3) + Vector3(0, d.h * .25, 0); var q := sp.held.mitte() + sp.held.velocity * (.25 if akt.get("schwer", 0.0) > 0 else 0.0); var di := q - p; var vel: Vector3
					if akt.get("schwer", 0.0) > 0: var tz: float = maxf(di.length() / float(akt.v), .35); vel = di / tz + Vector3(0, .5 * float(akt.schwer) * tz, 0)
					else: vel = di.normalized().rotated(Vector3.UP, (i - (rest - 1) / 2.0) * .32) * float(akt.v)
					var g := Geschoss.los(p, vel, {"e": e, "r": akt.r, "x": akt.x, "an": an, "gut": false, "schwer": akt.get("schwer", 0.0), "art": akt.art, "leben": 4.0, "knall": akt.get("knall", 0.0), "wucht": 1.0 + float(akt.r)}); if akt.has("sucht"): g.set_meta("sucht", akt.sucht)
				sp.ton.spiele("wurf", global_position)
		"welle":
			if tr: for i in 3: Geschoss.los(global_position + Vector3(0, .9, 0) + blick() * 1.4, blick().rotated(Vector3.UP, (i - 1) * .3) * float(akt.v), {"e": e, "r": akt.r, "x": akt.x, "an": an, "gut": false, "art": "kugel", "leben": 1.6, "wucht": 2.0})
		"stern":
			if au > t and rest > 0:
				takt -= dt
				if takt <= 0: takt = .06; rest -= 1; var w: float = rest * 2.4 + yaw; Geschoss.los(global_position + Vector3(0, 1.1, 0), Vector3(cos(w), 0, sin(w)) * float(akt.v), {"e": e, "r": akt.r, "x": akt.x, "an": an, "gut": false, "art": "kugel", "leben": 3.0})
		"regen":
			if au > t and rest > 0:
				takt -= dt
				if takt <= 0: takt = .16; rest -= 1; var q := h + (Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * (5.5 if boss else 3.0) if rest % 3 != 0 else sp.held.velocity * Vector3(.5, 0, .5)); _einschlag(q)
		"atem":
			if au > t and au < akt.bis_t:
				_dreh(h - global_position, dt, .9); takt -= dt; ring_t -= dt; var m := fig.welt("head").origin
				if ring_t <= 0: ring_t = .10; sp.fx.funken(m, 4 if e == "glut" else (5 if e == "frost" else 0), Daten.FARBE[e], {"n": 14, "v": 20.0, "g": 1.5, "l": .7, "s": 12.0, "dir": (h + Vector3(0, .8, 0) - m).normalized(), "auf": 0.0, "r": .3, "deck": .35})
				if takt <= 0 and _im(h, akt.r, akt.w): takt = .4; sp.hieb_auf_held(an * akt.x, global_position, .8, e)
		"rudel": if tr: for i in 2 + phase: var w := randf() * TAU; var p := global_position + Vector3(cos(w), 0, sin(w)) * 5; sp.neu("dornwolf", "", lv - 1, Vector3(p.x, sp.welt.h(p.x, p.z), p.z), true)
		"sprungweg": if tr: _wumm(global_position, akt.r, akt.x); var w := randf() * TAU; var p := heim + Vector3(cos(w), 0, sin(w)) * randf_range(5, 11); sp.fx.funken(mitte(), 1, Daten.FARBE[e], {"n": 20, "v": 5.0}); global_position = Vector3(p.x, sp.welt.h(p.x, p.z) + .2, p.z); reset_physics_interpolation(); sp.fx.funken(mitte(), 1, Daten.FARBE[e], {"n": 20, "v": 5.0})
		"sturz":
			if au < .30: ta.flug = lerpf(0, 13, smoothstep(0, .30, au))
			elif au < t - .06: if u0 < .55 and au >= .55: ziel = h; sp.fx.warn(ziel, akt.r, akt.d * (t - .55) / (1.18 if phase else 1.0))
			if au > .30 and au < .72: v = (h - global_position) * 1.6; v.y = 0; v = v.limit_length(16)
			if au >= .72 and au < t: v = (ziel - global_position) / maxf((t - au) * akt.d, .03); v.y = 0; v = v.limit_length(40); ta.flug = lerpf(13, 0, smoothstep(.72, t, au))
			if tr: ta.flug = 0; _wumm(ziel, akt.r, akt.x); sp.fx.elementstoss(ziel, e, akt.r)
	if au >= 1.0:
		zu = "wach"; zt = 0; sp.marken.erase(self); pause = randf_range(.5, 1.3) * (.55 if phase else 1.0); var fo: int = akt.get("folgt", 0); akt = {}; ta.flug = 0
		if fo and randf() < .7: _beginne(fo)
	return v
func _dist(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
func _im(h: Vector3, r: float, w: float) -> bool: var q := h - global_position; var dy := absf(q.y); q.y = 0; return q.length() < r + rr() * .5 and dy < d.h + 1.0 and (q.length() < rr() + .4 or rad_to_deg(q.angle_to(blick())) < w * .5)
func _nah(r: float, w: float, x: float) -> void: sp.ton.spiele("wusch", global_position, .8); if _im(sp.held.boden_p(), r, w): sp.hieb_auf_held(an * x, global_position, 1.0 + rr(), e)
func _wumm(p: Vector3, r: float, x: float) -> void:
	sp.fx.ring(p + Vector3(0, .3, 0), r * 1.15, Daten.FARBE[e].lerp(Color(1, .9, .75), .4), .5); sp.fx.funken(p, 5, Color(.86, .80, .70, .7), {"n": int(8 + r * 3), "v": 3.0 + r, "g": .6 + r * .25, "l": .8, "r": r * .4, "auf": .6}); var k := clampf(1.0 - p.distance_to(sp.held.global_position) / 26.0, 0, 1); sp.beben(k * r * .07); sp.ton.spiele("wumm", p, 1.2 - clampf(r * .06, 0, .5))
	if e != "": sp.fx.elementstoss(p, e, r * .8)
	var h := sp.held.boden_p(); if _dist(p, h) < r + .2 and h.y - p.y < 1.5 + r * .12: sp.hieb_auf_held(an * x, p, 1.4 + r * .3, e)
func _einschlag(q: Vector3) -> void:
	var p := Vector3(q.x, sp.boden(q + Vector3(0, 3, 0)), q.z); var r: float = akt.r; var x: float = akt.x; sp.fx.warn(p, r, 1.05); var el := e; var a := an
	await get_tree().create_timer(1.0, false).timeout
	if not is_instance_valid(sp): return
	if el == "blitz": sp.fx.blitz(p + Vector3(0, 16, 0), p, Daten.FARBE.blitz, .5, .3)
	else: sp.fx.huelle("saeule", p, r * .5, 12, Daten.FARBE[el], .35)
	sp.fx.elementstoss(p, el, r); sp.ton.spiele("wumm", p, 1.3); if _dist(p, sp.held.boden_p()) < r + .2 and absf(sp.held.boden_p().y - p.y) < 2.5: sp.hieb_auf_held(a * x, p, 1.6, el)
## take a hit; returns true when defeated
func steckein(m: float, w: float, von: Vector3) -> bool:
	if lp <= 0: return false
	if zu == "ruhe" or zu == "heim": zu = "ruhe"; wecke()
	lp -= m; var tw := create_tween(); tw.tween_method(func(q: float) -> void: fig.blitz(Color(1, .96, .90) if eis <= 0 else Color(.62, .88, 1), q if eis <= 0 else .85), .9, 0.0, .16); var ri := global_position - von; ri.y = 0; var klein: bool = d.h * skala < 2.0 and not boss
	if lp <= 0: return true
	haltung += w * (11.0 if not boss else 2.6)
	if klein: schub = ri.normalized() * minf(w * 3.2, 11)
	if haltung > (18.0 if klein else 100.0) and zu != "taumel":
		if klein:
			if zu != "angriff" or w > 1.4: zu = "zuck"; zt = 0; akt = {}; sp.marken.erase(self); haltung = 0
		else: zu = "taumel"; zt = 0; akt = {}; haltung = 0; ta.flug = 0; sp.marken.erase(self); sp.fx.zahl(kopf(), "Exhausted", Color(1, .85, .4), 1.2); sp.ton.spiele("bruch", global_position)
	if boss:
		var np := 0 if lp > lpm * .6 else (1 if lp > lpm * .3 or art != "nyxar" else 2)
		if np > phase: phase = np; cd = {}; zu = "angriff"; akt = {a = "ruf", typ = "bruell", d = 1.8, t = .4, r = 0}; au = 0; sp.beben(.6); sp.ton.spiele("bruell", global_position); sp.fx.ring(global_position + Vector3(0, .4, 0), 14, Daten.FARBE[e], .9); sp.fx.funken(mitte(), 1, Daten.FARBE[e], {"n": 50, "v": 14.0, "g": .6, "l": 1.0}); ta.flug = 0
	return false
func stirb() -> void: lp = 0; zu = "tot"; zt = 0; akt = {}; sp.marken.erase(self); collision_layer = 0; eis = 0; ta.flug = 0; fig.blitz(Daten.FARBE[e].lerp(Color(1, .9, .6), .4), 0.0); sp.fx.funken(mitte(), 1, Daten.FARBE[e].lerp(Color(1, .9, .6), .4), {"n": int(16 + rr() * 26), "v": 4.0 + rr() * 3, "g": .35 + rr() * .2, "l": 1.1, "auf": 2.0, "r": rr()})
func friere(s: float) -> void:
	if boss: s *= .35
	if e == "frost" or schild > 0: return
	eis = maxf(eis, s); fig.blitz(Color(.62, .88, 1), .85); akt = {}; if zu == "angriff": zu = "wach"; sp.marken.erase(self)
