class_name Spur extends MeshInstance3D
## glowing ribbon behind the blade
var L := []; var im := ImmediateMesh.new(); var m: ShaderMaterial; var alt := .17; var an := false
func _init(f: Color) -> void: mesh = im; m = Fx.mat("spur", f); material_override = m; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; top_level = true; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; extra_cull_margin = 20
func punkt(a: Vector3, b: Vector3) -> void: L.append([a, b, 0.0])
func farbe(f: Color) -> void: m.set_shader_parameter("farbe", f); m.set_shader_parameter("kern", f.lerp(Color.WHITE, .82))
func _process(dt: float) -> void:
	for q: Array in L: q[2] += dt / alt
	while L.size() and L[0][2] > 1.0: L.pop_front()
	im.clear_surfaces(); global_transform = Transform3D.IDENTITY
	if L.size() < 3: return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := L.size()
	for i in (n - 1) * 4 + 1:
		var k := mini(i / 4, n - 2); var u := i / 4.0 - k; var A: Array = L[maxi(k - 1, 0)]; var B: Array = L[k]; var C: Array = L[k + 1]; var D: Array = L[mini(k + 2, n - 1)]
		for s in 2: im.surface_set_uv(Vector2(lerpf(B[2], C[2], u), s)); im.surface_add_vertex((B[s] as Vector3).cubic_interpolate(C[s], A[s], D[s], u))
	im.surface_end()
