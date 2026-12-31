shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "res://shaders/fx.gdshaderinc"
uniform float leben = 1.;
void fragment() { float d = abs(UV.x - .5) * 2.; float a = smoothstep(1., .1, d) * leben; float k = smoothstep(.45, .15, d); ALBEDO = mix(farbe.rgb, kern.rgb, k) * a * 1.6; ALPHA = a * .5; }
