extends Node3D

const Forma = preload("res://geometria/formas.gd")
const Personagem = preload("res://personagens/personagem.gd")
const PANORAMA = preload("res://arte/guanabara.png")
const ARRANCADA := 13.15
const INSPETORA := 18.6
const PANORAMICA := 21.4

var jogo
var direcao
var lancha := Node3D.new()
var pilota := preload("res://cinema/pilota.gd").new()
var agua := ShaderMaterial.new()
var ceu := ShaderMaterial.new()
var spray := ShaderMaterial.new()
var espuma := MultiMeshInstance3D.new()
var superficie: MeshInstance3D
var cupula: MeshInstance3D
var farol: OmniLight3D


func montar(palco) -> void:
	hide()
	jogo = palco
	direcao = palco.direcao
	position = Vector3(2.64, 0, 26.5)
	rotation.y = PI
	add_child(lancha)
	var modelo := preload("res://cinema/lancha.glb").instantiate()
	lancha.add_child(modelo)
	pilota.montar(modelo)
	_pier()
	_baia()
	_luzes()


func _pier() -> void:
	var cais := Forma.grupo(self, "Cais", Vector3.ZERO)
	var madeira := [Forma.material("794933"), Forma.material("69412e"), Forma.material("87553c")]
	var tinta := Forma.material("0d2b32", 0.26, 0.32)
	var friso := Forma.material("e5b36f", 0.61, 0.3, 0.09)
	var opala := Forma.material("ffdfac", 0.08, 0.21, 1.29)
	Forma.caixa(cais, Vector3(2.64, 0.561, 6.54), Vector3(2.88, 0.384, 17.1), tinta)
	for j in 76:
		var z := -1.9 + j * 0.225
		Forma.caixa(
			cais, Vector3(2.64, 0.792, z), Vector3(2.92, 0.096, 0.218), madeira[(j * j + floori(j * 0.33)) % 3]
		)
		for x in [1.32, 3.96]:
			Forma.disco(cais, 0.841, 0.019, 0.004, friso, 8).position += Vector3(x, 0, z)
	for x in [1.2, 4.08]:
		Forma.caixa(cais, Vector3(x, 0.69, 6.54), Vector3(0.075, 0.048, 17.1), friso)
		for j in 5:
			var poste := Forma.grupo(cais, "Amarra", Vector3(x, 0, -1.84 + j * 3.31))
			Forma.disco(poste, 0.26, 0.128, 1.81, tinta)
			for y in [0.35, 0.39, 0.994, 1.091, 1.17]:
				Forma.disco(poste, y, 0.143, 0.034, friso)
			if x < 2.0 and j < 2:
				continue
			Forma.disco(poste, 1.48, 0.061, 0.65, tinta)
			Forma.disco(poste, 1.78, 0.147, 0.083, friso)
			Forma.disco(poste, 2.03, 0.126, 0.442, opala)
			for k in 8:
				var a := k * PI * 0.25
				Forma.caixa(
					poste, Vector3(0.13 * cos(a), 2.03, 0.13 * sin(a)), Vector3(0.012, 0.48, 0.012), friso
				)
			Forma.disco(poste, 2.27, 0.155, 0.042, tinta)
			Forma.esfera(poste, Vector3.UP * 2.293, 0.052, friso)
			Forma.halo(poste, Vector3.UP * 2.014, Vector2(1.47, 1.9), Color("ffb059ba"))
			Forma.luz(poste, Vector3.UP * 2.03, Color("ffbb72"), 1.36, 4.22)
	Forma.agrupar(cais)


