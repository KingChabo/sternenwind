class_name Anim
## Moves a figure without prebuilt clips: walk cycles as formulas, attacks as key poses with target directions for arm and blade
## Pose for pictures and the Star Call
const HELDENPOSE := {"schwert": {h = Vector3(0, .35, 0), c = Vector3(0, .1, 0), k = Vector3(0, -.45, .06), R = [Vector3(.75, -.55, -.25), .5], K = Vector3(.55, .75, -.15), L = [Vector3(-.55, -.75, .1), 1.0], b = [.15, -.2, -.12, -.12]},
	"gross": {h = Vector3(0, .3, 0), c = Vector3(0, .1, 0), k = Vector3(0, -.4, 0), R = [Vector3(.55, -.35, .35), 1.9], K = Vector3(.30, .55, .75), L = [Vector3(-.5, -.85, .1), .8], b = [.2, -.25, -.15, -.1]},
	"speer": {h = Vector3(0, .3, 0), c = Vector3(0, .1, 0), k = Vector3(0, -.4, 0), R = [Vector3(.85, -.35, -.1), .5], K = Vector3(.12, 1, -.05), L = [Vector3(-.5, -.85, .1), .9], b = [.15, -.2, -.15, -.1]},
	"dolch": {h = Vector3(-.05, .35, 0), c = Vector3(0, .15, 0), k = Vector3(0, -.5, 0), R = [Vector3(.75, -.25, -.45), 1.0], K = Vector3(-.55, .75, -.35), L = [Vector3(-.75, -.55, .05), .9], M = Vector3(-.75, .45, -.45), b = [.30, -.45, -.25, -.25]},
	"bogen": {h = Vector3(0, .3, 0), c = Vector3(0, .1, 0), k = Vector3(0, -.4, 0), R = [Vector3(.5, -.85, .05), .9], K = Vector3(0, 0, -1), L = [Vector3(-.75, -.55, -.2), .35], b = [.15, -.2, -.15, -.1]}}
const A45R := Vector3(.71736, -.69671, 0)
const A45L := Vector3(-.71736, -.69671, 0)
const BEIN := ["ulegR", "llegR", "footR", "ulegL", "llegL", "footL"]
var f: Figur
var q := {}                   # bone -> smoothed rotation
var ph := 0.0; var t := 0.0; var hoch := 0.0; var vorn := 0.0
var mann := false
var greif2 := false           # the left hand grips too
var fkt := 1.0
var lang := 1.0                # stride length, short legs take shorter steps
func _init(fig: Figur) -> void: f = fig; mann = fig.info.mann
static func aus(a: Vector3, b: Vector3) -> Quaternion:
	a = a.normalized(); b = b.normalized(); return Quaternion(a, b) if a.dot(b) > -.9995 else Quaternion(Vector3.UP if absf(a.y) < .9 else Vector3.RIGHT, PI)
func _s(z: Dictionary, k: String, x := 0.0, y := 0.0, w := 0.0) -> void: z[k] = Quaternion.from_euler(Vector3(x, y, w))
## Basic stance and locomotion. art: stand, walk, run, sprint, air, fall, glide, climb, swim, fight, sit
func ziel(art: String, dt: float, v: float, extra := {}) -> Dictionary:
	var z := {}; t += dt; var at := sin(t * 1.9); hoch = 0.0; vorn = 0.0; var m := 1.0 if mann else 0.0
	match art:
		"stehen", "kampf":
			var k := art == "kampf"
			_s(z, "hips", 0, .10 if not k else .42, .025 * (1.0 - m)); _s(z, "spine", .02 + at * .008 - (.10 if k else 0.0), -.03, -.03 * (1.0 - m)); _s(z, "chest", at * .014, -.05 - (.16 if k else 0.0), 0); _s(z, "neck", 0, .04, .0); _s(z, "head", -.02 - at * .01 + (.08 if k else 0.0), .10 - (.26 if k else 0.0) + .12 * sin(t * .37), .03)
			_s(z, "uarmR", .06 + at * .02 + (.12 if k else 0.0), .10, -.58 - m * .02 + at * .012); _s(z, "larmR", .30 + (.45 if k else 0.0), 0, -.04); _s(z, "uarmL", -.04 + at * .02, -.1, .56 + m * .02 - at * .012); _s(z, "larmL", .34 + (.5 if k else 0.0), 0, .1)
			_s(z, "ulegR", .03 + (.22 if k else 0.0), 0, .0 + .05 * m); _s(z, "llegR", -.04 - (.36 if k else 0.0)); _s(z, "footR", .02 + (.12 if k else 0.0)); _s(z, "ulegL", .08 - (.30 if k else 0.0), .12, -.09 + (-.05 if k else 0.0)); _s(z, "llegL", -.14 - (.16 if k else 0.0)); _s(z, "footL", .05 + (.18 if k else 0.0)); hoch = -.045 if k else 0.0
		"gehen", "laufen", "rennen": _lauf(z, v, dt, extra)
		"luft", "fallen":
			var k := art == "fallen"; _s(z, "hips", -.10); _s(z, "spine", -.05); _s(z, "chest", -.04); _s(z, "head", .10 if not k else -.10)
			_s(z, "uarmR", -.2 if not k else .1, .2, .10 if k else -.25); _s(z, "larmR", .5); _s(z, "uarmL", -.2 if not k else .1, -.2, -.10 if k else .25); _s(z, "larmL", .5); _s(z, "ulegR", .95 if not k else .55); _s(z, "llegR", -1.25 if not k else -.8); _s(z, "ulegL", -.10); _s(z, "llegL", -.55); _s(z, "footL", -.4); _s(z, "footR", -.3)
		"gleiten":
			var w := .05 * sin(t * 2.3); _s(z, "hips", -.42 + w, 0, extra.get("neig", 0.0) * .35); _s(z, "spine", .10); _s(z, "chest", .12); _s(z, "head", .22); z["uarmR"] = aus(A45R, Vector3(.55, .80, -.10)); _s(z, "larmR", .25); z["uarmL"] = aus(A45L, Vector3(-.55, .80, -.10)); _s(z, "larmL", .25); _s(z, "ulegR", -.10 + w); _s(z, "llegR", -.30 - w); _s(z, "footR", -.5); _s(z, "ulegL", .10 - w); _s(z, "llegL", -.55 + w); _s(z, "footL", -.5)
		"klettern": _kletter(z, v, dt, extra)
		"schwimmen":
			ph += dt * (2.6 + v * .7); var s := sin(ph); _s(z, "hips", -1.05 - .06 * s); _s(z, "spine", .12); _s(z, "chest", .12); _s(z, "head", .62); var o := .5 + .5 * s
			for S: Array in [["R", 1.0], ["L", -1.0]]: z["uarm" + S[0]] = aus(A45R if S[1] > 0 else A45L, Vector3(S[1] * lerpf(.15, 1.0, o), lerpf(1.0, .1, o), -.25)); _s(z, "larm" + S[0], lerpf(.2, .9, 1.0 - o)); _s(z, "uleg" + S[0], .15 + .35 * sin(ph * 1.0 + 1.0) * S[1], 0, .10 * S[1]); _s(z, "lleg" + S[0], -.35 - .25 * cos(ph + 1.0) * S[1]); _s(z, "foot" + S[0], -.6)
			hoch = -.30
		"sitzen":
			_s(z, "spine", -.08); _s(z, "ulegR", 1.35, .1, .1); _s(z, "llegR", -1.45); _s(z, "ulegL", 1.35, -.1, -.1); _s(z, "llegL", -1.45); _s(z, "uarmR", .5, 0, -.55); _s(z, "larmR", .6); _s(z, "uarmL", .5, 0, .55); _s(z, "larmL", .6); hoch = -.42
	fest = fest + dt if art == _art or (art in GANG and _art in GANG) else 0.0; _art = art; if art in GANG or art == "klettern": z["_l"] = fest
	var d := .85 if art in ["laufen", "rennen"] else .5
	for b in ["fingAR", "fingBR", "fingAL", "fingBL"]: _s(z, b, 0, 0, -d if b.ends_with("R") else d)
	return z
