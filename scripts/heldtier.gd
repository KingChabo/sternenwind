class_name HeldTier extends Anim
## Four-legged animal hero: gaits as formulas, attacks with paws, teeth and tail as key poses.
## Pose: {bone: Vector3(x, y, z)} in radians, vu/vl/vf/hu/hl/hf without a side apply to both. _a rear up (hind legs stay upright), _w turn around the middle, _l roll, _y/_z offset, _b keep paws on the ground
const PAAR := ["vu", "vl", "vf", "hu", "hl", "hf"]
const PFOTEN := ["vfR", "vfL", "hfR", "hfL"]
var stil := "pfote"; var flex := .85; var _n: Array[String] = []; var schweif: Array[String] = []; var lehn := 0.0
func _init(fig: Figur, s := "pfote") -> void:
	super(fig); stil = s; flex = {"pfote": .85, "sprung": 1.0, "pranke": .42}.get(s, .8)
	for b: String in f.id:
		var sw := b.begins_with("schw")
		if sw and b.ends_with("0"): schweif.append(b)
		if not sw or b.ends_with("0"): _n.append(b)
## both sides from one entry
static func B(d: Dictionary) -> Dictionary:
	var o := {}
	for k: String in d:
		if k in PAAR: o[k + "R"] = d[k]; o[k + "L"] = (d[k] as Vector3) * Vector3(1, -1, -1)
	for k: String in d: if not k in PAAR: o[k] = d[k]
	return o
## mirrored: right becomes left
static func S(d: Dictionary) -> Dictionary:
	var o := {}
	for k: String in d:
		var n := k; if k.left(2) in PAAR: n = k.left(2) + ("L" if k.ends_with("R") else "R")
		o[n] = (d[k] as Vector3) * Vector3(1, -1, -1) if d[k] is Vector3 else (-float(d[k]) if k in ["_w", "_l"] else d[k])
	return o
static func SF(F: Array) -> Array: return F.map(func(b: Array) -> Array: return [b[0], S(b[1])] + b.slice(2))
func bild(P: Dictionary) -> Dictionary:
	var z := {}; var a: float = P.get("_a", 0.0); var qw := Quaternion(Vector3.UP, P.get("_w", 0.0))
	for n in _n: z[n] = Quaternion.from_euler(P.get(n, Vector3.ZERO))
	if P.has("jaw"): z.jaw = Quaternion(Vector3.RIGHT, maxf((P.jaw as Vector3).x * .62, -.56))      # the mouth does not open any wider
	for s: String in ["R", "L"]: z["hu" + s] = Quaternion(Vector3.RIGHT, -a) * (z["hu" + s] as Quaternion)
	z.hips = qw * Quaternion(Vector3.BACK, P.get("_l", 0.0)) * Quaternion(Vector3.RIGHT, a) * (z.hips as Quaternion); var c := Vector3(0, 0, f.J.hips.z)
	z["_p"] = qw * c - c + qw * (Vector3(0, P.get("_y", 0.0), -float(P.get("_z", 0.0))) * float(f.info.gross)); z["_b"] = P.get("_b", 1.0); return z
func folge(F: Array, x: float) -> Dictionary:
	if x <= F[0][0]: return bild(F[0][1])
	for i in F.size() - 1:
		if x < F[i + 1][0]:
			var u: float = (x - F[i][0]) / (F[i + 1][0] - F[i][0]); var k: String = F[i + 1][2] if F[i + 1].size() > 2 else ""; u = u * u * u if k == "zu" else (1.0 - pow(1.0 - u, 3.0) if k == "ab" else smoothstep(0.0, 1.0, u))
			var a: Dictionary = F[i][1]; var b: Dictionary = F[i + 1][1]; var m := {}
			for n: String in a: m[n] = lerp(a[n], b.get(n, a[n] * 0.0), u)
			for n: String in b: if not a.has(n): m[n] = b[n] * u
			return bild(m)
	return bild(F[-1][1])
