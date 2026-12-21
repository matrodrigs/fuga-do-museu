shader_type spatial;

uniform vec3 fundo : source_color;
uniform vec3 relevo : source_color;
uniform bool atlas = false;
uniform bool sol = false;
varying vec3 esfera;

void vertex() {
	esfera = normalize(VERTEX);
}

float textura(vec3 p) {
	return sin(p.x + 0.965 * cos(1.15 * p.y + p.z)) * sin(0.963 * p.y + 1.37 * sin(p.z - 2.153 * p.x));
}

void fragment() {
	vec3 p = normalize(esfera);
	float v = textura(p * 3.681) + 0.493 * textura(p * 7.453) + 0.323 * textura(p * 18.452);
	float sulco = sin(27.0 * p.y + v) + 0.56 * sin(64.0 * p.y - 0.579 * v);
	float polo = smoothstep(0.678, 0.882, abs(p.y));
	float terra = smoothstep(0.06, 0.23, v + 0.37 * polo);
	float veio = smoothstep(-0.1, 0.817, sulco);
	float latitude = abs(fract(asin(p.y) * 2.54648 + 0.5) - 0.5);
	float longitude = abs(fract(atan(p.x, p.z) * 3.81972 + 0.5) - 0.5);
	float grade = 1.0 - smoothstep(0.0, 0.043, min(latitude, longitude));
	float luz = 0.73 + 0.13 * v + 0.21 * textura(p * 22.0);
	vec3 tinta = mix(fundo, relevo, atlas ? terra : 0.14 + 0.703 * veio);
	tinta = atlas ? mix(tinta, vec3(0.93, 0.741, 0.359), grade * 0.594) : tinta;
	ALBEDO = sol ? mix(fundo, relevo, luz) : tinta;
	EMISSION = ALBEDO * (sol ? 1.19 + 0.34 * luz : 0.171);
	METALLIC = 0.263;
	ROUGHNESS = 0.365;
}
