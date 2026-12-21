shader_type spatial;
varying vec2 posicion;
void vertex() {
	posicion = VERTEX.xz;
}
void fragment() {
	vec2 p = posicion;
	float r = length(p);
	float ang = atan(p.y, p.x);
	float fase = r * 45.0 - 4.3 * TIME + 0.52 * sin(ang * 7.0 + TIME * 0.8) + 0.31 * cos(ang * 13.0 - TIME);
	float luz = smoothstep(0.56, 0.99, sin(fase)) * (0.41 + 0.37 * cos(ang * 5.0 + TIME));
	float espuma = smoothstep(0.73, 1.0, cos(14.0 * ang)) * exp(-abs(r - 0.899) * 17.0);
	float eco = sin(93.0 * r - 6.0 * TIME + 2.5 * sin(ang * 2.0 + TIME)) * 0.5 + 0.5;
	ALBEDO = vec3(0.012, 0.128, 0.13) + vec3(0.08, 0.18, 0.17) * (luz + 0.42 * eco) +
	         vec3(0.22, 0.42, 0.41) * espuma * eco;
	EMISSION = 0.36 * ALBEDO;
	ROUGHNESS = 0.26;
	SPECULAR = 0.56;
}
