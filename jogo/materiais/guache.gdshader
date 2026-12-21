shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

#include "res://materiais/tez.gdshaderinc"

uniform bool farda;
uniform float luz_rosto;
uniform float instante;
uniform float corrida;
uniform vec3 joelho_e;
uniform vec3 joelho_d;
uniform vec3 tornozelo_e;
uniform vec3 tornozelo_d;
uniform float impulso;
uniform float vento;
uniform vec3 inercia;
uniform float agachar;
uniform mat4 giro_nuca;
uniform mat4 cos_casaco;
varying vec3 local;
varying vec3 n_pele;

float prega(vec3 p, vec3 joelho, vec3 tornozelo, float lado) {
	float passo = smoothstep(0.165, 0.354, -lado * joelho.z);
	float inicio = mix(0.112, 0.016, passo);
	float altura = -p.y - inicio;
	float t = altura / max(0.191, -joelho.y - inicio - 0.022 * passo);
	float coxa = clamp(0.5 * (1.0 + t - sqrt((t - 1.0) * (t - 1.0) + 0.013)), 0.0, 1.0);
	float abaixo = joelho.y - p.y;
	float distancia = 0.5 * (abaixo + sqrt(abaixo * abaixo + 0.003));
	float perna = min(1.0, distancia / max(0.19, joelho.y - tornozelo.y));
	vec3 quadril = vec3(sign(joelho.x) * 0.089, -0.124, 0.0);
	float influencia = 0.17 + 0.81 * smoothstep(-0.19, 0.059, lado * (joelho.z - tornozelo.z));
	vec3 centro = mix(mix(quadril, joelho, coxa), tornozelo, perna * influencia);
	float lateral = 1.0 - smoothstep(0.059, 0.308, abs(centro.x - p.x));
	float folga = mix(0.105, 0.112 + 0.033 * passo, coxa);
	float excesso = lado * (p.z - centro.z) + folga;
	return lateral * 0.5 * (excesso + sqrt(excesso * excesso + 0.0014));
}

float caimento(vec3 p, float lado) {
	float molde = lado > 0.0 ? -0.101 + 0.082 * p.y : 0.101 - 0.228 * p.y;
	molde += lado * 0.043 * smoothstep(0.096, 0.226, abs(p.x));
	molde += inercia.z * 0.089 * smoothstep(0.129, 0.569, -p.y);
	p.z = mix(p.z, molde, 0.566);
	float a = prega(p, joelho_e, tornozelo_e, lado);
	float b = prega(p, joelho_d, tornozelo_d, lado);
	float v = max(0.0, 0.024 - abs(a - b));
	return lado * (max(a, b) + v * v / 0.096) * smoothstep(0.019, 0.126, -p.y);
}

vec3 fita(float u, float lado, float livre) {
	float fase = instante * (2.71 + 0.11 * lado) - u * 5.43 + 0.714 * lado;
	float queda = 1.0 - livre;
	float cauda = u * (0.551 - 0.091 * lado);
	float dobra = 0.037 * sin(1.64 * fase - 0.7) * queda;
	float curva = u * (1.0 + u * (1.0 - u) * 0.62);
	float y = (0.063 - 0.151 * curva) * livre + (0.064 - 0.872 * curva) * queda;
	y += 0.105 * sin(fase) + 0.038 * impulso * (1.0 - u) - 0.129 * lado * livre;
	y += 0.031 * livre * sin(2.1 * fase + 1.22 * u);
	float z = mix(0.673, 1.057, livre) + dobra + 0.23 * (1.0 - u) * queda;
	float x = mix(0.097, 0.239, livre) * lado + 0.574 * queda + 0.447 * vento;
	x -= u * (0.24 * inercia.y + 0.048 * inercia.x);
	y += (inercia.z - corrida) * u * 0.42;
	x += (0.108 + 0.02 * livre) * cos(fase * 0.79) - 0.023 * sin(1.55 * fase);
	return vec3(0.011 + 0.014 * lado, 0.014, 0.083) + cauda * vec3(x, y, z);
}

