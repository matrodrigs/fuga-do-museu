vec3 tez(bool farda, float valor) {
	vec3 sombra = farda ? vec3(0.289, 0.123, 0.065) : vec3(0.415, 0.184, 0.099);
	vec3 claro = farda ? vec3(0.753, 0.418, 0.196) : vec3(0.941, 0.59, 0.295);
	return mix(sombra, claro, clamp(valor, 0.0, 1.0));
}

float luz_da_pele(float incidencia, float lateral) {
	return 0.089 + 0.236 * smoothstep(-0.398, 0.287, incidencia) + 0.358 * smoothstep(-0.37, 0.877, incidencia) +
	       0.199 * smoothstep(0.26, 0.78, incidencia) + 0.126 * lateral;
}

float lateral_da_pele(vec3 normal) {
	return 0.5 + 0.5 * dot(normal, normalize(vec3(-0.69, 0.71, 0.36)));
}

vec3 reflexo_da_pele(float intensidade, float lateral) {
	return intensidade * vec3(0.265, 0.132, 0.053) * (0.2 + 0.8 * lateral);
}
