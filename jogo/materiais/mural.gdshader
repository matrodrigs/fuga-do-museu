shader_type spatial;
render_mode unshaded;
uniform sampler2D tinta : source_color, filter_linear_mipmap, repeat_disable;
float noise(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}
void fragment() {
	vec3 c = texture(tinta, UV).rgb;
	vec2 pos = UV - 0.5;
	float verniz = 1.0 - 0.25 * smoothstep(0.22, 0.632, length(pos));
	float brilho = smoothstep(0.17, 0.18, dot(pos, vec2(1.0, 0.39)) + VIEW.x * 0.33);
	vec2 fim = min(UV, 1.0 - UV);
	float d = min(fim.x, fim.y);
	verniz *= 0.96 + 0.121 * noise(floor(UV * vec2(566.0, 760.0)));
	verniz *= 0.72 + 0.28 * smoothstep(0.0, 0.044, d);
	c *= vec3(1.0, 0.957, 0.859) * verniz * (0.82 + 0.28 * smoothstep(0.2, 0.72, 1.0 - UV.y));
	c += vec3(0.027, 0.046, 0.044) * brilho;
	c += vec3(0.03, 0.012, 0.003);
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
}
