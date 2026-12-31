class_name Kraft
## Skill (E) and star power (Q) of the heroes
static func V(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
static func warte(s: float) -> void: await Spiel.ich.get_tree().create_timer(s, false, true).timeout
static func da(h: Held, wer: String) -> bool: return is_instance_valid(h) and h.zu != "tot" and h.wer == wer
const RUFLAUT := {"fenja": "heul", "borok": "baer", "nival": "katze", "kiro": "keck"}
## leap in an arc to a point, stops at walls
static func satz(h: Held, z: Vector3, hoch: float, d: float) -> Vector3:
	var a := h.global_position; var t := h.sp.strahl(a + V(0, .8, 0), z + V(0, .8, 0)); if t: z = (t.position as Vector3) - (z - a).normalized() * .8 - V(0, .8, 0)
	var y := h.sp.boden(z + V(0, 1.8, 0)); z.y = y + .05 if absf(y - a.y) < 5 else a.y; h.frei = true; h.velocity = Vector3.ZERO; var tw := h.create_tween(); tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); tw.tween_method(func(u: float) -> void: h.global_position = a.lerp(z, u) + V(0, 4.0 * hoch * u * (1.0 - u), 0), 0.0, 1.0, d); await tw.finished; h.velocity = Vector3.ZERO; return z
