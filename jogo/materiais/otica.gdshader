shader_type spatial;
render_mode depth_test_disabled, depth_draw_never, unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D imagem : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D profundidade : hint_depth_texture, filter_nearest, repeat_disable;
uniform float distancia = 2.5;
uniform float abertura = 4.4;
uniform float forca = 0.0;
uniform vec3 lanterna;
uniform vec3 destino;
uniform float potencia = 0.0;
uniform float calor = 0.0;
uniform float exposicao = 1.0;
void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}
float neblina(vec3 raio, vec3 origem, vec3 alvo, float limite) {
	float alcance = max(0.01, length(alvo - origem));
	vec3 eixo = (alvo - origem) / alcance;
	float c = dot(raio, eixo);
	float eixo0 = dot(origem, eixo);
	float ang = max(0.00001, 1.0 - c * c);
	float t = clamp((dot(raio, origem) - eixo0 * c) / ang, 0.0, limite);
	float u = clamp(t * c - eixo0, 0.0, alcance);
	float raio_max = 0.041 + 0.158 * alcance;
	float afastamento = length(t * raio - origem - u * eixo);
	if (afastamento > raio_max * 1.34) {
		return 0.0;
	}
	float margem = min(alcance * 1.22, (0.16 + 0.218 * u) / sqrt(ang));
	float ini = max(0.0, t - margem);
	float passo = (min(t + margem, limite) - ini) / 14.0;
	float luz = 0.0;
	for (int i = 0; i < 14; i++) {
		vec3 p = raio * (ini + passo * (float(i) + 0.5)) - origem;
		float x = dot(p, eixo);
		float d = length(p - x * eixo);
		float f = d / (0.047 + 0.175 * max(0.0, x));
		float g = smoothstep(0.0, 0.055, x) * (1.0 - smoothstep(alcance - 0.53, alcance + 0.11, x));
		float bruma = (1.0 - smoothstep(0.55, 1.0, f)) * 0.57 + 0.43 * exp(-f * f * 3.25);
		luz += g * bruma / (0.126 + 0.522 * abs(x));
	}
	return min(0.715, passo * luz * 0.281);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float d = textureLod(profundidade, uv, 0.0).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ponto = vec3(uv, d) * 2.0 - 1.0;
#else
	vec3 ponto = vec3(uv * 2.0 - 1.0, d);
#endif
	vec4 olho = INV_PROJECTION_MATRIX * vec4(ponto, 1.0);
	float z = abs(olho.z / olho.w);
	float erro = abs(distancia - z) / max(0.08, z);
	float coc = clamp((erro - 0.025) * abertura, 0.0, 1.0);
	float nivel = coc * 3.65;
	vec3 cor = textureLod(imagem, uv, nivel).rgb;
	if (coc > 0.22) {
		vec3 acc = cor;
		float peso = 1.0;
		for (int i = 0; i < 16; i++) {
			float fase = float(i) * 2.39996;
			vec2 delta = vec2(cos(fase), sin(fase)) * vec2(0.0066, 0.0117) * sqrt((0.5 + float(i)) / 16.0) * coc;
			vec3 sample_c = textureLod(imagem, uv + delta, nivel * 0.86).rgb;
			float w = 1.0 + pow(dot(sample_c, vec3(0.28, 0.56, 0.16)), 3.0) * 2.75;
			acc += sample_c * w;
			peso += w;
		}
		cor = mix(cor, acc / peso, smoothstep(0.22, 0.84, coc));
	}
	vec3 brilho = textureLod(imagem, uv, 4.3).rgb;
	vec3 fundo = vec3(0.006, 0.047, 0.051);
	float l = dot(cor, vec3(0.31, 0.56, 0.13));
	cor = max(vec3(0.0), (cor - 0.31) * 1.085 + 0.295);
	cor += fundo * (1.0 - smoothstep(0.12, 0.52, l));
	cor += brilho * brilho * 0.133;
	cor *= mix(vec3(0.98, 1.0, 1.056), vec3(1.07, 1.0, 0.86), clamp(l + 0.25 * calor, 0.0, 1.0));
	vec2 periferia = (uv - 0.5) * vec2(1.55, 1.82);
	cor *= exposicao * (1.0 - 0.235 * smoothstep(0.26, 1.16, dot(periferia, periferia)));
	cor = mix(cor, vec3(0.91, 0.73, 0.49), smoothstep(0.82, 1.39, l) * 0.101);
	if (potencia > 0.001) {
		vec3 mundo = (INV_VIEW_MATRIX * vec4(olho.xyz / olho.w, 1.0)).xyz;
		vec3 dir = mundo - CAMERA_POSITION_WORLD;
		float ar = neblina(
		    normalize(dir), lanterna - CAMERA_POSITION_WORLD, destino - CAMERA_POSITION_WORLD, length(dir));
		cor = mix(cor, vec3(1.0, 0.729, 0.289), ar * potencia);
	}
	ALBEDO = cor;
	ALPHA = forca;
}
