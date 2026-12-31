class_name Held extends CharacterBody3D
## The hero being played: walking, climbing, gliding, swimming, attack chains, dodging, switching heroes
static var G := 21.0      # lighter in Selun
var sp: Spiel; var figs := {}; var wer := "kaya"; var fig: Figur; var an: Anim; var dreh: Node3D; var form: CapsuleShape3D
var zu := "boden"; var zt := 0.0; var yaw := 0.0; var ziel_yaw := 0.0; var ausd := 100.0; var ausd_t := 0.0; var luft_t := 0.0; var fall0 := 0.0; var wand := Vector3.ZERO; var druck := 0.0; var sprint := false
var bogen_h := 0.0; var kp := ""; var kp_t := 0.0; var folge := 0; var folge_t := 0.0; var puffer := 0.0; var schlag := {}; var st := 0.0; var trefs := 0; var schau := Vector3.ZERO; var tempo := 1.0; var roll_d := Vector3.ZERO; var schutz := 0.0; var perfekt := 0.0; var cdr := 0.0
var ecd := {}; var qcd := {}; var energie := {}; var frei := false; var sicher := Vector3.ZERO; var spann := 0.0; var zielt := false; var hoehe := 1.62; var schild := 0.0; var schild_t := 0.0; var staerke := 0.0; var staerke_t := 0.0; var tauch := false; var wind := 0.0; var atem := 0.0; var gleiter: MeshInstance3D; var bild := ""; var bild_t := 0.0; var bilder := []; var bild_d := 0.0; var schritt_t := 0.0; var wechsel_t := 0.0; var kampf_t := 0.0; var blinz := 3.0; var steuer := true; var nass := false; var lief := 0.0; var geklettert := 0.0; var geflogen := 0.0; var griff_v := Vector2.ZERO; var griff_ab := .4; var lehn := 0.0; var hang := Vector2.ZERO; var klemmt := 0.0
static func griff(links: bool, hoch := 0.0) -> Transform3D:   # up: bow at a right angle to the raised arm
	var x := Anim.A45L if links else Anim.A45R; var y := Vector3(0, 0, -1).slerp(Vector3(-.69671, .71736, 0), hoch); return Transform3D(Basis(x, y, x.cross(y)), x * .062)
func _init() -> void:
	var c := CollisionShape3D.new(); form = CapsuleShape3D.new(); form.radius = .30; form.height = 1.55; c.shape = form; c.position.y = .775; add_child(c); collision_layer = 2; collision_mask = 1; floor_max_angle = deg_to_rad(47); floor_snap_length = .45; dreh = Node3D.new(); dreh.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(dreh)
func _ready() -> void: sp = Spiel.ich
func hole(n: String) -> Dictionary:
	if figs.has(n): return figs[n]
	var o := {}; o.f = Figur.new(); dreh.add_child(o.f); (o.f as Figur).baue(Daten.figur(n)); o.an = regie(o.f, n); o.f.visible = false; var kl: String = Daten.HELD[n].w; o.kl = kl; var ha := haende(n); o.hand = haken(o.f, ha[0]); o.ruecken = haken(o.f, "chest" if kl != "dolch" else "hips"); (o.an as Anim).greif2 = kl in ["gross", "speer"]; o.vier = o.an is HeldTier
	if ha.size() > 1: o.hand2 = haken(o.f, ha[1])
	o.spuren = []; for i in (6 if o.vier else ha.size()): var s := Spur.new(Daten.FARBE[Daten.HELD[n].e]); add_child(s); o.spuren.append(s); if o.vier: s.alt = .20
	o.spur = o.spuren[0]; o.auf = {}; figs[n] = o; bewaffne(n); return o
## movement, hands and weapon position to suit the figure; also for the Star Call and pictures
static func regie(f: Figur, n: String) -> Anim:
	if f.info.get("tier", "") == "vier": return HeldTier.new(f, Daten.stil(n))
	var a := Anim.new(f); if f.info.has("tier"): a.lang = .72
	return a
static func haken(f: Figur, b: String) -> BoneAttachment3D: var h := BoneAttachment3D.new(); f.skel.add_child(h); h.bone_name = b; return h
static func haende(n: String) -> Array: return {"bogen": ["handL"], "kralle": ["vfR", "vfL"], "dolch": ["handR", "handL"]}.get(Daten.HELD[n].w, ["handR"])
static func sitz(n: String, links: bool) -> Transform3D:
	if Daten.HELD[n].w != "kralle": return griff(links)
	var g: Vector4 = {"fenja": Vector4(.80, .80, -.028, -.018), "borok": Vector4(1.75, 1.6, -.035, -.060), "nival": Vector4(1.12, 1.05, -.026, -.030)}[n]; return Transform3D(Basis(Vector3.RIGHT, -PI / 2) * Basis().scaled(Vector3(g.x, g.y, g.x)), Vector3(0, g.z, g.w))
static func ruest(f: Figur, n: String, wa: String) -> Array:
	var L := haende(n); return L.map(func(b: String) -> MeshInstance3D: var w := Waffe.knoten(wa); haken(f, b).add_child(w); w.transform = sitz(n, b.ends_with("L")); return w)
static func pose(n: String) -> Dictionary: return HeldTier.POSE.get(Daten.stil(n), Anim.HELDENPOSE.get(Daten.HELD[n].w, {}))
static func folgen(kl: String) -> Array: return HeldTier.SCHLAG_T[kl] if HeldTier.SCHLAG_T.has(kl) else Anim.SCHLAG[kl]
func kls() -> String: return Daten.stil(wer)
func vier() -> bool: return an is HeldTier
## change the look: rebuild the figure, weapon and game carry on
func kleide(n: String, k: String) -> void:
	Daten.S.helden[n].skin = k
	if not figs.has(n): return
	var o: Dictionary = figs[n]; o.f.queue_free(); for s: Spur in o.spuren: s.queue_free()
	figs.erase(n)
	if n == wer: fig = null; werde(n, true)
	else: hole(n)
