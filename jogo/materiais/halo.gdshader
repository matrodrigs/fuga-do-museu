shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec4 cor : source_color;
uniform float dureza = 2.5;

void fragment() {
	float d = length(2.0 * UV - 1.0);
	float brilho = cor.a * pow(max(0.0, 1.0 - d), dureza);
	ALBEDO = cor.rgb * brilho;
	ALPHA = 1.0;
}
