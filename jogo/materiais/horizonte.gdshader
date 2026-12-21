shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;

uniform sampler2D panorama : source_color, filter_linear, repeat_disable;
uniform float rumo;

void fragment() {
	vec3 d = (INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz;
	float angulo = atan(-d.x, d.z) - rumo;
	float x = 0.5 + atan(sin(angulo), cos(angulo)) * 0.82;
	float h = asin(clamp(d.y, -1.0, 1.0));
	float y = 0.573 - h * 1.373;
	x = 0.5 + 0.505 * tanh((x - 0.5)*2.01);
	vec2 uv = vec2(x, max(y, 0.0));
	vec3 cor = texture(panorama, uv).rgb;
	float lua = length((uv - vec2(0.703, 0.267)) * vec2(1.78, 1.0));
	cor *= vec3(0.81, 0.94, 1.18);
	cor += vec3(0.33,0.13,0.015) * exp(-lua*6.7);
	cor += vec3(0.038,0.018,0.055) * exp(-abs(y-0.55)*7.0);
	ALBEDO = mix(cor, vec3(0.012,0.106,0.14), smoothstep(0.565,0.614,y));
}
