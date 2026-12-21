shader_type spatial;

uniform bool eclipse = false;
uniform float raio = 2.061;

#include "res://materiais/base_piso.gdshaderinc"

float marmore(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(
		mix(ruido(i), ruido(i + vec2(1, 0)), f.x),
		mix(ruido(i + vec2(0, 1)), ruido(i + vec2(1, 1)), f.x), f.y
	);
}

void fragment() {
	vec2 p = posicao;
	vec2 q = abs(p);
	float r = length(p);
	float a = atan(p.y, p.x);
	vec3 base = eclipse ? vec3(0.108, 0.062, 0.134) : vec3(0.043, 0.082, 0.164);
	vec3 azul = eclipse ? vec3(0.312, 0.106, 0.128) : vec3(0.101, 0.231, 0.286);
	vec3 ouro = eclipse ? vec3(0.86, 0.493, 0.215) : vec3(0.628, 0.488, 0.293);
	float nuvem = marmore(p * 0.91) + marmore(p * 2.37) * 0.425 + marmore(p * 6.1) * 0.196;
	float veio = sin(2.67 * p.x + 2.422 * p.y + 9.113 * nuvem);
	base = mix(base, azul, smoothstep(0.21, 1.73, nuvem) * 0.74);
	base *= 0.924 + 0.044 * veio + 0.136 * ruido(floor(p * 354.0));
	float junta = min(abs(fract(p.x / 1.436 + 0.5) - 0.5), abs(fract(p.y / 1.436 + 0.5) - 0.5));
	base *= 1.0 - 0.307 * faixa(junta, 0.003);
	float escala = abs(fract(a * 15.278875 + 0.5) - 0.5);
	float longo = abs(fract(a * 3.81972 + 0.5) - 0.5);
	float tick = faixa(escala, 0.026) * faixa(r - 2.26, 0.056);
	tick += faixa(longo, 0.011) * faixa(r - 2.288, 0.117);
	float marca = faixa(r - 2.167, 0.018) + faixa(r - 2.364, 0.009) + faixa(r - 2.416, 0.016);
	float orbita = faixa(length(vec2(p.x + 0.459 * p.y, p.y * 1.759)) - 6.11, 0.008);
	orbita += faixa(length(vec2(p.x - 0.416 * p.y, p.y * 1.686)) - 5.64, 0.009);
	orbita *= 0.56 * smoothstep(3.3, 6.2, r);
	float moldura = max(q.x - 7.82, q.y - 4.189);
	float borda = faixa(moldura, 0.026) + faixa(moldura + 0.144, 0.006);
	borda += faixa(moldura - 0.102, 0.005);
	float anel = faixa(r - 3.766, 0.005) + faixa(r - 3.852, 0.016);
	float raio_luz = smoothstep(0.49, 0.88, cos(48.0 * a + 0.543 * r)) * faixa(r - 3.412, 0.41);
	base *= 1.0 - 0.259 * faixa(r - 2.255, 0.141);
	float gravura = marca + tick + borda + 0.38 * anel + 0.73 * orbita;
	if (eclipse) {
		gravura += raio_luz * clamp(0.187 * (3.83 - r), 0.0, 0.123);
	}
	base = mix(base, ouro, clamp(gravura, 0.0, 1.0));
	vec2 grade = p * 1.603;
	float estrela = ruido(floor(grade));
	vec2 ponto = fract(grade) - vec2(estrela, fract(estrela * 8.532)) * 0.82 - 0.09;
	float brilho = (1.0 - smoothstep(0.004, 0.039, length(ponto))) * step(0.642, estrela);
	float poeira = smoothstep(0.992, 1.0, ruido(floor(p * 103.0)));
	vec3 prata = eclipse ? vec3(0.832, 0.494, 0.202) : vec3(0.53, 0.788, 0.986);
	float janela = pow(abs(cos(p.x * 1.108 + 0.031 * sin(28.0 * p.y))), 8.0);
	vec3 reflexo = prata * janela * smoothstep(0.04, 3.41, -p.y) * 0.165;
	if (r < raio) {
		discard;
	}
	ALBEDO = base;
	EMISSION = base * 0.243 + reflexo + prata * (poeira * 0.276 + brilho * 0.873);
	SPECULAR = 0.319;
	ROUGHNESS = 0.431;
}
