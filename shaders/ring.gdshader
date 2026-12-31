shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "res://shaders/fx.gdshaderinc"
global uniform float welt_n;
uniform float t = 0.; uniform int art = 0;   // 0 shock wave 1 warning circle 2 star circle 3 sickle
uniform float auf_boden = 0.; uniform sampler2D hoehe_t : filter_nearest, repeat_disable;
float hb(vec2 p) { vec2 q = clamp(p + welt_n * .5, vec2(0.), vec2(welt_n - 2.)); ivec2 i = ivec2(q); vec2 f = q - vec2(i); return mix(mix(texelFetch(hoehe_t, i, 0).r, texelFetch(hoehe_t, i + ivec2(1, 0), 0).r, f.x), mix(texelFetch(hoehe_t, i + ivec2(0, 1), 0).r, texelFetch(hoehe_t, i + ivec2(1, 1), 0).r, f.x), f.y); }
void vertex() { if (auf_boden > .5) { vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; w.y = clamp(hb(w.xz), w.y - 4., w.y + 4.) + .16; VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.)).xyz; } }
void fragment() {
	vec2 p = UV * 2. - 1.; float r = length(p); float w = atan(p.y, p.x); float a = 0., k = 0.;
	if (art == 0) { float n = vn(vec2(w * 3., t * 4.)); float d = abs(r - mix(.2, .92, 1. - pow(1. - t, 3.))); a = smoothstep(.10 * (1.2 - t) + n * .05, .0, d) * (1. - t); k = smoothstep(.03, .0, d); a += smoothstep(.95, .2, r) * (1. - t) * (1. - t) * .22; }
	else if (art == 1) { a = step(r, 1.) * (.10 + .22 * step(r, t)); a += smoothstep(.045, .02, abs(r - .965)) * .9; k = smoothstep(.03, .0, abs(r - t)) * step(r, 1.); a = min(1., a + k * .6); }
	else if (art == 2) { float s = abs(fract(w / 6.2832 * 8. + TIME * .05) - .5) * 2.; float st = smoothstep(.02, .0, r - mix(.45, .80, pow(s, 3.))) * step(.36, r); a = (smoothstep(.03, .0, abs(r - .95)) + smoothstep(.02, .0, abs(r - .86)) * step(.3, fract(w * 7.64 - TIME * .4)) + smoothstep(.02, .0, abs(r - .34)) + st * .35) * smoothstep(0., .15, t) * smoothstep(1., .85, t); k = a * .4; a += smoothstep(1., .3, r) * .10 * smoothstep(1., .85, t); }
	else { float d = abs(r - .80); float s = smoothstep(2.2, .3, abs(w - mix(1.9, -1.9, 1. - pow(1. - min(t * 1.6, 1.), 2.)))); a = smoothstep(.17 * s, .0, d + step(.86, r) * (r - .86) * 2.) * smoothstep(1., .45, t) * step(.05, s); k = smoothstep(.05, .0, abs(r - .86)); a *= .5 + .7 * vn(vec2(w * 2., r * 24.)); a = min(a * 1.3, 1.); }
	a *= farbe.a; ALBEDO = mix(farbe.rgb, kern.rgb, clamp(k, 0., 1.)) * a * 1.3; ALPHA = a * .55;
}
