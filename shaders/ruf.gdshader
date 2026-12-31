shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "res://shaders/fx.gdshaderinc"
// star nebula: background for the reveal and the Star Call page
uniform float t = 1.; uniform float deck = 1.; uniform vec4 farbe2 : source_color = vec4(.1, .12, .4, 1.); uniform vec2 fokus = vec2(0.); uniform float zacken = 4.; uniform float licht = 1.;
vec3 ton(float g) { return mix(mix(vec3(.08, .20, .75), vec3(.36, .13, .72), step(.6, farbe.r)), farbe.rgb, smoothstep(.02, .42, g)) * g; }   // weak light turns violet instead of brown
float fb(vec2 p) { return .52 * vn(p) + .26 * vn(p * 2.1 + 3.) + .13 * vn(p * 4.3 + 7.) + .07 * vn(p * 8.9 + 1.); }
float zack(vec2 p, float R, float i, float n, float w) { float s = 6.28318 / n; float a = mod(atan(p.y, p.x) + w + s * .5, s) - s * .5; vec2 q = length(p) * vec2(cos(a), abs(sin(a))); vec2 A = vec2(R, 0.), B = i * vec2(cos(s * .5), sin(s * .5)); vec2 u = B - A; return length(q - A - u * clamp(dot(q - A, u) / dot(u, u), 0., 1.)); }
void fragment() {
	vec2 p = (UV * 2. - 1.) * vec2(1.78, -1.); vec2 q = p - fokus; float r = length(q) + 1e-4; vec2 d = q / r;
	vec2 v = p * 1.5 + TIME * vec2(.012, .006); float n1 = fb(v + fb(v * 1.6 + 5.) * 1.5); float n2 = fb(p * 2.6 + n1 * 2.4 - TIME * .02);
	float x1 = smoothstep(.38, .78, n1), x2 = smoothstep(.42, .82, n2) * exp(-r * .95); vec3 c = vec3(.012, .016, .060) + mix(vec3(.10, .07, .42), farbe2.rgb * .55, x1) * .62 * x1 + mix(vec3(.30, .10, .62), farbe.rgb, smoothstep(.15, .75, x2)) * .70 * x2;
	c += (ton(exp(-r * r * 2.4) * .50) + mix(farbe.rgb, vec3(1.), .6) * exp(-r * r * 9.) * .34) * licht; c *= 1. - .55 * smoothstep(.55, .30, n2) * smoothstep(.1, .8, r);
	c += ton((pow(vn(d * 6. + TIME * .06), 4.) * 1.1 + pow(vn(d * 15. - TIME * .08), 6.)) * exp(-r * 1.15) * 1.25) * t * licht;
	for (int i = 0; i < 3; i++) { float k = float(i); vec2 g = p * (9. + k * 9.) + k * 7.3 + TIME * .02 * (k + 1.); vec2 z = floor(g); vec2 f = fract(g) - .5; float h = h21(z + k * 17.); vec2 o = abs(f - (vec2(h21(z + 3.), h21(z + 7.)) - .5) * .7); float s = exp(-(o.x * o.x + o.y * o.y) * 260.) + .55 * (exp(-o.y * 70.) * exp(-o.x * 11.) + exp(-o.x * 70.) * exp(-o.y * 11.)) * step(.93, h); c += mix(farbe.rgb, vec3(1.), .75) * s * step(.66, h) * (.55 + .45 * sin(TIME * (1.5 + h * 3.) + h * 40.)); }
	float w = TIME * .018; float l = .0022 / (zack(q, 1.02 * t, .30 * t, zacken, w) + .0022) * .55 + .0016 / (zack(q, .80 * t, .235 * t, zacken, w) + .0016) * .35 + .0016 / (zack(q, .62 * t, .30 * t, zacken, w + 3.14159 / zacken) + .0016) * .30;
	float a = atan(q.y, q.x); l += smoothstep(.0035, 0., abs(r - .715 * t)) * step(.35, fract(a * 5.73 + TIME * .05)) * .30; c += mix(farbe.rgb, vec3(1.), .55) * l * t * .85;
	ALBEDO = c * (1. - .35 * smoothstep(1.1, 2.1, length(p))); ALPHA = deck;
}
