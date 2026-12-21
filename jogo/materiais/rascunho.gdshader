shader_type spatial;
render_mode cull_disabled;
uniform sampler2D letras : filter_linear, repeat_disable;
uniform float inicio;
uniform vec2 direcao;
uniform vec2 arco;
uniform float ondulacao;
uniform vec3 medio = vec3(2.0);
uniform vec3 tinta : source_color = vec3(0.19, 0.115, 0.042);
uniform vec3 indicador = vec3(2.0);
uniform vec3 anelar = vec3(2.0);
uniform vec3 minimo = vec3(2.0);
uniform vec3 palma = vec3(2.0);
uniform vec3 polegar = vec3(2.0);
void vertex() {
	if (arco.y > 0.001) {
		float d = max(0.0, inicio - dot(VERTEX.xz, direcao));
		vec2 lado = vec2(direcao.y, -direcao.x);
		float v = dot(lado, VERTEX.xz);
		float cauda = max(0.0, d - arco.x);
		float raio = arco.x / arco.y;
		float ang = min(d / raio, arco.y);
		VERTEX.y += raio * (1.0 - cos(ang)) + cauda * sin(ang);
		VERTEX.xz += direcao * (d - raio * sin(ang) - cauda * cos(ang));
		NORMAL = vec3(direcao.x * sin(ang), cos(ang), direcao.y * sin(ang));
		float queda = smoothstep(0.018, 0.619, d) * ondulacao;
		VERTEX += NORMAL * queda * v * (0.79 - v);
		NORMAL = normalize(NORMAL - vec3(lado.x, 0.0, lado.y) * queda * (0.79 - 2.0 * v));
	}
}

