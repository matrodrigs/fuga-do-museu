shader_type canvas_item;
uniform sampler2D tela : hint_screen_texture, repeat_disable, filter_linear;
uniform float rebobinar : hint_range(0.0, 1.0) = 0.0;

float grao(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

void fragment() {
	vec2 p = SCREEN_UV - 0.5;
	vec3 c = texture(tela, SCREEN_UV).rgb;
	if (rebobinar > 0.0) {
		float borda = smoothstep(0.028, 0.46, dot(p, p));
		float l = dot(c, vec3(0.299, 0.587, 0.114));
		vec3 tinta = mix(vec3(0.031, 0.16, 0.19), vec3(0.99, 0.89, 0.65), l);
		c = mix(c, tinta, 0.54 * rebobinar);
		c *= 1.0 - 0.45 * borda * rebobinar;
	}
	float mancha = grao(floor(FRAGCOORD.xy));
	float vinheta = smoothstep(0.06, 0.51, dot(p, p));
	c *= 1.0 - 0.40 * vinheta;
	c += (mancha - 0.5) * 0.045;
	COLOR = vec4(c, 1.0);
}
