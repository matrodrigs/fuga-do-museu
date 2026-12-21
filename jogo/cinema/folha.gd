extends MeshInstance3D

const Mao = preload("res://personagens/mao.gd")
const TAMANHO := Vector2(0.694, 0.817)
const ALTURA := 0.048
const BORDA := Vector3(0.186, 0.0, 0.375)
const DIRECAO := Vector3(0.28, 0.0, 0.96)
const INICIO := 0.35
const PALMA := Basis(Vector3.UP, Vector3.BACK, Vector3.RIGHT)
const ATRASOS := [0.0, 0.046, 0.086, 0.14, 0.065]
const APOIO := [
	Vector3(0.190, 0.168, 0.053),
	Vector3(0.111, 0.150, 0.057),
	Vector3(0.125, 0.188, 0.069),
	Vector3(0.184, 0.272, 0.101),
	Vector3(0.453, -0.279, -0.558),
]
const PINCA := [
	Vector3(0.33749, 0.60393, 0.13409),
	Vector3(0.41932, 0.45954, 0.12815),
	Vector3(0.45616, 0.54319, 0.19887),
	Vector3(0.48188, 0.64778, 0.23283),
	Vector3(0.51932, -0.01626, -0.33436),
]
const ABERTURA := [
	Vector2(0.152, 0.02324),
	Vector2(0.035, 0.03242),
	Vector2(-0.034, -0.04686),
	Vector2(-0.166, -0.17026),
	Vector2(0.904, 0.18348),
]
const TORCAO := [
	Vector2(-0.03, 0.08741),
	Vector2(-0.013, -0.0397),
	Vector2(0.034, -0.08156),
	Vector2(0.123, -0.11179),
	Vector2(-0.398, -0.35111),
]

var desenho := ShaderMaterial.new()


func montar():
	var plano := PlaneMesh.new()
	plano.size = TAMANHO
	plano.subdivide_width = 36
	plano.subdivide_depth = 96
	mesh = plano
	name = "Estudo da lua"
	position.y = ALTURA
	extra_cull_margin = 0.46
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	desenho.shader = preload("res://materiais/rascunho.gdshader")
	desenho.set_shader_parameter("direcao", Vector2(DIRECAO.x, DIRECAO.z))
	desenho.set_shader_parameter("inicio", INICIO)
	var letras := SubViewport.new()
	letras.size = Vector2i(1536, 352)
	letras.disable_3d = true
	letras.transparent_bg = true
	letras.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(letras)
	_escrever(letras, "Helena Duarte", preload("res://fontes/allura.res"), 164, 125)
	_escrever(letras, "A   L U A     /     1 9 3 1", preload("res://fontes/jost.res"), 53, 299)
	letras.set_deferred("render_target_update_mode", SubViewport.UPDATE_ONCE)
	desenho.set_shader_parameter("letras", letras.get_texture())
	material_override = desenho


func _escrever(tela: SubViewport, frase: String, fonte: Font, corpo: int, linha: float):
	var texto := Label.new()
	texto.text = frase
	texto.add_theme_font_override("font", fonte)
	texto.add_theme_font_size_override("font_size", corpo)
	tela.add_child(texto)
	texto.position = Vector2(tela.size.x * 0.5, linha) - texto.get_minimum_size() * 0.5


func repousar():
	transform = Transform3D(Basis.IDENTITY, Vector3.UP * ALTURA)
	desenho.set_shader_parameter("arco", Vector2.ZERO)
	for chave in ["indicador", "medio", "anelar", "minimo", "polegar", "palma"]:
		desenho.set_shader_parameter(chave, Vector3.ONE * 2.0)


func _levantar(t: float):
	var dobrar := smoothstep(9.195, 9.902, t)
	var erguer := smoothstep(9.637, 10.623, t)
	var puxar := smoothstep(9.465, 10.398, t)
	var retirar := smoothstep(10.103, 10.88, t)
	var curvatura := 0.587 * dobrar - 0.298 * erguer + 0.169 * retirar
	var arco := 0.141 + 0.35 * dobrar + 0.167 * erguer
	desenho.set_shader_parameter("arco", Vector2(arco, curvatura))
	var cauda := smoothstep(9.636, 10.32, t)
	desenho.set_shader_parameter("ondulacao", cauda * (0.131 + 0.126 * sin(t * 9.81)))
	var eixo := Basis(Vector3.UP.cross(DIRECAO), -curvatura)
	var origem := DIRECAO * (INICIO - arco)
	if curvatura > 0.001:
		origem += (DIRECAO * sin(curvatura) + Vector3.UP * (1.0 - cos(curvatura))) * arco / curvatura
	else:
		origem += DIRECAO * arco
	var dobra := Transform3D(eixo, origem - eixo * (INICIO * DIRECAO))
	var giro := Vector3(-0.21 * erguer, -0.161 * puxar + 0.248 * retirar, -0.156 * erguer + 0.096 * retirar)
	var curso := Vector3(
		0.126 * puxar + 0.496 * retirar, ALTURA + 0.223 * erguer + 0.107 * retirar, 0.246 * puxar + 0.962 * retirar
	)
	transform = Transform3D(Basis.from_euler(giro), curso) * dobra