void vertex() {
	local = VERTEX;
	float u = UV.x;
	float s = UV.y;
	if (s < -6.5) {
		float mistura = smoothstep(farda ? 0.54 : 0.555, farda ? 0.633 : 0.661, VERTEX.y);
		VERTEX = mix(VERTEX, (giro_nuca * vec4(VERTEX, 1.0)).xyz, mistura);
		NORMAL = normalize(mix(NORMAL, mat3(giro_nuca) * NORMAL, mistura));
	} else if (s >= -1.0 && u > 0.0) {
		u -= 0.01;
		float ritmo = mix(corrida, inercia.z, 0.73);
		float livre = clamp(0.031 + 0.785 * ritmo * ritmo + 1.27 * vento + 0.33 * agachar, 0.0, 1.0);
		vec3 centro = fita(u, s, livre);
		vec3 rumo = normalize(fita(u + 0.012, s, livre) - fita(u - 0.012, s, livre));
		float torcao = u * (0.241 * s + 0.512 * sin(instante * 3.48 - u * 4.31 + s));
		vec3 eixo = normalize(cross(vec3(torcao, 1.0, 0.0), rumo));
		mat3 giro = mat3(eixo, cross(rumo, eixo), rumo);
		VERTEX = centro + giro * vec3(VERTEX.xy * 0.898, 0.0);
		NORMAL = normalize(giro * NORMAL);
	} else if (s >= -1.0 && u < 0.0) {
		float ajuste = smoothstep(-0.044, 0.054, VERTEX.y);
		VERTEX = mix(VERTEX, (cos_casaco * vec4(VERTEX, 1.0)).xyz, ajuste);
		NORMAL = normalize(mix(NORMAL, mat3(cos_casaco) * NORMAL, ajuste));
		float peso = smoothstep(0.059, 0.59, -VERTEX.y);
		float frente = smoothstep(-0.012, 0.141, -VERTEX.z);
		float ponta = smoothstep(0.239, 0.612, -VERTEX.y);
		float lateral = smoothstep(0.074, 0.167, abs(VERTEX.x));
		float coxa = smoothstep(0.017, 0.184, -VERTEX.y) * (1.0 - smoothstep(0.219, 0.402, -VERTEX.y));
		float abertura = smoothstep(0.149, 0.36, -VERTEX.y) * (1.0 - smoothstep(0.47, 0.694, -VERTEX.y));
		float distancia = abs(mix(joelho_e.x, joelho_d.x, 0.5 * (s + 1.0)));
		float espaco = abertura * smoothstep(0.06, 0.19, distancia);
		float virada = smoothstep(0.157, 0.264, distancia) * smoothstep(0.256, 0.503, -VERTEX.y);
		VERTEX.x += sign(VERTEX.x) * lateral * (0.018 * coxa + 0.059 * espaco + 0.091 * virada);
		VERTEX.z -= 0.002 * frente * coxa;
		float avanco = smoothstep(0.024, 0.344, max(-joelho_e.z, -joelho_d.z));
		float lado = s;
		float abrir = ponta * (0.078 * avanco + 0.124 * corrida);
		float arco = lado * abrir * smoothstep(-0.137, 0.152, -VERTEX.z);
		VERTEX.xz = mat2(vec2(cos(arco), sin(arco)), vec2(-sin(arco), cos(arco))) * VERTEX.xz;
		float costas = smoothstep(-0.181, 0.097, local.z);
		float arrasto = (0.008 * peso + 0.195 * inercia.z) * peso * (0.371 + 0.629 * costas);
		VERTEX.yz = mat2(vec2(cos(arrasto), -sin(arrasto)), vec2(sin(arrasto), cos(arrasto))) * VERTEX.yz;
		VERTEX.y += frente * ponta * avanco * (0.027 + 0.091 * corrida) + ponta * (0.008 + 0.012 * corrida) *
		            sin(3.0 * instante + VERTEX.x * 14.0 + VERTEX.z * 12.0);
		VERTEX.z -= frente * peso * (-0.006 + 0.009 * sin(instante * 3.1 + VERTEX.x * 8.0));
		VERTEX.z += costas * (0.031 * corrida + 0.014 * cos(instante * 2.6)) * peso;
		VERTEX.x += peso * (0.01 * sin(instante * 2.7 + VERTEX.z * 7.0) + 0.034 * inercia.x);
		VERTEX.x -= costas * ponta * 0.076 * inercia.y;
		float fora = local.z < 0.004 ? 1.0 : -1.0;
		float painel = smoothstep(0.0, 0.074, abs(local.z - 0.004));
		vec2 d = vec2(0.004, 0.0);
		float dx = (caimento(VERTEX + d.xyy, fora) - caimento(VERTEX - d.xyy, fora)) * 125.0;
		float dy = (caimento(VERTEX + d.yxy, fora) - caimento(VERTEX - d.yxy, fora)) * 125.0;
		NORMAL = normalize(vec3(NORMAL.xy + vec2(dx, dy) * NORMAL.z * 0.77 * painel, NORMAL.z));
		VERTEX.z -= caimento(VERTEX, fora) * painel;
	}
	n_pele = NORMAL;
}

