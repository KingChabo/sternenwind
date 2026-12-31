class_name Tuch extends SkeletonModifier3D
## Skirt and tie as real cloth: points with inertia, gravity and headwind. The skirt lies over both thighs (hull of right and left leg),
## the tie on the shirt. Runs after the animation, so the cloth adapts to every pose.
const G := 9.8
var luft := Vector3.ZERO                # air relative to the figure in m/s (wind minus own speed)
var N := 0; var M := 0                  # chains, points per chain
var dick := 0.0                         # how much thicker the leg is because of wide trousers
var ids := PackedInt32Array(); var ruhe := PackedVector3Array(); var p := PackedVector3Array(); var alt := PackedVector3Array(); var ri := PackedVector3Array(); var len_ := PackedFloat32Array(); var quer := PackedFloat32Array(); var aus_ := PackedVector3Array()
var zl := PackedVector3Array(); var kid := PackedInt32Array(); var kr := PackedVector3Array(); var kp := PackedVector3Array(); var ka := PackedVector3Array()
var fig: Figur; var bein := {}; var wurzel := Vector3.ZERO; var neu := true; var rest := 0.0; var rb := PackedFloat32Array(); var weg := PackedFloat32Array(); var vorn := PackedFloat32Array(); var seite := PackedFloat32Array(); var hub := PackedFloat32Array(); var zeit := 0; var luft_alt := Vector3.ZERO; var traeg := Vector3.ZERO; var zalt := PackedVector3Array()

func richte(f: Figur) -> void:
	fig = f; var d: Dictionary = f.info.tuch; var R: Array = d.rock; dick = d.get("dick", 0.0); N = R.size(); M = R[0].size()
	for i in N:
		for j in M: ids.append(f.id[R[i][j]]); ruhe.append(f.J[R[i][j]])
	p.resize(N * M); alt.resize(N * M); ri.resize(N * M); len_.resize(N * M); quer.resize(N * M)
	for i in N:
		for j in M:
			var a := i * M + j; quer[a] = ruhe[a].distance_to(ruhe[((i + 1) % N) * M + j])
			if j < M - 1: ri[a] = (ruhe[a + 1] - ruhe[a]).normalized(); len_[a] = ruhe[a].distance_to(ruhe[a + 1])
		var m := ruhe[i * M + M - 1]; aus_.append(Vector3(m.x, 0, m.z).normalized()); vorn.append(smoothstep(-.15, .7, -aus_[i].z) * .85); seite.append(clampf(.5 - aus_[i].x * .75, 0, 1))
	for j in M: weg.append(f.J.ulegR.y - ruhe[j].y); rb.append(lerpf(.088, .070, j / float(M - 1)) + dick)
	for b: String in d.krawatte: kid.append(f.id[b]); kr.append(f.J[b])
	kp = kr.duplicate(); ka = kr.duplicate()

func _process_modification_with_delta(dt: float) -> void:
	var t0 := Time.get_ticks_usec(); _rechne(dt); zeit = int(lerpf(zeit, Time.get_ticks_usec() - t0, .1))
## largest deviation of point distances along the chains (0 = the cloth is torn nowhere)
func fehler() -> float:
	var m := 0.0
	for i in N:
		for j in M - 1: m = maxf(m, absf(p[i * M + j].distance_to(p[i * M + j + 1]) / len_[i * M + j] - 1.0))
	return m
## largest height of a hem point above its rest position, in metres (check value: the skirt stays down)
func saum() -> float:
	var m := -9.0; for i in N: m = maxf(m, p[i * M + M - 1].y - zl[i * M + M - 1].y)
	return m
