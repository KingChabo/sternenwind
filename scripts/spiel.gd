class_name Spiel extends Node3D
## Main game: setup, camera, damage and reactions, enemy camps, progress
static var ich: Spiel
var welt: Welt; var himmel: Himmel; var bauten: Bauten; var fx: Fx; var hud: Hud; var ton: Ton; var held: Held; var dinge: Dinge; var kam: Camera3D
var feinde: Array[Feind] = []; var marken := []; var halt := 0.0; var friede := false; var fokus: Feind; var boss: Feind; var laeuft := false; var fertig := false
var kamyaw := 0.0; var kamnick := -.18; var weit := 4.6; var _weit := 4.6; var _bz := 0.0; var _kp := Vector3.ZERO; var fov := 52.0; var kamart := "spiel"; var kamfest := Transform3D(); var _qt := 0.0; var _qyaw := 0.0
var lager := {}; var streu := []; var _pt := 0.0; var _sp := 0.0; var kampf := 0.0; var region := -1; var brand_l := []; var tempo_std := 1.0 / 48.0; var _slow := 0.0; var maus := .0024; var _zr := 0.0; var stumm := false; var npc := []; var fokus_t := 0.0; var _nl: Array[OmniLight3D] = []
func _init() -> void: ich = self
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE; if Daten.S.is_empty(): Daten.neu()
	hud = Hud.new(); hud.process_mode = Node.PROCESS_MODE_ALWAYS; add_child(hud); ton = Ton.new(); ton.process_mode = Node.PROCESS_MODE_ALWAYS; add_child(ton); hud.lade_an(); await get_tree().process_frame; await get_tree().process_frame
	himmel = Himmel.new(); himmel.art = Daten.S.welt; add_child(himmel); welt = Welt.new(); welt.dichte = Hud.E.gras; add_child(welt); welt.baue(Daten.S.welt); Held.G = 21.0 if welt.art != "selun" else 11.5; hud.welt_an(); hud.lade_schritt(.4); await get_tree().process_frame
	bauten = Bauten.new(); add_child(bauten); bauten.baue(welt); hud.lade_schritt(.6); await get_tree().process_frame; fx = Fx.new(); add_child(fx); kam = Camera3D.new(); kam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; kam.near = .08; kam.far = 5200; kam.fov = fov; add_child(kam); kam.make_current()
	held = Held.new(); add_child(held); dinge = Dinge.new(); add_child(dinge); dinge.baue(); hud.lade_schritt(.8); await get_tree().process_frame; _streu()
	for i in 4: var l := OmniLight3D.new(); l.light_color = Color(1, .72, .38); l.omni_range = 9; l.light_energy = 0; l.shadow_enabled = false; l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(l); _nl.append(l)
	fertig = true; var a := OS.get_cmdline_user_args()
	if a.size() and a[0] == "bot" and not get_tree().root.has_node("Bot"): var b: Node = load("res://tests/bot.gd").new(); b.set("was", a.slice(1)); b.name = "Bot"; b.process_mode = Node.PROCESS_MODE_ALWAYS; get_tree().root.add_child.call_deferred(b)
	elif Daten.sofort: Daten.sofort = false; beginne()
	else: hud.titel()
func neu_laden() -> void: laeuft = false; Daten.sofort = true; get_tree().paused = false; Engine.time_scale = 1.0; get_tree().reload_current_scene()
## take over the saved game and place the heroes
func beginne(p := Vector3.INF) -> void:
	if Daten.S.welt != welt.art: neu_laden(); return
	siegel()
	for f in feinde: f.queue_free()
	feinde.clear(); lager.clear(); boss = null; hud.boss = null; himmel.stelle(Daten.S.stunde); 
	if p == Vector3.INF and Daten.S.pos.is_empty(): var k: String = Daten.S.get("ankunft", "tor_haupt"); p = vor_tor(k) if welt.info.orte.has(k) else Vector3(54, 0, 322)
	elif p == Vector3.INF: p = Vector3(Daten.S.pos[0], Daten.S.pos[1], Daten.S.pos[2]); if p.y < 380 and welt.sperre(p.x, p.z) > .4: p = wachort(p)
	setze(p); held.ausd = Daten.ausdauer(); for n: String in Daten.S.team: if n != "": held.hole(n)
	held.werde(Daten.S.team[int(Daten.S.aktiv)], true); held._zu("boden"); laeuft = true; kamart = "spiel"; dinge.stand(); hud.spiel(); ton.musik("welt")
	if not Daten.S.intro: Daten.S.intro = true; hud.intro()
## spot in front of a world gate, facing away from it
func vor_tor(k: String) -> Vector3: var o: Dictionary = welt.info.orte[k]; var d := bauten._ein(Vector2(o.x, o.z), 13); held.yaw = atan2(-d.x, -d.y); held.ziel_yaw = held.yaw; kamyaw = held.yaw; return welt.auf(o.x + d.x * 7.5, o.z + d.y * 7.5)
func siegel(weich := false) -> void:
	var L := PackedInt32Array(); if welt.art == "haupt": for g: int in Daten.SIEGEL: if not Daten.offen(g): L.append(g)
	if L == welt.zu and welt.sperrbild: return
	welt.versiegele(L, weich); hud.welt_an()
