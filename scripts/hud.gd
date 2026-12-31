class_name Hud extends CanvasLayer
## Display, menus, map, conversations. Everything is drawn here; buttons register themselves while being drawn
const DU := Color(.15, .16, .30); const HE := Color(.985, .965, .92); const GO := Color(.90, .72, .38); const BL := Color(.36, .62, .92)
static var E := {gras = 1.0, beben = 1.0, haerte = 1.0, maus = 1.0, musik = .7, klang = .9, schatten = 1, voll = false, skala = 1.0}
static var _f := {}
static func schrift(d := "Heavy") -> Font:
	if not _f.has(d): _f[d] = load("res://assets/fonts/Lato-%s.ttf" % d)
	return _f[d]
var sp: Spiel; var C: Control; var mini: ColorRect; var modus := "laden"; var tab := 0; var knoepfe := []; var wahl := -1; var maus_p := Vector2.ZERO; var tasten := false; var boss: Feind; var uhr := 0.0
var t := 0.0; var lade_p := 0.0; var _hin := []; var _gew := []; var _treff := 0.0; var _wack := 0.0; var _geb := ["", 0.0]; var _bn := ["", "", 0.0]; var _auf := 0.0; var _erf := ["", {}, 0.0]; var _sieg := 0.0; var _sch := ["", 0.0]; var _spl := 0.0; var _fund := ["", 0.0]; var _lp := {}; var _blp := 1.0; var rd := {}; var held_w := "kaya"; var waff_w := ""; var k_mitte := Vector2.ZERO; var k_zoom := 1.0; var k_wahl := {}; var _zieh := false; var _tx := {}; var S := Vector2(1600, 900); var blende := 0.0; var bz := 0.0; var ruf: Ruf; var neu_frage := false; var foto := false; var _intro := []
func _ready() -> void:
	sp = Spiel.ich; layer = 5; _einst_lade(); mini = ColorRect.new(); var m := ShaderMaterial.new(); m.shader = load("res://shaders/minikarte.gdshader"); m.set_shader_parameter("karte", tx("karte")); mini.material = m; mini.size = Vector2(168, 168); mini.position = Vector2(26, 22); mini.visible = false; add_child(mini)
	C = Control.new(); C.set_anchors_preset(Control.PRESET_FULL_RECT); C.draw.connect(_male); C.mouse_filter = Control.MOUSE_FILTER_IGNORE; C.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; add_child(C)
## map and seals of the current world
func kartenbild() -> String: return "karte" if sp.welt.art == "haupt" else "karte_" + sp.welt.art
func welt_an() -> void: var m: ShaderMaterial = mini.material; m.set_shader_parameter("karte", tx(kartenbild())); m.set_shader_parameter("weite", 225.3 / Welt.N); m.set_shader_parameter("sperre", sp.welt.sperrbild)
var _of := ["", "", Color.WHITE, 0.0]; var _rt := 0.0; var _rf := Color.WHITE
func oeffnung(a: String, b: String, f: Color) -> void: _of = [a, b, f, 5.0]
func reise_an(w: String) -> void: _rt = .001; _rf = (Daten.WELTEN[w].farbe as Color).lerp(Color.WHITE, .45)
func tx(n: String) -> Texture2D:
	if not _tx.has(n): var p := "res://assets/ui/%s.png" % n; _tx[n] = load(p) if ResourceLoader.exists(p) else null
	return _tx[n]
static func _einst_lade() -> void: var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://einstellungen.json")) if FileAccess.file_exists("user://einstellungen.json") else null; if d is Dictionary: E.merge(d, true)
func _einst() -> void: var f := FileAccess.open("user://einstellungen.json", FileAccess.WRITE); f.store_string(JSON.stringify(E)); f.close(); sp.ton.laut(); wende_an()
func wende_an() -> void:
	if sp.himmel: sp.himmel.sonne.directional_shadow_max_distance = [70, 190, 260][int(E.schatten)]; sp.himmel.sonne.directional_shadow_mode = [DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS, DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS][int(E.schatten)]
	if sp.welt: sp.welt.dichte = E.gras; sp.welt._letzt = Vector2(1e9, 1e9)
	if not sp.stumm: get_viewport().scaling_3d_scale = E.skala; get_window().mode = Window.MODE_FULLSCREEN if E.voll else Window.MODE_WINDOWED
# ------------------------------------------------------------ States
func offen() -> bool: return modus != "spiel"
func _maus(an: bool) -> void: if not sp.stumm: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if an else Input.MOUSE_MODE_CAPTURED
func gehe(m: String) -> void:
	modus = m; wahl = -1; knoepfe = []; t = 0; _maus(m != "spiel"); var pa := m in ["menue", "niederlage", "ruf"]; get_tree().paused = pa; mini.visible = m == "spiel"; if sp.held: sp.held.steuer = false; if m == "spiel": get_tree().create_timer(.12).timeout.connect(func() -> void: if modus == "spiel" and sp.laeuft: sp.held.steuer = true)      # the key that closes a window should not jump or start talking again right away
func lade_an() -> void: modus = "laden"
func lade_schritt(x: float) -> void: lade_p = x
func titel() -> void: gehe("titel"); t_wahl = ""; _staende = {}; neu_frage = false; sp.kamart = "titel"; sp.himmel.stelle(17.6); var p := sp.welt.auf(150, 300) + Vector3(0, 12, 0); sp.kamfest = Transform3D(Basis(), p).looking_at(Vector3(0, 60, -240), Vector3.UP); sp.fov = 46; sp.held.visible = false; sp.dinge.funkel.get_parent().visible = false; sp.welt.folge(p, true); sp.ton.musik("titel"); wende_an()
func spiel() -> void: sp.held.visible = true; gehe("spiel"); neu_auftrag(); wende_an(); blende = 1.0
func intro() -> void: _intro = ["Once, Aeris floated above the valley and kept the night at bay.", "Then Nyxar, the Night Dragon, broke the seal. Four star shards fell from the sky.", "Under the Star Linden, someone wakes up. Someone the wind has called."]; gehe("intro")
func hinweis(s: String) -> void:
	if _hin.size() and _hin[-1][0] == s: _hin[-1][1] = 2.6; return
	_hin.append([s, 2.8]); if _hin.size() > 3: _hin.pop_front()
func gewinn(a: String, n: int) -> void:
	for g: Array in _gew: if g[0] == a: g[1] += n; g[2] = 3.0; return
	_gew.append([a, n, 3.0])
func neu_team() -> void: pass
func neu_auftrag() -> void: pass
func wackel() -> void: _wack = .3; sp.ton.ui("falsch")
func getroffen() -> void: _treff = 1.0
func gebiet(n: String) -> void: _geb = [n, 4.0]
func bossname(f: Feind) -> void: _bn = [f.d.n, f.d.boss, 3.5]; _blp = 1.0
func aufstieg() -> void: _auf = 3.5
func erfuellt(n: String, l: Dictionary) -> void: _erf = [n, l, 4.5]
func sieg(_f2: Feind) -> void: _sieg = 4.0
func schnitt(n: String) -> void: _sch = [n, 1.05]
func splitter() -> void: _spl = 4.0
func fund(n: String) -> void: _fund = [n, 4.5]
func niederlage() -> void: gehe("niederlage"); sp.ton.musik("titel")
func rede(wer: String) -> void:
	var q: Dictionary = Daten.S.quest; var L := []; var wahlen := []; sp.ton.ui("menue")
	if wer == "bram":
		var h: Array = q.haupt
		if h[0] == 0:
			L = ["So you fell from the sky. I've seen worse." if Daten.modus != "tier" else "A fox with three tails that falls from the sky and can talk. All right. I've seen worse.", "Ever since Aeris sank, the Rootlings have been getting cheeky. Two of their camps are right by the road.", "Clear them out, then we'll talk about the rest. And take some cake with you."]; if h[1] == 1: sp.belohne({"essen": 3})
		elif h[0] == 1 and h[1] == 1: L = ["You really cleared both camps? Alone?", "This is Riku. He hits harder than my forge hammer. He wants to go with you." if Daten.modus != "tier" else "That one back there is Borok. He sleeps in my forge because it's warm. He wants to go with you.", "Now listen: in the east, an Elder Titan sleeps on a trail that leads to Aeris."]
		elif h[0] < 3: L = ["The Elder Titan sleeps in the ruin to the east. Dodge when he raises his fist. Always.", "As long as he sleeps, the seal in front of Rose Grove holds. You won't get through. I tried with a hammer."]
		elif h[0] == 3:
			var na: String = ""; for x: Array in [["erzmagier", "to the Moon Garden, deep in Rose Grove"], ["wolf", "to Wolf Gorge, in the middle of the Golden Cliffs"], ["koloss", "to the Glacier Basin, high up on Frost Ridge"], ["glutritter", "to the Ember Crater. Wear something light"]]: if na == "" and not x[0] in Daten.S.bosse: na = x[1]
			L = ["Four shards, four guardians. And Nyxar has sealed every land. When a guardian falls, the next seal breaks.", "Next, you need to go %s." % na]; if Daten.S.quest.tor[0] == 0 and Daten.S.quest.tor[1] == 0: L.append("Oh, and the old Moon Gate in the east has been glowing since last night. Nobody goes there. But you're not nobody.")
		elif h[0] < 6: L = ["The Pillar of the Wind is awake. Fly up. And come back down again."]
		else: L = ["Aeris is floating. I cried. Don't tell anyone."]
		if q.jagd[0] < 0 and h[0] >= 1: L.append("If you're looking for work: I keep a list of beasts nobody likes."); q.jagd[0] = 0
		sp.melde("rede", "bram")
	else:
		var h: Array = q.mei
		if h[0] < 0:
			L = ["Oh, you're glowing a little!" if Daten.modus != "tier" else "Oh, you're so fluffy! And you're glowing a little!", "I bake berry cake, but the glowing berries only grow outside the village. Will you bring me six?"]; h[0] = 0; h[2] = mini(int(Daten.S.beeren), 6); if h[2] >= 6: h[1] = 1; h[2] = 0
		elif h[0] == 0 and h[1] == 1: L = ["Six of them! And only two have been nibbled on.", "Here, fresh cake. It heals almost everything.", "Are you good at puzzles? There are old star tablets all over the world. Solve three of them!"]; Daten.S.beeren -= 6; sp.belohne({"essen": 5})
		elif h[0] == 1 and h[1] == 1: L = ["Three puzzles! I gave up on the first one.", "Dad's map is full of star buds. I'm not allowed to go out there. But you are."]
		elif h[0] == 2 and h[1] == 1: L = ["So many treasures! Keep them. But tell me the story behind every single one.", "And this is Emi. She keeps our windmill running and has cleaned everything on the side, even the well. She really needs something bigger to do." if Daten.modus != "tier" else "And this is Kiro. He stole all our cutlery. Please take him with you."]
		else: L = ["Care for some cake? Three berries or a few coins and I'll start baking."]
		sp.melde("rede", "mei"); wahlen = [["3 cakes for 150 coins", _kaufe.bind("taler", 150, 3)], ["1 cake for 3 berries", _kaufe.bind("beeren", 3, 1)], ["See you later", func() -> void: gehe("spiel")]]
	rd = {wer = wer, L = L, i = 0, z = 0.0, w = wahlen}; gehe("rede")
func _kaufe(a: String, preis_: int, n: int) -> void:
	if Daten.S[a] >= preis_: Daten.S[a] -= preis_; sp.belohne({"essen": n}); sp.ton.ui("pflueck")
	else: hinweis("Not enough " + {"taler": "coins", "beeren": "berries"}.get(a, a))
func _neu() -> void:
	if Daten.gibt_es() and not neu_frage: neu_frage = true
	else: Daten.neu(); sp.beginne()
func _weiter_rede() -> void:
	if rd.z < rd.L[rd.i].length(): rd.z = 999.0; return
	if rd.i < rd.L.size() - 1: rd.i += 1; rd.z = 0.0; sp.ton.ui("klick")
	elif rd.w.is_empty(): gehe("spiel")