func bewaffne(n: String) -> void:
	if not figs.has(n): return
	var o: Dictionary = figs[n]; if o.has("w"): o.w.queue_free()
	if o.has("w2"): o.w2.queue_free()
	o.w = Waffe.knoten(Daten.S.helden[n].wa); o.hand.add_child(o.w); o.w.transform = sitz(n, o.kl == "bogen"); o.inhand = true
	if o.has("hand2"): o.w2 = Waffe.knoten(Daten.S.helden[n].wa); o.hand2.add_child(o.w2); o.w2.transform = sitz(n, true)
	if o.kl == "bogen" and not o.has("sehne"): var m := MeshInstance3D.new(); m.mesh = ImmediateMesh.new(); m.material_override = Fx.mat("strahl", Color(.9, .97, 1), {"leben": .9}); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.hand.add_child(m); o.sehne = m
func trage(hand: bool) -> void:       # weapon in the hand or on the back
	var o: Dictionary = figs[wer]
	if o.inhand == hand or o.kl == "kralle": return
	o.inhand = hand; o.w.get_parent().remove_child(o.w)
	if o.has("w2"):      # knives on the right and left of the belt
		o.w2.get_parent().remove_child(o.w2); if hand: o.hand2.add_child(o.w2); o.w2.transform = griff(true)
		else: for q: Array in [[o.w, 1.0], [o.w2, -1.0]]: o.ruecken.add_child(q[0]); q[0].transform = Transform3D(Basis(Vector3.RIGHT, -2.45) * Basis(Vector3.UP, 1.57), Vector3(.135 * q[1], .075, .01))
		if not hand: return
	if hand: o.hand.add_child(o.w); o.w.transform = griff(o.kl == "bogen"); sp.fx.funken(o.w.global_position, 1, Daten.FARBE[Daten.HELD[wer].e], {"n": 6, "v": 1.5, "g": .16, "l": .4})
	else: var g: float = fig.info.gross; o.ruecken.add_child(o.w); var kn := -.12 if o.kl == "bogen" else -.40; o.w.transform = Transform3D(Basis(Vector3(0, 0, 1), 2.45 if o.kl != "bogen" else .5), Vector3(0, .02, .15) * g) * Transform3D(Basis(), Vector3(0, kn if o.kl != "speer" else -.1, 0))
func werde(n: String, sofort := false) -> void:
	var alt: String = wer
	if fig: fig.visible = false; for s: Spur in figs[wer].spuren: s.L.clear()
	wer = n; var o := hole(n); fig = o.f; an = o.an; fig.visible = true; hoehe = fig.info.gross; form.radius = .30 if not o.vier else .40; an.q.clear(); schlag = {}; bild = ""; folge = 0
	if zu in ["schlag", "kraft", "rolle", "zuck"]: _zu("boden" if is_on_floor() else "luft")
	if not sofort and alt != n: var f: Color = Daten.FARBE[Daten.HELD[n].e]; sp.fx.ring(global_position + Vector3(0, .15, 0), 1.6, f, .45); sp.fx.funken(mitte(), 1, f, {"n": 18, "v": 4.0, "g": .3, "l": .5}); wechsel_t = .3; sp.ton.spiele("wechsel", global_position)
	gleiter = null; Daten.S.aktiv = maxi(0, Daten.S.team.find(n)); sp.hud.neu_team()
func mitte() -> Vector3: return global_position + Vector3(0, hoehe * .55, 0)
func boden_p() -> Vector3: return global_position
func vorn() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
func w() -> Dictionary: return Daten.werte(wer)
func el() -> String: return Daten.HELD[wer].e
func anteil(n := "") -> float: return Daten.S.lp.get(n if n != "" else wer, 1.0)
func _zu(z: String) -> void:
	if zu == z: return
	if zu == "gleiten" and gleiter: gleiter.queue_free(); gleiter = null; sp.ton.halte("wind", 0.0)
	zu = z; zt = 0
	if z == "gleiten": gleiter = sp.bauten.teil("gleiter", sp.bauten.mat("gleiter_" + wer, {"glanz": Color(Daten.FARBE[el()], 1.0)})); dreh.add_child(gleiter); gleiter.position = Vector3(0, hoehe * 1.12, .10) if not vier() else Vector3(0, fig.J.chest.y + .06, .05); gleiter.scale = Vector3(.2, .2, .2); gleiter.create_tween().tween_property(gleiter, "scale", Vector3.ONE, .22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); sp.ton.spiele("gleiter", global_position)
func wunsch() -> Vector3:
	if not steuer: return Vector3.ZERO
	var i := Input.get_vector("links", "rechts", "vor", "zurueck"); var b := Basis(Vector3.UP, sp.kamyaw); return (b * Vector3(i.x, 0, i.y)).limit_length(1)
func verbrauch(x: float) -> bool:
	if ausd <= 0: return false
	ausd = maxf(0, ausd - x); ausd_t = 1.0; return true