func setze(z: Dictionary, dt: float, tempo := 14.0) -> void:
	var u := 1.0 if tempo <= 0 else 1.0 - exp(-tempo * dt); var sk := f.skel
	for n in _n: var a: Quaternion = q.get(n, Quaternion.IDENTITY); a = a.slerp(z.get(n, Quaternion.IDENTITY), u); q[n] = a; sk.set_bone_pose_rotation(f.id[n], a)
	var h: Vector3 = q.get("_h", Vector3.ZERO); h = h.lerp(z.get("_p", Vector3.ZERO), u); q["_h"] = h; var b: float = lerpf(q.get("_k", 1.0), z.get("_b", 1.0), u); q["_k"] = b
	sk.set_bone_pose_position(f.id.hips, f.J.hips + h)
	if b > .01:      # the lowest paw always stands exactly on the ground
		var m := INF; for n: String in PFOTEN: m = minf(m, sk.get_bone_global_pose(f.id[n]).origin.y - (f.J[n] as Vector3).y)
		h.y -= (m - (z.get("_p", Vector3.ZERO) as Vector3).y) * b; sk.set_bone_pose_position(f.id.hips, f.J.hips + h)
func ziel(art: String, dt: float, v: float, extra := {}) -> Dictionary:
	var P := {}; t += dt; var at := sin(t * 1.8); var hy: float = f.J.hips.y; var wedel := .16 * sin(t * 1.5)
	match art:
		"stehen": P = B({"spine": Vector3(at * .015, 0, .02 * sin(t * .6)), "chest": Vector3(at * .012, 0, 0), "neck": Vector3(.04 + at * .025, .30 * _blick(t * .33), 0), "head": Vector3(-.04, .38 * _blick(t * .33 + .15), .12 * _blick(t * .21 + 2.0)), "vf": Vector3(.03, 0, 0), "huR": Vector3(.10, 0, 0), "hlR": Vector3(-.16, 0, 0), "hfR": Vector3(.10, 0, 0)})
		"kampf": P = B({"_y": 0.0, "_a": -.05, "vu": Vector3(-.30, 0, .10), "vl": Vector3(.55, 0, 0), "vf": Vector3(-.22, 0, 0), "hu": Vector3(.34, 0, .06), "hl": Vector3(-.62, 0, 0), "hf": Vector3(.32, 0, 0), "spine": Vector3(at * .03, 0, 0), "chest": Vector3(.05, .06 * sin(t * 2.3), 0), "neck": Vector3(-.26 + at * .03, .08 * sin(t * 1.1), 0), "head": Vector3(.28, 0, .04 * sin(t * 1.7)), "jaw": Vector3(-.12 - .06 * at, 0, 0)}); wedel = .34 * sin(t * 3.4)
		"gehen", "laufen", "rennen": P = _gang(dt, v, hy)
		"luft": P = B({"_a": .30, "vu": Vector3(1.05, 0, 0), "vl": Vector3(-1.0, 0, 0), "vf": Vector3(-.4, 0, 0), "hu": Vector3(-.55, 0, 0), "hl": Vector3(.20, 0, 0), "hf": Vector3(-.35, 0, 0), "neck": Vector3(-.05, 0, 0), "head": Vector3(-.10, 0, 0)})
		"fallen": P = B({"_a": -.16, "vu": Vector3(.62, 0, .12), "vl": Vector3(-.10, 0, 0), "vf": Vector3(.25, 0, 0), "hu": Vector3(.30, 0, .10), "hl": Vector3(-.55, 0, 0), "hf": Vector3(.2, 0, 0), "neck": Vector3(.10, 0, 0), "head": Vector3(-.05, 0, 0)}); wedel = 0.0
		"gleiten":
			var w := .07 * sin(t * 2.6); P = B({"_b": 0.0, "_a": -.06 + w * .5, "vu": Vector3(1.15 + w, -.30, .55), "vl": Vector3(-.18, 0, 0), "vf": Vector3(-.45, 0, 0), "hu": Vector3(-.95 - w, .20, .45), "hl": Vector3(.10, 0, 0), "hf": Vector3(-.75, 0, 0), "neck": Vector3(.18, 0, 0), "head": Vector3(-.06, extra.get("neig", 0.0) * -.3, 0)})
		"klettern":
			ph += v * dt * 3.3; var s := sin(ph); var c := cos(ph); P = {"_b": 0.0, "hips": Vector3(1.30, 0, .07 * s), "_y": -.22 + .02 * absf(c), "_z": .30, "spine": Vector3(-.05, 0, -.10 * s), "chest": Vector3(-.06, 0, .10 * s), "neck": Vector3(-.10, 0, 0), "head": Vector3(-.12, .10 * s, 0)}
			for q2: Array in [["R", 1.0], ["L", -1.0]]:
				var n: float = s * q2[1]; var k: float = maxf(c * q2[1], 0) * minf(v, 1); P["vu" + q2[0]] = Vector3(.45 + .55 * n, 0, .20 * q2[1]); P["vl" + q2[0]] = Vector3(-.45 - .5 * k, 0, 0); P["vf" + q2[0]] = Vector3(.85, 0, 0); P["hu" + q2[0]] = Vector3(.55 - .45 * n, 0, .22 * q2[1]); P["hl" + q2[0]] = Vector3(-.85 + .25 * n, 0, 0); P["hf" + q2[0]] = Vector3(.55, 0, 0)
		"schwimmen":
			ph += dt * (4.2 + v * 1.1); P = {"_b": 0.0, "_a": .20, "_y": -.02 + .02 * sin(ph), "neck": Vector3(.22, 0, 0), "head": Vector3(-.12, .06 * sin(ph * .5), 0), "spine": Vector3(-.05, .05 * sin(ph), 0)}
			for q2: Array in [["vuR", "vlR", 0.0], ["vuL", "vlL", PI], ["huR", "hlR", PI], ["huL", "hlL", 0.0]]: var w: float = ph + q2[2]; var vo: bool = q2[0].begins_with("v"); P[q2[0]] = Vector3((.75 if vo else -.10) + .60 * sin(w), 0, 0); P[q2[1]] = Vector3(-.75 - .55 * cos(w), 0, 0)
			wedel = .4 * sin(ph * .5)
		"sitzen": P = B({"_a": .72, "hu": Vector3(1.25, 0, .15), "hl": Vector3(-1.55, 0, 0), "hf": Vector3(1.0, 0, 0), "vu": Vector3(-.60, 0, 0), "vl": Vector3(-.05, 0, 0), "neck": Vector3(-.35, .2 * _blick(t * .3), 0), "head": Vector3(-.25, .2 * _blick(t * .3), 0)})
	for i in schweif.size(): var n := schweif[i]; if not P.has(n): P[n] = Vector3(.05 * sin(t * 1.3 + i), wedel + .06 * sin(t * 1.1 + i * 2.0), 0)
	return bild(P)
