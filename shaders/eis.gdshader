shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;
#include "res://shaders/fx.gdshaderinc"
varying vec3 lo; varying vec3 wp;
void vertex() { lo = VERTEX; wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX))); n *= sign(dot(n, VIEW)); vec3 wn = (INV_VIEW_MATRIX * vec4(n, 0.)).xyz; float h = clamp(lo.y / 1.5, 0., 1.); float l = dot(wn, normalize(vec3(-.45, .55, .70))) * .5 + .5;
	vec3 tief = vec3(.10, .32, .78), mitte = vec3(.30, .68, 1.), hell = vec3(.82, .97, 1.); vec3 c = mix(tief, mitte, smoothstep(.30, .75, l + h * .15)); c = mix(c, hell, smoothstep(.82, 1.05, l + h * .15));
	float s = vn(vec2(lo.x * 9. + lo.z * 7., lo.y * 3. - lo.x * 5.)); c = mix(c, hell, smoothstep(.60, .66, s) * .45); float fr = pow(1. - abs(dot(n, normalize(VIEW))), 2.5); c += vec3(.55, .80, 1.) * fr * .6; c += vec3(.7, .9, 1.) * smoothstep(.75, 1., h) * .35; ALBEDO = c;
}
