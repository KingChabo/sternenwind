extends Node
## Plays with real input and checks. Usage: main.tscn -- bot <scene> [values]
var was := []; var sp: Spiel; var n := 0; var ok := 0; var fehl := 0; var fps := []
func _ready() -> void:
	for a: StringName in InputMap.get_actions():      # connected wheels and gamepads must not steer the test
		for e in InputMap.action_get_events(a): if e is InputEventJoypadMotion or e is InputEventJoypadButton: InputMap.action_erase_event(a, e)
	sp = Spiel.ich; sp.stumm = was[0] != "film"; Daten.stamm = "user://bot_%d" % OS.get_process_id(); if DisplayServer.get_name() == "headless": Engine.max_fps = 60
	_raeum(); Daten.waehle("tier" if was[0].begins_with("tier") else "mensch"); Daten.S.intro = true; if not was[0] in ["siegel", "tor", "gast", "tiermodus", "geschichte", "tiergeschichte"]: Daten.S.bosse = ["titan", "erzmagier", "wolf", "koloss"]      # regions open
	seed(5); await call("b_" + was[0]); print("BOT %s: %d ok, %d failed" % [was[0], ok, fehl]); _raeum(); get_tree().quit()
func _raeum() -> void: for m: String in ["mensch", "tier"]: if FileAccess.file_exists(Daten.pfad(m)): DirAccess.remove_absolute(ProjectSettings.globalize_path(Daten.pfad(m)))
func _process(dt: float) -> void: if is_instance_valid(sp) and sp.laeuft: fps.append(dt)
## grab the new game after changing worlds
func neue_welt() -> void:
	var alt := sp.get_instance_id(); var z := Time.get_ticks_msec(); while (Spiel.ich == null or not is_instance_valid(Spiel.ich) or Spiel.ich.get_instance_id() == alt or not Spiel.ich.laeuft) and Time.get_ticks_msec() - z < 40000: await get_tree().process_frame
	sp = Spiel.ich; sp.stumm = true; await t(.5)
func t(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func pruef(b: bool, s: String) -> void:
	if b: ok += 1; print("  ok: ", s)
	else: fehl += 1; print("  FAILED: ", s)
func bild(s: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/b_%s.png" % s)
## real input events, so they arrive like keys at the start of the next frame
func _ev(a: String, d: bool) -> void: var e := InputEventAction.new(); e.action = a; e.pressed = d; e.strength = 1.0 if d else 0.0; Input.parse_input_event(e)
func an(a: String) -> void: if not Input.is_action_pressed(a): _ev(a, true)
func aus(a: String) -> void: _ev(a, false)
func tipp(a: String, d := .08) -> void: _ev(a, true); await t(d); _ev(a, false)
func hin(p: Vector3) -> void: sp.setze(p); await t(.3)
func schau(z: Vector3) -> void: var q := z - sp.held.global_position; sp.kamyaw = atan2(-q.x, -q.z)
func team(L: Array) -> void: for h: String in L: sp.hole_held(h)
func tempo(s: String) -> void:
	var a := fps.duplicate(); a.sort(); var m := 0.0; for x: float in a: m += x
	print("  Speed %s: %.0f frames/s on average, slowest hundredth %.0f" % [s, a.size() / m, 1.0 / a[int(a.size() * .99)]]); fps = []
## combat pictures
func b_kampf() -> void:
	sp.beginne(); team(["riku", "shin", "yuna"]); await hin(Vector3(-20, 0, 380)); var h := sp.held; schau(h.global_position + Vector3(0, 0, -10)); sp.kamyaw += .5; sp.kamnick = -.12; h.yaw = 0; h.ziel_yaw = 0
	for i in 3: sp.neu("wurzling", "", 2, sp.welt.auf(h.global_position.x - 2 + i * 2, h.global_position.z - 5) + Vector3(0, .3, 0), true)
	await t(1.5); await bild("k00"); an("angriff")
	for i in 11: await t(.16); await bild("k%02d" % (i + 1))
	aus("angriff"); await t(.3); await tipp("fertigkeit"); for i in 4: await t(.18); await bild("k%02d" % (i + 12))
	h.energie[h.wer] = 99.0; await t(.5); await tipp("sternenkraft"); for i in 4: await t(.55); await bild("k%02d" % (i + 16))
	tempo("Kampf")
## all skills
func b_kraft() -> void:
	sp.beginne(); var W: Array = was.slice(1) if was.size() > 1 else ["riku", "shin", "yuna"]; await hin(Vector3(-20, 0, 380)); var h := sp.held; sp.kamnick = -.2; sp.weit = 6.5; var i := 0
	for w: String in W:
		sp.hole_held(w); if not w in Daten.S.team: Daten.S.team[1] = w
		h.werde(w); for f in sp.feinde: f.queue_free()
		sp.feinde.clear(); await hin(Vector3(-20, 0, 380)); sp.kamyaw = .45; h.yaw = 0; h.ziel_yaw = 0; for k in 4: var f := sp.neu("wurzling", "", 9, sp.welt.auf(h.global_position.x - 2.4 + k * 1.6, h.global_position.z - 6 - (k % 2)) + Vector3(0, .3, 0)); f.pause = 9
		await t(.4); await tipp("fertigkeit"); await t(.22); await bild("s_%s0" % w); await t(.18); await bild("s_%s1" % w); await t(.8); h.energie[w] = 99.0; h.schutz = 9; await tipp("sternenkraft"); await t(.6); print("  Mund ", h.fig.mat.get_shader_parameter("mund"), " ", h.bild, " ", h.zu); await bild("s_%s2" % w); await t(.75); await bild("s_%s3" % w); await t(.45); await bild("s_%s4" % w); await t(.9); await bild("s_%s5" % w); await t(1.0); i += 1
func b_bild() -> void:   # bild name x z view (degrees) [hour] [pitch] [hero]
	sp.beginne()
	for s: String in " ".join(was.slice(1)).split(","):
		var q := s.strip_edges().split(" "); if q.size() > 4: sp.himmel.stelle(float(q[4]))
		if q.size() > 6: sp.hole_held(q[6]); sp.held.werde(q[6])
		var y := float(q[7]) if q.size() > 7 else 0.0; await hin(Vector3(float(q[1]), y, float(q[2]))); sp.kamyaw = deg_to_rad(-float(q[3])); sp.held.yaw = sp.kamyaw; sp.held.ziel_yaw = sp.kamyaw; sp.kamnick = float(q[5]) if q.size() > 5 else -.12; sp.blende_aus(); await t(1.6); fps = []; await t(.7); tempo(q[0]); await bild(q[0])
## getting around: walk, jump, climb, glide, swim
func b_weg() -> void:      # weg [hero]
	sp.beginne(); var h := sp.held; if was.size() > 1: (sp.hole_held(was[1]) if not Daten.S.helden.has(was[1]) else null); h.werde(was[1])
	await hin(Vector3(118, 0, 372)); var a := h.global_position; sp.kamyaw = 0; an("vor"); await t(2.0); pruef(a.distance_to(h.global_position) > 7, "walks (%.1f m in 2 s)" % a.distance_to(h.global_position)); await bild("w1"); a = h.global_position; an("rennen"); await t(1.5); pruef(a.distance_to(h.global_position) > 8, "sprints (%.1f m in 1.5 s)" % a.distance_to(h.global_position)); await bild("w2"); aus("rennen"); await tipp("springen"); await t(.22); pruef(not h.is_on_floor(), "springt"); await bild("w3"); aus("vor"); await t(1)
	# look for a steep wall
	var w := Vector3.ZERO; var di := Vector3.ZERO; for i in 40000: var x := randf_range(-900, 900); var z := randf_range(-300, 900); var q := randf() * TAU; var d := Vector3(cos(q), 0, sin(q)); var h0 := sp.welt.h(x, z); if h0 > 3 and sp.welt.h(x + d.x * 5, z + d.z * 5) > h0 + 11 and sp.welt.h(x + d.x * 9, z + d.z * 9) > h0 + 16 and absf(sp.welt.h(x - d.x * 4, z - d.z * 4) - h0) < 1.5 and sp.wasser(Vector3(x, h0, z)) < h0: w = Vector3(x, h0, z); di = d; break
	print("  Wand ", w, " Richtung ", di); await hin(w); sp.kamyaw = atan2(-di.x, -di.z); an("vor"); await t(1.6); pruef(h.zu == "klettern", "climbs (state %s)" % h.zu); a = h.global_position; sp.kamyaw += .8; await t(1.4); await bild("w4"); pruef(h.global_position.y > a.y + 1.0, "gets higher (%.1f m)" % (h.global_position.y - a.y)); await t(6); await bild("w5"); print("  on top? state %s, %.1f m above the start" % [h.zu, h.global_position.y - w.y]); aus("vor")
	await hin(sp.welt.auf(118, 300) + Vector3(0, 60, 0)); h.velocity = Vector3.ZERO; await t(.5); await tipp("springen"); an("vor"); await t(1.5); pruef(h.zu == "gleiten", "glides (state %s, falling %.1f m/s)" % [h.zu, h.velocity.y]); await bild("w6"); await t(1.5); await bild("w7"); aus("vor"); await tipp("angriff"); await t(3); pruef(h.zu != "gleiten", "lands after a plunging attack (%s)" % h.zu)
	var s: Array = sp.welt.info.seen[0]; await hin(Vector3(s[0], s[3] + .5, s[1])); await t(1); an("vor"); await t(1.5); pruef(h.zu == "schwimmen", "swims (%s)" % h.zu); await bild("w8"); aus("vor"); tempo("Bewegung")
## pure speed without pictures: several places and a fight
func b_tempo() -> void:      # tempo [hero ...]: the first two slots
	sp.beginne(); team(["riku", "shin", "yuna"]); var h := sp.held
	if was.size() > 1:
		for i in was.size() - 1: (sp.hole_held(was[i + 1]) if not Daten.S.helden.has(was[i + 1]) else null); Daten.S.team[i] = was[i + 1]
		h.werde(was[1])
	for q: Array in [["Dorf", 118, 372, 0], ["Wiese", -20, 380, .5]]:
		await hin(Vector3(q[1], 0, q[2])); sp.kamyaw = q[3]; await t(1.5); fps = []; an("vor"); await t(4); aus("vor"); tempo(q[0])
	for i in 4: sp.neu("wurzling", "", 9, sp.welt.auf(h.global_position.x - 3 + i * 2, h.global_position.z - 6) + Vector3(0, .3, 0), true)
	await t(.6); fps = []; an("angriff"); await t(2); await tipp("fertigkeit"); await t(1); h.energie[h.wer] = 99.0; await tipp("sternenkraft"); await t(3); await tipp("held2"); await tipp("fertigkeit"); await t(1); h.energie[h.wer] = 99.0; await tipp("sternenkraft"); await t(3); aus("angriff"); tempo("fight with effects")
## time to draw the figures in the same place: graphics ms, triangles
func b_kosten() -> void:
	sp.beginne(); var h := sp.held; await hin(Vector3(118, 0, 372)); sp.kamyaw = 0; var vp := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); await t(1.5)
	for runde in 2:
		for q: Array in [["kaya", 1.0, true], ["kaya", 1.0, false], ["luna", 1.0, true], ["luna", .25, true], ["luna", .02, true], ["luna", 1.0, false], ["emi", 1.0, true], ["emi", .02, true]]:
			h.werde(q[0]); h.fig.mi.lod_bias = q[1]; await t(.5); h.fig.visible = q[2]; await t(.4); var g := 0.0; var c := 0.0; var pr := 0.0; var z := Time.get_ticks_usec()
			for i in 40: await RenderingServer.frame_post_draw; g += RenderingServer.viewport_get_measured_render_time_gpu(vp); c += RenderingServer.viewport_get_measured_render_time_cpu(vp); pr += RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) + RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
			print("  Cost %-5s level %.2f %s: graphics %.1f ms, CPU %.1f ms, frame %.1f ms, %.0fk triangles" % [q[0], q[1], "da " if q[2] else "weg", g / 40, c / 40, (Time.get_ticks_usec() - z) / 40000.0, pr / 40000]); h.fig.visible = true; h.fig.mi.lod_bias = 1.0
