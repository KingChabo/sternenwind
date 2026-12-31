extends Node3D
## Photo studio: tools/gpu.sh res://studio.tscn -- fig kaya   -> shots/<name>.png with all views in one run
const STAND := {"hips": Vector3(0, .10, .035), "spine": Vector3(.02, -.03, -.045), "chest": Vector3(0, -.04, -.03), "neck": Vector3(0, .05, .02), "head": Vector3(-.02, .10, .05), "uarmR": Vector3(.06, .10, -.60), "larmR": Vector3(.30, 0, -.04), "uarmL": Vector3(-.10, -.1, .56), "larmL": Vector3(.42, 0, .10), "fingAR": Vector3(.0, 0, -.25), "fingBR": Vector3(0, 0, -.3), "ulegR": Vector3(.03, 0, .0), "ulegL": Vector3(.10, .12, -.10), "llegL": Vector3(-.16, 0, 0), "footL": Vector3(.05, 0, .04)}
const RUHE := {"hips": Vector3(0, .05, .02), "spine": Vector3(.03, -.02, -.02), "chest": Vector3(-.01, -.03, -.01), "neck": Vector3(-.05, .03, .01), "head": Vector3(.03, .04, .02), "schulR": Vector3(0, 0, -.04), "uarmR": Vector3(.03, .05, -.63), "larmR": Vector3(.24, 0, .02), "handR": Vector3(.05, 0, .06), "fingAR": Vector3(0, 0, -.16), "fingBR": Vector3(0, 0, -.22), "daumR": Vector3(-.26, -.26, 0), "ulegR": Vector3(.0, 0, -.045), "footR": Vector3(0, 0, .03), "ulegL": Vector3(.05, .10, .030), "llegL": Vector3(-.10, 0, 0), "footL": Vector3(.05, .05, -.03)}
const LAUF := {"hips": Vector3(-.16, .16, 0), "spine": Vector3(-.10, -.1, 0), "chest": Vector3(-.05, -.18, 0), "neck": Vector3(.12, .06, 0), "head": Vector3(.14, .06, 0), "uarmR": Vector3(-.85, 0, -.62), "larmR": Vector3(1.1, 0, 0), "uarmL": Vector3(.75, 0, .60), "larmL": Vector3(1.5, 0, 0), "fingAR": Vector3(0, 0, -.8), "fingBR": Vector3(0, 0, -1.), "ulegR": Vector3(1.15, 0, .04), "llegR": Vector3(-.95, 0, 0), "footR": Vector3(.1, 0, 0), "ulegL": Vector3(-.45, 0, -.04), "llegL": Vector3(-.95, 0, 0), "footL": Vector3(-.5, 0, 0)}
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a[0] == "ort": await _ort(a.slice(1)); get_tree().quit(); return
	_licht()
	if a[0] == "mund": await _mund(a[1]); get_tree().quit(); return
	if a[0] == "portraet": await _portraet(a.slice(1)); get_tree().quit(); return
	if a[0] == "anim": await _anim(a.slice(1)); get_tree().quit(); return
	if a[0] == "zyklus": await _zyklus(a.slice(1)); get_tree().quit(); return
	if a[0] == "leib": await _leib(a.slice(1)); get_tree().quit(); return
	if a[0] == "skinbilder": await _skinbilder(a[1]); get_tree().quit(); return
	if a[0] == "skin": await _skin(a[1]); get_tree().quit(); return
	if a[0] == "gast": await _gast(a[1]); get_tree().quit(); return
	if a[0] == "tierbilder": await _tierbilder(a.slice(1)); get_tree().quit(); return
	if a[0] == "tieranim": await _tieranim(a.slice(1)); get_tree().quit(); return
	if a[0] == "tiere": await _tiere(a.slice(1)); get_tree().quit(); return
	if a[0] == "skinprobe": await _skinprobe(a[1]); get_tree().quit(); return
	if a[0] == "leibprobe": await _leibprobe(); get_tree().quit(); return
	if a[0] == "waffen": await _waffen(); get_tree().quit(); return
	var b := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(1200, 200); b.mesh = pm; var m := StandardMaterial3D.new(); m.albedo_color = Color(.62, .70, .74); m.roughness = 1; b.material_override = m; add_child(b)
	await _figuren(a.slice(1)); get_tree().quit()
func _licht() -> void:
	var e := Environment.new(); e.background_mode = Environment.BG_SKY; var sk := ProceduralSkyMaterial.new(); sk.sky_top_color = Color(.36, .60, .92); sk.sky_horizon_color = Color(.86, .93, .98); sk.ground_horizon_color = Color(.86, .93, .98); sk.ground_bottom_color = Color(.6, .7, .78); e.sky = Sky.new(); e.sky.sky_material = sk
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR; e.glow_enabled = true; e.glow_intensity = .5; e.glow_hdr_threshold = 1.05; e.glow_bloom = 0.0; e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.6, .68, .85); e.ambient_light_energy = .7
	e.fog_enabled = true; e.fog_light_color = Color(.86, .93, .98); e.fog_density = .004; e.fog_sky_affect = 0
	var w := WorldEnvironment.new(); w.environment = e; add_child(w); var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 205, 0); s.shadow_enabled = true; s.directional_shadow_max_distance = 14; s.light_color = Color(1, .95, .86); s.light_energy = .62; s.shadow_normal_bias = 1.5; add_child(s)
	RenderingServer.global_shader_parameter_set("sun_dir", s.global_basis.z); RenderingServer.global_shader_parameter_set("sun_col", Vector3(1, .95, .86) * .62); RenderingServer.global_shader_parameter_set("amb_col", Vector3(.50, .53, .66))
