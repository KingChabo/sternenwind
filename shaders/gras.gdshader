shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled, skip_vertex_transform;
#include "res://shaders/boden.gdshaderinc"
uniform float von = 0.; uniform float bis = 30.; uniform float breit = 1.;
varying vec3 col; varying float wk; varying vec3 bn;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; vec2 p = o.xz; float z = h21(p * .731 + 17.3); p += (vec2(h21(p * 1.37), h21(p * 2.11 + 5.)) - .5) * .45; float d = distance(p, kam_pos.xz); vec2 uv = (p / welt_n + .5); vec4 r = textureLod(region_t, uv, 0.); vec2 b = textureLod(boden_t, uv, 0.).rg; float rn = textureLod(rausch_t, p / 31., 0.).r;
	float dicht = b.g * (1. - smoothstep(.25, .6, r.b)) * (1. - r.a * .86) * smoothstep(.16, .40, rn + .16); float g = step(z, dicht) * smoothstep(von - 5., von, d) * smoothstep(bis, bis - bis * .28, d);
	float y = hoehe(p); vec3 v = VERTEX; float t = UV.y; float hw = (.72 + .55 * textureLod(rausch_t, p / 13., 0.).g + .35 * h21(p + 3.)) * (1. + r.g * .45); v.y *= hw; v.xz *= breit;
	vec2 wi = wind_v.xz; float wb = textureLod(rausch_t, p / 38. - wi * TIME * .045, 0.).r; float w = (smoothstep(.30, .75, wb) * .95 + .10 * sin(TIME * 3.4 + z * 40.)) * length(wi); v.xz += normalize(wi + .001) * w * t * t * .15;
	vec2 hv = p - held_pos.xz; float hd = length(hv); float k = smoothstep(.95, .15, hd) * step(abs(y - held_pos.y), 1.2); v.xz += hv / max(hd, .01) * k * t * .30; v.y *= 1. - k * .55;
	v *= g; vec3 wpos = vec3(p.x, y - .02, p.y) + mat3(normalize(MODEL_MATRIX[0].xyz), vec3(0., 1., 0.), normalize(MODEL_MATRIX[2].xyz)) * vec3(v.x, 0., v.z) * 1. + vec3(0., v.y, 0.);
	vec3 n = bodennormale(p); bn = n; VERTEX = (VIEW_MATRIX * vec4(wpos, 1.)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.)).xyz);
	vec3 a = wiese(p, r); vec3 sp = min(a * vec3(1.13, 1.12, 1.02) + vec3(.05, .055, .0), vec3(1.)); sp = mix(sp, vec3(.99, .97, .72), smoothstep(.55, .8, wb) * .20); a = mix(a * vec3(.90, .95, .92), sp, t * t); a *= .95 + .10 * z; col = lin(clamp(a, 0., 1.)); wk = wolkenschatten(p);
}
void fragment() { if (!FRONT_FACING) NORMAL = -NORMAL; ALBEDO = col; EMISSION = col * amb_col * vec3(.94, .98, 1.06); }
void light() { if (LIGHT_IS_DIRECTIONAL) { float nl = dot(NORMAL, LIGHT) * .5 + .5; DIFFUSE_LIGHT += LIGHT_COLOR / PI * smoothstep(.25, .85, nl) * smoothstep(.1, .9, ATTENUATION) * wk; } else DIFFUSE_LIGHT += lampe(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR); }
