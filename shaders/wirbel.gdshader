shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "res://shaders/fx.gdshaderinc"
uniform float leben = 1.; uniform float dreh = 1.; uniform float dicht = .5; uniform int art = 0;  // 0 whirl 1 flame 2 spherical shell 3 pillar of light
void vertex() { if (art == 0) VERTEX.xz += vec2(sin(TIME * 3. + VERTEX.y * .8), cos(TIME * 2.6 + VERTEX.y * .7)) * .12 * VERTEX.y * .3; }
void fragment() {
	float a, k; float nv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float w = UV.x * 6.28318; vec2 kr = vec2(cos(w), sin(w)); float weich = smoothstep(.02, .50, nv);
	if (art == 0) {
		float h = 1. - UV.y; float dt = TIME * 1.5 * dreh; vec2 k2 = mat2(vec2(cos(dt * 3.), sin(dt * 3.)), vec2(-sin(dt * 3.), cos(dt * 3.))) * kr;
		float n = vn(k2 * 1.6 + vec2(h * 3.5, -TIME * .9) + 20.); float sp = fract(UV.x * 2. + h * 2.6 - dt + n * .55); float band = smoothstep(.0, .10, sp) * smoothstep(.58, .12, sp);
		float fein = smoothstep(.52, .62, vn(vec2(h * 26. + UV.x * 26. * 0.0, 3.) + k2 * 1.2)); a = (band * (.55 + .45 * fein) + .10) * smoothstep(0., .10, h) * smoothstep(1., .55, h) * weich; k = smoothstep(.55, .95, band) * fein * .9 + (1. - h) * .15; }
	else if (art == 1) { vec2 u = kr * 1.6 + vec2(9., UV.y * 2.5 + TIME * 3.4); float n = vn(u) * .6 + vn(u * 2.3) * .4; float g = n + (UV.y - .55) * 1.1; a = smoothstep(.45, .58, g) * leben * smoothstep(1., .80, UV.y) * weich; k = smoothstep(.95, 1.10, g) * .8; }
	else if (art == 2) { float n = vn(kr * 2.4 * sin(UV.y * 3.14159) + vec2(5., UV.y * 9. - TIME * 1.4)); a = pow(1. - nv, 2.) * .9 + smoothstep(.62, .68, n) * .22 + .05; k = pow(1. - nv, 5.); }
	else { float n = vn(kr * 2.6 + vec2(7., UV.y * 1.4 + TIME * 1.8)); a = smoothstep(0., .9, UV.y) * (.35 + .55 * smoothstep(.45, .7, n)) * (.4 + .6 * nv) * weich; k = smoothstep(.7, .8, n) * UV.y; }
	a = clamp(a * leben * farbe.a, 0., 1.); ALBEDO = mix(farbe.rgb, kern.rgb, clamp(k, 0., 1.)) * a * 1.25; ALPHA = a * .6;
}
