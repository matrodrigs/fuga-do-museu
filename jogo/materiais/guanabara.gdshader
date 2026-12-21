shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;

uniform sampler2D panorama : source_color, filter_linear_mipmap, repeat_disable;
uniform float dia;
uniform float giro;
uniform float claridade;

void fragment() {
	vec3 raio = (INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz;
	float azimute = atan(raio.x, -raio.z) + giro;
	float escala = 1.65 + 0.17 * dia;
	vec2 uv = vec2(0.46 - 0.052 * dia + azimute * escala * 0.542, 0.559 - abs(raio.y) * escala);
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
	float nuvem = smoothstep(0.045,0.215,baia.g - baia.r * 0.62);
	vec3 ceu = mix(vec3(0.25,0.54,0.65),vec3(1.0,0.63,0.36),smoothstep(0.01,0.54,uv.y));
	vec3 aurora = mix(baia * vec3(0.67,0.62,0.81) + vec3(0.22,0.16,0.22),ceu + baia * 0.23,nuvem);
	aurora += vec3(0.26,0.12,0.07) * horizonte + vec3(0.84,0.54,0.19) * lua + vec3(0.33,0.26,0.14) * baia.r;
	aurora *= vec3(0.91,0.83,0.88) + vec3(0.122,0.15,0.11)*claridade;
	aurora += vec3(0.17,0.11,0.15)*lua*claridade;
	ALBEDO = mix(noite,aurora,dia);
}
