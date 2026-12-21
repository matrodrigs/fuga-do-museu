shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;
uniform sampler2D tela : source_color, filter_linear_mipmap, repeat_disable;
uniform float tempo;
uniform float intensidade = 1.0;
void fragment() {
	vec2 uv = UV;
	vec3 cor = texture(tela, uv).rgb;
	float w = smoothstep(0.53, 0.77, uv.y) * (1.0 - smoothstep(0.74, 0.845, uv.y));
	float v = 0.5 + 0.5 * cos(1300.0 * uv.y + 3.0 * tempo + 43.0 * sin(20.0 * uv.x + uv.y * 163.0 + tempo * 0.35));
	float r = pow(max(0.0, 1.0 - abs(uv.x - 0.705) * 8.0), 1.34);
	cor += w * r * v * 0.20 * vec3(1.0, 0.73, 0.28);
	float estrelas = smoothstep(0.47, 0.79, cor.r) *
	                 smoothstep(0.102, 0.113, length((uv - vec2(0.703, 0.268)) * vec2(1.778, 1.0))) *
	                 (1.0 - smoothstep(0.12, 0.41, uv.y));
	cor += estrelas * 0.096 * sin(UV.x * 280.0 + UV.y * 410.0 + tempo * 2.4);
	ALBEDO = cor * intensidade;
}