func blick(von: Vector3, auf: Vector3, fov: float, gr: Vector2i) -> SubViewport:
	var v := SubViewport.new(); v.size = gr; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(v); var c := Camera3D.new(); c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; c.fov = fov; v.add_child(c); c.look_at_from_position(von, auf); c.current = true; return v
## all figures at once, each in its place; pictures are only rendered once everything has settled
func _figuren(namen: PackedStringArray) -> void:
	var L := []; var g := Vector2i(620, 1240); var k := Vector2i(620, 620)
	for i in namen.size():
		var f := Figur.new(); add_child(f); f.position.x = i * 30.0; f.baue(namen[i]); f.pose(STAND if f.info.has("held") else {}); var h: float = f.info.gross; var o := f.position; var we: float = {"nyxar": 2.5, "titan": 1.35, "koloss": 1.45, "waechter": 1.2, "dornwolf": 1.2}.get(namen[i], 1.0)
		L.append([f, [blick(o + Vector3(.75, 1.15, -3.3) * h * we, o + Vector3(0, .80, 0) * h, 30, g), blick(o + Vector3(-1.5, 1.35, 3.0) * h * we, o + Vector3(0, .80, 0) * h, 30, g), blick(o + Vector3(.36, 1.46, -1.05) * h, o + Vector3(0, 1.43, 0) * h, 27, k), blick(o + Vector3(1.15, 1.55, .60) * h, o + Vector3(0, 1.42, 0) * h, 27, k)], []])
	await get_tree().create_timer(1.3).timeout
	for q: Array in L:
		for v: SubViewport in q[1]: v.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; q[2] = q[1].map(func(v: SubViewport) -> Image: return v.get_texture().get_image()); q[0].pose(LAUF if q[0].info.has("held") else {}); var h: float = q[0].info.gross; q[1][0].get_camera_3d().look_at_from_position(q[0].position + Vector3(1.9, 1.05, -2.8) * h, q[0].position + Vector3(0, .78, 0) * h)
	await get_tree().create_timer(.8).timeout
	for i in L.size():
		var q: Array = L[i]; q[1][0].render_target_update_mode = SubViewport.UPDATE_ONCE; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; q[2].append(q[1][0].get_texture().get_image())
		var o := Image.create(2480, 1240, false, q[2][0].get_format()); var P := [Vector2i(0, 0), Vector2i(620, 0), Vector2i(1860, 0), Vector2i(1860, 620), Vector2i(1240, 0)]
		for z in 5: o.blit_rect(q[2][z], Rect2i(Vector2i.ZERO, q[2][z].get_size()), P[z])
		o.save_png("res://shots/%s.png" % namen[i])