## calm glances: hold, then change swiftly
static func _blick(x: float) -> float: var i := floorf(x); var a := sin(i * 12.9898) ; var b := sin((i + 1.0) * 12.9898); return lerpf(a, b, smoothstep(.72, 1.0, x - i))
func _gang(dt: float, v: float, hy: float) -> Dictionary:
	var gal := smoothstep(hy * 4.0, hy * 6.0, v); var re := clampf((v - 5.8) / 3.0, 0, 1); ph = fposmod(ph + v * dt / (hy * lerpf(lerpf(2.1, 4.1, gal), 5.8, re)) * TAU, TAU * 100); var m := clampf(v / (hy * 1.7), 0, 1); var s := sin(ph); var c0 := cos(ph)
	var P := {"_y": .085 * gal * flex * s * s * (1.0 + .5 * re) + .012 * (1.0 - gal) * absf(c0) * m, "_l": -lehn}
	for q2: Array in [["R", 0.0, .38, true], ["L", PI, 0.0, true], ["R", PI, PI + .42, false], ["L", 0.0, PI, false]]:
		var w: float = ph + lerpf(q2[1], q2[2], gal); var n := sin(w); var c := maxf(cos(w), 0); var vo: bool = q2[3]; var st := maxf(-cos(w), 0); var A := lerpf(.44, lerpf(.62, .95, flex), gal) * m * (1.0 + .10 * re); var S1: String = q2[0]
		if vo: P["vu" + S1] = Vector3(A * n + .06 * m, 0, 0); P["vl" + S1] = Vector3((-1.15 * c * lerpf(.75, 1.15, gal) + .10 * st) * m, 0, 0); P["vf" + S1] = Vector3((-.70 * c + .45 * maxf(-n, 0) * st) * m, 0, 0)
		else: P["hu" + S1] = Vector3(A * n + .04 * m, 0, 0); P["hl" + S1] = Vector3((-.95 * c * lerpf(.7, 1.1, gal) + .30 * maxf(-n, 0) * st) * m, 0, 0); P["hf" + S1] = Vector3((.80 * c - .40 * maxf(-n, 0) * st) * m, 0, 0)
	var g := gal * flex * m; var tr := (1.0 - gal) * m
	P.hips = Vector3(-.20 * s * g, .05 * s * tr, .04 * c0 * tr); P.spine = Vector3(.36 * s * g, -.07 * s * tr, 0); P.chest = Vector3(-.10 * s * g, .04 * s * tr, -.03 * c0 * tr); P.neck = Vector3(-.10 * gal - .30 * re * flex - .10 * s * g + .03 * sin(ph * 2) * tr, 0, 0); P.head = Vector3(.08 * gal + .24 * re * flex + .06 * s * g, 0, 0); P.jaw = Vector3(-.22 * re - .10 * re * absf(s), 0, 0)
	for i in schweif.size(): P[schweif[i]] = Vector3(-.10 * gal - .20 * re + .10 * c0 * g, .10 * s * tr, 0)
	return P