## simple fighting spirit: approach, strike, dodge, skills, switch heroes. Returns the duration
func kaempfe(ziel: Callable, max_s: float, foto := "") -> float:
	var h := sp.held; var z0 := Time.get_ticks_msec(); var nf := 0; var wt := 0.0; var kreis := 1.0; var ta := Time.get_ticks_msec()
	while Time.get_ticks_msec() - z0 < max_s * 1000:
		var f: Feind = ziel.call(); if f == null or not is_instance_valid(f) or f.lp <= 0: break
		if h.zu == "tot": break
		var q := f.global_position - h.global_position; q.y = 0; var ab := q.length() - f.rr(); var w := atan2(-q.x, -q.z); sp.kamyaw = lerp_angle(sp.kamyaw, w, .2); sp.kamnick = lerpf(sp.kamnick, -.12, .1); var fern := 1.6 if Daten.HELD[h.wer].w != "bogen" else 9.0
		if ab > fern: an("vor"); aus("angriff")
		else: aus("vor"); an("angriff")
		if f.zu == "angriff" and not f.schlug and h.cdr <= 0 and randf() < .06 and ab < 6: aus("angriff"); an("rechts"); await tipp("ausweichen", .05); aus("rechts")
		if h.ecd.get(h.wer, 0.0) <= 0 and ab < fern + 2: await tipp("fertigkeit", .04)
		if h.energie.get(h.wer, 0.0) >= Daten.HELD[h.wer].en and h.qcd.get(h.wer, 0.0) <= 0 and ab < 7: await tipp("sternenkraft", .04)
		wt += get_process_delta_time(); if Time.get_ticks_msec() - ta > 6500: ta = Time.get_ticks_msec(); await tipp("held%d" % (randi() % Daten.S.team.filter(func(n: String) -> bool: return n != "").size() + 1), .04)
		if h.anteil() < .45 and Daten.S.essen > 0: await tipp("essen", .04)
		if foto != "" and Time.get_ticks_msec() - z0 > nf * 2600 + 1600 and nf < 8: await bild("%s%d" % [foto, nf]); nf += 1
		await get_tree().process_frame
	for a: String in ["vor", "angriff", "rechts"]: aus(a)
	return (Time.get_ticks_msec() - z0) / 1000.0
func b_boss() -> void:
	sp.beginne(); team(["riku", "shin", "yuna"]); var T := float(was[1]) if was.size() > 1 and was[1].is_valid_float() else 30.0
	for a: String in was.slice(2):
		if Daten.boss_welt(a) != sp.welt.art: Daten.S.welt = Daten.boss_welt(a); Daten.S.pos = []; sp.beginne(); await neue_welt()
		var k: String = Daten.hier().boss.find_key(a); Daten.S.bosse = ["titan", "erzmagier", "wolf", "koloss"].filter(func(x: String) -> bool: return x != a); sp.siegel(); var o: Dictionary = sp.welt.info.orte[k]; Daten.S.rang = {"titan": 5, "erzmagier": 9, "wolf": 12, "koloss": 16, "glutritter": 20, "nyxar": 24, "mondriese": 11, "sonnenkoloss": 16}[a]; for n: String in Daten.S.helden: Daten.S.lp.erase(n)
		Daten.S.essen = 8; await hin(Vector3(o.x + 17, o.y + 1.5, o.z + (14 if a != "nyxar" else 30))); sp.held.werde("kaya"); await t(1.5); var F := sp.feinde.filter(func(f: Feind) -> bool: return f.art == a); pruef(F.size() == 1, "%s is there" % a); if F.is_empty(): continue
		var f: Feind = F[0]; print("  Ground below hero %.1f, boss y %.1f, hero y %.1f" % [sp.boden(sp.held.global_position), f.global_position.y, sp.held.global_position.y]); f.wecke(); var n := {f = f}; var d := await kaempfe(func() -> Feind: return n.f if is_instance_valid(n.f) else null, T, "z_" + a); var rest: float = f.lp / f.lpm if is_instance_valid(f) else 0.0
		print("  %s after %.0f s: left %.0f %%, hero %.0f %%, food %d, state %s" % [a, d, rest * 100, sp.held.anteil() * 100, Daten.S.essen, sp.held.zu]); await t(1.2); await bild("z_%s8" % a); await t(.5)
func b_schatten() -> void:
	sp.beginne(); Daten.S.bosse = ["titan"]; sp.hud.foto = true; var o: Dictionary = sp.welt.info.orte.titan; await hin(Vector3(o.x + 12, o.y + 1.5, o.z + 14)); sp.kamyaw = .4; sp.kamnick = -.35; await t(1.5); await bild("x0"); sp.himmel.sonne.shadow_enabled = false; await t(.3); await bild("x1")
	await hin(Vector3(118, 0, 372)); var w: Dictionary = sp.welt.info.orte.windheim; await hin(Vector3(w.x + 6, 0, w.z + 20)); sp.himmel.sonne.shadow_enabled = true; await t(1.5); await bild("x2"); sp.himmel.sonne.shadow_enabled = false; await t(.3); await bild("x3")
func b_arena() -> void:
	sp.beginne(); Daten.S.bosse = ["titan", "nyxar"]; sp.hud.foto = true; var o: Dictionary = sp.welt.info.orte.titan; await hin(Vector3(o.x + 6, o.y + 1.5, o.z + 8)); print("o.y ", o.y, " h(mitte) ", sp.welt.h(o.x, o.z)); for d: float in [0, 5, 10, 15, 20, 24, 28]: print("  ", d, " gelaende ", snappedf(sp.welt.h(o.x + d, o.z), .01), " strahl ", snappedf(sp.boden(Vector3(o.x + d, o.y + 3, o.z)), .01))
	for q: Dictionary in [{}]: for c in sp.bauten.get_children(): if c is MeshInstance3D and c.position.distance_to(Vector3(o.x, o.y, o.z)) < 5: print("  ", c.position, c.scale, c.mesh.get_aabb(), c.visible)
	sp.kamnick = -1.2; sp.weit = 8.5; await t(1.2); await bild("x0"); sp.kamnick = -.5; await t(.5); await bild("x1")
	print("vor ", sp.held.global_position); sp.setze(Vector3(57, 432, -190)); for i in 8: await t(.15); print("  aeris ", sp.held.global_position, " ", sp.held.zu, " boden ", sp.boden(sp.held.global_position + Vector3(0, 3, 0)))
	await bild("x2"); sp.kamnick = -.25; sp.kamyaw = 0; await t(1); await bild("x3")

## solve puzzles with real input: raetsel [numbers…] ; without numbers one of each kind
func geh(z: Vector3, nah := .8, max_s := 14.0) -> bool:
	var h := sp.held; var z0 := Time.get_ticks_msec(); var alt := h.global_position; var ta := z0; an("vor")
	while Time.get_ticks_msec() - z0 < max_s * 1000:
		var q := z - h.global_position; q.y = 0; if q.length() < nah: break
		sp.kamyaw = atan2(-q.x, -q.z); if q.length() > 6: an("rennen")
		else: aus("rennen")
		if Time.get_ticks_msec() - ta > 700:
			if alt.distance_to(h.global_position) < .5: await tipp("springen", .1)
			ta = Time.get_ticks_msec(); alt = h.global_position
		for f in sp.feinde: if is_instance_valid(f): f.queue_free()
		sp.feinde.clear(); await get_tree().physics_frame
		if was.has("spur") and Engine.get_physics_frames() % 6 == 0: print("     weg ", h.global_position.snappedf(.01), " ", h.zu, " ", h.bild, " v ", h.velocity.snappedf(.1))
	if was.has("spur") and Vector2(z.x - h.global_position.x, z.z - h.global_position.z).length() > nah + .3:
		var K := []; for i in h.get_slide_collision_count(): var k := h.get_slide_collision(i); K.append([k.get_collider(), (k.get_collider() as Node3D).global_position.snappedf(.1), k.get_normal().snappedf(.01), k.get_position().snappedf(.1)])
		print("   stuck at ", h.global_position.snappedf(.1), " ", h.zu, " target ", z.snappedf(.1), " ground ", h.is_on_floor(), " terrain ", sp.welt.h(h.global_position.x, h.global_position.z), " touches ", K)
	aus("vor"); aus("rennen"); await t(.12); var q := z - h.global_position; q.y = 0; return q.length() < nah + .8
## if the direct way leads over the pedestal in the middle, walk around it
func _umweg(c: Vector3, z: Vector3) -> void:
	var p := sp.held.global_position; var m := Vector3(c.x, 0, c.z); var f := Geometry3D.get_closest_point_to_segment(m, Vector3(p.x, 0, p.z), Vector3(z.x, 0, z.z)); if f.distance_to(m) > 1.7: return
	var r := Vector3(z.x - p.x, 0, z.z - p.z).normalized(); var s := Vector3(-r.z, 0, r.x); if (f - m).dot(s) < 0: s = -s
	await geh(c + s * 2.7, .7)
func schlag(z: Vector3) -> void:
	for i in 12:
		if sp.held.zu == "boden": break
		if sp.held.zu == "klettern": await tipp("loslassen")
		await t(.15)
	schau(z); an("vor"); await t(.14); aus("vor"); await tipp("angriff"); await t(.55)
