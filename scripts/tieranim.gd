class_name TierAnim
## Movement of all creatures: gaits as formulas, attacks as short key rows [time 0-1, x, y, z]
var f: Figur; var art := "mensch"; var t := randf() * 9.0; var ph := 0.0; var q := {}; var an: Anim; var klasse := "gross"; var hub := 0.0; var gang := 0.0; var flug := 0.0; var kampf := false
const A := {
	"mensch": {
		"hieb": {"uarmR": [[0, 0, 0, 0], [.40, 2.7, 0, .3], [.50, .45, 0, 0], [.75, .5, 0, 0], [1, 0, 0, 0]], "larmR": [[0, .3, 0, 0], [.40, .8, 0, 0], [.50, .1, 0, 0], [1, .3, 0, 0]], "chest": [[0, 0, 0, 0], [.40, .25, -.45, 0], [.50, -.5, .4, 0], [.75, -.45, .3, 0], [1, 0, 0, 0]], "uarmL": [[0, 0, 0, 0], [.4, .5, 0, -.4], [.5, -.6, 0, -.3], [1, 0, 0, 0]], "ulegR": [[0, 0, 0, 0], [.4, -.2, 0, 0], [.5, .6, 0, 0], [1, 0, 0, 0]]},
		"doppel": {"uarmR": [[0, 0, 0, 0], [.42, 2.9, 0, .15], [.52, .55, 0, -.1], [.78, .5, 0, -.1], [1, 0, 0, 0]], "uarmL": [[0, 0, 0, 0], [.42, 2.9, 0, -.15], [.52, .55, 0, .1], [.78, .5, 0, .1], [1, 0, 0, 0]], "larmR": [[0, .2, 0, 0], [.42, .7, 0, 0], [.52, .05, 0, 0], [1, .2, 0, 0]], "larmL": [[0, .2, 0, 0], [.42, .7, 0, 0], [.52, .05, 0, 0], [1, .2, 0, 0]], "spine": [[0, 0, 0, 0], [.42, .22, 0, 0], [.52, -.40, 0, 0], [.78, -.38, 0, 0], [1, 0, 0, 0]], "chest": [[0, 0, 0, 0], [.42, .25, 0, 0], [.52, -.42, 0, 0], [.78, -.4, 0, 0], [1, 0, 0, 0]], "ulegR": [[0, 0, 0, 0], [.42, .1, 0, 0], [.52, .5, 0, 0], [1, 0, 0, 0]], "llegR": [[0, 0, 0, 0], [.52, -.7, 0, 0], [1, 0, 0, 0]], "llegL": [[0, 0, 0, 0], [.52, -.6, 0, 0], [1, 0, 0, 0]], "_y": [[0, 0, 0, 0], [.42, .04, 0, 0], [.52, -.10, 0, 0], [.78, -.10, 0, 0], [1, 0, 0, 0]]},
		"faust": {"uarmR": [[0, 0, 0, 0], [.42, -.7, 0, .5], [.52, 1.55, 0, -.1], [.70, 1.5, 0, 0], [1, 0, 0, 0]], "larmR": [[0, .2, 0, 0], [.42, 1.5, 0, 0], [.52, 0, 0, 0], [1, .2, 0, 0]], "chest": [[0, 0, 0, 0], [.42, 0, -.7, 0], [.52, -.2, .6, 0], [.7, -.2, .55, 0], [1, 0, 0, 0]], "ulegL": [[0, 0, 0, 0], [.42, -.1, 0, 0], [.52, .7, 0, 0], [1, 0, 0, 0]]},
		"tritt": {"ulegR": [[0, 0, 0, 0], [.42, 1.35, 0, .1], [.52, .1, 0, 0], [1, 0, 0, 0]], "llegR": [[0, 0, 0, 0], [.42, -1.2, 0, 0], [.52, -.1, 0, 0], [1, 0, 0, 0]], "chest": [[0, 0, 0, 0], [.42, .22, 0, -.12], [.52, -.3, 0, 0], [1, 0, 0, 0]], "uarmR": [[0, 0, 0, 0], [.42, .3, 0, .9], [.52, 0, 0, .5], [1, 0, 0, 0]], "uarmL": [[0, 0, 0, 0], [.42, .3, 0, -.9], [.52, 0, 0, -.5], [1, 0, 0, 0]]},
		"kreisel": {"_r": [[0, 0, 0, 0], [.28, 0, -.6, 0], [.80, 0, 18.85, 0], [1, 0, 18.85, 0]], "uarmR": [[0, 0, 0, 0], [.28, .2, 0, 1.1], [.8, .2, 0, 1.4], [1, 0, 0, 0]], "uarmL": [[0, 0, 0, 0], [.28, .2, 0, -1.1], [.8, .2, 0, -1.4], [1, 0, 0, 0]]},
		"wurf": {"uarmR": [[0, 0, 0, 0], [.42, -1.0, 0, .9], [.52, 2.2, 0, 0], [.65, 1.0, 0, 0], [1, 0, 0, 0]], "larmR": [[0, .3, 0, 0], [.42, 1.6, 0, 0], [.52, .1, 0, 0], [1, .3, 0, 0]], "chest": [[0, 0, 0, 0], [.42, .15, -.7, 0], [.52, -.3, .5, 0], [1, 0, 0, 0]]},
		"ruf": {"uarmR": [[0, 0, 0, 0], [.35, 2.3, 0, .5], [.8, 2.4, 0, .6], [1, 0, 0, 0]], "uarmL": [[0, 0, 0, 0], [.35, 2.3, 0, -.5], [.8, 2.4, 0, -.6], [1, 0, 0, 0]], "chest": [[0, 0, 0, 0], [.35, .25, 0, 0], [.8, .3, 0, 0], [1, 0, 0, 0]], "head": [[0, 0, 0, 0], [.35, .3, 0, 0], [.8, .35, 0, 0], [1, 0, 0, 0]]}},
	"vier": {
		"biss": {"neck": [[0, 0, 0, 0], [.42, .55, 0, 0], [.52, -.35, 0, 0], [.7, -.3, 0, 0], [1, 0, 0, 0]], "head": [[0, 0, 0, 0], [.42, .1, 0, 0], [.52, .25, 0, 0], [1, 0, 0, 0]], "jaw": [[0, 0, 0, 0], [.36, -.8, 0, 0], [.50, -.8, 0, 0], [.54, 0, 0, 0], [1, 0, 0, 0]], "vuR": [[0, 0, 0, 0], [.42, -.3, 0, 0], [.52, .5, 0, 0], [1, 0, 0, 0]], "_r": [[0, 0, 0, 0], [.42, .06, 0, 0], [.52, -.08, 0, 0], [1, 0, 0, 0]]},
		"sprung": {"_r": [[0, 0, 0, 0], [.34, -.10, 0, 0], [.42, .35, 0, 0], [.55, -.22, 0, 0], [.8, 0, 0, 0], [1, 0, 0, 0]], "vuR": [[0, 0, 0, 0], [.34, .3, 0, 0], [.42, 1.0, 0, 0], [.55, .5, 0, 0], [1, 0, 0, 0]], "vuL": [[0, 0, 0, 0], [.34, .3, 0, 0], [.42, 1.0, 0, 0], [.55, .5, 0, 0], [1, 0, 0, 0]], "vlR": [[0, 0, 0, 0], [.34, -.7, 0, 0], [.42, -.6, 0, 0], [.55, 0, 0, 0], [1, 0, 0, 0]], "vlL": [[0, 0, 0, 0], [.34, -.7, 0, 0], [.42, -.6, 0, 0], [.55, 0, 0, 0], [1, 0, 0, 0]], "huR": [[0, 0, 0, 0], [.34, .5, 0, 0], [.42, -.9, 0, 0], [.55, .2, 0, 0], [1, 0, 0, 0]], "huL": [[0, 0, 0, 0], [.34, .5, 0, 0], [.42, -.9, 0, 0], [.55, .2, 0, 0], [1, 0, 0, 0]], "jaw": [[0, 0, 0, 0], [.42, -.7, 0, 0], [.55, -.6, 0, 0], [.6, 0, 0, 0], [1, 0, 0, 0]], "_y": [[0, 0, 0, 0], [.34, -.14, 0, 0], [.42, 0, 0, 0], [1, 0, 0, 0]]},
		"stampf": {"_r": [[0, 0, 0, 0], [.42, .62, 0, 0], [.52, -.10, 0, 0], [.7, -.04, 0, 0], [1, 0, 0, 0]], "vuR": [[0, 0, 0, 0], [.42, .5, 0, 0], [.52, -.1, 0, 0], [1, 0, 0, 0]], "vuL": [[0, 0, 0, 0], [.42, .3, 0, 0], [.52, -.1, 0, 0], [1, 0, 0, 0]], "vlR": [[0, 0, 0, 0], [.42, -1.2, 0, 0], [.52, 0, 0, 0], [1, 0, 0, 0]], "vlL": [[0, 0, 0, 0], [.42, -1.0, 0, 0], [.52, 0, 0, 0], [1, 0, 0, 0]], "huR": [[0, 0, 0, 0], [.42, -.5, 0, 0], [.52, .1, 0, 0], [1, 0, 0, 0]], "huL": [[0, 0, 0, 0], [.42, -.5, 0, 0], [.52, .1, 0, 0], [1, 0, 0, 0]]},
		"atem": {"neck": [[0, 0, 0, 0], [.28, .5, 0, 0], [.36, -.15, -.35, 0], [.80, -.15, .35, 0], [1, 0, 0, 0]], "jaw": [[0, 0, 0, 0], [.28, -.2, 0, 0], [.36, -.75, 0, 0], [.8, -.75, 0, 0], [.9, 0, 0, 0], [1, 0, 0, 0]], "head": [[0, 0, 0, 0], [.28, .2, 0, 0], [.36, -.1, 0, 0], [1, 0, 0, 0]]},
		"schwanz": {"_r": [[0, 0, 0, 0], [.36, 0, -.7, 0], [.66, 0, 6.28, 0], [1, 0, 6.28, 0]], "_y": [[0, 0, 0, 0], [.36, -.08, 0, 0], [.6, .02, 0, 0], [1, 0, 0, 0]]},
		"ruf": {"neck": [[0, 0, 0, 0], [.3, .7, 0, 0], [.75, .75, 0, 0], [1, 0, 0, 0]], "head": [[0, 0, 0, 0], [.3, .45, 0, 0], [.75, .5, 0, 0], [1, 0, 0, 0]], "jaw": [[0, 0, 0, 0], [.3, -.6, 0, 0], [.75, -.7, 0, 0], [.85, 0, 0, 0], [1, 0, 0, 0]]}},
	"drache": {
		"biss": {"hals0": [[0, 0, 0, 0], [.42, .45, 0, 0], [.52, -.65, 0, 0], [.7, -.6, 0, 0], [1, 0, 0, 0]], "hals1": [[0, 0, 0, 0], [.42, .3, 0, 0], [.52, -.55, 0, 0], [.7, -.5, 0, 0], [1, 0, 0, 0]], "hals2": [[0, 0, 0, 0], [.42, -.2, 0, 0], [.52, .1, 0, 0], [1, 0, 0, 0]], "head": [[0, 0, 0, 0], [.42, -.3, 0, 0], [.52, .7, 0, 0], [1, 0, 0, 0]], "jaw": [[0, 0, 0, 0], [.4, -.8, 0, 0], [.5, -.8, 0, 0], [.55, 0, 0, 0], [1, 0, 0, 0]]},
		"klaue": {"vuR": [[0, 0, 0, 0], [.42, 1.0, 0, .5], [.52, .4, 0, -.5], [1, 0, 0, 0]], "vlR": [[0, 0, 0, 0], [.42, -.9, 0, 0], [.52, .1, 0, 0], [1, 0, 0, 0]], "_r": [[0, 0, 0, 0], [.42, .16, -.35, 0], [.52, -.06, .35, 0], [1, 0, 0, 0]], "jaw": [[0, 0, 0, 0], [.42, -.4, 0, 0], [.7, 0, 0, 0], [1, 0, 0, 0]]},
		"atem": {"hals0": [[0, 0, 0, 0], [.30, .4, 0, 0], [.38, -.45, -.3, 0], [.80, -.45, .3, 0], [1, 0, 0, 0]], "hals1": [[0, 0, 0, 0], [.30, .35, 0, 0], [.38, -.35, -.35, 0], [.80, -.35, .35, 0], [1, 0, 0, 0]], "head": [[0, 0, 0, 0], [.30, -.3, 0, 0], [.38, .35, 0, 0], [.8, .35, 0, 0], [1, 0, 0, 0]], "jaw": [[0, 0, 0, 0], [.30, -.2, 0, 0], [.38, -.9, 0, 0], [.8, -.9, 0, 0], [.9, 0, 0, 0], [1, 0, 0, 0]]},
		"schwanz": {"_r": [[0, 0, 0, 0], [.36, 0, -.6, 0], [.66, 0, 6.28, 0], [1, 0, 6.28, 0]]},
		"stampf": {"_r": [[0, 0, 0, 0], [.42, .5, 0, 0], [.52, -.08, 0, 0], [1, 0, 0, 0]], "vuR": [[0, 0, 0, 0], [.42, .5, 0, 0], [.52, 0, 0, 0], [1, 0, 0, 0]], "vuL": [[0, 0, 0, 0], [.42, .3, 0, 0], [.52, 0, 0, 0], [1, 0, 0, 0]], "vlR": [[0, 0, 0, 0], [.42, -1.1, 0, 0], [.52, 0, 0, 0], [1, 0, 0, 0]], "vlL": [[0, 0, 0, 0], [.42, -1.0, 0, 0], [.52, 0, 0, 0], [1, 0, 0, 0]], "huR": [[0, 0, 0, 0], [.42, -.4, 0, 0], [.52, 0, 0, 0], [1, 0, 0, 0]], "huL": [[0, 0, 0, 0], [.42, -.4, 0, 0], [.52, 0, 0, 0], [1, 0, 0, 0]]},
		"ruf": {"hals0": [[0, 0, 0, 0], [.3, .35, 0, 0], [.8, .4, 0, 0], [1, 0, 0, 0]], "hals1": [[0, 0, 0, 0], [.3, .3, 0, 0], [.8, .3, 0, 0], [1, 0, 0, 0]], "head": [[0, 0, 0, 0], [.3, .4, 0, 0], [.8, .5, 0, 0], [1, 0, 0, 0]], "jaw": [[0, 0, 0, 0], [.3, -.9, 0, 0], [.8, -.95, 0, 0], [.9, 0, 0, 0], [1, 0, 0, 0]]}}}
