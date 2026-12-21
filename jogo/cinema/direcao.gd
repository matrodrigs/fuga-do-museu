extends Node3D

const Personagem = preload("res://personagens/personagem.gd")
const Figurino = preload("res://personagens/figurino.gd")
const Mao = preload("res://personagens/mao.gd")
const Malha = preload("res://geometria/malha.gd")
const GUACHE = preload("res://materiais/guache.gdshader")
const FONTE = preload("res://fontes/jost.res")
const Forma = preload("res://geometria/formas.gd")
const Mapa = preload("res://logica/mapa.gd")
const PROLOGO := 6.0
const DURACAO := PROLOGO + 28.0
const VISITA := 4.1
const MESA := Vector3(-28, 0, 0)
const LUZ := Color("ffc47e")
var jogo
var baia := preload("res://cinema/baia.gd").new()
var exposicao := preload("res://cinema/exposicao.gd").new()
var terraco := preload("res://cenarios/terraco.gd").new()
var lente := ShaderMaterial.new()
var tela := MeshInstance3D.new()
var bancada: Node3D
var pagina: Node3D
var manga := Node3D.new()
var folha := preload("res://cinema/folha.gd").new()
var luva := Mao.new()
var lembranca := preload("res://cenarios/porta_retrato.gd").new()
var chuva := ShaderMaterial.new()
var luz: SpotLight3D
var dourado := Forma.material("cf9244", 0.47, 0.31, 0.25)
var bronze := Forma.material("78452d", 0.6, 0.28, 0.08)
var esmalte := Forma.material("102a2e", 0.4, 0.28, 0.035)
var papel := Forma.material("af926a", 0.02, 0.78, 0.044)
var marfim := Forma.material("eedcb5", 0.25, 0.29, 0.3)
var veludo := Forma.material("3f1c24", 0.07, 0.74)
var anterior := -0.1
var claridade := 0.0
var reflexo := 0.0
var facho := 0.0
var fonte_reflexo: Node3D
var ponto_reflexo := Vector3.ZERO
var posicao_facho: Vector2:
	get:
		return jogo.camera.unproject_position(fonte_reflexo.to_global(ponto_reflexo))
var poeira: Node3D


func montar(palco) -> void:
	jogo = palco
	add_child(baia)
	baia.montar(jogo)
	add_child(exposicao)
	exposicao.montar(jogo)
	add_child(terraco)
	terraco.montar()
	bancada = Forma.grupo(self, "Ateliê", MESA)
	lente.shader = preload("res://materiais/otica.gdshader")
	lente.render_priority = -125
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 2.0
	tela.mesh = q
	tela.material_override = lente
	tela.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tela.extra_cull_margin = 96.0
	jogo.camera.add_child(tela)
	tela.position = Vector3.FORWARD * 0.37
	_atelie()
	_placa()
	_particulas()
	desativar()


func _peca(pai: Node3D, v: Vector3, dim: Vector3, mat: Material) -> MeshInstance3D:
	var peca := Forma.caixa(pai, v, dim, mat)
	peca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return peca


func _letreiro(pai: Node3D, frase: String, p: Vector3, tam: float, cor: Color, fonte: Font) -> Label3D:
	var texto := Label3D.new()
	texto.text = frase
	texto.font = fonte.duplicate()
	texto.font.generate_mipmaps = true
	texto.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	texto.font_size = 99
	texto.pixel_size = tam / 99.0
	texto.position = p
	texto.modulate = cor
	texto.outline_size = 0
	texto.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(texto)
	return texto


func _caneta() -> void:
	var tampa := Color("132527")
	var ouro := Color("d99b4e90")
	var corpo := Malha.new()
	corpo.molde(
		tampa,
		[
			[-0.126, 0.009, 0.009],
			[-0.123, 0.012, 0.012],
			[-0.078, 0.011, 0.011],
			[-0.071, 0.014, 0.014],
			[0.059, 0.015, 0.015],
			[0.064, 0.017, 0.017],
			[0.149, 0.017, 0.017],
			[0.156, 0.014, 0.014],
			[0.16, 0.009, 0.009],
			[0.162, 0.003, 0.003]
		],
		36
	)
	for faixa in [
		[-0.123, 0.0124, 0.003],
		[-0.081, 0.012, 0.002],
		[-0.074, 0.0145, 0.002],
		[0.065, 0.0173, 0.004],
		[0.073, 0.0173, 0.0016],
		[0.144, 0.0173, 0.003]
	]:
		corpo.molde(ouro, [[faixa[0], faixa[1], faixa[1]], [faixa[0] + faixa[2], faixa[1], faixa[1]]], 36)
	corpo.fio(
		ouro,
		[
			Vector3(0.0, 0.146, -0.014),
			Vector3(0.0, 0.143, -0.021),
			Vector3(0.0, 0.139, -0.022),
			Vector3(0.0, 0.092, -0.022),
			Vector3(0.0, 0.088, -0.02)
		],
		0.0032,
		10,
		Vector3.RIGHT,
		0.66
	)
	corpo.oval(ouro, Vector3(0.0, 0.09, -0.02), Vector3(0.0037, 0.005, 0.0035))
	corpo.molde(
		ouro,
		[
			[-0.166, 0.001, 0.001, -0.006],
			[-0.155, 0.003, 0.001, -0.007],
			[-0.137, 0.011, 0.003, -0.006],
			[-0.124, 0.009, 0.006, -0.002]
		],
		20
	)
	corpo.oval(tampa, Vector3(0.0, -0.139, -0.009), Vector3(0.0014, 0.0014, 0.001))
	corpo.fio(tampa, [Vector3(0.0, -0.14, -0.009), Vector3(0.0, -0.164, -0.007)], 0.00037, 5)
	var material := ShaderMaterial.new()
	material.shader = GUACHE
	var caneta := corpo.costurar(pagina, material)
	caneta.rotation_degrees = Vector3(89.0, 11.0, 12.0)
	caneta.position = Vector3(-0.447, 0.013, 0.188)