func b_raetsel() -> void:
	if was.size() > 1 and was[1] in ["selun", "solmar"]: Daten.S.welt = was[1]; Daten.S.pos = []; Daten.S.ankunft = "tor_haupt"; was.remove_at(1); sp.beginne(); await neue_welt()
	else: sp.beginne()
	sp.himmel.stelle(10); var D := sp.dinge; var W := []; for s: String in was.slice(1): if s != "spur": W.append(int(s))
	if W.is_empty(): W = [0, 1, 2, 3, 4, 5, 6]
	Daten.S.lager = range(sp.welt.info.lager.size())
	for i: int in W:
		var d: Dictionary = {}; for x: Dictionary in D.L: if x.art == "raetsel" and x.i == i: d = x
		var h := sp.held; var c: Vector3 = d.p; var z0 := Time.get_ticks_msec(); await hin(c + Vector3(9, 1.5, 9)); schau(c); sp.kamnick = -.42; await t(.7); await bild("r%d_0" % i)
		match String(d.typ):
			"fackeln", "saeulen":
				for v in 3:
					for k: Dictionary in d.t:
						if k.an: continue
						if D.leih_t < 4 or D.leih != k.e:
							var B: Dictionary = {}; for x: Dictionary in D.L: if x.art == "blume" and x.e == k.e and x.p.distance_to(c) < 14: B = x
							if B.is_empty(): print("  no flower ", k.e); continue
							await geh(B.p, 1.3); await schlag(B.p); print("   flower ", k.e, " Abstand ", B.p.distance_to(h.global_position), " leih ", D.leih, " ", D.leih_t, " ", h.zu)
						await geh(k.p, 1.7); await schlag(k.p); print("   target ", k.e, " Abstand ", k.p.distance_to(h.global_position), " an ", k.an, " leih ", D.leih_t, " ", h.zu); if k == d.t[1]: await bild("r%d_1" % i)
			"klang":
				await geh(c, 1.6); await tipp("aktion"); await t(.9); await bild("r%d_1" % i); await t(.62 * d.folge.size() + .3)
				for v in 2:
					if d.geloest: break
					if v: d.bei = 0
					for k: int in d.folge: if d.geloest: break
					else: await _umweg(c, d.t[k].p); await geh(d.t[k].p, 1.6); var ab := h.global_position.distance_to(d.t[k].p); await schlag(d.t[k].p); print("   tone ", k, " of ", d.folge, " now at ", d.bei, ", distance ", snappedf(ab, .1), " ", h.zu, " ", h.global_position.snappedf(.1), " target ", d.t[k].p.snappedf(.1))
			"spiegel":
				for k: Dictionary in d.t:
					await geh(k.p, 1.3); for v in 8: if k.ist != k.soll and not d.geloest: await tipp("aktion"); await t(.25)
					await bild("r%d_1" % i)
			"platten":
				for k in 3:
					var w: Dictionary = {}; for x: Dictionary in D.L: if x.art == "wuerfel" and x.rt == d and not d.t.any(func(y: Dictionary) -> bool: return y.get("w") == x): w = x
					await geh(w.p, 1.3); await tipp("aktion"); await t(.2); if not D.traegt: print("   not picked up ", w.p, h.global_position)
					if k == 1: await bild("r%d_1" % i)
					await geh(d.t[k].p, 1.0); await tipp("aktion"); await t(.3)
			"irrlicht":
				for v in 40: if not d.geloest: await geh(d.n.position, 3.2, 5); await t(.15); if v == 6: await bild("r%d_1" % i)
			"ringe":
				await geh(c, .6); await tipp("springen"); await t(.35); await tipp("springen"); var zs := Time.get_ticks_msec(); var k := 0; var gem := false
				while not d.geloest and Time.get_ticks_msec() - zs < 45000:
					var ziel: Vector3 = d.t[maxi(d.k, 0)].p; var q := ziel - h.global_position; var hor := Vector2(q.x, q.z).length(); sp.kamyaw = atan2(-q.x, -q.z); sp.kamnick = -.2
					if d.k < 0 and h.global_position.y + 1 < ziel.y + 1.5 and Vector2(h.global_position.x - c.x, h.global_position.z - c.z).length() < 4.5:   # stay in the updraft
						var m := c - h.global_position; sp.kamyaw = atan2(-m.x, -m.z); if Vector2(m.x, m.z).length() > .8: an("vor")
						else: aus("vor")
					else: an("vor")
					if h.zu == "luft" and h.velocity.y < 0: await tipp("springen", .05)
					if h.zu == "boden": await geh(c, .6); await tipp("springen"); await t(.35)
					if d.k != k: k = d.k; print("   Ring ", k, " bei ", h.mitte() - ziel, " v ", h.velocity, " ", h.zu)
					if d.k == 2 and not gem: gem = true; await bild("r%d_1" % i)
					await get_tree().physics_frame
				print("   Ring ", d.k, " state ", h.zu, " Hoehe ", h.global_position.y - c.y); aus("vor")
		pruef(d.geloest, "Puzzle %d %s solved in %.0f s" % [i, d.typ, (Time.get_ticks_msec() - z0) / 1000.0]); await t(1.0); for w in 40: if h.zu != "boden": await t(.25)
		var kt: Dictionary = d.kiste; if not d.geloest: continue
		if not await geh(kt.p, 1.7, 22): print("   Treasure %d not reached: distance %s, %s" % [i, kt.p - h.global_position, h.zu])
		schau(kt.p); await t(.5); await tipp("aktion"); await t(.7); await bild("r%d_2" % i); if not 1000 + i in Daten.S.truhen: print("   Treasure: distance ", kt.p.distance_to(h.global_position), " state ", h.zu, " da ", kt.da, " zu ", kt.get("zu"), " nah ", D.nah.get("text"), " Menue ", sp.hud.modus)
		pruef(1000 + i in Daten.S.truhen, "Treasure %d open" % i)
## short film of the Star Call (tools/film.sh): one with 5 stars, then ten at once
func b_film() -> void:
	var bis := func(ph: String, x: float) -> void:
		var n := 0; while sp.hud.ruf and (sp.hud.ruf.phase != ph or sp.hud.ruf.t < x) and n < 900: n += 1; await get_tree().process_frame
	sp.beginne(); await t(.5); Daten.S.licht = 1760; Daten.S.ohne5 = 49; seed(11); sp.hud.gehe("menue"); sp.hud.tab = 3; await t(1.8); print("FILM_AB ", Engine.get_frames_drawn()); await t(1.0)
	sp.hud.rufe(1); await bis.call("zeige", 3.4); pruef(sp.hud.ruf != null and sp.hud.ruf.L[0].s == 5, "5 stars after 49 calls without"); await tipp("aktion"); await t(.8); Daten.S.licht = 1600; Daten.S.ohne5 = 44; seed(4); sp.hud.rufe(10); await bis.call("zeige", 1.5); await tipp("aktion"); await bis.call("kurz", .1); await bis.call("zeige", 1.4); sp.hud.ruf._alles(); await t(2.6); pruef(sp.hud.ruf.phase == "liste", "Liste")
## look at star buds and open them: knospen
func b_knospen() -> void:
	sp.beginne(); await t(.4); var D := sp.dinge; var ka := Camera3D.new(); sp.add_child(ka); ka.fov = 42; ka.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for st in 3:
		var d: Dictionary = D.L.filter(func(q: Dictionary) -> bool: return q.art == "truhe" and q.stufe == st and q.da and not q.get("zu", false))[0]; var p: Vector3 = d.p; var w := Vector3(1, 0, 0)
		for k in 8: var r := Vector3(cos(k * TAU / 8), 0, sin(k * TAU / 8)); if absf(sp.welt.h(p.x + r.x * 3, p.z + r.z * 3) - p.y) < .5: w = r; break
		var hp := p + w.rotated(Vector3.UP, .9) * 1.6; hp.y = sp.welt.h(hp.x, hp.z) + .1; await hin(hp); schau(p); ka.look_at_from_position(p + w * 5.2 + Vector3(0, 1.9, 0), p + Vector3(0, 1.28, 0)); sp.hud.visible = false; sp.held.visible = false; await t(1.4); ka.make_current(); await t(.15); await bild("k%d_0" % st); var n0: int = Daten.S.licht
		await tipp("aktion"); for q in 4: await t([.16, .22, .02, .4][q]); await bild("k%d_%d" % [st, q + 1])
		await t(1.2); await bild("k%d_5" % st); pruef(d.i in Daten.S.truhen and Daten.S.licht > n0, "Star bud level %d open, starlight %d -> %d" % [st, n0, Daten.S.licht]); sp.kam.make_current()
## look at the Star Call: ruf <held5|waffe4|waffe3|held4|zehn>
func b_ruf() -> void:
	sp.beginne(); sp.hud.foto = false; await t(.6); for s: String in was.slice(1):
		if s == "gold": continue
		if s == "zehn":
			Daten.S.licht = 1800; Daten.S.ohne5 = 44 if was.has("gold") else 0; seed(int(was[-1]) if was[-1].is_valid_int() else 4); sp.hud.gehe("menue"); sp.hud.tab = 3; await t(.7); await bild("u_menue"); sp.hud.rufe(10); await t(1.0); pruef(Daten.S.licht >= 200, "10 calls cost 1600 (left %d)" % Daten.S.licht); await t(3.6); if was.has("lang"): await t(.1)
			var z1 := Time.get_ticks_msec(); while sp.hud.ruf.phase != "faecher" and Time.get_ticks_msec() - z1 < 9000: await get_tree().process_frame
			await t(1.0); await bild("u_faecher"); while sp.hud.ruf.phase != "zeige" and Time.get_ticks_msec() - z1 < 15000: await get_tree().process_frame
			await t(1.6); await bild("u_reihe"); await tipp("aktion"); await t(.3); await bild("u_kurz"); await t(2.2); pruef(sp.hud.ruf.i == 1 and sp.hud.ruf.phase == "zeige", "second find"); sp.hud.ruf._alles(); await t(2.4); await bild("u_liste"); await tipp("aktion"); await t(.6); pruef(sp.hud.ruf == null and sp.hud.modus == "menue", "back in the menu"); await bild("u_menue2"); continue
		var st := int(s[-1]); var he := s.begins_with("held"); var nam: String = (Daten.rufheld(st) as Array).pick_random() if he else Daten.waffen().filter(func(w: String) -> bool: return Waffe.D[w][2] == st).pick_random(); print("  zeigt ", nam)
		var ru := Ruf.new(); ru.process_mode = Node.PROCESS_MODE_ALWAYS; sp.hud.add_child(ru); sp.hud.move_child(ru, 0); sp.hud.ruf = ru; sp.hud.gehe("ruf"); ru.los([{held = he, n = nam, s = st, neu = true, zur = 0, st = 0}]); var i := 0
		for p: Array in [["flug", .6], ["laden", .4], ["laden", Ruf.LADEN[st] - .15], ["sog", .15], ["zeige", .10], ["zeige", .32], ["zeige", .7], ["zeige", 1.2], ["zeige", 2.2]]:
			var z0 := Time.get_ticks_msec(); while (ru.phase != p[0] or ru.t < p[1]) and Time.get_ticks_msec() - z0 < 6000: await get_tree().process_frame
			await bild("u_%s_%d" % [s, i]); i += 1
		fps = []; await t(.8); tempo("Ruf"); await tipp("aktion"); await t(.5); pruef(sp.hud.ruf == null, "call finished")