## ---- Legs and arms from target points: the foot stays planted on the ground, the hand stays on the hold
const GANG := ["gehen", "laufen", "rennen"]
var fest := 0.0; var _art := ""
static func _dx(w: float) -> Quaternion: return Quaternion(Vector3.RIGHT, w)
## Two-bone limb towards point p (in the parent bone's space, from the joint); beuge -1 knee, +1 elbow; aussen turns knee or elbow around the axis
static func _glied(A: Vector3, B: Vector3, p: Vector3, beuge: float, aussen := 0.0) -> Array:
	var a := A.length(); var b := B.length(); var d := clampf(p.length(), absf(a - b) + .02, (a + b) * .997); var bg := PI - acos(clampf((a * a + b * b - d * d) / (2 * a * b), -1, 1)); var ql := _dx(bg * beuge); var v0 := A + ql * B; var r := p.normalized()
	return [(Quaternion(r, aussen) * aus(v0, r)).normalized(), ql]
## Arm from directions in chest space: upper arm, forearm
func _arm(z: Dictionary, S: String, d1: Vector3, d2: Vector3) -> void:
	var a := A45R if S == "R" else A45L; d1 = d1.normalized(); d2 = d2.normalized(); var q1 := aus(a, d1); z["uarm" + S] = q1; z["larm" + S] = (q1.inverse() * aus(d1, d2) * q1).normalized()
static func _drei(r: float, a: float, b: float, c: float) -> float: return lerpf(a, b, r) if r < 1.0 else lerpf(b, c, r - 1.0)
func _lauf(z: Dictionary, v: float, dt: float, extra: Dictionary) -> void:
	var g: float = f.info.gross; var bl: float = f.J.ulegR.y - f.J.footR.y; var vn := v / bl; var r := clampf((vn - 2.6) / 4.6, 0, 1) + clampf((vn - 7.6) / 3.8, 0, 1)      # 0 walk, 1 run, 2 sprint: stepless from the speed
	var zyk := (.95 + .46 * vn) * bl if vn < 7.6 else (4.45 + .36 * (vn - 7.6)) * bl; var stand := clampf(1.16 * bl / zyk, .19, .60); ph = fposmod(ph + v * dt / zyk * TAU, TAU); var u0 := ph / TAU; var m := .75 if mann else 1.0
	var mitte := cos(2.0 * (ph - PI * stand)); hoch = (-_drei(r, .035, .095, .115) + mitte * _drei(r, .016, -.034, -.040)) * bl / g; vorn = 0.0
	var c := cos(ph); var s := sin(ph); var be := .16 if mann else .13; var arm := _drei(r, .42, .82, 1.02)
	_s(z, "hips", -_drei(r, .04, .15, .25), _drei(r, .09, .17, .22) * c * m, .035 * s * m); _s(z, "spine", -_drei(r, .02, .10, .16), -_drei(r, .08, .16, .22) * c * m, -.02 * s * m); _s(z, "chest", -_drei(r, .0, .06, .12), -_drei(r, .10, .24, .32) * c); _s(z, "neck", _drei(r, .02, .12, .21), _drei(r, .05, .12, .16) * c); _s(z, "head", _drei(r, .03, .15, .25), _drei(r, .05, .11, .16) * c)
	var hang: Vector2 = extra.get("hang", Vector2.ZERO); var hq: Quaternion = z.hips; var hp: Vector3 = f.J.hips + Vector3(0, hoch * g, 0); var hub := _drei(r, .13, .42, .56) * bl; var vor := _drei(r, .47, .40, .36)
	for S: Array in [["R", 1.0, 0.0], ["L", -1.0, .5]]:
		var u := fposmod(u0 + float(S[2]), 1.0); var lang_ := stand * zyk; var x: float; var y := 0.0; var fp := 0.0
		if u < stand:
			var k := u / stand; x = lang_ * (vor - k); var ab := smoothstep(.52, 1.0, k); y = ab * _drei(r, .13, .17, .19) * bl; fp = -ab * _drei(r, .72, .85, .95) + (1.0 - smoothstep(0.0, .22, k)) * _drei(r, .30, .10, .0)
		else:
			var k := (u - stand) / (1.0 - stand); var p0 := lang_ * (vor - 1.0); var p1 := lang_ * vor; var mm := -lang_ / stand * (1.0 - stand) * _drei(r, .30, .42, .45); var k2 := k * k; var k3 := k2 * k
			x = (2 * k3 - 3 * k2 + 1) * p0 + (k3 - 2 * k2 + k) * mm + (-2 * k3 + 3 * k2) * p1 + (k3 - k2) * mm; var ab0 := _drei(r, .13, .17, .19) * bl; y = ab0 * pow(1.0 - k, 2.0) + hub * pow(sin(PI * pow(k, .80)), 1.25)
			fp = lerpf(-_drei(r, .72, .95, 1.10), _drei(r, .30, .10, .0), smoothstep(.10, .88, k)) - _drei(r, .0, .35, .55) * sin(PI * clampf(k * 1.6, 0, 1))
		var sx: float = f.J["foot" + S[0]].x * _drei(r, .80, .55, .45); var ziel_ := Vector3(sx, float(f.J["foot" + S[0]].y) + y + clampf(x * hang.x + sx * hang.y, -.45 * bl, .45 * bl), -x); var hu: Vector3 = f.J["uleg" + S[0]] - f.J.hips
		var q := _glied(f.J["lleg" + S[0]] - f.J["uleg" + S[0]], f.J["foot" + S[0]] - f.J["lleg" + S[0]], hq.inverse() * (ziel_ - hp) - hu, -1.0, -.06 * float(S[1])); z["uleg" + S[0]] = q[0]; z["lleg" + S[0]] = q[1]; z["foot" + S[0]] = ((hq * (q[0] as Quaternion) * (q[1] as Quaternion)).inverse() * _dx(fp + atan(hang.x) * (1.0 if u < stand else .5))).normalized()
		# the arm swings against the leg on the same side
		var sw := -cos(TAU * u - .25); var w := _drei(r, -.02, -.22, -.26) + arm * sw * (1.0 if sw > 0 else 1.05); var bg := _drei(r, .30, 1.55, 1.72) + _drei(r, .16, .22, .26) * sw; var sei: float = S[1]
		var d1 := Vector3(sei * (_drei(r, .24, .34, .36) + be), -cos(w), -sin(w)); var d2 := Vector3(sei * _drei(r, .10, -.10 - .28 * maxf(sw, 0), -.10 - .34 * maxf(sw, 0)), -cos(w + bg), -sin(w + bg)); _arm(z, S[0], d1, d2); _s(z, "hand" + S[0], .1, 0, 0)
