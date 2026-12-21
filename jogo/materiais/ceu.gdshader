shader_type spatial;
render_mode unshaded, cull_disabled;

uniform bool eclipse = false;
uniform bool parcial = false;
uniform float instante;
varying vec3 astro;

void vertex() {
	vec2 centro = eclipse ? vec2(3.691, 1.713) : vec2(3.34, 1.687);
	astro = (MODELVIEW_MATRIX * vec4(centro - vec2(0.0, 2.162), 0.0, 1.0)).xyz;
}

float aleatorio(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

float ruido(vec2 p) {
	vec2 v = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(aleatorio(v), aleatorio(v + vec2(1.0, 0.0)), f.x),
	           mix(aleatorio(v + vec2(0.0, 1.0)), aleatorio(v + vec2(1.0, 1.0)), f.x), f.y);
}

float nuvem(vec2 p) {
	float v = 0.0;
	float ganho = 0.58;
	for (int i = 0; i < 5; i++) {
		v += ganho * ruido(p);
		p = mat2(vec2(1.74, 0.983), vec2(-0.983, 1.74)) * p + vec2(13.27, 7.53);
		ganho *= 0.49;
	}
	return v;
}

float estrelas(vec2 p, float taxa) {
	vec2 id = floor(p);
	float n = aleatorio(id);
	vec2 q = fract(p) - vec2(0.09) - vec2(n, fract(n * 23.1)) * 0.82;
	float ponto = 1.0 - smoothstep(0.01, taxa, length(q));
	return ponto * (0.56 + 0.34 * sin(instante * 1.107 + 61.0 * n)) * step(0.475, n);
}

vec3 luar(vec2 p, vec3 fundo) {
	float r = length(p);
	float disco = 1.0 - smoothstep(0.989, 1.027, r);
	float luz = smoothstep(0.826, 0.877, length(p + vec2(-0.397, -0.274)));
	vec3 tom = vec3(1.0, 0.892, 0.649) * (0.787 + 0.325 * nuvem(5.0 * p));
	vec3 lua = mix(vec3(0.162, 0.233, 0.384), tom, luz);
	vec3 halo = vec3(0.426, 0.599, 1.0) * (0.351 * exp(-r * 0.765) + 0.41 * exp(-abs(r - 1.0) * 9.0));
	return mix(fundo + halo, lua, disco);
}

vec3 coroa(vec2 p, vec3 fundo) {
	float r = length(p);
	float angulo = atan(p.y, p.x);
	float veios = ruido(15.9 * p / max(r, 0.3) + 0.079 * instante);
	float raios = pow(abs(sin(37.0 * angulo + 8.066 * veios)), 12.0);
	float t = abs(r - 1.0);
	vec3 fogo = vec3(1.0, 0.471, 0.161) * (0.643 + 0.431 * veios);
	vec3 aura = fogo * (exp(-t * 1.246) + (raios * 0.497 + veios) * exp(-t * 3.116));
	aura += vec3(1.0, 0.914, 0.553) * (1.96 * exp(-t * 19.3) + 0.977 * exp(-t * 6.3));
	aura += vec3(1.0, 0.837, 0.536) * exp(-length(p - vec2(0.837, 0.529)) * 5.1) * 1.62;
	vec3 sombra = vec3(0.05, 0.025, 0.082) + vec3(0.116, 0.034, 0.018) * pow(min(1.0, r), 5.1);
	if (parcial) {
		float borda = length(p - vec2(0.683, 0.241));
		float luz = smoothstep(0.981, 1.016, borda);
		vec3 face = vec3(1.03, 0.79, 0.56) * (0.82 + 0.283 * nuvem(5.6 * p));
		sombra = mix(vec3(0.125, 0.068, 0.192), face, luz);
		aura *= 0.16 + 0.64 * luz;
	}
	return mix(sombra, fundo + aura, smoothstep(0.973, 1.014, r));
}

void fragment() {
	vec2 p = vec2((UV.x - 0.5) * 17.37, (1.0 - UV.y) * 4.83 - 0.253);
	float faixa = 1.0 - smoothstep(-0.324, 2.965, p.y);
	vec3 cima = eclipse ? vec3(0.099, 0.037, 0.164) : vec3(0.018, 0.042, 0.147);
	vec3 baixo = eclipse ? vec3(0.921, 0.33, 0.123) : vec3(0.064, 0.392, 0.568);
	if (parcial) {
		cima = vec3(0.065, 0.045, 0.20);
		baixo = vec3(0.678, 0.249, 0.426);
	}
	vec3 base = mix(cima, baixo, faixa);
	float via = exp(-0.553 * abs(p.y - 2.179 - p.x * 0.449));
	float nebulosa = nuvem(p * vec2(0.83, 1.981) + vec2(0.007, 0.0) * instante);
	vec3 violeta = eclipse ? vec3(0.475, 0.131, 0.123) : vec3(0.293, 0.164, 0.488);
	base += violeta * via * (nebulosa - 0.123) + 0.223 * pow(nebulosa, 4.0);
	base += vec3(0.77, 0.872, 1.0) * (estrelas(p * 4.45, 0.083) + estrelas(p * 9.86, 0.138) * 0.642);
	vec2 raio = VERTEX.xy * (astro.z / VERTEX.z) - astro.xy;
	base = eclipse ? coroa(raio / 0.813, base) : luar(raio / 0.593, base);
	float nevoa = nuvem(vec2(p.x * 0.531 + instante * 0.023, p.y * 3.817));
	float nuvens = smoothstep(0.543, 0.89, nevoa) * (1.0 - smoothstep(0.689, 1.651, p.y));
	vec3 cor = eclipse ? vec3(1.0, 0.62, 0.21) : vec3(0.411, 0.611, 0.827);
	base = mix(base, cor, nuvens * 0.81);
	float fundo = 0.222 + 0.927 * nuvem(vec2(p.x * 0.571, 0.163));
	float frente = 0.063 + 0.675 * nuvem(vec2(p.x * 0.822, 6.014));
	base = mix(base, cima + baixo * 0.211, 1.0 - smoothstep(fundo, fundo + 0.031, p.y));
	base = mix(base, cima * 0.583, 1.0 - smoothstep(frente, frente + 0.024, p.y));
	vec2 janela = p * vec2(13.0, 17.0);
	float brilho = aleatorio(floor(janela));
	float distancia = length(fract(janela) - 0.5);
	float casas = smoothstep(0.79, 0.97, brilho) * (1.0 - smoothstep(0.04, 0.43, distancia));
	base += casas * vec3(1.0, 0.701, 0.316) * smoothstep(0.01, 0.09, frente - p.y);
	ALBEDO = base * (0.941 + 0.142 * aleatorio(floor(p * 218.0)));
}