func _physics_process(dt: float) -> void:
	if zu == "tot" or not fig: return
	zt += dt; ausd_t -= dt; schutz -= dt; perfekt -= dt; cdr -= dt; puffer -= dt; kp_t -= dt; folge_t -= dt; schild_t -= dt; staerke_t -= dt; kampf_t -= dt; wechsel_t -= dt
	for k: String in ecd: ecd[k] = maxf(0, ecd[k] - dt)
	for k: String in qcd: qcd[k] = maxf(0, qcd[k] - dt)
	var am := Daten.ausdauer(); if ausd_t <= 0 and zu in ["boden", "schlag", "kraft"]: ausd = minf(am, ausd + 26 * dt)
	if schild_t <= 0: schild = 0
	if sp.halt > 0 and zu != "kraft": velocity = Vector3.ZERO; return
	var w0 := wunsch(); var ws := sp.wasser(global_position); var tief := ws - global_position.y
	if steuer: _eingabe(w0)
	match zu:
		"boden": _boden(dt, w0)
		"luft": _luft(dt, w0)
		"gleiten": _gleiten(dt, w0)
		"klettern": _klettern(dt)
		"schwimmen": _schwimmen(dt, w0, ws)
		"schlag": _schlag(dt, w0)
		"rolle":
			velocity = roll_d * lerpf(13.0, 5.0, smoothstep(.05, .38, zt)) + Vector3(0, velocity.y - G * dt if not is_on_floor() else -2.0, 0); move_and_slide()
			if zt > .36: _zu("boden" if is_on_floor() else "luft"); sprint = Input.is_action_pressed("rennen") or w0.length() > .5
		"kraft": velocity.y -= G * dt if not is_on_floor() and not frei else 0.0; move_and_slide()
		"zuck": velocity.x = move_toward(velocity.x, 0, 18 * dt); velocity.z = move_toward(velocity.z, 0, 18 * dt); velocity.y -= G * dt; move_and_slide(); if zt > .38: _zu("boden" if is_on_floor() else "luft")
	if tief > hoehe * .70 and zu in ["boden", "luft", "gleiten", "rolle", "schlag", "zuck"]: _zu("schwimmen"); schlag = {}; velocity.y *= .3; sp.fx.ring(Vector3(global_position.x, ws + .05, global_position.z), 1.8, Color(.9, .98, 1), .7); sp.fx.funken(Vector3(global_position.x, ws, global_position.z), 0, Color(.9, .97, 1), {"n": 22, "v": 5.0, "g": .16, "s": 40.0}); sp.ton.spiele("platsch", global_position)
	if is_on_floor() and zu == "boden" and tief < .2: sicher = global_position
	_befreie(dt, w0)
	var b := sp.welt.h(global_position.x, global_position.z)
	if global_position.y < b - .7: global_position.y = b + .1; velocity.y = 0
	yaw = lerp_angle(yaw, ziel_yaw, 1.0 - exp(-16 * dt))
func _eingabe(w0: Vector3) -> void:
	if Input.is_action_just_pressed("angriff"): puffer = .28
	if Input.is_action_just_pressed("ausweichen") and zu in ["boden", "schlag", "luft"] and cdr <= 0 and not (zu == "luft" and zt < .1): ausweichen(w0)
	if Input.is_action_just_pressed("fertigkeit"): kp = "e"; kp_t = .6
	if Input.is_action_just_pressed("sternenkraft"): kp = "q"; kp_t = .9
	if kp_t > 0 and (zu in ["boden", "schlag", "luft", "rolle"] or (kp == "q" and zu == "zuck")):
		kp_t = 0
		if kp == "e": Kraft.e(self)
		else: Kraft.q(self)
	for i in 4: if Input.is_action_just_pressed("held%d" % (i + 1)): sp.wechsle(i)
	if Input.is_action_just_pressed("essen"): sp.esse()
	zielt = Input.is_action_pressed("zielen") and Daten.HELD[wer].w == "bogen" and zu in ["boden", "luft"] and is_on_floor()
func ausweichen(w0: Vector3) -> void:
	if not verbrauch(16): sp.hud.wackel(); return
	roll_d = w0.normalized() if w0.length() > .2 else -vorn(); schlag = {}; bild = ""; _zu("rolle"); zt = 0; schutz = .30; perfekt = .24; cdr = .52; if w0.length() > .2: ziel_yaw = atan2(-roll_d.x, -roll_d.z); yaw = ziel_yaw
	sp.ton.spiele("rolle", global_position); sp.fx.funken(global_position + Vector3(0, .2, 0), 5, Color(1, 1, 1, .5), {"n": 7, "v": 2.5, "g": .7, "l": .5, "auf": .5}); sp.fx.funken(mitte(), 6, Daten.FARBE[el()], {"n": 10, "v": 1.0, "g": .3, "l": .3, "auf": 0.0, "r": .5})
func _boden(dt: float, w0: Vector3) -> void:
	var l := w0.length(); if l < .1: sprint = false
	if Input.is_action_pressed("rennen") and l > .3 and steuer and ausd > 0: sprint = true
	elif not Input.is_action_pressed("rennen"): sprint = false
	var v := 0.0; if l > .1: v = lerpf(1.6, 5.6, smoothstep(.2, .85, l))
	if sprint: v = 8.8; if not verbrauch(13 * dt): sprint = false
	if zielt: v *= .4; sprint = false
	var z := w0.normalized() * v; velocity.x = lerpf(velocity.x, z.x, 1 - exp(-14 * dt)); velocity.z = lerpf(velocity.z, z.z, 1 - exp(-14 * dt)); velocity.y = velocity.y - G * dt if not is_on_floor() else -2.5
	if zielt: ziel_yaw = sp.kamyaw; _zielen(dt)
	elif l > .1: ziel_yaw = atan2(-w0.x, -w0.z); spann = 0
	else: spann = 0
	if (puffer > 0 or (steuer and zt > .1 and Input.is_action_pressed("angriff"))) and not zielt: puffer = 0; _beginne(); return
	if Input.is_action_just_pressed("springen") and steuer and is_on_floor(): spring(); return
	move_and_slide(); lief += Vector2(velocity.x, velocity.z).length() * dt; _pruefe_wand(dt, w0)
	if not is_on_floor():
		luft_t += dt; if luft_t > .12: _zu("luft"); fall0 = global_position.y; tauch = false
	else: luft_t = 0
	schritt_t -= dt * Vector2(velocity.x, velocity.z).length()
	if schritt_t <= 0 and l > .1:
		if vier(): schritt_t = (1.15 if not sprint else 1.7) * hoehe; sp.ton.spiele("tapp", global_position, randf_range(.9, 1.2) / hoehe, -10)
		else: schritt_t = 2.0 if not sprint else 2.9; sp.ton.spiele("schritt", global_position, randf_range(.9, 1.15), -14)
		if sprint: sp.fx.funken(global_position, 5, Color(.95, .93, .86, .5), {"n": 3, "v": 1.2, "g": .5, "l": .5, "auf": .6})
