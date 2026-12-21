shader_type spatial;

#include "res://materiais/base_piso.gdshaderinc"

void fragment() {
	vec2 p = posicao;
	vec2 q = abs(p);
	vec2 pedra = (p + vec2(0.325)) / 0.65;
	vec2 canto = abs(fract(pedra) - 0.5);
	float losango = canto.x + canto.y;
	float veio = sin(p.x * 8.3 - 9.3 * p.y + 3.0 * sin(p.y * 3.0 + 0.4 * sin(11.0 * p.x)));
	float variacao = ruido(floor(pedra)) - 0.5;
	vec3 musgo = vec3(0.075, 0.202, 0.184);
	vec3 verde = vec3(0.128, 0.272, 0.261);
	vec3 calcario = vec3(0.71, 0.653, 0.45);
	vec3 ouro = vec3(0.74, 0.562, 0.285);
	vec3 base = mix(musgo, verde, 0.67 + 0.2 * cos(0.81 * p.x + p.y) + 0.23 * variacao);
	float borda = max(q.x - 7.81, q.y - 4.26);
	float jardim = length((q - vec2(2.535, 1.31)) * vec2(0.728, 1.43));
	float r = length(p);
	float azimute = atan(p.y, p.x);
	float d = min(jardim - 1.17, r - 1.01);
	base = mix(base, musgo * 0.69, 1.0 - smoothstep(-0.08, -0.059, d));
	base = mix(base, calcario * 0.66, smoothstep(0.81, 0.84, losango) * 0.31);
	base = mix(base, musgo * 0.61, faixa(losango - 0.815, 0.004));
	base = mix(base, musgo * 0.47, 0.36 * faixa(max(canto.x, canto.y) - 0.5, 0.003));
	float med = faixa(r - 0.74 + 0.11 * cos(8.0 * azimute), 0.012) + faixa(r - 0.83, 0.008);
	float folhagem = faixa(r - 0.69 - 0.11 * cos(8.0 * azimute), 0.006);
	float friso = faixa(d, 0.012) + 0.67 * faixa(d + 0.087, 0.006);
	float moldura = faixa(borda, 0.026) + faixa(borda + 0.224, 0.01) + faixa(borda - 0.084, 0.004);
	float detalhe = faixa(borda + 0.112, 0.052) * smoothstep(0.63, 0.68, losango);
	base = mix(base, musgo * 0.66, smoothstep(-0.22, -0.20, borda));
	base = mix(base, ouro, clamp(0.80 * (0.69 * folhagem + 0.77 * med + friso + moldura) + detalhe, 0.0, 1.0));
	float reflexo = pow(0.5 + 0.5 * cos(2.575 * p.x + 0.12 * sin(31.0 * p.y)), 6.0);
	vec3 luar = vec3(0.10, 0.16, 0.18) * reflexo * smoothstep(-1.1, 3.1, -p.y);
	vec2 janela = vec2(abs(mod(p.x + 0.48 * (p.y + 4.65) + 1.22, 2.44) - 1.22), (p.y + 0.806) * 0.376);
	float vidro = 1.0 - smoothstep(0.97, 1.12, length(vec2(janela.x, max(0.0, janela.y))));
	float grade = 0.38 + 0.62 * smoothstep(0.0, 0.081, abs(janela.x - 0.53));
	float sombra = 0.77 + 0.23 * sin(4.0 * p.y + 11.0 * p.x + 3.2 * sin(4.3 * p.x - 2.0 * p.y));
	luar += vec3(0.066, 0.106, 0.133) * sombra * vidro * grade * exp(-0.137 * dot(p + vec2(1.21, 1.0), p + vec2(1.21, 1.0)));
	float brilho = 0.845 + 0.17 * ruido(floor(p * 369.0)) + 0.057 * veio + variacao * 0.112;
	ALBEDO = base * brilho;
	EMISSION = luar + 0.164 * base;
	ROUGHNESS = 0.49;
	SPECULAR = 0.29;
}