func _atelie() -> void:
	Forma.caixa(bancada, Vector3(0, -0.061, 0), Vector3(3.75, 0.12, 2.62), Forma.material("4d2a21", 0.11, 0.48))
	var plano := Forma.grupo(bancada, "Couro", Vector3(0, 0.005, 0.29))
	var couro := PlaneMesh.new()
	couro.size = Vector2(2.07, 1.50)
	Forma.modelo(plano, couro, Forma.material("123337", 0.18, 0.46, 0.04), Vector3.ZERO)
	for s in [-1.0, 1.0]:
		for d in [0.0, 0.015]:
			_peca(plano, Vector3(s * (1.0 - d), 0.002, 0), Vector3(0.003, 0.001, 1.43), bronze)
			_peca(plano, Vector3(0, 0.002, (0.713 - d) * s), Vector3(2.0, 0.001, 0.004), bronze)
	_rascunho()
	_objetos_pessoais()
	_luminaria()
	_fundo_do_atelie()
	Forma.agrupar(bancada, [lembranca])
	_luva()
	Forma.luz(bancada, Vector3(0.73, 0.93, -0.67), Color("6bcfec"), 0.3, 2.8)


func _rascunho() -> void:
	pagina = Forma.grupo(bancada, "Rascunho", Vector3(0, 0.01, 0.26))
	pagina.rotation.y = -0.079
	pagina.scale = Vector3.ONE * 0.705
	var pasta := Forma.grupo(pagina, "Pasta", Vector3(-0.012, 0, -0.058))
	pasta.rotation.y = 0.052
	for h in [0.0, 0.038]:
		Forma.caixa(pasta, Vector3(0, h, 0), Vector3(0.752, 0.013, 0.764), veludo)
	Forma.caixa(pasta, Vector3(0, 0.019, 0), Vector3(0.739, 0.025, 0.746), papel)
	Forma.caixa(pasta, Vector3(-0.37, 0.019, 0), Vector3(0.017, 0.046, 0.763), veludo)
	_douracao(pasta)
	pagina.add_child(folha)
	folha.montar()
	_caneta()


func _douracao(pasta: Node3D) -> void:
	for s in [-1.0, 1.0]:
		for d in [0.0, 0.006]:
			_peca(pasta, Vector3(s * (0.355 - d), 0.045, 0), Vector3(0.0017, 0.001, 0.722 - d * 2.0), dourado)
			_peca(pasta, Vector3(0, 0.045, (0.361 - d) * s), Vector3(0.711 - d * 2.0, 0.001, 0.0015), dourado)
		for i in 3:
			var canto := Vector3(0.328 - 0.009 * i, 0.045, s * (0.334 - 0.009 * i))
			_peca(pasta, canto, Vector3(0.059 + 0.026 * i, 0.001, 0.003), dourado).rotation.y = s * PI * 0.25
		var pos := Vector3(0.015, 0.045, 0.075 * s)
		for i in range(-4, 5):
			var a := i * 0.286
			var raio := Vector3(sin(a), 0, s * cos(a))
			var tamanho := 0.055 - 0.005 * absf(i)
			_peca(pasta, pos + raio * tamanho * 0.5, Vector3(0.002, 0.001, tamanho), dourado).rotation.y = s * a
		_peca(pasta, pos, Vector3(0.182, 0.001, 0.0018), dourado)
		_peca(pasta, pos, Vector3(0.014, 0.001, 0.014), dourado).rotation.y = PI * 0.25
	var iniciais := _letreiro(
		pasta, "H D", Vector3(0.015, 0.046, 0.0), 0.089, Color("dfad61"), preload("res://fontes/allura.res")
	)
	iniciais.rotation_degrees.x = -90.0
	_peca(pasta, Vector3(-0.314, 0.045, 0), Vector3(0.022, 0.002, 0.764), bronze)
	for s in [-1.0, 1.0]:
		_peca(pasta, Vector3(-0.314 + 0.008 * s, 0.046, 0), Vector3(0.0017, 0.001, 0.764), dourado)


func _objetos_pessoais() -> void:
	bancada.add_child(lembranca)
	lembranca.montar()
	lembranca.position = Vector3(0.035, 0.0, -0.468)
	lembranca.rotation.y = -0.134
	var fio := Forma.grupo(bancada, "Pérolas", Vector3(-0.154, 0.019, 0.296))
	var perola := SphereMesh.new()
	perola.radius = 0.0136
	perola.height = 2.0 * 0.0136
	perola.radial_segments = 24
	perola.rings = 11
	for i in range(-13, 14):
		var a := i * 0.082
		var pos := Vector3(-cos(a), 0, sin(a)) * 0.33
		Forma.modelo(fio, perola, dourado if i % 6 == 0 else marfim, pos)
	_lupa()