func bogen(_zug: float, _neig := 0.0) -> Dictionary: return ziel("kampf", 0, 0)
func lage(n: String, x: float) -> Dictionary:
	match n:
		"rolle": return folge(SATZ, x)
		"zuck": return folge(ZUCK, x)
		"tot": return bild(B({"_b": 0.0, "hips": Vector3(0, 0, 1.38), "_y": -(f.J.hips.y / f.info.gross) + .19, "vu": Vector3(.35, 0, -.05), "vuL": Vector3(.60, 0, .10), "vl": Vector3(-.30, 0, 0), "vf": Vector3(-.4, 0, 0), "hu": Vector3(-.10, 0, -.05), "huL": Vector3(.25, 0, .10), "hl": Vector3(-.25, 0, 0), "neck": Vector3(-.15, 0, .12), "head": Vector3(-.10, 0, .10), "jaw": Vector3(-.12, 0, 0)}))
	return ziel("kampf", 0, 0)
func rufbild() -> Array: return RUF[stil]
func tempo_rolle() -> float: return 0.0

# ------------------------------------------------ Poses
static var DUCK := B({"_a": -.08, "vu": V(-.42, 0, .10), "vl": V(.80, 0, 0), "vf": V(-.34, 0, 0), "hu": V(.62, 0, .06), "hl": V(-1.15, 0, 0), "hf": V(.58, 0, 0), "neck": V(-.12, 0, 0), "head": V(.22, 0, 0)})
static var SATZ := [[0.0, DUCK], [.07, B({"_a": .16, "vu": V(1.10, 0, 0), "vl": V(-.45, 0, 0), "vf": V(-.2, 0, 0), "hu": V(-.85, 0, 0), "hl": V(.35, 0, 0), "hf": V(-.55, 0, 0), "neck": V(-.20, 0, 0), "head": V(.12, 0, 0), "spine": V(.20, 0, 0)}), "ab"], [.20, B({"_y": .10, "_a": .0, "vu": V(1.35, 0, 0), "vl": V(-.10, 0, 0), "vf": V(-.25, 0, 0), "hu": V(-1.05, 0, 0), "hl": V(.30, 0, 0), "hf": V(-.7, 0, 0), "neck": V(-.28, 0, 0), "head": V(.20, 0, 0), "spine": V(.24, 0, 0)})], [.33, B({"_a": -.16, "vu": V(.45, 0, 0), "vl": V(-.10, 0, 0), "hu": V(.75, 0, 0), "hl": V(-.95, 0, 0), "hf": V(.5, 0, 0), "spine": V(-.30, 0, 0), "neck": V(.05, 0, 0)}), "ab"]]
static var ZUCK := [[0.0, B({"_a": .05})], [.08, B({"_a": .14, "_z": -.10, "vu": V(.45, 0, .15), "vl": V(-.25, 0, 0), "hu": V(.45, 0, 0), "hl": V(-.75, 0, 0), "hf": V(.4, 0, 0), "neck": V(.42, .35, .15), "head": V(.20, .25, .2), "jaw": V(-.55, 0, 0), "chest": V(.10, .15, 0)}), "ab"], [.38, B({"_a": -.03, "vu": V(-.2, 0, .1), "vl": V(.4, 0, 0), "hu": V(.3, 0, 0), "hl": V(-.5, 0, 0), "hf": V(.25, 0, 0), "neck": V(-.1, 0, 0)})]]
# right paw swipe, the left one is mirrored; k = how strongly it rears up
static func hieb(k: float) -> Array: return [
	[0.0, B({"_a": .10 * k, "chest": V(0, -.12, 0), "neck": V(-.05, .15, 0), "vuR": V(.80, -.35, .15), "vlR": V(-1.05, 0, 0), "vfR": V(-.35, 0, 0), "vuL": V(-.10, 0, 0), "vlL": V(.2, 0, 0), "hu": V(.38, 0, .05), "hl": V(-.70, 0, 0), "hf": V(.36, 0, 0), "jaw": V(-.2, 0, 0)})],
	[.09, B({"_a": .38 * k, "chest": V(.06, -.42, 0), "neck": V(-.16, .42, .10), "head": V(.05, .10, 0), "vuR": V(2.05, -.95, .30), "vlR": V(-.95, 0, 0), "vfR": V(.55, 0, 0), "vuL": V(.45, 0, -.05), "vlL": V(-.80, 0, 0), "vfL": V(-.4, 0, 0), "hu": V(.30, 0, .08), "hl": V(-.60, 0, 0), "hf": V(.32, 0, 0), "jaw": V(-.45, 0, 0)}), "ab"],
	[.19, B({"_a": .20 * k, "_z": .14, "chest": V(-.10, .48, 0), "neck": V(-.10, -.40, -.08), "head": V(.10, -.10, 0), "vuR": V(1.18, .85, 0), "vlR": V(-.06, 0, 0), "vfR": V(-.35, 0, 0), "vuL": V(-.25, 0, .10), "vlL": V(.25, 0, 0), "huR": V(-.45, 0, .05), "hlR": V(.05, 0, 0), "hfR": V(-.05, 0, 0), "huL": V(.35, 0, -.05), "hlL": V(-.55, 0, 0), "hfL": V(.3, 0, 0), "jaw": V(-.60, 0, 0)}), "zu"],
	[.30, B({"_a": .08 * k, "_z": .15, "chest": V(-.10, .55, 0), "neck": V(-.10, -.45, -.08), "head": V(.12, -.10, 0), "vuR": V(.55, .85, -.10), "vlR": V(-.40, 0, 0), "vfR": V(-.45, 0, 0), "vuL": V(-.30, 0, .10), "vlL": V(.35, 0, 0), "huR": V(-.35, 0, .05), "hlR": V(-.05, 0, 0), "huL": V(.38, 0, -.05), "hlL": V(-.62, 0, 0), "hfL": V(.32, 0, 0), "jaw": V(-.3, 0, 0)}), "ab"]]