func _init(fig: Figur) -> void:
	f = fig; art = {"magier": "magier", "dornwolf": "vier", "koloss": "vier", "nyxar": "drache", "glutritter": "ritter", "funkel": "funkel"}.get(f.kind, "tropf" if f.kind.begins_with("tropf") else "mensch")
	if art == "ritter": an = Anim.new(f); an.greif2 = true
static func kf(L: Array, u: float) -> Vector3:
	for i in L.size() - 1:
		if u < L[i + 1][0]: var a: Array = L[i]; var b: Array = L[i + 1]; return Vector3(a[1], a[2], a[3]).lerp(Vector3(b[1], b[2], b[3]), smoothstep(0.0, 1.0, (u - a[0]) / (b[0] - a[0])))
	var e: Array = L[-1]; return Vector3(e[1], e[2], e[3])
## v = speed, akt = name of the attack (or ""), u = progress 0-1, extra: stagger 0-1
func schritt(dt: float, v: float, akt := "", u := 0.0, taumel := 0.0) -> void:
	t += dt; gang = lerpf(gang, v, 1.0 - exp(-9 * dt)); var z := {}; var hy: float = f.J.hips.y; var pos := Vector3.ZERO; var rot := Vector3.ZERO; var sk := Vector3.ONE
	match art:
		"mensch": _mensch(z, dt, hy); pos.y = -absf(cos(ph)) * hy * .05 * clampf(gang, 0, 1)
		"vier": _vier(z, dt, hy)
		"drache": _drache(z, dt, hy); pos.y = flug + (sin(t * 2.6) * .5 if flug > .5 else 0.0)
		"magier": _magier(z); pos.y = .12 + sin(t * 1.7) * .07; rot.x = -clampf(gang * .06, 0, .3)
		"funkel": z.ohrR = Vector3(0, 0, sin(t * 3.1) * .18); z.ohrL = Vector3(0, 0, -sin(t * 3.1 + .4) * .18); z.uarmR = Vector3(sin(t * 5) * .3, 0, .3); z.uarmL = Vector3(sin(t * 5 + 1) * .3, 0, -.3); z.head = Vector3(sin(t * 1.3) * .1, sin(t * .7) * .3, sin(t * .9) * .12)
		"tropf":
			var hp := fposmod(t * 1.7, 1.0) if gang > .3 else 0.0; var hoch := sin(hp * PI) if gang > .3 else 0.0; var s := (.5 - hoch) * .22 * minf(gang, 1) + sin(t * 3.4) * .045
			if akt == "sprung": s = kf([[0, 0, 0, 0], [.34, .38, 0, 0], [.42, -.30, 0, 0], [.52, -.1, 0, 0], [.56, .42, 0, 0], [.8, -.08, 0, 0], [1, 0, 0, 0]], u).x
			elif akt != "": s = kf([[0, 0, 0, 0], [.42, .30, 0, 0], [.52, -.32, 0, 0], [.7, .1, 0, 0], [1, 0, 0, 0]], u).x
			sk = Vector3(1 + s, 1 - s * 1.2, 1 + s); pos.y = hoch * .45; z.head = Vector3(sin(t * 2.2) * .12, 0, sin(t * 1.7) * .12); z.spine = Vector3(0, 0, sin(t * 1.9) * .06)
		"ritter": _ritter(dt, akt, u, taumel); f.position = Vector3.ZERO; return
	if taumel > 0.0: z["chest" if f.id.has("chest") else "spine"] = Vector3(.35 * sin(t * 2.4) - .25 * taumel, .2 * sin(t * 1.8), .22 * sin(t * 2.1)) * taumel; z["head"] = Vector3(-.4, 0, .3 * sin(t * 2.0)) * taumel; pos.y -= hy * .10 * taumel
	if akt != "":
		var tb: Dictionary = A.get({"magier": "mensch"}.get(art, art), {}).get(akt, {})
		for k: String in tb:
			var w := kf(tb[k], u)
			if k == "_y": pos.y += w.x * hy * 1.6
			elif k == "_r": rot += w
			elif f.id.has(k): z[k] = (z.get(k, Vector3.ZERO) as Vector3) * .3 + w
	var g := 1.0 - exp(-(24.0 if akt != "" else 12.0) * dt)
	for b: String in f.id:
		if b.begins_with("schw"): continue
		var a: Quaternion = q.get(b, Quaternion.IDENTITY); a = a.slerp(Quaternion.from_euler(z.get(b, Vector3.ZERO)), g); q[b] = a; f.skel.set_bone_pose_rotation(f.id[b], a)
	f.position = f.position.lerp(pos, minf(g * 1.5, 1)); f.rotation = rot if akt != "" and A.get(art, {}).get(akt, {}).has("_r") else f.rotation.lerp(rot, g); f.scale = sk
	if art == "vier" and rot.x > 0: f.position.y += sin(rot.x) * f.J.hips.z * -.6
