extends Node3D

const Mapa = preload("res://logica/mapa.gd")
const Forma = preload("res://geometria/formas.gd")
const Malha = preload("res://geometria/malha.gd")
const Pulso = preload("res://cenarios/pulso.gd")

var disco: Node3D
var braco: Node3D
var boca := Vector3.ZERO
var ecos: Array[Node3D] = []
var teclas: Dictionary[String, Node3D] = {}
var _pulsos: Dictionary[String, Pulso] = {}
var _marcas: Array[MeshInstance3D] = []
var _luz: OmniLight3D
var _ouro := Forma.material("ffcc72", 0.53, 0.29, 0.28)
var _latao := Forma.material("c68c45", 0.49, 0.36, 0.117)
var _madeira := Forma.material("5a2223", 0.21, 0.32)
var _laca := Forma.material("100d18", 0.34, 0.31)
var _tecla := Forma.material("ffe8c2", 0.08, 0.36, 0.08)
var _esmalte := Forma.material("114958", 0.34, 0.31, 0.09)
var _azul := Forma.material("4dd8fd", 0.18, 0.35, 0.43)
var _neon := Forma.material("51daff", 0.07, 0.62, 0.61)
var _tocando := 0
var _tempo := 0.0
var _giro := 0.0
var _sulco := 0.0
var _aperto := ""


func montar(mapa: Mapa) -> void:
	var base: Vector3 = mapa.posicoes[Mapa.GRAMOFONE] + Vector3(-1.219, 0, -0.945)
	var movel := Forma.grupo(self, "Gramofone", base)
	movel.rotation.y = 0.317
	_gabinete(movel, mapa.duracao_eco)
	_campana(movel)
	for k in mapa.notas:
		var de: Vector3 = mapa.posicoes[k]
		_teclado(k, de)
		var caminho := PackedVector3Array([de])
		if k == "A":
			caminho.append(Vector3(-3.586, 0.0, -2.197))
		elif de.x < 0:
			caminho.append(Vector3(-5.51, 0, 0.0))
			caminho.append(Vector3(-5.32, 0, -2.18))
		else:
			caminho.append(Vector3(3.19, 0, -2.48))
			caminho.append(Vector3(-3.72, 0, -2.47))
		caminho.append(base)
		_pulsos[k] = Pulso.new(k, caminho)
		add_child(_pulsos[k])
	var moveis: Array = [disco, braco]
	moveis.append_array(teclas.values())
	moveis.append_array(_marcas)
	Forma.agrupar(self, moveis)
	_ondas()
	repor(0)


func _gabinete(pai: Node3D, turnos: int) -> void:
	for item in [
		[0.058, 1.326, 0.096, 1.08, _laca],
		[0.125, 1.291, 0.059, 1.047, _latao],
		[0.432, 1.187, 0.558, 0.936, _madeira],
		[0.681, 1.226, 0.052, 0.951, _latao],
		[0.754, 1.306, 0.125, 1.017, _madeira],
		[0.819, 1.336, 0.03, 1.046, _ouro],
		[0.848, 1.271, 0.042, 0.986, _laca]
	]:
		Forma.caixa(pai, Vector3.UP * item[0], Vector3(item[1], item[2], item[3]), item[4])
	for s: float in [-1.0, 1.0]:
		for f: float in [-1.0, 1.0]:
			var p := Forma.grupo(pai, "Coluna", Vector3(0.546 * s, 0.194, 0.436 * f))
			Forma.disco(p, 0.212, 0.072, 0.539, _latao, 10)
			for y in [0.03, 0.456]:
				Forma.disco(p, y, 0.089, 0.047, _ouro, 10)
	Forma.caixa(pai, Vector3(0, 0.417, 0.469), Vector3(0.848, 0.402, 0.058), _latao)
	Forma.caixa(pai, Vector3(0, 0.417, 0.487), Vector3(0.801, 0.364, 0.034), _laca)
	for j in range(-6, 7):
		Forma.caixa(pai, Vector3(j * 0.063, 0.417, 0.504), Vector3(0.019, 0.364, 0.029), _latao)
	Forma.caixa(pai, Vector3(0, 0.417, 0.524), Vector3(0.184 * turnos + 0.021, 0.198, 0.024), _laca)
	for j in turnos:
		var pos := Vector3(0.184 * (j - (turnos - 1) * 0.5), 0.417, 0.54)
		var aro := Forma.disco(pai, 0, 0.083, 0.031, _ouro, 16)
		aro.position = pos
		aro.rotation.x = PI * 0.5
		var conta := Forma.esfera(pai, pos + Vector3.BACK * 0.013, 0.064, _azul)
		conta.scale.z *= 0.62
		_marcas.append(conta)
	disco = Forma.grupo(pai, "Disco", Vector3(0.163, 0.904, 0.073))
	for item in [
		[0.0, 0.421, 0.067, _latao],
		[0.036, 0.412, 0.026, _laca],
		[0.052, 0.143, 0.008, _azul],
		[0.058, 0.109, 0.006, _esmalte],
		[0.091, 0.019, 0.061, _ouro]
	]:
		Forma.disco(disco, item[0], item[1], item[2], item[3])
	Forma.caixa(disco, Vector3(0.0, 0.063, -0.077), Vector3(0.073, 0.008, 0.02), _tecla)
	for r in [0.208, 0.268, 0.325, 0.384]:
		var sulco := TorusMesh.new()
		sulco.inner_radius = r - 0.003
		sulco.outer_radius = r + 0.003
		sulco.rings = 48
		sulco.ring_segments = 4
		Forma.modelo(disco, sulco, _esmalte, Vector3.UP * 0.048)
	Forma.caixa(disco, Vector3(0.27, 0.052, 0.04), Vector3(0.218, 0.004, 0.008), _latao)
	Forma.disco(pai, 0.904, 0.084, 0.082, _latao, 12).position += Vector3(0.527, 0, -0.326)
	braco = Forma.grupo(pai, "Agulha", Vector3(0.527, 0.87, -0.326))
	Forma.disco(braco, 0.123, 0.055, 0.236, _ouro, 12)
	Forma.disco(braco, 0.244, 0.064, 0.018, _latao, 12)
	Forma.haste(braco, Vector3.UP * 0.22, Vector3(0.0, 0.176, 0.47), 0.031, _ouro)
	Forma.esfera(braco, Vector3(0.0, 0.162, 0.47), 0.057, _latao)
	Forma.haste(braco, Vector3(0, 0.144, 0.47), Vector3(0, 0.083, 0.47), 0.014, _ouro)
	Forma.sombra(self, pai.position + Vector3.UP * 0.006, Vector2(2.432, 2.173), 0.91)


