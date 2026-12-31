shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_back, skip_vertex_transform;
#include "res://shaders/boden.gdshaderinc"
uniform sampler2D fels_t : filter_linear_mipmap, repeat_enable;
uniform vec4 glanz : source_color = vec4(1., 1., 1., 0.);  // a = 1: glowing parts get this colour
uniform float an = 1.0;       // glowing parts lit or gone out
uniform float moos = 0.0;
uniform vec4 treffer : source_color = vec4(1, 1, 1, 0);
varying vec3 wp; varying vec3 wn; varying vec3 c0; varying float mat; varying float wk; varying float oy;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; mat = UV2.x; float wb = sin(TIME * 2.6 + w.x * .9 - w.y * 1.6 + w.z * .7); w += (wind_v * .30 + vec3(.1)) * UV2.y * (wb * .55 + .5);
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.)).xyz); wp = w; oy = w.y - MODEL_MATRIX[3].y; c0 = COLOR.rgb; VERTEX = (VIEW_MATRIX * vec4(w, 1.)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.)).xyz); wk = wolkenschatten(MODEL_MATRIX[3].xz);
}
void fragment() {
	float m = floor(mat + .5); vec3 a = c0; vec3 n = normalize(wn); vec3 em = vec3(0.); vec2 u = UV; float d = length(VERTEX); float nah = smoothstep(90., 35., d); ROUGHNESS = .08; float fl = texture(rausch_t, u / 5.3 + wp.y * .01).g;
	if (m == 0.0) { a *= .955 + .07 * smoothstep(.30, .70, fl); a = mix(a, a * vec3(.80, .78, .84), smoothstep(1.3, .2, oy) * .5); a *= 1. - .04 * smoothstep(.62, .66, texture(rausch_t, u / 1.7).r) * nah; }
	else if (m == 1.0) { float k = u.x / .24; float id = floor(k); float g = texture(rausch_t, vec2(u.x * 1.3 + id * .37, u.y * .10)).g; a *= .84 + .30 * smoothstep(.35, .65, g) + (h21(vec2(id, 3.)) - .5) * .16; a *= 1. - .35 * smoothstep(.42, .48, abs(fract(k) - .5)) * nah; }
	else if (m == 2.0) {   // roof tiles: staggered scales
		vec2 q = u / vec2(.42, .36); float r = floor(q.y); q.x += .5 * mod(r, 2.); vec2 f = fract(q); float id = h21(vec2(floor(q.x), r)); float s = (f.x - .5) * (f.x - .5) * 1.4; float k = f.y - s; float rand = smoothstep(.02, .14, k) ; a *= mix(.92 + .10 * fl, (.84 + .34 * id) * mix(.58, 1.05, rand) * (.90 + .18 * f.y), nah); a = mix(a, a * vec3(1.12, 1.10, .92), smoothstep(.6, .75, fl) * .5); ROUGHNESS = .05;
	} else if (m == 3.0) {   // masonry
		float hh = .46; float r = floor(u.y / hh); float w = .85 + .5 * h21(vec2(r, 9.)); vec2 q = vec2(u.x / w + h21(vec2(r, 2.)) * 5., u.y / hh); vec2 f = fract(q); float id = h21(floor(q) + 11.); vec2 e = min(f, 1. - f) * vec2(w, hh); float fu = min(e.x, e.y) + (texture(rausch_t, u / .9).r - .5) * .05; vec4 fs = texture(fels_t, u / 2.6 + id * .7);
		a *= mix(.95, (.82 + .30 * id) * (.82 + .34 * fs.b), max(nah, .25)); a = mix(a, a * vec3(.55, .54, .64), smoothstep(.035, .012, fu) * nah); a += .10 * smoothstep(.10, .05, e.y) * step(.5, f.y) * nah * step(.035, fu); a = mix(a, vec3(.47, .66, .30) * (.8 + .4 * fl), smoothstep(.52, .60, texture(rausch_t, wp.xz / 3.1 + wp.y * .21).g + (n.y - .5) * .25) * moos);
	} else if (m == 8.0) { vec4 fs = texture(fels_t, u / 3.4); a *= .72 + .52 * fs.b; a = mix(a, a * 1.18 + .04, fs.a * .35); n = normalize(n + (fs.rrg - .5) * vec3(.5, .2, .5)); a = mix(a, vec3(.47, .66, .30) * (.8 + .4 * fl), smoothstep(.50, .60, texture(rausch_t, wp.xz / 3.1 + wp.y * .21).g + (n.y - .5) * .3) * moos); }
	else if (m == 4.0) { vec3 r = reflect(normalize(VERTEX), normalize(NORMAL)); float q = r.y * .5 + .5 + r.x * .2; a = a * mix(.58, 1.08, smoothstep(.2, .75, q)) + vec3(1., .92, .72) * .34 * smoothstep(.55, .60, q) * smoothstep(.82, .76, q); }
	else if (m == 5.0) { a *= .88 + .20 * smoothstep(.4, .6, texture(rausch_t, vec2(u.x / 1.4, u.y / 6.)).g); ROUGHNESS = .2; }
	else if (m == 6.0) { a = mix(a, glanz.rgb * mix(.8, 1.15, a.g), glanz.a); a = mix(vec3(dot(a, vec3(.33))) * .55, a, an); em = lin(clamp(a, 0., 1.)) * an * (1.1 + .3 * sin(TIME * 2.2 + wp.x)); }
	else if (m == 9.0) { vec2 g = abs(fract(vec2(u.x + u.y, u.x - u.y) * 2.2) - .5); float bl = smoothstep(.44, .47, max(g.x, g.y)); vec3 tag = mix(vec3(.36, .55, .72), vec3(.70, .86, .94), smoothstep(.45, .55, fract((u.x + u.y * .7) * .45))); a = mix(tag, a, nacht); a = mix(a, a * .55, bl * nah); em = lin(c0) * nacht * 1.5 * (1. - bl * .7 * nah); ROUGHNESS = .02; }
	else if (m == 11.0) {   // mosaic: small stones with joints, worn down in places
		vec2 p = wp.xz; float gr = .46; vec2 q = p / gr; q.x += .5 * mod(floor(q.y), 2.); q += (texture(rausch_t, p / 2.7).rg - .5) * .28; vec2 f = fract(q); float id = h21(floor(q)); vec2 e = min(f, 1. - f); float fu = smoothstep(.03, .10, min(e.x, e.y)); vec4 fs = texture(fels_t, p / 3.1 + id);
		float ab = smoothstep(.56, .68, texture(rausch_t, p / 9.).g + (id - .5) * .22); a = mix(a, vec3(.74, .70, .65), ab * .75); a *= (.86 + .22 * id) * (.88 + .22 * fs.b); vec3 fuge = mix(vec3(.52, .49, .50), vec3(.46, .58, .34), smoothstep(.5, .6, fl) * moos); a = mix(mix(a, fuge, .25), mix(fuge, a, fu), nah); }
	else if (m == 10.0) { if (moos < 1.5) a = wiese(wp.xz, texture(region_t, (wp.xz / welt_n + .5))); else { float g = texture(rausch_t, wp.xz / 23.).r; a = mix(vec3(.42, .66, .30), vec3(.70, .84, .40), smoothstep(.3, .7, g)) * (.93 + .12 * texture(rausch_t, wp.xz / 1.9).g); } n = mix(n, vec3(0., 1., 0.), .7); }
	a = lin(clamp(a, 0., 1.)); NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.)).xyz); ALBEDO = a; EMISSION = a * amb_col * vec3(.96, .96, 1.06) + em; EMISSION = mix(EMISSION, treffer.rgb, treffer.a);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { float nl = dot(NORMAL, LIGHT) * .5 + .5; DIFFUSE_LIGHT += LIGHT_COLOR / PI * smoothstep(.50 - ROUGHNESS, .50 + ROUGHNESS, nl) * smoothstep(.1, .9, ATTENUATION) * wk; }
	else DIFFUSE_LIGHT += lampe(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR);
}