static func biss() -> Array: return [
	[0.0, B({"_a": -.04, "_z": -.04, "vu": V(-.25, 0, .10), "vl": V(.50, 0, 0), "vf": V(-.2, 0, 0), "hu": V(.45, 0, 0), "hl": V(-.85, 0, 0), "hf": V(.45, 0, 0), "neck": V(.15, 0, 0), "jaw": V(-.3, 0, 0)})],
	[.11, B({"_a": .04, "_z": -.14, "vu": V(.05, 0, .10), "vl": V(.25, 0, 0), "hu": V(.70, 0, 0), "hl": V(-1.20, 0, 0), "hf": V(.60, 0, 0), "neck": V(.55, 0, .20), "head": V(-.10, 0, .18), "jaw": V(-.85, 0, 0), "spine": V(-.15, 0, 0)}), "ab"],
	[.19, B({"_a": .02, "_z": .26, "vuR": V(.70, 0, .05), "vlR": V(-.25, 0, 0), "vuL": V(-.30, 0, -.05), "vlL": V(.1, 0, 0), "hu": V(-.60, 0, 0), "hl": V(.10, 0, 0), "hf": V(-.2, 0, 0), "neck": V(-.30, 0, .10), "head": V(.22, 0, .10), "jaw": V(-1.05, 0, 0), "spine": V(.14, 0, 0)}), "zu"],
	[.22, B({"_a": .0, "_z": .30, "vuR": V(.60, 0, .05), "vlR": V(-.15, 0, 0), "vuL": V(-.35, 0, -.05), "vlL": V(.1, 0, 0), "hu": V(-.60, 0, 0), "hl": V(.10, 0, 0), "hf": V(-.2, 0, 0), "neck": V(-.42, 0, 0), "head": V(.20, 0, 0), "jaw": V(.02, 0, 0), "spine": V(.10, 0, 0)}), "zu"],
	[.30, B({"_z": .28, "vuR": V(.55, 0, .05), "vlR": V(-.15, 0, 0), "vuL": V(-.30, 0, -.05), "hu": V(-.40, 0, 0), "hl": V(-.05, 0, 0), "neck": V(-.30, .42, .25), "head": V(.15, .25, .3), "chest": V(0, .10, 0)})],
	[.38, B({"_z": .22, "vuR": V(.40, 0, .05), "vuL": V(-.20, 0, -.05), "hu": V(-.20, 0, 0), "hl": V(-.2, 0, 0), "neck": V(-.28, -.42, -.25), "head": V(.15, -.25, -.3), "chest": V(0, -.10, 0)})]]