func spring() -> void: velocity.y = 7.7; _zu("luft"); fall0 = global_position.y; tauch = false; luft_t = .2; floor_snap_length = 0; move_and_slide(); floor_snap_length = .45; sp.ton.spiele("sprung", global_position)
func _pruefe_wand(dt: float, w0: Vector3) -> void:
	if w0.length() < .3 or not steuer: druck = 0; return
	var d := w0.normalized(); var a := global_position + Vector3(0, .95, 0); var h := sp.strahl(a, a + d * .72); var rv := get_real_velocity()
	klemmt = klemmt + dt if zu == "boden" and Vector2(rv.x, rv.z).length() < 1.0 else 0.0; var gr := .67 if klemmt < .25 else .86      # if you cannot get any further on foot, you also grab sloping rocks
	var n: Vector3 = h.normal if h else Vector3.UP
	if n.y > gr or n.dot(d) > -.4:      # only the body touches gently sloping walls, the ray does not
		for i in get_slide_collision_count(): var k := get_slide_collision(i).get_normal(); if k.y < gr and k.y > -.4 and k.dot(d) < -.3: n = k
	if n.y < gr and n.y > -.4 and n.dot(d) < -.3: druck += dt
	else: druck = 0
	if druck > (.16 if zu == "boden" else .02) and ausd > 5: wand = n; druck = 0; klemmt = 0; _zu("klettern"); velocity = Vector3.ZERO; sprint = false
func _luft(dt: float, w0: Vector3) -> void:
	velocity.y -= G * dt * (1.0 if velocity.y > 0 else 1.12); velocity.y = maxf(velocity.y, -34); var z := w0 * maxf(5.6, Vector2(velocity.x, velocity.z).length()); velocity.x = lerpf(velocity.x, z.x, 1 - exp(-2.6 * dt)); velocity.z = lerpf(velocity.z, z.z, 1 - exp(-2.6 * dt)); if w0.length() > .1: ziel_yaw = atan2(-w0.x, -w0.z)
	fall0 = maxf(fall0, global_position.y); var ab := global_position.y - sp.boden(global_position)
	if tauch: velocity = Vector3(0, -30, 0)
	elif Input.is_action_just_pressed("springen") and steuer and zt > .12 and ab > (1.2 if sp.aufwind(global_position) <= 0 else .35) and ausd > 4: _zu("gleiten"); velocity.y = maxf(velocity.y, -2); return
	elif puffer > 0 and ab > 2.4: puffer = 0; tauch = true; trage(true); sp.ton.spiele("wusch", global_position, .7)
	elif puffer > 0: puffer = 0; if zt > .1: _beginne(); return
	var vy := velocity.y; move_and_slide(); _pruefe_wand(dt, w0)
	if is_on_floor():
		if tauch: tauch = false; var hh := clampf((fall0 - global_position.y) / 12.0, .3, 1.6); sp.fx.elementstoss(global_position, el(), 3.4); sp.beben(.35); sp.ton.spiele("wumm", global_position, 1.1); sp.flaeche(global_position, 3.6, 1.2 + hh * 1.4, "", 2.4); sp.stopp(.05)
		elif vy < -19: sp.hieb_auf_held(w().lp * clampf((-vy - 19) / 22.0, .05, .9), Vector3.INF, 1.0, ""); sp.beben(.3)
		if vy < -8: sp.fx.funken(global_position, 5, Color(.95, .93, .86, .55), {"n": 9, "v": 2.6, "g": .8, "l": .6, "auf": .4}); sp.ton.spiele("landung", global_position)
		if zu == "luft": _zu("boden")
func _gleiten(dt: float, w0: Vector3) -> void:
	var auf := sp.aufwind(global_position); wind = lerpf(wind, auf, 1 - exp(-3 * dt)); if w0.length() > .1: ziel_yaw = lerp_angle(ziel_yaw, atan2(-w0.x, -w0.z), 1 - exp(-3.2 * dt))
	var v := Vector3(-sin(ziel_yaw), 0, -cos(ziel_yaw)) * (8.6 if w0.length() > .1 else 5.0); if auf > 0 and w0.length() <= .1: v = (sp.dinge.aufwind_mitte(global_position) * 1.5).limit_length(16)
	velocity.x = lerpf(velocity.x, v.x, 1 - exp(-1.8 * dt)); velocity.z = lerpf(velocity.z, v.z, 1 - exp(-1.8 * dt)); velocity.y = lerpf(velocity.y, -1.9 if auf <= 0 else auf, 1 - exp(-3.5 * dt)); fall0 = global_position.y; geflogen += v.length() * dt
	if auf <= 0 and not verbrauch(3.6 * dt): _zu("luft"); return
	if Input.is_action_just_pressed("springen") or Input.is_action_just_pressed("loslassen"): if steuer and zt > .15: _zu("luft"); zt = .0; return
	if puffer > 0: puffer = 0; _zu("luft"); tauch = global_position.y - sp.boden(global_position) > 2.4; trage(true); return
	sp.ton.halte("wind", clampf(velocity.length() / 14.0, .2, .8)); move_and_slide(); _pruefe_wand(dt, w0); if is_on_floor(): _zu("boden")
## Emergency exit: whoever walks for three seconds without moving and is walled in on all sides is put back where they came from
var haft_p := Vector3.ZERO; var haft_t := 0.0; var weg_alt := Vector3.ZERO; var weg_neu := Vector3.ZERO
func _befreie(dt: float, w0: Vector3) -> void:
	var p := global_position; var ab := p.distance_to(weg_neu)
	if ab > 12: weg_neu = p; weg_alt = p
	elif ab > 2 and is_on_floor(): weg_alt = weg_neu; weg_neu = p
	if p.distance_to(haft_p) > .6: haft_p = p; haft_t = 0; return
	if w0.length() < .3 or not steuer or not zu in ["boden", "luft", "klettern"]: return
	haft_t += dt; if haft_t < 3: return
	haft_t = 0; var m := mitte(); for i in 8: if sp.strahl(m + Vector3(cos(i * PI / 4), 0, sin(i * PI / 4)) * 3, m).is_empty(): return
	_zu("boden"); sp.setze(weg_alt)
