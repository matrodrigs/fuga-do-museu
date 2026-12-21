extends Node3D

const Forma = preload("res://geometria/formas.gd")
const Malha = preload("res://geometria/malha.gd")
const TEMPO := 0.524
const PREPARO := 0.36
const RAIO := preload("res://logica/mapa.gd").RAIO_PONTE

var passarela := Node3D.new()
var _roda := Node3D.new()
var _ouro := Forma.material("e4ab52", 0.52, 0.3, 0.18)
var _luz := Forma.material("67ead1", 0.19, 0.25, 0.75)
var _cobre := Forma.material("a45d2f", 0.48, 0.37, 0.079)
var _azul := Forma.material("103547", 0.45, 0.41)
var _sombra := Forma.material("050918", 0.16, 0.76)
var _sinais := [Forma.material("77e4db", 0.19, 0.33, 0.5), Forma.material("77e4db", 0.19, 0.33, 0.5)]


func montar() -> void:
	_poco()
	_pivo()
	_atracadouros()
	Forma.agrupar(self)
	add_child(passarela)
	add_child(_roda)
	_transmissao()
	for s: float in [-1.0, 1.0]:
		var lado := Forma.grupo(passarela, "Tabuleiro", Vector3.ZERO)
		lado.rotation.y = 0 if s > 0 else PI
		_travessia(lado)
	Forma.agrupar(passarela)
	Forma.agrupar(_roda)
	girar(0)


func _poco() -> void:
	var parede := Malha.new()
	for f in [
		[0.0, 2.166, "714427"],
		[0.008, 2.123, "e8be63"],
		[0.003, RAIO, "cb8835"],
		[-0.034, RAIO, "59331e"],
		[-0.126, RAIO, "1f1624"],
		[-0.136, 2.043, "c5843c"],
		[-0.163, 2.043, "8e5126"],
		[-0.191, 2.079, "34232d"],
		[-0.818, 2.079, "070c1b"]
	]:
		parede.anel(Vector3.UP * f[0], Vector3.RIGHT * f[1], Vector3.BACK * f[1], 96, Color(f[2]))
	parede.fechar(0, 96, false)
	parede.costurar(self, Forma.policromia(0.39, 0.41))
	Forma.disco(self, -0.804, 2.112, 0.03, _sombra, 72)
	for i in 40:
		var t := TAU * i / 40
		var eixo := Vector3(cos(t), 0, sin(t))
		var p := eixo * 2.024 - Vector3.UP * 0.381
		Forma.caixa(self, p, Vector3(0.095, 0.312, 0.092), _cobre).rotation.y = -t
		if i % 5 == 0:
			var joia := Forma.esfera(self, p - eixo * 0.063, 0.052, _luz)
			joia.scale.y *= 1.48


func _transmissao() -> void:
	for f in [
		[-0.627, 1.781, 0.102, _cobre],
		[-0.575, 1.722, 0.021, _ouro],
		[-0.556, 1.663, 0.013, _azul],
		[-0.546, 1.514, 0.009, _cobre],
		[-0.527, 1.474, 0.038, _sombra],
		[-0.495, 0.952, 0.038, _cobre],
		[-0.471, 0.886, 0.047, _ouro]
	]:
		Forma.disco(_roda, f[0], f[1], f[2], f[3], 64)
	for i in 48:
		var a := TAU * i / 48.0
		var eixo := Vector3(sin(a), 0, cos(a))
		var dente := Forma.caixa(_roda, eixo * 1.846 - Vector3.UP * 0.636, Vector3(0.102, 0.104, 0.202), _cobre)
		dente.rotation.y = a
		if i % 4 == 0:
			Forma.caixa(_roda, eixo * 1.221 - Vector3.UP * 0.498, Vector3(0.108, 0.058, 0.648), _cobre).rotation.y = a
			Forma.esfera(_roda, eixo * 1.594 - Vector3.UP * 0.541, 0.034, _ouro)
		if i % 2 == 0:
			Forma.caixa(_roda, eixo * 0.936 - Vector3.UP * 0.481, Vector3(0.125, 0.079, 0.188), _cobre).rotation.y = a
	Forma.disco(passarela, -0.352, 0.872, 0.091, _cobre)
	Forma.disco(passarela, -0.292, 0.842, 0.03, _ouro)