func _dedos(luva: Mao, t: float):
	for i in 5:
		var atraso: float = ATRASOS[i]
		var pouso := 1.0 - smoothstep(7.514, 7.811 + 0.7 * atraso, t)
		var fechar := smoothstep(8.271 - atraso, 9.174 + atraso, t)
		var pegar := sin(PI * fechar)
		var erguer := smoothstep(9.262 + atraso, 9.623 + atraso, t) - smoothstep(9.87, 10.673 + atraso, t)
		var curva: Vector3 = APOIO[i].lerp(PINCA[i], fechar)
		if i == 4:
			curva += Vector3(-0.139, 0.229, 0.24) * pegar + Vector3(-0.17, 0.07, 0.15) * pouso
			curva.x += 0.059 * (smoothstep(8.91, 9.112, t) - smoothstep(9.112, 9.246, t))
		else:
			curva += Vector3(-0.145, 0.16, 0.087) * pouso
			curva += Vector3(-0.174 + 0.088 * i, -0.169 + 0.086 * i, -0.051 + 0.05 * i) * pegar
			curva += Vector3(-0.04, 0.064, 0.042) * i * erguer
		var abrir := lerpf(ABERTURA[i].x, ABERTURA[i].y, fechar) + (1.5 - i) * (0.033 * pouso + 0.026 * pegar)
		luva.dobrar(i, curva, abrir, lerpf(TORCAO[i].x, TORCAO[i].y, fechar))


func animar(t: float, luva: Mao, manga: Node3D, escala: float):
	_levantar(t)
	_dedos(luva, t)
	var pouso := 1.0 - smoothstep(7.454, 7.828, t)
	var toque := smoothstep(7.665, 8.08, t) - smoothstep(8.08, 8.484, t)
	var deslizar := smoothstep(8.056, 8.975, t)
	var curva := sin(PI * deslizar)
	var virar := smoothstep(8.208, 9.211, t)
	var arco := sin(PI * virar)
	var contorno := smoothstep(8.463, 8.891, t) - smoothstep(8.961, 9.253, t)
	var fechar := smoothstep(8.951, 9.271, t)
	var apoio := Vector3(0.012, 0.056 / escala, 0.058)
	var punho := apoio.lerp(BORDA + Vector3(0.05394, 0.02128, 0.12228) / escala, deslizar)
	punho += Vector3(0.087, 0.063, 0.146) * pouso + Vector3(-0.018, 0.0, -0.054) * toque
	punho += Vector3(-0.013, 0.022, 0.024) * curva + Vector3(0.011, 0.002, 0.055) * contorno
	punho.y += 0.011 * arco + 0.02 * (smoothstep(8.297, 8.736, t) - smoothstep(8.766, 8.921, t))
	var angulo := lerpf(0.184, 0.28499, virar) + 0.108 * pouso + 0.135 * curva - 0.059 * toque
	var altura := (
		lerpf(0.199, -0.25504, virar) - 0.094 * arco + 0.142 * curva * smoothstep(8.283, 8.52, t) + 0.053 * pouso
	)
	var rolar := lerpf(-0.034, 0.28448, virar) - 0.033 * curva + 0.145 * pouso
	var pulso := Basis(Vector3.UP, angulo) * Basis(Vector3.RIGHT, -altura)
	var eixo := pulso * PALMA * Basis(Vector3.UP, rolar)
	var mao := Transform3D(eixo.scaled_local(Vector3.ONE / escala), punho)
	luva.transform = transform * mao
	var ante := Basis(Vector3.UP, angulo + 0.11 * curva - 0.051 * fechar)
	ante *= Basis(Vector3.RIGHT, -altura - 0.289 * virar + 0.071 * toque)
	ante *= PALMA * Basis(Vector3.UP, 0.76 * rolar)
	manga.transform = transform * Transform3D(ante.scaled_local(Vector3.ONE / escala), punho)
	desenho.set_shader_parameter("indicador", mao * luva.pontas[0])
	desenho.set_shader_parameter("medio", mao * luva.pontas[1])
	desenho.set_shader_parameter("anelar", mao * luva.pontas[2])
	desenho.set_shader_parameter("minimo", mao * luva.pontas[3])
	desenho.set_shader_parameter("polegar", mao * luva.pontas[4])
	desenho.set_shader_parameter("palma", mao * Vector3(0.0, -0.066, 0.0))