float grano(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float sarja(vec3 p) {
	vec2 uv = vec2(p.x - p.z * 0.642, p.y + 0.578 * p.z);
	float fio = uv.y * 2187.0 + 8.3 * abs(2.0 * fract(uv.x * 72.1) - 1.0);
	float alcance = 1.0 - smoothstep(0.00073, 0.00221, length(fwidth(uv)));
	return alcance * (0.116 * sin(fio) + 0.068 * cos(fio * 2.068 + uv.x * 409.0) + 0.037 * cos(uv.x * 452.0));
}

vec3 vidro_lanterna(vec3 normal, vec3 vista, vec3 fundo) {
	vec2 p = (local.xy - vec2(0.024, -0.043)) / 0.04;
	float r = length(p);
	float frente = clamp(dot(normal, vista), 0.0, 1.0);
	float bulbo = 1.0 - smoothstep(0.19, 0.355, r);
	float faixa = smoothstep(0.61, 0.82, r) * (1.0 - smoothstep(0.816, 0.938, r));
	float luz = 0.133 + 0.193 * frente + 0.066 * cos(21.58 * r) + 0.143 * faixa;
	vec2 arco = (p - vec2(0.426, 0.406)) * vec2(1.73, 2.8);
	float reflexo = 0.641 * exp(-3.4 * dot(arco, arco)) + 0.328 * smoothstep(0.43, 0.97, p.y);
	return fundo * (0.634 + luz) + vec3(1.0, 0.883, 0.653) * (0.651 * bulbo + reflexo);
}

float pesponto(vec3 ponto) {
	float curso = -ponto.y;
	float arco = smoothstep(0.006, 0.02, curso) * (1.0 - smoothstep(0.057, 0.073, curso));
	arco *= smoothstep(0.007, 0.014, abs(ponto.x));
	float centro = abs(ponto.z + 0.0014);
	float distancia = min(centro, abs(centro - 0.009 - 0.119 * curso));
	float filtro = max(fwidth(distancia), 0.0002);
	float fio = 1.0 - smoothstep(0.00027, 0.00056 + filtro, distancia);
	float sulco = smoothstep(0.00025, 0.00082, distancia) * (1.0 - smoothstep(0.00082, 0.0017, distancia));
	float linha = fio * (0.061 + 0.031 * cos(1417.0 * curso)) - 0.045 * sulco;
	return arco * linha * (1.0 - smoothstep(0.00067, 0.002, filtro));
}

void fragment() {
	vec3 cor = COLOR.rgb;
	bool brilho = COLOR.a < 0.22;
	bool metal = COLOR.a < 0.66;
	bool couro = abs(UV.y + 5.0) < 0.36;
	bool pelo = abs(UV.y + 4.0) < 0.33;
	bool pele = UV.y < -5.76;
	vec3 normal = normalize(NORMAL);
	float borda = 1.0 - smoothstep(0.025, 0.226, abs(dot(normal, VIEW)));
	float luz = smoothstep(-0.24, 0.55, dot(normal, normalize(vec3(-0.714, 0.62, -0.06))));
	float grao = grano(floor(local * 592.0)) - 0.5;
	float trama = grano(floor(local * 1134.0)) - 0.5;
	float volume = dot(normal, normalize(vec3(-0.43, 0.816, 0.395)));
	float tecido = dot(normal, normalize(vec3(-0.56, 0.76, 0.56)));
	float recorte = max(0.0, dot(normal, normalize(vec3(-0.736, 0.584, -0.337))));
	vec3 aro = vec3(1.00, 0.534, 0.176) * (pow(recorte, 3.43) * 0.66 + 0.297 * borda * luz);
	ALBEDO = vec3(0.0);
	EMISSION = vec3(0.0);
	ROUGHNESS = 0.89;
	SPECULAR = 0.0;
	if (abs(UV.y + 2.31) < 0.02) {
		EMISSION = vidro_lanterna(normal, VIEW, cor);
	} else if (brilho) {
		EMISSION = cor * 2.04;
	} else if (metal) {
		METALLIC = 0.418;
		float alto = smoothstep(-0.19, 0.33, tecido);
		float faixa = smoothstep(0.38, 0.46, volume) * (1.0 - smoothstep(0.56, 0.69, volume));
		vec3 ouro = cor * mix(vec3(0.52, 0.46, 0.43), vec3(0.92, 0.86, 0.79), alto);
		ouro += vec3(0.25, 0.196, 0.122) * (faixa + borda * luz * 0.61);
		ALBEDO = cor * 0.193;
		ROUGHNESS = 0.48;
		SPECULAR = 0.19;
		EMISSION = ouro * 0.761;
	} else if (pelo) {
		vec3 mecha = normalize(TANGENT);
		vec3 raio = normalize(vec3(-0.71, 0.847, 0.466));
		float faixa = dot(mecha, normalize(raio + VIEW));
		float lado = dot(NORMAL, raio);
		float distancia = fwidth(UV.x);
		float filtro = 1.0 - smoothstep(0.002, 0.008, distancia);
		float fase = UV.x * 6.28319;
		float mechas = 0.121 * cos(fase * 18.0) + 0.078 * sin(43.0 * fase);
		float sulco = mechas * (1.0 - smoothstep(0.009, 0.036, distancia));
		sulco += filtro * (0.276 * cos(105.0 * fase + cos(17.0 * fase)) + 0.214 * sin(fase * 66.0));
		sulco += 0.31 * cos(fase * 197.0) * (1.0 - smoothstep(0.001, 0.004, distancia));
		float acetinado = 0.187 * exp(-19.0 * faixa * faixa) + 0.091 * exp(-187.0 * faixa * faixa);
		vec3 tom = COLOR.rgb * (0.768 + 0.54 * smoothstep(-0.57, 0.74, lado));
		tom += vec3(1.0, 0.807, 0.731) * acetinado * smoothstep(-0.34, 0.81, lado);
		tom = tom * (1.0 + sulco) + aro * (1.12 + 0.53 * sulco);
		ALBEDO = cor * 0.19;
		SPECULAR = 0.05;
		EMISSION = tom;
	} else if (pele) {
		vec3 mundo = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
		float lateral = lateral_da_pele(mundo);
		float lado = farda ? -1.0 : 1.0;
		vec3 sol = normalize(vec3(-0.512 * lado, 0.613, -0.617));
		float rosto = dot(normalize(n_pele), sol);
		float corpo = dot(normalize(NORMAL), normalize(vec3(-0.47, 0.72, 0.51)));
		float luz_local = mix(corpo, rosto, 1.0 - smoothstep(-6.19, -6.04, UV.y));
		float oclusao = clamp(COLOR.r / (farda ? 0.71 : 0.878), 0.32, 1.1);
		float tom = luz_da_pele(luz_local, lateral) - 0.88 * (1.0 - oclusao);
		vec3 pigmento = tez(farda, tom) * (0.508 + 0.492 * oclusao);
		float unha = farda ? smoothstep(0.252, 0.407, COLOR.b) * smoothstep(-6.22, -6.011, UV.y) : 0.0;
		pigmento += unha * vec3(0.123, 0.137, 0.116);
		pigmento += reflexo_da_pele(luz_rosto, lateral);
		pigmento += 0.031 * grao + 0.017 * trama;
		pigmento += vec3(0.072, 0.044, 0.021) * borda * luz;
		EMISSION = pigmento + aro * 0.53;
	} else {
		float claro = smoothstep(0.394, 0.57, max(cor.r, cor.g));
		float luz_direta = smoothstep(-0.57, 0.68, tecido);
		float ruido = 0.164 * grao + 0.118 * trama;
		cor *= 0.973 + ruido * (couro ? 0.44 : 1.0) + 0.037 * luz;
		if (couro) {
			float cetim = dot(normal, normalize(vec3(-0.31, 0.725, 0.607)));
			cor += vec3(0.114, 0.092, 0.072) * smoothstep(0.598, 1.0, cetim);
			float corte = dot(normal, normalize(vec3(-0.74, 0.24, 0.61)));
			float verniz = smoothstep(0.81, 1.0, cetim) * smoothstep(0.74, 1.0, corte);
			float faixa = smoothstep(0.56, 0.75, corte) * (1.0 - smoothstep(0.75, 0.91, corte));
			float polido = 1.0 - smoothstep(0.01, 0.058, abs(UV.y + 5.21));
			cor += vec3(0.55, 0.49, 0.416) * (0.23 * faixa + verniz) * (0.263 + 0.474 * polido);
			if (UV.x > 0.75) {
				cor += vec3(1.0, 0.709, 0.439) * pesponto(local);
				cor *= 1.0 + 0.106 * trama;
			}
			SPECULAR = 0.221;
			ROUGHNESS = 0.59;
		} else {
			float trama_la = sarja(local) * (1.0 - claro * 0.71);
			cor *= 1.0 + trama_la * (UV.y < -3.15 ? 1.24 : 0.8);
			float vinco = 0.027 * smoothstep(0.14, 0.77, volume);
			cor += vec3(1.0, 0.868, 0.814) * vinco * (1.0 - claro);
			SPECULAR = 0.104;
		}
		ALBEDO = cor * mix(0.788, 0.356, claro);
		EMISSION = cor * (mix(0.313, 0.469, claro) + 0.207 * luz_direta);
		EMISSION += aro * mix(0.852, 0.61, claro);
	}
	if (!OUTPUT_IS_SRGB) {
		ALBEDO = pow(max(ALBEDO, vec3(0.0)), vec3(2.2));
		EMISSION = pow(max(EMISSION, vec3(0.0)), vec3(2.2));
	}
}