func _lupa() -> void:
	var lupa := Forma.grupo(bancada, "Lupa", Vector3(-0.464, 0.006, -0.109))
	var corpo := Malha.new()
	var ouro := Color("bd803c88")
	var preto := Color("10222a")
	corpo.molde(
		preto,
		[
			[0, 0.117, 0.117],
			[0.008, 0.123, 0.123],
			[0.021, 0.12, 0.12],
			[0.03, 0.101, 0.101],
			[0.105, 0.075, 0.075],
			[0.16, 0.077, 0.077],
			[0.163, 0.075, 0.075],
			[0.163, 0.065, 0.065],
			[0.156, 0.062, 0.062]
		],
		48
	)
	for f in [[0.013, 0.124, 0.005], [0.087, 0.084, 0.006], [0.108, 0.079, 0.028], [0.147, 0.082, 0.008]]:
		corpo.molde(ouro, [[f[0], f[1], f[1]], [f[0] + f[2], f[1], f[1]]], 48)
	for i in 48:
		var a := TAU * i / 48.0
		var p := Vector3(sin(a), 0, cos(a)) * 0.079
		corpo.fio(ouro, [p + Vector3.UP * 0.109, p + Vector3.UP * 0.135], 0.002, 5)
	corpo.costurar(lupa, lembranca.metal)
	var vidro := Forma.material("233141", 0.23, 0.14, 0.21)
	Forma.esfera(lupa, Vector3.UP * 0.147, 0.064, vidro).scale.y *= 0.311
	var marca := _letreiro(lupa, "10×", Vector3(-0.01, 0.057, 0.092), 0.019, Color("e4ac63"), FONTE)
	marca.rotation = Vector3(-0.334, -0.108, 0.0)
	marca.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	Forma.sombra(lupa, Vector3.ZERO, Vector2.ONE * 0.42, 0.9)


func _luminaria() -> void:
	var cand := Forma.grupo(bancada, "Luminária", Vector3(-0.744, 0, -0.574))
	var chama := Forma.material("ea993b", 0.0, 0.74, 0.55)
	for p in [
		[0.033, 0.217, 0.066, esmalte],
		[0.021, 0.219, 0.006, dourado],
		[0.044, 0.219, 0.003, dourado],
		[0.068, 0.203, 0.016, dourado],
		[0.088, 0.169, 0.037, bronze],
		[0.118, 0.117, 0.027, dourado],
		[0.136, 0.071, 0.047, bronze],
		[0.158, 0.076, 0.007, dourado],
		[0.344, 0.04, 0.55, bronze],
		[0.317, 0.063, 0.239, esmalte],
		[0.202, 0.07, 0.016, dourado],
		[0.437, 0.069, 0.013, dourado],
		[0.456, 0.056, 0.026, bronze],
		[0.559, 0.058, 0.038, esmalte],
		[0.585, 0.073, 0.012, dourado],
		[0.611, 0.271, 0.026, dourado],
		[0.813, 0.251, 0.39, chama],
		[1.012, 0.268, 0.026, bronze],
		[1.04, 0.21, 0.043, esmalte],
		[1.077, 0.141, 0.037, dourado]
	]:
		Forma.disco(cand, p[0], p[1], p[2], p[3], 32)
	for i in 9:
		_peca(
			cand,
			Vector3(0.064 * sin(TAU * i / 9.0), 0.317, 0.064 * cos(TAU * i / 9.0)),
			Vector3(0.003, 0.22, 0.003),
			dourado
		)
	for i in 20:
		_peca(
			cand,
			Vector3(0.253 * sin(TAU * i / 20.0), 0.817, 0.253 * cos(TAU * i / 20.0)),
			Vector3(0.009, 0.4, 0.009),
			bronze
		)
	for v in [[0.644, 0.255, 0.009], [0.675, 0.254, 0.003], [0.963, 0.254, 0.005], [0.985, 0.255, 0.011]]:
		Forma.disco(cand, v[0], v[1], v[2], bronze)
	for j in 17:
		Forma.esfera(cand, Vector3(0.169, 0.594 - 0.017 * j, 0.072), 0.0056, dourado)
	Forma.esfera(cand, Vector3(0.169, 0.297, 0.072), 0.017, bronze)
	Forma.halo(cand, Vector3(0, 0.69, 0.268), Vector2(1.42, 1.41), Color(1, 0.49, 0.12, 0.56))
	Forma.luz(cand, Vector3(0.192, 0.548, 0.117), Color("ffb968"), 0.45, 0.91)
	luz = SpotLight3D.new()
	luz.position = Vector3(-0.479, 0.642, -0.101)
	luz.spot_range = 2.4
	luz.spot_angle_attenuation = 0.34
	luz.light_color = LUZ
	luz.light_energy = 0.64
	luz.shadow_enabled = true
	luz.shadow_bias = 0.016
	luz.shadow_normal_bias = 0.14
	bancada.add_child(luz)
	luz.look_at(bancada.to_global(Vector3(0, 0.10, 0.212)))