func _baia() -> void:
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.046
	ruido.fractal_octaves = 4
	var textura := NoiseTexture2D.new()
	textura.seamless = true
	textura.noise = ruido
	agua.shader = preload("res://materiais/esteira.gdshader")
	agua.set_shader_parameter("textura", textura)
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * 240
	plano.subdivide_width = 288
	plano.subdivide_depth = 288
	superficie = Forma.modelo(self, plano, agua, Vector3.ZERO)
	ceu.shader = preload("res://materiais/horizonte.gdshader")
	var esfera := SphereMesh.new()
	esfera.radius = 2350
	esfera.height = esfera.radius * 2
	cupula = Forma.modelo(self, esfera, ceu, Vector3.ZERO)
	for mat in [agua, ceu]:
		mat.set_shader_parameter("panorama", PANORAMA)
	for m in [cupula, superficie, espuma]:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var particulas := MultiMesh.new()
	particulas.transform_format = MultiMesh.TRANSFORM_3D
	particulas.use_custom_data = true
	particulas.mesh = QuadMesh.new()
	particulas.instance_count = 4850
	var rng := RandomNumberGenerator.new()
	rng.seed = 1931
	for i in particulas.instance_count:
		particulas.set_instance_transform(i, Transform3D.IDENTITY)
		particulas.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	espuma.multimesh = particulas
	spray.shader = preload("res://materiais/respingos.gdshader")
	espuma.material_override = spray
	espuma.custom_aabb = AABB(Vector3(-5, -1, -3), Vector3(10, 4, 17))
	add_child(espuma)


func _luzes() -> void:
	var luar := DirectionalLight3D.new()
	add_child(luar)
	luar.rotation_degrees = Vector3(-33, 141, 0)
	luar.light_color = Color("a2e6ff")
	luar.light_energy = 0.97
	luar.shadow_enabled = true
	luar.shadow_bias = 0.034
	luar.shadow_opacity = 0.53
	luar.directional_shadow_max_distance = 17.0
	farol = Forma.luz(lancha, Vector3(1.86, 2.14, -1.38), Color("ffd092"), 2.28, 4.8)
	Forma.luz(lancha, Vector3(-1.34, 1.93, 0.62), Color("ff9e51"), 1.91, 3.8)
	Forma.luz(lancha, Vector3(0.28, 1.46, -0.42), Color("ffb453"), 0.122, 1.22)


func sair() -> void:
	hide()
	direcao.baia.abertura.show()
	pilota.sair(jogo.atores[0])


func _navegar(t: float) -> void:
	var s := clampf(t - ARRANCADA, 0.0, 51.0)
	var velocidade := minf(s / 2.68, 1.0)
	var distancia := 14.5 * velocidade * (s - 1.34 * velocidade)
	var angulo := distancia * 0.045
	var ignicao := smoothstep(7.24, 7.63, t)
	var impulso := sin(PI * velocidade)
	var salto := sin(t * 2.62) * 0.023 + 0.012 * cos(t * 4.183)
	salto += (0.042 * sin(s * 8.87) + 0.027 * sin(s * 5.25)) * velocidade
	salto -= 0.062 * exp(-pow((t - 5.67) * 4.1, 2.0))
	var guinada := atan(0.45 * sin(angulo))
	var proa := 0.013 * sin(t * 2.37) + 0.119 * impulso + velocidade * (0.054 + 0.027 * sin(8.87 * s + 0.84))
	var balanco := -0.021 * sin(t * 2.2) + velocidade * (0.134 * cos(angulo) + 0.023 * sin(4.5 * s))
	balanco -= 0.071 * exp(-pow((t - 5.45) * 3.6, 2.0))
	lancha.position = Vector3(10 * (cos(angulo) - 1), salto + 0.011 * velocidade - 0.04, -distancia)
	lancha.rotation = Vector3(proa, guinada, balanco)
	espuma.position = Vector3(lancha.position.x, 0.0, -distancia)
	espuma.rotation.y = guinada
	espuma.visible = s > 0.03 and t < 35.0
	superficie.position.z = -minf(distancia, 166.0)
	agua.set_shader_parameter("distancia", distancia)
	agua.set_shader_parameter("centro", superficie.position.z)
	for m in [agua, spray]:
		m.set_shader_parameter("tempo", t)
		m.set_shader_parameter("potencia", smoothstep(0.0, 0.69, velocidade))
	farol.light_energy = 2.28 + 0.27 * ignicao + 0.068 * sin(t * 7.1)