func _input(ev: InputEvent) -> void:
	if modus == "laden": return
	if ev is InputEventMouseMotion: maus_p = C.get_local_mouse_position(); tasten = false; if _zieh and modus == "menue" and tab == 0: k_mitte -= ev.relative / k_zoom / _kf()
	if modus == "ruf":
		if ruf: ruf.eingabe(ev)
		return
	if ev is InputEventMouseButton:
		if modus != "spiel" and ev.button_index == MOUSE_BUTTON_LEFT:
			maus_p = C.get_local_mouse_position()
			if not ev.pressed: _zieh = false; return
			get_viewport().set_input_as_handled()
			if _druecke(maus_p): return
			if modus == "rede": _weiter_rede()
			elif modus == "intro": _intro_w()
			elif modus == "menue" and tab == 0: _zieh = true
		elif modus == "menue" and tab == 0 and ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: k_zoom = clampf(k_zoom * (1.15 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else .87), .9, 6.0)
		return
	if not (ev is InputEventKey or ev is InputEventJoypadButton) or not ev.is_pressed() or ev.is_echo(): return
	if modus == "spiel":
		for k: Array in [["pause", 0], ["karte", 0], ["figur", 1], ["tasche", 2], ["auftrag", 4]]: if ev.is_action_pressed(k[0]) and sp.held.zu != "tot": oeffne(k[1] if k[0] != "pause" else tab); get_viewport().set_input_as_handled(); return
		return
	if modus == "rede" and rd.w.is_empty() or modus == "intro":
		if ev.is_action_pressed("aktion") or ev.is_action_pressed("springen") or ev.is_action_pressed("ui_accept"): get_viewport().set_input_as_handled(); (_weiter_rede if modus == "rede" else _intro_w).call()
		return
	if modus == "rede" and rd.i < rd.L.size() - 1 and (ev.is_action_pressed("aktion") or ev.is_action_pressed("ui_accept")): _weiter_rede(); get_viewport().set_input_as_handled(); return
	if modus == "menue" and (ev.is_action_pressed("pause") or (ev.is_action_pressed("karte") and tab == 0) or ev.is_action_pressed("ui_cancel")): gehe("spiel"); sp.ton.ui("zurueck"); get_viewport().set_input_as_handled(); return
	if modus == "menue" and ev is InputEventJoypadButton and ev.button_index in [9, 10]: tab = posmod(tab + (1 if ev.button_index == 10 else -1), 6); wahl = -1; return
	var r := Vector2(float(ev.is_action_pressed("ui_right")) - float(ev.is_action_pressed("ui_left")), float(ev.is_action_pressed("ui_down")) - float(ev.is_action_pressed("ui_up")))
	if r != Vector2.ZERO: tasten = true; _naechster_knopf(r); get_viewport().set_input_as_handled()
	elif ev.is_action_pressed("ui_accept") and wahl >= 0 and wahl < knoepfe.size(): (knoepfe[wahl][1] as Callable).call(); sp.ton.ui("klick"); get_viewport().set_input_as_handled()
func _naechster_knopf(r: Vector2) -> void:
	if wahl < 0 or wahl >= knoepfe.size(): wahl = 0; return
	var a: Vector2 = (knoepfe[wahl][0] as Rect2).get_center(); var b := -1; var bw := 1e9
	for i in knoepfe.size(): var q: Vector2 = (knoepfe[i][0] as Rect2).get_center() - a; var l := q.dot(r); if i != wahl and l > 4: var w := l + absf(q.dot(r.orthogonal())) * 2.2; if w < bw: bw = w; b = i
	if b >= 0: wahl = b; sp.ton.ui("tick")
func _druecke(p: Vector2) -> bool:
	for i in range(knoepfe.size() - 1, -1, -1): if (knoepfe[i][0] as Rect2).has_point(p): (knoepfe[i][1] as Callable).call(); sp.ton.ui("klick"); return true
	return false
func _intro_w() -> void: _intro.pop_front(); t = 0; if _intro.is_empty(): gehe("spiel")
func oeffne(n: int) -> void: tab = n; k_mitte = Vector2(sp.held.global_position.x, sp.held.global_position.z); k_zoom = 2.2; k_wahl = {}; held_w = sp.held.wer; gehe("menue"); sp.ton.ui("menue")
func _process(dt: float) -> void:
	S = C.size; dt = dt / maxf(Engine.time_scale, .01); t += dt; _treff = maxf(0, _treff - dt * 2.4); _wack = maxf(0, _wack - dt); _auf -= dt; _sieg -= dt; _spl -= dt; blende = maxf(0, blende - dt * 1.2)
	for a: Array in [_geb, _sch, _fund]: a[1] -= dt
	_of[3] -= dt; if _rt > 0: _rt += dt
	_bn[2] -= dt; _erf[2] -= dt; for h: Array in _hin: h[1] -= dt
	_hin = _hin.filter(func(h: Array) -> bool: return h[1] > 0); for g: Array in _gew: g[2] -= dt
	_gew = _gew.filter(func(g: Array) -> bool: return g[2] > 0); if modus == "rede": rd.z += dt * 46
	if modus == "spiel" and sp.held.fig: var p := sp.held.global_position; mini.material.set_shader_parameter("mitte", Vector2(p.x / Welt.N + .5, p.z / Welt.N + .5)); mini.material.set_shader_parameter("insel", 1.0 if p.y > 380 else 0.0); mini.visible = not foto and sp._qt <= 0
	if not tasten and modus != "spiel": wahl = -1; for i in knoepfe.size(): if (knoepfe[i][0] as Rect2).has_point(maus_p): wahl = i
	_rufleben(dt); C.queue_redraw()
# ------------------------------------------------------------ Drawing helpers
func txt(p: Vector2, s: String, g := 22, f := Color.WHITE, a := 0, rand := 5, d := "Heavy") -> float:
	var fo := schrift(d); var w := fo.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; p.x -= w * [0.0, .5, 1.0][a]; if rand > 0: C.draw_string_outline(fo, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, g, rand, Color(.09, .10, .22, .55 * f.a))
	C.draw_string(fo, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, g, f); return w
func absatz(p: Vector2, s: String, b: float, g := 20, f := DU, d := "Semibold", zeichen := -1) -> float: var tp := TextParagraph.new(); tp.width = b; tp.add_string(s if zeichen < 0 else s.substr(0, zeichen), schrift(d), g); tp.draw(C.get_canvas_item(), p, f); return tp.get_size().y
func feld(r: Rect2, f: Color, rund := 14.0, rand := Color.TRANSPARENT, rb := 2, schatten := 0) -> void:
	var s := StyleBoxFlat.new(); s.bg_color = f; s.set_corner_radius_all(int(rund)); s.corner_detail = 10; s.anti_aliasing_size = .8; if rand.a > 0: s.border_color = rand; s.set_border_width_all(rb)
	if schatten: s.shadow_color = Color(.08, .08, .2, .22); s.shadow_size = schatten; s.shadow_offset = Vector2(0, schatten * .3)
	C.draw_style_box(s, r)
func bild(n: String, r: Rect2, m := Color.WHITE) -> void: var x := tx(n); if x: C.draw_texture_rect(x, r, false, m)
func stern(p: Vector2, r: float, f: Color, innen := .38, n := 4, dr := 0.0) -> void:
	var P := PackedVector2Array(); for i in n * 2: var w := i * PI / n - PI / 2 + dr; P.append(p + Vector2(cos(w), sin(w)) * (r if i % 2 == 0 else r * innen))
	C.draw_colored_polygon(P, f)
## soft dark shadow behind text, without edges
func schatten(r: Rect2, a: float) -> void:
	if not _tx.has("_schatten"): var g := Gradient.new(); g.set_color(0, Color(.02, .02, .09, 1)); g.set_color(1, Color(.02, .02, .09, 0)); g.add_point(.45, Color(.02, .02, .09, .62)); g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC; var x := GradientTexture2D.new(); x.gradient = g; x.fill = GradientTexture2D.FILL_RADIAL; x.fill_from = Vector2(.5, .5); x.fill_to = Vector2(1, .5); x.width = 256; x.height = 256; _tx["_schatten"] = x
	C.draw_texture_rect(_tx["_schatten"], r, false, Color(1, 1, 1, a))
## cut star: every point has a bright and a dark side
func kristall(p: Vector2, r: float, f: Color, n := 4, dr := 0.0, hof := 0.0) -> void:
	if r < .6: return
	if hof > 0: for q in 3: C.draw_circle(p, r * (1.0 + q * .45), Color(f, hof * .10 * f.a), true, -1, true)
	var he := f.lerp(Color.WHITE, .62); var du := f.darkened(.30).lerp(Color(.25, .15, .6), .18); he.a = f.a; du.a = f.a; var tal := r * ((.30 if r > 18 else .38) if n == 4 else .40)
	for i in n:
		var w := i * TAU / n - PI / 2 + dr; var l := r if n == 4 or i % 2 == 0 else r * .62; var T := p + Vector2(cos(w), sin(w)) * l
		for s: float in [-1.0, 1.0]: var g := w + s * PI / n; var fl := he if (s < 0) == (cos(w + s * .6 + .6) < .35) else du; C.draw_colored_polygon(PackedVector2Array([p, T, p + Vector2(cos(g), sin(g)) * tal]), fl)
	C.draw_circle(p, r * .13, Color(1, 1, 1, f.a), true, -1, true)