## Climbing: reach with opposite hand and foot. kv = movement on the wall (sideways, up) in m/s, ab = distance from body centre to wall
func _kletter(z: Dictionary, v: float, dt: float, extra: Dictionary) -> void:
	var g: float = f.info.gross; var kv: Vector2 = extra.get("kv", Vector2(0, v)); var ab: float = extra.get("ab", .42); var t_ := kv.length(); var ri := kv / t_ if t_ > .05 else Vector2.ZERO; var weit := .52 * g; ph = fposmod(ph + t_ * dt / (weit * 1.55) * TAU, TAU); var u0 := ph / TAU; var c := cos(ph)
	var ruck := .5 + .5 * cos(2.0 * ph); hoch = -.06 + .03 * ruck * signf(t_); vorn = .02; _s(z, "hips", -.10, .10 * c * minf(t_, 1), .07 * c * minf(t_, 1)); _s(z, "spine", -.04, -.05 * c * minf(t_, 1), -.05 * c * minf(t_, 1)); _s(z, "chest", .02, 0, 0); _s(z, "neck", .14, ri.x * -.15, 0); _s(z, "head", .30, ri.x * -.25, 0)
	var hq: Quaternion = z.hips; var hp: Vector3 = f.J.hips + Vector3(0, hoch, -vorn) * g; var sq: Quaternion = hq * (z.spine as Quaternion); var sp_: Vector3 = hp + hq * (f.J.spine - f.J.hips); var cq: Quaternion = sq * (z.chest as Quaternion); var cp: Vector3 = sp_ + sq * (f.J.chest - f.J.spine)
	for S: Array in [["R", 1.0, 0.0], ["L", -1.0, .5]]:
		for hand: bool in [true, false]:
			var u := fposmod(u0 + float(S[2]) + (0.0 if hand else .5), 1.0); var o := Vector2.ZERO; var weg_ := 0.0
			if t_ > .05: o = ri * weit * (.5 - u / .62) if u < .62 else ri * weit * (-.5 + smoothstep(0, 1, (u - .62) / .38)); weg_ = 0.0 if u < .62 else sin(PI * (u - .62) / .38) * .13 * g
			var se: float = S[1]
			if hand:
				var h0: Vector3 = f.J["uarm" + S[0]]; var zi := Vector3(h0.x + se * .10 * g + o.x * .7, h0.y + .20 * g + o.y * .72, -ab + .045 * g + weg_); var gel: Vector3 = f.J["uarm" + S[0]] - f.J.chest; var A: Vector3 = f.J["larm" + S[0]] - f.J["uarm" + S[0]]; var B: Vector3 = f.J["hand" + S[0]] - f.J["larm" + S[0]]
				var q := _glied(A, B, cq.inverse() * (zi - cp) - gel, 1.0, se * -.55); z["uarm" + S[0]] = q[0]; z["larm" + S[0]] = q[1]; var ga: Quaternion = cq * (q[0] as Quaternion) * (q[1] as Quaternion); z["hand" + S[0]] = (ga.inverse() * aus(ga * B.normalized(), Vector3(0, .9, -.42)) * ga).normalized()
			else:
				var h0: Vector3 = f.J["foot" + S[0]]; var bl: float = f.J.ulegR.y - f.J.footR.y; var zi := Vector3(h0.x * 1.0 + se * .10 * g + o.x * .7, h0.y + .30 * bl + o.y * .72, -ab + .13 * g + weg_); var gel: Vector3 = f.J["uleg" + S[0]] - f.J.hips
				var q := _glied(f.J["lleg" + S[0]] - f.J["uleg" + S[0]], f.J["foot" + S[0]] - f.J["lleg" + S[0]], hq.inverse() * (zi - hp) - gel, -1.0, se * -.62); z["uleg" + S[0]] = q[0]; z["lleg" + S[0]] = q[1]; z["foot" + S[0]] = ((hq * (q[0] as Quaternion) * (q[1] as Quaternion)).inverse() * Quaternion.from_euler(Vector3(.25, se * -.35, 0))).normalized()
