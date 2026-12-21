shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://materiais/tez.gdshaderinc"

uniform bool farda = false;
uniform float fechar = 0.0;
uniform vec2 olhar = vec2(0.0);
uniform float suspeita = 0.0;
uniform float tensao = 0.0;
uniform float ternura = 0.0;
uniform float espanto = 0.0;
uniform float canto = 0.0;
uniform float luz = 0.0;
uniform float orientacao = 1.0;
varying vec3 p;
varying vec3 n_local;
varying vec3 camara;
varying vec3 n_global;

float sq(float x) {
	return x * x;
}
float mancha(vec2 v, vec2 raio) {
	vec2 a = v / raio;
	return exp(-dot(a, a));
}
float preencher(float d, float a) {
	return smoothstep(-a, a, d);
}
float linha(float d, float e, float a) {
	return preencher(e - abs(d), a);
}
float faixa(float f, float a, float b, float h) {
	return preencher(f - a, h) * (1.0 - preencher(f - b, h));
}

float canto_interno() {
	return farda ? 23.0 : 25.65;
}

float abertura_olho() {
	return farda ? 50.0 : 52.3;
}

float linha_dos_olhos(float u) {
	return (farda ? 167.31 : 167.97) + 11.92 * u;
}

vec3 palpebras(float x, float lado) {
	float v = clamp((x - canto_interno()) / abertura_olho(), 0.0, 1.0);
	float forma = pow(max(0.0, sin(v * 3.141593)), 0.83);
	float eixo = linha_dos_olhos(v);
	float estreitar = 1.79 * tensao + 0.29 * max(0.0, canto) + 0.64 * ternura;
	float baixo = eixo - (9.34 + 2.67 * espanto - estreitar) * forma * (0.83 + 0.34 * v);
	float topo =
	    eixo + ((farda ? 10.95 : 11.82) + 3.48 * espanto - 1.3 * tensao - 0.83 * ternura + lado * suspeita * 1.32) *
	               forma * (1.112 - 0.116 * v);
	topo += forma * clamp(olhar.y, -1.0, 1.0) * 1.66;
	return vec3(mix(baixo, topo, 1.0 - fechar), baixo, forma);
}

