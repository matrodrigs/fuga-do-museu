shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 p;
void vertex() {
	p = VERTEX;
}
float grao(vec3 v) {
	v = fract(v * vec3(0.1031, 0.1097, 0.1537));
	v += dot(v, v.zxy + 19.48);
	return fract((v.x + v.y) * v.z);
}
void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 r = reflect(-normalize(VIEW), n);
	float sol = clamp(dot(n, normalize(vec3(-0.7, 0.51, 0.18))) * 0.6 + 0.51, 0.0, 1.0);
	float v = sin(6.0 * r.x - 1.3 * r.y);
	float jato = smoothstep(0.5, 1.0, v) * 0.29 + 0.83 * exp(-9.0 * abs(r.x - 0.4 * r.y + 0.475));
	float luz = pow(max(0.0, dot(n, normalize(vec3(-0.36, 0.29, 0.77)))), 34.0);
	float f = 1.0 - abs(dot(n, normalize(VIEW)));
	vec3 c = COLOR.rgb;
	float gr = grao(floor(p * 962.0)) - 0.5;
	if (COLOR.a < 0.72) {
		c *= 0.49 + 0.492 * sol + 0.49 * jato * sol + 0.052 * gr;
		c += vec3(0.515, 0.396, 0.205) * (luz + jato * (0.338 + 0.445 * sol) + 0.63 * f * f);
		c += vec3(0.097, 0.056, 0.014) * smoothstep(0.65, 0.89, sin(11.0 * p.x + 5.0 * p.y - 0.5 * r.x));
	} else {
		c *= 0.65 + 0.41 * sol + 0.374 * jato + 0.063 * gr;
		c += vec3(0.09, 0.12, 0.122) * (jato * 0.25 + f * 0.37 + 0.31 * luz);
	}
	c *= 0.944 - 0.18 * p.x + 0.091 * p.y;
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(c, vec3(0.0)), vec3(2.2));
}