## choose a look in the hero menu by clicking
func _skinknopf(i: int) -> void:      # the round 62 px buttons: 4 team slots, then original and skins
	var L: Array = sp.hud.knoepfe.filter(func(k: Array) -> bool: return (k[0] as Rect2).size == Vector2(62, 62)); pruef(L.size() == 5 + Daten.skins(sp.held.wer).size(), "buttons for team and look are there (%d)" % L.size()); sp.hud._druecke((L[4 + i][0] as Rect2).get_center())
func _wiese(m: int, stufe := 9, ruhig := true) -> void:
	var h := sp.held; for f in sp.feinde: f.queue_free()
	sp.feinde.clear(); await hin(Vector3(-20, 0, 380)); h.yaw = 0; h.ziel_yaw = 0; for k in m: var f := sp.neu("wurzling", "", stufe, sp.welt.auf(h.global_position.x - 2.2 + k * 1.5, h.global_position.z - 5.5 - (k % 2)) + Vector3(0, .3, 0)); if ruhig: f.pause = 99
## start with one hero; Luna and Emi only join through quests; old saved games keep them
func b_gast() -> void:
	sp.beginne(); var h := sp.held; var G := ["luna", "emi"]
	pruef(Daten.S.helden.keys() == ["kaya"] and Daten.S.team == ["kaya", "", "", ""] and Daten.S.licht < 200, "new game: only Kaya, %d starlight" % Daten.S.licht)
	for x: String in ["riku", "luna", "emi"]: Daten.S.helden[x] = {wa = Daten.HELD[x].wa, st = 2}; Daten.S.waffen[Daten.HELD[x].wa] = {st = 2, lv = 3}
	Daten.S.team = ["kaya", "luna", "emi", "riku"]; Daten.S.bosse = ["titan"]; Daten.S.rang = 9; Daten.S.version = 1; for k: String in ["welt", "fern", "tore"]: Daten.S.erase(k)
	Daten.S.quest.erase("tor"); Daten.S.pos = [1130.0, 60.0, 820.0]; Daten.speichern(); Daten.neu(); var gut := Daten.laden()
	pruef(gut and G.all(func(g: String) -> bool: return Daten.S.helden.has(g)) and Daten.S.team == ["kaya", "luna", "emi", "riku"] and int(Daten.S.rang) == 9 and Daten.S.welt == "haupt" and Daten.S.quest.tor == [0, 0, 0] and absf(Daten.S.pos[0] - 1412) < 3, "old saved game: team, level and place stay (%s)" % [Daten.S.pos])
	sp.beginne(); await t(.6); pruef(sp.welt.region_nr(h.global_position.x, h.global_position.z) == 1 and h.global_position.y > sp.welt.h(h.global_position.x, h.global_position.z) - .5, "stands on the ground in Rose Grove after loading"); Daten.S.bosse = []; sp.beginne(); await t(.6); pruef(sp.welt.region_nr(h.global_position.x, h.global_position.z) == 0, "if the region were sealed, you wake up in open land")
	Daten.neu(); Daten.S.intro = true; sp.beginne(); Daten.S.quest.mei = [2, 1, 0]; sp.melde("rede", "mei"); pruef(Daten.S.helden.has("emi") and "emi" in Daten.S.team, "Emi joins with Mei's last quest"); Daten.S.quest.tor = [0, 2, 0]; sp.melde("boss", "mondriese"); pruef(Daten.S.helden.has("luna") and Daten.S.quest.tor[0] == 1, "Luna joins after the Moon Giant")
	if not Daten.S.helden.has("riku"): sp.hole_held("riku")
	Daten.S.team = ["luna", "emi", "kaya", "riku"]
	for g: String in ["luna", "emi"]:
		h.werde(g); await _wiese(4); pruef(h.wer == g and h.fig.visible, g + " is in the game"); var lp := func() -> float: return sp.feinde.reduce(func(a: float, f: Feind) -> float: return a + maxf(0.0, f.lp), 0.0)
		var a: float = lp.call(); schau(h.global_position + Vector3(0, 0, -5)); for f in sp.feinde: f.global_position = h.global_position + (f.global_position - h.global_position) * .5
		await tipp("fertigkeit"); await t(1.6); var b: float = lp.call(); pruef(b < a and h.zu != "kraft", "%s skill hits (%.0f -> %.0f, then %s)" % [g, a, b, h.zu])
		h.energie[g] = 99.0; h.schutz = 9; await tipp("sternenkraft"); await t(.3); var en: float = h.energie[g]; await t(5.3 if g == "emi" else 3.3); var c: float = lp.call(); pruef(c < b and h.zu != "kraft" and en < 50, "%s star power hits (%.0f -> %.0f, then %s)" % [g, b, c, h.zu])
	sp.hud.oeffne(1); await t(.7); for g: String in ["luna", "emi"]: sp.hud.held_w = g; await t(.5); await bild("gast_menue_" + g)
	var S2 := sp.hud.S; var aus_ := sp.hud.knoepfe.filter(func(k: Array) -> bool: return (k[0] as Rect2).size == Vector2(108, 128)); pruef(aus_.size() == 10 and aus_.all(func(k: Array) -> bool: return (k[0] as Rect2).end.y < S2.y), "ten heroes in the menu, all on screen")
	sp.hud.titel(); await t(1.6); await bild("gast_titel")
	Daten.waehle("tier"); Daten.neu(); pruef(not ["luna", "emi"].any(func(g: String) -> bool: return Daten.S.helden.has(g)), "animal mode without the two"); Daten.waehle("mensch")
## wall of light: stops you, lets you slide along, crumbles after the right boss
func b_siegel() -> void:
	sp.beginne(); var h := sp.held; await t(.5); pruef(sp.welt.zu == PackedInt32Array([1, 2, 3, 4]) and sp.welt.siegel != null, "four sealed regions at the start"); var W := sp.welt
	for g: int in [1, 2, 3]:
		var c := Vector2.ZERO; var d: Vector2 = [Vector2(1, .12), Vector2(-1, -.1), Vector2(-.35, -1)][g - 1].normalized(); var o := Vector2(60, 380) if g < 3 else Vector2(0, -150); for i in 400: c = o + d * i * 3.0; if W.sperre(c.x, c.y) > .40: break
		c -= d * 12; await hin(W.auf(c.x, c.y)); schau(h.global_position + Vector3(d.x, 0, d.y) * 20); sp.kamnick = -.08; await t(.8); await bild("siegel_%d" % g); an("vor"); an("rennen"); var m := 0.0; for i in 28: await t(.15); m = maxf(m, W.sperre(h.global_position.x, h.global_position.z)); if i == 13: await bild("siegel_%dw" % g); sp.kamyaw += .9
		aus("vor"); aus("rennen"); pruef(m > .44 and m < .56, "region %d: the wall holds (highest share %.2f, state %s)" % [g, m, h.zu]); pruef(W.region_nr(h.global_position.x, h.global_position.z) == 0, "stays outside")
	var a := W.auf(1300, 900); sp.held.global_position = a; await t(.5); pruef(W.sperre(h.global_position.x, h.global_position.z) < .5, "placed inside: gets back out"); var z0 := sp.feinde.filter(func(f: Feind) -> bool: return W.sperre(f.heim.x, f.heim.z) > .5).size(); pruef(z0 == 0, "no enemies in sealed regions")
	sp.hud.oeffne(0); sp.hud.k_zoom = 1.0; sp.hud.k_mitte = Vector2.ZERO; await t(.7); await bild("siegel_karte"); sp.hud.gehe("spiel"); var o: Dictionary = W.info.orte.titan; await hin(Vector3(o.x + 10, o.y + 1.5, o.z + 8)); await t(1.2); var F := sp.feinde.filter(func(f: Feind) -> bool: return f.art == "titan"); pruef(F.size() == 1, "Elder Titan is waiting")
	if F: F[0].wecke(); await t(.3); sp.schaden(F[0], 1e6, "", 1, F[0].mitte()); await t(6.4); await bild("siegel_auf"); pruef(W.zu == PackedInt32Array([2, 3, 4]) and Daten.S.quest.tor[0] == 0, "after the Elder Titan: Rose Grove open, world gates quest is there"); await t(5.8); await bild("siegel_tor"); pruef(sp.dinge.L.filter(func(d: Dictionary) -> bool: return d.art == "tor" and d.offen).size() == 1, "Moon Gate awake, Evening Gate asleep")
	await hin(W.auf(1412, 1000)); await t(1); pruef(W.region_nr(h.global_position.x, h.global_position.z) == 1, "Rose Grove can be entered")