static func stoss() -> Array: return [[0, {h = V(0, -.6, 0), c = V(.1, -.6, 0), R = [V(.7, .3, .6), .8], K = V(.4, .8, .4), L = [V(-.3, -.3, .5), 1.2], b = [-.1, -.4, .5, -.6], d = -.10}], [.16, {h = V(0, -.7, 0), c = V(.12, -.7, 0), R = [V(.7, .4, .7), .9], K = V(.4, .7, .6), L = [V(-.3, -.3, .6), 1.3], b = [-.1, -.45, .55, -.65], d = -.13}, "ab"], [.27, {h = V(-.15, .5, 0), c = V(-.1, .6, 0), k = V(0, -.8, 0), R = [V(.7, -.3, .5), .4], K = V(.8, .2, .6), L = [V(-.1, .05, -1), .05], b = [-.2, -.3, .75, -.8], d = -.18, v = .15}, "zu"], [.55, {h = V(-.12, .5, 0), c = V(-.1, .6, 0), k = V(0, -.8, 0), R = [V(.7, -.3, .5), .4], K = V(.8, .2, .6), L = [V(-.1, .1, -1), .05], b = [-.2, -.3, .75, -.8], d = -.16, v = .12}]]
static func hebe() -> Array: return [[0, {h = V(0, .2, 0), R = [V(.4, -.6, -.5), .9], K = V(0, .6, -.8), L = [V(-.4, -.6, -.5), .9], b = [.2, -.4, -.2, -.3], d = -.08}], [.22, {h = V(-.2, 0, 0), c = V(-.2, 0, 0), R = [V(.3, -.4, -.9), .7], K = V(0, .4, -1), L = [V(-.3, -.4, -.9), .7], b = [.5, -.9, .3, -.9], d = -.24}, "ab"], [.42, {h = V(.08, 0, 0), c = V(.16, 0, 0), k = V(.25, 0, 0), R = [V(.80, .75, .10), .75], K = V(-.75, .75, .25), L = [V(-.80, -.42, .28), .55], b = [.25, -.20, -.35, -.25], d = -.05}, "zu"], [1.0, {h = V(.08, 0, 0), c = V(.16, 0, 0), k = V(.25, 0, 0), R = [V(.80, .75, .10), .75], K = V(-.75, .75, .25), L = [V(-.80, -.42, .28), .55], b = [.25, -.20, -.35, -.25], d = -.05}]]
static func e(h: Held) -> void:
	var n := h.wer; var d: Dictionary = Daten.HELD[n]
	if h.ecd.get(n, 0.0) > 0: h.sp.hud.wackel(); return
	h.ecd[n] = d.cd; var sp := h.sp; var el := h.el(); var f: Color = Daten.FARBE[el]; var an: float = h.w().an * h.w().element * h.staerkef(); var g := h._naechster(9, 300); if g: var q := g.global_position - h.global_position; h.ziel_yaw = atan2(-q.x, -q.z); h.yaw = h.ziel_yaw
	var v := Vector3(-sin(h.ziel_yaw), 0, -cos(h.ziel_yaw)); sp.ton.spiele("kraft_" + el, h.global_position); sp.lade(n, 9.0); h.schutz = .25; sp.dinge.element(h.global_position + v * 2.5, 5.0, el)
	match n:
		"kaya":
			h.spiele("e", .5, stoss()); await warte(.24); if not da(h, n): return
			var p := h.global_position + v * 3.0; sp.fx.huelle("wirbel", p, 2.6, 3.4, f, .8); sp.fx.funken(p + V(0, .6, 0), 2, Color(.75, 1, .85), {"n": 30, "v": 8.0, "g": .3, "l": .9, "auf": 3.0, "r": 1.4}); sp.beben(.25); sp.zieh(p, 5.5, 9.0); sp.flaeche(p, 4.2, 2.1, el, 2.2, [], an, 6.0); await warte(.28)
		"riku":
			h.spiele("e", .8, Anim.SCHLAG.gross[2].f); h.bild_t = .16; await warte(.40); if not da(h, n): return
			sp.beben(.5); sp.ton.spiele("wumm", h.global_position, .9)
			for i in 5:
				var p := h.global_position + v * (2.0 + i * 1.9); p.y = sp.boden(p + V(0, 2, 0)); sp.fx.elementstoss(p, el, 2.3); sp.flaeche(p, 2.2, 1.25, el, 2.4, [], an); sp.dinge.element(p, 2.5, el); await warte(.07)
			await warte(.2)
		"yuna":
			h.spiele("e", .7, stoss()); await warte(.26); if not da(h, n): return
			var p := h.global_position + v * 5.0; if g and is_instance_valid(g): p = g.global_position
			p.y = sp.boden(p + V(0, 2, 0)); sp.fx.eis(p, 3.0, 16, 1.6); sp.flaeche(p, 3.8, 1.9, el, 1.0, [], an); sp.dinge.element(p, 4.0, el)
			for k: Feind in sp.feinde: if k.lp > 0 and k.global_position.distance_to(p) < 3.8 + k.rr(): k.friere(3.2)
			await warte(.25)
		"shin":
			var a := h.global_position; h.spiele("e", .45, Anim.SCHLAG.speer[0].f); h.frei = true; h.schutz = .5; h.fig.visible = false; await warte(.06); var b := a + v * 8.5; var t := sp.strahl(a + V(0, .9, 0), b + V(0, .9, 0)); if t: b = t.position - v * .7 - V(0, .9, 0)
			var yb := sp.boden(b + V(0, 1.4, 0)); b.y = yb + .05 if absf(yb - a.y) < 4 else a.y; sp.fx.blitz(a + V(0, .5, 0), b + V(0, .7, 0), f, .10, .35); sp.fx.blitz(a + V(0, 1.2, 0), b + V(0, 1.1, 0), f, .15, .35)
			h.global_position = b; h.reset_physics_interpolation(); h.fig.visible = true; sp.beben(.3); sp.fx.elementstoss(b, el, 2.2); sp.linie(a, b, 1.7, 2.3, el, 1.6, an); await warte(.32)
		"mira":
			h.spiele("e", .6, Anim.SCHLAG.schwert[2].f)
			for i in 2:
				await warte(.17); if not da(h, n): return
				sp.fx.ring(h.mitte(), 3.4, f, .35, 3, Basis(Vector3.UP, i * 2.0).rotated(Vector3.RIGHT, .15)); sp.fx.funken(h.mitte(), 3, f, {"n": 18, "v": 7.0, "g": .25, "l": .5}); sp.flaeche(h.global_position, 3.6, 1.15, el, 1.4, [], an)
			sp.heile(.12); await warte(.2)
		"taro":
			h.spiele("e", .6, Anim.SCHLAG.speer[0].f); h.frei = true; h.schutz = .5; var a := h.global_position; sp.brand(a, a + v * 7.5, 5.0, an)
			for i in 11: h.velocity = v * 38; await h.get_tree().physics_frame; if not da(h, n): return
			h.velocity = Vector3.ZERO; sp.linie(a, h.global_position, 1.7, 1.9, el, 1.8, an); sp.fx.elementstoss(h.global_position, el, 2.4); sp.beben(.25); await warte(.2)
		"selene":
			h.spiele("e", .6, stoss()); await warte(.24); if not da(h, n): return
			var p := h.fig.welt("handL").origin; var L := []; var o := h.global_position
			for i in 5:
				var b: Feind = null; var bd := 11.0
				for k: Feind in sp.feinde: if k.lp > 0 and not k in L and k.global_position.distance_to(o) < bd: b = k; bd = k.global_position.distance_to(o)
				if b == null: break
				L.append(b); sp.fx.blitz(p, b.mitte(), f, .28, .35); sp.fx.funken(b.mitte(), 1, f, {"n": 10, "v": 5.0, "g": .4, "l": .4}); p = b.mitte(); o = b.global_position; sp.schaden(b, an * 1.5, el, 1.5, b.mitte()); await warte(.09)
			if L.is_empty(): sp.fx.blitz(p, p + v * 9, f, .28, .35)
			await warte(.15)
		"arion":
			h.spiele("e", .7, Anim.SCHLAG.gross[0].f); h.bild_t = .14; await warte(.26); if not da(h, n): return
			h.schild = h.w().lp * .45; h.schild_t = 9; sp.fx.huelle("kugel", h.mitte(), 1.35, 1.35, f, 9, h); var p := h.global_position + v * 1.5
			for i in 5: var q := p + v.rotated(Vector3.UP, (i - 2) * .38) * 2.6; sp.fx.huelle("wirbel", q, 1.2, 3.2, f, .7)
			sp.flaeche(p + v * 1.6, 4.2, 2.0, el, 5.0, [], an); sp.beben(.35); await warte(.3)
		"luna":
			h.spiele("e", .6, Anim.SCHLAG.schwert[2].f); await warte(.16); if not da(h, n): return
			for i in 3:
				sp.fx.ring(h.mitte() + V(0, (i - 1) * .35, 0), 2.6 + i * .9, f, .40, 3, Basis(Vector3.UP, i * 2.1).rotated(Vector3.RIGHT, .22 - i * .2)); sp.fx.funken(h.mitte(), 3, Color(.86, .80, 1), {"n": 16, "v": 6.5, "g": .28, "l": .7}); sp.flaeche(h.global_position, 3.4 + i * .7, .95, el, .9, [], an); sp.ton.spiele("wurf", h.global_position, 1.2 + i * .12); await warte(.13); if not da(h, n): return
			for k: Feind in sp.feinde: if k.lp > 0 and k.global_position.distance_to(h.global_position) < 5.0 + k.rr(): k.friere(1.2)
			await warte(.15)
		"emi":
			h.spiele("e", .6, Anim.SCHLAG.speer[1].f); await warte(.20); if not da(h, n): return
			var a := h.global_position
			for i in 5: var q := a + v.rotated(Vector3.UP, (i - 2) * .42) * 2.6; q.y = sp.boden(q + V(0, 2, 0)); sp.fx.huelle("wirbel", q, 1.0, 1.7, f, .55); sp.fx.funken(q + V(0, .5, 0), 2, Color(.92, 1, .96), {"n": 9, "v": 6.0, "g": .26, "l": .6, "auf": 1.5}); await warte(.03)
			if not da(h, n): return
			sp.flaeche(a + v * 2.4, 4.4, 2.2, el, 5.5, [], an); sp.beben(.25); await warte(.26)
		"fenja":
			var ab := 5.5; if g and is_instance_valid(g): ab = clampf(g.global_position.distance_to(h.global_position) - g.rr() - .9, .6, 7.5)
			h.spiele("e", .8, HeldTier.sprung(.34)); h.bild_t = .08; h.schutz = .5; await warte(.06); if not da(h, n): return
			sp.fx.funken(h.global_position + V(0, .3, 0), 2, Color(.75, 1, .85), {"n": 16, "v": 5.0, "g": .3, "l": .6, "r": .5}); var b := await satz(h, h.global_position + v * ab, .9, .24); if not da(h, n): return
			var p := b + v * 1.3 * h.hoehe; for i in 3: var w := i * TAU / 3 + .4; sp.fx.huelle("wirbel", p + V(cos(w), 0, sin(w)) * 1.0, 1.3, 2.8, f, .8)
			sp.fx.kratz(p + V(0, .8, 0), f, 1.0, .75); sp.fx.kratz(p + V(0, .8, 0), f, 1.0, -.75); sp.ton.spiele("kratz", p); sp.beben(.3); sp.zieh(p, 5.5, 9.0); sp.flaeche(p, 4.0, 2.2, el, 2.2, [], an, 5.5); await warte(.26)
		"borok":
			h.spiele("e", .9, HeldTier.SCHLAG_T.pranke[2].f); h.bild_t = .20; await warte(.35); if not da(h, n): return
			sp.beben(.6); sp.ton.spiele("wumm", h.global_position, .8); var a := h.global_position + v * 1.4
			for i in 5:
				for s in 3:
					var p := a + v.rotated(Vector3.UP, (s - 1) * .24) * (1.0 + i * 1.7); p.y = sp.boden(p + V(0, 2, 0)); sp.fx.huelle("flamme", p, .75, 2.0 + .3 * i, Color(1, .42, .14), .55); sp.fx.funken(p, 4, Color(1, .6, .2), {"n": 7, "v": 4.0, "g": .55, "l": .5, "auf": 2.0}); if s == 1: sp.fx.ring(p + V(0, .15, 0), 2.0, f, .35)
				var m := a + v * (1.0 + i * 1.7); sp.flaeche(m, 1.9 + .28 * i, 1.25, el, 2.4, [], an); sp.dinge.element(m, 2.5, el); await warte(.065)
			sp.brand(a + v, a + v * 7.5, 3.0, an); await warte(.18)
		"nival":
			var ab := 6.0; if g and is_instance_valid(g): ab = clampf(g.global_position.distance_to(h.global_position) - g.rr() - .6, .5, 9.0)
			h.spiele("e", .9, HeldTier.sprung(.44)); h.bild_t = .10; h.schutz = .6; await warte(.08); if not da(h, n): return
			var b := await satz(h, h.global_position + v * ab, 1.7, .30); if not da(h, n): return
			var p := b + v * .9; sp.fx.eis(p, 3.2, 20, 1.6); sp.fx.ring(p + V(0, .15, 0), 4.0, f, .5); sp.fx.funken(p + V(0, .4, 0), 3, f, {"n": 26, "v": 8.0, "g": .3, "l": .8}); sp.fx.kratz(p + V(0, .8, 0), f, 1.0, .75); sp.ton.spiele("wumm", p, 1.3); sp.beben(.4); sp.flaeche(p, 4.0, 2.1, el, 1.4, [], an)
			for k: Feind in sp.feinde: if k.lp > 0 and k.global_position.distance_to(p) < 4.0 + k.rr(): k.friere(2.6)
			await warte(.26)
		"kiro":
			h.spiele("e", .5, Anim.SCHLAG.dolch[2].f); h.bild_t = .04; await warte(.13); if not da(h, n): return
			var o := h.mitte() + v * .4 + V(0, .15, 0); var zi := (g.mitte() - o).normalized() if g and is_instance_valid(g) else v; sp.ton.spiele("wurf", o, 1.3); h.trage(true)
			for i in 5: var s := Geschoss.los(o, zi.rotated(Vector3.UP, (i - 2) * .16) * 30.0, {"art": "messer", "netz": Daten.S.helden[n].wa, "e": el, "x": 1.05 * h.staerkef(), "an": h.w().an, "r": .45, "leben": .55, "farbe": f}); s.durch = true
			await warte(.24)
	if is_instance_valid(h) and h.zu == "kraft" and h.bild == "e": h.fertig()
