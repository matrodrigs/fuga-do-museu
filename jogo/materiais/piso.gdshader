shader_type spatial;

uniform vec3 jade : source_color = vec3(0.067, 0.185, 0.188);
uniform vec3 pedra : source_color = vec3(0.53, 0.485, 0.392);
uniform vec3 metal : source_color = vec3(0.61, 0.45, 0.25);
uniform float eixo = 0.0;
uniform vec2 medida;
uniform float poco = 0.0;
uniform vec3 duto;

#include "res://materiais/base_piso.gdshaderinc"

void fragment() {
	vec2 p = posicao;
	float r = length(p);
	if (poco > 0.0) {
		vec2 boca = abs(vec2(p.x, abs(p.y)) - duto.xy);
		if (r < poco || max(boca.x, boca.y) < duto.z) {
			discard;
		}
	}
	float a = atan(p.y, p.x);
	float raio = abs(fract(a * 5.092958) - 0.5);
	vec2 q = vec2(p.x + p.y, p.y - p.x) * 0.84;
	float bloco = mod(floor(q.x) + floor(q.y), 2.0);
	vec3 base = mix(jade * 1.25, jade * 1.69, bloco);
	vec2 borda = abs(fract(q) - 0.5);
	base = mix(base, metal * 0.4, smoothstep(0.494, 0.502, max(borda.x, borda.y)));
	float interior = 1.0 - smoothstep(2.55, 2.56, r);
	vec3 mosaico = mix(pedra * 0.59, jade * 1.4, smoothstep(0.145, 0.17, raio + (r - 1.0) * 0.112));
	mosaico = mix(mosaico, jade, smoothstep(2.24, 2.25, r));
	mosaico = mix(mosaico, jade * 0.55, 1.0 - smoothstep(1.04, 1.05, r));
	base = mix(base, mosaico, interior);
	float anel = faixa(r - 2.55, 0.021) + faixa(r - 2.40, 0.007) + faixa(r - 2.26, 0.018) + faixa(r - 1.04, 0.017);
	float ornamento = faixa(r - 2.325, 0.042) * (1.0 - smoothstep(0.10, 0.18, raio));
	base = mix(base, metal, clamp(anel + ornamento, 0.0, 1.0));
	float ponta = abs(fract(a * 1.27323954 + 0.5) - 0.5);
	float estrela =
	    (1.0 - smoothstep(0.021, 0.044, abs(ponta) * 0.57 + r * 0.182 - 0.127)) * smoothstep(0.09, 0.21, r);
	float lua =
	    (1.0 - smoothstep(0.48, 0.507, length(p))) * smoothstep(0.43, 0.46, length(p - vec2(0.171, -0.081)));
	base = mix(base,
	           metal * 0.72,
	           clamp(faixa(r - 0.942, 0.007) + faixa(r - 0.189, 0.019) + estrela * 0.46 + lua * 0.64, 0.0, 1.0));
	float canto = max(abs(p.x) - 7.82, abs(p.y) - 4.14);
	float paineis = max(abs(abs(p.x) - 5.71) - 1.98, abs(p.y) - 3.76);
	float filete = faixa(canto, 0.035) + faixa(canto + 0.17, 0.009) + faixa(paineis, 0.016);
	base = mix(base, metal, clamp(filete, 0.0, 1.0) * 0.79);
	float grain = ruido(floor(p * 410.0));
	float veios = sin(7.0 * p.x + 9.0 * p.y + 1.8 * sin(4.0 * p.y + sin(8.0 * p.x)));
	base *= 0.9 + 0.15 * grain + 0.045 * veios;
	float reflexo = pow(abs(cos((p.x + 0.07 * sin(30.0 * p.y)) * 1.48)), 16.0);
	vec3 janela = vec3(0.09, 0.16, 0.16) * reflexo * smoothstep(0.2, 3.1, -posicao.y);
	if (poco > 0.0) {
		vec2 luz = vec2(p.x + p.y * 0.42, p.y);
		float recorte = smoothstep(0.02, 0.14, abs(sin(luz.x * 2.03)));
		float feixe = recorte * (1.0 - smoothstep(1.9, 3.29, abs(luz.x)));
		janela = vec3(0.32, 0.135, 0.081) * (0.27 + 0.65 * reflexo + feixe) * smoothstep(1.0, 3.49, -p.y);
	}
	if (eixo > 0.0) {
		vec2 d = abs(p - vec2(eixo, 0)) - medida;
		float canto_tapete = max(max(d.x, d.y), (d.x + d.y + 0.154) * 0.707);
		float tapete = 1.0 - smoothstep(-0.01, 0.006, canto_tapete);
		vec2 losango = abs(fract(p * vec2(2.75, 3.0)) - 0.5);
		float jacquard = faixa(losango.x + losango.y - 0.51, 0.027);
		vec3 veludo = vec3(0.344, 0.071, 0.135) * (0.81 + 0.28 * grain + 0.098 * jacquard);
		float debrum = faixa(canto_tapete + 0.123, 0.011) + faixa(canto_tapete + 0.038, 0.018);
		float ponto = min(abs(d.x + 0.078), abs(d.y + 0.078));
		debrum += faixa(ponto + abs(fract((p.x + p.y) * 3.0) - 0.5) * 0.13, 0.016);
		veludo = mix(veludo, vec3(0.69, 0.448, 0.224), 0.75 * min(1.0, debrum));
		base = mix(base, veludo, tapete);
		janela *= 1.0 - 0.96 * tapete;
	}
	ALBEDO = base;
	EMISSION = janela + 0.16 * base;
	ROUGHNESS = 0.50;
	SPECULAR = 0.25;
}
