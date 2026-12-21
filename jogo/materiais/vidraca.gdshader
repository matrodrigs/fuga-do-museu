shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never, shadows_disabled;

uniform float luz;
varying vec2 ponto;

void vertex() {
	ponto = VERTEX.xy;
}

void fragment() {
	vec3 reflexo = reflect(-normalize(VIEW), normalize(NORMAL));
	float r = ponto.x + 0.42 * ponto.y + 0.214 * reflexo.x - luz;
	float faixa = 0.094 * (1.0 - smoothstep(0.09, 0.24, abs(r)));
	faixa += 0.076 * (1.0 - smoothstep(0.012, 0.047, abs(r + 0.207)));
	faixa += 0.08 * exp(-abs(r + 0.287) * 8.4);
	faixa += 0.059 * exp(-abs(r - 0.34) * 12.0);
	faixa += 0.055 * (1.0 - smoothstep(0.001, 0.017, abs(r + 0.235)));
	float altura = smoothstep(-0.55, 0.5, ponto.y);
	ALBEDO = mix(vec3(0.62, 0.88, 0.97), vec3(1.0, 0.862, 0.55), 0.52 + 0.48 * altura);
	ALPHA = faixa * (0.67 + 1.32 * altura);
}
