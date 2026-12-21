extends Node3D

const Mapa = preload("res://logica/mapa.gd")
const Forma = preload("res://geometria/formas.gd")
const Vitrine = preload("res://cenarios/vitrine.gd")
const Galeria = preload("res://cenarios/galeria.gd")
const Ala = preload("res://cenarios/ala.gd")
const Jardim = preload("res://cenarios/jardim.gd")
const Salao = preload("res://cenarios/salao.gd")
const Observatorio = preload("res://cenarios/observatorio.gd")
const Vigilia = preload("res://cenarios/vigilia.gd")

var galeria := Galeria.new()
var vitrine := Vitrine.new()
var foco := SpotLight3D.new()
var portao: Node3D
var fecho: Node3D
var _sinal := Forma.material("ffbc5c", 0.22, 0.43, 0.25)
var batente: Node3D
var luz_saida: OmniLight3D
var parede_saida := Node3D.new()
var saida_aberta := false
var painel := galeria.verde.duplicate() as StandardMaterial3D
var lambril := galeria.escuro.duplicate() as StandardMaterial3D
var barreira := Node3D.new()
var ala: Ala


func montar(camera: Camera3D) -> void:
	_iluminar(camera)
	add_child(parede_saida)
	add_child(barreira)
	_laterais()
	_porta()
	_barreira()
	vitrine.position = Vector3(0, 0, -3.93)
	vitrine.scale = Vector3.ONE * 1.06
	add_child(vitrine)
	Forma.sombra(self, Vector3(0, 0.006, -3.93), Vector2.ONE * 3.26, 0.88)
	Forma.agrupar(self, [barreira, batente, vitrine, parede_saida])
	Forma.agrupar(parede_saida)
	Forma.agrupar(barreira, [portao])
	add_child(galeria)
	galeria.montar()


func preparar(mapa: Mapa) -> void:
	if ala != null and ala.nivel != mapa.nivel:
		ala.free()
		ala = null
	galeria.visible = Mapa.na_galeria(mapa.nivel)
	galeria.preparar(mapa.nivel)
	barreira.visible = not mapa.ponte
	painel.albedo_color = galeria.verde.albedo_color
	lambril.albedo_color = galeria.escuro.albedo_color
	if mapa.nivel == Mapa.ECOS:
		painel.albedo_color = Color("5c2428")
		lambril.albedo_color = Color("29141b")
	elif mapa.ponte:
		painel.albedo_color = Color("162344")
		lambril.albedo_color = Color("0c1128")
	if ala != null:
		return
	match mapa.nivel:
		Mapa.PRIMEIRA, Mapa.TROCA:
			return
		Mapa.VIGILIA:
			ala = Vigilia.new()
		Mapa.JARDIM:
			ala = Jardim.new()
		Mapa.ECOS:
			ala = Salao.new()
		Mapa.ASTROS, Mapa.CONTRATEMPO, Mapa.ECLIPSE:
			ala = Observatorio.new()
	add_child(ala)
	ala.montar(mapa)


func repor(e: Dictionary, aberta: bool) -> void:
	vitrine.repor(not e.broche)
	galeria.abrir_duto()
	saida_aberta = aberta
	batente.rotation.y = -1.41 if aberta else 0.0
	abrir_passagem(float(e.abrindo != ""))
	if ala != null:
		ala.repor(e)


func _iluminar(camera: Camera3D) -> void:
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color("071b1e")
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("c2dadf")
	ambiente.ambient_light_energy = 0.42
	camera.environment = ambiente
	var luar := DirectionalLight3D.new()
	luar.light_color = Color("ffe4bc")
	luar.light_energy = 0.73
	luar.shadow_enabled = true
	luar.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	luar.directional_shadow_max_distance = 44.0
	add_child(luar)
	luar.rotation_degrees = Vector3(-49, -39, 0)
	foco.light_energy = 2.4
	foco.light_color = Color("ffce8b")
	foco.spot_angle = 30.0
	foco.spot_range = 6.1
	foco.spot_attenuation = 0.62
	foco.shadow_enabled = true
	foco.shadow_caster_mask = 2
	foco.shadow_bias = 0.12
	add_child(foco)
	foco.position = Vector3(-0.35, 4.7, -2.95)
	foco.look_at(Vector3(0, 0.90, -3.93))


func _laterais() -> void:
	for s in [-1, 1]:
		var lado := parede_saida if s > 0 else self
		Forma.caixa(lado, Vector3(8.55 * s, 0.74, 0), Vector3(0.32, 1.48, 9.86), painel)
		for z in [-2.42, 0.28, 2.91]:
			Forma.caixa(lado, Vector3(8.36 * s, 0.76, z), Vector3(0.07, 1.22, 2.42), lambril)
			for a in [-1.0, 1.0]:
				Forma.caixa(
					lado, Vector3(8.32 * s, 0.76, z + 1.114 * a), Vector3(0.02, 1.06, 0.029), galeria.latao
				)
				Forma.caixa(lado, Vector3(8.32 * s, 0.76 + 0.53 * a, z), Vector3(0.02, 0.025, 2.25), galeria.latao)
				for h in [-1.0, 1.0]:
					Forma.haste(
						lado,
						Vector3(8.31 * s, 0.76 + 0.224 * h, z),
						Vector3(8.31 * s, 0.76, z + 0.34 * a),
						0.026,
						galeria.latao
					)
		for y in [0.1, 1.3, 1.51]:
			Forma.caixa(lado, Vector3(8.50 * s, y, 0), Vector3(0.46, 0.04, 9.86), galeria.latao)


