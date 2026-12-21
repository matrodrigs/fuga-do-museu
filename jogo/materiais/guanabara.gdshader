shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;

uniform sampler2D panorama : source_color, filter_linear_mipmap, repeat_disable;
uniform float giro;

void fragment() {
	vec3 raio = (INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz;
	float azimute = atan(raio.x, -raio.z) + giro;
	float escala = 1.65;
	vec2 uv = vec2(0.46 + azimute * escala * 0.542, 0.559 - abs(raio.y) * escala);
	if (uv.x < 0.11) {
		uv.x = 0.11 * exp((uv.x - 0.11) / 0.11);
	}
	uv.y = abs(uv.y);
	vec3 baia = texture(panorama, uv).rgb;
	vec2 eixo = (uv - vec2(0.703,0.267)) * vec2(1.78,1.0);
	float distancia = length(eixo);
	float lua = exp(-distancia * 5.5);
	float horizonte = exp(-abs(uv.y - 0.55) * 7.0);
	vec3 noite = baia * vec3(0.86,0.94,1.15) + vec3(0.04,0.015,0.07) * horizonte;
	noite += vec3(0.34,0.17,0.04) * lua;
	ALBEDO = noite;
}