func _campana(pai: Node3D) -> void:
	var cobre := Malha.new()
	var linha: Array = []
	var pe := Vector3(-0.517, 0.856, -0.334)
	Forma.disco(pai, 0.888, 0.126, 0.049, _latao, 16).position += Vector3(pe.x, 0, pe.z)
	Forma.disco(pai, 0.922, 0.109, 0.027, _ouro, 16).position += Vector3(pe.x, 0, pe.z)
	for i in 16:
		var a := PI * i / 15
		linha.append(pe + Vector3(-0.32 * sin(a * 0.84), 0.681 * sin(a * 0.61), -0.281 * sin(a * 0.627)))
	cobre.fio(Color("ce8f40"), linha, 0.073, 9)
	var garganta: Vector3 = linha.back()
	var direcao := Vector3(0.583, 0.422, 0.663).normalized()
	var lado := Vector3.UP.cross(direcao).normalized()
	var normal := lado.cross(direcao)
	var borda := garganta + direcao * 0.743
	var dourado := Color("eda341")
	var n := 60
	var inicio := cobre.pontos.size()
	var costelas := Malha.new()
	var raios := []
	for i in 10:
		raios.append([])
	for i in 25:
		var dentro := i >= 13
		var u := (24.0 - i if dentro else float(i)) / 12.0
		var r := 0.091 + 0.509 * pow(u, 2.45)
		var p := garganta.lerp(borda, u)
		var tom := Color("5f240f").lerp(dourado, u * u) if dentro else Color("aa581e").lerp(dourado, u)
		if dentro:
			r -= 0.021
		var k := cobre.pontos.size()
		cobre.anel(p, lado * r, normal * r, n, tom, 10)
		for j in n:
			var d := cos(j * PI / 3.0)
			cobre.cores[k + j] = tom.darkened((1.0 - d) * 0.089)
			if not dentro and j % 6 == 0:
				raios[j / 6].append(cobre.pontos[k + j])
	cobre.fechar(inicio, n, false)
	cobre.oval(Color("230e0d"), garganta + direcao * 0.043, Vector3.ONE * 0.073, Vector3.ZERO, 10)
	var orla := []
	for i in n + 1:
		orla.append(cobre.pontos[inicio + 12 * n + i % n])
	costelas.fio(Color("ffda8d"), orla, 0.021, 6, direcao)
	for linha_relevo in raios:
		costelas.fio(Color("fbc465"), linha_relevo, 0.009, 4)
	cobre.costurar(pai, Forma.policromia(0.443, 0.391))
	costelas.costurar(pai, Forma.policromia(0.58, 0.321))
	boca = pai.transform * borda
	_luz = Forma.luz(self, boca + Vector3(0.418, 0.576, 0.376), Color("ffbe52"), 0.52, 2.377)


