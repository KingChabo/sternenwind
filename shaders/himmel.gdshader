shader_type sky;
#include "res://shaders/wolken.gdshaderinc"
global uniform vec3 sun_dir; global uniform vec3 mond_dir; global uniform vec3 sun_col; global uniform float nacht;
float h31(vec3 p) { p = fract(p * vec3(.1031, .1030, .0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
uniform float fremd = 0.;      // 1 Selun: large home world in the sky, 2 Solmar: giant evening sun
uniform sampler2D rausch_t : filter_linear_mipmap, repeat_enable;
// milky way: bright band of clouds with dark veins of dust
vec3 milch(vec3 d) {
	vec3 n = normalize(vec3(.62, .30, .58)); vec3 e = normalize(cross(n, vec3(0., 1., 0.))); vec3 g = cross(n, e); float a = dot(d, n); float w = atan(dot(d, e), dot(d, g)) / TAU;
	float g1 = textureLod(rausch_t, vec2(w * 3., a * .55), 0.).g; float g2 = textureLod(rausch_t, vec2(w * 8. + .3, a * 1.5), 0.).r; float g3 = textureLod(rausch_t, vec2(w * 21. + .7, a * 4.), 0.).r;
	a += (g1 - .5) * .22; float b = exp(-a * a * 30.); float wo = smoothstep(.25, .85, g1 * .45 + g2 * .38 + g3 * .22); float st = smoothstep(.09, .0, abs(a + .03 + (g2 - .5) * .22)) * smoothstep(.42, .62, g3 * .5 + g2 * .5);
	vec3 f = mix(vec3(.10, .20, .52), vec3(.52, .26, .62), smoothstep(.35, .65, g2)); f = mix(f, vec3(.95, .74, .86), wo * b * .55); return f * b * (.25 + 1.1 * wo) * (1. - st * .75) * .62; }
void sky() {
	vec3 d = normalize(EYEDIR); vec3 c = verlauf(d.y); float s = max(dot(d, sun_dir), 0.); c += sun_col * (.30 * pow(s, 9.) + .22 * pow(s, 60.)) * (1. - nacht);
	if (nacht > .01) { vec3 q = d * 190.; vec3 i = floor(q); float z = h31(i); float st = smoothstep(.42, .0, length(fract(q) - .5)) * step(.9965, z); st *= .6 + .4 * sin(TIME * 2. + z * 900.); c += vec3(.85, .92, 1.) * st * 2.2 * nacht * smoothstep(.02, .3, d.y); c += milch(d) * nacht * smoothstep(-.02, .22, d.y);
		vec3 q2 = d * 420.; vec3 i2 = floor(q2); float z2 = h31(i2 + 7.); c += mix(vec3(.75, .85, 1.), vec3(1., .86, .72), step(.5, fract(z2 * 77.))) * smoothstep(.45, .0, length(fract(q2) - .5)) * step(.9925, z2) * nacht * .75 * smoothstep(.02, .3, d.y);
		float m = dot(d, mond_dir); c += vec3(.95, .97, 1.) * smoothstep(.9990, .9993, m) * nacht * 1.3 + vec3(.22, .29, .52) * (pow(max(m, 0.), 240.) * .8 + pow(max(m, 0.), 24.) * .22) * nacht; }
	if (fremd > .5 && fremd < 1.5) {      // the world of Aeris as a crescent with a ring
		vec3 m = normalize(vec3(.35, .34, -.87)); vec3 e = normalize(cross(m, vec3(0., 1., 0.))); vec3 g = cross(e, m); vec2 p = vec2(dot(d, e), dot(d, g)) / .17; float v = step(0., dot(d, m)); float r = length(p);
		if (v > .5 && r < 2.4) { vec3 n3 = vec3(p, sqrt(max(0., 1. - r * r))); float li = smoothstep(-.15, .55, dot(n3, normalize(vec3(-.62, .45, .42)))); float ba = textureLod(rausch_t, vec2(n3.x * .35 + TIME * .001, n3.y * .5), 0.).r; vec3 k = mix(vec3(.10, .42, .52), vec3(.36, .66, .44), smoothstep(.45, .62, ba)); k = mix(k, vec3(.95, .97, 1.), smoothstep(.55, .75, textureLod(rausch_t, vec2(n3.x * .7 - TIME * .002, n3.y * 1.1 + .4), 0.).g) * .8); k = k * (li * 1.05 + .06) + vec3(.35, .55, 1.) * pow(1. - n3.z, 3.) * (li + .15); float sch = smoothstep(1., .985, r); c = mix(c, k, sch); c += vec3(.30, .45, .95) * exp(-max(r - 1., 0.) * 7.) * .35 * (1. - sch);
			vec2 q = mat2(vec2(.92, .39), vec2(-.39, .92)) * p; float rr = length(q * vec2(1., 3.6)); float ri = smoothstep(1.35, 1.42, rr) * smoothstep(2.15, 2.05, rr) * (.55 + .45 * sin(rr * 34.)) * (q.y < 0. ? 1. : smoothstep(.98, 1.01, r)); c = mix(c, vec3(.86, .80, 1.), ri * .62); } }
	if (fremd > 1.5) { c += vec3(1., .72, .36) * smoothstep(.9945, .9952, s) * .9 + vec3(1., .55, .30) * pow(s, 24.) * .35; }
	float schleier = smoothstep(.25, .6, d.y) ; vec4 w = wolken(d, TIME); c = mix(c, w.rgb, w.a * .97);
	c += vec3(1.5, 1.35, 1.05) * smoothstep(.9992, .9995, s) * (1. - nacht) * (1. - w.a * .8); COLOR = c;
}
