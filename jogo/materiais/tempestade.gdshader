shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D paisagem : source_color, filter_linear_mipmap, repeat_disable;
uniform float tempo;
float rnd(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
void fragment() {
	vec2 uv = UV;
	vec3 c = textureLod(paisagem, uv * vec2(0.78, 0.74) + vec2(0.11, 0.253), 3.44).rgb;
	c = mix(c * vec3(0.63, 0.9, 0.985), vec3(0.022, 0.119, 0.145), 0.375);
	for (int i = 1; i < 4; i++) {
		vec2 q = UV * vec2(83.0, 5.0) * float(i);
		q.x += q.y * float(i) * 0.24;
		q.y -= tempo * (0.47 + rnd(vec2(floor(q.x), 0.43)) * 1.7);
		float gota = (1.0 - smoothstep(0.0, 0.09, abs(fract(q.x) - 0.5))) * pow(fract(q.y), 3.0) *
		             step(0.75, rnd(floor(q)));
		c += gota * vec3(0.082, 0.171, 0.22);
	}
	ALBEDO = c;
}