func _barreira() -> void:
	portao = Forma.grupo(barreira, "Porta pesada", Vector3(0, 0, -1.49))
	for s in [-1.0, 1.0]:
		var p := Forma.grupo(barreira, "Mecanismo", Vector3(1.14 * s, 0, -1.49))
		Forma.pedestal(p, 0.23, 0.65, galeria.verde, galeria.fundo, galeria.latao)
		Forma.esfera(p, Vector3.UP * 0.68, 0.092, _sinal)
	for y in [0.1, 0.57]:
		Forma.caixa(portao, Vector3(0, y, 0), Vector3(2.12, 0.037, 0.05), galeria.latao)
	for i in range(-5, 6):
		Forma.caixa(portao, Vector3(0.182 * i, 0.35, 0), Vector3(0.019, 0.46, 0.019), galeria.latao)
	fecho = Forma.grupo(portao, "Medalhão", Vector3.UP * 0.37)
	Forma.caixa(fecho, Vector3.ZERO, Vector3(0.32, 0.32, 0.074), galeria.dourado)
	Forma.caixa(fecho, Vector3.ZERO, Vector3(0.26, 0.26, 0.092), galeria.escuro)
	for s in [-1.0, 1.0]:
		Forma.caixa(fecho, Vector3(0, 0, 0.052 * s), Vector3(0.19, 0.037, 0.019), _sinal).rotation.z = PI / 4
		Forma.esfera(fecho, Vector3(0, 0, 0.048 * s), 0.053, _sinal)
	Forma.agrupar(portao, [fecho])
	Forma.agrupar(fecho)


func abrir_passagem(u: float) -> void:
	var girar := smoothstep(0.0, 0.43, u)
	fecho.rotation.z = PI / 4 + PI / 2 * girar
	_sinal.emission_energy_multiplier = 0.21 + 2.4 * girar - 1.81 * smoothstep(0.54, 1.0, u)
	portao.position.y = -0.68 * smoothstep(0.35, 1.0, u)


func _porta() -> void:
	var p := Forma.grupo(self, "Saída", Vector3(7.98, 0, 0.55))
	p.rotation.y = -1.18
	Forma.caixa(p, Vector3(0, 1.27, -0.087), Vector3(1.8, 2.54, 0.18), galeria.fundo).reparent(parede_saida)
	for x in [-0.93, 0.93]:
		Forma.caixa(p, Vector3(x, 1.35, 0), Vector3(0.21, 2.7, 0.29), galeria.latao)
		Forma.caixa(p, Vector3(x, 1.35, 0.15), Vector3(0.12, 2.7, 0.069), galeria.verde)
	for y in [2.47, 2.79]:
		Forma.caixa(p, Vector3(0, y, 0), Vector3(2.25, 0.084, 0.31), galeria.latao)
	batente = Forma.grupo(p, "Folha", Vector3(0.86, 0, 0.04))
	Forma.caixa(batente, Vector3(-0.86, 1.22, 0), Vector3(1.72, 2.42, 0.11), galeria.jacaranda)
	for j in range(-4, 5):
		Forma.haste(
			batente,
			Vector3(-0.86, 0.15, 0.081),
			Vector3(-0.86 + 0.19 * j, 2.26 - absf(j) * 0.07, 0.081),
			0.023,
			galeria.latao
		)
	Forma.esfera(batente, Vector3(-1.52, 1.14, 0.11), 0.092, galeria.dourado)
	Forma.caixa(p, Vector3(0, 2.64, 0.142), Vector3(2.13, 0.27, 0.057), galeria.verde)
	var placa := Label3D.new()
	placa.text = "S A Í D A"
	placa.font = preload("res://fontes/jost.res")
	placa.font_size = 48
	placa.pixel_size = 0.005
	placa.modulate = Color("93facc")
	placa.outline_size = 0
	placa.position = Vector3(0, 2.64, 0.19)
	p.add_child(placa)
	luz_saida = Forma.luz(self, Vector3(7.6, 1.96, 0.98), Color("63ffd3"), 0.32, 3.52)


func atualizar(t: float, delta: float, voltando: bool) -> void:
	if galeria.visible:
		galeria.agua.set_shader_parameter("instante", t)
		galeria.corrente.set_shader_parameter("instante", t)
	if galeria.relogio.visible:
		galeria.relogio.avancar(-delta if voltando else delta)
	vitrine.atualizar(t)
	foco.light_energy = lerpf(foco.light_energy, 2.37 if vitrine.joia.visible else 0.48, 1.0 - exp(-delta * 4.9))
	if not voltando:
		batente.rotation.y = move_toward(batente.rotation.y, -1.41 if saida_aberta else 0.0, delta * 1.76)
	luz_saida.light_energy = 1.95 + 0.21 * sin(t * 3.0) if saida_aberta else 0.34
	if ala != null:
		ala.atualizar(t, -delta if voltando else delta)