func rodar(t: float) -> void:
	show()
	direcao.baia.abertura.hide()
	var guarda := t >= INSPETORA and t < PANORAMICA
	var ladra: Personagem = jogo.atores[0]
	var vieira: Personagem = jogo.atores[1]
	vieira.visible = guarda
	jogo.lanterna.visible = guarda
	jogo.halo.visible = guarda
	ladra.visible = not guarda
	_navegar(t)
	if guarda:
		_no_cais(t, vieira)
		return
	pilota.rodar(t, ladra, lancha)
	if t < 13.9:
		_a_bordo(t, ladra)
	elif t < INSPETORA:
		_arrancada(t)
	else:
		_panorama(t)


func _tomada(olho: Vector3, alvo: Vector3, lente: float, foco: Vector3, iris: float, rumo: float) -> void:
	cupula.position = olho
	for mat in [agua, ceu]:
		mat.set_shader_parameter("rumo", rumo)
	direcao._tomada(to_global(olho), to_global(alvo), lente, to_global(foco), iris, 1.0, 0.09, 0.974)


func _a_bordo(t: float, d: Personagem) -> void:
	var u: float
	var alvo: Vector3
	var olho: Vector3
	var rosto := to_local(d._rosto.global_position) + Vector3.UP * 0.086
	if t < 6.5:
		u = direcao._mov(t, jogo.desfecho.EMBARQUE, 6.5)
		olho = Vector3(-3.82, 2.72, -3.35).lerp(Vector3(-2.97, 1.44, -1.37), u)
		alvo = Vector3(0.94 - 0.58 * u, 1.42 - 0.38 * u, 0.0)
		_tomada(olho, alvo, 35, rosto, 0.47, 0.07)
	elif t < 7.9:
		u = direcao._mov(t, 6.5, 7.9)
		alvo = lancha.transform * Vector3(0.612, 0.928, -0.493)
		olho = alvo + lancha.basis * Vector3(0.237 - 0.103 * u, 0.315 - 0.083 * u, 0.417 - 0.084 * u)
		_tomada(olho, alvo, 31.6, alvo, 1.32, 0.07)
	elif t < 8.77 or (t >= 9.66 and t < 10.996):
		u = direcao._mov(t, 7.9, 11.73)
		var afastar := smoothstep(10.57, 11.65, t)
		alvo = lancha.transform * Vector3(0.486, 1.245 + 0.191 * u - 0.107 * afastar, -0.116)
		olho = alvo + Vector3(0.764 - 0.57 * u, 0.49 - 0.198 * u, -1.52 + 0.674 * u - 0.31 * afastar)
		_tomada(olho, alvo, 32.5, rosto, 1.08, -0.02)
	elif t < 9.66:
		u = direcao._mov(t, 8.77, 9.66)
		var joia := to_local(d.joia.global_position)
		alvo = joia + Vector3(-0.032, 0.002, 0.0)
		olho = alvo + Vector3(0.188 - 0.127 * u, 0.069, -0.558 + 0.086 * u)
		_tomada(olho, alvo, 30.4, joia, 2.1, 0.0)
		direcao.brilhar(d.joia, 0.64 * exp(-pow((t - 9.264) / 0.147, 2.0)), d.joia.brilho)
	elif t < 11.73:
		u = direcao._mov(t, 10.996, 11.73)
		alvo = to_local(d.figurino.bolsa.global_position) + lancha.basis * Vector3(0.038, 0.107 - 0.064 * u, 0)
		olho = alvo + lancha.basis * Vector3(0.132 + 0.046 * u, 0.28, -0.36)
		_tomada(olho, alvo, 41, alvo, 1.71, 0.0)
	elif t < 12.55:
		u = direcao._mov(t, 11.73, 12.55)
		alvo = lancha.transform * Vector3(0.337, 1.089, -0.356)
		olho = alvo + lancha.basis * Vector3(-0.506, 0.263 - u * 0.055, 0.439)
		_tomada(olho, alvo, 29.0, alvo, 1.5, 0.2)
	else:
		u = direcao._mov(t, 12.55, 13.9)
		alvo = lancha.transform * Vector3(0.74, 0.892, -0.196 - 0.098 * u)
		olho = alvo + lancha.basis * Vector3(-0.082 + 0.054 * u, 0.289 - 0.043 * u, -0.207 + u * 0.044)
		_tomada(olho, alvo, 47.5, alvo, 1.07, 0.5)


