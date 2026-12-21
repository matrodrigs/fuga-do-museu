shader_type spatial;

uniform float instante;
varying vec2 posicao;

void vertex() {
	posicao = VERTEX.xz * 2.0;
}

void fragment() {
	vec2 p = posicao;
	float d = length(p);
	float t = instante * 0.86;
	float onda = 0.45 * sin(13.0 * p.y + t) + 0.32 * cos(7.4 * p.x + 3.7 * p.y + t);
	float arco = sin(length(p - vec2(0.21, -0.18)) * 33.0 - t * 3.0 + onda);
	float luz = sin(47.0 * p.y + t + 9.5 * onda + 0.51 * arco);
	float reflexo = pow(max(0.0, luz), 2.0) * pow(0.5 + 0.5 * sin(p.x * 13.0 + onda), 3.0);
	float borda = smoothstep(0.84, 1.0, d);
	vec3 mar = mix(vec3(0.015, 0.103, 0.135), vec3(0.028, 0.27, 0.27), 0.42 + 0.33 * onda + 0.19 * arco);
	mar += vec3(0.37, 0.48, 0.39) * reflexo * 0.73;
	mar += vec3(0.38, 0.34, 0.17) * borda * (0.37 + 0.38 * arco);
	ALBEDO = mar * 0.78;
	EMISSION = mar * 0.49;
	ROUGHNESS = 0.28;
	SPECULAR = 0.38;
}
