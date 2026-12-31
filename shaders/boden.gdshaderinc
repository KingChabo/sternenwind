// heights, regions and ground colours; ground and grass use the same functions
#include "res://shaders/toon.gdshaderinc"
uniform sampler2D hoehe_t : filter_nearest, repeat_disable;
uniform sampler2D normal_t : filter_linear, repeat_disable;
uniform sampler2D region_t : filter_linear, repeat_disable;
uniform sampler2D boden_t : filter_linear, repeat_disable;
uniform sampler2D rausch_t : filter_linear_mipmap, repeat_enable;
uniform vec3 pal[27];      // 0-14 meadow (3 shades per region), 15-19 path, 20-24 rock, 25 beach, 26 beach of the Ember Waste
float hoehe(vec2 p) { vec2 q = clamp(p + welt_n * .5, vec2(0.), vec2(welt_n - 2.)); ivec2 i = ivec2(q); vec2 f = q - vec2(i); return mix(mix(texelFetch(hoehe_t, i, 0).r, texelFetch(hoehe_t, i + ivec2(1, 0), 0).r, f.x), mix(texelFetch(hoehe_t, i + ivec2(0, 1), 0).r, texelFetch(hoehe_t, i + ivec2(1, 1), 0).r, f.x), f.y); }
vec3 bodennormale(vec2 p) { vec2 n = texture(normal_t, ((p + .5) / welt_n + .5)).rg * 2. - 1.; return vec3(n.x, sqrt(max(.02, 1. - dot(n, n))), n.y); }
// meadow colour (sRGB): three shades per region in large soft patches. r = Rose, Gold, Frost, Ember
vec3 wiese(vec2 p, vec4 r) {
	vec3 a = textureLod(rausch_t, p / 210., 0.).rgb; vec3 b = textureLod(rausch_t, p / 47., 0.).rgb; float u = smoothstep(.36, .66, a.r * .7 + b.g * .3), v = smoothstep(.50, .74, a.g * .65 + b.r * .35); float l = clamp(1. - r.r - r.g - r.b - r.a, 0., 1.);
	vec3 c = l * mix(mix(pal[0], pal[1], u), pal[2], v * .75);
	c += r.r * mix(mix(pal[3], pal[4], u), pal[5], v * .70);
	c += r.g * mix(mix(pal[6], pal[7], u), pal[8], v * .70);
	c += r.b * mix(mix(pal[9], pal[10], u), pal[11], v);
	c += r.a * mix(mix(pal[12], pal[13], u), pal[14], v * .8);
	return c;
}
float wolkenschatten(vec2 p) { return mix(1., smoothstep(.40, .56, texture(rausch_t, p / 1150. + TIME * vec2(.0011, .0004)).r), .48); }