## walkable spot above, within reach: INF if there is none
func _kante() -> Vector3:
	var r := -Vector3(wand.x, 0, wand.z).normalized()
	for d: float in [.45, .7, .95, 1.25, 1.6]:
		var o := global_position + r * d + Vector3(0, hoehe + .55, 0); var b := sp.strahl(o, o - Vector3(0, hoehe + .75, 0))
		if not b or b.normal.y < .74 or b.position.y < global_position.y + .2: continue
		var o2 := o + r * .4; var b2 := sp.strahl(o2, o2 - Vector3(0, hoehe + 1.5, 0)); if not b2 or b2.normal.y < .70 or absf(b2.position.y - b.position.y) > .6: continue
		var p: Vector3 = b.position + r * .12; p.y = maxf(p.y, sp.welt.h(p.x, p.z) if p.y < 380 else p.y); if sp.strahl(p + Vector3(0, .3, 0), p + Vector3(0, hoehe, 0)): continue
		if [.3, .6, .9].any(func(k: float) -> bool: var z := p + Vector3(0, hoehe * k, 0); return not sp.strahl(Vector3(global_position.x, z.y, global_position.z), z).is_empty()): continue      # there is another wall in between, such as the shaft on a pedestal
		return p
	return Vector3.INF
func _hochzieh(t1: Vector3) -> void:
	var t0 := global_position; _zu("kraft"); frei = true; velocity = Vector3.ZERO; bild = "zieh"; schlag = {}; var hh := clampf((t1.y - t0.y) / hoehe, .15, 1.0); var tw := create_tween(); tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(self, "global_position", Vector3(t0.x, t1.y + .04, t0.z).lerp(t1, .12), .12 + .26 * hh).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT); tw.tween_property(self, "global_position", t1 + Vector3(0, .04, 0), .16).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func() -> void: frei = false; bild = ""; if zu == "kraft": _zu("boden"); velocity = Vector3(0, -1, 0))
func _klettern(dt: float) -> void:
	var i := Input.get_vector("links", "rechts", "vor", "zurueck") if steuer else Vector2.ZERO; var n := wand; var a := mitte(); var h := sp.strahl(a, a - n * 1.5); var fuss := sp.strahl(global_position + Vector3(0, .15, 0), global_position + Vector3(0, .15, 0) - n * 1.5)
	if i.y < -.1 and bild_t <= .1: var k := _kante(); if k != Vector3.INF: bild_t = 0; _hochzieh(k); return
	if not h and not fuss: velocity = -n * 2.5 + Vector3(0, 3.0, 0); _zu("luft"); fall0 = global_position.y; return
	n = h.normal if h else fuss.normal
	if n.y > .84: _zu("boden"); velocity = Vector3.ZERO; return      # only let go when you can really stand here
	wand = wand.slerp(n, 1 - exp(-12 * dt)).normalized() if wand.dot(n) > -.9 else n; if Vector2(wand.x, wand.z).length() < .05: wand = n
	var hoch := (Vector3.UP - wand * wand.y).normalized(); var re := hoch.cross(wand).normalized(); var v := re * i.x + hoch * -i.y; var t := 2.9
	if bild_t > 0: bild_t -= dt; v = schau; t = 8.5
	elif Input.is_action_just_pressed("springen") and steuer and zt > .1:
		if i.y > .3: velocity = wand * 6 + Vector3(0, 4, 0); ziel_yaw += PI; _zu("luft"); fall0 = global_position.y; return
		if verbrauch(18): schau = v if v.length() > .2 else hoch; bild_t = .34; sp.ton.spiele("sprung", global_position)
	if not verbrauch((6.0 if v.length() > .1 else 1.0) * dt) or Input.is_action_just_pressed("loslassen"): _zu("luft"); fall0 = global_position.y; velocity = wand * 1.5; return
	griff_v = Vector2(v.dot(re), v.dot(hoch)) * t; var y0 := global_position; velocity = v.limit_length(1) * t; griff_ab = h.position.distance_to(a) if h else .6; velocity -= wand * clampf((griff_ab - .34 - .475 * maxf(wand.y, 0)) * 9.0, -3, 4); ziel_yaw = atan2(wand.x, wand.z); move_and_slide(); geklettert += y0.distance_to(global_position)
	if is_on_floor() and i.y > .3: _zu("boden")
	if puffer > 0: puffer = 0
func _schwimmen(dt: float, w0: Vector3, ws: float) -> void:
	var tief := ws - global_position.y; var r := Input.is_action_pressed("rennen") and w0.length() > .2; var v := w0 * (6.0 if r else 3.4); velocity.x = lerpf(velocity.x, v.x, 1 - exp(-4 * dt)); velocity.z = lerpf(velocity.z, v.z, 1 - exp(-4 * dt)); velocity.y = clampf((tief - hoehe * .72) * 7.0, -4, 4)
	if w0.length() > .1: ziel_yaw = atan2(-w0.x, -w0.z)
	schritt_t -= dt * (1 + w0.length() * 2); if schritt_t <= 0: schritt_t = 1.1; sp.fx.ring(Vector3(global_position.x, ws + .04, global_position.z), 1.3, Color(.92, .98, 1, .7), .9)
	if not verbrauch((11.0 if r else (3.2 if w0.length() > .1 else .8)) * dt): sp.ertrunken(); return
	move_and_slide(); if tief < hoehe * .55 or ws < -1e6: _zu("boden" if is_on_floor() else "luft"); fall0 = global_position.y
	elif Input.is_action_just_pressed("springen") and steuer: velocity.y = 6.5; global_position.y += .5; _zu("luft"); fall0 = global_position.y
# ---------------------------------------------------------------- Combat
func _naechster(r: float, blickw := 200.0) -> Feind:
	var best: Feind = null; var bw := 1e9; var d := wunsch(); if d.length() < .2: d = vorn()
	if Daten.HELD[wer].w == "bogen": d = Basis(Vector3.UP, sp.kamyaw) * Vector3(0, 0, -1)
	for f: Feind in sp.feinde:
		if f.lp <= 0: continue
		var q := f.global_position - global_position; var dy := absf(q.y); q.y = 0; var l := maxf(q.length() - f.rr(), 0); if l > r or dy > r * .7 + f.d.h: continue
		var a := rad_to_deg(q.angle_to(d)) if q.length() > .1 else 0.0; if a > blickw * .5: continue
		var g := l + a * r * .006; if sp.fokus == f: g -= 100
		if g < bw: bw = g; best = f
	return best