static func sprung(l: float) -> Array: return [      # crouch, leap with both paws first, landing; l = length until the hit
	[0.0, DUCK], [l * .30, B({"_a": -.12, "_z": -.10, "vu": V(-.35, 0, .12), "vl": V(.95, 0, 0), "vf": V(-.4, 0, 0), "hu": V(.80, 0, .06), "hl": V(-1.45, 0, 0), "hf": V(.75, 0, 0), "neck": V(-.10, 0, 0), "head": V(.25, 0, 0), "jaw": V(-.2, 0, 0)}), "ab"],
	[l * .62, B({"_a": .62, "vu": V(1.95, -.35, .25), "vl": V(-.85, 0, 0), "vf": V(.50, 0, 0), "hu": V(-.75, 0, 0), "hl": V(.30, 0, 0), "hf": V(-.55, 0, 0), "neck": V(-.25, 0, 0), "head": V(-.05, 0, 0), "jaw": V(-.75, 0, 0), "spine": V(.18, 0, 0)}), "ab"],
	[l * 1.03, B({"_a": -.10, "_z": .18, "vu": V(1.10, .18, 0), "vl": V(-.05, 0, 0), "vf": V(-.35, 0, 0), "hu": V(-.35, 0, 0), "hl": V(-.30, 0, 0), "hf": V(.1, 0, 0), "neck": V(-.05, 0, 0), "head": V(.10, 0, 0), "jaw": V(-.85, 0, 0), "spine": V(-.12, 0, 0)}), "zu"],
	[l * 1.5, B({"_a": -.14, "_z": .16, "vu": V(.20, .10, .10), "vl": V(.35, 0, 0), "vf": V(-.3, 0, 0), "hu": V(.55, 0, 0), "hl": V(-.95, 0, 0), "hf": V(.5, 0, 0), "neck": V(-.10, 0, 0), "head": V(.20, 0, 0), "jaw": V(-.3, 0, 0)}), "ab"]]
