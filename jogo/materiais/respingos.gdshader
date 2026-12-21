shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform float tempo;
uniform float potencia;
varying float densidade;
varying float brilho;

void vertex() {
	vec4 r = INSTANCE_CUSTOM;
	float idade = fract(tempo*(1.41+1.66*r.y)+r.x);
	float lado = r.z > 0.5 ? 1.0 : -1.0;
	float energia = 1.0-r.y;
	float h = 4.0*idade*(1.0-idade);
	float origem = fract(r.x*26.67);
	float l = 0.94+0.26*origem+idade*(0.47+1.43*energia)*potencia;
	vec3 p = vec3(lado*l,0.025+h*(0.21+0.75*energia*r.w)*potencia,
		-1.34+origem*3.18+idade*(3.2+5.92*energia)*potencia);
	float raio = mix(0.014,0.098,r.w*r.w)*h;
	vec3 local = (MODELVIEW_MATRIX * vec4(p,1.0)).xyz;
	local.xy += VERTEX.xy * vec2(raio,raio*(0.68+r.z));
	VERTEX = local;
	MODELVIEW_MATRIX = mat4(1.0);
	densidade = potencia * h * (0.91-0.61*r.w);
	brilho = r.y;
}

void fragment() {
	vec2 uv = UV*2.0-1.0;
	ALBEDO = mix(vec3(0.49,0.88,0.89),vec3(1.0,0.967,0.83),brilho);
	ALPHA = densidade*(1.0-smoothstep(0.08,1.0,dot(uv,uv)));
}