func _fundo_do_atelie() -> void:
	var caixa := Forma.grupo(bancada, "Estojo", Vector3(0.739, 0.108, -0.451))
	caixa.rotation_degrees.y = -18.0
	for f in [
		[-0.087, 0.452, 0.029, 0.38, bronze],
		[-0.07, 0.444, 0.007, 0.372, dourado],
		[0.0, 0.43, 0.14, 0.365, veludo],
		[0.047, 0.44, 0.012, 0.37, dourado],
		[0.088, 0.436, 0.044, 0.366, veludo],
		[0.111, 0.446, 0.015, 0.376, bronze],
		[0.12, 0.421, 0.005, 0.351, dourado],
		[0.129, 0.391, 0.016, 0.321, veludo]
	]:
		_peca(caixa, Vector3.UP * f[0], Vector3(f[1], f[2], f[3]), f[4])
	for s in [-1, 1]:
		for i in 3:
			_peca(caixa, Vector3(s * (0.211 - 0.012 * i), 0.02, 0.183), Vector3(0.004, 0.17, 0.005), dourado)
	for f in [[0.187, 0.078, bronze], [0.193, 0.069, dourado], [0.197, 0.056, esmalte]]:
		_peca(caixa, Vector3(0, 0.024, f[0]), Vector3(f[1], f[1], 0.008), f[2]).rotation.z = PI * 0.25
	Forma.esfera(caixa, Vector3(0, 0.024, 0.201), 0.017, marfim)
	chuva.shader = preload("res://materiais/tempestade.gdshader")
	chuva.set_shader_parameter("paisagem", preload("res://arte/guanabara.png"))
	_peca(bancada, Vector3(0, 0.98, -1.59), Vector3(7.0, 4.0, 0.1), chuva)
	var cidade := Forma.material("ffb263", 0, 1, 0.91)
	var cais := Forma.material("a0c8cc", 0, 1, 0.57)
	for i in range(-19, 20):
		var x := i * 0.12 + 0.041 * cos(11.0 * i)
		var y := 0.316 + 0.049 * sin(0.75 * i) + 0.048 * sin(i * 4.41)
		Forma.esfera(bancada, Vector3(x, y, -1.521), 0.01 + 0.006 * cos(i * 8.0), cidade)
		if i % 3 != 0:
			Forma.esfera(bancada, Vector3(x + 0.036, y - 0.058, -1.521), 0.009, cais)
	for i in range(-7, 8):
		_peca(bancada, Vector3(i * 0.444, 1.22, -1.45), Vector3(0.029, 3.0, 0.091), esmalte)
	for j in 4:
		_peca(bancada, Vector3(0, 0.79 * j + 0.10, -1.46), Vector3(7.0, 0.031, 0.068), bronze)


func _luva() -> void:
	pagina.add_child(luva)
	pagina.add_child(manga)
	var couro := ShaderMaterial.new()
	couro.shader = GUACHE
	var figurino := Figurino.new(false, couro)
	luva.preparar(1.0, Figurino.DUARTE.get_meta(&"Mao1"), couro)
	figurino.vestir(manga, &"Manga1").position.y = 0.568
	manga.hide()
	luva.hide()


func _placa() -> void:
	var bloco := Forma.grupo(jogo.sala.vitrine, "Acervo", Vector3(0, 0.612, 0.473))
	_peca(bloco, Vector3.ZERO, Vector3(0.777, 0.205, 0.042), dourado)
	_peca(bloco, Vector3(0, 0, 0.021), Vector3(0.757, 0.188, 0.012), esmalte)
	for s in [-1.0, 1.0]:
		Forma.esfera(bloco, Vector3(0.351 * s, 0, 0.029), 0.011, dourado)
	_letreiro(
		bloco, "A   L U A", Vector3(0, 0.039, 0.031), 0.052, Color("ffe1a5"), preload("res://fontes/cinzel.res")
	)
	_letreiro(bloco, "AUTORIA  DESCONHECIDA", Vector3(0, -0.04, 0.032), 0.038, Color("e9c799"), FONTE)


func _particulas() -> void:
	poeira = Forma.grupo(self, "Reflexos", Vector3.ZERO)
	var d := Forma.material("ffce87", 0.04, 0.78, 0.65)
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	var grao := SphereMesh.new()
	grao.height = 0.004
	grao.radius = 0.002
	grao.radial_segments = 6
	grao.rings = 2
	m.mesh = grao
	m.instance_count = 122
	var rng := RandomNumberGenerator.new()
	rng.seed = 1734
	for j in 122:
		var p := Vector3(rng.randf_range(-2.0, 2.0), rng.randf_range(-1.7, 1.7), rng.randf_range(-1.0, 0.55))
		m.set_instance_transform(
			j, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * rng.randf_range(0.22, 1.04)), p)
		)
	var feixe := MultiMeshInstance3D.new()
	feixe.multimesh = m
	feixe.material_override = d
	feixe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	poeira.add_child(feixe)


func desativar() -> void:
	claridade = 0.0
	reflexo = 0.0
	facho = 0.0
	lente.set_shader_parameter("potencia", 0.0)
	terraco.hide()
	baia.hide()
	exposicao.hide()
	jogo.sala.show()
	luva.hide()
	jogo.atores[0].show()
	jogo.atores[1].show()
	bancada.visible = false
	tela.visible = false
	poeira.visible = false
	jogo.recorte.visible = true
	jogo.halo.visible = true
	jogo.lanterna.visible = true
	anterior = -0.1