## world gates: go there, save and load there, come back. tor [selun|solmar]
func b_tor() -> void:
	var z: String = was[1] if was.size() > 1 else "selun"; sp.beginne(); Daten.S.bosse = []; Daten.S.quest.tor = [0, 0, 0] if z == "selun" else [1, 1, 0]; sp.dinge.tore(); var o: Dictionary = sp.welt.info.orte["tor_" + z]; var h := sp.held
	await hin(sp.vor_tor("tor_" + z)); schau(Vector3(o.x, 0, o.z)); sp.kamnick = .06; sp.weit = 6; await t(1.0); await bild("tor_%s_zu" % z); await hin(sp.welt.auf(o.x, o.z).lerp(h.global_position, .45)); await tipp("aktion"); await t(.5); pruef(sp.welt.art == "haupt" and sp.laeuft, "a sleeping gate lets nobody through")
	Daten.S.bosse = ["titan", "wolf"]; sp.siegel(); sp.dinge.tore(); await hin(sp.vor_tor("tor_" + z)); schau(Vector3(o.x, 0, o.z)); await t(3.0); await bild("tor_%s_auf" % z); Daten.S.truhen = [3]; Daten.S.saeulen = [0, 2]; await hin(sp.welt.auf(o.x, o.z).lerp(h.global_position, .45)); await tipp("aktion"); await t(.8); await bild("tor_%s_weg" % z); var z0 := Time.get_ticks_msec(); await neue_welt(); print("  the change took %.1f s" % ((Time.get_ticks_msec() - z0) / 1000.0)); h = sp.held
	pruef(sp.welt.art == z and Daten.S.welt == z and Daten.S.truhen.is_empty() and Daten.S.fern.haupt.truhen == [3], "arrived in " + z); pruef(h.global_position.distance_to(Vector3(0, h.global_position.y, 700)) < 14 and h.global_position.y > 3, "stands in front of the gate (%s)" % h.global_position); pruef(int(Daten.S.quest.tor[1]) == (1 if z == "selun" else 2), "quest continues %s" % [Daten.S.quest.tor]); await t(1.4); await bild("welt_%s_0" % z)
	Daten.S.truhen = [1, 2]; Daten.speichern(); Daten.S = {}; Daten.neu(); pruef(Daten.laden() and Daten.S.welt == z and Daten.S.truhen == [1, 2] and Daten.S.fern.haupt.saeulen == [0, 2], "saved game in %s loads" % z); sp.beginne(); await t(.6)
	var a := h.global_position; an("vor"); await t(1.5); await tipp("springen"); await t(.5); var y := h.global_position.y; aus("vor"); pruef(a.distance_to(h.global_position) > 4, "walks there (%.1f m)" % a.distance_to(h.global_position)); await t(1); o = sp.welt.info.orte.tor_haupt; await hin(sp.welt.auf(o.x, o.z).lerp(sp.vor_tor("tor_haupt"), .45)); await tipp("aktion"); await neue_welt(); o = sp.welt.info.orte["tor_" + z]
	pruef(sp.welt.art == "haupt" and Daten.S.truhen == [3] and Daten.S.fern[z].truhen == [1, 2] and Vector2(sp.held.global_position.x - o.x, sp.held.global_position.z - o.z).length() < 12, "back in the valley, both lists separate")
## pictures from one world: welt selun "name x z view pitch y, ..."
func b_welt() -> void:
	Daten.S.bosse = ["titan", "wolf"]; Daten.S.welt = was[1]; Daten.S.pos = []; Daten.S.ankunft = "tor_haupt"; sp.beginne(); if was[1] != "haupt": await neue_welt()
	sp.hud.foto = false; for s: String in " ".join(was.slice(2)).split(","):
		var q := s.strip_edges().split(" "); var x := float(q[1]) if q.size() > 1 else 0.0; var z := float(q[2]) if q.size() > 2 else 0.0; if q[0] == "karte": sp.hud.oeffne(0); sp.hud.k_zoom = 1.0; sp.hud.k_mitte = Vector2.ZERO; await t(.8); await bild("welt_%s_karte" % was[1]); sp.hud.gehe("spiel"); continue
		await hin(Vector3(x, float(q[5]) if q.size() > 5 else 0.0, z)); sp.kamyaw = deg_to_rad(-float(q[3])); sp.held.yaw = sp.kamyaw; sp.held.ziel_yaw = sp.kamyaw; sp.kamnick = float(q[4]) if q.size() > 4 else -.1; sp.blende_aus(); await t(1.8); fps = []; await t(.7); tempo(q[0]); await bild("welt_%s_%s" % [was[1], q[0]])
## camera search for the title picture: titelbild x z height zx zy zz, ...
func b_titelbild() -> void:
	sp.hud.titel(); await t(.5); var i := 0; if was.size() < 3: await t(1); await bild("titel_jetzt"); return
	for s: String in " ".join(was.slice(1)).split(","):
		var q := s.strip_edges().split_floats(" "); var p := sp.welt.auf(q[0], q[1]) + Vector3(0, q[2], 0); sp.kamfest = Transform3D(Basis(), p).looking_at(Vector3(q[3], q[4], q[5]), Vector3.UP); sp.welt.folge(p, true); await t(1.4); await bild("titel_%d" % i); i += 1
## load a copy of the real saved game (read only!)
func b_echt() -> void:
	var r := FileAccess.get_file_as_string("user://spielstand.json"); if r == "": print("  no saved game there"); return
	var a: Dictionary = JSON.parse_string(r); var f := FileAccess.open(Daten.pfad(), FileAccess.WRITE); f.store_string(r); f.close(); pruef(Daten.laden(), "laedt"); sp.beginne(); await t(1.5); var h := sp.held.global_position
	pruef(Daten.S.helden.keys() == a.helden.keys() and int(Daten.S.rang) == int(a.rang) and Daten.S.team == a.team, "heroes %s, level %d, team %s" % [Daten.S.helden.keys(), Daten.S.rang, Daten.S.team]); pruef(h.y > sp.welt.h(h.x, h.z) - .6 and sp.welt.sperre(h.x, h.z) < .5, "stands free in %s at %s" % [Daten.REGION[sp.welt.region_nr(h.x, h.z)], h]); print("  offen: ", range(5).filter(func(g: int) -> bool: return Daten.offen(g)), "  Auftraege ", Daten.S.quest, "  Bosse ", Daten.S.bosse); await bild("echt"); sp.hud.oeffne(4); await t(.6); await bild("echt_auftraege")
## enemies while walking: gegner art ...
func b_gegner() -> void:
	sp.beginne(); sp.hud.foto = true; var o := sp.welt.auf(-190, 380); await hin(o); var i := 0
	for art: String in was.slice(1):
		for f: Feind in sp.feinde.duplicate(): f.queue_free()
		sp.feinde.clear(); await t(.2); var f := sp.neu(art, "glut", 3, sp.welt.auf(o.x, o.z + 13), true); sp.held.schutz = 9; f.wecke(); sp.kamart = "titel"; sp.fov = 40
		for k in 40: await t(.05); if absf(f.global_position.z - o.z) < 9.5: break
		var gh: float = Daten.FEIND[art].h; for k in 4: var m := f.global_position + Vector3(0, gh * .5, 0); sp.kamfest = Transform3D(Basis(), m + Vector3(1.6 + gh * 1.7, .4, -.4)).looking_at(m, Vector3.UP); await t(.13); await bild("gegner_%s_%d" % [art, k])
		sp.kamart = ""; await hin(o); i += 1
func b_lizenz() -> void:
	sp.beginne(); sp.hud.foto = false; await t(.4); sp.hud.oeffne(5); await t(.4); await bild("optionen"); sp.hud._lizenzen(); await t(.5); await bild("lizenz"); var x := Hud.lizenztext(); pruef(x.contains("SIL OPEN FONT LICENSE") and x.contains("Permission is hereby granted") and x.contains("CC0") and x.contains("FreeType"), "licence texts complete (%d characters)" % x.length())
	var P: Node = sp.hud.C.find_child("Lizenzen", false, false); pruef(P != null, "window open"); if P: P.get_child(0).get_child(1).pressed.emit(); await t(.3); pruef(sp.hud.C.find_child("Lizenzen", false, false) == null, "window closes")
## every menu page, every conversation and every quest text as a picture: does all text fit?
func b_seiten() -> void:
	sp.beginne(); sp.hud.foto = false; await t(.4); team(["riku", "yuna", "shin"]); Daten.S.licht = 1800
	for i in 6: sp.hud.oeffne(i); await t(.6); await bild("s_%d" % i)
	sp.hud.gehe("spiel"); var n := 0
	for q: Array in [["bram", "haupt", [0, 0, 0]], ["bram", "haupt", [1, 1, 0]], ["bram", "haupt", [2, 0, 0]], ["bram", "haupt", [3, 0, 0]], ["bram", "haupt", [5, 0, 0]], ["bram", "haupt", [6, 0, 0]], ["mei", "mei", [-1, 0, 0]], ["mei", "mei", [0, 1, 6]], ["mei", "mei", [1, 1, 0]], ["mei", "mei", [2, 1, 0]]]:
		Daten.S.quest[q[1]] = q[2]; Daten.S.beeren = 6; sp.hud.rede(q[0]); var L: Array = sp.hud.rd.L
		for i in L.size(): sp.hud.rd.i = i; sp.hud.rd.z = 999.0; await t(.12); await bild("r_%02d" % n); n += 1
		sp.hud.gehe("spiel"); await t(.1)
	pruef(n > 20, "%d lines of conversation shown" % n)
func b_ohneskin() -> void:      # humans have no second look; old saved games with a deleted skin load normally
	sp.beginne(); var h := sp.held; var w: String = h.wer; Daten.S.helden[w].skin = "gibtsnicht"; Daten.speichern(); Daten.neu(); pruef(Daten.laden() and Daten.skin(w) == "" and Daten.figur(w) == w and Daten.vollbild(w) == "v_" + w, "old saved game falls back to the original")
	h.werde(w); await hin(Vector3(-20, 0, 380)); an("vor"); await t(1.0); aus("vor"); pruef(h.fig != null and h.fig.visible and h.fig.tuch == null, "figure is the original"); await bild("os_lauf")
	sp.hud.oeffne(1); await t(.7); await bild("os_menue"); var L: Array = sp.hud.knoepfe.filter(func(k: Array) -> bool: return (k[0] as Rect2).size == Vector2(62, 62)); pruef(L.size() == 4, "only team slots in the hero menu (%d)" % L.size())
	sp.hud.titel(); sp.hud.t_wahl = "mensch"; await t(2.2); await bild("os_titel")
func b_tierschlag() -> void:      # every attack chain from the side, picture shortly before and at the hit
	sp.beginne(); var h := sp.held; for w: String in (was.slice(1) if was.size() > 1 else ["fenja", "borok", "nival", "kiro"]):
		sp.hole_held(w); if not w in Daten.S.team: Daten.S.team[1] = w
		h.werde(w); await _wiese(1); var f: Feind = sp.feinde[0]; f.lp = 99999; f.global_position = sp.welt.auf(h.global_position.x, h.global_position.z - 2.6); f.heim = f.global_position; h.schutz = 99; sp.kamyaw = 1.15; sp.kamnick = -.10; sp.weit = 3.6; await t(.8); var lp0 := f.lp; var j := 0
		for i in Held.folgen(Daten.stil(w)).size():
			await tipp("angriff", .04); var z0 := Time.get_ticks_msec(); while h.schlag.is_empty() and Time.get_ticks_msec() - z0 < 600: await get_tree().process_frame
			if h.schlag.is_empty(): pruef(false, "%s strike %d starts" % [w, i]); break
			var tt: float = h.schlag.t[0]; while h.st < tt * .72 and h.zu == "schlag": await get_tree().process_frame
			await bild("ts_%s_%d" % [w, j]); j += 1; while h.st < tt + .05 and h.zu == "schlag": await get_tree().process_frame
			await bild("ts_%s_%d" % [w, j]); j += 1; while h.zu == "schlag" and h.st < float(h.schlag.t[-1]) + .16: await get_tree().process_frame
		pruef(f.lp < lp0, "%s hits (%d damage)" % [w, int(lp0 - f.lp)]); await t(.5)
