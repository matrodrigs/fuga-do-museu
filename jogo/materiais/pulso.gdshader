shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 cor : source_color;
uniform float duracao;
uniform float tempo;

void fragment() {
	float t = tempo - UV.x * duracao;
	float r = abs(UV.y);
	float cauda = smoothstep(-0.022, 0.012, t) * (1.0 - smoothstep(0.023, 0.31, t));
	float cabeca = 1.0 - smoothstep(0.0, 0.034, abs(t));
	float fio = 1.0 - smoothstep(0.036, 0.16, r);
	float friso = 1.0 - smoothstep(0.022, 0.09, abs(r - 0.32));
	float brilho = (1.0 - r) * (1.0 - r);
	ALBEDO = cor.rgb * (0.46 * brilho + 0.72 * fio + 0.28 * friso) * cauda +
	         vec3(1.0, 0.86, 0.57) * cabeca * (0.61 * brilho + 0.71 * fio);
	ALPHA = 1.0;
}