func _tomada(
	cam: Vector3,
	alvo: Vector3,
	angulo: float,
	foco: Vector3,
	iris: float,
	forca: float = 1.0,
	calor: float = 0.0,
	energia: float = 1.0
):
	jogo._camera(cam, alvo, angulo)
	var dist := absf((foco - cam).dot(-jogo.camera.global_basis.z))
	lente.set_shader_parameter("distancia", dist)
	lente.set_shader_parameter("abertura", iris)
	lente.set_shader_parameter("forca", forca)
	lente.set_shader_parameter("calor", calor)
	lente.set_shader_parameter("exposicao", energia)
	tela.visible = forca > 0.005


func _entre(t: float, a: float, b: float) -> float:
	return clampf((t - a) / (b - a), 0.0, 1.0)


func _sinal(t: float, inicio: float, nome: String, ganho := 0.0) -> void:
	if t >= inicio and anterior < inicio:
		jogo.som.efeito(nome, ganho)


func _mov(t: float, a: float, b: float) -> float:
	return lerpf(_entre(t, a, b), smoothstep(a, b, t), 0.553)


func brilhar(no: Node3D, intensidade: float, local := Vector3.ZERO) -> void:
	fonte_reflexo = no
	ponto_reflexo = local
	reflexo = intensidade


func _preludio(t: float) -> void:
	var ala = jogo.sala.ala
	match jogo.nivel:
		Mapa.TROCA:
			for i in 3:
				_sinal(t, 0.44 + i, "relogio", -2.3 * i)
		Mapa.JARDIM:
			ala.portoes.apresentar(t)
			_sinal(t, 0.186, "giro", -4.0)
			_sinal(t, 0.729, "trava", -1.0)
		Mapa.ECOS, Mapa.CONTRATEMPO:
			ala.vitrola.apresentar(t)
			_sinal(t, 0.459, "agulha", -4.3)
	if ala and ala.ponte:
		var engatar := 2.512
		ala.ponte.girar(3, t - engatar)
		_sinal(t, engatar - ala.ponte.PREPARO, "trava")
		_sinal(t, engatar, "giro", -1.2)
	var inspetora: Personagem = jogo.atores[1]
	var ladra: Personagem = jogo.atores[0]
	if jogo.nivel in [Mapa.VIGILIA, Mapa.ECLIPSE]:
		var vigilia: bool = jogo.nivel == Mapa.VIGILIA
		var erguer := smoothstep(0.28, 1.06, t) * (1.0 - smoothstep(1.68, 2.74, t))
		var olhar := smoothstep(0.09, 0.69, t) * (1.0 - smoothstep(1.37, 2.18, t))
		var centro := inspetora.position
		var feixe: Vector3 = jogo.alvo_da_lanterna() - centro
		var rumo := -0.562 if vigilia else 0.478
		jogo.alvo_luz = centro + feixe.rotated(Vector3.UP, rumo * erguer)
		jogo.alvo_luz.y += (0.55 if vigilia else 0.469) * erguer
		inspetora.patrulha = 0.94 * erguer
		inspetora.cabeca = Vector3(-0.057, -0.467 if vigilia else 0.321, -0.039) * olhar
		inspetora.olhar = Vector2(0.66 if vigilia else -0.56, -0.12) * olhar
		inspetora.torso.y = (-0.228 if vigilia else 0.135) * erguer
		inspetora.suspeita = 0.72 * olhar
		inspetora.piscar = 1.0 - smoothstep(0.014, 0.094, absf(t - 1.343))
		_sinal(t, 0.366, "tecido", -1.6)
	ladra.cabeca.y = -0.25 * sin(PI * smoothstep(2.23, 3.86, t))
	inspetora.posar(jogo.tempo, jogo.passo[1], 0.0)
	ladra.posar(jogo.tempo, jogo.passo[0], 0.0)
	anterior = t


func visitar(t: float) -> void:
	_preludio(t)
	var u := smoothstep(0.769, VISITA - 0.08, t)
	var pan := _mov(t, 0.0, 2.81)
	var cam: Vector3
	var foco: Vector3
	var lente_inicial := 34.0
	match jogo.nivel:
		Mapa.TROCA:
			cam = Vector3(1.218 - 0.246 * pan, 2.321 + 0.45 * pan, 3.518 + 0.312 * pan)
			foco = Vector3(2.54 + 0.327 * pan, 1.382, 0.34)
			lente_inicial = 30.0
		Mapa.VIGILIA:
			cam = Vector3(1.22 + 0.563 * pan, 1.32 + 0.084 * pan, 5.28 - 0.301 * pan)
			foco = Vector3(0.417 - 0.064 * pan, 1.435, 2.60)
			lente_inicial = 27.4
		Mapa.JARDIM:
			cam = Vector3(-5.245 + 1.83 * pan, 1.59 + 0.32 * pan, 2.372)
			foco = Vector3(-2.836 + 0.836 * pan, 0.571 + 0.45 * pan, -2.422)
		Mapa.ECOS:
			cam = Vector3(-3.983 - 0.776 * pan, 1.846 + 0.492 * pan, 0.91)
			foco = Vector3(-5.773 + 0.489 * pan, 1.374, -3.561)
			lente_inicial = 34.6
		Mapa.ASTROS:
			cam = Vector3(-4.893 + 1.637 * pan, 2.037 + 0.542 * pan, 0.658)
			foco = Vector3(-1.324, 1.269, -3.543)
		Mapa.CONTRATEMPO:
			cam = Vector3(-3.821 - 1.617 * pan, 2.612, 1.664)
			foco = Vector3(-5.24, 1.323, -3.258)
		Mapa.ECLIPSE:
			cam = Vector3(4.777 - 1.51 * pan, 1.247 + 0.18 * pan, 0.887)
			foco = Vector3(4.118, 1.286, -3.096)
	var inicio := cam - foco
	var fim: Vector3 = jogo.OLHO - jogo.ALVO
	var eixo := inicio.normalized().slerp(fim.normalized(), u)
	var distancia := inicio.length() * pow(fim.length() / inicio.length(), u)
	var alvo: Vector3 = foco.lerp(jogo.ALVO, u)
	var peso := 1.0 - smoothstep(0.33, 0.87, u)
	var nitidez: Vector3 = foco.lerp(jogo.ALVO, smoothstep(0.18, 0.63, u))
	poeira.position = foco + Vector3(0.093 * t, 0.18 + 0.071 * t, 0.327)
	poeira.visible = peso > 0.047
	_tomada(alvo + eixo * distancia, alvo, lerpf(lente_inicial, 20.0, u), nitidez, 1.65, peso, 0.26, 1.017)


