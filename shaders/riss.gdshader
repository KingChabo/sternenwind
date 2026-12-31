shader_type spatial;
// claw rip: opens from top to bottom and fades; fest = teeth that do not run
render_mode unshaded, blend_premul_alpha, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "res://shaders/fx.gdshaderinc"
uniform float t = 0.; uniform float fest = 0.;
void fragment() {
	float d = abs(UV.x - .5) * 2.; float zeig = mix(smoothstep(UV.y - .02, UV.y + .06, t * 3.2), 1., fest); float weg = 1. - smoothstep(.45, 1., t + (1. - UV.y) * .25 * (1. - fest));
	float a = smoothstep(1., mix(.45, .92, fest), d) * zeig * weg; float k = smoothstep(.75, .30, d); ALBEDO = mix(farbe.rgb, kern.rgb, max(k, fest * .55)) * a * 1.35; ALPHA = a * .85; }
