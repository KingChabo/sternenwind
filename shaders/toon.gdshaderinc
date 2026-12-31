// shared anime light: bright tone = sun + sky, shadow = sky only, with a clear edge
global uniform vec3 sun_col;
global uniform vec3 amb_col;
global uniform vec3 sun_dir;
global uniform vec3 wind_v;
global uniform vec3 held_pos;
global uniform vec3 kam_pos;
global uniform float nacht;
global uniform float welt_n;      // edge length of the map in m
global uniform vec3 fern_col;
global uniform float sicht;
vec3 lin(vec3 c) { return mix(c / 12.92, pow((c + .055) / 1.055, vec3(2.4)), step(.04045, c)); }
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y); }
// point lights in soft steps
vec3 lampe(vec3 n, vec3 l, float att, vec3 col) { float k = dot(n, l) * .5 + .5; return col / PI * att * smoothstep(.25, .7, k); }

float flattern(vec3 p, float b, float t) { return b * (.0022 * sin(p.y * 46. + p.x * 21. - t * 17.) + .0016 * sin(p.y * 83. - p.z * 37. - t * 27.) + .0016); }
