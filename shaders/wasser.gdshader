shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_always;
#include "res://shaders/boden.gdshaderinc"
#include "res://shaders/wolken.gdshaderinc"
uniform float see = 0.; uniform vec3 was0 = vec3(.36, .86, .82); uniform vec3 was1 = vec3(.14, .62, .78); uniform vec3 was2 = vec3(.07, .34, .66);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; float d = distance(wp.xz, kam_pos.xz); if (see < .5) wp.y += (sin(wp.x * .11 + TIME * .9) + sin(wp.z * .16 + wp.x * .05 + TIME * 1.2)) * .10 * smoothstep(900., 200., d); VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.)).xyz; }
void fragment() {
	vec2 p = wp.xz; vec3 V = normalize(kam_pos - wp); float dist = distance(kam_pos, wp); bool innen = all(lessThan(abs(p), vec2(welt_n * .5 - 8.))); float t = innen ? wp.y - hoehe(p) : 40.; float nah = smoothstep(420., 40., dist);
	vec2 w1 = texture(rausch_t, p / 17. + TIME * vec2(.013, .009)).rg - .5, w2 = texture(rausch_t, p / 6.1 - TIME * vec2(.021, .014)).gr - .5; vec2 w = (w1 * .75 + w2 * .45) * mix(.35, 1., nah); vec3 n = normalize(vec3(w.x * .34, 1., w.y * .34));
	vec3 fl = was0, mi = was1, ti = was2; vec3 c = mix(lin(fl), lin(mi), smoothstep(.2, 3.2, t)); c = mix(c, lin(ti), smoothstep(2.5, 15., t)); c *= amb_col * 1.05 + sun_col * .72;
	float fr = pow(1. - max(dot(n, V), 0.), 4.); vec3 R = reflect(-V, normalize(vec3(n.x * .6, 1., n.z * .6))); R.y = abs(R.y) + .02; vec3 h = verlauf(R.y); vec4 wo = wolken(normalize(R), TIME); h = mix(h, wo.rgb, wo.a * .85); c = mix(c, h, clamp(fr * .85 + .10, 0., .85));
	// net of light in the shallows, foam at the shore
	float ca = 1. - abs(texture(rausch_t, p / 5.3 + w1 * .3 + TIME * .012).r - texture(rausch_t, p / 4.7 - TIME * .015).g) * 9.; c += sun_col * .30 * smoothstep(.45, .95, ca) * smoothstep(3.2, .4, t) * nah;
	float ph = t * 2.6 - TIME * .55 + texture(rausch_t, p / 21.).r * 5.; float sr = smoothstep(.93, .985, sin(ph) * .5 + .5) * smoothstep(1.1, .35, t); float sch = max(smoothstep(.20, .10, t + (texture(rausch_t, p / 3.1 + TIME * .02).g - .5) * .40), sr * .6) * mix(.25, 1., nah); c = mix(c, amb_col * 1.1 + sun_col * .9, sch * .92);
	vec3 H = normalize(V + sun_dir); float gl = step(.62, texture(rausch_t, p / 2.3 + TIME * .05).g) * pow(max(dot(normalize(vec3(w.x * .9, 1., w.y * .9)), H), 0.), 180.); c += sun_col * gl * 3.;
	ALBEDO = c; ALPHA = clamp(max(smoothstep(.0, 1.7, t) * .55 + .34 + fr * .4, sch), 0., 1.) * smoothstep(-.02, .06, t);
}