var _frei := Vector3.ZERO; var _anprall := 0.0
## slide along the wall of light instead of passing through
func _siegelwand(dt: float) -> void:
	_anprall -= dt; if welt.zu.is_empty() or held.global_position.y > 380: return
	var p := held.global_position; var s := welt.sperre(p.x, p.z); if s < .45: _frei = p
	if s < .488: return
	var g := Vector2(welt.sperre(p.x + 3, p.z) - welt.sperre(p.x - 3, p.z), welt.sperre(p.x, p.z + 3) - welt.sperre(p.x, p.z - 3)) / 6.0
	if s > .85 or g.length() < .0008: setze(_frei if _frei != Vector3.ZERO else wachort(p)); return
	var n := g.normalized(); var w := minf((s - .488) / g.length(), 6.0); held.global_position -= Vector3(n.x, 0, n.y) * w; var v := held.velocity.x * n.x + held.velocity.z * n.y; if v > 0: held.velocity -= Vector3(n.x, 0, n.y) * v
	if _anprall <= 0:
		_anprall = .8; var m := 0.0; var ge := 1; for q in welt.zu: var x := welt._reg[(int((p.z + n.y * 6 + Welt.HA) / 4) * (Welt.N / 4) + int((p.x + n.x * 6 + Welt.HA) / 4)) * 4 + q - 1]; if x > m: m = x; ge = q
		fx.ring(held.mitte() + Vector3(n.x, 0, n.y) * .9, 1.7, Welt.SFARBE[ge], .7, 2, Basis(Vector3.UP, atan2(n.x, n.y)) * Basis(Vector3.RIGHT, PI / 2)); ton.spiele("klang%d" % (ge % 5), p, .7); hud.hinweis("Sealed: %s. First, %s must fall." % [Daten.REGION[ge], Daten.DER[Daten.SIEGEL[ge]]])
func reise(w: String) -> void:
	if not laeuft or hud.offen(): return
	held.steuer = false; held.velocity = Vector3.ZERO; ton.spiele("ruf_auf"); fx.huelle("saeule", held.global_position, 1.2, 14, Daten.WELTEN[w].farbe, 1.6); hud.reise_an(w); await get_tree().create_timer(1.15).timeout
	Daten.reise(w); Daten.speichern(); neu_laden()
func setze(p: Vector3) -> void:
	welt.fest(p); var y := maxf(p.y, welt.h(p.x, p.z)) if p.y < 300 else p.y; held.global_position = Vector3(p.x, y + .1, p.z); held.velocity = Vector3.ZERO; held.reset_physics_interpolation(); held.sicher = held.global_position; _kp = held.global_position; welt.folge(held.global_position, true)
# ---------------------------------------------------------------- Helpers
func strahl(a: Vector3, b: Vector3) -> Dictionary: var q := PhysicsRayQueryParameters3D.create(a, b, 1); return get_world_3d().direct_space_state.intersect_ray(q)
func boden(p: Vector3) -> float: var h := strahl(p + Vector3(0, .6, 0), p - Vector3(0, 60, 0)); return h.position.y if h else welt.h(p.x, p.z)
func wasser(p: Vector3) -> float: return welt.wasser(p.x, p.z) if p.y < 380 else -INF
func aufwind(p: Vector3) -> float: return dinge.aufwind(p)
func beben(x: float) -> void: _bz = minf(1.6, _bz + x) * Hud.E.beben
func stopp(s: float) -> void:
	if _slow > 0: return
	Engine.time_scale = .06; await get_tree().create_timer(s, true, false, true).timeout; if _slow <= 0: Engine.time_scale = 1.0
func zeitlupe(s: float) -> void: _slow = s; Engine.time_scale = .28; await get_tree().create_timer(s, true, false, true).timeout; _slow = 0; Engine.time_scale = 1.0
func frei_marke(f: Feind) -> bool:
	marken = marken.filter(func(m: Variant) -> bool: return is_instance_valid(m) and m.zu == "angriff")
	if marken.size() >= 2: return false
	marken.append(f); return true
# ---------------------------------------------------------------- Damage
func flaeche(p: Vector3, r: float, x: float, e: String, wucht: float, ohne := [], an := -1.0, hoch := 0.0) -> int:
	var n := 0; if an < 0: an = held.w().an
	for f: Feind in feinde.duplicate():
		if f.lp <= 0 or f in ohne: continue
		var q := f.global_position - p; if absf(q.y) > r + f.d.h * f.skala: continue
		q.y = 0; if q.length() < r + f.rr(): n += 1; schaden(f, an * x, e, wucht, f.mitte()); if hoch > 0 and is_instance_valid(f) and not f.boss and f.rr() < .8: f.velocity.y = hoch; f.luft = .5
	if n and wucht > 1.5: beben(.08 * wucht)
	dinge.element(p, r, e); return n