func _mensch(z: Dictionary, dt: float, hy: float) -> void:
	ph += gang * dt / (hy * 2.5) * TAU; var m := clampf(gang / 2.0, 0, 1); var s := sin(ph); var at := sin(t * 1.6) * .04; var kl := f.kind.begins_with("wur")
	for S: Array in [["R", 1.0], ["L", -1.0]]: var n: float = s * S[1]; var c: float = cos(ph) * S[1]; z["uleg" + S[0]] = Vector3(.62 * n * m, 0, 0); z["lleg" + S[0]] = Vector3(-(.12 + .75 * smoothstep(-.3, 1.0, c)) * m, 0, 0); z["foot" + S[0]] = Vector3(.2 * -n * m, 0, 0); z["uarm" + S[0]] = Vector3(-.55 * n * m + at + (.35 if kampf and kl else 0.0), 0, (.12 + at) * S[1]); z["larm" + S[0]] = Vector3(.35 + .3 * m + (.5 if kampf and kl else 0.0), 0, 0)
	z.hips = Vector3(-.10 * m, .12 * s * m, .06 * cos(ph) * m); z.spine = Vector3(at * .5 - .05 * m, 0, 0); z.chest = Vector3(at, -.22 * s * m, 0); z.head = Vector3(.10 * m, .15 * sin(t * .6), .08 * sin(t * .9) * (1.0 if kl else .3))
	if kl and not kampf and gang < .2: z.head.z = .25 * sin(t * 1.1); z.hips.z = .06 * sin(t * 2.2)