## Key pose: {h: Vector3 hips, s: Vector3 back, c: Vector3 chest, k: head, R: [direction, bend], K: blade direction, L: [..], b: [ulR, llR, ulL, llL], d: depth, v: forward shift}
func bild(k: Dictionary) -> Dictionary:
	var z := {}; z["hips"] = Quaternion.from_euler(k.get("h", Vector3.ZERO)); z["spine"] = Quaternion.from_euler(k.get("s", Vector3.ZERO)); z["chest"] = Quaternion.from_euler(k.get("c", Vector3.ZERO)); z["neck"] = Quaternion.from_euler(k.get("k", Vector3.ZERO) * .4); z["head"] = Quaternion.from_euler(k.get("k", Vector3.ZERO) * .6)
	var r: Array = k.get("R", [Vector3(.3, -1, 0), .4]); z["uarmR"] = aus(A45R, r[0]); z["larmR"] = Quaternion(Vector3.RIGHT, r[1]); var l: Array = k.get("L", [Vector3(-.45, -.9, .1), .7]); z["uarmL"] = aus(A45L, l[0]); z["larmL"] = Quaternion(Vector3.RIGHT, l[1])
	var kl: Vector3 = k.get("K", Vector3(0, .3, -1)); kl = z.hips * kl if absf((k.get("h", Vector3.ZERO) as Vector3).y) > 1.1 else kl; var g: Quaternion = z.hips * z.spine * z.chest * z.uarmR * z.larmR; var v0 := g * Vector3(0, 0, -1); z["handR"] = (g.inverse() * aus(v0, kl) * g).normalized()
	var b: Array = k.get("b", [.25, -.35, -.25, -.2]); _s(z, "ulegR", b[0], 0, .10); _s(z, "llegR", b[1]); _s(z, "footR", -(b[0] + b[1]) * .8); _s(z, "ulegL", b[2], .1, -.12); _s(z, "llegL", b[3]); _s(z, "footL", -(b[2] + b[3]) * .8); z["_d"] = k.get("d", -.05); z["_v"] = k.get("v", 0.0)
	if k.has("M"): var gl: Quaternion = z.hips * z.spine * z.chest * z.uarmL * z.larmL; z["handL"] = (gl.inverse() * aus(gl * Vector3(0, 0, -1), k.M) * gl).normalized()
	for n in ["fingAR", "fingBR", "fingAL", "fingBL"]: _s(z, n, 0, 0, -1.25 if n.ends_with("R") else (1.25 if greif2 else .6))
	return z
## Sequence of [time, pose, curve]; curve: "zu" speeding up, "ab" slowing down
func folge(F: Array, x: float) -> Dictionary:
	if x <= F[0][0]: return bild(F[0][1])
	for i in F.size() - 1:
		if x < F[i + 1][0]:
			var u: float = (x - F[i][0]) / (F[i + 1][0] - F[i][0]); var k: String = F[i + 1][2] if F[i + 1].size() > 2 else ""; u = u * u * u if k == "zu" else (1.0 - pow(1.0 - u, 3.0) if k == "ab" else smoothstep(0.0, 1.0, u))
			var a := bild(F[i][1]); var b := bild(F[i + 1][1]); var z := {}
			for n: String in a: z[n] = lerpf(a[n], b[n], u) if a[n] is float else (a[n] as Quaternion).slerp(b[n], u)
			return z
	return bild(F[-1][1])
## fixed poses of the hero: roll, flinch, dead
func lage(n: String, _x: float) -> Dictionary:
	match n:
		"rolle": return bild({h = Vector3(-.75, 0, 0), s = Vector3(-.2, 0, 0), k = Vector3(.5, 0, 0), R = [Vector3(.5, -.5, .8), .5], L = [Vector3(-.5, -.5, .8), .5], K = Vector3(.3, 0, 1), b = [1.0, -1.3, -.5, -.5], d = -.28})
		"zieh":      # over the ledge: arms push down, one knee comes up
			var u := smoothstep(.0, .34, _x); return bild({h = Vector3(lerpf(-.15, -.55, u), 0, .05), s = Vector3(-.15, 0, 0), c = Vector3(-.1, 0, 0), k = Vector3(.35, 0, 0), R = [Vector3(.30, lerpf(.8, -.85, u), -.55), lerpf(.9, .25, u)], L = [Vector3(-.30, lerpf(.7, -.85, u), -.55), lerpf(1.0, .25, u)], K = Vector3(.1, .1, -1), b = [lerpf(.4, 1.55, u), lerpf(-.9, -1.75, u), lerpf(.1, -.15, u), -.35], d = -.06 * u})
		"zuck": return bild({h = Vector3(.25, 0, 0), s = Vector3(.15, 0, 0), k = Vector3(-.3, .2, 0), R = [Vector3(.7, -.4, -.4), .6], L = [Vector3(-.7, -.4, -.4), .6], K = Vector3(.5, .5, -.5), b = [.3, -.6, -.2, -.4], d = -.12})
	return bild({h = Vector3(-.4, 0, 0), s = Vector3(-.4, 0, 0), c = Vector3(-.3, 0, 0), k = Vector3(-.6, 0, 0), R = [Vector3(.3, -1, -.3), .5], K = Vector3(.3, -.4, -1), b = [1.4, -2.2, .2, -2.0], d = -.52})
