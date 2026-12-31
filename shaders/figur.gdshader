shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_back, depth_draw_opaque;
#include "res://shaders/toon.gdshaderinc"
uniform sampler2D gesicht : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 augen = vec4(.0365, .0860, .0285, .1165); // x, y eye, y mouth, y brow
uniform float gr = 1.14;      // eye size
uniform float lid = 0.0;      // picture 0 open 1 half 2 closed 3 smiling
uniform float mund = 0.0;
uniform float braue = 0.0;
uniform vec2 blick = vec2(0.0);
uniform float im_schatten = 0.0;
uniform float rot = 0.0;      // blush
uniform float fein = 0.0;     // 1: nose line and highlights (new heads)
uniform float zwinkern = 0.0; // 1 right eye closed, -1 left
uniform vec4 toenung : source_color = vec4(1, 1, 1, 0);  // colour of the world on enemies
uniform vec4 treffer : source_color = vec4(1, 1, 1, 0);  // flash when hit / element
uniform vec4 leucht : source_color = vec4(1.0);
uniform float aufloesen = 0.0;
uniform sampler2D pony : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D stoff : source_color, filter_linear_mipmap_anisotropic, hint_default_transparent;
uniform sampler2D stoffm : filter_linear_mipmap_anisotropic, hint_default_black;
varying vec3 col;
varying float mat;
varying vec3 opos;
uniform float boe = 0.0;      // wind in loose cloth
void vertex() { col = lin(COLOR.rgb); mat = UV2.x; opos = VERTEX; if (UV2.x < .5 && UV2.y > .2 && UV2.y < .5) VERTEX += NORMAL * flattern(VERTEX, boe, TIME); }
vec4 ueber(vec4 a, vec4 b) { return vec4(mix(a.rgb, b.rgb, b.a), max(a.a, b.a)); }
void fragment() {
	vec3 a = max(col, vec3(0.)); float m = floor(mat + .5); float ein = 0.0;
	if (m == 2.0) {
		vec2 f = UV; vec2 dx = dFdx(f), dy = dFdy(f); float s = f.x < 0. ? -1. : 1.;
		vec3 sk = a; vec3 skd = a * vec3(.90, .66, .64);
		float w = length((vec2(abs(f.x) - .048, f.y - .0560)) / vec2(.019, .0115)); a = mix(a, a * vec3(1.0, .72, .70), smoothstep(1.0, .1, w) * (.42 + rot * .5));
		float n = length((f - vec2(.0012, .0515)) / vec2(.0024, .0013)); a = mix(a, skd * .92, smoothstep(1.1, .5, n) * .75 * (1. - fein));
		if (fein > .5) {
			vec2 q = (f - vec2(.0034 + .0016 * sin((f.y - .0475) * 330.), .0525)); float li = smoothstep(.00085, .00050, abs(q.x)) * smoothstep(.0052, .0034, abs(q.y)); a = mix(a, vec3(.34, .07, .09), li * .85);
			a = mix(a, vec3(1., .99, .97), smoothstep(1.15, .75, length((f - vec2(-.0004, .0600)) / vec2(.0021, .0032))) * .85);
			a = mix(a, vec3(1., .97, .94), smoothstep(1.15, .8, length((vec2(abs(f.x) - .0555, f.y - .0630)) / vec2(.0018, .0012))) * .8);
		}
		float pk = texture(pony, vec2(f.x + .1, .2 - f.y) / .2).r; a = mix(a, a * vec3(.90, .70, .74), smoothstep(.35, .65, pk) * .9);
		a = mix(a, a * vec3(.93, .75, .74), smoothstep(.014, -.002, f.y) * .5);
		vec2 g = vec2(dx.x * s, -dx.y) / (.24 * gr), h = vec2(dy.x * s, -dy.y) / (.24 * gr);
		vec2 e = vec2(abs(f.x) - augen.x, augen.y - f.y) / (.060 * gr) + .5;
		if (all(greaterThan(e, vec2(.02))) && all(lessThan(e, vec2(.98)))) {
			float fr = zwinkern * s > .5 ? 3. : floor(lid + .5);
			vec4 w0 = textureGrad(gesicht, (e + vec2(fr, 0.)) * .25, g, h); vec4 lash = textureGrad(gesicht, (e + vec2(fr, 1.)) * .25, g, h);
			vec2 ei = e - vec2(blick.x * s, blick.y) + vec2(0., .012); vec4 ir = vec4(0.); if (all(greaterThan(ei, vec2(.02))) && all(lessThan(ei, vec2(.98)))) ir = textureGrad(gesicht, (ei + vec2(0., 2.)) * .25, g, h);
			vec2 eg = vec2(s > 0. ? ei.x : 1. - ei.x, ei.y); vec4 gl = textureGrad(gesicht, (eg + vec2(1., 2.)) * .25, g, h);
			vec3 au = mix(w0.rgb, ir.rgb, ir.a); au = mix(au, au * vec3(.72, .72, .82), smoothstep(.40, .24, e.y) * .8); au = mix(au, vec3(1.), gl.a * step(fr, 2.));
			a = mix(a, au, w0.a); a = mix(a, lash.rgb, lash.a); ein = w0.a * (.10 + gl.a * .35 + ir.a * .10);
		}
		vec2 b = vec2(abs(f.x) - augen.x - .001, augen.w - f.y) / .060 + .5;
		if (all(greaterThan(b, vec2(.02))) && all(lessThan(b, vec2(.98)))) { vec4 q = textureGrad(gesicht, (b + vec2(floor(braue + .5), 3.)) * .25, g, h); a = mix(a, q.rgb, q.a * .95); }
		vec2 mm = vec2(f.x, augen.z - f.y) / .050 + .5;
		if (all(greaterThan(mm, vec2(.02))) && all(lessThan(mm, vec2(.98)))) { float k = floor(mund + .5); vec4 q = textureGrad(gesicht, .5 + (mm + vec2(mod(k, 4.), floor(k / 4.))) * .125, vec2(dx.x, -dx.y) * 2.5, vec2(dy.x, -dy.y) * 2.5); a = mix(a, q.rgb, q.a); }
	}
	if (m != 2.0 && m != 3.0) {
		if (UV2.y > .5) { vec4 q = texture(stoff, UV); vec3 k = texture(stoffm, UV).rgb; a = a * (1. - q.a) + q.rgb; a *= mix(vec3(1.), vec3(.68, .69, .84), smoothstep(.2, .6, k.g) * .8); if (k.r > .5) m = 4.0; ein += k.b * 1.5; }
		else if (UV2.y > .2 && m == 0.0 && UV.y > 2.) a *= mix(vec3(1.), vec3(.83, .83, .89), smoothstep(.550, .572, UV.x)) * mix(vec3(1.), vec3(.88, .88, .92), smoothstep(.68, .71, UV.x));
		else if (UV2.y > .2 && m == 0.0) { float w = UV.x + .35 * vn(vec2(UV.x * 1.3, UV.y * 2.2)); float k = 1. - abs(vn(vec2(w * 2.1, UV.y * .55 + 3.)) * 2. - 1.); k *= smoothstep(1.15, .1, UV.y); a *= mix(vec3(1.), vec3(.74, .75, .87), smoothstep(.70, .76, k)); }
	}
	vec3 N = normalize(NORMAL); vec3 L = normalize((VIEW_MATRIX * vec4(sun_dir, 0.)).xyz); float nl = dot(N, L) * .5 + .5; float nv = clamp(dot(N, VIEW), 0., 1.);
	if (m == 3.0) {   // band of shine in the hair
		float se = UV2.y * 57.; float el = UV.y * 90. - (UV.x - .5) * (UV.x - .5) * 22. + (normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.)).xyz).y) * 16. + (vn(vec2(UV.x * 7. + se, 1.)) - .5) * 7.;
		float faser = vn(vec2(UV.x * 5. + se, UV.y * 1.2)); a *= mix(vec3(1.), pow(a, vec3(.35)) * .93, smoothstep(.66, .70, faser) * .55);
		float za = abs(fract(UV.x * 2.5 + se) - .5) * 2.; float zb = abs(fract(UV.x * 4.1 + se * 1.7) - .5) * 2.; float hw = .7 + .6 * vn(vec2(se, 3.)); float r = smoothstep(0., 1.2, el - (46. - 13. * hw * za)) * smoothstep(0., 1.2, (52. + 5. * hw * zb) - el) * smoothstep(.30, .55, nv) * smoothstep(.46, .56, nl); a = mix(a, min(a * mix(vec3(1.28, 1.34, 1.24), vec3(1.20, 1.95, 1.10), smoothstep(.25, .45, a.r - a.b)) + (fein > .5 ? vec3(.085, .085, .100) : vec3(.11, .10, .05)), vec3(1.)), r * .9);
		a *= mix(pow(a, vec3(.4)) * .92, vec3(1.), smoothstep(.0, .10, UV.x) * smoothstep(1., .90, UV.x));
	}
	if (m == 4.0) {   // metal: two hard bands of shine
		vec3 r = reflect(-VIEW, N); float q = r.y * .5 + .5 + r.x * .18; float g = smoothstep(.50, .56, q) * smoothstep(.80, .74, q) + smoothstep(.86, .90, q) * .7; a = a * mix(.62, 1.05, smoothstep(.2, .75, q)) + vec3(1., .93, .78) * g * .42 * a;
	}
	if (m == 5.0) { vec3 H = normalize(L + VIEW); a += vec3(.16) * smoothstep(.955, .975, dot(N, H)) * step(.5, nl); }
	if (m == 6.0) { a = mix(a, a * leucht.rgb, leucht.a * 0.); ein = 1.6 + .5 * sin(TIME * 2.6); }
	if (toenung.a > 0.) a = mix(a, dot(a, vec3(.32, .52, .16)) * 1.5 * toenung.rgb, toenung.a);
	if (aufloesen > 0.) { float n = vn(opos.xy * 38. + opos.z * 21.) * .7 + vn(opos.zy * 90.) * .3; float d = n - aufloesen * 1.15 + .08; if (d < 0.) discard; ein += smoothstep(.09, .0, d) * 4.; a = mix(a, treffer.rgb, smoothstep(.09, .0, d)); }
	vec3 sch = m == 1.0 || m == 2.0 ? vec3(1.18, .93, .90) : m == 3.0 ? vec3(.94, .95, 1.06) : vec3(.96, .95, 1.05);
	ALBEDO = a; vec3 em = a * amb_col * sch + a * ein;
	float rim = smoothstep(.60, .74, 1. - nv) * smoothstep(.35, .75, nl) * (m == 2.0 ? .35 : 1.); em += (a * .55 + .10) * sun_col * rim * .42;
	em = mix(em, treffer.rgb * 1.2, treffer.a * (.35 + .65 * smoothstep(.2, .9, 1. - nv)));
	EMISSION = em; ROUGHNESS = m == 1.0 || m == 2.0 ? .06 : .035;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float nl = dot(NORMAL, LIGHT) * .5 + .5; float at = mat > 1.5 && mat < 2.5 ? 1. - im_schatten : smoothstep(.25, .75, ATTENUATION);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * smoothstep(.485 - ROUGHNESS, .485 + ROUGHNESS, nl) * at;
	} else DIFFUSE_LIGHT += lampe(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR);
}