func _vier(z: Dictionary, dt: float, hy: float) -> void:
	var m := clampf(gang / (hy * 2.4), 0, 1); var gal := smoothstep(hy * 3.4, hy * 5.0, gang); ph += gang * dt / (hy * lerpf(1.7, 3.6, gal)) * TAU; var at := sin(t * 1.7) * .03
	for S: Array in [["vuR", "vlR", "vfR", 0.0, .3], ["vuL", "vlL", "vfL", PI, 0.0], ["huR", "hlR", "hfR", PI, PI + .3], ["huL", "hlL", "hfL", 0.0, PI]]:
		var w: float = ph + lerpf(S[3], S[4], gal); var n := sin(w); var c := cos(w); var A2 := lerpf(.42, .80, gal) * m; var vo: bool = S[0].begins_with("v"); z[S[0]] = Vector3(A2 * n, 0, 0); z[S[1]] = Vector3((-(.9 if vo else -.55)) * maxf(c, 0) * m * lerpf(.8, 1.1, gal), 0, 0); z[S[2]] = Vector3((.5 if vo else -.5) * maxf(c, 0) * m, 0, 0)
	z.hips = Vector3(.10 * sin(ph + .5) * gal * m, .05 * sin(ph) * m, 0); z.spine = Vector3(-.16 * sin(ph + .5) * gal * m + at, -.06 * sin(ph) * m, 0); z.chest = Vector3(.06 * sin(ph) * gal * m, 0, 0); z.neck = Vector3(-.25 * gal * m - (.25 if kampf else 0.0) + at * 2.0, .12 * sin(t * .7), 0); z.head = Vector3(.12 * gal + (.18 if kampf else 0.0), .15 * sin(t * .5), 0)