func _beginne() -> void:
	var kl := kls(); var L: Array = folgen(kl); if folge_t <= 0 or folge >= L.size(): folge = 0
	schlag = L[folge]; st = 0; trefs = 0; zu = "schlag"; zt = 0; kampf_t = 5; tempo = w().tempo; trage(true); puffer = 0; schau = Vector3.ZERO; var f := _naechster(6.0 if kl != "bogen" else 30.0, 300 if kl != "bogen" else 110); var w0 := wunsch(); var g := float(schlag.v)
	if f:
		var q := f.global_position - global_position; q.y = 0; ziel_yaw = atan2(-q.x, -q.z); var l := q.length() - f.rr() - (1.1 if not vier() else 1.45 * hoehe); if kl != "bogen": g = clampf(l, -.2, minf(g + 2.2, 3.8)) if l > 0 else 0.0
	elif w0.length() > .2: ziel_yaw = atan2(-w0.x, -w0.z)
	elif kl == "bogen": ziel_yaw = sp.kamyaw
	yaw = lerp_angle(yaw, ziel_yaw, .7); schau = Vector3(-sin(ziel_yaw), 0, -cos(ziel_yaw)) * g; set_meta("ziel", f)
func _schlag(dt: float, w0: Vector3) -> void:
	if schlag.is_empty(): _zu("boden"); return
	st += dt * tempo; var T: Array = schlag.t; var t0: float = T[0]; var kl := kls(); var v := schau / maxf(t0, .05) * tempo * (1.0 if st < t0 else 0.0); velocity.x = v.x; velocity.z = v.z
	if schlag.has("hoch") and is_on_floor() and st < t0 * .3 and kl != "bogen": velocity.y = 4.6 * minf(1.0, .35 / t0 * 1.0) + 1.0; floor_snap_length = 0
	elif is_on_floor(): velocity.y = -2.0; floor_snap_length = .45
	else: velocity.y -= G * dt * 1.4
	move_and_slide()
	while trefs < T.size() and st >= T[trefs]: trefs += 1; _treffer(kl)
	var ende: float = T[-1] + (.14 if not kl in ["gross", "pranke"] else .22)
	if st > ende and (puffer > 0 or (Input.is_action_pressed("angriff") and steuer)) and folge < folgen(kl).size() - 1: folge += 1; folge_t = 1; _beginne(); return
	if st > ende and w0.length() > .3 and st > schlag.d * .72: _ende(); return
	if st >= schlag.d: _ende(); if puffer > 0 or (Input.is_action_pressed("angriff") and steuer): _beginne()
func _ende() -> void:
	folge += 1; folge_t = .55; if folge >= folgen(kls()).size(): folge = 0
	schlag = {}; _zu("boden" if is_on_floor() else "luft"); fall0 = global_position.y; floor_snap_length = .45
func _treffer(kl: String) -> void:
	var x: float = schlag.x * staerkef(); var f := el(); var letzt: bool = folge == folgen(kl).size() - 1; var schwer := kl in ["gross", "pranke"]; var maul: bool = schlag.get("p", "") == "M"
	if kl == "bogen":
		var z: Variant = get_meta("ziel"); var p := fig.welt("handL").origin; var d := Vector3(-sin(ziel_yaw), .03, -cos(ziel_yaw)); if is_instance_valid(z) and z.lp > 0: d = (z.mitte() - p).normalized()
		for i in (3 if letzt else 1): Geschoss.los(p, d.rotated(Vector3.UP, (i - (1 if letzt else 0)) * .10) * 42, {"e": f if letzt else "", "x": x * (.6 if letzt else 1.0), "an": w().an, "r": .32, "ziel": z if is_instance_valid(z) else null, "farbe": Daten.FARBE[f]})
		sp.ton.spiele("bogen", global_position, randf_range(.95, 1.1)); sp.fx.funken(p, 0, Daten.FARBE[f], {"n": 5, "v": 2.0, "g": .15, "l": .25}); return
	sp.ton.spiele("biss" if maul else {"gross": "wuschschwer", "pranke": "wuschschwer", "speer": "wuschspeer", "dolch": "wuschspeer"}.get(kl, "wusch"), global_position, randf_range(.92, 1.1) + folge * .04); var r: float = schlag.r; var n := 0
	for g: Feind in sp.feinde.duplicate():
		if g.lp <= 0: continue
		var q := g.global_position - global_position; var dy := q.y; q.y = 0; if q.length() > r + g.rr() or dy > 2.6 or dy < -g.d.h * g.skala - .6: continue
		if schlag.w < 360 and q.length() > g.rr() + .5 and rad_to_deg(q.angle_to(Vector3(-sin(ziel_yaw), 0, -cos(ziel_yaw)))) > schlag.w * .5 + 12: continue
		n += 1; var p := g.mitte().lerp(mitte(), .35); p.y = clampf(mitte().y, g.global_position.y + .3, g.kopf().y); sp.schaden(g, w().an * x, f if letzt else "", {"gross": 2.2, "pranke": 2.4, "speer": .9, "dolch": .7}.get(kl, 1.0) * w().wucht * (1.6 if letzt else 1.0), p); _funke(p, letzt); if vier(): _riss(p, schlag.get("p", ""), letzt)
	n += sp.dinge.hieb(global_position, r, Vector3(-sin(ziel_yaw), 0, -cos(ziel_yaw)), f)
	if maul: var m := fig.welt("jaw").origin + vorn() * .22 * hoehe; sp.fx.biss(m, Daten.FARBE[f], .34 * hoehe, dreh.global_basis)
	if n: sp.stopp((.045 if not schwer else .075) * (1.5 if letzt else 1.0)); sp.beben((.10 if not schwer else .22) * (1.7 if letzt else 1.0))
	if schlag.has("beben"): sp.fx.ring(global_position + vorn() * 1.8 + Vector3(0, .25, 0), 2.8, Daten.FARBE[f], .4); sp.fx.funken(global_position + vorn() * 1.8, 5, Color(.86, .8, .7, .6), {"n": 12, "v": 4.0, "g": .8, "l": .6}); sp.beben(.25); sp.ton.spiele("wumm", global_position, 1.25)