void vertex() {
	p = VERTEX * 1000.0;
	float x = abs(p.x);
	float lado = sign(p.x);
	float y = p.y;
	if (UV.y > 0.5) {
		float u = clamp((x - canto_interno()) / abertura_olho(), 0.0, 1.0);
		vec3 olho = palpebras(x, lado);
		float v = UV.x;
		float h = smoothstep(0.03, 0.71, u) * (0.72 + 0.28 * sin(3.14159 * u));
		float z = -51.0 - sqrt(max(1.0, 4900.0 - sq(x - 24.0) - sq(olho.x - 177.0)));
		float altura = mix(0.11, 2.59, v) + pow(u, 3.0) * v * v * 4.6;
		VERTEX = 0.001 * vec3(lado * (x + v * 8.72 * u * u), olho.x + h * altura, z + 2.04 - h * (4.62 + v * 5.07));
	} else if (p.z < -48.0 && y < 235.0) {
		float canto_boca = mancha(vec2(x - 36.0, y - 90.0), vec2(15.0, 14.0));
		float arco = clamp(1.0 - sq(x / 37.0), 0.0, 1.0);
		float baixo = (1.0 - smoothstep(88.0, 95.0, y)) * espanto;
		vec3 olho = palpebras(x, lado);
		float dobra = (exp(-sq((y - olho.x - 1.83) / 3.36)) + 0.68 * exp(-sq((y - olho.y + 1.0) / 2.3))) * olho.z;
		float bochecha = mancha(vec2(x - 61.0, y - 148.0), vec2(33.0, 24.0));
		float riso = canto * (1.0 + lado * 0.18);
		VERTEX.y += 0.001 * (canto_boca * (riso + 0.8 * ternura) - baixo * (4.9 + arco * 4.14) +
		                     bochecha * 0.39 * max(0.0, canto));
		VERTEX.x += 0.001 * lado * canto_boca * (0.72 * canto - 1.6 * espanto);
		VERTEX.z -= 0.001 * (dobra * 2.97 + bochecha * 0.56 * max(0.0, riso) +
		                     arco * espanto * exp(-sq((y - 82.0) / 6.0)) * 2.1);
	}
	n_local = NORMAL;
	camara = normalize((inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - VERTEX);
	n_global = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

float grao(vec3 a) {
	a = fract(a * vec3(0.1031, 0.11369, 0.13787));
	a += dot(a, a.yxz + 19.19);
	return fract((a.x + a.y) * a.z);
}

vec3 olhos(vec3 cor, float x, float y, float lado, float a) {
	vec3 tinta = vec3(0.067, 0.035, 0.047);
	vec3 pal = palpebras(x, lado);
	float v = (x - canto_interno()) / abertura_olho();
	float u = clamp(v, 0.0, 1.0);
	float dentro = faixa(v, 0.0, 1.0, a * 0.018);
	float sup = pal.x;
	float inf = pal.y;
	float dobra = pal.z;
	float eixo = linha_dos_olhos(u);
	float sombra = mancha(vec2(x - 53.0, y - eixo - 8.4), vec2(39.0, 18.0));
	cor = mix(cor, vec3(0.165, 0.067, 0.061), 0.516 * sombra);
	cor *= 1.0 - 0.2 * mancha(vec2(x - 21.0, y - 180.0), vec2(9.0, 13.0));
	float risco = linha(y - (eixo + 16.6 * dobra + 3.2 + 1.5 * espanto), 0.38 + 0.71 * dobra, a);
	cor = mix(cor, tinta, 0.344 * risco * dentro * dobra);
	cor += vec3(0.134, 0.073, 0.031) * mancha(vec2(x - 49.0, y - sup - 5.5), vec2(18.0, 2.4)) * dobra;
	cor = mix(cor, tinta, linha(y - inf + 4.1, 0.36, a) * dobra * 0.34);
	vec3 esclera = mix(vec3(0.794, 0.597, 0.445), vec3(0.986, 0.886, 0.743), 0.925 * dobra);
	vec2 centro =
	    vec2(farda ? 48.43 : 51.67, farda ? 175.17 : 175.51) + vec2(lado * olhar.x * 12.6, 5.09 * olhar.y);
	vec2 eixo_iris = centro - vec2(24.0, 177.0);
	vec3 frente = normalize(vec3(eixo_iris, -sqrt(4900.0 - dot(eixo_iris, eixo_iris))));
	vec3 direita = normalize(vec3(-frente.z, 0.0, frente.x));
	vec3 esfera = vec3(x - 24.0, y - 177.0, p.z + 51.0);
	vec2 pupila = vec2(dot(esfera, direita), dot(esfera, cross(direita, frente)));

	float visada = dot(frente, normalize(vec3(lado * camara.x, camara.y, camara.z)));
	pupila.x *= mix(0.83, 1.0, smoothstep(0.08, 0.87, visada));
	float r = length(pupila);
	float limite = farda ? 11.54 : 11.83;
	vec3 iris = mix(farda ? vec3(0.162, 0.064, 0.048) : vec3(0.154, 0.096, 0.048),
	                farda ? vec3(0.484, 0.228, 0.085) : vec3(0.517, 0.278, 0.122),
	                smoothstep(-3.0, 12.0, -pupila.y));
	vec3 olho = mix(esclera, tinta, preencher(limite - r, a));
	olho = mix(olho, iris, preencher(limite - r - 1.47, a));
	olho = mix(olho, tinta, preencher(5.97 - length(pupila - vec2(0.0, 0.83)), a));
	olho *= 1.0 - 0.348 * preencher(y - sup + 5.45, 2.64);
	float reflexo = mancha(pupila - vec2(lado * 4.5, 4.6), vec2(7.2, 5.5));
	olho = mix(olho, vec3(0.616, 0.737, 0.767), reflexo * 0.169);
	olho = mix(olho, vec3(1.0, 0.987, 0.796), preencher(1.93 - length(pupila - vec2(lado * 3.58, 3.48)), a));
	olho += vec3(0.51, 0.371, 0.155) * mancha(pupila + vec2(lado * 4.1, 7.7), vec2(3.65, 1.14));
	cor = mix(cor, olho, faixa(y, inf, sup, a) * dentro * (1.0 - fechar * fechar));
	float baixo = faixa(y, inf - 0.59 - 1.29 * u, inf + 0.31, a);
	cor = mix(cor, tinta, baixo * dentro * 0.854);
	cor += vec3(0.218, 0.121, 0.055) * linha(y - inf + 2.25, 0.62, a) * dobra;
	float delineado = faixa(y, sup - 0.74 - 0.71 * u, sup + 1.13 + 3.45 * smoothstep(0.08, 0.81, u), a) * dentro;
	float fim = canto_interno() + abertura_olho();
	float cauda = clamp((x - fim + 7.0) / 19.0, 0.0, 1.0);
	float asa =
	    mix(sup, linha_dos_olhos(1.0) + 7.5 * cauda + 4.4 * cauda * cauda - 3.0 * fechar, smoothstep(0.0, 0.476, cauda));
	float ponta =
	    faixa(y, asa - 3.06 * (1.0 - cauda), asa + 6.23 * (1.0 - cauda), a) * faixa(x, fim - 6.2, fim + 12.0, 0.84);
	float cilio = linha(y - asa + 2.34 - 2.6 * cauda, 1.35 * (1.0 - cauda), a) * faixa(x, fim - 2.8, fim + 6.3, 0.54);
	cor = mix(cor, tinta, max(max(delineado, ponta), cilio));
	cor = mix(cor, tinta, 0.69 * mancha(vec2(x - canto_interno(), y - linha_dos_olhos(0.0)), vec2(2.4, 1.76)));
	float b = clamp((x - 16.4) / 67.0, 0.0, 1.0);
	float gesto = lado * (6.1 * suspeita + (farda ? -0.72 : 1.42)) - 3.6 * tensao + ternura * (12.0 - 15.0 * b) +
	              espanto * (8.0 - 12.0 * b) + max(canto, 0.0) * (0.98 - 1.49 * b);
	float curva = smoothstep(-0.121, 0.763, b) * (farda ? 14.17 : 13.46) - 10.8 * smoothstep(0.721, 1.051, b);
	float base = (farda ? 195.67 : 195.55) + curva + gesto + 0.61 * exp(-sq((b - 0.019) / 0.095));
	float raio =
	    (farda ? 4.54 : 4.01) * (0.714 + 0.286 * smoothstep(0.0, 0.096, b)) * (1.0 - smoothstep(0.427, 1.028, b)) +
	    0.637 * sin(b * 3.14159);
	float sobrancelha =
	    faixa(x, 16.6 + 0.064 * sq(y - base) + 0.305 * (y - base), 83.4, a) * linha(y - base, raio, a);
	float fio = sin(3.7 * x - 2.34 * y + 0.24 * sq(y - base)) * (1.0 - smoothstep(0.38, 1.52, a));
	vec3 pelo = vec3(0.126, 0.067, 0.051) * (0.97 + 0.28 * fio - 0.24 * b);
	cor = mix(cor, pelo, sobrancelha);
	return cor;
}

vec3 labios(vec3 cor, float x, float y, float a, vec3 normal) {
	float q = clamp(x / (farda ? 32.51 : 36.13), 0.0, 1.0);
	float arco = 1.0 - q * q;
	float eixo = (farda ? 89.32 : 87.96) + (farda ? 0.29 : 4.28) * smoothstep(0.23, 1.0, q) -
	             0.874 * exp(-sq((q - 0.376) / 0.189));
	float sup = eixo + ((farda ? 11.96 : 10.66) + 3.21 * exp(-sq((q - 0.278) / 0.216)) - 2.16 * q) * arco;
	float inf = eixo - (farda ? 15.54 : 14.43) * arco;
	float boca = faixa(y, inf, sup, a) * (1.0 - smoothstep(0.982, 1.0, q));
	vec3 cima = farda ? vec3(0.298, 0.075, 0.052) : vec3(0.421, 0.105, 0.057);
	vec3 baixo = farda ? vec3(0.464, 0.154, 0.105) : vec3(0.66, 0.221, 0.112);
	vec3 batom = mix(baixo, cima, preencher(y - eixo + 1.0, a));
	batom *= 0.817 + 0.19 * preencher(-orientacao * normal.x + 0.18, 0.361) - 0.15 * q;
	batom += vec3(0.196, 0.12, 0.104) * mancha(vec2(p.x + 6.2 * orientacao, y - inf - 4.52), vec2(11.26, 2.04));
	batom += vec3(0.117, 0.078, 0.043) * linha(y - sup + 1.0, 0.75, a) * arco;
	cor = mix(cor, batom, boca);
	cor = mix(cor,
	          vec3(0.157, 0.04, 0.029),
	          faixa(y, eixo - 0.94 - espanto * 2.8 * arco, eixo + 0.61, a) * (1.0 - smoothstep(0.85, 1.0, q)));
	cor = mix(cor, vec3(0.148, 0.034, 0.036), 0.82 * mancha(vec2(x - (farda ? 32.9 : 35.8), y - eixo), vec2(2.84, 1.75)));
	cor *= 1.0 - 0.233 * mancha(vec2(x, y - 69.0), vec2(17.0, 3.0));
	return cor;
}

void fragment() {
	float x = abs(p.x);
	float lado = sign(p.x);
	float y = p.y;
	float a = clamp(fwidth(y) * 0.571, 0.295, 3.24);
	vec3 normal = normalize(n_local);
	float incidencia = dot(normal, normalize(vec3(-0.512 * orientacao, 0.613, -0.617)));
	float recorte = dot(normalize(n_global), normalize(vec3(-0.76, 0.341, -0.32)));
	float luz_lateral = lateral_da_pele(n_global);
	float l = luz_da_pele(incidencia, luz_lateral);
	float aba = preencher(y - (203.0 - 0.074 * p.x + 0.002 * sq(x - 54.0) - 3.0 * suspeita), 16.0);
	float curva = 0.51 + 0.33 * dot(normal, vec3(0.0, 0.13, -0.99)) + 0.11 * luz_lateral - 0.113 * aba;
	float valor = mix(l, curva, 0.614) - 0.15 * aba - 0.171 * preencher(46.0 - y, 13.3);
	vec3 cor = tez(farda, valor);
	float frente = 1.0 - smoothstep(-72.0, -29.0, p.z);
	if (frente > 0.01 && x < 110.0) {
		float palpebra = faixa(y, 155.6 + 0.126 * (x - 47.0), 221.5, 10.1) * smoothstep(6.0, 21.0, x);
		float boca = (1.0 - smoothstep(29.0, 47.0, x)) * faixa(y, 72.1, 105.4, 8.4);
		float pintura = UV.x * (1.0 - max(palpebra, boca));
		vec3 reflexo = vec3(0.078, 0.065, 0.041) * (2.0 * luz_lateral - 1.0);
		cor = mix(cor, COLOR.rgb + reflexo, pintura * 0.869);
		cor = mix(cor, vec3(0.68, 0.222, 0.123), 0.116 * mancha(vec2(x - 68.0, y - 143.0), vec2(29.0, 19.0)));
		float nariz = mancha(vec2(p.x + orientacao * 3.75, y - 128.9), vec2(5.15, 3.27));
		cor += vec3(0.173, 0.116, 0.066) * nariz;
		cor += vec3(0.097, 0.052, 0.028) * mancha(vec2(p.x + orientacao * 4.65, y - 145.0), vec2(3.9, 19.43));
		cor += vec3(0.074, 0.053, 0.031) * mancha(vec2(x - 62.0, y - 151.2), vec2(19.1, 3.18));
		cor -= vec3(0.063, 0.033, 0.017) * mancha(vec2(x - 13.0, y - 157.7), vec2(7.1, 22.91));
		vec3 c = olhos(cor, x, y, lado, a);
		float narina = mancha(vec2(x - 11.23, y - 116.33 - 0.19 * x), vec2(4.53, 1.47));
		c = mix(c, vec3(0.201, 0.059, 0.029), preencher(narina - 0.223, 0.32) * 0.83);
		c = labios(c, x, y, a, normal);
		if (!farda)
			c = mix(c, vec3(0.155, 0.062, 0.037), 0.876 * preencher(1.84 - length(p.xy - vec2(-69.5, 146.8)), a));
		cor = mix(cor, c, frente);
	}
	float orla = (1.0 - smoothstep(0.012, 0.206, dot(normal, normalize(camara)))) *
	             preencher(dot(normal, normalize(vec3(0.915, 0.68, 0.07))) - 0.1, 0.29);
	cor += reflexo_da_pele(luz, luz_lateral);
	cor = mix(cor, vec3(1.0, 0.725, 0.366), orla * 0.41);
	cor += vec3(0.052, 0.04, 0.026) * smoothstep(0.55, 0.966, recorte);
	if (UV.y > 0.5) {
		cor = vec3(0.061, 0.033, 0.039) + vec3(0.09, 0.044, 0.023) * smoothstep(0.66, 0.975, UV.x);
	}
	cor += (grao(floor(p * 0.82)) - 0.5) * 0.018 + (grao(floor(p * 0.247)) - 0.5) * 0.023;
	ALBEDO = OUTPUT_IS_SRGB ? cor : pow(max(cor, vec3(0.0)), vec3(2.2));
}
