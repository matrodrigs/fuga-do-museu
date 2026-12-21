shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, cull_disabled;
uniform sampler2D reflexo : hint_screen_texture, filter_linear, repeat_disable;
uniform float tempo;
uniform float dia;
varying vec2 local;

void vertex() {
	local = VERTEX.xz;
}

float ruido(vec2 p) {
	vec2 base = floor(p);
	vec2 f = smoothstep(vec2(0.0),vec2(1.0),fract(p));
	vec3 k = vec3(0.1031,0.1030,0.0973);
	vec4 a = fract((base.x + vec4(0.0,1.0,0.0,1.0)) * k.x);
	vec4 b = fract((base.y + vec4(0.0,0.0,1.0,1.0)) * k.z);
	vec4 v = fract((a+b) * (1.0 + a*b) * 141.26);
	return mix(mix(v.x,v.y,f.x),mix(v.z,v.w,f.x),f.y)-0.5;
}

void fragment() {
	vec2 p = local * vec2(0.5,2.2);
	float a = ruido(p + tempo*vec2(0.33,0.56));
	float b = ruido(2.8*p - vec2(tempo,0.7*tempo));
	float c = ruido(0.47*p + vec2(0.0,tempo*0.3));
	float onda = (a+0.49*b+0.33*c);
	float peso = smoothstep(-5.2,32.0,local.y);
	vec2 desvio = vec2(0.013*a+0.004*b,0.085*onda) * (0.18+1.2*peso);
	vec3 cor = texture(reflexo, SCREEN_UV + desvio).rgb;
	vec3 base = mix(vec3(0.008,0.112,0.129),vec3(0.057,0.273,0.33),dia);
	cor = mix(cor*vec3(0.96,0.94,0.95),base,0.2+0.43*peso);
	cor += vec3(0.19,0.26,0.28)*(onda*0.47 + b*0.21);
	cor += vec3(0.95,0.68,0.32) * smoothstep(0.44,0.66,onda) * (0.32+cor.r);
	float horizonte = smoothstep(70.0,310.0,-local.y);
	vec3 bruma = mix(vec3(0.049,0.169,0.189),vec3(0.985,0.705,0.441),dia);
	ALBEDO = mix(cor,bruma,0.72*horizonte);
	ALPHA = 1.0;
}