static func _mondplatz(sp: Spiel, sonst: Vector3) -> Vector3:      # at the top centre of the screen, wherever the camera looks
	var ka := sp.get_viewport().get_camera_3d(); if ka == null: return sonst
	var kb := ka.global_basis; var mo := ka.global_position - kb.z * 15.0 + kb.y * 15.0 * tan(deg_to_rad(ka.fov * .5)) * .50; mo.y = maxf(mo.y, sp.boden(mo + V(0, 20, 0)) + 2.6); return mo
static var _mm: ShaderMaterial
static func _mond() -> ShaderMaterial:      # bright moon with soft craters and a purple rim
	if _mm: return _mm
	var s := Shader.new(); s.code = """shader_type spatial; render_mode unshaded, shadows_disabled, fog_disabled;
varying vec3 q; void vertex() { q = VERTEX; }
float kr(vec3 p, vec3 m, float r) { float d = distance(p, normalize(m)); return smoothstep(r, r * .82, d) - .55 * smoothstep(r * .80, r * .55, d); }
void fragment() { vec3 p = normalize(q); float k = kr(p, vec3(.5,.4,.9), .34) + kr(p, vec3(-.6,-.1,.8), .26) + kr(p, vec3(.1,-.7,.6), .30) + kr(p, vec3(-.3,.7,.5), .20) + kr(p, vec3(-.8,.2,-.5), .36) + kr(p, vec3(.7,-.3,-.6), .30) + kr(p, vec3(.0,.3,-1.), .28) + kr(p, vec3(.9,-.2,.2), .22);
float r = pow(1. - clamp(dot(NORMAL, VIEW), 0., 1.), 2.2); ALBEDO = mix(mix(vec3(.80,.77,.92), vec3(.40,.34,.66), clamp(k, 0., 1.) * .80), vec3(.55,.40,1.) * 1.6, r); }"""
	_mm = ShaderMaterial.new(); _mm.shader = s; return _mm
