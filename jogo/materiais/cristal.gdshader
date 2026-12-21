shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never;

void fragment() {
	float angulo = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float borda = pow(1.0 - angulo, 3.0);
	float eixo = UV.x - UV.y * 0.28 + CAMERA_POSITION_WORLD.x * 0.105;
	float reflexo = (1.0 - smoothstep(0.017, 0.023, abs(eixo - 0.095))) * 0.25;
	reflexo += (1.0 - smoothstep(0.054, 0.060, abs(eixo - 0.192))) * 0.17;
	reflexo += (1.0 - smoothstep(0.07, 0.08, abs(eixo - 0.89))) * 0.09;
	ALBEDO = mix(vec3(0.32, 0.76, 0.79), vec3(1.0, 0.96, 0.73), min(1.0, reflexo * 4.0));
	ALPHA = 0.048 + reflexo + 0.21 * borda;
}