func b_tierkraft() -> void:
	sp.beginne(); var h := sp.held; sp.kamnick = -.2; for w: String in (was.slice(1) if was.size() > 1 else ["fenja", "borok", "nival", "kiro"]):
		sp.hole_held(w); if not w in Daten.S.team: Daten.S.team[1] = w
		h.werde(w); await _wiese(4); sp.kamyaw = .5; sp.weit = 6.5; await t(.5); var s0 := 0.0; for f in sp.feinde: s0 += f.lp
		await tipp("fertigkeit", .04); for i in 4: await t([.10, .14, .16, .22][i]); await bild("tk_%s_e%d" % [w, i])
		await t(1.0); var s1 := 0.0; for f in sp.feinde: s1 += maxf(f.lp, 0)
		pruef(s1 < s0, "%s skill hits (%d)" % [w, int(s0 - s1)]); await _wiese(4); sp.kamyaw = .5; await t(.4); h.energie[w] = 99.0; s0 = 0; for f in sp.feinde: s0 += f.lp
		await tipp("sternenkraft", .04); for i in 7: await t([.35, .35, .25, .25, .30, .40, .6][i]); await bild("tk_%s_q%d" % [w, i])
		await t(3.5); s1 = 0; for f in sp.feinde: s1 += maxf(f.lp, 0) if is_instance_valid(f) else 0.0
		pruef(s1 < s0, "%s star power hits (%d)" % [w, int(s0 - s1)]); pruef(h.zu in ["boden", "schlag"] and h.velocity.length() < 3, "%s stands again (%s)" % [w, h.zu])
	tempo("Tierkraefte")
func b_tierweg() -> void:
	sp.beginne(); var h := sp.held; for w: String in (was.slice(1) if was.size() > 1 else ["fenja", "kiro"]):
		sp.hole_held(w); if not w in Daten.S.team: Daten.S.team[1] = w
		h.werde(w); await hin(Vector3(118, 0, 372)); sp.kamyaw = 0; sp.kamnick = -.14; sp.weit = 4.0; var a := h.global_position; await t(.6); await bild("tw_%s_0" % w); an("vor"); await t(2.0); pruef(a.distance_to(h.global_position) > 7, "%s walks (%.1f m)" % [w, a.distance_to(h.global_position)]); sp.kamyaw += 1.2; await t(.25); await bild("tw_%s_1" % w); sp.kamyaw -= 1.2; an("rennen"); await t(.9); await bild("tw_%s_2" % w); aus("rennen"); await tipp("springen"); await t(.25); await bild("tw_%s_3" % w); await t(1.0); await tipp("ausweichen"); await t(.14); await bild("tw_%s_4" % w); aus("vor"); await t(.6)
		var p := Vector3.ZERO; var di := Vector3.ZERO; seed(5)
		for i in 40000: var x := randf_range(-900, 900); var z := randf_range(-300, 900); var q := randf() * TAU; var d := Vector3(cos(q), 0, sin(q)); var h0 := sp.welt.h(x, z); if h0 > 3 and sp.welt.h(x + d.x * 5, z + d.z * 5) > h0 + 11 and sp.welt.h(x + d.x * 9, z + d.z * 9) > h0 + 16 and absf(sp.welt.h(x - d.x * 4, z - d.z * 4) - h0) < 1.5 and sp.wasser(Vector3(x, h0, z)) < h0: p = Vector3(x, h0, z); di = d; break
		await hin(p); sp.kamyaw = atan2(-di.x, -di.z); an("vor"); await t(2.0); pruef(h.zu == "klettern", "%s climbs (%s)" % [w, h.zu]); sp.kamyaw += .9; await t(.6); await bild("tw_%s_5" % w); aus("vor")
		await hin(sp.welt.auf(118, 300) + Vector3(0, 60, 0)); h.velocity = Vector3.ZERO; sp.kamyaw = 0; await t(.5); await tipp("springen"); an("vor"); await t(1.4); sp.kamyaw = .7; await t(.3); pruef(h.zu == "gleiten", "%s glides (%s)" % [w, h.zu]); await bild("tw_%s_6" % w); aus("vor")
		var s: Array = sp.welt.info.seen[0]; await hin(Vector3(s[0], s[3] + .5, s[1])); await t(1); an("vor"); await t(1.2); pruef(h.zu == "schwimmen", "%s swims (%s)" % [w, h.zu]); await bild("tw_%s_7" % w); aus("vor")
	tempo("animal on the move")
## pictures for the project page, without display: werbung <world> "name hero x z view hour distance side height aim kind, ..." ; view = where the hero looks (degrees), the camera stands "side" degrees off behind (180 = from the front)
func b_tierwerbung() -> void: await b_werbung()
func b_werbung() -> void:
	Daten.S.bosse = ["titan", "erzmagier", "wolf", "koloss", "glutritter"]; Daten.S.welt = was[1]; Daten.S.pos = []; if was[1] != "haupt": Daten.S.ankunft = "tor_haupt"
	sp.beginne(); if was[1] != "haupt": await neue_welt()
	sp.hud.foto = true; var h := sp.held
	for s: String in " ".join(was.slice(2)).split(","):
		var q := s.strip_edges().split(" "); if not Daten.S.helden.has(q[1]): sp.hole_held(q[1])
		h.werde(q[1]); sp.himmel.stelle(float(q[5])); var art: String = q[10] if q.size() > 10 else ""; var p := sp.welt.auf(float(q[2]), float(q[3])); await hin(p + (Vector3(0, 75, 0) if art == "gleiten" else Vector3.ZERO)); sp.kamyaw = deg_to_rad(-float(q[4])); h.yaw = sp.kamyaw; h.ziel_yaw = sp.kamyaw; sp.kamnick = -.1; await t(1.4)
		for f: Feind in sp.feinde.duplicate(): f.queue_free()
		sp.feinde.clear(); if art == "gleiten": h.velocity = Vector3.ZERO; await tipp("springen"); an("vor"); await t(1.3)
		if art in ["laufen", "rennen"]: an("vor"); (an if art == "rennen" else aus).call("rennen"); await t(1.0)
		if art == "schlag": h.kampf_t = 5; await tipp("angriff"); await t(.24)
		var o := h.global_position; var g := h.hoehe; var y := h.yaw + deg_to_rad(float(q[7])); var k := o + Vector3(sin(y), 0, cos(y)) * float(q[6]) + Vector3(0, g * .6 + float(q[8]), 0); k.y = maxf(k.y, sp.welt.h(k.x, k.z) + .35); var z := o + Vector3(-sin(y), 0, -cos(y)) * float(q[9]) + Vector3(0, g * .62, 0)
		sp.kamart = "titel"; sp.fov = 46; sp.kamfest = Transform3D(Basis(), k).looking_at(z, Vector3.UP); sp.kam.fov = 46; await t(.35 if art == "" else .06); await bild("werb_" + q[0]); aus("vor"); aus("rennen"); sp.kamart = "spiel"; await t(.2)
## the whole story in one go: all quests, conversations, rewards, seals, worlds and the ending. Distances are skipped, enemies are defeated by damage ("boss" checks the fights, "raetsel" the puzzles)
func _taste(a: String) -> void:      # menus and conversations only listen to real keys
	for e in InputMap.action_get_events(a): if e is InputEventKey: for d: bool in [true, false]: var k: InputEventKey = e.duplicate(); k.pressed = d; Input.parse_input_event(k); await t(.04)
## jump into the updraft from its rim, open the glider, let go of the keys: the wind carries you up to Aeris
func _aufstieg(W: Dictionary) -> void:
	var h := sp.held; await hin(W.p + Vector3(5, .5, 0)); await t(.3); await tipp("springen"); await t(.35); await tipp("springen"); var z0 := Time.get_ticks_msec(); while h.global_position.y < 426 and Time.get_ticks_msec() - z0 < 50000:
		await t(.1); if h.zu == "luft" and h.velocity.y < 0: await tipp("springen", .05)
		if was.size() > 1 and was[1] == "spur": print("  %.1f s %s position %s v %s up %.1f stamina %.0f" % [(Time.get_ticks_msec() - z0) / 1000.0, h.zu, (h.global_position - W.p).snappedf(.1), h.velocity.snappedf(.1), sp.aufwind(h.global_position), h.ausd])
	print("  Ascent: height %.0f after %.0f s, %s" % [h.global_position.y, (Time.get_ticks_msec() - z0) / 1000.0, h.zu]); await bild("aufstieg"); await t(.5)
func _landung() -> void:
	var h := sp.held; await t(3.0); await bild("aufstieg_oben"); sp.kamyaw = 0; an("vor"); for i in 90:
		await t(.1); if h.is_on_floor() and h.zu == "boden": break
		if h.zu == "gleiten" and Vector2(h.global_position.x - 40, h.global_position.z + 205).length() < 14: aus("vor"); await tipp("angriff")      # plunging attack into the arena
	aus("vor"); await t(.5); pruef(h.is_on_floor() and h.global_position.y > 400, "landed on Aeris: height %.0f, %s" % [h.global_position.y, h.zu]); await bild("aufstieg_land")
## stand inside hollow buildings: the emergency exit must lead out, but must not trigger at an open wall
func b_fest() -> void:
	sp.beginne(); var h := sp.held; var d: Dictionary = {}; for e: Dictionary in sp.dinge.L: if d.is_empty() and e.art == "raetsel" and e.typ == "saeulen": d = e
	var q: Vector3 = d.t[0].p; await hin(q + Vector3(7, .5, 0)); await t(.6); await geh(q + Vector3(3.2, 0, 0), 4, .5); h.global_position = q + Vector3(0, .35, 0); h.reset_physics_interpolation(); await t(.3); an("vor"); await t(4.5); aus("vor"); await t(.4)
	pruef(Vector2(h.global_position.x - q.x, h.global_position.z - q.z).length() > 1.2, "freed from the pillar shaft: distance %.1f, %s" % [Vector2(h.global_position.x - q.x, h.global_position.z - q.z).length(), h.zu])
## cross-section of the sky island: underside and top by distance and direction
func b_insel() -> void:
	sp.beginne(); await hin(Vector3(57, 432, -190)); await t(.5); for w in 8:
		var Z := []; for r: float in [0, 5, 10, 15, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120]:
			var x := 40 + cos(w * PI / 4) * r; var z := -240 + sin(w * PI / 4) * r; var o := sp.strahl(Vector3(x, 520, z), Vector3(x, 330, z)); var u := sp.strahl(Vector3(x, 250, z), Vector3(x, 500, z)); Z.append("%d:%s-%s" % [r, "%.0f" % u.position.y if u else "x", "%.0f" % o.position.y if o else "x"])
		print("  direction %d degrees: %s" % [w * 45, " ".join(Z)])
