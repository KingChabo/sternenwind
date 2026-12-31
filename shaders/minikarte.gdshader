shader_type canvas_item;
uniform sampler2D karte : source_color, filter_linear_mipmap;
uniform sampler2D sperre : filter_linear, repeat_disable, hint_default_transparent;
uniform vec2 mitte = vec2(.5); uniform float weite = .055; uniform float insel = 0.;
void fragment() {
	vec2 p = UV * 2. - 1.; float r = length(p); vec3 c = texture(karte, mitte + p * weite).rgb; vec4 s = texture(sperre, mitte + p * weite); c = mix(c, s.rgb, s.a); c = mix(c, vec3(.62, .82, .98), insel);
	c = mix(c, vec3(.98, .95, .88), smoothstep(.90, .93, r)); c = mix(c, vec3(.86, .70, .40), smoothstep(.925, .935, r) * smoothstep(.965, .955, r));
	COLOR = vec4(c, smoothstep(1., .985, r) * mix(.94, 1., step(.9, r)));
}