func rodar(tempo: float) -> void:
	var t := tempo - PROLOGO
	var ladra: Personagem = jogo.atores[0]
	var inspetora: Personagem = jogo.atores[1]
	claridade = 0.0
	reflexo = 0.0
	baia.visible = t < 3.54
	bancada.visible = t >= 3.54 and t < 10.95
	luva.visible = t >= 7.53 and t < 10.95
	manga.visible = luva.visible
	poeira.visible = t > 3.54 and t < 26.0
	jogo.lanterna.visible = t > 15.15
	jogo.recorte.hide()
	facho = smoothstep(15.12, 15.31, t) * (1.0 - smoothstep(23.36, 23.52, t))
	jogo.halo.visible = t > 15.15
	ladra.visible = t >= 20.93
	inspetora.visible = t > 15.12
	jogo.sala.visible = t >= 10.95
	chuva.set_shader_parameter("tempo", t)
	_sinal(t, 8.139, "tecido", -4.7)
	_sinal(t, 9.177, "papel", 1.4)
	for s in [15.42, 15.95, 16.48, 17.01, 21.081, 21.607, 22.133, 22.659, 23.185]:
		_sinal(t, s, "bota")
	_sinal(t, 17.69, "lanterna")
	_sinal(t, 21.13, "tecido")
	_sinal(t, 23.03, "tecido")
	_sinal(t, 25.11, "tecido")
	if t < 3.54:
		tela.hide()
		baia.rodar(tempo, false)
	elif t < 7.53:
		_helena(t)
	elif t < 10.95:
		_projeto(t)
	elif t < 15.18:
		_acervo(t)
	elif t < 20.93:
		_vieira(t, inspetora)
	elif t < 23.52:
		_esconder(t, ladra, inspetora)
	else:
		_promessa(t, ladra, inspetora)
	anterior = t


func _helena(t: float) -> void:
	var u := _mov(t, 3.54, 7.53)
	if anterior < 3.54 or anterior > t:
		folha.repousar()
	var p := lembranca.face.global_position + Vector3.BACK * 0.034
	var revelar := smoothstep(3.68, 5.465, t)
	var cam := Vector3(-0.584, 0.258, 0.706).bezier_interpolate(
		Vector3(-0.37, 0.411, 0.997), Vector3(-0.139, 0.528, 0.654), Vector3(0.065, 0.428, 0.49), u
	)
	var alvo := bancada.to_global(Vector3(-0.316, 0.205, -0.11)).lerp(p, revelar)
	alvo.x += 0.025 * u
	lembranca.retrato.set_shader_parameter("passagem", 0.28 - 1.02 * u)
	poeira.position = p + Vector3(-0.16, 0.0, 0.194)
	var foco := bancada.to_global(Vector3(-0.464, 0.123, -0.086)).lerp(p, smoothstep(4.0, 5.12, t))
	_tomada(bancada.to_global(cam), alvo, 44.0 - 3.5 * u, foco, 2.34, 0.97, 0.42, 0.896)
	luz.shadow_opacity = 1.0
	luz.spot_angle = 47.0
	luz.light_energy = 0.591 + 0.024 * sin(t * 4.0)


func _projeto(t: float) -> void:
	folha.animar(t, luva, manga, pagina.scale.x)
	var u := smoothstep(7.69, 9.503, t)
	var pegar := smoothstep(7.994, 9.118, t)
	var erguer := smoothstep(9.221, 10.332, t)
	var sair := smoothstep(9.896, 10.998, t)
	var alvo := Vector3(-0.061, 0.048, -0.064).lerp(Vector3(0.088, 0.064, 0.341), pegar)
	alvo += Vector3(0.083, 0.228, 0.066) * erguer + Vector3(-0.133, -0.182, -0.272) * sair
	var azimute := -0.042 + 0.477 * u - 0.162 * sair
	var altura := 1.306 - 0.567 * u + 0.248 * sair
	var dist := 0.984 - 0.304 * u + 0.197 * erguer + 0.191 * sair
	var cam := alvo + Basis.from_euler(Vector3(-altura, -azimute, 0.0)) * Vector3.BACK * dist
	var foco := folha.to_global(Vector3(-0.076 + 0.248 * pegar, 0.026, -0.116 + 0.473 * pegar - 0.17 * erguer))
	poeira.position = pagina.to_global(alvo)
	luz.shadow_opacity = 0.74
	luz.spot_angle = 39.0
	luz.light_energy = 0.61
	_tomada(
		pagina.to_global(cam),
		poeira.position,
		39.8 + 3.1 * erguer,
		foco.lerp(poeira.position, sair),
		1.58,
		0.97,
		0.444,
		0.939
	)


