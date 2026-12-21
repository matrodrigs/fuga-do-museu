shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;

#include "res://materiais/base_piso.gdshaderinc"

uniform vec3 pontos[12];
uniform float presenca;
uniform float polimento;
uniform float poco;
uniform vec2 tapete;
uniform bool farda;

float faixa_refletida(vec2 p, vec3 a, vec3 b, float largura, float difusao) {
	vec2 trecho = b.xy - a.xy;
	float u = clamp(dot(p - a.xy, trecho) / max(0.00001, dot(trecho, trecho)), 0.0, 1.0);
	vec3 centro = mix(a, b, u);
	float distancia = length(p - centro.xy);
	float borrao = difusao + centro.z * 0.119;
	return (1.0 - smoothstep(largura * 0.24, largura + borrao, distancia)) / (1.0 + 1.63 * centro.z);
}

void fragment() {
	vec2 p = posicao;
	vec2 centro = p - MODEL_MATRIX[3].xz + vec2(0.0, 0.733);
	float base = 1.0 - smoothstep(0.0, 0.66, length(centro));
	float perto = 0.0;
	float reflexo = 0.0;
	float grao = ruido(floor(p * vec2(34.0, 109.0)));
	vec2 q = p + vec2(0.042, 0.067) * (grao - 0.5);
	for (int i = 0; i < 2; i++) {
		vec3 salto = pontos[i];
		vec3 ponta = pontos[i + 2];
		float altura = min(salto.z, ponta.z);
		float apoio = faixa_refletida(p, salto, ponta, 0.094, 0.057 + altura);
		perto = max(perto, apoio * (1.0 - smoothstep(0.0, 0.137, altura)));
		vec3 perna = pontos[i + 4];
		reflexo = max(reflexo, faixa_refletida(q, salto, perna, 0.105, 0.09));
		reflexo = max(reflexo, faixa_refletida(q, perna, pontos[8], farda ? 0.191 : 0.131, 0.12));
		reflexo = max(reflexo, faixa_refletida(q, pontos[i + 6], pontos[9], 0.088, 0.081));
	}
	reflexo = max(reflexo, faixa_refletida(q, pontos[8], pontos[9], 0.222, 0.15));
	reflexo = max(reflexo, faixa_refletida(q, pontos[9], pontos[10], 0.16, 0.085));
	float luz = 0.0;
	if (farda) {
		float d = length((q - pontos[11].xy) * vec2(1.23, 0.75));
		luz = 0.13 * (1.0 - smoothstep(0.0, 0.29, d)) + 0.071 * (1.0 - smoothstep(0.0, 0.58, d));
	}
	float verniz = polimento * (0.84 + 0.27 * grao);
	if (p.x > tapete.x && p.x < tapete.y && abs(p.y) < 3.27) {
		verniz *= 0.08;
	}
	if (poco > 0.0) {
		verniz *= smoothstep(poco, poco + 0.092, length(p));
	}
	float sombra = max(0.45 * base, 0.79 * perto);
	float tinta = max(sombra, 0.572 * reflexo * verniz);
	luz *= verniz * (1.0 - sombra);
	float borda = smoothstep(0.0, 0.11, min(min(UV.x, UV.y), min(1.0 - UV.x, 1.0 - UV.y)));
	ALBEDO = mix(vec3(0.005, 0.009, 0.021), vec3(1.0, 0.648, 0.201), luz / max(tinta + luz, 0.001));
	ALPHA = min(1.0, tinta + luz) * borda * presenca;
}
