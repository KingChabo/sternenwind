shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
// wall of light around sealed regions. UV.x length in m, UV.y height above the ground in m, COLOR colour of the region
uniform float an = 1.;
varying vec3 wp;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y); }
float stern(vec2 q, float r) { q = abs(q) / r; return smoothstep(1., .72, pow(q.x, .55) + pow(q.y, .55)); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
void fragment() {
	float d = distance(CAMERA_POSITION_WORLD, wp); float nah = smoothstep(90., 8., d); float y = UV.y; float x = UV.x; float hoch = clamp(y / 42., 0., 1.);
	float vor = vn(vec2(x * .11 + TIME * .05, y * .012 - TIME * .06)); float fein = vn(vec2(x * .8 - TIME * .04, y * .03 - TIME * .16));
	float a = (.17 + .42 * vor * vor + .26 * fein * vor) * pow(1. - hoch, 1.6) * mix(.55, 1., nah);
	a += exp(-abs(y - .1) * 1.4) * .55 + exp(-max(y, 0.) * .22) * .10;
	vec2 k = vec2(x / 7., (y - TIME * .35) / 7.); vec2 id = floor(k); float z = h21(id); vec2 q = (fract(k) - .5 - (vec2(h21(id + 3.), h21(id + 9.)) - .5) * .5) * 7.;
	float s = stern(q, .5 + .9 * z) * step(.35, z) * (.45 + .55 * sin(TIME * 1.6 + z * 40.)) * smoothstep(34., 16., y) * smoothstep(-.5, 1.5, y);
	vec2 r = vec2(mod(x, 28.) - 14., y - 4.2); float l = length(r); float w = atan(r.y, r.x);      // large seal circles
	float kreis = smoothstep(.09, .0, abs(l - 2.7)) + smoothstep(.06, .0, abs(l - 2.35)) * step(.35, fract(w * 1.91 + TIME * .12)) + stern(r, 2.2) * .55; kreis *= mix(.12, 1., nah);
	vec3 c = COLOR.rgb; ALBEDO = (c * (a + kreis * .7) + mix(c, vec3(1.), .6) * (s * mix(.35, 1., nah) + kreis * .35)) * an * smoothstep(2200., 700., d) * smoothstep(-6., -1., y); ALPHA = 1.;
}
