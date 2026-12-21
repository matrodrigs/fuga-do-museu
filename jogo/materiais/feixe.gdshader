shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform float foco;
uniform vec3 painel;
uniform mat4 biombo;
uniform vec3 origem;
varying vec3 inicio;
varying vec3 ponto;

void vertex() {
	inicio = (biombo * vec4(origem, 1.0)).xyz;
	ponto = (biombo * MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float fim = 1.0 - smoothstep(0.56, 1.0, UV.x);
	if (painel.x > 0.0 && inicio.z * ponto.z < 0.0) {
		float t = inicio.z / (inicio.z - ponto.z);
		vec2 p = mix(inicio.xy, ponto.xy, t);
		float borda = max(abs(p.x) - painel.x * 0.5, p.y - painel.y);
		fim *= smoothstep(-0.05, 0.04, borda);
	}
	float lateral = pow(max(0.0, sin(UV.y * 3.14159)), 0.42);
	vec3 cor = vec3(1.0, 0.59, 0.18) + vec3(0.0, -0.17, -0.049) * foco;
	ALBEDO = cor * fim * (0.17 + 0.33 * lateral) * (1.0 + 0.24 * foco);
	ALPHA = 1.0;
}