func linie(a: Vector3, b: Vector3, br: float, x: float, e: String, wucht: float, an: float) -> void: for f: Feind in feinde.duplicate(): if f.lp > 0 and Geometry3D.get_closest_point_to_segment(f.mitte(), a, b).distance_to(f.mitte()) < br + f.rr() + f.d.h * .3: schaden(f, an * x, e, wucht, f.mitte())
func zieh(p: Vector3, r: float, k: float) -> void: for f: Feind in feinde: var q := p - f.global_position; q.y = 0; if f.lp > 0 and not f.boss and f.rr() < 1.0 and q.length() < r: f.schub = q.limit_length(1) * k
func schaden(f: Feind, m: float, e: String, wucht: float, p: Vector3) -> void:
	if f.lp <= 0: return
	var w := held.w(); var krit: bool = randf() < float(w.krit); if krit: m *= w.kritx
	m *= randf_range(.94, 1.06); var farbe: Color = Daten.FARBE[e]; var text := ""; kampf = 6; held.kampf_t = maxf(held.kampf_t, 4)
	if f.weich > 0: m *= 1.35
	if f.zu == "taumel": m *= 1.5
	if e != "" and e == f.e: m *= .35
	elif e != "" and f.aura != "" and f.aura != e:
		var a := [f.aura, e]; var an: float = w.an * w.element
		if "wind" in a: var an2: String = f.aura if e == "wind" else e; text = "Scatter"; farbe = Daten.FARBE.wind; f.aura = ""; fx.elementstoss(f.global_position, an2, 5.0); _reakt(f, 6.0, an * .9, an2)
		elif "glut" in a and "frost" in a: text = "Thaw"; m *= 2.0; farbe = Color(1, .72, .45); f.aura = ""; fx.funken(p, 5, Color(1, 1, 1, .6), {"n": 12, "v": 4.0, "g": 1.2})
		elif "glut" in a and "blitz" in a: text = "Blast"; farbe = Color(1, .45, .45); f.aura = ""; fx.elementstoss(f.global_position, "glut", 4.5); ton.spiele("explosion", p, 1.3); beben(.3); _reakt(f, 4.5, an * 1.3, ""); wucht += 3
		else: text = "Splinterfrost"; farbe = Color(.72, .74, 1); f.aura = ""; f.weich = 7.0; fx.eis(f.global_position, 2.6, 8, .4); _reakt(f, 4.0, an * .7, "")
	elif e != "" and e != "wind": f.aura = e; f.aura_t = 8.0
	if f.eis > 0 and (e == "glut" or wucht > 2.0): f.eis = .01; m *= 1.4; text = "Cracked" if text == "" else text; fx.funken(p, 3, Daten.FARBE.frost, {"n": 20, "v": 7.0, "g": .3})
	if f.schild > 0:
		var g := {"glut": "frost", "frost": "glut", "blitz": "wind", "wind": "blitz"}; var s := m * (2.6 if e != "" and g.get(f.e, "") == e else (1.2 if e != "" else .45)); f.schild -= s; m *= .12; if f.schild <= 0: f.schild = 0; text = "Shield broken"; f.haltung = 200; fx.elementstoss(f.mitte(), f.e, 3.0); ton.spiele("bruch", p)
	fx.zahl(p + Vector3(0, .4, 0), str(int(maxf(m, 1))), farbe if e != "" or text != "" else Color(1, .97, .9), 1.45 if krit else 1.0); if text != "": fx.zahl(f.kopf(), text, farbe, 1.05)
	ton.spiele("treffer" if f.d.h < 2.5 else "stein", p, randf_range(.9, 1.15) * (.8 if krit else 1.0)); lade(held.wer, 1.6); if f.steckein(m, wucht, held.global_position): _besiegt(f)
func _reakt(f: Feind, r: float, m: float, e: String) -> void:
	for g: Feind in feinde.duplicate(): if g != f and g.lp > 0 and g.global_position.distance_to(f.global_position) < r + g.rr(): if e != "" and e != g.e: g.aura = e; g.aura_t = 8
	for g: Feind in feinde.duplicate(): if g.lp > 0 and g.global_position.distance_to(f.global_position) < r + g.rr(): fx.zahl(g.mitte(), str(int(m)), Daten.FARBE[e] if e != "" else Color(1, .5, .5)); if g.steckein(m, 1.0, f.global_position) and g != f: _besiegt(g)
