shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

void fragment() {
	float fim = 1.0 - smoothstep(0.56, 1.0, UV.x);
	float lateral = pow(max(0.0, sin(UV.y * 3.14159)), 0.42);
	ALBEDO = vec3(1.0, 0.59, 0.18) * fim * (0.17 + 0.33 * lateral);
	ALPHA = 1.0;
}
