varying vec2 posicao;

void vertex() {
	posicao = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float ruido(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

float faixa(float d, float largura) {
	return 1.0 - smoothstep(largura, largura + fwidth(d), abs(d));
}