func _besiegt(f: Feind) -> void:
	f.stirb(); if fokus == f: fokus = null
	lade("*", 5.0 if not f.boss else 30.0); belohne({"xp": f.d.xp * (1.0 + .10 * (f.lv - 1)), "taler": f.d.ta * (1.0 + .06 * f.lv) * randf_range(.85, 1.2)}, f.mitte()); ton.spiele("besiegt", f.global_position); melde("besiege", f.art); if f.boss: _boss_tot(f)
	for i: int in lager: var L: Dictionary = lager[i]; if L.da and not L.leer and f in L.f and L.f.all(func(g: Variant) -> bool: return not is_instance_valid(g) or g.lp <= 0): L.leer = true; L.t = 420.0; _lager_leer(i, f.global_position)
func hieb_auf_held(m: float, von: Vector3, wucht: float, e: String) -> void:
	if held.zu == "tot" or halt > 0 or not laeuft: return
	if held.schutz > 0:
		if held.perfekt > 0 and von != Vector3.INF: held.perfekt = 0; hud.hinweis("Perfect dodge"); ton.spiele("perfekt", held.global_position); lade(held.wer, 12); held.ausd = minf(Daten.ausdauer(), held.ausd + 25); held.staerke = maxf(held.staerke if held.staerke_t > 0 else 0.0, .3); held.staerke_t = maxf(held.staerke_t, 4.0); held.schutz = .6; fx.ring(held.mitte(), 3, Color(.8, .9, 1), .5); zeitlupe(.55)
		return
	m *= Hud.E.haerte * randf_range(.93, 1.07); if held.schild > 0: var s := minf(held.schild, m); held.schild -= s; m -= s; if m < 1: ton.spiele("bruch", held.global_position, 1.6); return
	Daten.S.lp[held.wer] = held.anteil() - m / held.w().lp; fx.zahl(held.mitte() + Vector3(0, .5, 0), str(int(m)), Color(1, .36, .34), .95); hud.getroffen(); beben(.10 + wucht * .10); ton.spiele("aua", held.global_position); held.schutz = .35; kampf = 6; held.kampf_t = 5
	if e != "": fx.funken(held.mitte(), 0, Daten.FARBE[e], {"n": 10, "v": 4.0, "g": .2})
	if wucht > 1.3 and held.zu in ["boden", "schlag", "luft", "klettern", "gleiten"]: var r := held.global_position - von if von != Vector3.INF else Vector3.ZERO; r.y = 0; held.schlag = {}; held._zu("zuck"); held.velocity = r.normalized() * minf(wucht * 2.4, 9) + Vector3(0, minf(wucht * 1.2, 4), 0)
	if held.anteil() <= 0: _held_tot()
func _held_tot() -> void:
	Daten.S.lp[held.wer] = 0.0; held.schlag = {}; held._zu("tot"); held.velocity = Vector3.ZERO; ton.spiele("tot", held.global_position); await get_tree().create_timer(1.1, false).timeout
	for i in 4: var n: String = Daten.S.team[i]; if n != "" and held.anteil(n) > 0: held._zu("boden"); held.werde(n); held.schutz = 1.5; return
	hud.niederlage()
func erwache() -> void:
	for n: String in Daten.S.team: if n != "": Daten.S.lp[n] = 1.0
	held._zu("boden"); held.werde(Daten.S.team[int(Daten.S.aktiv)], true); if boss and is_instance_valid(boss): boss._heim()
	setze(wachort(held.global_position)); held.schutz = 3
## nearest awake wind pillar in an open region
func wachort(z: Vector3) -> Vector3:
	var b := Vector3(54, 0, 322) if welt.art == "haupt" else vor_tor("tor_haupt"); var bd := 1e9
	for i: int in Daten.S.saeulen: var o: Dictionary = welt.info.orte["saeule%d" % i]; var q := Vector3(o.x, o.y, o.z); if q.distance_to(z) < bd and welt.sperre(o.x, o.z) < .4: bd = q.distance_to(z); b = q + Vector3(2.5, 0, 2.5)
	b.y = welt.h(b.x, b.z); return b
func ertrunken() -> void:
	held.velocity = Vector3.ZERO; held._zu("boden"); Daten.S.lp[held.wer] = maxf(.05, held.anteil() - .2); setze(held.sicher); held.ausd = Daten.ausdauer() * .5; hud.hinweis("Out of stamina. Back to the shore.")
func lade(n: String, x: float) -> void:
	for h: String in Daten.S.team: if h != "": var a: float = held.energie.get(h, 0.0); held.energie[h] = minf(Daten.HELD[h].en, a + x * (1.0 if h == n or n == "*" else .5))
func heile(x: float, alle := true) -> void:
	for h: String in Daten.S.team: if h != "" and (alle or h == held.wer) and held.anteil(h) > 0: Daten.S.lp[h] = minf(1.0, held.anteil(h) + x)
	fx.funken(held.mitte(), 1, Color(.55, 1, .6), {"n": 16, "v": 1.6, "g": .28, "l": .9, "auf": 2.0, "r": .6}); ton.spiele("heilung", held.global_position)
func esse() -> void:
	if Daten.S.essen <= 0: hud.hinweis("No berry cake left. Mei in Windheim has some."); return
	if held.anteil() >= .99 or held.zu == "tot": return
	Daten.S.essen -= 1; heile(.45, false)
