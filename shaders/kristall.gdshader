shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "res://shaders/fx.gdshaderinc"
// crystal star made of single shards: riss 0..1 opens glowing joints, platz = seconds since it burst
uniform vec4 tief : source_color = vec4(.1, .16, .55, 1.); uniform float riss = 0.; uniform float platz = 0.; uniform float kraft = 1.; uniform float hell = 1.; uniform float weiss = 0.; uniform float bleib = 2.2;
varying vec3 o; varying float in_; varying float h; varying vec3 kn;
mat3 drehe(vec3 a, float w) { float c = cos(w), s = sin(w), k = 1. - c; return mat3(vec3(c + a.x * a.x * k, a.y * a.x * k + a.z * s, a.z * a.x * k - a.y * s), vec3(a.x * a.y * k - a.z * s, c + a.y * a.y * k, a.z * a.y * k + a.x * s), vec3(a.x * a.z * k + a.y * s, a.y * a.z * k - a.x * s, c + a.z * a.z * k)); }
void vertex() {
	vec3 c = CUSTOM0.xyz; h = CUSTOM0.w; o = VERTEX; in_ = UV2.x; kn = COLOR.rgb; float e = (1. - exp(-3.4 * platz)) / 3.4 + platz * .035;
	vec3 r = normalize(c + (CUSTOM1.xyz * .35 + vec3(0., 0., .22)) * length(c) + 1e-4); mat3 R = drehe(normalize(CUSTOM1.xyz), (CUSTOM1.w * 14. * e + sin(TIME * 31. + h * 60.) * .035 * riss * step(platz, 0.)));
	float s = platz > 0. ? (1. - smoothstep(bleib * (.45 + .4 * h), bleib * (.75 + .5 * h), platz)) * mix(1., .72, smoothstep(0., .5, platz)) : 1.;
	VERTEX = c * (1. + riss * (.05 + .13 * h)) + r * mix(3.4, 12.5, h * h) * kraft * e + R * (VERTEX - c) * s; NORMAL = R * NORMAL;
}
void fragment() {
	vec3 n = normalize(NORMAL); if (dot(n, VIEW) < 0.) n = -n; vec3 l = normalize(vec3(-.45, .75, .55)); float d = dot(n, l) * .5 + .5; float gl = riss * exp(-platz * 3.2); vec3 r = reflect(-VIEW, n);
	vec3 c = mix(tief.rgb, farbe.rgb, smoothstep(.22, .68, d)); c = mix(c, mix(farbe.rgb, vec3(1.), .72), smoothstep(.66, .93, d));
	float band = smoothstep(.10, .16, fract(r.y * 1.3 + r.x * .8 + .2)) * smoothstep(.34, .28, fract(r.y * 1.3 + r.x * .8 + .2)); c += mix(farbe.rgb, vec3(1.), .6) * band * .30;
	float f = vn(o.xy * 9. + o.z * 5.) * .6 + vn(o.yx * 23.) * .4; c += farbe.rgb * smoothstep(.62, .9, f) * .35;                     // inclusions
	c += vec3(1.) * step(.985, h21(floor(o.xy * 46.) + floor(o.z * 30.))) * (.4 + .6 * sin(TIME * 5. + h * 50. + o.x * 40.)) * .8;    // glitter
	float k = min(kn.x, min(kn.y, kn.z)); float w = fwidth(k) * 1.4 + .012; c = mix(c, vec3(1.), smoothstep(w, 0., k) * .75);         // bright edges
	float sp = abs(vn(o.xy * 5.5 + 3.) - .5) + abs(vn(o.yx * 13. + o.z * 4.) - .5) * .25; c += mix(farbe.rgb, vec3(1.), .7) * smoothstep(.10 * gl, .0, sp) * gl * 2.6;
	c = mix(c, mix(farbe.rgb, vec3(1.), .55) * (1.5 + 1.8 * gl), in_ * .85 * mix(1., .18, smoothstep(.05, .6, platz)));
	ALBEDO = mix(c * hell, vec3(1.6), weiss);
}
