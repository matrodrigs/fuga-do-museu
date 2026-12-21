shader_type spatial;
render_mode diffuse_toon, specular_schlick_ggx;
uniform float instante;
float faixa(float d, float r) {
	return 1.0 - smoothstep(r, r + max(0.0001, fwidth(d)), abs(d));
}
void fragment() {
	vec2 p = (UV - 0.5) * vec2(19.0, 10.955) + vec2(0.0, 2.5);
	vec2 q = mat2(vec2(0.781, 0.781), vec2(-0.781, 0.781)) * p;
	vec2 g = fract(q) - 0.5;
	float nuvem = sin(sin(q.y * 13.0 - 3.4 * sin(q.x * 5.23 + q.y * 4.7)) + 7.6 * sin(p.x * 3.77 + p.y * 9.11));
	float onda = 0.5 + 0.5 * cos(sin(6.2 * q.x - 5.71 * nuvem) + q.x * 3.4 + q.y * 24.1);
	float tinta = mod(floor(q.x) + floor(q.y), 2.0);
	vec3 c = mix(vec3(0.031, 0.107, 0.13), vec3(0.05, 0.175, 0.195), tinta);
	c *= 0.91 + 0.12 * onda + 0.059 * nuvem;
	c *= 1.0 - 0.73 * smoothstep(0.484, 0.501, max(abs(g.x), abs(g.y)));
	float d = abs(p.y + 2.18);
	float f = faixa(d - 0.044, 0.012) + faixa(d - 0.13, 0.005);
	c = mix(c, vec3(0.58, 0.38, 0.13), clamp(f, 0.0, 1.0));
	float b = pow(max(0.0, 1.0 - abs(p.x - 1.97 - 0.08 * onda) * 0.53), 1.9);
	float r = 0.5 + 0.5 * sin(p.y * 228.0 + 13.0 * sin(q.x * 15.0 + p.y * 46.0 + instante * 0.44));
	ALBEDO = c;
	ROUGHNESS = 0.277 + 0.08 * onda;
	SPECULAR = 0.72;
	EMISSION = c * 0.176 + b * r * vec3(0.162, 0.101, 0.055);
}