func wechsle(i: int) -> void:
	var n: String = Daten.S.team[i]; if n == "" or n == held.wer or held.wechsel_t > 0 or held.zu in ["kraft", "tot", "klettern"]: return
	if held.anteil(n) <= 0: hud.hinweis(Daten.HELD[n].n + " needs to recover first."); return
	held.werde(n)
func brand(a: Vector3, b: Vector3, s: float, an: float) -> void:
	for i in 5: var p := a.lerp(b, i / 4.0); p.y = boden(p + Vector3(0, 1.5, 0)); fx.funken(p, 4, Color(1, .55, .2), {"n": 14, "v": 1.6, "g": .8, "l": .6, "auf": 2.0, "dauer": s, "r": .6}); brand_l.append([p, s, 0.0, an])
# ---------------------------------------------------------------- Progress
func belohne(l: Dictionary, p := Vector3.INF) -> void:
	var t := int(l.get("taler", 0)); var li := int(l.get("licht", 0)); Daten.S.taler += t; Daten.S.licht += li; if li: hud.gewinn("licht", li)
	if l.has("essen"): Daten.S.essen += int(l.essen); hud.gewinn("essen", int(l.essen))
	if t: hud.gewinn("taler", t); if p != Vector3.INF: fx.funken(p, 1, Color(1, .84, .4), {"n": 7, "v": 3.0, "g": .2, "l": .8})
	if l.has("held"): hole_held(Daten.tausch(l.held))
	if l.has("waffe"): hole_waffe(Daten.tausch(l.waffe))
	if l.has("xp"):
		Daten.S.xp += int(l.xp); var auf := false
		while Daten.S.xp >= Daten.xp_bis(int(Daten.S.rang)): Daten.S.xp -= Daten.xp_bis(int(Daten.S.rang)); Daten.S.rang += 1; auf = true
		if auf: hud.aufstieg(); heile(1.0); ton.spiele("aufstieg", held.global_position); fx.huelle("saeule", held.global_position, .9, 7, Color(1, .86, .5), 1.2, held)
func hole_held(n: String) -> bool:    # true = new
	if Daten.S.helden.has(n): Daten.S.helden[n].st = mini(6, int(Daten.S.helden[n].st) + 1); return false
	var w: String = Daten.HELD[n].wa; if not Daten.S.waffen.has(w): Daten.S.waffen[w] = {st = 1, lv = 1}
	Daten.S.helden[n] = {wa = w, st = 0}; Daten.S.lp[n] = 1.0; for i in 4: if Daten.S.team[i] == "": Daten.S.team[i] = n; held.hole(n); break
	hud.neu_team(); return true
func hole_waffe(n: String) -> bool:
	if Daten.S.waffen.has(n): Daten.S.waffen[n].st = mini(5, int(Daten.S.waffen[n].st) + 1); return false
	Daten.S.waffen[n] = {st = 1, lv = 1}; return true
func melde(art: String, was := "", n := 1) -> void:
	for k: String in Daten.S.quest.keys():
		var q: Array = Daten.S.quest[k]; if q[0] < 0 or q[0] >= Daten.AUFTRAG[k].size(): continue
		var s: Array = Daten.AUFTRAG[k][int(q[0])].s[int(q[1])]
		if s[0] == art and (s[1] is Vector2 or s[1] == "" or s[1] == was):
			q[2] += n; if q[2] >= s[2]: _weiter(k)
		elif s[0] == "bosse" and art == "boss" and was != "nyxar" and was != "titan": q[2] = Daten.S.bosse.filter(func(b: String) -> bool: return b in ["erzmagier", "wolf", "koloss", "glutritter"]).size(); if q[2] >= 4: _weiter(k)
	hud.neu_auftrag()
func _weiter(k: String) -> void:
	var q: Array = Daten.S.quest[k]; var a: Dictionary = Daten.AUFTRAG[k][int(q[0])]; q[1] += 1; q[2] = 0
	if q[1] >= a.s.size():
		q[0] += 1; q[1] = 0;  ton.spiele("auftrag", held.global_position); var l: Dictionary = a.l.duplicate(); l.xp = 80 + 45 * Daten.S.rang; if l.has("held"): l.schon = Daten.S.helden.has(Daten.tausch(l.held))
		hud.erfuellt(a.t, l); belohne(l); Daten.speichern()
	else: ton.spiele("schrittweiter", held.global_position)
	if q[0] < Daten.AUFTRAG[k].size(): var s: Array = Daten.AUFTRAG[k][int(q[0])].s[int(q[1])]; if (s[0] == "welt" and s[1] == welt.art) or (s[0] == "boss" and s[1] in Daten.S.bosse) or (s[0] == "bosse" and ["erzmagier", "wolf", "koloss", "glutritter"].all(func(b: String) -> bool: return b in Daten.S.bosse)): _weiter(k)
