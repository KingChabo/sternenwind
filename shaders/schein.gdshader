shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "res://shaders/fx.gdshaderinc"
// glow behind the star: halo, rays, cross shimmer, shock wave
uniform float st = 1.; uniform float strahl = .3; uniform float welle = -1.; uniform float kreuz = 1.;
void vertex() { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0]), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1]), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() {
	vec2 p = UV * 2. - 1.; float r = length(p) + 1e-4; vec2 d = p / r; vec2 a = abs(p); float g = exp(-r * r * 26.) * .9 + exp(-r * 6.) * .42;
	float s = pow(vn(d * 7. + TIME * .22), 3.) * 1.5 + pow(vn(d * 17. - TIME * .3), 4.); g += s * exp(-r * 2.7) * strahl;
	vec2 e = abs(vec2(p.x + p.y, p.x - p.y)) * .7071; g += kreuz * (exp(-a.y * 95.) * exp(-a.x * 4.2) + exp(-a.x * 95.) * exp(-a.y * 4.2) + .45 * (exp(-e.y * 120.) * exp(-e.x * 8.) + exp(-e.x * 120.) * exp(-e.y * 8.)));
	vec3 c = mix(vec3(1.), farbe.rgb, smoothstep(.02, .30, r)) * g; if (welle >= 0.) { float b = .012 + .05 * welle; vec3 w = vec3(exp(-pow((r - welle) / b, 2.)), exp(-pow((r - welle * .975) / b, 2.)), exp(-pow((r - welle * .95) / b, 2.))); c += mix(vec3(1.), farbe.rgb, .5) * w * (1. - welle) * 1.6; }
	ALBEDO = c * st * smoothstep(1., .72, r);
}
