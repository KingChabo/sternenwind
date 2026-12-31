class_name Figur extends Node3D
## Loads a figure from tools/figur.py: mesh, skeleton, springy chains (hair, cloth). Movement: anim.gd
static var _cache := {}
var skel: Skeleton3D
var mi: MeshInstance3D
var mat: ShaderMaterial
var linie: ShaderMaterial
var info := {}
var J := {}                 # joint -> rest pose
var id := {}                # name -> bone number
var kind := ""
var _feder: SpringBoneSimulator3D
var tuch: Tuch

static func lade(n: String) -> Array:
	if _cache.has(n): return _cache[n]
	var f := FileAccess.open("res://assets/gen/fig_%s.bin" % n, FileAccess.READ); var info: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8()); var nv: int = info.nv; var nt: int = info.nt
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(nv * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(nv * 12).to_vector3_array(); a[Mesh.ARRAY_TANGENT] = f.get_buffer(nv * 16).to_float32_array(); a[Mesh.ARRAY_COLOR] = f.get_buffer(nv * 16).to_color_array()
	a[Mesh.ARRAY_TEX_UV] = f.get_buffer(nv * 8).to_vector2_array(); a[Mesh.ARRAY_TEX_UV2] = f.get_buffer(nv * 8).to_vector2_array(); a[Mesh.ARRAY_BONES] = f.get_buffer(nv * 16).to_int32_array(); a[Mesh.ARRAY_WEIGHTS] = f.get_buffer(nv * 16).to_float32_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(nt * 12).to_int32_array()
	var stufen := {}; var sp_ := "res://assets/gen/stufen_%s.bin" % n      # coarser meshes for the distance, only for the big figures (tools/stufen.gd)
	if FileAccess.file_exists(sp_): var s: Dictionary = FileAccess.open(sp_, FileAccess.READ).get_var(); if s.nv == nv and s.nt == nt: stufen = s.d; info.stufen = true
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], stufen); m.custom_aabb = AABB(Vector3(-1.6, -.6, -1.6) * info.gross, Vector3(3.2, 3.4, 3.2) * info.gross); _cache[n] = [m, info]; return _cache[n]

func baue(n: String, gesicht := "", federn := true) -> Figur:
	kind = n; var d := lade(n); info = d[1]; skel = Skeleton3D.new(); add_child(skel)
	for b: Array in info.bones:
		var i := skel.add_bone(b[0]); id[b[0]] = i; J[b[0]] = Vector3(b[2], b[3], b[4]); var p: int = b[1]; skel.set_bone_parent(i, p); var o: Vector3 = J[b[0]] - (J[info.bones[p][0]] if p >= 0 else Vector3.ZERO); skel.set_bone_rest(i, Transform3D(Basis(), o)); skel.set_bone_pose_position(i, o)
	mi = MeshInstance3D.new(); mi.mesh = d[0]; mi.lod_bias = .5 if info.get("stufen", false) else 1.0; skel.add_child(mi); mi.skin = skel.create_skin_from_rest_transforms(); mi.skeleton = NodePath("..")
	mat = ShaderMaterial.new(); mat.shader = load("res://shaders/figur.gdshader"); linie = ShaderMaterial.new(); linie.shader = load("res://shaders/umriss.gdshader"); mat.next_pass = linie; mi.material_override = mat
	var g := "res://assets/gen/gesicht_%s.png" % (gesicht if gesicht != "" else n)
	if ResourceLoader.exists(g): mat.set_shader_parameter("gesicht", load(g))
	if info.has("augen"): mat.set_shader_parameter("augen", Vector4(info.augen[0], info.augen[1], info.augen[2], info.augen[3])); mat.set_shader_parameter("gr", info.gr)
	for q: String in ["fein", "rot"]: if info.has(q): mat.set_shader_parameter(q, info[q])
	for q: String in ["pony", "stoff", "stoffm"]:
		var w := "res://assets/gen/%s_%s.png" % [q, n]
		if ResourceLoader.exists(w): mat.set_shader_parameter(q, load(w))
	if federn: _federn()
	return self