func _teclado(k: String, pos: Vector3) -> void:
	var p := Forma.grupo(self, "Teclas" + k, pos)
	Forma.disco(p, 0.002, 0.702, 0.007, _latao)
	Forma.disco(p, 0.006, 0.673, 0.006, _laca)
	Forma.disco(p, 0.011, 0.624, 0.006, _azul)
	Forma.disco(p, 0.014, 0.586, 0.006, _laca)
	var aro := Forma.grupo(p, "Piano", Vector3.ZERO)
	teclas[k] = aro
	for i in 28:
		var a := TAU * i / 28.0
		var v := Vector3(sin(a), 0, cos(a))
		var tecla := Forma.caixa(aro, v * 0.493 + Vector3.UP * 0.021, Vector3(0.094, 0.011, 0.168), _tecla)
		tecla.rotation.y = a
		if i % 7 not in [2, 6]:
			var t := a + PI / 28
			v = Vector3(sin(t), 0, cos(t))
			Forma.caixa(aro, v * 0.457 + Vector3.UP * 0.029, Vector3(0.061, 0.014, 0.108), _laca).rotation.y = t
	Forma.agrupar(aro)
	Forma.disco(p, 0.021, 0.391, 0.007, _latao)
	Forma.disco(p, 0.026, 0.36, 0.006, _laca)
	for s: float in [-1.0, 1.0]:
		var x := 0.128 * s
		var z := -0.036 * s
		var nota := Forma.esfera(p, Vector3(x - 0.035, 0.036, z + 0.131), 0.091, _azul)
		nota.scale *= Vector3(1.14, 0.061, 0.828)
		nota.rotation.y = 0.386
		Forma.caixa(p, Vector3(x + 0.042, 0.035, z - 0.022), Vector3(0.043, 0.01, 0.283), _azul)
	Forma.caixa(p, Vector3(0.042, 0.035, -0.152), Vector3(0.311, 0.011, 0.082), _azul).rotation.y = 0.276


func _ondas() -> void:
	for i in _marcas.size():
		var ar := Malha.new()
		var curva := []
		for j in 15:
			var a := j * 0.108 - 0.756
			curva.append(Vector3(cos(a), sin(a), 0.0))
		ar.fio(Color.WHITE, curva, 0.024, 6, Vector3.BACK)
		var onda := ar.costurar(self, _neon)
		onda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		onda.rotation.z = -0.099
		onda.rotation.x = -0.736
		onda.position = boca + Vector3(0.419, 0.264, 0.238)
		ecos.append(onda)


func repor(restam: int) -> void:
	_tempo = 0.0
	_aperto = ""
	compasso(restam)
	_giro = 1.0 if restam > 0 else 0.0
	_sulco = _posicao_agulha()
	disco.rotation.y = 0
	for k in teclas:
		teclas[k].rotation.y = 0.0
		teclas[k].position.y = 0.0
		_pulsos[k].hide()
	atualizar(0.0, 0.0)


func tocar(k: String, turnos: int, desde := 0.0) -> void:
	_aperto = k
	_tempo = desde
	compasso(turnos)


func _posicao_agulha() -> float:
	return float(_marcas.size() - _tocando) / (_marcas.size() - 1) if _tocando else 0.0


func apresentar(t: float) -> void:
	disco.rotation.y = TAU * pow(maxf(0.0, 1.0 - t / 2.15), 2.0)
	braco.position.y = 0.87 + 0.044 * smoothstep(0.47, 0.63, t)
	braco.rotation.y = lerpf(-0.38, 0.17, smoothstep(0.63, 1.23, t))
	_luz.light_energy += 0.56 * (1.0 - smoothstep(0.61, 1.64, t))


func compasso(restam: int) -> void:
	_tocando = restam
	for i in _marcas.size():
		_marcas[i].material_override = _neon if i < restam else _esmalte
		ecos[i].visible = i < restam


func atualizar(t: float, delta: float) -> void:
	_tempo += delta if _aperto == "" else maxf(0.0, delta)
	_giro = move_toward(_giro, 1.0 if _tocando else 0.0, absf(delta) * 3.71)
	_sulco = move_toward(_sulco, _posicao_agulha(), absf(delta) * 1.56)
	disco.rotation.y -= _giro * delta * 5.72
	braco.rotation.y = lerpf(0.17, -0.078 - 0.322 * _sulco, smoothstep(0.0, 0.68, _giro))
	braco.position.y = 0.87 + 0.044 * (1.0 - smoothstep(0.68, 1.0, _giro))
	_azul.emission_energy_multiplier = 0.572 + 0.145 * sin(2.68 * t)
	_luz.light_energy = 0.257 + (0.49 + 0.23 * sin(6.02 * _tempo)) * _giro
	if _aperto != "":
		var pulso := _pulsos[_aperto]
		pulso.propagar(_tempo, Color("71deff"))
		var pressao := smoothstep(0.0, 0.08, _tempo) * (1.0 - smoothstep(0.23, 0.48, _tempo))
		teclas[_aperto].position.y = -0.007 * pressao
		teclas[_aperto].rotation.y = smoothstep(0.0, 0.85, _tempo) * TAU / 4.0
		_azul.emission_energy_multiplier += 1.22 * pressao
		_luz.light_energy += 1.83 * sin(PI * smoothstep(pulso.duracao - 0.073, 0.76, _tempo))
		if _tempo >= 0.85:
			_aperto = ""
	for i in _tocando:
		var onda := sin(_tempo * 6.02 - i * 1.04)
		var raio := 0.638 + 0.331 * i + 0.069 * onda
		ecos[i].scale = Vector3(raio, raio * 0.71, 0.947 + 0.175 * onda)
