shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_back;
#include "res://shaders/boden.gdshaderinc"
uniform sampler2D fels_t : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 wp; varying float wk;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; wp.y = hoehe(wp.xz) - UV.x; VERTEX.y = wp.y; NORMAL = vec3(0., 1., 0.); }
void fragment() {
	vec2 p = wp.xz; vec3 n = bodennormale(p); vec4 r = texture(region_t, (p / welt_n + .5)); vec2 b = texture(boden_t, (p / welt_n + .5)).rg; vec4 k = texture(rausch_t, p / 19.); vec4 kg = texture(rausch_t, p / 83.); float l = clamp(1. - r.r - r.g - r.b - r.a, 0., 1.);
	vec3 a = wiese(p, r);
	// patches of blades, so the meadow stays alive behind the grass
	float ent = distance(wp, kam_pos); float hf = mix(texture(rausch_t, p / 6.3).g, texture(rausch_t, p / 71. + .3).g, smoothstep(50., 160., ent)); a *= mix(1., .90 + .16 * smoothstep(.42, .60, hf), 1. - r.b);
	// path
	float w = smoothstep(.34, .52, b.r + (k.r - .5) * .55); vec3 wc = l * pal[15] + r.r * pal[16] + r.g * pal[17] + r.b * pal[18] + r.a * pal[19]; wc *= .95 + .09 * smoothstep(.30, .70, texture(rausch_t, p / 5.3).r) - .10 * smoothstep(.60, .66, texture(rausch_t, p / 1.35).g) * smoothstep(60., 20., length(wp - kam_pos)); a = mix(a, wc, w);
	// beach
	float s = smoothstep(4.6, 2.6, wp.y + (kg.r - .5) * 2.6); vec3 sc = mix(pal[25], pal[26], r.a) * (.95 + .10 * k.g); sc *= mix(.74, 1., smoothstep(.2, 1.3, wp.y)); a = mix(a, sc, s);
	// rock: large painted areas, level bands, warmer at the top
	float st = smoothstep(.86, .74, n.y + (k.r - .5) * .10 + (kg.g - .5) * .08); vec3 fn = n;
	if (st > .001) {
		vec3 g = abs(n); vec2 u = g.x > g.z ? wp.zy : wp.xy; vec2 uo = p; float o = smoothstep(.62, .80, n.y); vec4 f1 = mix(texture(fels_t, u / vec2(23., 17.)), texture(fels_t, uo / 23.), o); vec4 f2 = mix(texture(fels_t, u / vec2(6.7, 5.1)), texture(fels_t, uo / 7.), o);
		float fw = smoothstep(90., 520., ent); f1 = mix(f1, mix(texture(fels_t, u / vec2(190., 150.) + kg.r * .05), texture(fels_t, uo / 170.), o), fw); f2 = mix(f2, mix(texture(fels_t, u / vec2(71., 53.)), texture(fels_t, uo / 71.), o), smoothstep(60., 260., ent));
		vec3 rc = l * pal[20] + r.r * pal[21] + r.g * pal[22] + r.b * pal[23] + r.a * pal[24];
		float hb = smoothstep(.35, .65, texture(rausch_t, vec2(u.x / 240., wp.y / 15.)).r); rc *= mix(vec3(.80, .80, .88), vec3(1.05, 1.03, 1.), hb); rc *= .66 + .68 * (f1.b * .62 + f2.b * .38); rc = mix(rc, rc * 1.25 + .05, max(f1.a * .30, f2.a * .12) * .7);
		vec2 q = (f1.rg * 2. - 1.) * .55 + (f2.rg * 2. - 1.) * .28; vec3 t = normalize(cross(vec3(0., 1., .001), n)); vec3 bt = cross(n, t); fn = normalize(n + (t * q.x + bt * q.y) * .85 * st);
		vec3 oben = mix(a, rc, .25); rc = mix(rc, oben, smoothstep(.62, .80, n.y + (f2.b - .5) * .35) * .8); a = mix(a, rc, st);
		if (false) { float gl = smoothstep(.93, .985, 1. - abs(f1.b - .5) * 2.) * smoothstep(.55, .8, kg.b); EMISSION = vec3(1.6, .42, .08) * gl * st * r.a; }
	}
	if (r.a > .3) { vec4 f = texture(fels_t, p / 15.); float z = smoothstep(.45, .70, kg.b + (kg.r - .5) * .4) * smoothstep(.3, .8, r.a) * (1. - w); a = mix(a, a * vec3(.52, .50, .60), z * .8); EMISSION += vec3(1.9, .46, .07) * smoothstep(.55, .95, f.a) * z * (.65 + .35 * sin(TIME * .9 + kg.r * 30.)); }
	a = lin(clamp(a, 0., 1.)); NORMAL = normalize((VIEW_MATRIX * vec4(fn, 0.)).xyz); ALBEDO = a; vec3 sch = mix(vec3(.94, .98, 1.06), vec3(.98, .96, 1.04), st);
	float ao = mix(1., .80, smoothstep(.95, .70, n.y) * (1. - st)); EMISSION += a * amb_col * sch * ao; ROUGHNESS = mix(.30, .10, st); wk = wolkenschatten(p);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { float nl = dot(NORMAL, LIGHT) * .5 + .5; DIFFUSE_LIGHT += LIGHT_COLOR / PI * smoothstep(.55 - ROUGHNESS, .55 + ROUGHNESS, nl) * smoothstep(.1, .9, ATTENUATION) * wk; }
	else DIFFUSE_LIGHT += lampe(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR);
}
