shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;

uniform sampler2D textura : repeat_enable, filter_linear_mipmap;
uniform sampler2D panorama : source_color, filter_linear, repeat_disable;
uniform float rumo;
uniform float tempo;
uniform float distancia;
uniform float centro;
uniform float potencia;
varying vec2 ponto;

void vertex() {
	vec2 v = VERTEX.xz;
	v *= 1.0 + dot(v,v) * 0.00092;
	VERTEX.xz = v;
	ponto = v + vec2(0.0,centro);
	VERTEX.y = 0.031*sin(ponto.x*1.3+ponto.y+1.55*tempo)
		+ 0.019*sin(3.4*ponto.x-0.84*ponto.y-2.5*tempo)
		+ 0.012*sin(5.4*ponto.y+2.9*tempo);
}

void fragment() {
	vec3 ray = (INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz;
	vec2 p = ponto;
	float t = tempo;
	float horizonte = smoothstep(0.0,0.15,-ray.y);
	vec2 onda = p*vec2(0.024,0.063);
	float a = texture(textura, onda + vec2(t*0.024,-0.016*t), -0.46).r-0.5;
	float b = texture(textura, onda.yx*vec2(2.7,3.56) + vec2(t*0.043,t*0.024)).r-0.5;
	float c = texture(textura, onda*vec2(7.1,6.5) - vec2(t*0.045,t*0.11)).r-0.5;
	float lento = texture(textura,onda * vec2(0.19,0.31)-vec2(0.01,0.028)*t).r-0.5;
	float r = a + 0.52*b + 0.31*c + 0.45*lento;
	float angulo = atan(-ray.x,ray.z)-rumo;
	float u = 0.5 + atan(sin(angulo),cos(angulo))*0.82;
	float x = 0.5 + 0.505 * tanh((u - 0.5)*2.01);
	float reflexo = x - 0.703 + 0.18*r;
	float sol = exp(-abs(reflexo)*30.0)*(0.35+1.95*smoothstep(-0.07,0.38,b+a));
	vec2 uv = vec2(x+0.026*b,0.569+0.22*r+ray.y*0.32+0.063*lento);
	vec3 luzes = texture(panorama,clamp(uv,vec2(0.0,0.312),vec2(1.0,0.607))).rgb;
	vec3 cor = mix(vec3(0.017,0.165,0.185),vec3(0.003,0.056,0.093),smoothstep(-0.13,0.53,-ray.y));
	cor += (0.31*r + 0.023)*vec3(0.28,0.96,1.14);
	cor += luzes*vec3(0.75,0.61,0.61)*(1.0-0.76*horizonte);
	cor += vec3(0.94,0.65,0.28)*sol*(0.85+ray.y*0.67);
	cor += vec3(0.34,0.66,0.7)*smoothstep(0.35,0.55,r);
	float cais = smoothstep(-2.2,-1.1,p.y)*(1.0-smoothstep(13.0,15.0,p.y));
	cor *= 1.0-0.64*cais*exp(-0.65*abs(p.x-2.25));
	cor += vec3(1.0,0.56,0.14)*cais*exp(-abs(p.x-0.89+r)*3.1)*smoothstep(-0.08,0.4,a+b);
	float s = max(-p.y,0.0);
	float z = distancia+p.y;
	float eixo = 10.0*(cos(0.045*s)-1.0);
	float lateral = abs(p.x-eixo);
	float sombra = length(vec2(lateral*0.67,(z-0.45)*0.259));
	cor *= mix(0.18,1.0,smoothstep(0.36,1.31,sombra+0.39*r));
	float cauda = max(z+1.2,0.0);
	float largura = 0.78+cauda*0.202;
	float espuma = 0.23 + cauda*0.06;
	float borda = (lateral-largura)/espuma + 1.75*r;
	float onda_v = exp(-abs(borda)*1.12) + 0.37*exp(-abs(borda-1.72)*2.5);
	float motor = (1.0-smoothstep(0.2,1.28,lateral/(1.0+0.068*cauda)+0.74*r))*exp(-cauda*0.041);
	float faixa = 1.0-smoothstep(0.4,1.2,lateral/largura+r);
	float esteira = (onda_v+motor+0.25*faixa)*smoothstep(-1.8,-0.28,z+r);
	esteira *= potencia * (1.0-smoothstep(0.0,3.5,p.y)) * exp(-cauda*0.013);
	float flocos = texture(textura,p*0.42+vec2(t*0.067,-t*0.083)).r;
	float espuma_viva = smoothstep(0.04,1.28,esteira*(0.6+flocos+1.37*b+0.9*c));
	cor += vec3(0.014,0.15,0.165)*esteira;
	cor = mix(cor,vec3(0.64,0.875,0.859)+0.34*vec3(1.0,0.5,0.21)*sol,espuma_viva*0.91);
	ALBEDO = mix(vec3(0.044,0.172,0.189), cor, smoothstep(0.001,0.044,-ray.y));
}