func _federn() -> void:
	var s := SpringBoneSimulator3D.new(); _feder = s; skel.add_child(s); var L: Array = info.chains; s.setting_count = L.size(); var g: float = info.gross
	for i in L.size():
		var c: Dictionary = L[i]; s.set_root_bone_name(i, c.root); s.set_end_bone_name(i, c.end); s.set_stiffness(i, c.stiff * 2.2); s.set_drag(i, c.drag); s.set_gravity(i, c.grav * .55); s.set_radius(i, c.rad * g); s.set_enable_all_child_collisions(i, true)
	for q: Array in info.get("koll", []):      # hulls measured on the body, so cloth rests on it instead of passing through
		var va := Vector3(q[1], q[2], q[3]); var vb := Vector3(q[4], q[5], q[6]); var kk := SpringBoneCollisionCapsule3D.new(); kk.bone_name = q[0]; kk.radius = q[7]; kk.height = (vb - va).length() + 2.0 * q[7]; s.add_child(kk); var ri := (vb - va).normalized(); kk.position_offset = (va + vb) * .5 - J[q[0]]; kk.rotation_offset = Quaternion(Vector3.UP, ri)
	if info.has("tuch"): tuch = Tuch.new(); skel.add_child(tuch); tuch.richte(self)
	if info.has("koll"): return
	for q: Array in [["ulegR", "llegR", .078], ["ulegL", "llegL", .078], ["llegR", "footR", .052], ["llegL", "footL", .052], ["spine", "neck", .088], ["hips", "spine", .10]]:
		if not (J.has(q[0]) and J.has(q[1])): continue
		var k := SpringBoneCollisionCapsule3D.new(); var a: Vector3 = J[q[0]]; var b: Vector3 = J[q[1]]; k.bone_name = q[0]; k.radius = q[2] * g; k.height = (b - a).length() + q[2] * g * 1.6; s.add_child(k); k.position_offset = (b - a) * .5; k.rotation_offset = Quaternion(Vector3.UP, (b - a).normalized()) if absf((b - a).normalized().y) < .9999 else Quaternion.IDENTITY

## air relative to the figure in m/s and world direction (wind minus own speed): hair, skirt, tie and loose shirt
func wind(v: Vector3) -> void:
	if _feder: _feder.external_force = v * .115
	if tuch: tuch.luft = v; var b := clampf(v.length() * .10 - .05, 0, 1); mat.set_shader_parameter("boe", b); linie.set_shader_parameter("boe", b)
func welt(b: String) -> Transform3D: return skel.global_transform * skel.get_bone_global_pose(id[b])
func blitz(f: Color, a: float) -> void: mat.set_shader_parameter("treffer", Color(f, a))
func loese(x: float) -> void: mat.set_shader_parameter("aufloesen", x); linie.set_shader_parameter("aufloesen", x)
func setze(p: String, v: Variant) -> void: mat.set_shader_parameter(p, v)

## Pose from {bone: Vector3(x, y, z) in radians}; the L side is mirrored if only R is given
func pose(p: Dictionary) -> void:
	for b: String in id:
		if not b in ["hips", "spine", "chest", "neck", "head"] and b.length() > 5 and not b.trim_suffix("R").trim_suffix("L") in ["fingA", "fingB", "schul", "daum", "uarm", "larm", "hand", "uleg", "lleg", "foot", "toe"]: continue
		var v: Vector3 = p.get(b, Vector3.INF)
		if v == Vector3.INF: v = p.get(b.trim_suffix("L") + "R", Vector3.ZERO) * Vector3(1, -1, -1) if b.ends_with("L") else Vector3.ZERO
		skel.set_bone_pose_rotation(id[b], Quaternion.from_euler(v))