func rufbild() -> Array: return Kraft.hebe()
## Apply the target; tempo = how fast it is smoothed (0 = at once)
func setze(z: Dictionary, dt: float, tempo := 14.0) -> void:
	if tempo > 0 and z.has("_l"): tempo = lerpf(tempo, 95.0, smoothstep(.05, .40, z["_l"]))      # do not lag behind the beat, or the feet will slide
	var u := 1.0 if tempo <= 0 else 1.0 - exp(-tempo * dt); var sk := f.skel
	for n: String in ["hips", "spine", "chest", "neck", "head", "uarmR", "larmR", "handR", "uarmL", "larmL", "handL", "ulegR", "llegR", "footR", "ulegL", "llegL", "footL", "fingAR", "fingBR", "fingAL", "fingBL"]:
		if not f.id.has(n): continue
		var a: Quaternion = q.get(n, Quaternion.IDENTITY); var b: Quaternion = z.get(n, Quaternion.IDENTITY); a = a.slerp(b, u); q[n] = a; sk.set_bone_pose_rotation(f.id[n], a)
	hoch = z.get("_d", hoch); vorn = z.get("_v", 0.0); var h: Vector3 = q.get("_h", Vector3.ZERO); h = h.lerp(Vector3(0, hoch, -vorn) * f.info.gross, u); q["_h"] = h; sk.set_bone_pose_position(f.id.hips, f.J.hips + h)
## put the left hand on a point (skeleton space), e.g. on a long grip
func greif(p: Vector3, S := "L") -> void:
	var sk := f.skel; var c := sk.get_bone_global_pose(f.id.chest); var sh: Vector3 = f.J["uarm" + S] - f.J.chest; var la: Vector3 = f.J["larm" + S] - f.J["uarm" + S]; var lb: Vector3 = f.J["hand" + S] - f.J["larm" + S]; var z := c.affine_inverse() * p - sh; var A := la.length(); var B := lb.length() * 1.18; var d := clampf(z.length(), absf(A - B) + .01, (A + B) * .998)
	var bg := PI - acos(clampf((A * A + B * B - d * d) / (2 * A * B), -1, 1)); var vb := Quaternion(Vector3.RIGHT, bg / .9) * (lb * 1.18); var v0 := la + vb; var qa := aus(v0, z); sk.set_bone_pose_rotation(f.id["uarm" + S], qa); sk.set_bone_pose_rotation(f.id["larm" + S], Quaternion(Vector3.RIGHT, bg / .9)); q["uarm" + S] = qa; q["larm" + S] = Quaternion(Vector3.RIGHT, bg / .9)