# ---------------------------------------------------------------- Spreading enemies
func neu(art: String, e: String, lv: int, p: Vector3, wach := false) -> Feind:
	var f := Feind.mach(art, e, maxi(1, lv), p); add_child(f); f.reset_physics_interpolation(); feinde.append(f); if wach: f.wecke.call_deferred()
	return f
const EL := ["wind", "blitz", "blitz", "frost", "glut"]
func _streu() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 41; var v := 0
	var ha := Welt.HA * .85; var ziel := 190 if welt.art == "haupt" else 46
	while streu.size() < ziel and v < 9000:
		v += 1; var x := r.randf_range(-ha, ha); var z := r.randf_range(-ha, ha); var y := welt.h(x, z); if y < 3 or welt.normale(x, z).y < .90 or welt.wasser(x, z) > -1e6 or welt.weg(x, z) > .2: continue
		var gut := true
		for k: String in welt.info.orte: var o: Dictionary = welt.info.orte[k]; if Vector2(o.x - x, o.z - z).length() < o.r + 26: gut = false; break
		if gut: for s: Array in streu: if Vector2(s[0].x - x, s[0].z - z).length() < 95: gut = false; break
		if gut: for l: Array in welt.info.lager: if Vector2(l[0] - x, l[2] - z).length() < 55: gut = false; break
		if gut: streu.append([Vector3(x, y, z), welt.region_nr(x, z), r.randi()])
func _besetze(i: int) -> void:
	var p: Vector3; var rg: int; var s := i * 7919 + 13; var ist: bool = i < welt.info.lager.size(); var L := []
	if ist: var q: Array = welt.info.lager[i]; p = Vector3(q[0], q[1], q[2]); rg = int(q[3])
	else: var q: Array = streu[i - welt.info.lager.size()]; p = q[0]; rg = q[1]; s = q[2]
	var lv: int = Daten.hier().stufe[rg] + (s / 7) % 3; var e: String = EL[rg]
	if ist:
		match rg:
			0: L = [["wurzling", "", 3], ["wurfling", "", 1 + s % 2]] if s % 4 else [["waechter", "", 1], ["wurzling", "", 2]]
			1: L = [["wurzling", "", 2], ["magier", e, 1], ["wurfling", "", 1]] if s % 3 else [["dornwolf", "", 2], ["wurzling", "", 2]]
			2: L = [["dornwolf", "", 3], ["wurfling", "", 1]] if s % 2 else [["waechter", "", 1], ["wurfling", "", 2]]
			3: L = [["wurzling", "", 2], ["magier", e, 1], ["tropf", e, 2]] if s % 3 else [["waechter", "", 1], ["magier", e, 1]]
			4: L = [["wurzling", "", 2], ["wurfling", "", 2], ["magier", e, 1]] if s % 2 else [["waechter", "", 1], ["tropf", e, 3]]
	else: L = [["tropf", e if s % 3 else ["wind", "frost", "blitz", "glut"][s % 4], 2 + s % 2]] if s % 5 < 3 else ([["dornwolf", "", 2]] if rg in [1, 2, 3] or s % 2 else [["wurzling", "", 2]])
	var fl := []; var n := 0
	for q: Array in L: for _k in int(q[2]): var w := n * 2.4 + s; var rad := 3.4 + (n % 3) * 1.3; var x := p.x + cos(w) * rad; var z := p.z + sin(w) * rad; n += 1; fl.append(neu(q[0], q[1], lv, Vector3(x, welt.h(x, z) + .2, z)))
	for f: Feind in fl: f.gruppe = fl
	lager[i] = {da = true, leer = false, f = fl, t = 0.0, p = p, ist = ist}
func _lager_leer(i: int, _p: Vector3) -> void:
	if lager[i].ist: hud.hinweis("Camp cleared"); melde("lager", welt.art); dinge.lagertruhe(i, lager[i].p); ton.spiele("geschafft", held.global_position); if not i in Daten.S.lager: Daten.S.lager.append(i); belohne({"xp": 40 + 10 * Daten.S.rang}, held.mitte())
