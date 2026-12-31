shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
// surface of the world gates: a swirl of stars in the colour of the other world; an = 0 asleep
uniform vec4 farbe : source_color = vec4(1.); uniform vec4 kern : source_color = vec4(1.); uniform float an = 1.;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 p = UV * 2. - 1.; float r = length(p); if (r > 1.) discard; float w = atan(p.y, p.x); float t = TIME * .35;
	float sp = w + log(r + .08) * 2.6 + t * 1.6; vec2 q = vec2(cos(sp), sin(sp)) * r; float n = vn(q * 3.2 + t) * .6 + vn(q * 7.5 - t * 1.4) * .3 + vn(q * 15.) * .1; float arm = .5 + .5 * sin(sp * 3. + n * 4.);
	vec3 tief = farbe.rgb * .10 + vec3(.01, .01, .04); vec3 c = mix(tief, farbe.rgb, smoothstep(.35, .85, n * .7 + arm * .35) * smoothstep(1.05, .2, r)); c += kern.rgb * pow(max(1. - r, 0.), 3.) * 1.1;
	vec2 g = q * 11.; vec2 id = floor(g); float z = h21(id); float st = smoothstep(.34, .0, length(fract(g) - .5)) * step(.86, z) * (.5 + .5 * sin(TIME * 3. + z * 60.)); c += st * 1.6;
	float rand = smoothstep(.80, 1., r); c = mix(c, kern.rgb * 1.25, rand * rand); vec3 aus = mix(vec3(.16, .17, .28), vec3(.30, .32, .46), n) + smoothstep(.03, .0, abs(r - .62)) * .12;
	ALBEDO = mix(aus, c, an); ALPHA = mix(.72, .96, an) * smoothstep(1., .985, r);
}