float oclusao(vec2 pt, vec3 centro, float raio) {
	vec2 d = (pt - centro.xz) / raio;
	return exp(-dot(d, d) - max(0.0, centro.y) / raio);
}
float traco(float d, float e) {
	return 1.0 - smoothstep(e, e + fwidth(d) + 0.001, abs(d));
}
float ruido(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
void fragment() {
	vec2 p = (UV - vec2(0.5, 0.427)) * vec2(1.0, 1.193);
	vec3 papel = vec3(0.618, 0.533, 0.431) + 0.057 * (ruido(floor(UV * 600.0)) - 0.5);
	papel += 0.019 * (ruido(floor(UV * 148.0)) - 0.5);
	float borda = min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y));
	papel += vec3(0.167, 0.163, 0.141) * (1.0 - smoothstep(0.0007, 0.0023, borda));
	papel *= 1.0 - 0.17 * smoothstep(0.2, 0.55, length(p));
	papel *= 1.0 - 0.12 * smoothstep(0.28, 0.46, -p.x);
	float detal = traco(abs(UV.x - 0.5) - 0.439, 0.0009) + traco(abs(UV.y - 0.50) - 0.452, 0.0009);
	float marca = traco(p.x, 0.00062) + traco(p.y, 0.00058);
	vec2 a = p - vec2(0.064, 0.0);
	vec2 b = p - vec2(0.177, 0.0);
	float r = length(a);
	float r2 = length(b);
	float geo = traco(r - 0.288, 0.0014) + traco(r2 - 0.24, 0.0014);
	float fin = traco(r - 0.324, 0.0007);
	float lua = (1.0 - smoothstep(0.287, 0.291, r)) * smoothstep(0.238, 0.241, r2);
	float h = 0.0;
	float pe = 0.0;
	vec3 nacar = vec3(0.0);
	for (int i = -4; i <= 4; i++) {
		float d = float(i) * 0.088;
		float ang = PI + 4.397 * d;
		float ang2 = PI + 3.612 * d;
		vec2 pos = vec2(0.1205, 0.0) + 0.144 * vec2(cos(ang), sin(ang)) + 0.12 * vec2(cos(ang2), sin(ang2));
		float s = 0.036 - abs(float(i)) * 0.006;
		h += traco(length(p - pos) - s, 0.001) + 0.65 * traco(length(p - pos) - s * 1.23, 0.0004);
		vec2 local = (p - pos) / s;
		float mascara = 1.0 - smoothstep(0.91, 1.0, length(local));
		float luz = 1.0 - smoothstep(0.23, 1.29, length(local + 0.31));
		float brilho = 1.0 - smoothstep(0.1, 0.22, length(local + 0.31));
		pe += mascara;
		nacar += mascara * (mix(vec3(0.36, 0.37, 0.42), vec3(0.91, 0.87, 0.76), luz) +
		                    0.19 * smoothstep(0.67, 0.92, length(local)) + 0.4 * brilho);
	}
	float detalhe =
	    clamp(h + geo * (0.14 + 0.87 * lua) + marca * 0.18 + fin * 0.33 + detal * 0.77,
		      0.0,
		      1.0);
	float risco = dot(p, vec2(297.0, 279.0));
	float hachura = smoothstep(0.49, 0.70, sin(risco + 0.086 * sin(314.0 * p.x))) *
	                (1.0 - smoothstep(0.38, 2.6, fwidth(risco)));
	float corte = (0.288 - r) / max(0.005, r2 - r + 0.048);
	float filete = abs(corte - 0.5);
	float ouro = lua * (1.0 - pe);
	detalhe += ouro * (0.18 * hachura + 0.52 * traco(filete - 0.36, 0.004) + 0.39 * traco(filete - 0.45, 0.004));
	vec2 aro = UV - 0.5;
	float moldura = max(abs(aro.x) / 0.43, abs(aro.y) / 0.444);
	detalhe += 0.32 * traco(moldura - 1.0, 0.00064);
	vec2 canto = abs(aro) - vec2(0.409, 0.423);
	detalhe += 0.66 * traco(abs(canto.x) + abs(canto.y) - 0.021, 0.00065);
	detalhe += 0.7 * (1.0 - smoothstep(0.006, 0.009, abs(canto.x) + abs(canto.y)));
	float angulo = atan(a.y, a.x);
	detalhe += 0.35 * traco(sin(angulo * 48.0) / 48.0, 0.00165) * smoothstep(0.311, 0.316, r) *
	           (1.0 - smoothstep(0.324, 0.328, r));
	detalhe += 0.44 * traco(sin(angulo * 8.0) / 8.0, 0.0009) * smoothstep(0.302, 0.31, r) *
	           (1.0 - smoothstep(0.329, 0.337, r));
	papel += ouro * (vec3(0.134, -0.041, -0.242) + 0.143 * cos(12.0 * corte - 2.8) * vec3(0.7, 0.75, 0.41));
	papel = papel * (1.0 - pe) + nacar;
	vec2 pt = (UV - 0.5) * vec2(0.694, 0.817);
	float sombra = 0.524 * oclusao(pt, indicador, 0.014) + 0.166 * oclusao(pt, indicador, 0.04);
	sombra += 0.38 * oclusao(pt, medio, 0.015) + 0.13 * oclusao(pt, medio, 0.04);
	sombra += 0.358 * oclusao(pt, anelar, 0.019) + 0.303 * oclusao(pt, minimo, 0.016);
	sombra += 0.36 * oclusao(pt, polegar, 0.027) + 0.43 * oclusao(pt, palma, 0.091);
	float assina = (pt.y - 0.283 + 0.098 * pt.x) * 2213.25 + 125.0;
	float nome = (pt.y + 0.309) * 2213.25 + 299.0;
	float linha = pt.y > 0.0 ? clamp(assina, 0.0, 242.0) : clamp(nome, 244.0, 352.0);
	detalhe = max(detalhe, texture(letras, vec2(UV.x, linha / 352.0)).a * 0.985);
	ALBEDO = mix(papel, tinta, min(detalhe, 1.0)) * (1.0 - min(0.81, sombra));
	ROUGHNESS = 0.94;
}