func _verteile() -> void:
	var h := held.global_position; var n: int = welt.info.lager.size()
	for i in n + streu.size():
		var p: Vector3 = Vector3(welt.info.lager[i][0], welt.info.lager[i][1], welt.info.lager[i][2]) if i < n else streu[i - n][0]; var d := Vector2(p.x - h.x, p.z - h.z).length(); var L: Dictionary = lager.get(i, {})
		if L.is_empty():
			if d < 105 and h.y < 380 and Daten.offen(int(welt.info.lager[i][3]) if i < n else int(streu[i - n][1])): _besetze(i); return
		elif L.leer:
			L.t -= .25; if L.t <= 0 and d > 140: lager.erase(i)
		elif L.da and d > 150:
			for f: Variant in L.f: if is_instance_valid(f): feinde.erase(f); f.queue_free()
			lager.erase(i)
	var BO: Dictionary = Daten.hier().boss
	for k: String in BO:
		var o: Dictionary = welt.info.orte[k]; var a: String = BO[k]; var d := Vector2(o.x - h.x, o.z - h.z).length(); var da: Feind = null; for f in feinde: if f.art == a: da = f
		if da == null and d < 95 and not a in Daten.S.bosse and absf(h.y - o.y) < 70 and (a == "nyxar" or welt.sperre(o.x, o.z) < .5):
			var e: String = Daten.BOSS[a][0]; var lv: int = Daten.BOSS[a][1]; var p := Vector3(o.x, o.y + .4, o.z); p.y = boden(p + Vector3(0, 40, 0)) + .2 if a == "nyxar" else maxf(p.y, welt.h(o.x, o.z) + .4)
			var f := neu(a, e, lv, p); f.yaw = atan2(-(h.x - p.x), -(h.z - p.z))
		elif da and d > 170: feinde.erase(da); da.queue_free()
func blende_aus() -> void: hud.blende = 0; hud._geb[1] = 0
func boss_an(f: Feind) -> void: boss = f; hud.boss = f; ton.musik("boss"); hud.bossname(f)
func boss_aus(f: Feind) -> void: if boss == f: boss = null; hud.boss = null; ton.musik("welt")
func _boss_tot(f: Feind) -> void:
	boss = null; hud.boss = null; Daten.S.bosse.append(f.art); zeitlupe(1.4); beben(1.0); ton.musik("sieg"); hud.sieg(f); belohne({"licht": 160, "xp": 220 + 45 * f.lv}, f.mitte()); dinge.splitter(f.heim, f.art); if f.art == "titan" and Daten.S.quest.tor[0] < 0: Daten.S.quest.tor = [0, 0, 0]
	melde("boss", f.art); dinge.tore(); Daten.speichern(); for g: int in Daten.SIEGEL: if Daten.SIEGEL[g] == f.art: _oeffne_gebiet(g)
	for w: String in Daten.TOR: if Daten.TOR[w] == f.art: get_tree().create_timer(10.5, false).timeout.connect(func() -> void: hud.oeffnung("%s awakens" % {"selun": "The Moon Gate", "solmar": "The Evening Gate"}[w], "A path to %s, near Windheim" % Daten.WELTEN[w].n, Daten.WELTEN[w].farbe); ton.spiele("splitter"))
func _oeffne_gebiet(g: int) -> void: await get_tree().create_timer(5.0, false).timeout; siegel(true); hud.oeffnung(Daten.REGION[g], "The seal crumbles, the way is open", Welt.SFARBE[g]); ton.spiele("splitter"); beben(.3)
# ---------------------------------------------------------------- Picture
func zeige_q(n: String) -> void: _qt = 1.05; _qyaw = held.yaw; hud.schnitt(n)
func _unhandled_input(ev: InputEvent) -> void:
	if not laeuft or hud.offen(): return
	if ev is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: kamyaw -= ev.relative.x * maus * Hud.E.maus; kamnick = clampf(kamnick - ev.relative.y * maus * Hud.E.maus, -1.25, .95); fokus_t = 1.0
	elif ev is InputEventMouseButton and ev.pressed:
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP: weit = maxf(2.4, weit - .4)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN: weit = minf(8.5, weit + .4)
func _process(dt: float) -> void:
	if not fertig: return
	var ed := dt / maxf(Engine.time_scale, .01); _bz = move_toward(_bz, 0, ed * 2.6); halt = maxf(0, halt - dt); fokus_t -= ed
	if laeuft: himmel.stelle(himmel.stunde + dt * tempo_std * (0.0 if hud.offen() else 1.0)); Daten.S.stunde = himmel.stunde; Daten.S.zeit += ed
	elif kamart == "titel": himmel.stelle(himmel.stunde + dt * .02)
	_kamera(ed); welt.folge(kam.global_position); _laternen()
