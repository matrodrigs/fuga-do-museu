shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D pintura : source_color, filter_linear_mipmap;
uniform vec2 meia_foto;
uniform float passagem = 0.0;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

vec3 esmaltado(vec3 centro, vec3 n, vec4 tinta, vec3 v) {
	n = faceforward(n, -v, n);
	vec3 r = reflect(-v, n);
	vec3 luz = normalize(vec3(-0.64, 0.45, 0.47));
	float sol = max(0.0, dot(n, luz));
	float brilho = max(0.0, dot(r, luz));
	float polimento = sin(8.0 * r.x + 6.0 * centro.x - 2.8 * r.y + 0.3 * passagem);
	float abajur = exp(-6.0 * abs(r.x - 0.49 * r.y + 0.63));
	float sombra = 0.937 - 0.43 * centro.x + 0.21 * centro.y;
	vec3 c = tinta.rgb;
	if (tinta.a < 0.72) {
		c *= 0.58 + 0.535 * sol + 0.18 * polimento;
		c += vec3(0.54, 0.38, 0.17) * (pow(brilho, 8.0) + 1.21 * abajur + 0.31 * pow(max(0.0, 1.0 - dot(n, v)), 3.0));
		c += vec3(0.68, 0.39, 0.2) * pow(max(0.0, polimento), 12.0) * sol;
	} else {
		float sulco = sin(269.0 * (centro.x - centro.y) + sin(74.0 * (centro.x + centro.y)));
		c *= 0.71 + 0.31 * sol + 0.11 * polimento + 0.054 * sulco;
		c += vec3(0.189, 0.149, 0.088) * (0.61 * abajur + pow(brilho, 24.0));
		c += vec3(0.11, 0.19, 0.22) * pow(max(0.0, polimento), 5.0) * 0.372;
	}
	return c * sombra;
}

vec3 fotografia(vec2 q, vec3 vista) {
	float r = dot(q, q);
	vec2 p = vec2(0.5, 0.467) + vec2(q.x * 0.487, -q.y * 0.49);
	vec3 impresso = texture(pintura, vec2(p.x, abs(p.y))).rgb;
	vec3 papel = texture(pintura, vec2(0.127 + 0.18 * p.x, abs(p.y) + 0.013)).rgb;
	impresso = mix(papel, impresso, smoothstep(-0.006, 0.002, p.y));
	float k = smoothstep(0.117, 0.959, dot(impresso, vec3(0.531, 0.348, 0.121)));
	vec3 base = mix(vec3(0.088, 0.052, 0.053), vec3(1.0, 0.853, 0.634), k);
	vec3 c = mix(base, impresso, 0.473);
	float luz = 0.95 - 0.121 * q.x + 0.023 * q.y - 0.115 * r;
	c *= luz;
	vec2 limite = (1.0 - abs(q - vec2(0.004, -0.009))) * meia_foto;
	float borda = min(min(limite.x, limite.y), 0.707 * (limite.x + limite.y - 0.026));
	c *= 1.0 - 0.42 * exp(-130.0 * max(borda, 0.0));
	vec2 janela = (q - 0.5) * 0.665 + vista.xy * 0.443 + 0.068 * r * q;
	float u = janela.x - 0.37 * janela.y + passagem * 0.31;
	float refl = exp(-pow(abs(u + 0.96) * 3.79, 2.0)) + 0.28 * exp(-pow(abs(u + 0.41) * 3.7, 2.0));
	float banda = smoothstep(0.183, 0.195, u) * (1.0 - smoothstep(0.232, 0.26, u));
	c += vec3(0.101, 0.158, 0.197) * refl * (0.77 + 0.23 * q.y);
	c += vec3(0.052, 0.071, 0.081) * banda;
	vec2 lampada = q * (1.0 + 0.18 * r) + vec2(0.826 - 0.64 * passagem, -0.28 - 0.17 * passagem);
	lampada.x -= 0.195 * lampada.y;
	float vidro = (1.0 - smoothstep(0.143, 0.221, abs(lampada.x))) *
	              (1.0 - smoothstep(0.176, 0.262, abs(lampada.y)));
	c += vec3(0.21, 0.114, 0.032) * (vidro * (0.64 + 0.21 * cos(78.0 * lampada.x)) +
	                                0.53 * exp(-dot(lampada, lampada) * 9.0));
	c += vec3(0.151, 0.117, 0.044) * (1.0 - smoothstep(0.0, 0.055, borda)) * max(0.0, dot(q, vec2(-0.85, 0.7)));
	c += vec3(0.045, 0.027, 0.007) * pow(max(0.0, 1.0 - abs(q.x + q.y * 0.72 + 0.8)), 2.0);
	return c;
}

void fragment() {
	vec3 c = COLOR.a < 0.1 ? fotografia(local.xy / meia_foto, VIEW) : esmaltado(local, normalize(NORMAL), COLOR, VIEW);
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(c, vec3(0.0)), vec3(2.2));
}