func _acervo(t: float) -> void:
	var joia = jogo.sala.vitrine.joia
	if t < 13.49:
		var u := _mov(t, 10.95, 13.49)
		var alvo: Vector3 = joia.global_position + Vector3(-0.003, 0.018, 0.0)
		poeira.position = alvo + Vector3(0.11 * u, 0.17 * u, 0.0)
		var cam := Vector3(-0.706 + 1.247 * u, 1.713 + 0.218 * sin(u * PI) - 0.097 * u, -1.97 + 0.48 * u)
		_tomada(cam, alvo, 40.2 - 5.91 * u, alvo, 2.42, 1.0, 0.5, 0.938)
	else:
		var u := _mov(t, 13.49, 15.18)
		var placa := Vector3(0, 0.646, -3.40)
		_tomada(
			Vector3(0.31 - 0.436 * u, 0.787 - 0.151 * u, -1.976 - 0.276 * u),
			placa,
			24.8,
			placa,
			2.14,
			0.96,
			0.38,
			0.91
		)


func _vieira(t: float, inspetora: Personagem) -> void:
	if t < 17.30:
		var u := _entre(t, 15.18, 17.3)
		var dist := (t - 15.42) * (0.66 / 0.53)
		inspetora.position = Vector3(5.94 - dist, 0.0, -0.64)
		inspetora.rotation.y = PI * 0.5
		inspetora.posar(t, PI * (t - 15.42) / 0.53, 1.0)
		jogo.alvo_luz = inspetora.position + Vector3(-4.0, 0.05, 0.34)
		var alvo: Vector3 = inspetora.position + Vector3(-0.015, 0.291 + 0.069 * u, 0.0)
		poeira.position = alvo
		_tomada(alvo + Vector3(-1.154 + 0.836 * u, -0.121, 2.29), alvo, 25.35, alvo, 1.36, 1.0, -0.126, 0.92)
	else:
		var u := _mov(t, 17.30, 20.93)
		var f := smoothstep(17.68, 19.84, t)
		inspetora.position = Vector3(3.83, 0.0, -0.73)
		var giro := smoothstep(17.69, 19.28, t)
		var erguer := smoothstep(17.41, 18.42, t)
		var freio := 1.0 - smoothstep(17.30, 17.93, t)
		inspetora.rotation.y = 2.409 + 0.47 * f
		inspetora.patrulha = erguer
		inspetora.quadril = Vector3(0.018 - 0.043 * giro, -0.016 * sin(freio * PI), -0.021 * freio)
		inspetora.torso = Vector3(
			-0.038 * freio + 0.024 * erguer, 0.083 * giro - 0.052 * freio, -0.036 * sin(erguer * PI) - 0.013 * f
		)
		inspetora.olhar = Vector2(0.29 - 0.585 * smoothstep(17.66, 18.02, t) + 0.157 * f, -0.103 + 0.238 * giro)
		inspetora.suspeita = 0.51 * smoothstep(18.56, 19.64, t)
		inspetora.piscar = 1.0 - smoothstep(0.013, 0.089, absf(t - 18.72))
		inspetora.cabeca = Vector3(
			-0.059 * freio - 0.077 * f, 0.095 + 0.12 * sin(giro * PI) - 0.078 * f, 0.036 * f
		)
		inspetora.tensao = 0.46 * f
		inspetora.iluminacao = 0.26 * sin(PI * u) + 0.081 * f
		inspetora.posar(t, 0.0, 0.0)
		var alvo: Vector3 = (
			inspetora.position + Vector3(-0.109 - 0.028 * u, 1.481 + 0.205 * smoothstep(17.32, 19.58, t), 0.0)
		)
		var cam: Vector3 = alvo + Vector3(-1.32 + 1.027 * u, -0.288 + 0.328 * u, 2.35 - 0.849 * u)
		poeira.position = alvo + Vector3(0, 0.22 * u, 0.64)
		var ponto: Vector3 = inspetora.position + Vector3(-2.764 + 2.118 * f, 0.644 + 0.756 * f, 3.184 + 0.832 * f)
		jogo.alvo_luz = ponto
		_tomada(cam, alvo, 29.4 - 5.81 * u, inspetora._rosto.global_position, 2.04, 1.0, -0.07, 1.0)
		brilhar(inspetora.lente, 0.852 * exp(-pow((t - 18.32) / 0.167, 2.0)))


