shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform float dia;
varying vec3 local;
varying vec3 face;

void vertex() {
	local = VERTEX;
	face = NORMAL;
}

void fragment() {
	vec3 p = local;
	vec3 n = normalize(face);
	vec3 tinta = pow(COLOR.rgb,vec3(0.4545));
	float luz = max(0.0,dot(n,vec3(0.781,0.57,0.25)));
	float alto = smoothstep(1.0,24.0,p.y);
	float distancia = smoothstep(5.0,35.0,abs(p.x));
	float coluna = abs(mod(abs(p.x)-9.4+2.8,5.6)-2.8);
	float lampiao = exp(-0.45*length(vec3(coluna,p.y-5.68,p.z-13.76)));
	float arco = exp(-0.28 * length(vec3(abs(p.x)-4.4,p.y-6.7,p.z-6.7)));
	float vitral = exp(-0.33*length(p-vec3(0.0,11.6,6.3)));
	float teto = smoothstep(18.4,22.5,p.y);
	vec3 azul = vec3(0.33,0.56,0.73) * (0.65 + 0.33*alto + 0.6*luz + 0.17*n.y);
	vec3 sol = vec3(0.51,0.61,0.74) + vec3(1.36,0.99,0.64) * (luz + alto*0.22);
	vec3 cor = tinta * mix(azul,sol,dia);
	cor += tinta * vec3(1.45,0.85,0.35) * (arco+vitral+lampiao)*(1.0-dia*0.76);
	if (tinta.r > 0.6) {
		float metal = smoothstep(0.7,0.9,tinta.r);
		float reflexo = pow(max(0.0,dot(n,vec3(0.35,0.26,0.9))),8.0);
		cor = tinta * vec3(1.0,0.89,0.75) * (0.28+0.26*metal + 0.25*dia + 0.38*luz + 0.36*reflexo + 0.29*n.y + 0.63*vitral+0.44*arco);
		if (tinta.r > 0.91 || (tinta.r > 0.85 && tinta.g < 0.64)) {
			float faixa = 0.62 + 0.245 * cos(p.y*0.84+1.8) + 0.084*sin(p.x*5.6) + 0.095*cos(2.51*p.x-0.27*p.y);
			cor = tinta * faixa * vec3(1.35,0.94,0.64) + vec3(0.28,0.165,0.046)*vitral;
			cor = mix(cor,vec3(0.34,0.31,0.33) + tinta * 0.38 * faixa,dia);
		}
		if(tinta.r > 0.97) {
			cor = vec3(1.0,0.935,0.667) + vec3(0.0,0.12,0.18)*smoothstep(0.66,0.8,tinta.b);
		}
	} else {
		cor += vec3(0.02,0.20,0.22) * teto * luz;
	}
	float centro = 1.0 - smoothstep(6.0,8.0,abs(p.x));
	float recuo = (1.0 - smoothstep(5.6,6.7,p.z))*centro;
	cor *= 1.0 - 0.31 * distancia - 0.28*recuo;
	float friso = abs(abs(p.x) - 5.48);
	float sombra = 1.0 - 0.58 * exp(-friso * 1.25);
	cor *= mix(1.0,sombra, 1.0 - smoothstep(6.0,6.68,p.z));
	float raio = length(p.xy-vec2(0.0,11.1));
	float relevo = smoothstep(11.02,11.51,p.y) * (1.0-smoothstep(6.03,6.24,p.z));
	cor *= 1.0 - relevo*0.51*(exp(-abs(raio-4.13)*3.4)+exp(-abs(raio-5.44)*4.2));
	float canto = exp(-abs(abs(p.x)-4.35)*2.2)*smoothstep(4.0,6.0,p.y)*(1.0-smoothstep(10.0,14.0,p.y));
	cor += vec3(0.40,0.28,0.06) * canto * (1.0-dia);
	cor *= 1.0 - 0.21 * exp(-abs(p.y - 9.45)*2.0)*centro;
	cor += vec3(0.96,0.65,0.32) * exp(-abs(length(p.xy-vec2(0.0,11.52))-1.98)*3.3) * 0.4;
	cor += vec3(0.0,0.034,0.049)*distancia + vec3(0.029,0.033,0.031)*dia;
	float neblina = (distancia*0.3 + 0.5*exp(-0.45*abs(p.y))) * (0.52+0.48*dia);
	ALBEDO = mix(cor,mix(vec3(0.045,0.15,0.18),vec3(0.89,0.53,0.34),dia),neblina);
}