func _rechne(dt: float) -> void:
	if not fig or not fig.is_visible_in_tree(): neu = true; return
	var sk := get_skeleton(); var X := sk.global_transform; var hi: int = fig.id.hips; var H := X * sk.get_bone_global_pose(hi); var hj: Vector3 = fig.J.hips; var o := H.origin
	var br := X * sk.get_bone_global_pose(fig.id.chest); var bs := X * sk.get_bone_global_pose(fig.id.spine); var cj: Vector3 = fig.J.chest; var sj: Vector3 = fig.J.spine
	if neu or o.distance_to(wurzel) > 1.5:
		for a in p.size(): p[a] = H * (ruhe[a] - hj); alt[a] = p[a]
		for k in kp.size(): kp[k] = br * (kr[k] - cj); ka[k] = kp[k]
		wurzel = o; neu = false; rest = 0.0; zalt = PackedVector3Array(); luft_alt = luft; traeg = Vector3.ZERO
	# legs: points on thigh and shin at cloth height
	var cR := PackedVector3Array(); var cL := PackedVector3Array(); var uR := PackedVector3Array(); var uL := PackedVector3Array(); var bR := Transform3D(); var bL := Transform3D()
	for s: String in ["R", "L"]:
		var A := X * sk.get_bone_global_pose(fig.id["uleg" + s]); var K := X * sk.get_bone_global_pose(fig.id["lleg" + s]); var F := X * sk.get_bone_global_pose(fig.id["foot" + s]); var l := A.origin.distance_to(K.origin); var u1 := (K.origin - A.origin) / l; var u2 := (F.origin - K.origin).normalized(); var vv := A.basis * Vector3(0, 0, -.010); var hb := clampf(1.0 + u1.y, 0, 1)
		for j in M:
			var w := weg[j] + .10 * hb; var c := A.origin + u1 * w + vv if w < l else K.origin + u2 * (w - l) * .5 + vv
			if s == "R": cR.append(c); uR.append(u1)
			else: cL.append(c); uL.append(u1)
		if s == "R": bR = A
		else: bL = A
	var nR := PackedVector3Array(); var nL := PackedVector3Array(); var gd := PackedVector3Array(); var gier := Basis(Vector3.UP, atan2(H.basis.z.x, H.basis.z.z))
	for i in N: nR.append(bR.basis * aus_[i]); nL.append(bL.basis * aus_[i]); var q := ri[i * M + 2]; gd.append(gier * (Vector3(q.x * .75, q.y, q.z * .75) / maxf(-q.y, .4)) * G)
	var ziel := PackedVector3Array(); ziel.resize(N * M)
	var hr := clampf(1.0 + uR[0].y, 0, 1); var hl := clampf(1.0 + uL[0].y, 0, 1); var jr: Vector3 = fig.J.ulegR; var jl: Vector3 = fig.J.ulegL
	for i in N:      # in front the cloth follows the raised thigh, at the back the hips
		for j in M: var a := i * M + j; var z := H * (ruhe[a] - hj); ziel[a] = z if j == 0 or vorn[i] < .01 else z.lerp((bR * (ruhe[a] - jr) + uR[0] * .10 * hr).lerp(bL * (ruhe[a] - jl) + uL[0] * .10 * hl, seite[i]), vorn[i])
	zl = ziel; hub.resize(N)      # raised thigh: the cloth rests on it instead of slipping off
	for i in N: hub[i] = lerpf(hr, hl, seite[i]) * vorn[i]
	# carry the cloth along with the figure (full path, most of the turn): the maths runs relative to the figure and does not depend on the frame rate
	var weg_ := o - wurzel; wurzel = o; if zalt.size() != ziel.size(): zalt = ziel.duplicate()
	for a in ziel.size(): var q := weg_ + (ziel[a] - zalt[a] - weg_).limit_length(7.0 * dt) * .65; p[a] += q; alt[a] += q
	for k in kp.size(): kp[k] += weg_; ka[k] += weg_
	zalt = ziel; var stoss := ((luft - luft_alt) / maxf(dt, .004)).limit_length(16.0) * .45; luft_alt = luft; traeg = traeg.lerp(stoss, 1.0 - exp(-20.0 * dt))      # starting, braking, jumping off
	rest = minf(rest + dt, .05); var n := int(rest * 60.0 + .001); var h := 1.0 / 60.0; rest = maxf(rest - n * h, 0.0)
	for _s in n: _schritt(h, ziel, cR, cL, uR, uL, nR, nL, gd); _binder(h, br, bs, cj, sj)
	# back onto the bones
	var Xi := X.affine_inverse().basis; var B0 := sk.get_bone_global_pose(hi).basis.get_rotation_quaternion()
	for i in N:
		var g0 := B0
		for j in M - 1:
			var a := i * M + j; var pa := p[a] if j > 0 else ziel[a]; var d := (Xi * (p[a + 1] - pa)).normalized(); var g := _dreh(B0 * ri[a], d) * B0; sk.set_bone_pose_rotation(ids[a], g0.inverse() * g); g0 = g
	var C0 := sk.get_bone_global_pose(fig.id.chest).basis.get_rotation_quaternion(); var g1 := C0
	for k in kid.size() - 1: var pk := kp[k] if k > 0 else br * (kr[0] - cj); var g := _dreh(C0 * (kr[k + 1] - kr[k]).normalized(), (Xi * (kp[k + 1] - pk)).normalized()) * C0; sk.set_bone_pose_rotation(kid[k], g1.inverse() * g); g1 = g

static func _dreh(a: Vector3, b: Vector3) -> Quaternion: return Quaternion(a, b) if a.dot(b) > -.999 else Quaternion(Vector3.RIGHT, PI)

