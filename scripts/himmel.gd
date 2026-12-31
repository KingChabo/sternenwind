class_name Himmel extends Node3D
## Time of day, sun, sky colours, haze. stunde 0-24
var stunde := 10.0
var env: Environment
var sonne: DirectionalLight3D
# Hour: top, middle, bottom, bright cloud, dark cloud, sunlight, ambient light, night (sRGB colours)
const T := [
	[0.0, [.05, .08, .24], [.10, .17, .40], [.20, .30, .55], [.30, .38, .62], [.12, .17, .36], [.22, .28, .46], [.21, .26, .46], 1.0],
	[4.6, [.08, .12, .32], [.22, .26, .52], [.52, .46, .62], [.44, .44, .66], [.18, .22, .42], [.22, .26, .42], [.24, .28, .48], .85],
	[6.0, [.22, .40, .74], [.62, .66, .84], [1.0, .74, .58], [1.0, .84, .76], [.62, .56, .74], [.62, .42, .30], [.42, .42, .56], .12],
	[8.0, [.24, .50, .88], [.52, .76, .96], [.88, .93, .96], [1.0, .98, .94], [.66, .76, .92], [.66, .59, .48], [.47, .51, .64], 0.0],
	[12.0, [.17, .45, .87], [.45, .73, .97], [.80, .92, .98], [1.0, 1.0, 1.0], [.66, .79, .95], [.66, .625, .56], [.49, .53, .66], 0.0],
	[16.5, [.21, .46, .84], [.54, .74, .93], [.93, .91, .86], [1.0, .97, .90], [.70, .76, .90], [.70, .59, .44], [.47, .50, .62], 0.0],
	[18.6, [.24, .34, .68], [.80, .60, .66], [1.0, .66, .38], [1.0, .74, .56], [.60, .46, .64], [.72, .40, .22], [.42, .39, .54], .05],
	[20.2, [.10, .14, .38], [.32, .30, .56], [.66, .44, .54], [.52, .44, .64], [.22, .23, .44], [.24, .24, .40], [.27, .29, .50], .75],
	[21.5, [.05, .08, .24], [.10, .17, .40], [.20, .30, .55], [.30, .38, .62], [.12, .17, .36], [.22, .28, .46], [.21, .26, .46], 1.0],
	[24.0, [.05, .08, .24], [.10, .17, .40], [.20, .30, .55], [.30, .38, .62], [.12, .17, .36], [.22, .28, .46], [.21, .26, .46], 1.0]]
## fixed mood of the other worlds (columns as in T), light direction
const FEST := {"selun": [[0.0, [.09, .07, .30], [.30, .22, .60], [.74, .52, .84], [.74, .64, .94], [.28, .22, .54], [.50, .48, .74], [.42, .38, .66], .82], Vector3(-.42, .62, -.60)],
	"solmar": [[0.0, [.44, .28, .56], [.98, .56, .42], [1.0, .82, .46], [1.0, .82, .58], [.74, .40, .50], [.86, .56, .32], [.52, .42, .52], .03], Vector3(.62, .30, .72)]}
var art := "haupt"
func _ready() -> void:
	env = Environment.new(); env.background_mode = Environment.BG_SKY; env.sky = Sky.new(); var m := ShaderMaterial.new(); m.shader = load("res://shaders/himmel.gdshader"); m.set_shader_parameter("fremd", {"selun": 1.0, "solmar": 2.0}.get(art, 0.0)); m.set_shader_parameter("wolken_t", load("res://assets/tex/wolken.png")); m.set_shader_parameter("rausch_t", load("res://assets/tex/rausch.png")); env.sky.sky_material = m; env.sky.radiance_size = Sky.RADIANCE_SIZE_32; env.sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED; env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; env.glow_enabled = true; env.glow_intensity = .55; env.glow_hdr_threshold = 1.0; env.glow_bloom = .02; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_begin = 60; env.fog_depth_end = 3400; env.fog_depth_curve = .62; env.fog_density = .92; env.fog_sky_affect = 0.0
	var w := WorldEnvironment.new(); w.environment = env; add_child(w); sonne = DirectionalLight3D.new(); sonne.shadow_enabled = true; sonne.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; sonne.directional_shadow_max_distance = 190; sonne.directional_shadow_split_1 = .07; sonne.directional_shadow_split_2 = .20; sonne.directional_shadow_split_3 = .45; sonne.directional_shadow_blend_splits = true; sonne.shadow_normal_bias = 1.4; sonne.shadow_bias = .04; sonne.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY; add_child(sonne); stelle(stunde)
func stelle(h: float) -> void:
	stunde = fposmod(h, 24.0); var i := 0
	while T[i + 1][0] <= stunde and i < T.size() - 2: i += 1
	var a: Array = T[i]; var b: Array = T[i + 1]; var f := smoothstep(0.0, 1.0, (stunde - a[0]) / (b[0] - a[0])); var c := []
	for k in range(1, 8): c.append(Color(a[k][0], a[k][1], a[k][2]).lerp(Color(b[k][0], b[k][1], b[k][2]), f))
	if FEST.has(art): a = FEST[art][0]; b = a; c = []; for k in range(1, 8): c.append(Color(a[k][0], a[k][1], a[k][2]))
	var n: float = lerpf(a[8], b[8], f); var w := (stunde - 6.0) / 12.6 * PI; var tag := stunde > 5.6 and stunde < 19.0; var d := Vector3(cos(w) * .92, maxf(sin(w), .10) * .86, .46).normalized(); var md := Vector3(-.42, .62, -.60).normalized()
	var l := d if tag else md; if FEST.has(art): l = (FEST[art][1] as Vector3).normalized(); md = l if art == "selun" else md
	sonne.look_at_from_position(l, Vector3.ZERO, Vector3.UP if absf(l.y) < .99 else Vector3.RIGHT); var sc: Color = c[5]; sonne.light_color = sc / maxf(sc.r, maxf(sc.g, sc.b)); sonne.light_energy = maxf(sc.r, maxf(sc.g, sc.b))
	var g := RenderingServer; var li := func(q: Color) -> Vector3: var z := q.srgb_to_linear(); return Vector3(z.r, z.g, z.b)
	for k: Array in [["him_oben", 0], ["him_mitte", 1], ["him_unten", 2], ["wolke_hell", 3], ["wolke_dunkel", 4]]: g.global_shader_parameter_set(k[0], li.call(c[k[1]]))
	g.global_shader_parameter_set("sun_dir", l); g.global_shader_parameter_set("mond_dir", md); g.global_shader_parameter_set("sun_col", Vector3(sc.r, sc.g, sc.b)); g.global_shader_parameter_set("amb_col", Vector3(c[6].r, c[6].g, c[6].b)); g.global_shader_parameter_set("nacht", n); env.fog_light_color = (c[1] as Color).lerp(c[2], .45); env.ambient_light_color = c[6]