static var STAND := B({"_a": 1.12, "_z": .10, "hu": V(.12, 0, .10), "hl": V(-.22, 0, 0), "hf": V(.10, 0, 0), "vu": V(1.75, -.55, .55), "vl": V(-.65, 0, 0), "vf": V(.45, 0, 0), "neck": V(-.35, 0, 0), "head": V(-.35, 0, 0), "jaw": V(-.95, 0, 0), "spine": V(.05, 0, 0)})
# duration, hit times, reach, arc, factor, forward push; p = R/L paw, B both, M mouth, S tails
static var SCHLAG_T := {
	"pfote": [
		{d = .42, t = [.16], r = 2.8, w = 130, x = .90, v = 1.7, p = "R", f = hieb(1.0)}, {d = .40, t = [.16], r = 2.8, w = 130, x = .95, v = 1.4, p = "L", f = SF(hieb(1.0))}, {d = .50, t = [.21], r = 2.7, w = 80, x = 1.30, v = 2.0, p = "M", f = biss()},
		{d = .58, t = [.20, .36], r = 3.0, w = 360, x = .70, v = .9, p = "S", f = [[0, B({"_w": -.35, "hu": V(.45, 0, .1), "hl": V(-.8, 0, 0), "hf": V(.4, 0, 0), "vu": V(-.3, 0, .15), "vl": V(.6, 0, 0), "vf": V(-.25, 0, 0), "neck": V(-.1, .4, 0)})], [.08, B({"_w": -.55, "hu": V(.6, 0, .1), "hl": V(-1.1, 0, 0), "hf": V(.55, 0, 0), "vu": V(-.35, 0, .15), "vl": V(.75, 0, 0), "vf": V(-.3, 0, 0), "neck": V(-.1, .5, 0)}), "ab"], [.42, B({"_w": 6.28, "_y": .06, "hu": V(-.2, 0, .35), "hl": V(-.3, 0, 0), "vu": V(.35, 0, .30), "vl": V(-.3, 0, 0), "neck": V(.1, .35, 0), "spine": V(0, .25, 0)})], [.54, B({"_w": 6.38, "hu": V(.45, 0, .1), "hl": V(-.8, 0, 0), "hf": V(.4, 0, 0), "vu": V(-.3, 0, .15), "vl": V(.6, 0, 0), "vf": V(-.25, 0, 0), "neck": V(-.15, 0, 0)}), "ab"]]},
		{d = .74, t = [.33], r = 3.1, w = 130, x = 1.70, v = 3.0, hoch = 1, p = "B", f = sprung(.33)}],
	"pranke": [
		{d = .82, t = [.35], r = 3.3, w = 170, x = 1.60, v = 1.6, p = "R", f = _pranke()}, {d = .80, t = [.35], r = 3.3, w = 170, x = 1.70, v = 1.4, p = "L", f = SF(_pranke())},
		{d = 1.10, t = [.54], r = 3.8, w = 140, x = 2.60, v = 1.8, beben = 1, p = "B", f = [[0, B({"_a": .45, "vu": V(.9, 0, .1), "vl": V(-.9, 0, 0), "hu": V(.35, 0, .08), "hl": V(-.6, 0, 0), "hf": V(.3, 0, 0), "jaw": V(-.3, 0, 0)})], [.38, STAND.merged(B({"vu": V(2.35, -.35, .35), "vl": V(-.70, 0, 0), "vf": V(.6, 0, 0)}), true), "ab"], [.56, B({"_a": -.08, "_z": .22, "vu": V(.42, 0, .18), "vl": V(.05, 0, 0), "vf": V(-.1, 0, 0), "hu": V(-.10, 0, .05), "hl": V(-.35, 0, 0), "hf": V(.2, 0, 0), "spine": V(-.14, 0, 0), "chest": V(-.10, 0, 0), "neck": V(-.20, 0, 0), "head": V(.25, 0, 0), "jaw": V(-.65, 0, 0)}), "zu"], [.86, B({"_a": -.06, "_z": .20, "vu": V(.20, 0, .18), "vl": V(.30, 0, 0), "vf": V(-.2, 0, 0), "hu": V(.15, 0, .05), "hl": V(-.5, 0, 0), "hf": V(.3, 0, 0), "neck": V(-.22, 0, 0), "head": V(.25, 0, 0), "jaw": V(-.3, 0, 0)})]]}],
	"sprung": [
		{d = .50, t = [.13, .29], r = 2.8, w = 130, x = .72, v = 1.8, p = "R", f = _doppel()}, {d = .48, t = [.21], r = 2.7, w = 80, x = 1.35, v = 2.6, p = "M", f = biss()},
		{d = .60, t = [.27], r = 3.0, w = 150, x = 1.30, v = 1.5, p = "B", f = [[0, B({"_a": .15, "vu": V(.7, -.2, .1), "vl": V(-.8, 0, 0), "hu": V(.4, 0, .08), "hl": V(-.7, 0, 0), "hf": V(.35, 0, 0)})], [.16, B({"_a": .72, "vu": V(1.75, -1.15, .45), "vl": V(-.45, 0, 0), "vf": V(.55, 0, 0), "hu": V(.35, 0, .10), "hl": V(-.55, 0, 0), "hf": V(.25, 0, 0), "neck": V(-.35, 0, 0), "head": V(-.15, 0, 0), "jaw": V(-.85, 0, 0)}), "ab"], [.29, B({"_a": .42, "_z": .18, "vu": V(1.25, .75, 0), "vl": V(-.05, 0, 0), "vf": V(-.35, 0, 0), "hu": V(-.15, 0, .08), "hl": V(-.15, 0, 0), "hf": V(.05, 0, 0), "neck": V(-.30, 0, 0), "head": V(-.05, 0, 0), "jaw": V(-.65, 0, 0), "chest": V(-.12, 0, 0)}), "zu"], [.42, B({"_a": .15, "_z": .16, "vu": V(.55, .60, 0), "vl": V(-.30, 0, 0), "vf": V(-.3, 0, 0), "hu": V(.15, 0, .08), "hl": V(-.4, 0, 0), "hf": V(.2, 0, 0), "neck": V(-.15, 0, 0), "jaw": V(-.3, 0, 0)}), "ab"]]},
		{d = .84, t = [.40], r = 3.3, w = 130, x = 2.00, v = 4.0, hoch = 1, p = "B", f = sprung(.40)}]}
