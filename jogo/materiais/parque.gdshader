shader_type spatial;

#include "res://materiais/base_piso.gdshaderinc"

vec3 parque(vec2 p) {
	float coluna = floor(p.x / 0.916);
	float sentido = 2.0 * mod(coluna, 2.0) - 1.0;
	vec2 chapa = vec2(p.x / 0.916, (p.y - p.x * sentido) * 5.46);
	float tom = ruido(floor(chapa));
	float veio = sin(chapa.y * 16.4 + 18.0 * tom + 1.8 * sin(3.0 * p.x + 0.43 * cos(6.15 * p.y)));
	float brilho = 0.98 + 0.08 * sentido + 0.046 * veio + 0.052 * sin(veio * 2.4);
	vec3 base = mix(vec3(0.179, 0.093, 0.087), vec3(0.374, 0.196, 0.129), tom);
	vec2 junta = abs(fract(chapa) - 0.5);
	float filete = max(smoothstep(0.484, 0.515, junta.x), smoothstep(0.43, 0.54, junta.y));
	return base * brilho * (1.0 - 0.43 * filete);
}

void fragment() {
	vec2 p = posicao;
	vec2 q = abs(p);
	vec3 ouro = vec3(0.77, 0.556, 0.27);
	vec3 ebanho = vec3(0.117, 0.047, 0.054);
	float r = length(p);
	float a = atan(p.y, p.x);
	vec3 base = parque(p);
	float margem = max(q.x - 7.664, q.y - 4.01);
	float externo = max(q.x - 7.81, q.y - 4.136);
	float canto = max(margem, q.x + q.y - 10.43);
	float salao = max(max(q.x - 3.93, q.y - 3.16), q.x + q.y - 5.761);
	float faixa_sala = faixa(salao, 0.163) + faixa(canto, 0.094);
	base = mix(base, ebanho, clamp(faixa_sala, 0.0, 1.0));
	base = mix(base, vec3(0.316, 0.045, 0.081), smoothstep(0.086, 0.117, canto));
	float moldura = faixa(canto - 0.091, 0.018) + faixa(canto + 0.08, 0.009) + faixa(externo - 0.15, 0.008);
	moldura += faixa(salao - 0.15, 0.021) + faixa(salao + 0.155, 0.009) + faixa(salao + 0.077, 0.005);
	float segmento = abs(fract(a * 5.092958) - 0.5);
	float tecla = step(0.40, segmento) * faixa(r - 2.105, 0.065);
	float raios = 1.0 - smoothstep(0.1, 0.14, segmento + r * 0.117 - 0.126);
	float decalque = faixa(r - 2.196, 0.03) + faixa(r - 2.057, 0.011) + faixa(r - 1.966, 0.011);
	decalque += faixa(r - 0.864, 0.014) + faixa(r - 0.976, 0.031) + faixa(r - 0.286, 0.009);
	vec3 pista = mix(vec3(0.149, 0.065, 0.066), vec3(0.444, 0.223, 0.115), 0.53 + 0.36 * sin(32.0 * a));
	pista = mix(pista, ebanho, faixa(r - 2.067, 0.116));
	pista = mix(pista, vec3(0.047, 0.085, 0.104) * (0.98 + 0.17 * cos(67.0 * r)), 1.0 - smoothstep(0.96, 0.99, r));
	pista = mix(pista, vec3(0.502, 0.116, 0.104), 1.0 - smoothstep(0.265, 0.284, r));
	float inlay = clamp(moldura + decalque + 0.617 * tecla + 0.49 * raios * faixa(r - 1.568, 0.406), 0.0, 1.0);
	base = mix(base, pista, 1.0 - smoothstep(2.19, 2.23, r));
	base = mix(base, ouro, inlay);
	float reflexo = pow(abs(cos(2.154 * p.x + 0.059 * sin(18.0 * p.y))), 5.0);
	float mancha = smoothstep(0.36, 4.31, -p.y) * reflexo;
	float brilho = 0.87 + 0.162 * ruido(floor(p * 467.0));
	ALBEDO = base * brilho;
	EMISSION = base * 0.125 + vec3(0.18, 0.088, 0.039) * mancha;
	ROUGHNESS = 0.444;
	SPECULAR = 0.287;
}