func _drache(z: Dictionary, dt: float, hy: float) -> void:
	_vier(z, dt, hy); z.neck = Vector3.ZERO; var fl := clampf(flug / 3.0, 0, 1); var fs := sin(t * lerpf(1.2, 6.0, fl))
	for S: Array in [["R", 1.0], ["L", -1.0]]: z["fla" + S[0]] = Vector3(0, lerpf(-.85, -.05, fl) * S[1], lerpf(-.25 + fs * .04, fs * .65, fl) * S[1]); z["flb" + S[0]] = Vector3(0, lerpf(-1.2, -.1, fl) * S[1], lerpf(-.2, -.25 + .5 * sin(t * 6.0 - .9), fl) * S[1]); z["flc" + S[0]] = Vector3(0, lerpf(-.9, -.1, fl) * S[1], lerpf(0, .4 * sin(t * 6.0 - 1.6), fl) * S[1])
	for i in 5: z["sw%d" % i] = Vector3(.04 * sin(t * 1.3 + i * .6), .16 * sin(t * 1.1 - i * .7), 0)
	z.hals0 = Vector3(.05 * sin(t * 1.4), .12 * sin(t * .6), 0); z.hals1 = Vector3(.05 * sin(t * 1.4 + .6), .12 * sin(t * .6 + .5), 0); z.hals2 = Vector3(-.05, .1 * sin(t * .6 + 1), 0); z.head = Vector3(-.12 + .04 * sin(t * 1.4), .1 * sin(t * .5), 0)
	if fl > .3: for k in ["vuR", "vuL", "huR", "huL"]: z[k] = Vector3(-.5 if k.begins_with("h") else .4, 0, 0)
	if fl > .3: for k in ["vlR", "vlL"]: z[k] = Vector3(-.9, 0, 0)
