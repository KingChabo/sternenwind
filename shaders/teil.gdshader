shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "res://shaders/fx.gdshaderinc"
uniform int form = 0;   // 0 dot 1 star 2 leaf 3 shard 4 flame 5 dust 6 line
uniform float deck = .55;
varying vec4 c; varying float al;
void vertex() {
	mat4 w = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	w = w * mat4(vec4(cos(INSTANCE_CUSTOM.x), -sin(INSTANCE_CUSTOM.x), 0., 0.), vec4(sin(INSTANCE_CUSTOM.x), cos(INSTANCE_CUSTOM.x), 0., 0.), vec4(0., 0., 1., 0.), vec4(0., 0., 0., 1.));
	w = w * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0., 0., 0.), vec4(0., length(MODEL_MATRIX[1].xyz), 0., 0.), vec4(0., 0., length(MODEL_MATRIX[2].xyz), 0.), vec4(0., 0., 0., 1.)); MODELVIEW_MATRIX = VIEW_MATRIX * w; c = COLOR; al = INSTANCE_CUSTOM.y;
}
void fragment() {
	vec2 p = UV * 2. - 1.; if (form == 4) p.y = -p.y; float a = 0., k = 0.; float r = length(p);
	if (form == 0) { a = smoothstep(1., .15, r); k = smoothstep(.5, .1, r); }
	else if (form == 1) { vec2 q = abs(p); float s = pow(q.x, .55) + pow(q.y, .55); a = smoothstep(1.02, .72, s); k = smoothstep(.8, .3, s); }
	else if (form == 2) { float w = (1. - p.y * p.y) * .42; a = smoothstep(w, w - .08, abs(p.x + p.y * p.y * .22)); k = smoothstep(.05, .0, abs(p.x + p.y * p.y * .22)) * .5; }
	else if (form == 3) { float s = abs(p.x) * 2.6 + abs(p.y); a = smoothstep(1., .92, s); k = step(p.x, 0.) * .6; }
	else if (form == 4) { float n = vn(p * 2.5 + vec2(c.a * 7., al * 6.)); float w = mix(.75, .0, smoothstep(-1., 1., p.y)); a = smoothstep(w, w - .25, abs(p.x) + (n - .5) * .5) * smoothstep(-1., -.7, p.y); k = smoothstep(w * .6, 0., abs(p.x) + n * .2) * smoothstep(.4, -.6, p.y); }
	else if (form == 5) { float n = vn(p * 2.2 + c.a * 9.); a = smoothstep(.95, .35, r + (n - .5) * .7) * .7; k = smoothstep(.2, -.6, p.y + n * .4) * -.2; }
	else { a = smoothstep(1., .0, abs(p.x) * 3.) * smoothstep(1., .5, abs(p.y)); k = smoothstep(.12, .0, abs(p.x)); }
	a *= c.a * farbe.a; vec3 f = mix(farbe.rgb * c.rgb, kern.rgb, clamp(k, 0., 1.)) * (form == 5 ? 1. : 1.35); ALBEDO = f * a; ALPHA = a * deck;
}