func _schritt(h: float, ziel: PackedVector3Array, cR: PackedVector3Array, cL: PackedVector3Array, uR: PackedVector3Array, uL: PackedVector3Array, nR: PackedVector3Array, nL: PackedVector3Array, gd: PackedVector3Array) -> void:
	var hh := h * h; var t := Time.get_ticks_msec() * .001; var ls := luft.length()
	for i in N:
		var fl := luft * (.62 + .22 * sin(t * 7.0 + i * 1.7) + .16 * sin(t * 11.0 - i * 2.9)); var boe := aus_[i] * ls * .10 * sin(t * 13.0 + i * 2.3)
		for j in range(1, M):
			var a := i * M + j; var v := ((p[a] - alt[a]) / h).limit_length(5.0)
			var f := gd[i] + traeg + (fl + boe - v) * .80 - v * 3.4 + (ziel[a] - p[a]) * (34.0 / j + 480.0 * hub[i]); alt[a] = p[a]; p[a] += v * h + f * hh
		p[i * M] = ziel[i * M]; alt[i * M] = ziel[i * M]
	var frei := p.duplicate()      # position before the constraints: contact and neighbours move the cloth but give it hardly any momentum
	for _k in 2:
		for i in N:
			var i2 := ((i + 1) % N) * M; var i1 := i * M
			for j in range(1, M):
				var a := i1 + j; var b := i2 + j; var d := p[b] - p[a]; var l := d.length(); var q := quer[a]
				if l > q * 1.6: d *= .5 * (1.0 - q * 1.6 / l); p[a] += d; p[b] -= d      # folds open up, after that the cloth pulls
				elif l < q * .40 and l > .0001: d *= .5 * (1.0 - q * .40 / l); p[a] += d; p[b] -= d
			for j in range(1, M - 1): var a := i1 + j; p[a] += (p[a - 1].lerp(p[a + 1], .5) - p[a]) * .22      # bending stiffness: no kinks
			for j in range(1, M):      # fixed frame: the skirt sways but never rises high
				var a := i1 + j; var d := p[a] - ziel[a]; d = d.limit_length(.03 + .055 * j); d.y = minf(d.y, .032 * j); p[a] = ziel[a] + d
			for j in range(1, M):
				var a := i1 + j; var c := cL[j] - cR[j]; var s := clampf((p[a] - cR[j]).dot(c) / maxf(c.length_squared(), .0001), 0, 1); var u := uR[j].lerp(uL[j], s); var d := p[a] - cR[j] - c * s; d -= u * (d.dot(u) / maxf(u.length_squared(), .01)); var m := nR[i].lerp(nL[i], s).normalized(); var dn := d.dot(m); var r := lerpf(rb[j], .070 + dick, hub[i]); var l := d.length()
				if dn < 0: p[a] += m * (r - dn)
				elif l < r: p[a] += d * (r / maxf(l, .001) - 1.0)
			for j in range(1, M): var a := i1 + j; alt[a] += (p[a] - frei[a]) * .85; frei[a] = p[a]
			for j in range(1, M): var a := i1 + j; var d := p[a] - p[a - 1]; var c := d * (len_[a - 1] / maxf(d.length(), .0001) - 1.0); p[a] += c; frei[a] = p[a]; if j > 1: alt[a - 1] += c * .45
	for j in range(1, M): var d := p[j] - p[j - 1]; p[j] = p[j - 1] + d * (len_[j - 1] / maxf(d.length(), .0001))      # chain 0 was pulled out of shape once more by its last neighbour

func _binder(h: float, br: Transform3D, bs: Transform3D, cj: Vector3, sj: Vector3) -> void:
	if kp.is_empty(): return      # without a tie
	var t := Time.get_ticks_msec() * .001; kp[0] = br * (kr[0] - cj); ka[0] = kp[0]; var m := kp.size()
	for k in range(1, m):
		var v := ((kp[k] - ka[k]) / h).limit_length(6.0)
		var w := smoothstep(1.20, 1.08, kr[k].y); var z := (br * (kr[k] - cj)).lerp(bs * (kr[k] - sj), w); var vo := -(br.basis.z.lerp(bs.basis.z, w)).normalized()
		var f := Vector3(0, -G, 0) + traeg * .6 + (luft * (.8 + .3 * sin(t * 9.0 + k)) - v) * .75 - v * 2.6 + (z - kp[k]) * 14.0; ka[k] = kp[k]; kp[k] += v * h + f * h * h
		var l := kr[k].distance_to(kr[k - 1])
		for _i in 2:
			var d := (kp[k] - z).dot(vo); if d < 0: kp[k] -= vo * d
			var e := kp[k] - kp[k - 1]; var c := e * (l / maxf(e.length(), .0001) - 1.0); kp[k] += c; if k > 1: ka[k - 1] += c * .9