func sterne(p: Vector2, n: int, g := 9.0, mitte := false) -> void: for i in n: kristall(p + Vector2(i * g * 2.2 - ((n - 1) * g * 1.1 if mitte else 0.0), 0), g * 1.18, Color(1, .80, .32))
## button with points on the left and right. art 0 light, 1 gold, 2 see-through
func kristallknopf(r: Rect2, s: String, kosten: String, tu: Callable, art := 0, an := true, g := 0) -> void:
	var i := knoepfe.size(); var hv := wahl == i and an; if an: knoepfe.append([r, tu])
	if hv: r = r.grow_individual(8, 3, 8, 3)
	var h := r.size.y / 2; var P := func(e: float) -> PackedVector2Array: var a := r.position; var b := r.end; return PackedVector2Array([Vector2(a.x - e, a.y + h), Vector2(a.x + h * .75, a.y - e), Vector2(b.x - h * .75, a.y - e), Vector2(b.x + e, a.y + h), Vector2(b.x - h * .75, b.y + e), Vector2(a.x + h * .75, b.y + e)])
	var o: Color = [Color(1, 1, 1, .97), Color(1, .90, .58), Color(1, 1, 1, .20)][art]; var u: Color = [Color(.80, .84, 1, .97), Color(.95, .66, .26), Color(.5, .55, 1, .16)][art]; if hv: o = o.lerp(Color.WHITE, .6); u = u.lerp(Color.WHITE, .35)
	if not an: o.a *= .35; u.a *= .35
	var pk: PackedVector2Array = P.call(0.0); C.draw_polygon(pk, PackedColorArray([o.lerp(u, .5), o, o, o.lerp(u, .5), u, u])); var ra: PackedVector2Array = P.call(4.0); ra.append(ra[0]); C.draw_polyline(ra, Color(1, .88, .58, .9 if an else .3) if art != 2 else Color(1, 1, 1, .6), 1.6, true)
	var gr := g if g > 0 else int(r.size.y * .44); var fa := DU if art != 2 else Color.WHITE; if not an: fa = Color(1, 1, 1, .55)
	if kosten == "": txt(r.get_center() + Vector2(0, gr * .36), s, gr, fa, 1, 0 if art != 2 else 4)
	else: var w := schrift().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x; var w2 := schrift().get_string_size(kosten, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x; var x := r.get_center().x - (w + w2 + gr * 2.3) / 2; txt(Vector2(x, r.get_center().y + gr * .36), s, gr, fa, 0, 0); kristall(Vector2(x + w + gr * 1.35, r.get_center().y), gr * .62, Color(.45, .62, 1, 1.0 if an else .5)); txt(Vector2(x + w + gr * 2.3, r.get_center().y + gr * .36), kosten, gr, fa, 0, 0)
	if hv: kristall(Vector2(r.position.x - 4, r.get_center().y), 11, Color(1, .84, .42), 4, t); kristall(Vector2(r.end.x + 4, r.get_center().y), 11, Color(1, .84, .42), 4, -t)
## shard of light with a find: b half width, h half height
func lichtsplitter(p: Vector2, b: float, h: float, q: Dictionary, z: float, zeit: float) -> void:
	var f: Color = Daten.SELTEN[q.s]; var sp_ := b * .9; var P := PackedVector2Array([p + Vector2(0, -h), p + Vector2(b, -h + sp_), p + Vector2(b, h - sp_), p + Vector2(0, h), p + Vector2(-b, h - sp_), p + Vector2(-b, -h + sp_)])
	if q.s >= 4: for k in 5: var e := (k + 1) * (6.0 if q.s == 4 else 10.0); C.draw_colored_polygon(PackedVector2Array([P[0] + Vector2(0, -e * 1.4), P[1] + Vector2(e, -e * .4), P[2] + Vector2(e, e * .4), P[3] + Vector2(0, e * 1.4), P[4] + Vector2(-e, e * .4), P[5] + Vector2(-e, -e * .4)]), Color(f, .055 * z))
	if q.s == 5: for s: float in [-1.0, 1.0]: C.draw_polygon(PackedVector2Array([p + Vector2(-b * .8, s * h * .7), p + Vector2(b * .8, s * h * .7), p + Vector2(b * .25, s * (h + S.y * .30)), p + Vector2(-b * .25, s * (h + S.y * .30))]), PackedColorArray([Color(f, .30 * z), Color(f, .30 * z), Color(f, 0), Color(f, 0)]))
	var du := f.lerp(Color(.05, .05, .20), .80); du.a = .94 * z; var mi := f.lerp(Color(.10, .09, .32), .42); mi.a = .96 * z
	if q.s == 5: du = Color(.17, .08, .36, .95 * z); mi = Color(.90, .54, .22, .97 * z)
	C.draw_polygon(P, PackedColorArray([du, du, mi, mi, mi, du])); C.draw_colored_polygon(PackedVector2Array([P[0], P[1], P[2], P[3]]), Color(1, 1, 1, .045 * z))
	if q.held:
		var tex := tx("v_" + q.n); var u0 := .5; var ub := .150; var v0 := .03; var v1 := v0 + ub * 2 * (h - sp_ * .5) / b * 1100 / 1200.0; var U := PackedVector2Array(); for x: Vector2 in P: U.append(Vector2(u0 + (x.x - p.x) / b * ub, v0 + (x.y - p.y + h) / (2 * h) * (v1 - v0) * 1.06))
		if tex: C.draw_polygon(P, PackedColorArray([Color(1, 1, 1, z)]), U, tex)
		C.draw_polygon(PackedVector2Array([Vector2(p.x - b, p.y + h * .30), Vector2(p.x + b, p.y + h * .30), P[2], P[3], P[4]]), PackedColorArray([Color(mi, 0), Color(mi, 0), Color(mi, .97 * z), Color(mi, .97 * z), Color(mi, .97 * z)]))
	else: var g := h * .98; C.draw_set_transform(p + Vector2(0, -h * .21 + sin(zeit * 1.4 + p.x) * 3), -PI / 4 + .10, Vector2.ONE); bild("w_" + q.n, Rect2(-g / 2, -g / 2, g, g), Color(1, 1, 1, z)); C.draw_set_transform(Vector2.ZERO)
	var R := P.duplicate(); R.append(P[0]); C.draw_polyline(R, Color(f.lerp(Color.WHITE, .35), z), 2.2 if q.s < 5 else 3.2, true); C.draw_line(P[5], P[5].lerp(P[4], .35), Color(1, 1, 1, .8 * z), 2.2, true); C.draw_line(P[5], P[0], Color(1, 1, 1, .8 * z), 2.2, true)
	var zz := [0.0, -5.0, 3.0, -4.0, 2.0]; for k in q.s: kristall(p + Vector2((k - (q.s - 1) / 2.0) * b * .37, h * .62 + zz[k]), b * .23, Color(f.lerp(Color(1, .86, .45), .35), z), 4 if q.s < 5 else 8, 0, .3)
	kristall(P[0], b * (.16 if q.s < 5 else .24), Color(f, z), 4, zeit * .6, .4); var na: String = Daten.HELD[q.n].n if q.held else Waffe.D[q.n][0]; var gs := 19; while schrift().get_string_size(na, HORIZONTAL_ALIGNMENT_LEFT, -1, gs).x > b * 1.85 and gs > 12: gs -= 1
	txt(p + Vector2(0, h * .47), na, gs, Color(1, 1, 1, z), 1, 5); if q.neu: txt(P[0] + Vector2(0, -20 if q.s < 5 else -34), "New", 18, Color(1, .90, .60, z), 1, 6)
func balken(r: Rect2, u: float, f: Color, hg := Color(.10, .11, .22, .62), alt := -1.0) -> void:
	feld(r, hg, r.size.y / 2); if alt > u: feld(Rect2(r.position + Vector2(1, 1), Vector2(maxf((r.size.x - 2) * alt, r.size.y - 2), r.size.y - 2)), Color(1, .95, .85, .8), r.size.y / 2)
	if u > .004: feld(Rect2(r.position + Vector2(1, 1), Vector2(maxf((r.size.x - 2) * clampf(u, 0, 1), r.size.y - 2), r.size.y - 2)), f, r.size.y / 2)
func knopf(r: Rect2, s: String, tu: Callable, g := 22, art := 0, an := true) -> void:
	var i := knoepfe.size(); var hv := wahl == i and an; if an: knoepfe.append([r, tu])
	var f := HE if art == 0 else (GO if art == 1 else Color(1, 1, 1, .12)); if hv: f = f.lerp(Color.WHITE, .7) if art != 2 else Color(1, 1, 1, .35)
	if not an: f.a *= .45
	feld(r.grow(2 if hv else 0), f, r.size.y / 2, GO if art != 1 else HE, 2, 6 if hv else 3); txt(r.get_center() + Vector2(0, g * .36), s, g, DU if art != 2 else Color.WHITE, 1, 0 if art != 2 else 4); if hv: stern(Vector2(r.position.x + 18, r.get_center().y), 8, GO if art != 1 else HE)
func dreh(p: Vector2, g := 90.0, f := Color(1, 1, 1, .1), z := 1.0) -> void:
	for i in 3: C.draw_arc(p, g * (1 - i * .16), t * .1 * z + i, t * .1 * z + i + TAU * (.8 - i * .14), 48, f, 1.5, true)
	stern(p, g * .7, f, .2, 8, t * .05 * z)
func preis(p: Vector2, a: String, n: String, g := 22, f := Color.WHITE, rechts := false) -> void: var w := schrift().get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; var x := p.x - (w + g * 1.5 if rechts else 0.0); bild("i_" + a, Rect2(x, p.y - g * 1.02, g * 1.3, g * 1.3)); txt(Vector2(x + g * 1.5, p.y), n, g, f, 0, 4 if f.v > .8 else 0)
# ------------------------------------------------------------ Painting
func _male() -> void:
	knoepfe = []
	if foto: return
	match modus:
		"laden": _laden()
		"titel": _titel()
		"spiel": _spielbild()
		"intro": _introbild()
		"rede": _redebild()
		"menue": _menue()
		"niederlage": _niederlage()
		"ruf": if ruf: ruf.male(self)
	if _rt > 0: C.draw_rect(Rect2(Vector2.ZERO, S), Color(_rf, smoothstep(.25, 1.0, _rt)))
	if blende > 0: C.draw_rect(Rect2(Vector2.ZERO, S), Color(.95, .97, 1, blende))
func _laden() -> void:
	C.draw_rect(Rect2(Vector2.ZERO, S), Color(.93, .95, 1)); var m := S / 2; dreh(m - Vector2(0, 40), 130, Color(.45, .55, .85, .35)); stern(m - Vector2(0, 40), 44, Color(.95, .78, .42), .34, 4, t * .5); txt(m + Vector2(0, 150), "STERNENWIND", 34, DU, 1, 0); balken(Rect2(m.x - 170, m.y + 180, 340, 8), lade_p, BL, Color(.5, .55, .8, .25))
func _titel() -> void:
	var a := smoothstep(.2, 1.6, t); var m := Vector2(S.x * .5, S.y * .30); C.draw_rect(Rect2(0, 0, S.x, S.y), Color(.10, .08, .24, .12)); dreh(m - Vector2(0, 14), 190, Color(1, 1, 1, .22 * a)); txt(m + Vector2(0, 32), "STERNENWIND", 104, Color(1, 1, 1, a), 1, 12); var w := 372.0 * a; for s: float in [-1.0, 1.0]: C.draw_line(m + Vector2(s * 30, 74), m + Vector2(s * w, 74), Color(1, .88, .6, a), 2, true)
	stern(m + Vector2(0, 74), 13, Color(1, .88, .6, a)); txt(m + Vector2(0, 116), "Follow the wind to the stars", 23, Color(1, 1, 1, a * .95), 1, 6, "Bold"); if t < .8: return
	if t_wahl == "": _karten(m)
	else:
		var y := S.y * .56; var L := []; if Daten.gibt_es(): L.append(["Continue", func() -> void: Daten.laden(); sp.beginne()])
		L.append(["New game", _neu]); L.append(["Back", func() -> void: t_wahl = ""; neu_frage = false; sp.ton.ui("zurueck")]); var ti := t_wahl == "tier"; txt(Vector2(m.x, y - 30), "You are playing as an animal" if ti else "You are playing as a human", 26, Color(1, .92, .7), 1, 6)
		for k: Array in ([["fenja", -1.0, 420.0]] if ti else [["kaya", -1.0, 420.0]]): var gr := Vector2(550, 600) * (S.y / 900.0); bild("v_" + k[0], Rect2(Vector2(m.x + k[1] * k[2] - gr.x / 2, S.y * .97 - gr.y), gr))
		for i in L.size():
			var s: String = L[i][0]; if s == "New game" and neu_frage: s = "Delete saved game?"
			knopf(Rect2(m.x - 160, y + i * 66, 320, 52), s, L[i][1], 23, 1 if i == 0 else 0)
	txt(Vector2(S.x - 24, S.y - 20), "Built entirely from code", 15, Color(1, 1, 1, .8), 2, 4, "Bold")
## choose first, then play: human or animal, each mode with its own saved game
var t_wahl := ""; var _staende := {}; var _kz := [0.0, 0.0]
func _karten(m: Vector2) -> void:
	if _staende.is_empty(): _staende = {"mensch": Daten.stand("mensch"), "tier": Daten.stand("tier")}
	var g := Vector2(400, 408) * (S.y / 900.0); var y := S.y * .505; txt(Vector2(m.x, y - 16), "Who do you want to be?", 27, Color(1, .93, .72), 1, 6)
	for i in 2:
		var w: String = ["mensch", "tier"][i]; var r := Rect2(m.x + (-g.x - 22 if i == 0 else 22.0), y, g.x, g.y); var k := knoepfe.size(); knoepfe.append([r, func() -> void: _waehle(w)]); _kz[i] = lerpf(_kz[i], 1.0 if wahl == k else 0.0, .18); var z: float = _kz[i]; r = r.grow(8 * z); var f: Color = [Color(.98, .62, .56), Color(.44, .86, .74)][i]
		feld(r, f.lerp(Color(.16, .17, .36), .62 - .22 * z), 28, HE if wahl == k else Color(1, 1, 1, .45), 3 if wahl == k else 1, 16); var c := r.position + Vector2(r.size.x * .5, r.size.y * .42); dreh(c, 120 + 14 * z, Color(1, 1, 1, .16 + .14 * z)); var h := r.size.y * .99; bild(["v_kaya", "v_fenja"][i], Rect2(c.x - h * .458, r.position.y - 26 - 8 * z, h * .917, h))
		var u := r.end.y - 84; C.draw_rect(Rect2(r.position.x + 2, u, r.size.x - 4, 56), Color(.10, .10, .24, .72)); txt(Vector2(r.get_center().x, u + 30), ["Human", "Animal"][i], 32, Color.WHITE, 1, 6); txt(Vector2(r.get_center().x, u + 50), ["You start with Kaya, nine more are waiting", "You start with Fenja, three more are waiting"][i], 15, Color(1, 1, 1, .92), 1, 0, "Bold"); var st: int = _staende[w]; txt(Vector2(r.get_center().x, r.end.y - 9), "Saved game: level %d" % st if st else "No saved game yet", 14, Color(1, .92, .7), 1, 4, "Bold")
	knopf(Rect2(26, S.y - 66, 150, 42), "Quit", func() -> void: get_tree().quit(), 18)
func _waehle(w: String) -> void: Daten.waehle(w); t_wahl = w; wahl = -1; neu_frage = false; sp.ton.ui("menue"); if not Daten.gibt_es(): _neu()
func _introbild() -> void:
	C.draw_rect(Rect2(Vector2.ZERO, S), Color(.06, .06, .18, .82)); if _intro.is_empty(): return
	var a := smoothstep(0, .8, t); dreh(S / 2, 210, Color(1, .9, .6, .10)); txt(Vector2(S.x / 2, S.y / 2), _intro[0], 30, Color(1, 1, 1, a), 1, 6, "Bold"); if t > 1.2: stern(Vector2(S.x / 2, S.y * .62), 9 + 2 * sin(t * 4), Color(1, .86, .5))
func _niederlage() -> void:
	C.draw_rect(Rect2(Vector2.ZERO, S), Color(.08, .06, .18, minf(t, .74))); txt(S / 2 - Vector2(0, 40), "The stars are waiting for you", 46, Color.WHITE, 1, 8); knopf(Rect2(S.x / 2 - 170, S.y / 2 + 30, 340, 56), "Wake up at the wind pillar", func() -> void: gehe("spiel"); sp.erwache(); sp.ton.musik("welt"); blende = 1.0, 21, 1)
func _redebild() -> void:
	var h := 212.0; var r := Rect2(S.x * .5 - 520, S.y - h - 40, 1040, h); C.draw_rect(Rect2(0, S.y - 330, S.x, 330), Color(.08, .08, .2, .22)); feld(r, Color(HE, .96), 26, GO, 2, 14); var n: String = {"bram": "Bram", "mei": "Mei"}[rd.wer]; feld(Rect2(r.position.x + 34, r.position.y - 24, 190, 46), DU, 23, GO, 2); txt(Vector2(r.position.x + 129, r.position.y + 8), n, 24, HE, 1, 0)
	absatz(r.position + Vector2(44, 48), rd.L[rd.i], 940, 25, DU, "Semibold", int(rd.z)); var ende: bool = rd.z >= rd.L[rd.i].length()
	if ende and rd.i == rd.L.size() - 1 and rd.w.size():
		for i in rd.w.size(): knopf(Rect2(r.position.x + 44 + i * 316, r.end.y - 66, 300, 46), rd.w[i][0], rd.w[i][1], 19)
	elif ende: stern(Vector2(r.end.x - 40, r.end.y - 34 + 3 * sin(t * 5)), 10, GO)
func _p2(p: Vector3) -> Vector2: return sp.kam.unproject_position(p)
func _spielbild() -> void:
	var h := sp.held; if not h.fig: return
	if _treff > 0: for i in 12: C.draw_rect(Rect2(Vector2.ONE * i * 8, S - Vector2.ONE * i * 16), Color(1, .22, .25, _treff * .035 * (12 - i)), false, 8)
	if h.anteil() < .28 and h.zu != "tot": for i in 10: C.draw_rect(Rect2(Vector2.ONE * i * 8, S - Vector2.ONE * i * 16), Color(1, .2, .3, (.022 + .012 * sin(t * 5)) * (10 - i)), false, 8)
	if _sch[1] > 0: _schnittbild(); return
	_gegnerbalken(h); _marken(h); _ausdauer(h); _team(h); _kraefte(h)
	var u := h.anteil(); _lp[h.wer] = maxf(lerpf(_lp.get(h.wer, 1.0), u, .06), u); var mx: float = h.w().lp; var r := Rect2(S.x / 2 - 190, S.y - 52, 380, 17); balken(r, u, Color(.52, .86, .46) if u > .28 else Color(1, .42, .38), Color(.10, .11, .22, .62), _lp[h.wer]); txt(Vector2(S.x / 2, S.y - 38), "%d / %d" % [int(u * mx), int(mx)], 15, Color.WHITE, 1, 4); txt(Vector2(r.position.x - 12, S.y - 36), "Lv. %d" % Daten.S.rang, 19, Color.WHITE, 2, 5)
	balken(Rect2(r.position.x, S.y - 30, 380, 5), Daten.S.xp / float(Daten.xp_bis(int(Daten.S.rang))), Color(1, .84, .46)); preis(Vector2(r.end.x + 16, S.y - 35), "essen", str(int(Daten.S.essen)), 18); if h.staerke_t > 0: stern(Vector2(r.position.x + 8, S.y - 66), 8, Color(1, .6, .4)); txt(Vector2(r.position.x + 22, S.y - 60), "Strength", 15, Color(1, .85, .7), 0, 4)
	if h.schild > 0: balken(Rect2(r.position.x, S.y - 60, 380 * minf(h.schild / mx, 1), 5), 1, Color(.6, 1, .9))
	if sp.dinge.leih_t > 0: bild("e_" + sp.dinge.leih, Rect2(S.x / 2 - 14, S.y - 92, 28, 28)); C.draw_arc(Vector2(S.x / 2, S.y - 78), 18, -PI / 2, -PI / 2 + TAU * sp.dinge.leih_t / 14, 32, Daten.FARBE[sp.dinge.leih], 3, true)
	var mm := mini.position + mini.size / 2; for k: Array in [["N", 0.0]]: feld(Rect2(mm.x - 12, mm.y - 95, 24, 24), DU, 12, GO, 2); txt(Vector2(mm.x, mm.y - 77), k[0], 15, HE, 1, 0)
	_minimarken(h, mm); _auftragbild()
	if boss and is_instance_valid(boss) and boss.zu != "ruhe": _bossbalken()
	var n := sp.dinge.nah; if n: var q := S / 2 + Vector2(110, 40); var s: String = n.text; var w := schrift("Bold").get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x; feld(Rect2(q.x, q.y, w + 74, 42), Color(.12, .13, .26, .72), 21, Color(1, 1, 1, .35), 1); feld(Rect2(q.x + 7, q.y + 6, 30, 30), HE, 8); txt(q + Vector2(22, 28), "F", 19, DU, 1, 0); txt(q + Vector2(50, 28), s, 21, Color.WHITE, 0, 0, "Bold")
	if h.zielt:
		var c := S / 2; for i in 4: var v := Vector2.RIGHT.rotated(i * PI / 2 + PI / 4); C.draw_line(c + v * (10 + 16 * (1 - h.spann)), c + v * (20 + 16 * (1 - h.spann)), Color.WHITE, 3, true)
		C.draw_circle(c, 3, Color.WHITE); C.draw_arc(c, 34, -PI / 2, -PI / 2 + TAU * h.spann, 40, Daten.FARBE[h.el()], 4, true)
	if uhr > 0: txt(Vector2(S.x / 2, 130), "%.1f" % uhr, 46, Color(1, .92, .6) if uhr > 6 else Color(1, .5, .4), 1, 8)
	for i in _hin.size(): var a: float = clampf(_hin[i][1] * 2, 0, 1); var s: String = _hin[i][0]; var w := schrift("Bold").get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x; var y := S.y * .74 - (_hin.size() - 1 - i) * 46; feld(Rect2(S.x / 2 - w / 2 - 30, y - 28, w + 60, 40), Color(.12, .13, .26, .62 * a), 20); txt(Vector2(S.x / 2, y), s, 22, Color(1, 1, 1, a), 1, 0, "Bold")
	for i in _gew.size(): var g: Array = _gew[i]; var a: float = clampf(g[2] * 2, 0, 1); var y := S.y * .46 + i * 42; feld(Rect2(28, y, 210, 36), Color(.12, .13, .26, .5 * a), 18); bild("i_" + g[0], Rect2(36, y + 3, 30, 30), Color(1, 1, 1, a)); txt(Vector2(76, y + 25), "%s  +%d" % [{"licht": "Starlight", "taler": "Coins", "essen": "Berry cake", "beere": "Glowberry"}[g[0]], g[1]], 18, Color(1, 1, 1, a), 0, 0, "Bold")
	if _geb[1] > 0:
		var a := clampf(_geb[1], 0, 1) * clampf((4.0 - _geb[1]) * 2, 0, 1); var c := Vector2(S.x / 2, S.y * .22); txt(c, _geb[0], 52, Color(1, 1, 1, a), 1, 10); for s: float in [-1.0, 1.0]: C.draw_line(c + Vector2(s * 18, 26), c + Vector2(s * 180, 26), Color(1, .9, .65, a), 2, true)
		stern(c + Vector2(0, 26), 9, Color(1, .9, .65, a))
	_ereignisse()
func _ereignisse() -> void:
	var c := Vector2(S.x / 2, S.y * .30)
	if _bn[2] > 0: var a := clampf(_bn[2], 0, 1) * clampf((3.5 - _bn[2]) * 3, 0, 1); C.draw_rect(Rect2(0, S.y * .5 - 70, S.x, 150), Color(.08, .06, .18, .5 * a)); txt(Vector2(S.x / 2, S.y * .5 + 12), _bn[0], 68, Color(1, .95, .85, a), 1, 12); txt(Vector2(S.x / 2, S.y * .5 + 52), _bn[1], 24, Color(1, .82, .5, a), 1, 6, "Bold")
	if _auf > 0: var a := clampf(_auf, 0, 1); dreh(c, 70, Color(1, .9, .6, .35 * a), 6); txt(c + Vector2(0, 14), str(int(Daten.S.rang)), 46, Color(1, .92, .62, a), 1, 9); txt(c + Vector2(0, 62), "Level reached", 26, Color(1, 1, 1, a), 1, 6)
	if _erf[2] > 0 and _auf <= 0 and _sieg <= 0: var a := clampf(_erf[2], 0, 1); txt(c, "Quest complete", 24, Color(1, .86, .52, a), 1, 6); txt(c + Vector2(0, 46), _erf[0], 42, Color(1, 1, 1, a), 1, 9)
	if _of[3] > 0 and _sieg <= 0:
		var ao := clampf(_of[3], 0, 1) * clampf((5.0 - _of[3]) * 2, 0, 1); var m := Vector2(S.x / 2, S.y * .24); dreh(m + Vector2(0, -6), 96, Color(_of[2], .30 * ao)); txt(m + Vector2(0, 14), _of[0], 50, Color((_of[2] as Color).lerp(Color.WHITE, .55), ao), 1, 10); txt(m + Vector2(0, 50), _of[1], 22, Color(1, 1, 1, ao), 1, 6, "Bold")
	if _erf[1].has("held") and _erf[2] > 0: var r := Rect2(S.x / 2 - 60, c.y + 74, 120, 120); var he: String = Daten.tausch(_erf[1].held); bild("p_" + he, r); txt(c + Vector2(0, 226), Daten.HELD[he].n + (" grows stronger" if _erf[1].get("schon", false) else (" has joined the team" if he in Daten.S.team else " is now with you")), 24, Color.WHITE, 1, 6)
	if _sieg > 0: var a := clampf(_sieg, 0, 1); C.draw_rect(Rect2(0, S.y * .5 - 60, S.x, 120), Color(1, .95, .8, .28 * a)); txt(Vector2(S.x / 2, S.y * .5 + 22), "Defeated", 72, Color(1, 1, 1, a), 1, 12)
	if _spl > 0 and _sieg <= 0: var a := clampf(_spl, 0, 1); var n: int = Daten.S.bosse.filter(func(b: String) -> bool: return b in ["erzmagier", "wolf", "koloss", "glutritter"]).size(); txt(c, "Star shard", 46, Color(1, .94, .72, a), 1, 9); for i in 4: stern(c + Vector2((i - 1.5) * 54, 50), 20, Color(1, .84, .42, a) if i < n else Color(1, 1, 1, .25 * a))
	if _fund[1] > 0: var a := clampf(_fund[1], 0, 1); var d: Array = Waffe.D[_fund[0]]; var r := Rect2(S.x / 2 - 190, S.y * .56, 380, 104); feld(r, Color(.12, .13, .26, .75 * a), 18, Color(Daten.SELTEN[d[2]], a), 2); bild("w_" + _fund[0], Rect2(r.position + Vector2(10, 7), Vector2(90, 90)), Color(1, 1, 1, a)); txt(r.position + Vector2(112, 44), d[0], 26, Color(1, 1, 1, a), 0, 0); sterne(r.position + Vector2(122, 70), d[2], 9)
func _schnittbild() -> void:
	var u: float = 1 - _sch[1] / 1.05; var a := smoothstep(0, .12, u) * smoothstep(1, .88, u); var f: Color = Daten.FARBE[Daten.HELD[_sch[0]].e]; for s: float in [0.0, 1.0]: C.draw_rect(Rect2(0, s * (S.y - 74 * a), S.x, 74 * a), Color(.08, .07, .18, .92))
	var p := Vector2(S.x * .10, S.y * .74); C.draw_line(p + Vector2(0, 16), p + Vector2(520 * smoothstep(0, .3, u), 16), Color(f, a), 4, true); txt(p, Daten.HELD[_sch[0]].q, 62, Color(1, 1, 1, a), 0, 12); txt(p + Vector2(2, 48), Daten.HELD[_sch[0]].n, 26, Color(f.lerp(Color.WHITE, .4), a), 0, 6)
func _gegnerbalken(h: Held) -> void:
	for f: Feind in sp.feinde:
		if f.lp <= 0 or f.boss or f.zu == "ruhe" and f.lp >= f.lpm: continue
		var ab := f.global_position.distance_to(h.global_position); if ab > 38 or sp.kam.is_position_behind(f.kopf()): continue
		var p := _p2(f.kopf()); var b := 78.0 if f.d.h < 2 else 120.0; balken(Rect2(p.x - b / 2, p.y - 6, b, 8), f.lp / f.lpm, Color(1, .40, .38)); if f.schild > 0: balken(Rect2(p.x - b / 2, p.y - 13, b * f.schild / f.schildm, 5), 1, Daten.FARBE[f.e])
		txt(Vector2(p.x - b / 2, p.y - 15), "Lv. %d" % f.lv, 13, Color.WHITE, 0, 4); var x := p.x + b / 2 - 20; if f.aura != "": bild("e_" + f.aura, Rect2(x, p.y - 34, 24, 24)); x -= 26
		if f.weich > 0: txt(Vector2(x + 10, p.y - 16), "weich", 13, Color(.75, .78, 1), 1, 4)
		if sp.fokus == f: C.draw_arc(_p2(f.mitte()), 26 + 2 * sin(t * 6), 0, TAU, 40, Color(1, .92, .6, .9), 2.5, true)
	if sp.fokus and is_instance_valid(sp.fokus) and sp.fokus.boss: C.draw_arc(_p2(sp.fokus.mitte()), 34 + 2 * sin(t * 6), 0, TAU, 40, Color(1, .92, .6, .9), 2.5, true)
func ziel_p(k: String) -> Vector3:
	var q: Array = Daten.S.quest[k]; if q[0] < 0 or q[0] >= Daten.AUFTRAG[k].size(): return Vector3.INF
	var s: Array = Daten.AUFTRAG[k][int(q[0])].s[int(q[1])]; var o: Dictionary = sp.welt.info.orte; var h := sp.held.global_position
	var wo: String = {"boss": Daten.boss_welt(s[1]), "welt": s[1], "lager": s[1]}.get(s[0], "haupt") if s[1] is String else "haupt"
	if k in ["haupt", "tor"] and wo != "" and wo != sp.welt.art or (s[0] == "rede" and sp.welt.art != "haupt"): var w: Dictionary = o.get("tor_" + (wo if sp.welt.art == "haupt" else "haupt"), {}); return Vector3(w.x, w.y + 3.5, w.z) if w else Vector3.INF
	match String(s[0]):
		"gehe": return sp.welt.auf(s[1].x, s[1].y) + Vector3(0, 2.5, 0)
		"rede": return sp.dinge.leute[s[1]].p + Vector3(0, 2.4, 0)
		"boss", "bosse":
			var b := Vector3.INF
			var BO: Dictionary = Daten.hier().boss; for n: String in BO: var a: String = BO[n]; if (s[0] == "boss" and a == s[1]) or (s[0] == "bosse" and not a in Daten.S.bosse and not a in ["titan", "nyxar"] and sp.welt.sperre(o[n].x, o[n].z) < .5): var p := Vector3(o[n].x, o[n].y + 5, o[n].z); if b == Vector3.INF or p.distance_to(h) < b.distance_to(h): b = p
			return b
		"lager":
			var b := Vector3.INF; for i in sp.welt.info.lager.size(): var a: Array = sp.welt.info.lager[i]; if Daten.offen(int(a[3])) and (int(a[3]) == 0 or k != "haupt"): var L: Dictionary = sp.lager.get(i, {}); var p := Vector3(a[0], a[1] + 3, a[2]); if not L.get("leer", false) and (b == Vector3.INF or p.distance_to(h) < b.distance_to(h)): b = p
			return b
		"hoch": return Vector3(40, 60, -240) if sp.welt.art == "haupt" else Vector3.INF
	return Vector3.INF
func _marken(h: Held) -> void:
	for k: String in ["haupt", "mei", "tor"]:
		var z := ziel_p(k); if z == Vector3.INF: continue
		var ab := z.distance_to(h.global_position); if ab < 7: continue
		var f: Color = QF[k]; var p := _p2(z); var hin := sp.kam.is_position_behind(z); if hin: p = S - p; p.y = S.y - 90
		var c := p.clamp(Vector2(90, 110), S - Vector2(90, 120)); if hin and c.y < S.y - 121: c.y = S.y - 120
		if c.x < 430 and c.y > 90 and c.y < 440: c.y = 470 if c.x < 330 else c.y; c.x = maxf(c.x, 90)      # not on top of the minimap and quest text
		stern(c, 17, Color(.12, .12, .26, .65), .5); stern(c, 13, f, .5); txt(c + Vector2(0, 34), "%d m" % int(ab), 15, Color.WHITE, 1, 5)
func _minimarken(h: Held, m: Vector2) -> void:
	var k := 84.0 / 225.3; var M := func(p: Vector3, f: Callable, rand := false) -> void:
		var q := Vector2(p.x - h.global_position.x, p.z - h.global_position.z) * k; if q.length() > 74 and not rand: return
		f.call(m + q.limit_length(74))
	if h.global_position.y < 380:
		for d: Dictionary in sp.dinge.L:
			if d.art == "tor": M.call(d.p, func(q: Vector2) -> void: C.draw_circle(q, 7, Color.WHITE, true, -1, true); C.draw_circle(q, 5.5, Daten.WELTEN[d.nach].farbe if d.offen else Color(.6, .6, .7), true, -1, true))
			elif d.art == "saeule": M.call(d.p, func(q: Vector2) -> void: stern(q, 9, Color(1, 1, 1, .9), .4); stern(q, 7, Color(.3, .72, 1) if d.i in Daten.S.saeulen else Color(.6, .6, .7), .4))
			elif d.art == "raetsel" and not d.geloest: M.call(d.p, func(q: Vector2) -> void: feld(Rect2(q - Vector2(5, 5), Vector2(10, 10)), Color(.62, .5, .95), 3, Color.WHITE, 1))
			elif d.art == "truhe" and d.da and not d.get("zu", false) and d.p.distance_to(h.global_position) < 70: M.call(d.p, func(q: Vector2) -> void: C.draw_circle(q, 6, Color(.1, .1, .25, .55), true, -1, true); kristall(q, 9, Daten.SELTEN[3 + d.stufe]))
		for f: Feind in sp.feinde: if f.lp > 0: M.call(f.global_position, func(q: Vector2) -> void: C.draw_circle(q, 4.0 if not f.boss else 7.0, Color(1, 1, 1, .9), true, -1, true); C.draw_circle(q, 3.0 if not f.boss else 5.5, Color(.95, .30, .32), true, -1, true))
	for q: String in ["mei", "tor", "haupt"]: var z := ziel_p(q); if z != Vector3.INF: M.call(z, func(p: Vector2) -> void: stern(p, 10, DU, .5); stern(p, 8, QF[q], .5), true)
	var w := -sp.kamyaw; C.draw_colored_polygon(PackedVector2Array([m, m + Vector2(-22, -48).rotated(w), m + Vector2(22, -48).rotated(w)]), Color(1, 1, 1, .22)); w = -h.yaw; C.draw_colored_polygon(PackedVector2Array([m + Vector2(0, -11).rotated(w), m + Vector2(8, 8).rotated(w), m + Vector2(0, 4).rotated(w), m + Vector2(-8, 8).rotated(w)]), Color.WHITE); C.draw_polyline(PackedVector2Array([m + Vector2(0, -11).rotated(w), m + Vector2(8, 8).rotated(w), m + Vector2(0, 4).rotated(w), m + Vector2(-8, 8).rotated(w), m + Vector2(0, -11).rotated(w)]), DU, 1.5, true)
	var st := sp.himmel.stunde; txt(m + Vector2(0, 104), "%02d:%02d" % [int(st), int(fmod(st, 1) * 6) * 10], 16, Color.WHITE, 1, 5)
func _auftragbild() -> void:
	var y := 262.0
	for k: String in ["haupt", "tor", "mei", "jagd"]:
		var q: Array = Daten.S.quest[k]; if q[0] < 0 or q[0] >= Daten.AUFTRAG[k].size(): continue
		var a: Dictionary = Daten.AUFTRAG[k][int(q[0])]; var s: Array = a.s[int(q[1])]; stern(Vector2(40, y - 7), 9, QF[k], .5); txt(Vector2(58, y), a.t, 20, Color.WHITE, 0, 5); txt(Vector2(58, y + 23), s[3] + ("  %d/%d" % [q[2], s[2]] if s[2] > 1 and not s[0] in ["gehe"] else ""), 17, Color(1, 1, 1, .95), 0, 5, "Bold"); y += 60
func _ausdauer(h: Held) -> void:
	var m := Daten.ausdauer(); if h.ausd >= m - .5: return
	var p := _p2(h.mitte()) + Vector2(58, -10); var u := h.ausd / m; C.draw_arc(p, 34, -1.1, 1.1, 32, Color(.1, .1, .2, .5), 9, true); var f := Color(1, .86, .36) if u > .25 else Color(1, .45, .38); C.draw_arc(p, 34, 1.1 - 2.2 * u, 1.1, 32, f, 6, true)
func _team(h: Held) -> void:
	for i in 4:
		var n: String = Daten.S.team[i]; if n == "": continue
		var an := n == h.wer; var y := S.y * .30 + i * 78; var x := S.x - 86 - (14 if an else 0); var c := Vector2(x + 30, y + 28); var f: Color = Daten.FARBE[Daten.HELD[n].e]; C.draw_circle(c, 32, Color(1, 1, 1, .92) if an else Color(.12, .13, .26, .55), true, -1, true); C.draw_circle(c, 29, f.lerp(Color(.2, .22, .4), .45), true, -1, true); bild(Daten.kopfbild(n), Rect2(c - Vector2(29, 29), Vector2(58, 58)), Color.WHITE if h.anteil(n) > 0 else Color(.4, .4, .5)); txt(Vector2(x - 14, y + 26), Daten.HELD[n].n, 18, Color.WHITE, 2, 5); balken(Rect2(x - 84, y + 34, 70, 6), h.anteil(n), Color(.55, .88, .48))
		feld(Rect2(S.x - 26, y + 18, 20, 22), Color(.12, .13, .26, .6), 5); txt(Vector2(S.x - 16, y + 34), str(i + 1), 14, Color.WHITE, 1, 0); if h.energie.get(n, 0.0) >= Daten.HELD[n].en and h.qcd.get(n, 0.0) <= 0: C.draw_arc(c, 34, t * 2, t * 2 + 4.6, 40, f, 3, true)
func _kraefte(h: Held) -> void:
	var d: Dictionary = Daten.HELD[h.wer]; var f: Color = Daten.FARBE[d.e]; var wx := sin(t * 60) * _wack * 14; var a := Vector2(S.x - 188 + wx, S.y - 78); var b := Vector2(S.x - 82 + wx, S.y - 92); var cd: float = h.ecd.get(h.wer, 0.0)
	C.draw_circle(a, 36, Color(.12, .13, .26, .6), true, -1, true); C.draw_arc(a, 36, 0, TAU, 48, Color(1, 1, 1, .75), 2.5, true); bild("s_%s_e" % h.wer, Rect2(a - Vector2(27, 27), Vector2(54, 54)), Color.WHITE if cd <= 0 else Color(1, 1, 1, .35)); if cd > 0: txt(a + Vector2(0, 9), "%.1f" % cd, 24, Color.WHITE, 1, 6); C.draw_arc(a, 36, -PI / 2, -PI / 2 + TAU * (1 - cd / d.cd), 48, f, 4, true)
	var u: float = h.energie.get(h.wer, 0.0) / d.en; var qd: float = h.qcd.get(h.wer, 0.0); var voll := u >= 1 and qd <= 0; C.draw_circle(b, 46, Color(.12, .13, .26, .6), true, -1, true); var P := PackedVector2Array(); var hh := 1 - 2 * clampf(u, 0, 1); for i in 33: var w := lerpf(asin(clampf(hh, -1, 1)), PI - asin(clampf(hh, -1, 1)), i / 32.0); P.append(b + Vector2(cos(w), sin(w)) * 44)
	if u > .03: C.draw_colored_polygon(P, Color(f, .55 if not voll else .95))
	C.draw_arc(b, 46, 0, TAU, 56, Color(1, 1, 1, .85), 3, true); if voll: C.draw_arc(b, 52 + 2 * sin(t * 5), 0, TAU, 56, Color(f, .7), 3, true); for i in 4: stern(b + Vector2.RIGHT.rotated(t + i * PI / 2) * 53, 7, f.lerp(Color.WHITE, .5))
	bild("s_%s_q" % h.wer, Rect2(b - Vector2(35, 35), Vector2(70, 70)), Color.WHITE if voll else Color(1, 1, 1, .6)); if qd > 0: txt(b + Vector2(0, 9), "%.1f" % qd, 26, Color.WHITE, 1, 6)
	for q: Array in [[a + Vector2(0, 54), "E"], [b + Vector2(0, 62), "Q"]]: feld(Rect2(q[0] - Vector2(11, 11), Vector2(22, 22)), HE, 6); txt(q[0] + Vector2(0, 6), q[1], 16, DU, 1, 0)
func _bossbalken() -> void:
	var u := boss.lp / boss.lpm; _blp = maxf(lerpf(_blp, u, .05), u); var r := Rect2(S.x / 2 - 330, 62, 660, 14); txt(Vector2(S.x / 2, 52), "%s   Lv. %d" % [boss.d.n, boss.lv], 25, Color.WHITE, 1, 7); balken(r, u, Color(1, .38, .36), Color(.10, .08, .2, .7), _blp); balken(Rect2(r.position.x + 80, 80, 500, 5), 1.0 - minf(boss.haltung / 100, 1) if boss.zu != "taumel" else 0.0, Color(1, .86, .5)); if boss.schild > 0: balken(Rect2(r.position.x, 56, r.size.x * boss.schild / boss.schildm, 5), 1, Daten.FARBE[boss.e])
	var x := r.end.x + 10; if boss.aura != "": bild("e_" + boss.aura, Rect2(x, 54, 30, 30))
	if boss.zu == "taumel": txt(Vector2(S.x / 2, 106), "Exhausted", 20, Color(1, .88, .5), 1, 6)
# ------------------------------------------------------------ Menu
const TABS := ["Map", "Heroes", "Weapons", "Star Call", "Quests", "Options"]
func _menue() -> void:
	C.draw_rect(Rect2(Vector2.ZERO, S), Color(.10, .11, .24, .74)); dreh(Vector2(S.x * .86, S.y * .8), 330, Color(1, 1, 1, .035))
	if tab == 0: _karte()
	if tab == 3: _rufhg(); C.draw_texture_rect(rufbild.get_texture(), Rect2(Vector2.ZERO, S), false); C.draw_rect(Rect2(Vector2.ZERO, S), Color(.38, .30, .68, clampf(_rb, 0, 1)))
	var x := 28.0; feld(Rect2(16, 14, 6 * 142 + 20, 54), Color(.13, .14, .28, .85), 27, Color(1, 1, 1, .15), 1)
	for i in 6:
		var r := Rect2(x, 19, 136, 44); var n := knoepfe.size(); knoepfe.append([r, func() -> void: tab = i; wahl = -1]); if tab == i or wahl == n: feld(r, HE if tab == i else Color(1, 1, 1, .16), 22)
		txt(r.get_center() + Vector2(0, 7), TABS[i], 19, DU if tab == i else Color.WHITE, 1, 0, "Heavy" if tab == i else "Bold"); x += 142
	preis(Vector2(S.x - 250, 50), "taler", str(int(Daten.S.taler)), 22, Color.WHITE, true); preis(Vector2(S.x - 110, 50), "licht", str(int(Daten.S.licht)), 22, Color.WHITE, true); knopf(Rect2(S.x - 88, 18, 68, 46), "Esc", func() -> void: gehe("spiel"), 17)
	match tab:
		1: _helden()
		2: _waffen()
		3: _rufseite()
		4: _auftraege()
		5: _optionen()
func _kf() -> float: return S.y / float(Welt.N)
func _k2(p: Vector2) -> Vector2: return S / 2 + (p - k_mitte) * _kf() * k_zoom
func _karte() -> void:
	var ha := Welt.HA; k_mitte = k_mitte.clamp(Vector2(-ha, -ha) * .93, Vector2(ha, ha) * .93); var a := _k2(Vector2(-ha, -ha)); var kr := Rect2(a, Vector2.ONE * Welt.N * _kf() * k_zoom); C.draw_rect(Rect2(Vector2.ZERO, S), {"haupt": Color("6fb0e3"), "selun": Color("484895"), "solmar": Color("c37b8f")}[sp.welt.art]); C.draw_texture_rect(tx(kartenbild()), kr, false); if sp.welt.sperrbild: C.draw_texture_rect(sp.welt.sperrbild, kr, false)
	var o: Dictionary = sp.welt.info.orte
	for q: Array in sp.welt.info.regnamen:
		var p := _k2(Vector2(q[1], q[2])); var g := int(q[0]); var fr := Daten.offen(g); txt(p, Daten.hier().region[g], int(24 + 7 * minf(k_zoom, 3)), Color(1, 1, 1, .92 if fr else .75), 1, 9)
		if not fr: stern(p + Vector2(0, 26), 13, Welt.SFARBE[g], .42); stern(p + Vector2(0, 26), 6, Color.WHITE, .42); txt(p + Vector2(0, 60), "Sealed until %s falls" % Daten.DER[Daten.SIEGEL[g]], 15, Color(1, .92, .75), 1, 6, "Bold")
	var fre := func(x: float, z: float) -> bool: return sp.welt.sperre(x, z) < .5
	for k: String in o: if o[k].name != "" and o[k].art != "saeule" and k_zoom > 1.6 and k != "aufwind" and fre.call(o[k].x, o[k].z): txt(_k2(Vector2(o[k].x, o[k].z)) + Vector2(0, 30), o[k].name, 16, Color(1, 1, 1, .95), 1, 5, "Bold")
	for i in sp.welt.info.lager.size(): var q: Array = sp.welt.info.lager[i]; if k_zoom > 1.6 and fre.call(q[0], q[2]): var c := _k2(Vector2(q[0], q[2])); C.draw_colored_polygon(PackedVector2Array([c + Vector2(-8, 7), c + Vector2(0, -8), c + Vector2(8, 7)]), Color(.88, .30, .30) if not i in Daten.S.lager else Color(.75, .7, .7)); C.draw_polyline(PackedVector2Array([c + Vector2(-8, 7), c + Vector2(0, -8), c + Vector2(8, 7), c + Vector2(-8, 7)]), Color.WHITE, 1.5, true)
	for d: Dictionary in sp.dinge.L:
		if d.art == "raetsel" and k_zoom > 1.6 and fre.call(d.p.x, d.p.z): var c := _k2(Vector2(d.p.x, d.p.z)); feld(Rect2(c - Vector2(8, 8), Vector2(16, 16)), Color(.62, .5, .95) if not d.geloest else Color(.7, .72, .78), 4, Color.WHITE, 2)
	var BO: Dictionary = Daten.hier().boss; for k: String in BO: var c := _k2(Vector2(o[k].x, o[k].z)); var tot: bool = BO[k] in Daten.S.bosse; if fre.call(o[k].x, o[k].z): C.draw_circle(c, 15, Color.WHITE, true, -1, true); C.draw_circle(c, 13, Color(.80, .24, .34) if not tot else Color(.6, .62, .7), true, -1, true); bild("m_boss", Rect2(c - Vector2(10, 10), Vector2(20, 20)))
	for d: Dictionary in sp.dinge.L:
		if d.art == "tor": var ct := _k2(Vector2(d.p.x, d.p.z)); var ft: Color = Daten.WELTEN[d.nach].farbe if d.offen else Color(.55, .57, .66); C.draw_circle(ct, 14, Color.WHITE, true, -1, true); C.draw_circle(ct, 11.5, ft, true, -1, true); C.draw_circle(ct, 6, ft.lerp(Color(.1, .08, .25), .7), true, -1, true); stern(ct, 7, Color.WHITE, .4)
		if d.art != "saeule" or not fre.call(d.p.x, d.p.z): continue
		var c := _k2(Vector2(d.p.x, d.p.z)); var an: bool = d.i in Daten.S.saeulen; var n := knoepfe.size(); if an: knoepfe.append([Rect2(c - Vector2(16, 16), Vector2(32, 32)), func() -> void: k_wahl = d])
		stern(c, 19 if wahl == n and an else 16, Color.WHITE, .42); stern(c, 16 if wahl == n and an else 13, Color(.22, .62, 1) if an else Color(.55, .57, .66), .42)
	for k: String in ["mei", "tor", "haupt"]: var z := ziel_p(k); if z != Vector3.INF: var c := _k2(Vector2(z.x, z.z)) - Vector2(0, 22 + 4 * absf(sin(t * 3))); stern(c, 17, DU, .5); stern(c, 14, QF[k], .5)
	var h := sp.held; var m := _k2(Vector2(h.global_position.x, h.global_position.z)); var w := -h.yaw; C.draw_circle(m, 20 + 3 * sin(t * 4), Color(1, 1, 1, .35), true, -1, true); C.draw_colored_polygon(PackedVector2Array([m + Vector2(0, -16).rotated(w), m + Vector2(12, 12).rotated(w), m + Vector2(0, 6).rotated(w), m + Vector2(-12, 12).rotated(w)]), DU)
	if k_wahl: var r := Rect2(S.x - 380, S.y - 200, 340, 150); feld(r, Color(HE, .97), 22, GO, 2, 12); txt(r.position + Vector2(28, 44), k_wahl.name, 27, DU, 0, 0); txt(r.position + Vector2(28, 70), "Wind Pillar", 17, Color(DU, .7), 0, 0, "Bold"); knopf(Rect2(r.position + Vector2(24, 88), Vector2(292, 46)), "Travel here", func() -> void: _reise(k_wahl), 21, 1, sp.kampf <= 0 or sp.boss == null)
	var u: Array = [sp.dinge.L.filter(func(d: Dictionary) -> bool: return d.art == "raetsel" and d.geloest).size(), sp.welt.info.raetsel.size()]; feld(Rect2(28, S.y - 64, 700, 40), Color(.13, .14, .28, .8), 20); txt(Vector2(50, S.y - 37), Daten.hier().n + ":   Puzzles %d/%d   Star buds %d   Star sparks %d/%d   Camps %d/%d" % [u[0], u[1], Daten.S.truhen.size(), Daten.S.funken.size(), sp.welt.info.funken.size(), Daten.S.lager.size(), sp.welt.info.lager.size()], 18, Color.WHITE, 0, 0, "Bold")
func _reise(d: Dictionary) -> void: gehe("spiel"); blende = 1.3; sp.held._zu("boden"); sp.setze(d.p + Vector3(2.4, 0, 2.4) * Vector3(1, 0, 1) + Vector3(0, sp.welt.h(d.p.x + 2.4, d.p.z + 2.4) - d.p.y, 0)); sp.ton.spiele("saeule", d.p); sp.held.schutz = 1.5
func _helden() -> void:
	var L := Daten.liste(); if not held_w in L: held_w = sp.held.wer
	for i in L.size(): var n: String = L[i]; var hat: bool = Daten.S.helden.has(n); var r := Rect2(30 + (i % 2) * 118, 96 + (i / 2) * 138, 108, 128); var k := knoepfe.size(); knoepfe.append([r, func() -> void: held_w = n]); var f: Color = Daten.SELTEN[Daten.HELD[n].s]; feld(r.grow(3 if wahl == k else 0), f.lerp(Color(.25, .26, .45), .45) if hat else Color(.25, .26, .4, .6), 16, HE if held_w == n else Color(1, 1, 1, .2), 3 if held_w == n else 1); bild(Daten.kopfbild(n), Rect2(r.position + Vector2(4, 2), Vector2(100, 100)), Color.WHITE if hat else Color(.12, .12, .22, .75)); txt(Vector2(r.get_center().x, r.end.y - 9), Daten.HELD[n].n if hat else "Unknown", 16, Color.WHITE, 1, 4)
	var d: Dictionary = Daten.HELD[held_w]; var hat: bool = Daten.S.helden.has(held_w); var f: Color = Daten.FARBE[d.e]; var c := Vector2(S.x * .44, S.y * .54); dreh(c, 290, Color(f, .30)); bild(Daten.vollbild(held_w), Rect2(c - Vector2(366, 400), Vector2(733, 800)), Color.WHITE if hat else Color(.08, .08, .18, .9)); var x := S.x - 610.0; var y := 128.0
	bild("e_" + d.e, Rect2(x, y - 34, 44, 44)); txt(Vector2(x + 56, y), d.n, 50, Color.WHITE, 0, 8); sterne(Vector2(x + 12, y + 32), d.s, 10); txt(Vector2(x + 140, y + 38), "%s, %s" % [Daten.ENAME[d.e], Daten.KLASSE[d.w]], 19, Color(1, 1, 1, .9), 0, 4, "Bold"); y += 74; txt(Vector2(x, y), d.t, 19, Color(1, .93, .75), 0, 4, "Bold")
	if not hat: txt(Vector2(x, y + 60), "Can be found through the Star Call" if held_w != Daten.tausch("riku") else "Joins you in the village", 22, Color.WHITE, 0, 4); return
	var w := Daten.werte(held_w); y += 22; var W := [["Health", str(int(w.lp))], ["Attack", str(int(w.an))], ["Critical", "%d %%" % int(w.krit * 100)], ["Star sign", "%d / 6" % int(Daten.S.helden[held_w].st)]]; for i in 4: var r := Rect2(x + (i % 2) * 288, y + (i / 2) * 46, 278, 40); feld(r, Color(1, 1, 1, .10), 12); txt(r.position + Vector2(16, 27), W[i][0], 18, Color(1, 1, 1, .85), 0, 0, "Bold"); txt(Vector2(r.end.x - 16, r.position.y + 28), W[i][1], 20, Color.WHITE, 2, 0)
	y += 108; for q: Array in [["e", d.f, d.ft], ["q", d.q, d.qt]]: C.draw_circle(Vector2(x + 32, y + 36), 32, Color(f, .35), true, -1, true); bild("s_%s_%s" % [held_w, q[0]], Rect2(x + 4, y + 8, 56, 56)); txt(Vector2(x + 80, y + 26), q[1], 23, Color.WHITE, 0, 0); absatz(Vector2(x + 80, y + 34), q[2], 480, 18, Color(1, 1, 1, .88)); y += 92
	var wa: String = Daten.S.helden[held_w].wa; var r := Rect2(x, y, 566, 76); var k := knoepfe.size(); knoepfe.append([r, func() -> void: waff_w = wa; tab = 2]); feld(r, Color(1, 1, 1, .20 if wahl == k else .10), 16, Daten.SELTEN[Waffe.D[wa][2]], 2); bild("w_" + wa, Rect2(x + 8, y + 4, 68, 68)); txt(Vector2(x + 90, y + 34), Waffe.D[wa][0], 22, Color.WHITE, 0, 0); txt(Vector2(x + 90, y + 58), "Level %d" % int(Daten.S.waffen[wa].lv), 17, Color(1, 1, 1, .85), 0, 0, "Bold"); txt(Vector2(r.end.x - 18, y + 46), "Change weapon", 17, Color(1, .9, .65), 2, 0, "Bold"); y += 98
	var i0: int = Daten.S.team.find(held_w); txt(Vector2(x, y + 24), "Team slot", 19, Color.WHITE, 0, 0, "Bold")
	for i in 4:
		var n: String = Daten.S.team[i]; var b := Rect2(x + 160 + i * 74, y - 12, 62, 62); var kk := knoepfe.size(); knoepfe.append([b, func() -> void: _platz(i)]); feld(b, Color(1, 1, 1, .28 if wahl == kk else .12), 31, Color(f, 1) if i == i0 else Color(1, 1, 1, .3), 3 if i == i0 else 1); if n != "": bild(Daten.kopfbild(n), b.grow(-3))
		else: txt(b.get_center() + Vector2(0, 8), str(i + 1), 22, Color(1, 1, 1, .6), 1, 0)
	var sk := Daten.skin(held_w); var j := 0; var AL := [""] + Daten.skins(held_w)
	if AL.size() < 2: return
	y += 76; txt(Vector2(x, y + 24), "Look", 19, Color.WHITE, 0, 0, "Bold")
	for s: String in AL:
		var b := Rect2(x + 160 + j * 74, y - 12, 62, 62); var kk := knoepfe.size(); knoepfe.append([b, func() -> void: _zieh_an(s)]); feld(b, Color(1, 1, 1, .28 if wahl == kk else .12), 31, HE if s == sk else Color(1, 1, 1, .3), 3 if s == sk else 1); bild("p_" + (s if s != "" else held_w), b.grow(-3)); j += 1
	txt(Vector2(x + 176 + j * 74, y + 26), Daten.SKIN[sk].n if sk != "" else "Original", 19, HE, 0, 0, "Bold")
func _zieh_an(s: String) -> void:
	if Daten.skin(held_w) == s: return
	if sp.kampf > 0: hinweis("Not during combat"); return
	sp.held.kleide(held_w, s); Daten.speichern()
func _platz(i: int) -> void:
	var a: int = Daten.S.team.find(held_w); var alt: String = Daten.S.team[i]; if sp.kampf > 0: hinweis("Not during combat"); return
	if a == i:
		if Daten.S.team.filter(func(n: String) -> bool: return n != "").size() > 1: Daten.S.team[i] = ""
	else: Daten.S.team[i] = held_w; if a >= 0: Daten.S.team[a] = alt
	if not sp.held.wer in Daten.S.team: for n: String in Daten.S.team: if n != "": sp.held.hole(n); sp.held.werde(n, true); break
	for n: String in Daten.S.team: if n != "": sp.held.hole(n)
	Daten.S.aktiv = Daten.S.team.find(sp.held.wer)
func _waffen() -> void:
	if not held_w in Daten.liste(): held_w = sp.held.wer
	var kl: String = Daten.HELD[held_w].w; var L := Daten.waffen(); if not waff_w in L: waff_w = ""
	L.sort_custom(func(a: String, b: String) -> bool: return [int(Waffe.D[b][1] == kl), Waffe.D[b][2]] < [int(Waffe.D[a][1] == kl), Waffe.D[a][2]]); if waff_w == "": waff_w = Daten.S.helden[held_w].wa
	for i in L.size(): var n: String = L[i]; var hat: bool = Daten.S.waffen.has(n); var r := Rect2(30 + (i % 4) * 158, 100 + (i / 4) * 178, 146, 166); var k := knoepfe.size(); knoepfe.append([r, func() -> void: waff_w = n]); var f: Color = Daten.SELTEN[Waffe.D[n][2]]; feld(r.grow(3 if wahl == k else 0), f.lerp(Color(.25, .26, .45), .5) if hat else Color(.25, .26, .4, .5), 16, HE if waff_w == n else Color(1, 1, 1, .2), 3 if waff_w == n else 1); bild("w_" + n, Rect2(r.position + Vector2(18, 4), Vector2(110, 110)), Color.WHITE if hat else Color(.1, .1, .2, .7)); txt(Vector2(r.get_center().x, r.end.y - 30), Waffe.D[n][0], 16, Color.WHITE, 1, 4); sterne(Vector2(r.get_center().x, r.end.y - 14), Waffe.D[n][2], 6, true)
	var d: Array = Waffe.D[waff_w]; var x := 700.0; var f: Color = Daten.SELTEN[d[2]]; var c := Vector2(x + 170, 380); dreh(c, 170, Color(f, .4)); bild("w_" + waff_w, Rect2(c - Vector2(200, 200), Vector2(400, 400)), Color.WHITE if Daten.S.waffen.has(waff_w) else Color(.08, .08, .18, .9)); x = 1080; txt(Vector2(x, 160), d[0], 44, Color.WHITE, 0, 8); sterne(Vector2(x + 12, 190), d[2], 11); txt(Vector2(x + 150, 197), Daten.KLASSE[d[1]], 19, Color(1, 1, 1, .9), 0, 4, "Bold"); absatz(Vector2(x, 216), d[6], 470, 20, Color(1, .93, .75))
	if not Daten.S.waffen.has(waff_w): txt(Vector2(x, 320), "Not found yet", 22, Color.WHITE, 0, 4); return
	var z: Dictionary = Daten.S.waffen[waff_w]; var an: float = d[3] * (1.0 + .11 * (z.lv - 1)); var Z := [["Attack", str(int(an))], [{"krit": "Critical", "tempo": "Speed", "element": "Elemental power", "wucht": "Force", "leben": "Health"}[d[4]], "+%d %%" % int(d[5] * (1.0 + .25 * (z.st - 1)) * 100)], ["Level", "%d / 20" % int(z.lv)], ["Tempering", "%d / 5" % int(z.st)]]
	for i in 4: var r := Rect2(x, 280 + i * 48, 460, 42); feld(r, Color(1, 1, 1, .10), 12); txt(r.position + Vector2(16, 28), Z[i][0], 19, Color(1, 1, 1, .85), 0, 0, "Bold"); txt(Vector2(r.end.x - 16, r.position.y + 29), Z[i][1], 21, Color.WHITE, 2, 0)
	var ko := int(120 * pow(z.lv, 1.35)); var geht: bool = z.lv < 20 and Daten.S.taler >= ko; knopf(Rect2(x, 496, 460, 54), "Forge: %d coins" % ko if z.lv < 20 else "Highest level", func() -> void: Daten.S.taler -= ko; z.lv += 1; sp.ton.ui("schmied"), 21, 1, geht)
	var y := 580.0; txt(Vector2(x, y), "Equip", 19, Color.WHITE, 0, 0, "Bold"); var j := 0
	for n: String in Daten.S.helden: if Daten.HELD[n].w == d[1]: var tr: bool = Daten.S.helden[n].wa == waff_w; var b := Rect2(x + j * 84, y + 18, 72, 72); var k := knoepfe.size(); knoepfe.append([b, func() -> void: _trage(n)]); feld(b, Color(1, 1, 1, .28 if wahl == k else .12), 36, Color(1, .85, .5) if tr else Color(1, 1, 1, .3), 4 if tr else 1); bild(Daten.kopfbild(n), b.grow(-4)); j += 1
	if j == 0: txt(Vector2(x, y + 40), "Nobody fights with this weapon yet.", 18, Color(1, 1, 1, .8), 0, 0, "Bold")
func _trage(n: String) -> void:
	var alt: String = Daten.S.helden[n].wa; for m: String in Daten.S.helden: if m != n and Daten.S.helden[m].wa == waff_w: Daten.S.helden[m].wa = alt; sp.held.bewaffne(m)
	Daten.S.helden[n].wa = waff_w; sp.held.bewaffne(n)
var rufbild: SubViewport; var _rk := []; var _rb := 0.0   # soft fade-in, the first frame would be black otherwise
func _rufhg() -> void:
	if rufbild: return
	_rb = 1.25; rufbild = SubViewport.new(); rufbild.own_world_3d = true; rufbild.size = Vector2i(S * .9); rufbild.msaa_3d = Viewport.MSAA_4X; add_child(rufbild); rufbild.process_mode = Node.PROCESS_MODE_ALWAYS; var k := Camera3D.new(); k.fov = 40; rufbild.add_child(k); k.position = Vector3(0, .1, 5.2); var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; e.glow_enabled = true; e.glow_intensity = .55; e.glow_bloom = .05; e.glow_hdr_threshold = 1.0; e.tonemap_mode = Environment.TONE_MAPPER_LINEAR; we.environment = e; rufbild.add_child(we)
	var g := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(17.8, 10) * 1.05; g.mesh = qm; g.position = Vector3(0, .1, -8); var gm := Fx.mat("ruf", Color(.62, .50, 1)); gm.set_shader_parameter("farbe2", Color(.12, .30, .85)); gm.set_shader_parameter("zacken", 8.0); gm.set_shader_parameter("licht", .7); g.material_override = gm; rufbild.add_child(g); _rk = []
	for q: Array in [[5, Vector3(0, .12, 0), 1.0], [4, Vector3(-1.05, -.92, -1.2), .24], [4, Vector3(1.55, .98, -1.4), .22], [3, Vector3(1.22, -.80, -.6), .15], [3, Vector3(-1.32, .98, -.8), .15], [3, Vector3(1.75, .1, -1.8), .12], [3, Vector3(-1.72, .05, -2.0), .13]]: var s := Kristall.neu(q[0]); s.position = q[1]; s.scale = Vector3.ONE * float(q[2]); s.schein.scale = Vector3.ONE * (6.5 if q[0] == 5 else 4.5); s.sm.set_shader_parameter("st", .8 if q[0] == 5 else .55); s.sm.set_shader_parameter("strahl", .9 if q[0] == 5 else .1); rufbild.add_child(s); _rk.append([s, q[1]])
func _rufleben(dt: float) -> void:
	if rufbild == null: return
	if modus != "menue" or tab != 3: rufbild.queue_free(); rufbild = null; _rk = []; return
	_rb = maxf(0, _rb - dt * 3.5)
	for i in _rk.size(): var s: Kristall = _rk[i][0]; s.drehe(dt, .55 if i == 0 else 1.1 + .2 * i); s.position = _rk[i][1] + Vector3(0, sin(t * .8 + i * 1.7) * .05, 0); if i == 0: s.riss(.10 + .08 * sin(t * 1.3))
## Star Call page
func _rufseite() -> void:
	var x := S.x * .075; var c := Vector2(S.x * .5, S.y * .47); schatten(Rect2(-S.x * .30, -S.y * .12, S.x * .72, S.y * 1.2), .72); schatten(Rect2(S.x * .66, S.y * .02, S.x * .60, S.y * .9), .60)
	txt(Vector2(x, S.y * .235), "Star Call", 78, Color.WHITE, 0, 14); var P := [Vector2(x + 34, S.y * .37), Vector2(x + 74, S.y * .50), Vector2(x + 26, S.y * .63)]; C.draw_polyline(PackedVector2Array(P), Color(1, 1, 1, .45), 1.6, true)
	for k in 3: var s := 5 - k; var q: Vector2 = P[k]; kristall(q, [40, 32, 25][k], Daten.SELTEN[s], [8, 8, 4][k], sin(t * .5 + k) * .12, .8); txt(q + Vector2(62, 4), ["2 %", "14 %", "84 %"][k], 40 - k * 5, Color.WHITE, 0, 8); txt(q + Vector2(62, 30), "%d stars" % s, 18, (Daten.SELTEN[s] as Color).lerp(Color.WHITE, .55), 0, 5, "Bold")
	var gx := S.x * .925; txt(Vector2(gx, S.y * .30), "At the latest", 20, Color(1, 1, 1, .8), 2, 5, "Bold")
	for k in 2: var s := 5 - k; var n: int = 50 - int(Daten.S.ohne5) if k == 0 else 10 - int(Daten.S.ohne4); var m := 50.0 if k == 0 else 10.0; var q := Vector2(gx - 50, S.y * (.39 + k * .165)); var f: Color = Daten.SELTEN[s]; C.draw_arc(q, 50, 0, TAU, 64, Color(1, 1, 1, .16), 5, true); C.draw_arc(q, 50, -PI / 2, -PI / 2 + TAU * maxf(.012, 1.0 - n / m), 64, f, 5, true); kristall(q + Vector2.from_angle(-PI / 2 + TAU * maxf(.012, 1.0 - n / m)) * 50, 14, f, 4, t * .5); txt(q + Vector2(0, 14), str(n), 40, Color.WHITE, 1, 6); txt(q + Vector2(-72, -4), "%d stars" % s, 22, f.lerp(Color.WHITE, .4), 2, 6); txt(q + Vector2(-72, 22), "in %d calls" % n if n > 1 else "in the next call", 17, Color(1, 1, 1, .85), 2, 4, "Bold")
	kristallknopf(Rect2(c.x - 356, S.y * .855, 330, 66), "1 call", "160", func() -> void: rufe(1), 0, Daten.S.licht >= 160); kristallknopf(Rect2(c.x + 26, S.y * .855, 330, 66), "10 calls", "1600", func() -> void: rufe(10), 1, Daten.S.licht >= 1600)
	txt(Vector2(c.x, S.y * .972), "Starlight is only earned by playing, never with real money.", 17, Color(1, 1, 1, .7), 1, 4, "Bold")
func rufe(n: int) -> void: Daten.S.licht -= 160 * n; ruf = Ruf.new(); ruf.process_mode = Node.PROCESS_MODE_ALWAYS; add_child(ruf); move_child(ruf, 0); gehe("ruf"); ruf.los(Ruf.ziehe(n)); Daten.speichern()
func ruf_ende() -> void: ruf.queue_free(); ruf = null; gehe("menue"); tab = 3; sp.ton.musik("welt")
const QF := {"haupt": Color(1, .86, .42), "mei": Color(.55, .85, 1), "tor": Color(.90, .62, 1), "jagd": Color(.78, .80, .92)}
func _auftraege() -> void:
	var y := 110.0
	for k: String in ["haupt", "tor", "mei", "jagd"]:
		var q: Array = Daten.S.quest[k]; txt(Vector2(60, y + 22), {"haupt": "The Road to Aeris", "tor": "The World Gates", "mei": "Mei", "jagd": "Bram's List"}[k], 26, Color(1, .90, .62), 0, 5); y += 40; if q[0] < 0: txt(Vector2(84, y + 22), "Talk to %s in Windheim." % ("Mei" if k == "mei" else "Bram") if k != "tor" else "Two old gates sleep near Windheim. The first one wakes when the Elder Titan falls.", 19, Color(1, 1, 1, .8), 0, 0, "Bold"); y += 56; continue
		for i in Daten.AUFTRAG[k].size():
			var a: Dictionary = Daten.AUFTRAG[k][i]; if i > q[0]: break
			var fe: bool = i < q[0]; if fe and i < q[0] - 1: continue
			feld(Rect2(60, y, 860, 58 if not fe else 38), Color(1, 1, 1, .06 if fe else .14), 14); stern(Vector2(86, y + (29 if not fe else 19)), 9, Color(1, .85, .45) if not fe else Color(1, 1, 1, .4), .5); txt(Vector2(110, y + 25), a.t, 20, Color.WHITE if not fe else Color(1, 1, 1, .6), 0, 0)
			if not fe: var s: Array = a.s[int(q[1])]; txt(Vector2(110, y + 48), s[3] + ("  %d/%d" % [q[2], s[2]] if s[2] > 1 and s[0] != "gehe" else ""), 17, Color(1, 1, 1, .85), 0, 0, "Bold")
			else: txt(Vector2(890, y + 25), "done", 16, Color(1, 1, 1, .6), 2, 0, "Bold")
			y += 68 if not fe else 46
		y += 22
	var x := 990.0; txt(Vector2(x, 132), "Controls", 26, Color(1, .90, .62), 0, 5); var T := [["W A S D", "Walk, climb, swim"], ["Shift", "Sprint"], ["Space", "Jump, glide in the air"], ["Left mouse", "Attack, hold for a combo"], ["Right mouse", "Dodge"], ["Middle mouse", "Aim, lock on to enemy"], ["E", "Skill"], ["Q", "Star power"], ["1 to 4", "Switch hero"], ["F", "Use, talk"], ["R", "Eat cake"], ["X", "Let go"], ["M, C, B, J", "Map, heroes, weapons, quests"]]
	for i in T.size(): var yy := 158 + i * 40; feld(Rect2(x, yy, 132, 32), HE, 9); txt(Vector2(x + 66, yy + 22), T[i][0], 16, DU, 1, 0); txt(Vector2(x + 150, yy + 23), T[i][1], 18, Color.WHITE, 0, 0, "Bold")
## origin and licence texts, as the font and the engine require
static func lizenztext() -> String:
	var g := ""; for q: Dictionary in Engine.get_copyright_info(): if q.name != "Godot Engine": g += "- " + q.name + " (" + ", ".join(q.parts.map(func(x: Dictionary) -> String: return x.license)) + ")\n"
	var L := Engine.get_license_info(); var v := ""; for k: String in L: v += "\n--- " + k + " ---\n" + L[k] + "\n"
	return FileAccess.get_file_as_string("res://LICENSES.txt") + "\n\n=== GODOT ENGINE ===\n\n" + Engine.get_license_text() + "\n\n=== LATO FONT ===\n\n" + FileAccess.get_file_as_string("res://assets/fonts/OFL.txt") + "\n\n=== COMPONENTS OF GODOT ENGINE ===\n\n" + g + "\n\n=== LICENSE TEXTS OF THESE COMPONENTS ===\n" + v
func _lizenzen() -> void:
	var p := PanelContainer.new(); var st := StyleBoxFlat.new(); st.bg_color = Color(.10, .11, .24, .98); st.set_corner_radius_all(18); st.set_content_margin_all(26); p.add_theme_stylebox_override("panel", st); p.position = Vector2(S.x * .16, 70); p.size = Vector2(S.x * .68, S.y - 140); p.process_mode = Node.PROCESS_MODE_ALWAYS; p.name = "Licenses"
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 16); p.add_child(v); var r := RichTextLabel.new(); r.size_flags_vertical = Control.SIZE_EXPAND_FILL; r.add_theme_font_override("normal_font", load("res://assets/fonts/Lato-Semibold.ttf")); r.add_theme_font_size_override("normal_font_size", 18); r.add_theme_color_override("default_color", Color(.93, .94, 1)); r.text = lizenztext(); v.add_child(r)
	var b := Button.new(); b.text = "Close"; b.add_theme_font_override("font", load("res://assets/fonts/Lato-Bold.ttf")); b.add_theme_font_size_override("font_size", 20); b.custom_minimum_size = Vector2(0, 46); b.pressed.connect(p.queue_free); v.add_child(b); C.add_child(p)