func b_aeris() -> void:
	sp.beginne(); Daten.S.bosse = ["titan", "erzmagier", "wolf", "koloss", "glutritter"]; Daten.S.quest.haupt = [4, 0, 0]; sp.dinge.pruefe_wind(); await hin(Vector3(40, 0, -240)); await t(.8); var W: Dictionary = {}; for w: Dictionary in sp.dinge.winde: if w.has("gross"): W = w
	pruef(not W.is_empty(), "updraft is there"); await _aufstieg(W); pruef(int(Daten.S.quest.haupt[0]) == 5, "quest continues %s" % [Daten.S.quest.haupt]); await _landung()
func b_tiergeschichte() -> void: await b_geschichte()
func _dinge(a: String) -> Array: return sp.dinge.L.filter(func(d: Dictionary) -> bool: return d.art == a and d.da)
func _neben(p: Vector3, ab := 1.3) -> void: await hin(Vector3(p.x + ab, p.y, p.z)); schau(p); sp.held.yaw = sp.kamyaw; sp.held.ziel_yaw = sp.kamyaw; await t(.15)
func _plaudere(wer: String) -> void:
	var d: Dictionary = _dinge("person").filter(func(x: Dictionary) -> bool: return x.wer == wer)[0]; await _neben(d.p); for i in 20: if sp.dinge.nah.get("wer", "") != wer: await t(.1)
	await tipp("aktion"); await t(.2); pruef(sp.hud.modus == "rede", "%s talks (%s)" % [wer, sp.hud.modus])
	for i in 30:
		if sp.hud.modus != "rede": break
		if sp.hud.rd.i == sp.hud.rd.L.size() - 1 and sp.hud.rd.w.size(): await t(.4); sp.hud.rd.z = 999.0; await t(.2); sp.hud._druecke((sp.hud.knoepfe[-1][0] as Rect2).get_center())
		else: await _taste("aktion")
		await t(.08)
	pruef(sp.hud.modus == "spiel", "conversation with %s ends" % wer)
func _raeume(i: int) -> void:
	var q: Array = sp.welt.info.lager[i]; await hin(Vector3(q[0] + 9, q[1] + 1, q[2])); for k in 40: if not (sp.lager.has(i) and sp.lager[i].da): await t(.1)
	if not sp.lager.has(i): pruef(false, "camp %d appears" % i); return
	for f: Variant in sp.lager[i].f.duplicate(): if is_instance_valid(f) and f.lp > 0: f.schild = 0; sp.schaden(f, 1e6, "", 1, f.mitte())
	await t(.3)
func _erschlage(a: String) -> void:
	var o: Dictionary = sp.welt.info.orte[Daten.hier().boss.find_key(a)]; await hin(Vector3(o.x + 14, o.y + 1.5, o.z + (12 if a != "nyxar" else 28))); var F := []; for k in 40: F = sp.feinde.filter(func(f: Feind) -> bool: return f.art == a); if F.is_empty(): await t(.1)
	pruef(F.size() == 1, "%s waits in its place" % a); if F.is_empty(): return
	F[0].wecke(); await t(.3); F[0].schild = 0; sp.schaden(F[0], 1e7, "", 1, F[0].mitte()); await t(.4); pruef(a in Daten.S.bosse, "%s defeated, main quest %s, world gates %s" % [a, Daten.S.quest.haupt, Daten.S.quest.tor]); await t(5.6)
func _durch(k: String) -> void: var o: Dictionary = sp.welt.info.orte[k]; await hin(sp.welt.auf(o.x, o.z).lerp(sp.vor_tor(k), .45)); await t(.3); await tipp("aktion"); await neue_welt()
func b_geschichte() -> void:
	var tier := Daten.modus == "tier"; sp.beginne(); await t(.5); var Q: Dictionary = Daten.S.quest; pruef(Daten.S.helden.size() == 1 and Q.haupt == [0, 0, 0] and Daten.S.bosse.is_empty(), "new game with %s" % [Daten.S.helden.keys()])
	await hin(Vector3(-120, 0, 560)); await t(.6); pruef(Q.haupt[1] == 1, "arrived in the village"); await _plaudere("bram"); pruef(Q.haupt[0] == 1, "quest 1 done"); var L0 := range(sp.welt.info.lager.size()).filter(func(i: int) -> bool: return int(sp.welt.info.lager[i][3]) == 0); print("  Camps in Linden Valley: ", L0.size())
	await _raeume(L0.pop_front()); await _raeume(L0.pop_front()); pruef(Q.haupt == [1, 1, 0], "two camps cleared %s" % [Q.haupt]); await _plaudere("bram"); pruef(Q.haupt[0] == 2 and Daten.S.helden.has("borok" if tier else "riku") and Q.jagd[0] == 0, "second hero joined: %s, Bram's list open" % [Daten.S.team])
	await _plaudere("mei"); pruef(Q.mei[0] == 0, "Mei's quest is there"); var B := _dinge("beere"); pruef(B.size() >= 6, "%d berries in the world" % B.size()); for i in mini(7, B.size()): await _neben(B[i].p, .9); await tipp("aktion"); await t(.15)
	pruef(Q.mei[1] == 1, "berries collected (%d)" % Daten.S.beeren); await _plaudere("mei"); pruef(Q.mei[0] == 1, "Mei's puzzle book"); var R := _dinge("raetsel").filter(func(d: Dictionary) -> bool: return sp.welt.sperre(d.p.x, d.p.z) < .4); pruef(R.size() >= 3, "%d puzzles reachable without a seal" % R.size())
	for i in 3: await hin(R[i].p + Vector3(6, 1, 6)); sp.dinge.geloest(R[i]); await t(1.2)
	pruef(Q.mei == [1, 1, 0], "three puzzles count %s" % [Q.mei]); await _plaudere("mei"); var K := _dinge("truhe").filter(func(d: Dictionary) -> bool: return sp.welt.sperre(d.p.x, d.p.z) < .4 and d.p.y < 380); pruef(K.size() >= 12, "%d star buds reachable without a seal" % K.size())
	for d: Dictionary in K.slice(0, 14): if Q.mei[1] == 0: await _neben(d.p, 1.5); await tipp("aktion"); await t(.75)
	pruef(Q.mei == [2, 1, 0], "twelve buds opened %s, %d treasures" % [Q.mei, Daten.S.truhen.size()]); await _plaudere("mei"); pruef(Q.mei[0] == 3 and Daten.S.helden.has("kiro" if tier else "emi"), "Mei's reward: %s" % [Daten.S.helden.keys()]); await _plaudere("mei")
	await hin(Vector3(-20, 0, 380)); for q: Array in [["tropf", 8], ["dornwolf", 6], ["waechter", 3], ["magier", 4]]:
		for i: int in q[1]: var f := sp.neu(q[0], "frost" if q[0] in ["tropf", "magier"] else "", 3, sp.welt.auf(sp.held.global_position.x + 5, sp.held.global_position.z + 3 * (i % 3))); await t(.12); f.schild = 0; sp.schaden(f, 1e6, "", 1, f.mitte())
	pruef(Q.jagd[0] == 4, "Bram's list: %s" % [Q.jagd]); for i in 6: if Q.jagd[0] == 4: await _raeume(L0.pop_front())
	pruef(Q.jagd[0] == 5, "Bram's list completed"); await _erschlage("titan"); pruef(Q.haupt[0] == 3 and Daten.offen(1) and not Daten.offen(2) and Q.tor[0] == 0, "Rose Grove open"); await _plaudere("bram")
	await _erschlage("erzmagier"); pruef(Daten.offen(2) and not Daten.offen(3), "Golden Cliffs open"); await _erschlage("wolf"); pruef(Daten.offen(3) and not Daten.offen(4), "Frost Ridge open"); await _erschlage("koloss"); pruef(Daten.offen(4), "Ember Waste open"); await _plaudere("bram")
	await _durch("tor_selun"); Q = Daten.S.quest; pruef(sp.welt.art == "selun" and Q.tor == [0, 1, 0], "in Selun %s" % [Q.tor]); for i in 2: await _raeume(i)
	pruef(Q.tor[1] == 2, "camps in Selun %s" % [Q.tor]); await _erschlage("mondriese"); pruef(Daten.S.helden.has("nival" if tier else "luna"), "reward from Selun: %s" % [Daten.S.helden.keys()]); await _durch("tor_haupt"); pruef(sp.welt.art == "haupt", "back in the valley"); Q = Daten.S.quest
	await _durch("tor_solmar"); Q = Daten.S.quest; pruef(sp.welt.art == "solmar" and Q.tor[0] == 1, "in Solmar %s" % [Q.tor]); for i in 3: await _raeume(i)
	await _erschlage("sonnenkoloss"); pruef(Q.tor[0] == 2, "world gates done %s" % [Q.tor]); await _durch("tor_haupt"); Q = Daten.S.quest; await _erschlage("glutritter"); pruef(Q.haupt[0] == 4, "four shards %s" % [Q.haupt])
	Daten.speichern(); var alt := JSON.stringify(Daten.S.quest); Daten.neu(); pruef(Daten.laden() and JSON.stringify(Daten.S.quest.haupt.map(func(x: Variant) -> int: return int(x))) == JSON.stringify(JSON.parse_string(alt).haupt.map(func(x: Variant) -> int: return int(x))), "progress saved and loaded"); sp.beginne(); await t(.5); Q = Daten.S.quest
	await hin(Vector3(40, 0, -240)); await t(1.0); pruef(int(Q.haupt[1]) == 1, "updraft open %s" % [Q.haupt]); var h := sp.held; var W: Dictionary = {}; for w: Dictionary in sp.dinge.winde: if Vector2(w.p.x - 40, w.p.z + 240).length() < 20: W = w
	pruef(not W.is_empty(), "updraft stands at the pillar"); if W: await _aufstieg(W)
	aus("vor"); pruef(int(Q.haupt[0]) == 5, "flew to Aeris on the updraft: height %.0f, %s, %s" % [h.global_position.y, h.zu, Q.haupt]); await _landung(); await _erschlage("nyxar"); pruef(int(Q.haupt[0]) == 6 and Daten.S.waffen.has("sternkralle" if tier else "sternenwind"), "story finished %s, level %d" % [Q.haupt, Daten.S.rang])
	await t(3); sp.setze(sp.welt.auf(118, 372)); await t(1); await _plaudere("bram"); Daten.speichern(); Daten.neu(); pruef(Daten.laden() and Daten.S.bosse.size() == 8, "final state loads, all eight bosses defeated"); sp.beginne(); await t(1); for i in 6: sp.hud.oeffne(i); await t(.3); sp.hud.gehe("spiel")
	pruef(sp.laeuft and sp.held.zu == "boden", "the game goes on after the ending (%s)" % sp.held.zu)