func _funke(p: Vector3, letzt: bool) -> void:
	var f: Color = Daten.FARBE[el()]; sp.fx.funken(p, 6, f, {"n": 9, "v": 9.0, "g": .30, "l": .22, "auf": 0.0}); sp.fx.funken(p, 1, Color.WHITE, {"n": 1, "v": 0.0, "g": .9 if not letzt else 1.6, "l": .14, "auf": 0.0}); sp.fx.funken(p, 0, f, {"n": 8, "v": 5.0, "g": .13, "l": .45})
## claw marks on the enemy that was hit
func _riss(p: Vector3, was: String, letzt: bool) -> void:
	if was in ["M", "S"]: return
	sp.ton.spiele("kratz", p, randf_range(.9, 1.15) / hoehe, -2); var g := (.62 if letzt else .46) * hoehe; if was in ["R", "B"]: sp.fx.kratz(p, Daten.FARBE[el()], g, .75)
	if was in ["L", "B"]: sp.fx.kratz(p, Daten.FARBE[el()], g, -.75)
## three thin ribbons behind every striking paw, one per tail for the tail whirl
func pfotenspur(was: String) -> void:
	var o: Dictionary = figs[wer]
	if was == "S":
		for i in 3: var c: String = "schw%s" % "ABC"[i]; if fig.id.has(c + "5"): var a := fig.welt(c + "3").origin; var b := fig.welt(c + "5").origin; o.spuren[i].punkt(a.lerp(b, .55), b + (b - a) * .35)
		return
	for j in 2:
		if was != "B" and was != ["R", "L"][j]: continue
		var w: MeshInstance3D = [o.w, o.w2][j]; var s := w.global_transform * Vector3(0, .16, .02); var alt: Array = o.auf.get(j, [s, Vector3.ZERO, 0]); var v: Vector3 = s - alt[0]; var u: Vector3 = alt[1]
		if v.length() > .01:
			var n := v.cross(-dreh.global_basis.z).normalized(); if n.length() < .5: n = Vector3.UP
			if u != Vector3.ZERO: n = u.slerp(n if n.dot(u) >= 0 else -n, .5).normalized() if absf(n.dot(u)) < .999 else u
			u = n
		o.auf[j] = [s, u, Engine.get_frames_drawn()]; if u == Vector3.ZERO or Engine.get_frames_drawn() - int(alt[2]) > 3: o.auf[j][1] = Vector3.ZERO if Engine.get_frames_drawn() - int(alt[2]) > 3 else u; continue
		for i in 3: var m := s + u * (i - 1) * .13 * hoehe; o.spuren[j * 3 + i].punkt(m - u * .026 * hoehe, m + u * .026 * hoehe)
func _zielen(dt: float) -> void:
	trage(true); kampf_t = 3; spann = minf(1.0, spann + dt * 1.25 * w().tempo)
	if puffer > 0 or Input.is_action_just_pressed("angriff"):
		puffer = 0; var p := fig.welt("handL").origin; var a := sp.kam.global_position; var b := a - sp.kam.global_basis.z * 70; var h := sp.strahl(a + (b - a).normalized() * 3.5, b); var z: Vector3 = h.position if h else b
		for f: Feind in sp.feinde: var c := Geometry3D.get_closest_point_to_segment(f.mitte(), a, z); if f.lp > 0 and c.distance_to(f.mitte()) < f.rr() + .5: z = f.mitte()
		var voll := spann > .95; Geschoss.los(p, (z - p).normalized() * (62 if voll else 40), {"e": el() if voll else "", "x": (2.4 if voll else .8) * staerkef(), "an": w().an, "r": .3, "knall": 2.2 if voll else 0.0, "wucht": 2.0 if voll else .8, "farbe": Daten.FARBE[el()]}); spann = 0; sp.ton.spiele("bogen", global_position, .85 if voll else 1.1); sp.beben(.12)
