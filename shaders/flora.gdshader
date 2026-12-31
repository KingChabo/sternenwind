shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled, skip_vertex_transform;
#include "res://shaders/boden.gdshaderinc"
uniform sampler2D blatt_t : filter_linear_mipmap, repeat_disable; uniform sampler2D fels_t : filter_linear_mipmap, repeat_enable;
uniform vec3 hell = vec3(.62, .80, .34); uniform vec3 dunkel = vec3(.22, .48, .28); uniform vec3 neben = vec3(.80, .84, .40);  // sRGB
uniform float von = 0.; uniform float bis = 1e6; uniform float blume = 0.; uniform float schnee = 0.;
varying vec3 col; varying float mat; varying float tief; varying vec3 wn; varying vec3 wp; varying float wk; varying float zu; varying float sn;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float d = distance(o, kam_pos); zu = h21(o.xz * .37); mat = UV2.x; float an = step(von, d) * step(d, bis); vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	float wb = textureLod(rausch_t, w.xz / 46. - wind_v.xz * TIME * .035, 0.).r - .35; w += wind_v * UV2.y * (wb * .42 + .07 * sin(TIME * 2.3 + w.x * 1.7 + w.z * 1.3)); w = mix(o, w, an);
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.)).xyz); wp = w; VERTEX = (VIEW_MATRIX * vec4(w, 1.)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.)).xyz); col = COLOR.rgb; tief = COLOR.r; wk = wolkenschatten(o.xz); sn = schnee * smoothstep(.35, .7, textureLod(region_t, (o.xz / welt_n + .5), 0.).b);
}
void fragment() {
	vec3 a; float m = floor(mat + .5); vec3 n = normalize(wn); vec3 em = vec3(0.); ROUGHNESS = .12;
	if (m == 1.0) {
		vec4 t = texture(blatt_t, UV); vec3 gn = normalize(cross(dFdx(VERTEX), dFdy(VERTEX))); bool nadel = COLOR.a > .80; if (nadel && h21(floor(FRAGCOORD.xy)) > smoothstep(.9, 2.6, distance(wp, kam_pos))) discard; if (t.a * smoothstep(nadel ? .015 : .06, nadel ? .10 : .30, abs(dot(gn, normalize(VERTEX)))) < .42) discard;
		float q = clamp(tief * 1.05 - .05 + (t.r - .75) * .75, 0., 1.); vec3 hl = mix(hell, neben, smoothstep(.45, .95, zu) * .65); a = mix(dunkel, hl, smoothstep(.05, .85, q)); 
		if (nadel) {   // fir: dark from below, snow with a clear edge on top of the branches
			vec3 gw = (INV_VIEW_MATRIX * vec4(gn * (dot(gn, VERTEX) > 0. ? -1. : 1.), 0.)).xyz; float oben = smoothstep(-.12, .12, gw.y); a = mix(a * vec3(.48, .56, .66), a, oben);
			float s = smoothstep(.74, .80, col.g + (t.r - .72) * .75 - .03) * oben * sn; a = mix(a, mix(vec3(.74, .84, .97), vec3(.97, .985, 1.), smoothstep(.62, .86, t.r)), s);
		} else a = mix(a, mix(vec3(.93, .96, 1.), a, .08), sn * smoothstep(.62, .92, tief + (t.r - .7) * .6));
		ROUGHNESS = .22;
	} else if (m == 0.0) { a = col * (.80 + .36 * smoothstep(.4, .6, texture(rausch_t, vec2(UV.x * 1.5, UV.y * .35)).g)); a = mix(a, a * vec3(.78, .74, .84), smoothstep(1.4, 3.0, UV.y) * .7); }
	else if (m == 2.0) {
		vec4 r = texture(region_t, (wp.xz / welt_n + .5)); float l = clamp(1. - r.r - r.g - r.b - r.a, 0., 1.); vec3 g = abs(n); vec2 u = g.x > g.z ? wp.zy : wp.xy; if (g.y > .75) u = wp.xz; vec4 f = texture(fels_t, u / 3.7); vec3 rc = l * pal[20] + r.r * pal[21] + r.g * pal[22] + r.b * pal[23] + r.a * pal[24]; a = rc * (.70 + .62 * f.b); a = mix(a, a * 1.25 + .05, f.a * .4); float mo = smoothstep(.55, .85, n.y + (f.b - .5) * .5); a = mix(a, wiese(wp.xz, r), mo * (1. - r.a) * .85); n = normalize(n + vec3(f.r - .5, 0., f.g - .5) * .5); ROUGHNESS = .10;
	} else if (m == 4.0) { a = mix(dunkel, hell, smoothstep(-.4, .9, n.y + .3 * n.x)); em = lin(hell) * (.35 + .25 * sin(TIME * 1.5 + zu * 6.)); }
	else { float f = floor(zu * 4.99); vec3 b = f < 1. ? vec3(.98, .97, .94) : f < 2. ? vec3(.99, .80, .34) : f < 3. ? vec3(.60, .66, .98) : f < 4. ? vec3(.98, .66, .76) : vec3(.92, .94, 1.); a = COLOR.a > .5 ? mix(b * .78, b, UV.y) : col; n = vec3(0., 1., 0.); }
	a = lin(clamp(a, 0., 1.)); NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.)).xyz); ALBEDO = a; EMISSION = a * amb_col * (m == 1.0 ? vec3(.92, .98, 1.08) : vec3(.97, .96, 1.05)) + em;
	if (m == 1.0) EMISSION += a * sun_col * .30 * pow(clamp(dot(normalize(wp - kam_pos), sun_dir), 0., 1.), 4.) * tief;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { float nl = dot(NORMAL, LIGHT) * .5 + .5; float at = smoothstep(.1, .9, ATTENUATION); if (mat > .5 && mat < 1.5) at = mix(1., at, .45); DIFFUSE_LIGHT += LIGHT_COLOR / PI * smoothstep(.50 - ROUGHNESS, .50 + ROUGHNESS, nl) * at * wk; }
	else DIFFUSE_LIGHT += lampe(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR);
}