func _magier(z: Dictionary) -> void:
	var s := sin(t * 1.7); z.uarmR = Vector3(.1 + s * .06, 0, .05); z.uarmL = Vector3(.1 - s * .06, 0, -.05); z.chest = Vector3(s * .03, .08 * sin(t * .8), 0); z.head = Vector3(-.05, .12 * sin(t * .6), .06 * s); z.larmR = Vector3(.3, 0, 0); z.larmL = Vector3(.3, 0, 0)
func _ritter(dt: float, akt: String, u: float, taumel: float) -> void:
	var z: Dictionary
	if akt.begins_with("s"):
		var s: Dictionary = Anim.SCHLAG[klasse][int(akt.substr(1)) % 3]; z = an.folge(s.f, u * s.d); an.setze(z, dt, 26)
	elif akt == "ruf": z = an.bild({h = Vector3(.1, 0, 0), c = Vector3(.25, 0, 0), k = Vector3(.3, 0, 0), R = [Vector3(.3, 1, .1), .2], K = Vector3(0, 1, 0), b = [.2, -.3, -.2, -.3]}); an.setze(z, dt, 8)
	elif taumel > 0: z = an.bild({h = Vector3(-.3, 0, 0), c = Vector3(-.35, 0, 0), k = Vector3(-.5, 0, 0), R = [Vector3(.2, -1, -.3), .3], K = Vector3(0, -1, -.2), b = [1.1, -1.5, -.3, -1.2], d = -.35}); an.setze(z, dt, 8)
	else:
		z = an.ziel("kampf" if gang < .3 else ("gehen" if gang < 3 else "laufen"), dt, gang); var k := an.bild({R = [Vector3(.45, -.85, .25), .5], K = Vector3(.35, -.5, .85)}); z.uarmR = k.uarmR; z.larmR = k.larmR; z.handR = k.handR; an.setze(z, dt, 12)