func staerkef() -> float: return 1.0 + (staerke if staerke_t > 0 else 0.0)
## poses for skills: name, duration, key poses
func spiele(n: String, d: float, b: Array) -> void: bild = n; bild_t = 0; bild_d = d; bilder = b; _zu("kraft"); zt = 0; velocity = Vector3.ZERO; schlag = {}; kampf_t = 5; trage(true)
func fertig() -> void: bild = ""; frei = false; if zu == "kraft": _zu("boden" if is_on_floor() else "luft"); fall0 = global_position.y; velocity.y = minf(velocity.y, 0.0)
var brise := 0.0
func _process(dt: float) -> void:
	if not fig: return
	brise += dt; var bs := .9 + .8 * sin(brise * .7) * sin(brise * .31) + .35 * sin(brise * 2.3) + clampf((global_position.y - 60.0) * .03, 0, 2.5)      # a gentle wind, stronger up on the mountains
	fig.wind(Vector3(.82, 0, .57) * bs * (0.0 if zu == "schwimmen" else 1.0) - velocity * Vector3(1, .55, 1))
	var l := Vector2(velocity.x, velocity.z).length(); var z := {}; var tp := 14.0; var kl := kls(); var d2 := dt if sp.halt <= 0 or zu == "kraft" else 0.0; dreh.rotation.y = yaw; var neig := 0.0
	if vier(): (an as HeldTier).lehn = lerpf((an as HeldTier).lehn, clampf(angle_difference(yaw, ziel_yaw) * 1.4, -.32, .32) * clampf(l / 7.0, 0, 1), 1 - exp(-8 * dt))
	match zu:
		"boden":
			if zielt: z = an.bogen(spann); tp = 18
			elif l > .5:
				var bn := get_floor_normal() if is_on_floor() else Vector3.UP; var vr := Vector3(-sin(yaw), 0, -cos(yaw)); var se := Vector3(cos(yaw), 0, -sin(yaw)); hang = hang.lerp(Vector2(-bn.dot(vr), -bn.dot(se)) / maxf(bn.y, .5), 1 - exp(-10 * dt)); z = an.ziel("rennen" if l > 7 else ("laufen" if l > 3 else "gehen"), d2, l, {"hang": hang})
				if not vier(): lehn = lerpf(lehn, clampf(angle_difference(yaw, ziel_yaw) * 1.1, -.24, .24) * clampf(l / 7.0, 0, 1), 1 - exp(-9 * dt)); neig = lehn * 2.0
			else: z = an.ziel("kampf" if kampf_t > 1.2 else "stehen", d2, 0)
			if kampf_t < 0 and not zielt and wechsel_t <= 0: trage(false)
		"luft": z = an.ziel("luft" if velocity.y > -2 else "fallen", d2, l); if tauch: z = an.folge(folgen(kl if kl != "bogen" else "schwert")[-1].f, .30 if kl != "pranke" else .42); tp = 20
		"gleiten": neig = angle_difference(yaw, ziel_yaw); z = an.ziel("gleiten", d2, l, {"neig": neig}); trage(false)
		"klettern": z = an.ziel("klettern", d2, velocity.length(), {"kv": griff_v, "ab": .36}); trage(false)
		"schwimmen": z = an.ziel("schwimmen", d2, l); an.hoch += .52 if not vier() and Daten.ist_tier(wer) else 0.0; trage(false)      # short legs: Kiro would otherwise be completely under water
		"schlag":
			if kl == "bogen": var T: Array = schlag.get("t", [.2]); z = an.bogen(clampf(st / float(T[0]), 0, 1) if st < T[0] else 0.0); tp = 26
			elif not schlag.is_empty(): z = an.folge(schlag.f, st); tp = 0.0 if st > .07 or not Daten.ist_tier(wer) else 42.0
			else: z = an.ziel("kampf", d2, 0)
		"rolle": z = an.lage("rolle", zt); tp = 24
		"kraft":
			if bild == "zieh": z = an.lage("zieh", zt); tp = 16
			elif bilder.size(): bild_t += dt; z = an.folge(bilder, bild_t); tp = 22
			else: z = an.ziel("kampf", d2, 0)
		"zuck": z = an.lage("zuck", zt); tp = 20
		"tot": z = an.lage("tot", zt); tp = 7
		"sitzen": z = an.ziel("sitzen", d2, 0)
	if d2 > 0: an.setze(z, d2, tp)
	if zu != "klettern": fig.rotation.x = lerpf(fig.rotation.x, 0, .3); fig.rotation.z = lerpf(fig.rotation.z, neig * .5, .2); fig.position = fig.position.lerp(Vector3.ZERO, .4)
	else:      # the body lies against the wall: tilt around the middle and move closer
		var u := 1 - exp(-14 * dt); fig.rotation.x = lerpf(fig.rotation.x, -asin(clampf(wand.y, -.6, .85)), u); var c := Vector3(0, hoehe * .55, 0); var zw := -Vector3(0, sin(-fig.rotation.x), cos(fig.rotation.x)); fig.position = fig.position.lerp(c - fig.basis.get_rotation_quaternion() * c + zw * clampf(griff_ab - .36, -.1, .6), u)
	var o: Dictionary = figs[wer]; var spur: Spur = o.spur; var wa: MeshInstance3D = o.w
	if zu == "schlag" and kl != "bogen" and not schlag.is_empty() and sp.halt <= 0:
		var T: Array = schlag.t; var zieht: bool = st > T[0] * .60 and st < T[-1] + .10
		if vier():
			if zieht and schlag.get("p", "") != "M": pfotenspur(schlag.p)
		elif zieht:
			for j in (2 if o.has("w2") else 1): var tr: Transform3D = [wa, o.get("w2")][j].global_transform; var hh: float = wa.mesh.get_aabb().end.y; o.spuren[j].punkt(tr * Vector3(0, hh * (.25 if kl != "speer" else .55), 0), tr * Vector3(0, hh, 0))
	elif zu == "luft" and tauch and vier(): pfotenspur("B")
	elif zu == "luft" and tauch: var tr := wa.global_transform; spur.punkt(tr * Vector3(0, .3, 0), tr * Vector3(0, wa.mesh.get_aabb().end.y, 0))
	if o.has("sehne"):
		bogen_h = move_toward(bogen_h, 1.0 if zielt or zu == "schlag" else 0.0, get_process_delta_time() * 7); if o.inhand: o.w.transform = griff(true, smoothstep(0, 1, bogen_h))
		_sehne(o)
	blinz -= dt; if blinz < 0: blinz = randf_range(2.2, 5.0)
	fig.setze("lid", 2.0 if blinz < .11 else (1.0 if blinz < .15 else 0.0)); var ka := kampf_t > 1.5; fig.setze("braue", 1.0 if ka and bild != "q" else 0.0); fig.setze("mund", 1.0 if bild == "q" else (3.0 if zu == "schlag" and st > schlag.t[0] * .7 and st < schlag.t[-1] + .12 else (4.0 if zu == "zuck" else 0.0))); fig.blitz(Daten.FARBE[el()] if schutz <= 0 else Color.WHITE, maxf(clampf(wechsel_t * 2.2, 0, .7), .35 if zu == "rolle" and zt < .2 else 0.0) if zu != "zuck" else .5 * (1 - zt / .38))
	RenderingServer.global_shader_parameter_set("held_pos", global_position)
func _sehne(o: Dictionary) -> void:
	var im: ImmediateMesh = o.sehne.mesh; im.clear_surfaces(); if not o.inhand: return
	var bb: AABB = o.w.mesh.get_aabb(); var g: Transform3D = o.w.transform; var a := g * Vector3(0, bb.end.y * .97, bb.end.z * .0); var b := g * Vector3(0, bb.position.y * .97, 0); var m := (a + b) * .5; var zg := (spann if zielt else (clampf(st / float(schlag.t[0]), 0, 1) if zu == "schlag" and not schlag.is_empty() and st < schlag.t[0] else 0.0)); if zg > .05: m = (o.hand as Node3D).global_transform.affine_inverse() * fig.welt("handR").origin
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for p: Array in [[a, m], [m, b]]:
		for ax: Vector3 in [Vector3(.006, 0, 0), Vector3(0, 0, .006)]:
			for q: Array in [[0, -1], [1, -1], [1, 1], [0, -1], [1, 1], [0, 1]]: im.surface_set_uv(Vector2(q[1] * .5 + .5, .5)); im.surface_add_vertex((p[q[0]] as Vector3) + ax * q[1])
	im.surface_end()