var _hebe := 0.0
func _kamera(dt: float) -> void:
	var o := Vector3(sin(Time.get_ticks_msec() * .071), cos(Time.get_ticks_msec() * .057), sin(Time.get_ticks_msec() * .043)) * _bz * _bz * .10
	if kamart != "spiel": kam.global_transform = kamfest; kam.fov = lerpf(kam.fov, fov, .2); return
	var hp := held.get_global_transform_interpolated().origin; _kp = Vector3(hp.x, lerpf(_kp.y, hp.y, 1 - exp(-14 * dt)) if absf(_kp.y - hp.y) < 3 else hp.y, hp.z); var st := Input.get_vector("ui_page_down", "ui_page_up", "ui_home", "ui_end") * 0.0
	if Input.get_connected_joypads().size(): st = Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)); st = st * st.length() if st.length() > .15 else Vector2.ZERO
	if not hud.offen() and st != Vector2.ZERO: kamyaw -= st.x * dt * 2.8; kamnick = clampf(kamnick - st.y * dt * 2.0, -1.25, .95); fokus_t = 1
	if fokus and is_instance_valid(fokus) and fokus.lp > 0 and fokus_t <= 0: var q := fokus.global_position - hp; kamyaw = lerp_angle(kamyaw, atan2(-q.x, -q.z), 1 - exp(-4 * dt))
	var g := held.hoehe; var z := weit; var sw := 0.0; var fv := 52.0
	if held.zielt: z = 1.9; sw = .62; fv = 44
	elif held.zu == "gleiten": z = weit + 1.8; fv = 58
	elif held.sprint: fv = 57
	elif boss and is_instance_valid(boss): z = maxf(weit, 6.0 + boss.d.h * .42); fv = 60; _hebe = lerpf(_hebe, boss.d.h * .16, .03)
	var b := Basis(Vector3.UP, kamyaw) * Basis(Vector3.RIGHT, kamnick); if boss == null: _hebe = lerpf(_hebe, 0, .05)
	var m := _kp + Vector3(0, g * .92 + _hebe, 0) + b.x * sw
	if _qt > 0:
		_qt -= dt; for f: Feind in feinde: f.visible = _qt <= 0
		if dinge.funkel: dinge.funkel.visible = _qt <= 0
		var u := 1.0 - _qt / 1.05; b = Basis(Vector3.UP, _qyaw + PI + lerpf(.65, .20, smoothstep(0, 1, u))) * Basis(Vector3.RIGHT, lerpf(.22, .05, u)); m = held.fig.welt("head").origin + Vector3(0, g * lerpf(.05, -.10, u), 0); z = lerpf(1.35, 2.35, smoothstep(0, 1, u)); fv = 40; _weit = z; if _qt <= 0: _weit = weit * .6
	var h := strahl(m, m + b.z * (z + .3)); var zz := z; if h: zz = maxf(.5, h.position.distance_to(m) - .28)
	_weit = zz if zz < _weit else lerpf(_weit, zz, 1 - exp(-5 * dt)); var p := m + b.z * _weit; p.y = maxf(p.y, welt.h(p.x, p.z) + .25); var ws := wasser(p); if ws > -1e6: p.y = maxf(p.y, ws + .25)
	kam.global_transform = Transform3D(b, p + b * o); kam.fov = lerpf(kam.fov, fv, 1 - exp(-7 * dt)); held.dreh.visible = _weit > .75
func _laternen() -> void:
	var n := smoothstep(17.5, 19.5, himmel.stunde) + (1.0 - smoothstep(5.0, 6.5, himmel.stunde)) if welt.art == "haupt" else (1.0 if welt.art == "selun" else .5); _zr -= get_process_delta_time(); if _zr > 0: return
	_zr = .4; var h := held.global_position; var L := bauten.lichter.duplicate(); L.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(h) < b.distance_squared_to(h)); for i in mini(4, L.size()): _nl[i].global_position = L[i]; _nl[i].light_energy = 1.6 * n if L[i].distance_to(h) < 60 else 0.0; _nl[i].visible = _nl[i].light_energy > .01
func _physics_process(dt: float) -> void:
	if not fertig or not laeuft: return
	_siegelwand(dt); welt.fest(held.global_position); _pt -= dt; _sp += dt; kampf -= dt
	if _pt <= 0:
		_pt = .25; _verteile(); if held.is_on_floor() and held.global_position.y > 0: Daten.S.pos = [held.global_position.x, held.global_position.y, held.global_position.z]
		if _sp > 45 and kampf < 0: _sp = 0; Daten.speichern()
		var r := welt.region_nr(held.global_position.x, held.global_position.z) if held.global_position.y < 380 else 5; if r != region: region = r; hud.gebiet(Daten.hier().region[r] if r < 5 else "Aeris"); ton.region(r if welt.art == "haupt" else int(Daten.hier().musik))
		for k: String in Daten.S.quest:
			var q: Array = Daten.S.quest[k]; if q[0] < 0 or q[0] >= Daten.AUFTRAG[k].size(): continue
			var s: Array = Daten.AUFTRAG[k][int(q[0])].s[int(q[1])]; var hp := held.global_position; if (s[0] == "welt" and s[1] == welt.art) or (welt.art == "haupt" and s[0] == "gehe" and Vector2(hp.x, hp.z).distance_to(s[1]) < s[2] and hp.y < 380) or (s[0] == "hoch" and hp.y > 425): _weiter(k)
	if Input.is_action_just_pressed("zielen") and Daten.HELD[held.wer].w != "bogen" and not hud.offen(): fokus = null if fokus and is_instance_valid(fokus) else held._naechster(24, 360)
	for q: Array in brand_l: q[1] -= dt; q[2] -= dt; if q[2] <= 0: q[2] = .5; flaeche(q[0], 1.6, .32, "glut", .3, [], q[3])
	brand_l = brand_l.filter(func(q: Array) -> bool: return q[1] > 0)