func _optionen() -> void:
	var c := S.x / 2; var y := 130.0; var P := [["Music", "musik", [0.0, .35, .7, 1.0], ["off", "quiet", "normal", "loud"]], ["Sounds", "klang", [0.0, .45, .9, 1.4], ["off", "quiet", "normal", "loud"]], ["Mouse speed", "maus", [.6, 1.0, 1.5, 2.1], ["slow", "normal", "fast", "very fast"]], ["Enemies", "haerte", [.55, 1.0, 1.5], ["gentle", "normal", "hard"]], ["Grass", "gras", [.4, .7, 1.0], ["sparse", "medium", "dense"]], ["Shadows", "schatten", [0, 1, 2], ["near", "normal", "far"]], ["Sharpness", "skala", [.67, .85, 1.0], ["fast", "medium", "full"]], ["Camera shake", "beben", [0.0, .5, 1.0], ["off", "low", "normal"]], ["Fullscreen", "voll", [false, true], ["off", "on"]]]
	for p: Array in P:
		txt(Vector2(c - 60, y + 30), p[0], 22, Color.WHITE, 2, 4); for i in p[2].size(): var an: bool = is_equal_approx(float(E[p[1]]), float(p[2][i])); knopf(Rect2(c - 30 + i * 140, y, 130, 42), p[3][i], func() -> void: E[p[1]] = p[2][i]; _einst(), 17, 1 if an else 2)
		y += 56
	knopf(Rect2(c - 110, y + 92, 220, 40), "Licenses", _lizenzen, 17, 2)
	knopf(Rect2(c - 330, y + 26, 310, 54), "Save", func() -> void: Daten.speichern(); hinweis("Saved"); gehe("spiel"), 21); knopf(Rect2(c + 20, y + 26, 310, 54), "To title screen", func() -> void: Daten.speichern(); get_tree().paused = false; Engine.time_scale = 1; Daten.S = {}; get_tree().reload_current_scene(), 21)
