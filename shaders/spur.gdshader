shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "res://shaders/fx.gdshaderinc"
uniform float leben = 1.;
void fragment() { // UV.x age 0 new 1 old, UV.y 0 grip 1 tip
	float n = vn(vec2(UV.x * 3. - TIME * 2., UV.y * 14.)); float a = smoothstep(1., .25, UV.x + (n - .5) * .5) * smoothstep(.05, .75, UV.y + (n - .5) * .3) * leben; float k = smoothstep(.80, .98, UV.y) + smoothstep(.35, .0, UV.x) * smoothstep(.45, .9, UV.y) * .8; a = min(1., a * (.45 + k)); ALBEDO = mix(farbe.rgb, kern.rgb, clamp(k, 0., 1.)) * a * 1.25; ALPHA = a * .6;
}