func _pivo() -> void:
	for f in [
		[-0.411, 0.572, 0.546, _sombra],
		[-0.197, 0.728, 0.073, _cobre],
		[-0.154, 0.697, 0.025, _ouro],
		[-0.085, 0.711, 0.135, _azul],
		[-0.04, 0.737, 0.053, _ouro],
		[-0.012, 0.682, 0.009, _azul],
		[-0.007, 0.576, 0.006, _ouro],
		[-0.003, 0.562, 0.006, _sombra]
	]:
		Forma.disco(self, f[0], f[1], f[2], f[3], 64)
	for i in 16:
		var a := TAU * i / 16.0
		var eixo := Vector3(sin(a), 0, cos(a))
		var q := Forma.caixa(self, eixo * 0.627 - Vector3.UP * 0.003, Vector3(0.031, 0.009, 0.047), _ouro)
		q.rotation.y = a
		var raio := Forma.esfera(self, eixo * 0.405, 0.12, _ouro)
		raio.rotation.y = a
		raio.scale *= Vector3(0.185, 0.024, 1.0 if i % 2 == 0 else 0.52)


func _atracadouros() -> void:
	for i in 4:
		var ponta := Forma.grupo(self, "Encaixe", Vector3.ZERO)
		ponta.rotation.y = i * PI / 2
		var luz: StandardMaterial3D = _sinais[i % 2]
		for s: float in [-1.0, 1.0]:
			var p := Vector3(2.124, 0.0, 0.584 * s)
			var b := Forma.grupo(ponta, "Guia", p)
			Forma.disco(b, 0.018, 0.136, 0.057, _ouro, 8)
			Forma.disco(b, 0.103, 0.094, 0.15, _azul, 8)
			Forma.disco(b, 0.167, 0.105, 0.048, _ouro, 8)
			Forma.esfera(b, Vector3.UP * 0.233, 0.098, luz)
		for j in range(-3, 4):
			var x := sqrt(RAIO * RAIO - j * j * 0.0169)
			var marca := Forma.caixa(ponta, Vector3(x + 0.047, 0.018, 0.13 * j), Vector3(0.052, 0.014, 0.093), luz)
			marca.rotation.y = -j * 0.063


func _travessia(pai: Node3D) -> void:
	Forma.caixa(pai, Vector3(1.219, -0.176, 0), Vector3(1.462, 0.251, 1.041), _azul)
	Forma.caixa(pai, Vector3(1.223, -0.254, 0), Vector3(1.483, 0.048, 1.072), _ouro)
	for i in 8:
		var x := 0.724 + i * 0.164
		Forma.caixa(pai, Vector3(x, -0.054, 0), Vector3(0.158, 0.102, 1.011), _cobre)
		Forma.caixa(pai, Vector3(x, -0.021, 0), Vector3(0.139, 0.041, 0.773), _ouro)
		Forma.caixa(pai, Vector3(x, -0.006, 0), Vector3(0.16, 0.016, 0.459), _azul)
	for s: float in [-1.0, 1.0]:
		var z := s * 0.487
		Forma.caixa(pai, Vector3(1.288, -0.03, z), Vector3(1.351, 0.114, 0.114), _ouro)
		Forma.caixa(pai, Vector3(1.279, 0.031, z), Vector3(1.264, 0.011, 0.036), _cobre)
		for j in 5:
			Forma.esfera(pai, Vector3(0.681 + j * 0.298, 0.039, z), 0.043, _cobre)
		Forma.caixa(pai, Vector3(1.338, 0.005, s * 0.25), Vector3(1.184, 0.01, 0.034), _luz)
	for j in range(-4, 5):
		var x := sqrt(2.028 * 2.028 - j * j * 0.01188)
		Forma.caixa(pai, Vector3(x - 0.062, -0.062, j * 0.109), Vector3(0.128, 0.134, 0.109), _ouro)


func girar(turno: int, tempo := -PREPARO) -> void:
	var u := smoothstep(0.0, TEMPO, tempo)
	var aviso := smoothstep(-PREPARO, -0.022, tempo) * (1.0 - smoothstep(0.035, 0.32, tempo))
	var quartos := turno % 4 + u
	passarela.rotation.y = quartos * PI / 2.0
	_roda.rotation.y = -quartos * PI - 0.283 * aviso
	var alinhamento := pow(cos(u * PI), 4.0)
	_luz.albedo_color = Color("264953").lerp(Color("67ead1"), alinhamento)
	_luz.emission_energy_multiplier = 0.85 * alinhamento
	for i in 2:
		var acesa := absf(cos((quartos - i) * PI * 0.5))
		var antecipar := aviso if i != turno % 2 else 0.0
		var cor := Color("172732").lerp(Color("78f6df"), acesa * acesa)
		var sinal: StandardMaterial3D = _sinais[i]
		sinal.albedo_color = cor.lerp(Color("ffd489"), antecipar)
		sinal.emission = sinal.albedo_color
		sinal.emission_energy_multiplier = 0.735 * pow(acesa, 5.0) + 1.4 * antecipar