## Landscape with a hero: ort kaya x z view direction (degrees) [hour] [distance] [name]   several places separated by commas
func _ort(a: PackedStringArray) -> void:
	var hi := Himmel.new(); add_child(hi); var w := Welt.new(); add_child(w); var t0 := Time.get_ticks_msec(); w.baue(); print("Welt gebaut ", Time.get_ticks_msec() - t0, " ms"); t0 = Time.get_ticks_msec(); var bt := Bauten.new(); add_child(bt); bt.baue(w); print("Bauten ", Time.get_ticks_msec() - t0, " ms"); var c := Camera3D.new(); c.far = 7000; c.near = .12; c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(c); c.current = true; var f := Figur.new(); add_child(f); f.baue(a[0]); f.pose(STAND)
	for o in " ".join(a.slice(1)).split(","):
		var q := o.strip_edges().split(" "); var p := w.auf(float(q[0]), float(q[1])); var g := deg_to_rad(float(q[2]))
		while w.wasser(p.x, p.z) > -1e6: p = w.auf(p.x + sin(g) * 4.0, p.z + cos(g) * 4.0)
		hi.stelle(float(q[3]) if q.size() > 3 else 10.0); var ab := float(q[4]) if q.size() > 4 else 4.2; f.position = p; f.rotation.y = g + (PI * .86 if ab < 3 else 0.12); var v := Vector3(-sin(g), 0, -cos(g)); p.y += float(q[6]) if q.size() > 6 else 0.0; f.position = p;var k := p - v * ab + Vector3(0, 1.75, 0) + v.cross(Vector3.UP) * .55; k.y = maxf(k.y, w.h(k.x, k.z) + .5) if q.size() < 7 else k.y; c.fov = 45; c.look_at_from_position(k, p + Vector3(0, 1.45, 0) + v * 2.0)
		RenderingServer.global_shader_parameter_set("held_pos", p); w.folge(k, true); await get_tree().create_timer(.5).timeout; var n := Engine.get_frames_drawn(); var t := Time.get_ticks_usec(); await get_tree().create_timer(.7).timeout; var fps := (Engine.get_frames_drawn() - n) * 1e6 / (Time.get_ticks_usec() - t); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/ort_%s.png" % (q[5] if q.size() > 5 else q[0]))
		print("%s  %.0f Bilder/s  %.2f Mio Dreiecke  %d Aufrufe" % [o, fps, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
func _waffen() -> void:
	var i := 0
	for n: String in Waffe.D:
		var w := Waffe.knoten(n); add_child(w); w.position = Vector3((i % 8 - 3.5) * .62, 1.25 if i < 8 else 1.25, 0) + Vector3(0, -2.4 if i >= 8 else 0.0, 0) + Vector3(0, 3.0, 0); w.rotation = Vector3(0, .45, .0); i += 1
	var v := blick(Vector3(0, 3.0, -7.4), Vector3(0, 3.0, 0), 37, Vector2i(1600, 1400)); await get_tree().create_timer(.4).timeout; v.render_target_update_mode = SubViewport.UPDATE_ONCE; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; v.get_texture().get_image().save_png("res://shots/waffen.png")

## movements as a row of pictures: anim held klasse  or  anim held lauf
func _anim(a: PackedStringArray) -> void:
	var L := []
	for zeile in " ".join(a).split(","):
		var q := zeile.strip_edges().split(" "); var kl := q[1]
		if kl == "lauf":
			for art: Array in [["stehen", 0.0], ["kampf", 0.0], ["laufen", 5.6], ["laufen", 5.6], ["laufen", 5.6], ["laufen", 5.6], ["rennen", 8.6], ["rennen", 8.6], ["gleiten", 1.0], ["klettern", 1.0], ["klettern", 1.0], ["schwimmen", 1.0]]: L.append([q[0], art[0], art[1], L.size(), ""])
		else:
			for i in Anim.SCHLAG[kl].size(): for u: float in [0.02, .5, .82] if kl != "gross" else [0.02, .6, .9, 1.4]: L.append([q[0], kl, u, i, q[2]])
	var n := L.size(); var k := 12
	for i in n:
		var d: Array = L[i]; var f := Figur.new(); add_child(f); f.position = Vector3((i % k) * 2.6, -(i / k) * 3.2, 0); f.rotation.y = -.75; f.baue(d[0], "", false); var an := Anim.new(f); var z := {}
		if d[4] == "": an.ph = d[3] * 1.57; an.t = 1; z = an.ziel(d[1], 0.0, d[2])
		else:
			var w := Waffe.knoten(d[4]); var b := BoneAttachment3D.new(); f.skel.add_child(b); var li: bool = d[1] == "bogen"; b.bone_name = "handL" if li else "handR"; b.add_child(w); w.transform = Held.griff(li); var s: Dictionary = Anim.SCHLAG[d[1]][d[3]]
			if li: z = an.bogen(clampf(d[2] * 1.2, 0, 1))
			else: an.greif2 = d[1] != "schwert"; z = an.folge(s.f, s.t[0] * d[2] if d[2] < 1 else s.t[0] * d[2])
		an.setze(z, 0, 0)
	var br := k * 2.6; var ho := ceilf(n / float(k)) * 3.2; var v := blick(Vector3(br / 2 - 1.3, -ho / 2 + 2.5, -30), Vector3(br / 2 - 1.3, -ho / 2 + 2.3, 0), 30, Vector2i(2000, int(2000 * ho / br))); var c := v.get_camera_3d(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = ho; c.far = 80
	await get_tree().create_timer(.5).timeout; v.render_target_update_mode = SubViewport.UPDATE_ONCE; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; v.get_texture().get_image().save_png("res://shots/anim.png")

## pictures for the display: head, whole figure, weapons (transparent background)
func _bild(k: Vector3, z: Vector3, fv: float, gr: Vector2i, n: String) -> void:
	var v := blick(k, z, fv, gr); v.transparent_bg = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; var ev: Environment = get_viewport().find_world_3d().environment.duplicate(); ev.background_mode = Environment.BG_CLEAR_COLOR; ev.glow_enabled = false; ev.fog_enabled = false; (v.get_child(0) as Camera3D).environment = ev; for _i in 4: await RenderingServer.frame_post_draw
	v.get_texture().get_image().save_png("res://assets/ui/%s.png" % n); v.queue_free()
func _portraet(nur := PackedStringArray()) -> void:      # portraet [name ...]: without names, everyone and the weapons
	DirAccess.make_dir_recursive_absolute("res://assets/ui"); var i := 0; Daten.modus = "mensch"; var NL: Array = Array(nur) if nur.size() else Daten.liste()
	for n: String in NL:
		var f := Figur.new(); add_child(f); f.position = Vector3(i * 60, 0, 0); f.baue(n); var an := Anim.new(f); var d: Dictionary = Daten.HELD[n]; var w: String = {"kaya": "sternenwind", "riku": "glutzahn", "yuna": "frostschwinge", "shin": "donnerkeil", "mira": "mondsichel", "taro": "drachenzunge", "selene": "himmelstraene", "arion": "sonnenrichter", "luna": "mondsichel", "emi": "libellenstich"}[n]; var wk := Waffe.knoten(w); var b := BoneAttachment3D.new(); f.skel.add_child(b); var li: bool = d.w == "bogen"; b.bone_name = "handL" if li else "handR"; b.add_child(wk); wk.transform = Held.griff(li); f.setze("mund", 0.0)
		an.ziel("kampf", 0, 0); an.setze(an.bild(Anim.HELDENPOSE[d.w]), 0, 0)
		i += 1; set_meta(n, f)
	await get_tree().create_timer(1.2).timeout; i = 0
	for n: String in NL: var f: Figur = get_meta(n); var k := f.welt("head").origin; var g: float = f.info.gross; var d2: String = Daten.HELD[n].w; await _bild(k + Vector3(-.22, .12, -1.5) * g, k + Vector3(0, .075, 0) * g, 21, Vector2i(256, 256), "p_" + n); await _bild(k + Vector3(-1.0, .15, -5.4) * g * .62, Vector3(k.x - .10, k.y * (.60 if d2 != "speer" else .69), 0), 33 if d2 != "speer" else 40, Vector2i(1100, 1200), "v_" + n)
	if nur.is_empty(): await _waffenbilder(Daten.waffen())
func _waffenbilder(W: Array) -> void:
	var j := 0
	for n: String in W:
		var w := Waffe.knoten(n); add_child(w); var bb := w.mesh.get_aabb(); var l := bb.size.y; var kr: bool = Waffe.D[n][1] == "kralle"; if kr: l = .32
		w.basis = Basis(Vector3(0, 0, 1), .72 if not kr else .42) * (Basis(Vector3.UP, .35 if Waffe.D[n][1] != "bogen" else .15) if not kr else Basis(Vector3.UP, PI - .45) * Basis(Vector3.RIGHT, .55)); w.position = Vector3(j * 5, 40, 0) - w.basis * bb.get_center(); await _bild(Vector3(j * 5, 40, -6), Vector3(j * 5, 40, 0), rad_to_deg(2 * atan(l * .43 / 6)), Vector2i(512, 512), "w_" + n); j += 1

func _skinbilder(n: String) -> void:      # head and full picture per weapon class: skinbilder <name>
	var i := 0; var F := {}; var W := {"schwert": "sternenwind", "gross": "glutzahn", "bogen": "frostschwinge", "speer": "donnerkeil"}
	for k: String in W:
		var f := Figur.new(); add_child(f); f.position = Vector3(i * 60, 0, 0); f.baue(n); var an := Anim.new(f); var wk := Waffe.knoten(W[k]); var b := BoneAttachment3D.new(); f.skel.add_child(b); var li := k == "bogen"; b.bone_name = "handL" if li else "handR"; b.add_child(wk); wk.transform = Held.griff(li); f.setze("mund", 1.0); an.ziel("kampf", 0, 0); an.setze(an.bild(Anim.HELDENPOSE[k]), 0, 0); f.wind(Vector3(1.2, 0, .6)); i += 1; F[k] = f
	await get_tree().create_timer(1.6).timeout
	for k: String in F: var c: Vector3 = F[k].welt("head").origin; if k == "schwert": await _bild(c + Vector3(-.22, .12, -1.5), c + Vector3(0, .075, 0), 21, Vector2i(256, 256), "p_" + n)
	for k: String in F: var c: Vector3 = F[k].welt("head").origin; var sp_: bool = k == "speer"; await _bild(c + Vector3(-1.0, .15, -5.4) * .62, Vector3(c.x - (-.24 if k == "schwert" else .10), c.y * (.60 if not sp_ else .76), 0), {"schwert": 37, "speer": 45}.get(k, 33), Vector2i(1100, 1200), "v_%s_%s" % [n, k])

func _mund(n: String) -> void:      # all mouths side by side, top row from the front, bottom row from below at an angle
	var o := Image.create(4 * 300, 4 * 300, false, Image.FORMAT_RGBA8)
	for i in 8:   # direction per column
		var W := [Vector3(-.45, -.25, -1.6), Vector3(-.45, -.6, -1.5), Vector3(-.9, -.3, -1.3), Vector3(.45, -.6, -1.5), Vector3(.9, -.3, -1.3), Vector3(0, -.6, -1.5), Vector3(-.45, .3, -1.5), Vector3(0, .4, -1.5)]
		var f := Figur.new(); add_child(f); f.position = Vector3(i * 60, 0, 0); f.baue(n); f.setze("mund", 1.0); await get_tree().create_timer(.15).timeout; var k := f.welt("head").origin
		for j in 2:
			var v := blick(k + (Vector3(-.1, .02, -1.0) if j == 0 else W[i]), k + Vector3(0, .05, 0), 12, Vector2i(300, 300)); v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; for _i in 3: await RenderingServer.frame_post_draw
			var b := v.get_texture().get_image(); b.convert(Image.FORMAT_RGBA8); o.blit_rect(b, Rect2i(0, 0, 300, 300), Vector2i(i % 4 * 300, (i / 4 * 2 + j) * 300)); v.queue_free()
	o.save_png("res://shots/mund.png")

## base body from all sides: leib [name …] -> shots/leib_<name>.png (front, angled, side, back) and shots/leib_<name>_nah.png
func _leib(L: PackedStringArray) -> void:
	var e: Environment = null
	for c in get_children(): if c is WorldEnvironment: e = c.environment
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(.80, .86, .91); e.fog_enabled = false
	RenderingServer.directional_shadow_atlas_set_size(8192, true); if L.is_empty(): L = ["leib_w", "leib_m"]
	var i := 0
	for n: String in L:
		var P := Vector3(i * 60, 0, 0); i += 1; var f := Figur.new(); add_child(f); f.position = P; f.baue(n, n.trim_suffix("0")); f.pose(RUHE); f.setze("mund", 1.0); f.setze("braue", 0.0)
		var h: float = f.J["head"].y + .24; var k: Vector3 = f.welt("head").origin; var V := []
		for w: float in [0, -38, -90, 180]: var r := deg_to_rad(w); V.append(blick(P + Vector3(sin(r) * 7.4, h * .56, -cos(r) * 7.4), P + Vector3(0, h * .50, 0), 15.6 * h / 1.7, Vector2i(560, 1240)))
		var N := []; for w: float in [0, -35, -90]: var r := deg_to_rad(w); N.append(blick(k + Vector3(sin(r) * 1.3, .10, -cos(r) * 1.3), k + Vector3(0, .085, -.01), 15.5, Vector2i(700, 700)))
		var ha: Vector3 = f.welt("handR").origin; var fu: Vector3 = f.welt("footR").origin
		N.append(blick(ha + Vector3(.55, .05, -.75), ha + Vector3(0, -.07, 0), 17, Vector2i(700, 700))); N.append(blick(fu + Vector3(.55, .35, -.95), fu + Vector3(0, -.02, -.05), 17, Vector2i(700, 700))); N.append(blick(P + Vector3(1.0, 1.45, -2.0) * h / 1.7, P + Vector3(0, h * .72, 0), 17, Vector2i(700, 700)))
		await get_tree().create_timer(.4).timeout; await _reihe(V, "leib_" + n.trim_prefix("leib_"), 4); await _reihe(N, "leib_" + n.trim_prefix("leib_") + "_nah", 3)
func _hell(f: Color) -> void:
	for c in get_children(): if c is WorldEnvironment: c.environment.background_mode = Environment.BG_COLOR; c.environment.background_color = f; c.environment.fog_enabled = false
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
## skin from all sides, plus a tilted pose and close-ups: skin <name> -> shots/skin_<name>.png, _nah.png
const VORBILD := {"hips": Vector3(-.20, .10, .06), "spine": Vector3(-.16, .06, .06), "chest": Vector3(-.10, .06, .05), "neck": Vector3(.06, .02, .05), "head": Vector3(.16, -.02, .12), "schulR": Vector3(-.15, 0, 0), "schulL": Vector3(-.15, 0, 0), "uarmR": Vector3(-.75, .2, -.52), "larmR": Vector3(.35, 0, -.95), "uarmL": Vector3(-.75, -.2, .52), "larmL": Vector3(.35, 0, .95), "ulegR": Vector3(.20, 0, -.03), "ulegL": Vector3(.24, .1, .03), "llegL": Vector3(-.08, 0, 0)}
func _skin(n: String) -> void:
	_hell(Color(.93, .90, .90)); var F := []
	for i in 2: var f := Figur.new(); add_child(f); f.position = Vector3(i * 60, 0, 0); f.baue(n); f.pose(RUHE if i == 0 else VORBILD); f.setze("mund", 1.0); f.setze("zwinkern", float(i)); F.append(f)
	await get_tree().create_timer(1.6).timeout; var V := []; var P := Vector3.ZERO
	for w: float in [0, -38, -90, 180]: var r := deg_to_rad(w); V.append(blick(P + Vector3(sin(r) * 7.4, 1.0, -cos(r) * 7.4), P + Vector3(0, .82, 0), 15.2, Vector2i(620, 1240)))
	var k: Vector3 = F[0].welt("head").origin; var q: Vector3 = F[1].welt("chest").origin; var fu: Vector3 = F[0].welt("footR").origin; var N := []; var g := Vector2i(900, 900)
	N.append(blick(q + Vector3(-.25, .22, -2.4), q + Vector3(.02, .08, 0), 21.5, g)); N.append(blick(k + Vector3(0, .0, -2.0), k + Vector3(0, -.08, 0), 17, g)); N.append(blick(k + Vector3(-1.4, .0, -1.4), k + Vector3(0, -.12, 0), 17, g))
	N.append(blick(Vector3(1.2, .95, -1.9), Vector3(0, .76, 0), 19, g)); N.append(blick(fu + Vector3(.75, .45, -1.15), fu + Vector3(-.05, .03, -.03), 17, g)); N.append(blick(Vector3(1.5, 1.2, 1.9), Vector3(0, .98, 0), 21, g))
	await get_tree().create_timer(.2).timeout; await _reihe(V, "skin_" + n, 4); await _reihe(N, "skin_%s_nah" % n, 3)
## cloth in motion: figures really walk, with headwind: skinprobe <name> -> shots/skin_<name>_probe.png
var _lauf := []
func _process(dt: float) -> void:
	for q: Dictionary in _lauf:
		if q.has("an"): q.an.setze(q.an.ziel(q.art, dt, q.v), dt, q.get("glatt", 12.0))
		(q.f as Figur).wind(Vector3(sin(Time.get_ticks_msec() * .0023) * .8, 0, q.w + sin(Time.get_ticks_msec() * .0051) * .8))
func _skinprobe(n: String) -> void:
	_hell(Color(.80, .86, .91)); var V := []; var i := 0
	for q: Array in [["stehen", 0.0, 0.0, -.6], ["laufen", 5.6, 5.6, -1.1], ["rennen", 8.6, 8.6, -1.1], ["klettern", 1.0, .6, 2.5], ["hocke", 0.0, 0.0, -.9], ["gleiten", 8.0, 8.0, -.8], ["luft", 3.0, 4.0, -.7], ["wind", 0.0, 8.0, -.9]]:
		var P := Vector3(i * 60, 0, 0); i += 1; var f := Figur.new(); add_child(f); f.position = P; f.baue(n); var z := {"f": f, "art": q[0], "v": q[1], "w": q[2]}
		if q[0] == "hocke": f.pose({"hips": Vector3(-.25, 0, 0), "spine": Vector3(-.2, 0, 0), "ulegR": Vector3(1.75, 0, .10), "llegR": Vector3(-2.1, 0, 0), "footR": Vector3(.45, 0, 0), "uarmR": Vector3(1.0, 0, -.4), "larmR": Vector3(1.0, 0, 0)})
		elif q[0] == "wind": f.pose(RUHE)
		else: z.an = Anim.new(f)
		_lauf.append(z); var d := Vector3(sin(q[3]), .10, -cos(q[3])) * 7.4; V.append(blick(P + d + Vector3(0, .95, 0), P + Vector3(0, .85, 0), 17.5, Vector2i(560, 760)))
	await get_tree().create_timer(3.2).timeout
	for q: Dictionary in _lauf: if q.f.tuch: print(q.art, " Rechenzeit us ", q.f.tuch.zeit, " groesster Dehnungsfehler %.3f" % q.f.tuch.fehler())
	await _reihe(V, "skin_%s_probe" % n, 4)
## old against new at the same scale, and movement tests: leibprobe
func _leibprobe() -> void:
	var e: Environment = null
	for c in get_children(): if c is WorldEnvironment: e = c.environment
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(.80, .86, .91); e.fog_enabled = false; RenderingServer.directional_shadow_atlas_set_size(8192, true)
	var V := []; var i := 0
	for q: Array in [["kaya", STAND], ["leib_w", RUHE], ["arion", STAND], ["leib_m", RUHE]]:
		var P := Vector3(i * 60, 0, 0); i += 1; var f := Figur.new(); add_child(f); f.position = P; f.baue(q[0], "", false); f.pose(q[1]); V.append(blick(P + Vector3(-2.6, 1.0, -6.9), P + Vector3(0, .90, 0), 15.6, Vector2i(560, 1100)))
	await get_tree().create_timer(.5).timeout; await _reihe(V, "leib_vergleich", 4); V = []
	for n: String in ["leib_w", "leib_m"]:
		for a: Array in [["laufen", 5.6, .8], ["rennen", 8.6, 2.6], ["klettern", 1.0, 1.0], ["hocke", 0.0, 0.0], ["arme", 0.0, 0.0]]:
			var P := Vector3(i * 60, 0, 0); i += 1; var f := Figur.new(); add_child(f); f.position = P; f.baue(n, "", false); var w := -1.0
			if a[0] == "hocke": f.pose({"hips": Vector3(-.25, 0, 0), "spine": Vector3(-.2, 0, 0), "ulegR": Vector3(1.75, 0, .10), "llegR": Vector3(-2.1, 0, 0), "footR": Vector3(.45, 0, 0), "uarmR": Vector3(1.0, 0, -.4), "larmR": Vector3(1.0, 0, 0)})
			elif a[0] == "arme": f.pose({"uarmR": Vector3(0, 0, 1.75), "schulR": Vector3(0, 0, .30), "larmR": Vector3(.3, 0, 0), "ulegR": Vector3(0, 0, .3)}); w = -.5
			else: var an := Anim.new(f); an.ph = a[2]; an.t = 1.0; an.setze(an.ziel(a[0], 0.0, a[1]), 0, 0)
			var d := Vector3(sin(w), .12, -cos(w)) * 7.4; if a[0] == "klettern": d = Vector3(-5.0, .8, 5.3)
			V.append(blick(P + d + Vector3(0, .95, 0), P + Vector3(0, .95, 0), 18.5, Vector2i(480, 760)))
	await get_tree().create_timer(.5).timeout; await _reihe(V, "leib_probe", 5)
func _reihe(V: Array, n: String, sp: int) -> void:
	for v: SubViewport in V: v.render_target_update_mode = SubViewport.UPDATE_ONCE
	for _k in 3: await RenderingServer.frame_post_draw
	var g: Vector2i = V[0].size; var o := Image.create(g.x * sp, g.y * ceili(V.size() / float(sp)), false, V[0].get_texture().get_image().get_format())
	for i in V.size(): o.blit_rect(V[i].get_texture().get_image(), Rect2i(Vector2i.ZERO, g), Vector2i(i % sp, i / sp) * g); V[i].queue_free()
	o.save_png("res://shots/%s.png" % n)

## look at the animal heroes: tiere fenja borok ... -> shots/tiere.png (angled front, side, face, back)
func _tiere(L: Array) -> void:
	_hell(Color(.80, .87, .92)); var i := 0; var V := []; var g := Vector2i(700, 620)
	for n: String in L:
		var f := Figur.new(); add_child(f); var P := Vector3(i * 60, 0, 0); f.position = P; f.baue(n); i += 1; set_meta(n, f)
	await get_tree().create_timer(1.5).timeout
	for n: String in L:
		var f: Figur = get_meta(n); var P := f.position; var h: float = f.info.hoch; var st: bool = f.info.tier == "steht"; var m := P + Vector3(0, h * .52, .05); var k: Vector3 = f.welt("head").origin
		V.append(blick(m + Vector3(-3.4, .9, -4.4) * h, m, 19 if not st else 14, g)); V.append(blick(m + Vector3(5.4, .35, .3) * h, m, 21 if not st else 14, g)); V.append(blick(k + Vector3(-.75, .12, -2.0) * h, k + Vector3(0, .03 + (.10 if st else 0.0), -.08), 17, g)); V.append(blick(m + Vector3(3.0, 1.6, 4.4) * h, m, 21 if not st else 14, g))
	await get_tree().create_timer(.3).timeout; await _reihe(V, "tiere", 4)
## head and full pictures of all animals and coats, plus claws and knives: tierbilder [ids]
func _tierbilder(L: Array) -> void:
	Daten.modus = "tier"; var A := []; for n: String in Daten.liste(): for k: String in [n] + Daten.skins(n): if L.is_empty() or k in L: A.append([n, k])
	var i := 0; var W := {"fenja": "sturmkralle", "borok": "glutkralle", "nival": "sternkralle", "kiro": "donnerzahn"}
	for q: Array in A: var f := Figur.new(); add_child(f); f.position = Vector3(i * 60, 0, 0); f.baue(q[1]); var an := Held.regie(f, q[0]); Held.ruest(f, q[0], W[q[0]]); an.setze(an.bild(Held.pose(q[0])), 0, 0); set_meta(q[1], f); i += 1
	await get_tree().create_timer(1.2).timeout
	for q: Array in A:
		var f: Figur = get_meta(q[1]); var P := f.position; var h: float = f.info.hoch; var k := f.welt("head"); var st: bool = f.info.tier == "steht"; var vo := -k.basis.z; vo.y *= .3; vo = vo.normalized(); var se := vo.cross(Vector3.UP); var km := k.origin + Vector3(0, .06 if not st else .12, 0) * h + vo * (.02 if st else .06)
		await _bild(km + (vo * 1.9 + se * .55 + Vector3(0, .12, 0)) * h, km, 21 if q[0] != "fenja" else 26, Vector2i(256, 256), "p_" + q[1])
		var g: Vector2 = {"fenja": Vector2(.60, 21.5), "borok": Vector2(.72, 28), "nival": Vector2(.50, 23), "kiro": Vector2(.53, 17)}[q[0]]; var m := P + Vector3(0, h * g.x, (.05 if q[0] != "borok" else .30) if not st else .05); await _bild(m + (Vector3(-3.6, .55, -4.2) if not st else Vector3(-1.4, .25, -5.2)) * h, m, g.y, Vector2i(1100, 1200), "v_" + q[1])
	if L.is_empty(): await _waffenbilder(Daten.waffen())
## movements of an animal as a row of pictures: tieranim fenja lauf | schlag | lage
func _tieranim(a: Array) -> void:
	_hell(Color(.80, .87, .92)); Daten.modus = "tier"; var n: String = a[0]; var A := []
	match a[1]:
		"lauf": for z: Array in [["stehen", 0.0], ["kampf", 0.0], ["gehen", 1.6], ["laufen", 5.6], ["rennen", 8.8], ["klettern", 2.5], ["schwimmen", 3.4], ["gleiten", 8.0]]: for i in 5: A.append([z[0], z[1], i / 5.0])
		"schlag": for s: Dictionary in Held.folgen(Daten.stil(n)): for u: float in [.02, .55, 1.0, 1.35, 1.9]: A.append(["folge", s.f, minf(float(s.t[0]) * u, float(s.d))])
		"lage": for s: String in ["rolle", "zuck", "tot"]: for i in 5: A.append(["lage", s, i * .09])
	if a[1] == "lage": for z: String in ["luft", "fallen", "sitzen"]: for i in 5: A.append([z, 0.0, i / 5.0])
	if a[1] == "lage": for i in 5: A.append(["folge", (Held.regie(_leer(n), n)).rufbild(), i * .22])
	var V := []; var i := 0
	if a[1] == "maul":
		for k: String in ["fenja", "borok", "nival"]:
			for w: float in [0.0, -.45, -.95]: var f := Figur.new(); add_child(f); f.position = Vector3(i * 40, 0, 0); f.baue(k, "", false); var an := Held.regie(f, k); an.setze(an.bild({"jaw": Vector3(w, 0, 0)}), 0, 0); i += 1; var gg: float = f.info.gross; var m: Vector3 = f.welt("head").origin + Vector3(0, -.02, -.12) * gg; V.append(blick(m + Vector3(-1.9, .1, -1.7) * gg, m, 17, Vector2i(520, 420)))
		await get_tree().create_timer(.4).timeout; await _reihe(V, "tiermaul", 3); return
	for q: Array in A:
		var f := Figur.new(); add_child(f); f.position = Vector3(i * 40, 0, 0); f.baue(n, "", false); var an := Held.regie(f, n); Held.ruest(f, n, "sturmkralle" if Daten.HELD[n].w == "kralle" else "donnerzahn"); i += 1
		if q[0] == "folge": an.setze(an.folge(q[1], q[2]), 0, 0)
		elif q[0] == "lage": an.setze(an.lage(q[1], q[2]), 0, 0)
		else: an.t = 2.0 + q[2] * 3.0; an.ph = q[2] * TAU; an.setze(an.ziel(q[0], 0.0, q[1]), 0, 0)
		var b := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(5, 5); b.mesh = pm; var bm := StandardMaterial3D.new(); bm.albedo_color = Color(.70, .76, .72); b.material_override = bm; add_child(b); b.position = f.position
		if q[0] == "klettern": b.rotation.x = PI / 2; b.position += Vector3(0, 1, -.46)
		var h: float = f.info.gross; var m := f.position + Vector3(0, .62 * h, -.1); V.append(blick(m + Vector3(-5.2, 1.3, -2.6) * h, m, 26, Vector2i(420, 340)))
	await get_tree().create_timer(.4).timeout; await _reihe(V, "tieranim_%s_%s" % [n, a[1]], 5)
func _leer(n: String) -> Figur: var f := Figur.new(); add_child(f); f.baue(n, "", false); f.position.y = -50; return f
## Luna and Emi from all sides: gast luna -> shots/gast_<name>.png
func _gast(n: String) -> void:
	_hell(Color(.72, .75, .79)); var F := []
	for i in 2: var f := Figur.new(); add_child(f); f.position = Vector3(i * 60, 0, 0); f.baue(n); f.pose(RUHE if i == 0 else {}); f.setze("mund", 0.0); F.append(f)
	await get_tree().create_timer(1.6).timeout; var V := []; var g := Vector2i(900, 1200); var P := Vector3(0, .87, 0); var k: Vector3 = F[0].welt("head").origin
	for r: Vector3 in [Vector3(0, 0, -7.4), Vector3(-5.2, .5, -5.2), Vector3(4.6, .6, -5.6), Vector3(-6.6, .4, 3.0), Vector3(2.0, .6, 7.0)]: V.append(blick(P + r, P, 14.8, g))
	V.append(blick(Vector3(60, 1.6, -7.2), Vector3(60, .87, 0), 14.8, g))
	for r: Vector3 in [Vector3(0, .06, -2.0), Vector3(1.4, .10, -1.5), Vector3(-1.4, .15, -1.5), Vector3(.5, .3, 2.0)]: V.append(blick(k + r + Vector3(0, .02, 0), k + Vector3(0, .02, 0), 15.0, g))
	await get_tree().create_timer(.2).timeout; await _reihe(V, "gast_" + n, 5)

## movement computed over time as in the game: zyklus kaya laufen rennen -> shots/zyklus_<name>.png; 8 pictures of one cycle per row, plus how far the feet slide
func _zyklus(a: Array) -> void:
	_hell(Color(.80, .87, .92)); var n: String = a[0]; var V := []; var z := 0; var tempo_ := {"gehen": 1.8, "laufen": 5.6, "rennen": 8.8, "klettern": 1.7, "hang": 5.6}
	for art: String in a.slice(1):
		var v: float = tempo_[art]; var g := art if art != "hang" else "laufen"
		for i in 8:
			var f := Figur.new(); add_child(f); f.position = Vector3(z * 40, 0, 0); z += 1; f.baue(n); var an := Held.regie(f, n); var ex := {"kv": Vector2(0, v), "ab": .42} if art == "klettern" else ({"hang": Vector2(.45, 0)} if art == "hang" else {}); var rutsch := 0.0; var zahl := 0; var alt := Vector3.INF; var dt := 1.0 / 60.0; var k := 0
			while k < 60 or absf(angle_difference(an.ph, i * TAU / 8)) > v * .055 and k < 220:
				an.setze(an.ziel(g, dt, v, ex), dt, 14.0); f.wind(Vector3(0, 0, v if art != "klettern" else 0.0)); k += 1; var p := f.skel.get_bone_global_pose(f.id.footR).origin; if alt != Vector3.INF and k > 40 and p.y < f.J.footR.y + .03: rutsch += absf((p.z - alt.z) - v * dt); zahl += 1
				alt = p
			if i == 0: print("  %s %s: Fuss rutscht %.3f m/s am Boden (%d Messungen)" % [n, art, rutsch / maxf(zahl, 1) / dt, zahl])
			var h: float = f.info.gross; var b := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(5, 5); b.mesh = pm; var bm := StandardMaterial3D.new(); bm.albedo_color = Color(.70, .76, .72); b.material_override = bm; add_child(b); b.position = f.position
			if art == "klettern": b.rotation.x = PI / 2; b.position += Vector3(0, 1, -.42)
			if art == "hang": b.rotation.x = atan(.45)
			var m := f.position + Vector3(0, .80 * h, 0); V.append(blick(m + (Vector3(-5.6, .5, -1.2) if art != "klettern" or i % 2 == 0 else Vector3(-3.6, 1.0, 4.4)) * h, m, 20, Vector2i(250, 330)))
	await get_tree().create_timer(.25).timeout; await _reihe(V, "zyklus_" + n, 8)
