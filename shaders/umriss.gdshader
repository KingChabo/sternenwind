shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, ambient_light_disabled;
#include "res://shaders/toon.gdshaderinc"
uniform float dicke = 1.0;
uniform float aufloesen = 0.0;
uniform float boe = 0.0;
varying vec3 col;
void vertex() {
	vec3 c = lin(COLOR.rgb); float m = UV2.x; col = (m > .5 && m < 2.5) ? c * vec3(.46, .20, .17) : mix(vec3(dot(c, vec3(.33))), c, 1.35) * vec3(.24, .22, .27);
	if (UV2.x < .5 && UV2.y > .2 && UV2.y < .5) VERTEX += normalize(TANGENT) * flattern(VERTEX, boe, TIME);
	float d = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.)).xyz); float w = clamp(d * .00085, .0007, .012) * dicke * COLOR.a; VERTEX += normalize(TANGENT) * w;
	POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.); POSITION.z -= .00002 * POSITION.w;
}
void fragment() { if (aufloesen > .02) discard; ALBEDO = col * (amb_col + sun_col * .6); }
