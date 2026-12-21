shader_type spatial;
render_mode unshaded, blend_add, cull_disabled;

uniform float instante;

void fragment() {
	float centro = 1.0 - abs(UV.x * 2.0 - 1.0);
	float pulso = smoothstep(0.36, 1.0, cos(21.0 * UV.y - 6.7 * instante));
	float brilho = (0.18 + 0.47 * pulso) * smoothstep(0.0, 0.64, centro) + 0.11 * centro;
	ALBEDO = vec3(0.48, 0.92, 0.86) * brilho;
	ALPHA = 1.0;
}