func _arrancada(t: float) -> void:
	var olho: Vector3
	var alvo: Vector3
	if t < 16.08:
		var u := (t - 13.9) / 2.18
		olho = lancha.position + Vector3(-4.87 - 2.53 * u, 0.48 + 0.32 * u, -5.98 + 6.34 * u)
		alvo = lancha.position + Vector3(-0.23, 0.718, -0.39)
		_tomada(olho, alvo, 33.0, lancha.position, 0.18, 0.56)
	elif t < 17.29:
		var u := (t - 16.08) / 1.21
		alvo = lancha.transform * Vector3(0.398, 1.295, -0.18)
		olho = alvo + Vector3(-1.21 + 0.49 * u, 0.244 - 0.07 * u, -0.965 - 0.51 * u)
		_tomada(olho, alvo, 28.0, alvo, 0.62, 1.0)
	else:
		var u := (t - 17.29) / 1.31
		olho = lancha.position + Vector3(-7.25, 1.23 + 2.87 * u, 2.38 + 5.71 * u)
		alvo = lancha.position + Vector3(0, 0.55, -0.43 - 1.2 * u)
		_tomada(olho, alvo, 35.6, lancha.position, 0.18, 0.42)


func _no_cais(t: float, v: Personagem) -> void:
	var u: float = direcao._mov(t, INSPETORA, PANORAMICA)
	var baixar := smoothstep(19.44, 20.71, t)
	var passo := smoothstep(18.39, 19.51, t)
	var centro := Vector3(2.52 - 0.41 * passo, 0.841, 0.328 - 1.84 * passo)
	v.position = to_global(centro)
	v.rotation.y = PI + 0.258 + 0.11 * passo
	v.patrulha = 1.0 - 0.957 * baixar
	v.tensao = 0.93 - 0.87 * baixar
	v.suspeita = 0.72 - 0.81 * baixar
	v.cabeca = Vector3(0.085 - 0.075 * baixar, -0.26 + 0.056 * u, -0.059 * baixar)
	v.sorriso = 1.176 * smoothstep(20.33, 21.28, t)
	v.piscar = 1.0 - smoothstep(0.016, 0.107, absf(t - 20.22))
	v.vento = 0.5
	v.olhar = Vector2(0.23, -0.1 - 0.089 * baixar)
	v.posar(t, 2.91 * PI * passo, 0.85 * (1.0 - smoothstep(18.833, 19.57, t)))
	jogo.alvo_luz = to_global(centro + Vector3(-1.35, 0.84 - 4.42 * baixar, -5.79 + 3.69 * baixar))
	direcao.facho = 0.59 - 0.48 * baixar
	var alvo := centro + Vector3(-0.19, 1.16 + 0.438 * u, 0.0)
	var olho := centro + Vector3(-2.35 + 1.61 * u, 1.05 + 0.42 * u, -2.54 + 1.31 * u)
	_tomada(olho, alvo, 35.7 - 5.1 * u, to_local(v._rosto.global_position), 1.18, 1.9)


func _panorama(t: float) -> void:
	var u: float = direcao._mov(t, PANORAMICA, jogo.desfecho.EPILOGO)
	var olho := Vector3(-12.6 - 6.7 * u, 3.04 + 11.78 * u, -82 - 19.5 * u)
	var alvo := olho + Vector3(-2.73, 0.94 - 2.78 * u, -74.0)
	_tomada(olho, alvo, 48.0, lancha.position, 0.021, -0.041)
