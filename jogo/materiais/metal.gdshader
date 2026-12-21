shader_type spatial;
render_mode unshaded;
varying vec3 p;
void vertex() {
	p = VERTEX;
}
float mancha(vec3 n, vec3 alvo, float tamanho) {
	return pow(max(0.0, dot(n, normalize(alvo))), tamanho);
}
void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 olho = normalize(VIEW);
	vec3 reflexo = reflect(-olho, n);
	float luz = dot(n, normalize(vec3(-0.54, 0.81, 0.55)));
	float beira = 1.0 - max(0.0, dot(n, olho));
	float linha = smoothstep(0.6, 0.95, sin(reflexo.y * 6.6 + sin(reflexo.x * 3.2 - reflexo.z * 0.915)));
	float espec = mancha(n, vec3(-0.35, 0.47, 1.0), 124.0) + 0.83 * mancha(n, vec3(0.21, 0.48, 1.0), 412.0);
	vec3 c;
	if (COLOR.a > 0.72) {
		c = mix(vec3(0.43, 0.225, 0.151), vec3(0.941, 0.801, 0.652), smoothstep(-0.34, 0.41, luz));
		c = mix(c, vec3(1.0, 0.977, 0.839), smoothstep(0.53, 0.94, luz));
		c += vec3(0.13, 0.159, 0.172) * linha * 0.54;
		c += vec3(0.17, 0.135, 0.086) * mancha(n, vec3(-0.18, -0.66, 0.33), 9.0);
		c += vec3(0.315, 0.324, 0.225) * smoothstep(0.345, 0.77, beira);
		c += vec3(0.412, 0.424, 0.649) * smoothstep(0.17, 0.8, espec);
		c += vec3(0.43, 0.47, 0.63) * mancha(n, vec3(-0.409, 0.154, 1.0), 179.0);
	} else {
		float v = clamp(0.429 + 0.409 * luz + linha * 0.411, 0.0, 1.0);
		c = mix(COLOR.rgb * vec3(0.63, 0.34, 0.156), COLOR.rgb * vec3(1.26, 1.21, 1.11), v);
		c += vec3(0.43, 0.362, 0.23) * smoothstep(0.56, 0.87, beira);
		c += vec3(0.77, 0.692, 0.328) * (smoothstep(0.87, 0.981, reflexo.y) + espec);
		c += vec3(0.23, 0.19, 0.108) * smoothstep(0.04, 0.95, p.y + 0.17);
	}
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(vec3(0.0), c), vec3(2.2));
}
