shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform float intensidade = 0.82;
void fragment() {
	ALBEDO = vec3(0.001, 0.006, 0.007);
	ALPHA = intensidade * (1.0 - smoothstep(0.0, 1.0, length(UV * 2.0 - 1.0)));
}