static func q(h: Held) -> void:
	var n := h.wer; var d: Dictionary = Daten.HELD[n]
	if h.qcd.get(n, 0.0) > 0 or h.energie.get(n, 0.0) < d.en: h.sp.hud.wackel(); return
	h.qcd[n] = d.qcd; h.energie[n] = 0.0; var sp := h.sp; var el := h.el(); var f: Color = Daten.FARBE[el]; var an: float = h.w().an * h.w().element * h.staerkef(); h.schutz = 2.4; h.spiele("q", 1.3, h.an.rufbild()); h.frei = true; sp.ton.spiele("sternenkraft", h.global_position); sp.zeige_q(n)
	if RUFLAUT.has(n): sp.ton.spiele(RUFLAUT[n], h.global_position, 1.0, 3.0)
	sp.halt = 1.05; sp.fx.ring(h.global_position + V(0, .12, 0), 2.6, f, 1.2, 2); sp.fx.funken(h.mitte(), 0, f, {"n": 40, "v": 1.5, "g": .2, "l": .9, "auf": 5.0, "r": 1.3}); await warte(1.0); if not is_instance_valid(h): return
	h.frei = false; var g := h._naechster(18, 360); var v := h.vorn(); var p := h.global_position + v * 6; if g: p = g.global_position; var z := p - h.global_position; h.ziel_yaw = atan2(-z.x, -z.z); v = Vector3(-sin(h.ziel_yaw), 0, -cos(h.ziel_yaw))
	p.y = sp.boden(p + V(0, 3, 0)); sp.beben(.6); sp.dinge.element(p, 7.0, el)
	match n:
		"kaya":
			h.fertig(); var a := h.global_position + v * 2.5; var m := sp.fx.huelle("wirbel", a, 3.4, 9.0, f, 6.0); var m2 := sp.fx.huelle("wirbel", a, 1.7, 7.0, f.lerp(Color.WHITE, .4), 6.0)
			for i in 18:
				a += v * .75; a.y = sp.boden(a + V(0, 4, 0)); for k: MeshInstance3D in [m, m2]: if is_instance_valid(k): k.create_tween().tween_property(k, "global_position", a, .3)
				sp.zieh(a, 8.5, 7.0); if i % 2 == 0: sp.flaeche(a, 4.6, .95, el, .8, [], an); sp.fx.funken(a + V(0, 1, 0), 2, Color(.75, 1, .85), {"n": 10, "v": 7.0, "g": .3, "l": .9, "auf": 5.0, "r": 2.5}); sp.beben(.08)
				await warte(.3); if not is_instance_valid(h): return
			sp.flaeche(a, 5.5, 2.4, el, 3.0, [], an); sp.fx.elementstoss(a, el, 5.5)
		"riku":
			h.frei = true; h.velocity = V(0, 26, 0); h.spiele("q", 1.0, Anim.SCHLAG.gross[2].f); h.frei = true; h.velocity = V(0, 26, 0); await warte(.32); h.velocity = Vector3.ZERO; sp.fx.funken(h.mitte(), 4, Color(1, .6, .2), {"n": 40, "v": 3.0, "g": .9, "l": .6, "r": 1.0}); await warte(.22); var t := h.create_tween(); t.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); var st := p - v * 1.2; st.y = sp.boden(st + V(0, 3, 0)) + .05; t.tween_property(h, "global_position", st, .16); await t.finished
			sp.fx.elementstoss(p, el, 7.5); sp.fx.huelle("flamme", p, 4.5, 8.0, Color(1, .40, .12), .9); sp.fx.huelle("saeule", p, 2.2, 22, Color(1, .6, .25), .6); sp.fx.licht(p + V(0, 2, 0), Color(1, .5, .2), 6, 22, .8); sp.beben(1.2); sp.stopp(.10); sp.flaeche(p, 7.0, 6.8, el, 4.5, [], an); sp.ton.spiele("explosion", p); h.staerke = .25; h.staerke_t = 10; await warte(.35); h.fertig()
		"yuna":
			h.fertig()
			for i in 26:
				var w := randf() * TAU; var q2 := p + V(cos(w), 0, sin(w)) * sqrt(randf()) * 6.0; q2.y = sp.boden(q2 + V(0, 4, 0)); var s := Geschoss.los(q2 + V(1.5, 15, .8), V(-3, -30, -1.6) * 1.5, {"e": el, "gut": true, "x": 0.0, "r": .1, "leben": .36, "farbe": f}); s.durch = true
				if i % 2 == 0: sp.fx.eis(q2, .7, 3, .5); sp.flaeche(q2, 2.6, .85, el, .8, [], an)
				await warte(.14); if not is_instance_valid(h): return
			sp.fx.eis(p, 4.5, 22, 1.2); sp.flaeche(p, 6.0, 2.0, el, 1.5, [], an); for k: Feind in sp.feinde: if k.lp > 0 and k.global_position.distance_to(p) < 6: k.friere(2.5)
		"shin":
			h.fertig(); sp.fx.ring(h.global_position + V(0, .2, 0), 7.5, f, 7.0, 2, Basis(), h)
			for i in 13:
				var hp := h.global_position; var L := sp.feinde.filter(func(k: Feind) -> bool: return k.lp > 0 and k.global_position.distance_to(hp) < 8.0 + k.rr()); L.shuffle()
				for k: Feind in L.slice(0, 3): sp.fx.blitz(k.mitte() + V(randf_range(-1, 1), 13, randf_range(-1, 1)), k.mitte(), f, .26, .3); sp.fx.elementstoss(k.global_position, el, 1.6); sp.schaden(k, an * 1.35, el, 1.4, k.mitte()); sp.ton.spiele("blitz", k.global_position, randf_range(.9, 1.2)); sp.beben(.16)
				if L.is_empty(): var w := randf() * TAU; var o := hp + V(cos(w), 0, sin(w)) * 5; o.y = sp.boden(o + V(0, 3, 0)); sp.fx.blitz(o + V(0, 13, 0), o, f, .3, .25)
				await warte(.5); if not is_instance_valid(h): return
		"mira":
			sp.fx.eis(h.global_position, 6.5, 40, 1.4); sp.flaeche(h.global_position, 7.0, 4.6, el, 3.0, [], an); sp.stopp(.08); sp.beben(.9); sp.ton.spiele("explosion", h.global_position, 1.4); sp.fx.funken(h.mitte(), 3, f, {"n": 60, "v": 14.0, "g": .4, "l": 1.0}); for k: Feind in sp.feinde: if k.lp > 0 and k.global_position.distance_to(h.global_position) < 7: k.friere(3.0)
			sp.heile(.25); await warte(.4); h.fertig()
		"taro":
			h.fertig(); var o := Node3D.new(); h.add_child(o); o.position.y = .9
			for i in 3: var w := i * TAU / 3; var b := V(cos(w), 0, sin(w)) * 3.0; sp.fx.funken(b, 4, Color(1, .58, .2), {"n": 40, "v": .8, "g": 1.0, "l": .55, "auf": 1.0, "dauer": 8.0, "r": .3}, o); sp.fx.funken(b, 1, Color(1, .8, .4), {"n": 6, "v": .2, "g": .7, "l": .2, "dauer": 8.0, "r": .05}, o)
			o.create_tween().tween_property(o, "rotation:y", TAU * 7, 8.2)
			for i in 16: sp.flaeche(h.global_position, 4.3, .72, el, .9, [], an); await warte(.5); if not is_instance_valid(h): return
			o.queue_free()
		"selene":
			h.fertig(); sp.fx.ring(p + V(0, 14, 0), 8, f, 5.0, 2); sp.fx.ring(p + V(0, .3, 0), 7, f, 5.0, 2)
			for i in 16:
				var L := sp.feinde.filter(func(k: Feind) -> bool: return k.lp > 0 and k.global_position.distance_to(p) < 9.0); var w := randf() * TAU; var z2 := p + V(cos(w), 0, sin(w)) * randf() * 6; if L.size() and i % 3 != 2: z2 = (L.pick_random() as Feind).global_position
				z2.y = sp.boden(z2 + V(0, 4, 0)); sp.fx.huelle("saeule", z2, .7, 14, f, .35); sp.fx.elementstoss(z2, el, 2.4); sp.flaeche(z2, 2.7, 1.5, el, 1.6, [], an); sp.beben(.2); sp.ton.spiele("blitz", z2, randf_range(.7, 1.0)); await warte(.26); if not is_instance_valid(h): return
		"arion":
			var s := Waffe.knoten("sonnenrichter"); sp.add_child(s); s.material_override = Fx.mat("wirbel", f, {"art": 2, "leben": 1.0}); s.scale = Vector3.ONE * 8; s.rotation = V(PI, h.yaw, 0); s.global_position = p + V(0, 26, 0); sp.fx.ring(p + V(0, 16, 0), 7, f, 1.0, 2); var t := s.create_tween(); t.tween_interval(.35); t.tween_property(s, "global_position", p + V(0, 9.5, 0), .13).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); await t.finished
			sp.fx.elementstoss(p, el, 8.5); sp.fx.huelle("wirbel", p, 6.5, 6.0, f, .9); sp.fx.huelle("saeule", p, 3.0, 26, f, .7); sp.beben(1.4); sp.stopp(.12); sp.flaeche(p, 8.0, 7.6, el, 5.0, [], an); sp.ton.spiele("explosion", p, .8); h.fertig(); await warte(.7); s.queue_free()
		"luna":
			var m := MeshInstance3D.new(); var ku := SphereMesh.new(); ku.radius = 1.0; ku.height = 2.0; m.mesh = ku; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.material_override = _mond(); sp.add_child(m); m.scale = Vector3.ONE * .1; var mo := p + v * 4.5 + V(0, 6.0, 0); m.global_position = mo
			sp.fx.ring(p + V(0, .25, 0), 6.5, f, 1.6, 2); sp.fx.licht(mo, Color(.80, .74, 1), 5, 26, 1.2); var t := m.create_tween(); t.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_method(func(x: float) -> void: m.scale = Vector3.ONE * 2.4 * (1.0 - pow(1.0 - minf(x * 1.5, 1.0), 3.0) * .95); m.global_position = _mondplatz(sp, mo), 0.0, 1.0, .72); t.tween_property(m, "global_position", p + V(0, 1.2, 0), .20).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			for i in 6:
				var w := i * TAU / 6; sp.zieh(p, 9.0, 6.0); sp.fx.funken(p + V(cos(w) * 5, .6, sin(w) * 5), 3, Color(.86, .80, 1), {"n": 8, "v": 2.0, "g": .3, "l": .7, "auf": 4.0}); await warte(.14); if not is_instance_valid(h): return
			await warte(.04); if is_instance_valid(m): m.queue_free()
			if not is_instance_valid(h): return
			sp.fx.elementstoss(p, el, 7.5); sp.fx.huelle("saeule", p, 3.0, 24, f, .7); sp.fx.huelle("kugel", p + V(0, 1, 0), 6.0, 6.0, f, .45); sp.fx.funken(p + V(0, 1, 0), 3, Color(.92, .88, 1), {"n": 70, "v": 15.0, "g": .42, "l": 1.1}); sp.beben(1.2); sp.stopp(.10); sp.flaeche(p, 7.5, 7.0, el, 3.5, [], an); sp.ton.spiele("explosion", p, 1.1)
			for k: Feind in sp.feinde: if k.lp > 0 and k.global_position.distance_to(p) < 7.5: k.friere(2.0)
			await warte(.3); h.fertig()
		"emi":
			h.fertig()
			for i in 14:
				var a := h.global_position; var w := i * 1.25; var o := a + V(cos(w), 0, sin(w)) * 2.6; o.y = sp.boden(o + V(0, 3, 0)); sp.fx.huelle("wirbel", o, 1.3, 3.4, f if i % 2 else Color(.95, 1, .98), .5); sp.fx.ring(a + V(0, .5 + (i % 3) * .4, 0), 4.2, f, .35, 3, Basis(Vector3.UP, w)); sp.fx.funken(a + V(0, .5, 0), 2, Color(.95, 1, .98), {"n": 10, "v": 7.0, "g": .28, "l": .7, "auf": 2.0, "r": 1.5})
				sp.zieh(a, 7.0, 5.0); sp.flaeche(a, 4.8, .78, el, .7, [], an); sp.beben(.07); await warte(.24); if not is_instance_valid(h): return
			sp.fx.elementstoss(h.global_position, el, 5.5); sp.flaeche(h.global_position, 6.0, 2.4, el, 5.0, [], an); sp.heile(.25)
		"fenja":
			h.fertig(); var w0 := randf() * TAU; var M := []; var c := h.global_position + v * 3.0; for i in 3: M.append(sp.fx.huelle("wirbel", c, 2.0, 5.5, f if i else f.lerp(Color.WHITE, .4), 5.4))
			for i in 16:
				var zf := h._naechster(16, 360); var zp: Vector3 = zf.global_position if zf else c + v * 1.2; c = c.lerp(Vector3(zp.x, c.y, zp.z), .22); c.y = sp.boden(c + V(0, 4, 0)); var r := 3.4 * (1.0 - smoothstep(11.0, 15.0, float(i)))
				for k in 3: var w := w0 + i * .75 + k * TAU / 3; var p2 := c + V(cos(w), 0, sin(w)) * r; p2.y = sp.boden(p2 + V(0, 4, 0)); if is_instance_valid(M[k]): (M[k] as Node3D).create_tween().tween_property(M[k], "global_position", p2, .3)
				sp.zieh(c, 9.0, 6.0); if i % 2 == 0: sp.flaeche(c, 5.0, .95, el, .8, [], an)
				sp.fx.funken(c + V(0, 1, 0), 2, Color(.75, 1, .85), {"n": 12, "v": 7.0, "g": .3, "l": .9, "auf": 4.0, "r": 3.0}); sp.beben(.08); await warte(.3); if not is_instance_valid(h): return
			sp.flaeche(c, 6.0, 2.8, el, 3.4, [], an, 6.0); sp.fx.elementstoss(c, el, 6.0); sp.ton.spiele("kraft_wind", c, .8)
		"borok":
			h.spiele("q", 1.2, HeldTier.SCHLAG_T.pranke[2].f); h.bild_t = .34; h.frei = true; await warte(.21); if not is_instance_valid(h): return
			h.staerke = .30; h.staerke_t = 10; h.schild = h.w().lp * .30; h.schild_t = 9; var c := h.global_position; sp.ton.spiele("explosion", c); sp.stopp(.08)
			for i in 3:
				var r := 3.0 + i * 2.6; sp.beben(.7); sp.fx.ring(c + V(0, .2, 0), r + 1.0, f, .5)
				for k in 5 + i * 3: var w := k * TAU / (5 + i * 3) + i * .4; var p2 := c + V(cos(w), 0, sin(w)) * r; p2.y = sp.boden(p2 + V(0, 4, 0)); sp.fx.huelle("flamme", p2, 1.0 + .2 * i, 3.4 + randf() * 1.6, Color(1, .40, .12), .8); if k % 2 == 0: sp.fx.funken(p2, 4, Color(1, .6, .2), {"n": 10, "v": 6.0, "g": .8, "l": .7, "auf": 1.0})
				sp.flaeche(c, r + 1.4, 2.4, el, 3.2, [], an); await warte(.20); if not is_instance_valid(h): return
			sp.fx.licht(c + V(0, 2, 0), Color(1, .5, .2), 6, 22, .8); await warte(.2); h.fertig()
		"nival":
			var a := h.global_position + v * 1.8; var quer := v.cross(Vector3.UP); sp.ton.spiele("explosion", a, 1.3); h.fertig()
			for i in 9:
				var m := a + v * i * 1.7; m.y = sp.boden(m + V(0, 4, 0)); var br := 2.0 + i * .30
				for s in 3: var p2 := m + quer * (s - 1) * br * .75; p2.y = sp.boden(p2 + V(0, 4, 0)); sp.fx.eis(p2, 1.3 + .08 * i, 6, 1.3); sp.fx.funken(p2 + V(0, .6, 0), 5, Color(.93, .97, 1, .7), {"n": 7, "v": 5.0, "g": 1.3, "l": .8, "auf": 1.5, "dir": v + V(0, .5, 0), "s": 40.0})
				sp.fx.funken(m + V(0, .8, 0), 3, f, {"n": 12, "v": 9.0, "g": .3, "l": .7, "dir": v, "s": 60.0}); sp.flaeche(m, br + .8, 1.55, el, 2.0, [], an); sp.beben(.28); for k: Feind in sp.feinde: if k.lp > 0 and k.global_position.distance_to(m) < br + .8 + k.rr(): k.friere(2.8)
				await warte(.085); if not is_instance_valid(h): return
		"kiro":
			var st := h.global_position; h.frei = true; h.schutz = 3.0; h.spiele("q", 3.0, Anim.SCHLAG.dolch[3].f); h.frei = true
			for i in 10:
				var hp := h.global_position; var L := sp.feinde.filter(func(k: Feind) -> bool: return k.lp > 0 and k.global_position.distance_to(st) < 11.0 + k.rr()); var zp := st + V(cos(i * 2.51), 0, sin(i * 2.51)) * 3.6; var k2: Feind = null
				if L.size(): k2 = L[i % L.size()]; var d2 := (k2.global_position - hp) * V(1, 0, 1); d2 = d2.normalized() if d2.length() > .2 else Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU); zp = k2.global_position + d2.rotated(Vector3.UP, randf_range(-.5, .5)) * (k2.rr() + 1.1)
				var by := sp.boden(zp + V(0, 2.0, 0)); zp.y = by + .05 if absf(by - st.y) < 4 else st.y; var wd := sp.strahl(hp + V(0, .7, 0), zp + V(0, .7, 0)); if wd: zp = hp
				sp.fx.blitz(hp + V(0, .5, 0), zp + V(0, .6, 0), f, .12, .30); var sch: Vector3 = (k2.global_position if k2 else st) - zp; h.global_position = zp; h.reset_physics_interpolation(); h.ziel_yaw = atan2(-sch.x, -sch.z); h.yaw = h.ziel_yaw; h.bilder = Anim.SCHLAG.dolch[i % 3].f; h.bild_t = .05
				var tp: Vector3 = k2.mitte() if k2 else zp + V(0, .7, 0); sp.fx.kratz(tp, f, .8, .8 if i % 2 else -.8, 1); sp.fx.funken(tp, 6, f, {"n": 9, "v": 9.0, "g": .3, "l": .22, "auf": 0.0}); sp.ton.spiele("wuschspeer", zp, randf_range(1.0, 1.3)); if i % 3 == 0: sp.ton.spiele("blitz", zp, 1.3, -6)
				if k2: sp.schaden(k2, an * 1.05, el, .5, k2.mitte())
				sp.beben(.14); await warte(.12); if not is_instance_valid(h) or h.zu == "tot": return
			h.global_position = st; h.reset_physics_interpolation(); h.bilder = Anim.SCHLAG.dolch[4].f; h.bild_t = .24; await warte(.10); if not is_instance_valid(h): return
			sp.fx.kratz(p + V(0, 1.0, 0), f, 2.2, .8, 1); sp.fx.kratz(p + V(0, 1.0, 0), f, 2.2, -.8, 1); sp.fx.elementstoss(p, el, 6.0); sp.flaeche(p, 6.0, 2.6, el, 3.0, [], an); sp.stopp(.08); sp.beben(.8); sp.ton.spiele("blitz", p, .8); await warte(.3); h.fertig()