## swimming pose from the side and from behind: the head must be above water. schwimm hero ...
func b_schwimm() -> void:
	sp.beginne(); var h := sp.held; for w: String in was.slice(1):
		if not Daten.S.helden.has(w): sp.hole_held(w)
		h.werde(w); var s: Array = sp.welt.info.seen[0]; await hin(Vector3(s[0], s[3] + .5, s[1])); await t(1); sp.kamnick = -.10; sp.weit = 3.2; an("vor"); await t(1.0); await bild("sw_%s_0" % w); sp.kamyaw += 1.3; await t(.25); await bild("sw_%s_1" % w); aus("vor"); await t(.8)
		var kopf := h.fig.welt("head").origin.y; pruef(h.zu == "schwimmen" and kopf > s[3] - .02, "%s: head %.2f m above water" % [w, kopf - s[3]])
## single taps in different rhythms: every tap during a strike must trigger the next one. tierklick [hero ...]
func b_tierklick() -> void:
	sp.beginne(); var h := sp.held; for w: String in (was.slice(1) if was.size() > 1 else ["fenja", "borok", "nival", "kiro"]):
		sp.hole_held(w); if not w in Daten.S.team: Daten.S.team[1] = w
		h.werde(w)
		for takt: float in [.30, .45, .60, .75]:
			await _wiese(1); var f: Feind = sp.feinde[0]; f.lpm = 999999; f.lp = 999999; f.pause = 99; f.global_position = sp.welt.auf(h.global_position.x, h.global_position.z - 2.4); f.heim = f.global_position; schau(f.global_position); h.schutz = 99; await t(1.0); print("   before striking: hero ", h.global_position, " ", h.zu, " Gegner ", f.global_position, " ", f.zu); var lp0 := f.lp; var F := []; var tr := 0; var lp := f.lp
			for i in 10:
				_ev("angriff", true); var z0 := Time.get_ticks_msec(); while Time.get_ticks_msec() - z0 < takt * 1000:
					await get_tree().physics_frame; if Time.get_ticks_msec() - z0 > 50: aus("angriff")
					var k := h.folge if h.zu == "schlag" else -1; if F.is_empty() or F[-1] != k: F.append(k)
					if f.lp < lp: tr += 1; lp = f.lp
			await t(1.0); print("  %s rhythm %.2f: chain %s, %d hits, %d damage, distance %.1f, enemy %s" % [w, takt, F, tr, lp0 - f.lp, f.global_position.distance_to(h.global_position), f.zu])
			pruef(range(Held.folgen(Daten.stil(w)).size()).all(func(k: int) -> bool: return k in F) or takt > .7, "%s rhythm %.2f: full chain" % [w, takt]); pruef(tr >= 4, "%s rhythm %.2f hits" % [w, takt])
## choosing a mode: cards, separate saved games, menus, Star Call only with figures of that mode
func b_tiermodus() -> void:
	sp.hud.titel(); await t(4.0); await bild("tm_0"); pruef(sp.hud.t_wahl == "" and sp.hud.knoepfe.size() >= 2, "title screen asks for human or animal"); sp.hud._druecke((sp.hud.knoepfe[1][0] as Rect2).get_center()); await t(.6)
	pruef(Daten.modus == "tier" and Daten.S.team.all(func(n: String) -> bool: return n == "" or Daten.ist_tier(n)), "animal mode: team %s" % [Daten.S.team]); await bild("tm_1"); Daten.S.intro = true; sp.beginne(); await t(1.0); pruef(sp.held.wer == "fenja" and sp.held.vier(), "hero is %s" % sp.held.wer); await hin(Vector3(118, 0, 372))
	for w: String in ["borok", "nival", "kiro"]: sp.hole_held(w)
	pruef(Daten.liste().size() == 4 and Daten.S.helden.keys().all(func(n: String) -> bool: return Daten.ist_tier(n)), "only animals owned"); var gut := true
	for s in [4, 5]: for n: String in Daten.rufheld(s): gut = gut and Daten.ist_tier(n)
	for w: String in Daten.waffen(): gut = gut and Waffe.D[w][1] in ["kralle", "dolch"]
	pruef(gut, "Star Call only gives animals, claws and knives"); sp.hud.oeffne(1); await t(.7); await bild("tm_2"); _skinknopf(1); await t(.9); pruef(Daten.skin("fenja") == "fenja_rot", "coat changed (%s)" % Daten.skin("fenja")); await bild("tm_3"); sp.hud.tab = 2; await t(.7); await bild("tm_4"); sp.hud.gehe("spiel"); await t(.5); Daten.S.licht = 777; Daten.speichern(); Daten.waehle("mensch"); if not Daten.gibt_es(): Daten.neu()
	pruef(Daten.S.licht != 777 and not Daten.S.team.any(func(n: String) -> bool: return Daten.ist_tier(n)), "humans have their own saved game: %s" % [Daten.S.team]); Daten.speichern(); Daten.waehle("tier"); pruef(Daten.laden() and Daten.S.licht == 777 and Daten.skin("fenja") == "fenja_rot", "animal save loaded unchanged"); sp.hud.titel(); await t(4.0); await bild("tm_5")


## climbing many real walls: wand [count] [seed]
func b_wand() -> void:
	var zahl := int(was[1]) if was.size() > 1 else 16; sp.beginne(); sp.friede = true; await t(.5); var h := sp.held; var W := sp.welt; var r := RandomNumberGenerator.new(); r.seed = int(was[2]) if was.size() > 2 else 3; var gut := 0; var v := 0; var k := 0
	while k < zahl and v < 90000:
		v += 1; var x := r.randf_range(-1700, 1700); var z := r.randf_range(-1700, 1700); var nn := W.normale(x, z)
		if W.h(x, z) < 6 or nn.y > .50: continue
		var d := -Vector3(nn.x, 0, nn.z).normalized(); var fuss := Vector3.INF; var oben := Vector3.INF
		for i in 26: var q := W.auf(x - d.x * i * .5, z - d.z * i * .5); if W.normale(q.x, q.z).y > .86: fuss = q; break
		for i in 40: var q := W.auf(x + d.x * i * .5, z + d.z * i * .5); if W.normale(q.x, q.z).y > .86: oben = q; break
		if fuss == Vector3.INF or oben == Vector3.INF or oben.y - fuss.y < 7 or oben.y - fuss.y > 26 or W.wasser(fuss.x, fuss.z) > -1e6: continue
		k += 1; h.velocity = Vector3.ZERO; h._zu("boden"); await hin(fuss - d * 1.0); h.ausd = 100.0; sp.kamyaw = atan2(-d.x, -d.z); an("vor"); var flips := 0; var alt := h.zu; var s := ""; var ti := 0.0; var klet := 0.0; var maxy := h.global_position.y; var weg_ := 0.0
		Engine.time_scale = 5.0
		while ti < 16.0:
			await get_tree().physics_frame; ti += get_physics_process_delta_time(); if h.zu == "klettern": klet += get_physics_process_delta_time()
			if h.zu != alt: flips += 1; s += h.zu[0]; alt = h.zu
			maxy = maxf(maxy, h.global_position.y); if h.global_position.y > oben.y - .4 and h.zu == "boden" and h.is_on_floor(): break
		Engine.time_scale = 1.0; aus("vor"); var da := h.global_position.y > oben.y - .6; gut += int(da); printerr("  %s Wall %2d  height %4.1f  climbed %4.1f  %4.1f s (climbing %4.1f)  stamina %3.0f  changes %d %s  place %.0f/%.0f" % ["ok      " if da else "FAILED  ", k, oben.y - fuss.y, maxy - fuss.y, ti, klet, h.ausd, flips, s.left(24), x, z]); await t(.05)
	pruef(gut >= zahl * .9, "%d of %d walls climbed" % [gut, zahl])

## photograph walking and climbing from the side in the game: gang [hero]
func b_gang() -> void:
	sp.beginne(); sp.friede = true; var h := sp.held; if was.size() > 1: sp.hole_held(was[1]); h.wechsel_t = 0; h.werde(was[1])
	var n := h.wer; sp.hud.foto = true; await hin(Vector3(118, 0, 372)); var L := []
	var F := func(seit: float, hoch: float) -> void: sp.kamart = "fest"; sp.fov = 34; var m := h.global_position + Vector3(0, .85, 0); var v := h.vorn(); var s := v.cross(Vector3.UP); sp.kamfest = Transform3D(Basis(), m + s * seit + v * 1.6 + Vector3(0, hoch, 0)).looking_at(m, Vector3.UP); await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var b := get_viewport().get_texture().get_image(); b.resize(960, 540); L.append(b.get_region(Rect2i(250, 20, 460, 500))); sp.kamart = "spiel"
	sp.kamyaw = 0; an("vor"); await t(1.0); for i in 4: await t(.11); await F.call(-4.6, .4)
	an("rennen"); await t(.8); for i in 4: await t(.09); await F.call(-4.6, .4)
	aus("rennen"); aus("vor"); await t(.4); var W := sp.welt; var ww: Array = [[-1177, -719], [730, 49], [519, -11]][0]; var nn := W.normale(ww[0], ww[1]); var d := -Vector3(nn.x, 0, nn.z).normalized(); var q := W.auf(ww[0], ww[1]); for i in 26: q = W.auf(ww[0] - d.x * i * .5, ww[1] - d.z * i * .5); if W.normale(q.x, q.z).y > .86: break
	await hin(q - d); h.ausd = 100; sp.kamyaw = atan2(-d.x, -d.z); an("vor"); await t(1.9); for i in 4: await t(.17); await F.call(-3.6, 1.0)
	an("rechts"); await t(.4); await F.call(-3.0, 1.2); aus("rechts"); var u := 0.0
	while h.zu == "klettern" and u < 9: await get_tree().process_frame; u += get_process_delta_time()
	for i in 3: await F.call(-3.4, .8); await t(.05)
	aus("vor"); var B := Image.create(460 * 8, 500 * 2, false, Image.FORMAT_RGB8); for i in L.size(): var b: Image = L[i]; b.convert(Image.FORMAT_RGB8); B.blit_rect(b, Rect2i(0, 0, 460, 500), Vector2i(i % 8 * 460, i / 8 * 500))
	B.resize(1840, 500); B.save_png("res://shots/gang_%s.png" % n); pruef(true, "pictures taken")