func _esconder(t: float, ladra: Personagem, inspetora: Personagem) -> void:
	var u := _mov(t, 20.93, 23.52)
	var passo := (t - 21.081) / 0.526
	var frente := Vector3(-0.184, 0.0, 0.983).normalized()
	inspetora.position = Vector3(1.834, 0.0, -0.999) + frente * (passo * 0.611)
	inspetora.piscar = 0.0
	inspetora.rotation.y = atan2(-frente.x, -frente.z)
	inspetora.patrulha = 0.548 - 0.23 * u
	var examinar := smoothstep(21.29, 22.24, t)
	inspetora.torso = Vector3.ZERO
	inspetora.quadril = Vector3.ZERO
	inspetora.cabeca = Vector3(-0.067 + 0.032 * examinar, -0.037 + 0.278 * examinar, -0.023)
	inspetora.olhar = Vector2(0.066 - 0.368 * smoothstep(21.19, 21.55, t), -0.186 + 0.218 * examinar)
	inspetora.suspeita = 0.214
	inspetora.tensao = 0.18
	inspetora.passada = 0.611
	inspetora.posar(t, PI * passo, 1.0)
	var recuo := smoothstep(21.85, 23.37, t)
	ladra.position = Mapa.POSICOES.E + Vector3(0.047, 0.0, 0.648)
	ladra.rotation.y = -1.747 - 0.173 * recuo
	ladra.gesto = 0.26 + 0.74 * smoothstep(21.12, 22.54, t)
	ladra.cabeca = Vector3(
		-0.038 + 0.055 * u, -0.119 - 0.207 * u - 0.319 * smoothstep(22.03, 23.29, t), 0.011 + 0.067 * u
	)
	ladra.olhar = Vector2(0.12 + 0.419 * u, 0.11)
	ladra.piscar = 1.0 - smoothstep(0.012, 0.086, absf(t - 22.035))
	ladra.quadril = Vector3(0.153 - 0.205 * recuo, -0.029 - 0.077 * recuo, -0.048 + 0.074 * recuo)
	ladra.fechar_mao = 0.55 * recuo
	ladra.posar(t, 0.0, 0.0)
	facho *= 1.59
	jogo.alvo_luz = inspetora.position + Vector3(-1.315 - 0.277 * u, 0.038, 3.14 - 0.449 * u)
	var cam := Vector3(-7.889 + 0.238 * u, 1.538 - 0.252 * u, 1.785 - 0.172 * u)
	var alvo := cam + Vector3(2.987, -0.189, -0.97 - 0.012 * u)
	poeira.position = ladra.position + Vector3(0.38, 1.32, 0.17)
	var foco: Vector3 = (inspetora.position + Vector3.UP * 1.3).lerp(
		ladra._rosto.global_position, smoothstep(21.95, 22.94, t)
	)
	_tomada(cam, alvo, 35.5, foco, 1.23, 0.95, 0.0, 0.945)


func _promessa(t: float, ladra: Personagem, inspetora: Personagem) -> void:
	var u := _mov(t, 23.52, 26.0)
	var f := smoothstep(25.9, 28.0, t)
	ladra.position = Mapa.POSICOES.E
	ladra.rotation.y = -1.92
	ladra.gesto = 1.0 - smoothstep(25.09, 26.69, t)
	ladra.piscar = 1.0 - smoothstep(0.018, 0.115, absf(t - 24.62))
	ladra.cabeca = Vector3(-0.081 + 0.136 * u, 0.022 - 0.124 * u, -0.034 + 0.055 * u) * (1.0 - f)
	ladra.suspeita = -0.87 * smoothstep(23.67, 24.56, t) * (1.0 - f)
	ladra.olhar = Vector2(-0.52 + 0.45 * smoothstep(24.58, 24.71, t), 0.15 + 0.14 * u) * (1.0 - f)
	ladra.sorriso = 3.5 * smoothstep(24.71, 25.76, t) * (1.0 - f)
	ladra.ternura = 0.26 * u * (1.0 - f)
	ladra.iluminacao = 0.498 * exp(-pow((t - 24.09) / 0.39, 2.0))
	ladra.quadril = Vector3(-0.036, -0.092, 0.0) * (1.0 - smoothstep(23.52, 24.9, t))
	ladra.fechar_mao = 0.55 * (1.0 - u)
	ladra.posar(t, 0.0, 0.0)
	inspetora.relaxar()
	inspetora.position = jogo.partida.mapa.posicoes[jogo.partida.estado.policial]
	jogo.alvo_luz = jogo.alvo_da_lanterna()
	inspetora.rotation.y = Mapa.rumo(inspetora.position, jogo.alvo_luz)
	inspetora.cabeca.y = jogo.vigiar()
	inspetora.posar(t, 0.0, 0.0)
	var rosto: Vector3 = ladra._rosto.to_global(Vector3(0, 0.165, -0.034))
	var cam: Vector3 = rosto + Vector3(0.582 + 0.323 * u, 0.026 + 0.073 * u, 1.237 + 0.369 * u)
	var alvo: Vector3 = rosto + Vector3(0.084 + 0.055 * u, 0.0, -0.04)
	poeira.position = alvo
	var alto := sin(f * PI)
	_tomada(
		cam.lerp(jogo.OLHO, f) + Vector3(1.21 * alto, 0.55 * alto, 1.61 * alto),
		alvo.lerp(jogo.ALVO, f),
		lerpf(22.1 + u * 3.0, 20.0, f),
		rosto,
		2.66,
		1.0 - smoothstep(0.0, 0.39, f),
		0.56,
		1.0
	)