# ------------------------------------------------ Attacks: duration, hit times, reach, arc (degrees), factor, forward push, poses
static func V(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
static var R1 := {h = Vector3(0, .25, 0), R = [Vector3(.35, -.95, .1), .5], K = Vector3(.2, .3, -1)}
static var SCHLAG := {
	"schwert": [
		{d = .50, t = [.17], r = 2.7, w = 130, x = .95, v = 1.6, f = [[0, {h = V(0, -.55, 0), c = V(.05, -.75, 0), k = V(0, .9, 0), R = [V(.75, .65, .45), .9], K = V(.55, .8, .45), L = [V(-.6, -.5, -.6), .8], b = [-.15, -.35, .45, -.55], d = -.06}], [.09, {h = V(0, -.6, 0), c = V(.08, -.85, 0), k = V(0, 1.0, 0), R = [V(.7, .75, .5), 1.0], K = V(.6, .7, .7), L = [V(-.6, -.4, -.7), .8], b = [-.2, -.35, .5, -.6], d = -.06}, "ab"], [.21, {h = V(-.12, .45, 0), c = V(-.10, .55, 0), k = V(0, -.6, 0), R = [V(-.25, -.35, -.95), .25], K = V(-.9, -.35, -.35), L = [V(-.7, -.5, .5), .7], b = [.65, -.55, -.5, -.25], d = -.14, v = .10}, "zu"], [.32, {h = V(-.10, .55, 0), c = V(-.08, .7, 0), k = V(0, -.7, 0), R = [V(-.45, -.55, -.75), .35], K = V(-.95, -.3, .2), L = [V(-.7, -.5, .5), .7], b = [.65, -.55, -.5, -.25], d = -.14, v = .10}, "ab"]]},
		{d = .46, t = [.15], r = 2.7, w = 140, x = 1.0, v = 1.3, f = [[0, {h = V(-.08, .6, 0), c = V(0, .8, 0), k = V(0, -.8, 0), R = [V(-.55, -.3, -.8), .9], K = V(-.95, .1, .4), b = [.5, -.55, -.45, -.3], d = -.12}], [.06, {h = V(-.08, .65, 0), c = V(0, .85, 0), k = V(0, -.9, 0), R = [V(-.6, -.25, -.75), 1.0], K = V(-.9, .1, .6), b = [.5, -.55, -.45, -.3], d = -.12}, "ab"], [.18, {h = V(-.05, -.35, 0), c = V(0, -.55, 0), k = V(0, .6, 0), R = [V(.85, .15, -.6), .15], K = V(.95, .25, -.35), L = [V(-.5, -.75, .4), .9], b = [.2, -.3, .35, -.5], d = -.10, v = .08}, "zu"], [.30, {h = V(-.04, -.5, 0), c = V(0, -.7, 0), k = V(0, .8, 0), R = [V(.95, .3, -.1), .2], K = V(.9, .4, .3), L = [V(-.5, -.75, .4), .9], b = [.2, -.3, .35, -.5], d = -.10, v = .08}, "ab"]]},
		{d = .58, t = [.17, .31], r = 2.8, w = 220, x = .72, v = 1.4, f = [[0, {h = V(0, -.6, 0), c = V(0, -.8, 0), k = V(0, .8, 0), R = [V(.95, .1, .3), .4], K = V(.8, .3, .7), b = [.1, -.3, .35, -.5]}], [.18, {h = V(-.05, 1.2, 0), c = V(0, .7, 0), k = V(0, -.6, 0), R = [V(.2, -.1, -1), .15], K = V(-.8, .1, -.6), L = [V(-.9, -.1, .4), .5], b = [.4, -.5, -.2, -.6], d = -.10}, "zu"], [.33, {h = V(-.05, 3.6, 0), c = V(0, .5, 0), k = V(0, -.4, 0), R = [V(.3, .15, -1), .10], K = V(-.6, .4, -.8), L = [V(-.9, .1, .4), .5], b = [.3, -.45, .1, -.8], d = -.06}], [.44, {h = V(-.08, 6.28 + .3, 0), c = V(0, .3, 0), k = V(0, -.4, 0), R = [V(-.2, -.3, -1), .3], K = V(-.9, .1, -.3), L = [V(-.8, -.4, .4), .6], b = [.5, -.55, -.45, -.3], d = -.12}, "ab"]]},
		{d = .74, t = [.32], r = 3.1, w = 120, x = 1.55, v = 2.4, hoch = 1, f = [[0, {h = V(.1, -.3, 0), c = V(.2, -.4, 0), R = [V(.4, .9, .3), 1.2], K = V(.2, .6, .9), L = [V(-.4, .8, .2), 1.0], b = [.8, -1.2, .1, -.8], d = .10}], [.22, {h = V(.15, -.25, 0), c = V(.32, -.3, 0), k = V(-.2, .2, 0), R = [V(.3, 1, .35), 1.3], K = V(.1, .35, 1), L = [V(-.3, .95, .2), 1.2], b = [.9, -1.3, .0, -.9], d = .22}, "ab"], [.35, {h = V(-.35, .15, 0), c = V(-.40, .15, 0), k = V(.4, 0, 0), R = [V(.05, -.35, -1), .1], K = V(-.05, -.75, -.7), L = [V(-.2, -.4, -.9), .4], b = [.95, -1.0, -.55, -.35], d = -.26, v = .14}, "zu"], [.56, {h = V(-.32, .15, 0), c = V(-.36, .15, 0), k = V(.4, 0, 0), R = [V(.05, -.45, -.95), .15], K = V(-.05, -.8, -.6), L = [V(-.2, -.5, -.8), .5], b = [.95, -1.0, -.55, -.35], d = -.26, v = .14}]]}],
	"gross": [
		{d = .86, t = [.36], r = 3.4, w = 170, x = 1.6, v = 1.8, f = [[0, {h = V(0, -.7, 0), c = V(.05, -.8, 0), k = V(0, .9, 0), R = [V(.85, -.1, .5), .5], K = V(.55, .25, 1), b = [-.1, -.4, .5, -.65], d = -.10}], [.24, {h = V(0, -.95, 0), c = V(.08, -1.0, 0), k = V(0, 1.1, 0), R = [V(.8, .05, .7), .5], K = V(.35, .35, 1), b = [-.15, -.4, .55, -.7], d = -.13}, "ab"], [.40, {h = V(-.12, .7, 0), c = V(-.1, .7, 0), k = V(0, -.8, 0), R = [V(-.35, -.35, -.95), .2], K = V(-1, -.05, -.3), b = [.7, -.7, -.55, -.3], d = -.18, v = .12}, "zu"], [.62, {h = V(-.10, .95, 0), c = V(-.08, .9, 0), k = V(0, -1.0, 0), R = [V(-.6, -.35, -.7), .4], K = V(-.8, .1, .7), b = [.7, -.7, -.55, -.3], d = -.18, v = .12}, "ab"]]},
		{d = .84, t = [.34], r = 3.4, w = 170, x = 1.7, v = 1.5, f = [[0, {h = V(-.1, .9, 0), c = V(0, .9, 0), k = V(0, -1, 0), R = [V(-.6, -.2, -.7), .7], K = V(-.8, .2, .7), b = [.6, -.65, -.5, -.3], d = -.16}], [.20, {h = V(-.1, 1.05, 0), c = V(0, 1.0, 0), k = V(0, -1.1, 0), R = [V(-.6, -.15, -.7), .8], K = V(-.6, .3, .9), b = [.6, -.65, -.5, -.3], d = -.17}, "ab"], [.38, {h = V(-.05, -.6, 0), c = V(0, -.6, 0), k = V(0, .7, 0), R = [V(.8, .1, -.7), .15], K = V(.95, .25, -.2), b = [.2, -.4, .5, -.65], d = -.13, v = .1}, "zu"], [.60, {h = V(0, -.9, 0), c = V(0, -.85, 0), k = V(0, 1, 0), R = [V(.95, .25, .1), .3], K = V(.6, .5, .8), b = [.2, -.4, .5, -.65], d = -.13, v = .1}, "ab"]]},
		{d = 1.08, t = [.52], r = 3.8, w = 110, x = 2.5, v = 2.6, hoch = 1, beben = 1, f = [[0, {h = V(.05, -.2, 0), c = V(.15, -.2, 0), R = [V(.3, .8, .2), 1.1], K = V(.1, .7, .7), b = [.5, -.8, -.1, -.5], d = 0.0}], [.36, {h = V(.22, -.15, 0), c = V(.40, -.15, 0), k = V(-.25, .1, 0), R = [V(.2, 1, .4), 1.35], K = V(.05, .1, 1), b = [.9, -1.3, .1, -1.0], d = .30}, "ab"], [.54, {h = V(-.45, .1, 0), c = V(-.45, .1, 0), k = V(.5, 0, 0), R = [V(.05, -.45, -1), .1], K = V(0, -.62, -.8), b = [1.05, -1.2, -.55, -.45], d = -.32, v = .16}, "zu"], [.82, {h = V(-.42, .1, 0), c = V(-.42, .1, 0), k = V(.5, 0, 0), R = [V(.05, -.5, -.95), .12], K = V(0, -.65, -.75), b = [1.05, -1.2, -.55, -.45], d = -.32, v = .16}]]}],
	"speer": [
		{d = .42, t = [.15], r = 3.5, w = 60, x = .85, v = 1.4, f = [[0, {h = V(0, -.6, 0), c = V(0, -.5, 0), k = V(0, .9, 0), R = [V(.5, -.6, .7), 1.3], K = V(-.1, .05, -1), b = [-.1, -.3, .4, -.5], d = -.08}], [.07, {h = V(0, -.75, 0), c = V(0, -.6, 0), k = V(0, 1, 0), R = [V(.5, -.55, .85), 1.4], K = V(-.05, .02, -1), b = [-.15, -.3, .45, -.55], d = -.10}, "ab"], [.17, {h = V(-.1, .5, 0), c = V(-.05, .5, 0), k = V(0, -.8, 0), R = [V(.1, -.15, -1), .05], K = V(0, .0, -1), b = [.75, -.7, -.55, -.25], d = -.18, v = .16}, "zu"], [.28, {h = V(-.1, .5, 0), c = V(-.05, .5, 0), k = V(0, -.8, 0), R = [V(.12, -.2, -1), .15], K = V(0, .02, -1), b = [.75, -.7, -.55, -.25], d = -.18, v = .14}]]},
		{d = .50, t = [.10, .24], r = 3.5, w = 60, x = .55, v = 1.0, f = [[0, {h = V(0, -.4, 0), c = V(0, -.5, 0), k = V(0, .7, 0), R = [V(.5, -.5, .6), 1.3], K = V(0, .1, -1), b = [.3, -.5, -.3, -.3], d = -.12}], [.10, {h = V(-.08, .4, 0), c = V(0, .4, 0), k = V(0, -.6, 0), R = [V(.1, -.05, -1), .05], K = V(-.05, .12, -1), b = [.6, -.6, -.45, -.25], d = -.14, v = .12}, "zu"], [.17, {h = V(0, -.4, 0), c = V(0, -.45, 0), k = V(0, .7, 0), R = [V(.5, -.45, .6), 1.3], K = V(0, -.05, -1), b = [.5, -.6, -.4, -.25], d = -.14, v = .05}], [.26, {h = V(-.1, .5, 0), c = V(0, .5, 0), k = V(0, -.8, 0), R = [V(.05, -.2, -1), .05], K = V(.05, -.10, -1), b = [.7, -.7, -.5, -.25], d = -.17, v = .16}, "zu"], [.36, {h = V(-.1, .5, 0), c = V(0, .5, 0), k = V(0, -.8, 0), R = [V(.05, -.2, -1), .15], K = V(.05, -.10, -1), b = [.7, -.7, -.5, -.25], d = -.17, v = .14}]]},
		{d = .66, t = [.22, .40], r = 3.3, w = 360, x = .85, v = 1.0, f = [[0, {h = V(0, -.6, 0), c = V(0, -.6, 0), k = V(0, .6, 0), R = [V(.9, .1, .2), .4], K = V(.9, .1, .5), b = [.2, -.4, .2, -.4]}], [.22, {h = V(-.05, 1.8, 0), c = V(0, .4, 0), R = [V(.6, .2, -.8), .2], K = V(-.3, .0, -1), b = [.4, -.5, .1, -.6], d = -.10}, "zu"], [.42, {h = V(-.05, 5.0, 0), c = V(0, .4, 0), R = [V(.5, .4, -.8), .2], K = V(-.4, .1, -.9), b = [.2, -.5, .4, -.6], d = -.08}], [.52, {h = V(-.05, 6.5, 0), c = V(0, .3, 0), k = V(0, -.4, 0), R = [V(.3, -.3, -.9), .4], K = V(-.4, .3, -.9), b = [.4, -.5, -.3, -.3], d = -.10}, "ab"]]},
		{d = .78, t = [.36], r = 3.8, w = 90, x = 1.7, v = 3.0, hoch = 1, f = [[0, {h = V(.1, -.4, 0), c = V(.15, -.4, 0), R = [V(.5, .8, .4), 1.0], K = V(-.1, .4, -.9), b = [.9, -1.3, 0, -.9], d = .1}], [.24, {h = V(.18, -.6, 0), c = V(.25, -.5, 0), k = V(-.1, .5, 0), R = [V(.45, .85, .6), 1.2], K = V(-.05, -.15, -1), b = [1, -1.4, 0, -1], d = .30}, "ab"], [.38, {h = V(-.35, .4, 0), c = V(-.3, .4, 0), k = V(.3, -.5, 0), R = [V(.05, -.45, -1), .05], K = V(0, -.55, -.9), b = [1.0, -1.1, -.6, -.3], d = -.26, v = .2}, "zu"], [.58, {h = V(-.32, .4, 0), c = V(-.28, .4, 0), k = V(.3, -.5, 0), R = [V(.05, -.5, -1), .08], K = V(0, -.6, -.85), b = [1.0, -1.1, -.6, -.3], d = -.26, v = .2}]]}],
	"dolch": [
		{d = .36, t = [.13], r = 2.4, w = 130, x = .80, v = 1.7, f = [[0, {h = V(0, -.5, 0), c = V(.05, -.7, 0), k = V(0, .9, 0), R = [V(.85, .55, .3), 1.0], K = V(.6, .8, .3), L = [V(-.6, -.35, -.7), 1.2], M = V(.2, .5, -.8), b = [-.1, -.4, .5, -.6], d = -.10}], [.07, {h = V(0, -.55, 0), c = V(.06, -.8, 0), k = V(0, 1.0, 0), R = [V(.8, .65, .4), 1.1], K = V(.6, .7, .6), L = [V(-.6, -.3, -.7), 1.3], M = V(.2, .5, -.8), b = [-.15, -.4, .55, -.65], d = -.10}, "ab"], [.16, {h = V(-.15, .5, 0), c = V(-.10, .6, 0), k = V(0, -.7, 0), R = [V(-.35, -.35, -.9), .2], K = V(-.9, -.4, -.4), L = [V(-.8, -.3, .4), 1.1], M = V(-.4, .4, -.8), b = [.7, -.7, -.5, -.3], d = -.16, v = .10}, "zu"], [.25, {h = V(-.12, .6, 0), c = V(-.08, .7, 0), k = V(0, -.8, 0), R = [V(-.5, -.5, -.7), .3], K = V(-.95, -.3, .1), L = [V(-.85, -.1, .5), 1.2], M = V(-.5, .5, -.6), b = [.7, -.7, -.5, -.3], d = -.16, v = .10}, "ab"]]},
		{d = .34, t = [.12], r = 2.4, w = 130, x = .85, v = 1.4, f = [[0, {h = V(-.05, .6, 0), c = V(0, .75, 0), k = V(0, -.9, 0), R = [V(-.4, -.5, -.7), .5], K = V(-.9, 0, -.2), L = [V(-.85, .45, .3), 1.1], M = V(-.6, .7, .5), b = [.6, -.65, -.45, -.3], d = -.14}], [.14, {h = V(-.12, -.45, 0), c = V(-.08, -.65, 0), k = V(0, .7, 0), R = [V(.8, -.3, .4), 1.1], K = V(.4, .4, -.8), L = [V(.35, -.30, -.9), .2], M = V(.9, -.35, -.4), b = [-.35, -.35, .65, -.75], d = -.16, v = .10}, "zu"], [.24, {h = V(-.10, -.55, 0), c = V(-.06, -.75, 0), k = V(0, .8, 0), R = [V(.85, -.1, .5), 1.2], K = V(.5, .5, -.6), L = [V(.5, -.45, -.7), .3], M = V(.95, -.3, .1), b = [-.35, -.35, .65, -.75], d = -.16, v = .10}, "ab"]]},
		{d = .50, t = [.15, .28], r = 2.6, w = 150, x = .75, v = 1.5, f = [[0, {h = V(.05, 0, 0), c = V(.12, 0, 0), R = [V(.9, .6, .25), .9], K = V(.6, .8, .3), L = [V(-.9, .6, .25), .9], M = V(-.6, .8, .3), b = [.3, -.6, -.2, -.5], d = -.06}], [.07, {h = V(.10, 0, 0), c = V(.20, 0, 0), k = V(-.1, 0, 0), R = [V(.9, .7, .4), 1.0], K = V(.5, .7, .6), L = [V(-.9, .7, .4), 1.0], M = V(-.5, .7, .6), b = [.3, -.6, -.2, -.5], d = -.04}, "ab"], [.18, {h = V(-.25, 0, 0), c = V(-.25, 0, 0), k = V(.35, 0, 0), R = [V(-.45, -.35, -.85), .3], K = V(-.9, -.4, -.3), L = [V(.45, -.35, -.85), .3], M = V(.9, -.4, -.3), b = [.8, -.9, -.45, -.4], d = -.20, v = .12}, "zu"], [.30, {h = V(-.05, 0, 0), c = V(.10, 0, 0), k = V(0, 0, 0), R = [V(.95, .15, -.35), .1], K = V(.95, .2, -.2), L = [V(-.95, .15, -.35), .1], M = V(-.95, .2, -.2), b = [.6, -.7, -.45, -.3], d = -.14, v = .12}, "zu"], [.40, {h = V(0, 0, 0), c = V(.12, 0, 0), R = [V(.95, .1, .05), .2], K = V(.9, .3, .3), L = [V(-.95, .1, .05), .2], M = V(-.9, .3, .3), b = [.6, -.7, -.45, -.3], d = -.14, v = .12}, "ab"]]},
		{d = .56, t = [.16, .32], r = 2.8, w = 360, x = .80, v = 1.0, f = [[0, {h = V(0, -.6, 0), c = V(0, -.5, 0), k = V(0, .7, 0), R = [V(.95, .1, .2), .2], K = V(.95, .1, .2), L = [V(-.6, -.2, -.8), .6], M = V(.6, .1, -.8), b = [.1, -.5, .4, -.6], d = -.10}], [.18, {h = V(-.05, 1.4, 0), c = V(0, .3, 0), R = [V(1, .05, -.1), .05], K = V(1, 0, -.1), L = [V(-1, .05, .1), .05], M = V(-1, 0, .1), b = [.5, -.9, .1, -.9], d = -.08}, "zu"], [.36, {h = V(-.05, 4.6, 0), c = V(0, .3, 0), R = [V(1, .15, -.1), .05], K = V(1, .1, -.1), L = [V(-1, .15, .1), .05], M = V(-1, .1, .1), b = [.3, -.9, .4, -.9], d = -.06}], [.48, {h = V(-.05, 6.5, 0), c = V(0, .2, 0), k = V(0, -.3, 0), R = [V(.8, -.2, -.5), .6], K = V(-.4, .6, -.7), L = [V(-.8, -.4, .1), .8], M = V(-.6, .5, -.6), b = [.4, -.6, -.3, -.4], d = -.12}, "ab"]]},
		{d = .72, t = [.33], r = 2.8, w = 110, x = 1.75, v = 2.8, hoch = 1, f = [[0, {h = V(.08, 0, 0), c = V(.18, 0, 0), R = [V(.4, .9, .2), 1.0], K = V(.1, .7, .7), L = [V(-.4, .9, .2), 1.0], M = V(-.1, .7, .7), b = [.9, -1.3, .5, -1.2], d = .08}], [.22, {h = V(.18, 0, 0), c = V(.35, 0, 0), k = V(-.25, 0, 0), R = [V(.3, 1, .4), 1.2], K = V(.05, .3, 1), L = [V(-.3, 1, .4), 1.2], M = V(-.05, .3, 1), b = [1.0, -1.5, .6, -1.4], d = .20}, "ab"], [.35, {h = V(-.40, 0, 0), c = V(-.45, 0, 0), k = V(.45, 0, 0), R = [V(.12, -.35, -1), .1], K = V(-.05, -.75, -.7), L = [V(-.12, -.35, -1), .1], M = V(.05, -.75, -.7), b = [.95, -1.1, -.55, -.4], d = -.24, v = .14}, "zu"], [.54, {h = V(-.38, 0, 0), c = V(-.42, 0, 0), k = V(.45, 0, 0), R = [V(.15, -.45, -.95), .15], K = V(-.05, -.8, -.6), L = [V(-.15, -.45, -.95), .15], M = V(.05, -.8, -.6), b = [.95, -1.1, -.55, -.4], d = -.24, v = .14}]]}],
	"bogen": [
		{d = .44, t = [.20], r = 34, x = .85, v = -.3, f = []}, {d = .40, t = [.17], r = 34, x = .85, v = -.2, f = []}, {d = .58, t = [.20, .32], r = 34, x = .62, v = .2, f = []}, {d = .74, t = [.38], r = 34, x = 1.5, v = -1.6, f = []}]}
## Bow stance: the left arm points at the target, the right hand draws the string; zug 0..1
func bogen(zug: float, neig := 0.0) -> Dictionary:
	return bild({h = V(0, -1.05, 0), c = V(0, -.30, 0), k = V(-neig * .6, 1.25, 0), L = [V(-.95, .02 + sin(neig), .12), .06], R = [V(.75, .05, -.15).lerp(V(.9, .12, .35), zug), lerpf(1.2, 2.2, zug)], b = [.10, -.25, .12, -.25], d = -.04})