static func _pranke() -> Array:      # the bear half rears up and swings across
	var F := hieb(2.2); var Z := [0.0, .23, .39, .60]; for i in 4: F[i][0] = Z[i]
	return F
static func _doppel() -> Array:      # right claw, the left one right after it
	var a := hieb(1.1); var b := SF(hieb(1.1)); return [[0.0, a[1][1]], [.15, a[2][1], "zu"], [.20, b[1][1].merged({"_z": .12}, true), "ab"], [.31, b[2][1], "zu"], [.42, b[3][1], "ab"]]
static var RUF := {
	"pfote": [[0, DUCK], [.22, DUCK, "ab"], [.45, B({"_a": .16, "vu": V(-.16, 0, .05), "vl": V(.02, 0, 0), "hu": V(.12, 0, 0), "hl": V(-.2, 0, 0), "hf": V(.1, 0, 0), "neck": V(.62, 0, 0), "head": V(.42, 0, 0), "jaw": V(-.55, 0, 0), "chest": V(.08, 0, 0), "schwA0": V(.45, 0, 0), "schwB0": V(.35, .5, 0), "schwC0": V(.35, -.5, 0)}), "zu"], [1.1, B({"_a": .18, "vu": V(-.18, 0, .05), "vl": V(.02, 0, 0), "hu": V(.12, 0, 0), "hl": V(-.2, 0, 0), "hf": V(.1, 0, 0), "neck": V(.70, 0, 0), "head": V(.46, 0, 0), "jaw": V(-.65, 0, 0), "chest": V(.08, 0, 0), "schwA0": V(.5, 0, 0), "schwB0": V(.4, .6, 0), "schwC0": V(.4, -.6, 0)})]],
	"pranke": [[0, DUCK], [.18, DUCK, "ab"], [.48, STAND, "zu"], [1.1, STAND.merged(B({"_a": 1.18, "vu": V(1.95, -.75, .65), "neck": V(-.25, 0, 0)}), true)]],
	"sprung": [[0, DUCK], [.20, DUCK, "ab"], [.42, B({"_a": .10, "_z": .10, "vuR": V(1.25, -.10, .10), "vlR": V(-1.0, 0, 0), "vfR": V(.4, 0, 0), "vuL": V(-.18, 0, -.05), "vlL": V(.1, 0, 0), "hu": V(.35, 0, .05), "hl": V(-.62, 0, 0), "hf": V(.32, 0, 0), "neck": V(-.02, .10, .08), "head": V(.10, .05, .08), "jaw": V(-1.0, 0, 0)}), "zu"], [1.1, B({"_a": .12, "_z": .10, "vuR": V(1.35, -.10, .10), "vlR": V(-1.05, 0, 0), "vfR": V(.5, 0, 0), "vuL": V(-.20, 0, -.05), "vlL": V(.1, 0, 0), "hu": V(.35, 0, .05), "hl": V(-.62, 0, 0), "hf": V(.32, 0, 0), "neck": V(.04, .10, .08), "head": V(.12, .05, .08), "jaw": V(-1.05, 0, 0)})]]}
## Pose for pictures and the Star Call
static var POSE := {
	"pfote": B({"_a": .05, "vuR": V(.95, 0, .05), "vlR": V(-1.35, 0, 0), "vfR": V(-.6, 0, 0), "vuL": V(-.06, 0, 0), "huR": V(-.18, 0, 0), "hlR": V(.05, 0, 0), "huL": V(.22, 0, 0), "hlL": V(-.3, 0, 0), "hfL": V(.15, 0, 0), "neck": V(.12, .38, 0), "head": V(-.05, .28, .06), "jaw": V(-.08, 0, 0)}),
	"pranke": STAND.merged(B({"_a": .98, "vuR": V(1.75, -.55, .5), "vuL": V(1.05, .35, -.35), "vl": V(-.75, 0, 0), "neck": V(-.30, .22, 0), "head": V(-.42, .22, 0), "jaw": V(-.60, 0, 0)}), true),
	"sprung": B({"_a": .04, "vuR": V(1.15, -.10, .05), "vlR": V(-1.05, 0, 0), "vfR": V(.35, 0, 0), "vuL": V(-.10, 0, 0), "hu": V(.25, 0, .04), "hl": V(-.42, 0, 0), "hf": V(.2, 0, 0), "neck": V(-.05, .35, 0), "head": V(.10, .30, .06), "jaw": V(-.45, 0, 0)})}
