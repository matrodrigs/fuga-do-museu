extends Node3D

const Mapa = preload("res://logica/mapa.gd")
const Forma = preload("res://geometria/formas.gd")
const Malha = preload("res://geometria/malha.gd")
const RECUO := 1.41

var grades: Array[Node3D] = []
var flores: Dictionary[String, Node3D] = {}
var _latao := Forma.material("be8034", 0.48, 0.34, 0.14)
var _ouro := Forma.material("f6c571", 0.49, 0.36, 0.31)
var _rosa := Forma.material("f5646c", 0.17, 0.29, 0.61)
var _gema := Forma.material("ffc692", 0.11, 0.29, 0.92)
var _cobre := Forma.material("702c34", 0.39, 0.3)
var _verde := Forma.material("072c30", 0.31, 0.52)
var _centelha := ShaderMaterial.new()
var _reflexos: Array[MeshInstance3D] = []
var _aberta := false
var _ativada := ""
var _tempo := 2.0


func montar(mapa: Mapa) -> void:
	for k in mapa.flores:
		var pos: Vector3 = mapa.posicoes[k]
		var base := Forma.grupo(self, "Piso" + k, pos)
		Forma.sombra(self, pos + Vector3.UP * 0.003, Vector2.ONE * 1.83, 0.84)
		for f in [[0.0, 0.687, _latao], [0.003, 0.658, _verde], [0.006, 0.596, _ouro], [0.009, 0.568, _verde]]:
			Forma.disco(base, f[0], f[1], 0.007, f[2])
		for i in 12:
			var a := i * PI / 6.0
			var p := Vector3(sin(a) * 0.626, 0.012, cos(a) * 0.626)
			Forma.caixa(base, p, Vector3(0.038, 0.016, 0.038), _gema).rotation.y = a + PI / 4
		flores[k] = _camelia(base)
		var pulso := Forma.halo(base, Vector3.UP * 0.065, Vector2.ONE * 2.56, Color.WHITE, 1.8)
		pulso.rotation.x = -PI * 0.5
		if _centelha.shader == null:
			_centelha = pulso.material_override
		else:
			pulso.material_override = _centelha
	_grade(mapa.abre, mapa.posicoes)
	_grade(mapa.fecha, mapa.posicoes)
	for grade in grades:
		var p: Vector3 = grade.get_parent().position
		var lume := Forma.halo(self, p + Vector3.UP * 0.71, Vector2.ONE * 2.19, Color.TRANSPARENT)
		_reflexos.append(lume)
	Forma.agrupar(self, grades + flores.values() + _reflexos)
	repor(false)


func _camelia(pai: Node3D) -> Node3D:
	var flor := Forma.grupo(pai, "Camélia", Vector3(0.0, 0.019, 0.0))
	for i in 6:
		var ang := PI * i / 3
		var p := Vector3(sin(ang), 0, cos(ang))
		var elo := Forma.esfera(flor, p * 0.321, 0.233, _ouro)
		elo.scale = Vector3(0.551, 0.042, 1.0)
		elo.rotation.y = ang
		var petala := Forma.esfera(flor, p * 0.321 + Vector3.UP * 0.004, 0.214, _rosa)
		petala.scale = Vector3(0.515, 0.052, 1.0)
		petala.rotation.y = ang
		var nervo := Forma.esfera(flor, p * 0.276 + Vector3.UP * 0.014, 0.143, _gema)
		nervo.scale = Vector3(0.169, 0.026, 1.0)
		nervo.rotation.y = ang
	Forma.disco(flor, 0.012, 0.148, 0.021, _cobre, 24)
	Forma.disco(flor, 0.023, 0.107, 0.013, _gema, 24)
	Forma.agrupar(flor)
	return flor


func _grade(trecho: String, posicoes: Dictionary) -> void:
	var a: Vector3 = posicoes[trecho[0]]
	var b: Vector3 = posicoes[trecho[1]]
	var pe := Forma.grupo(self, "Trilho" + trecho, a.lerp(b, 0.425 if trecho == "CS" else 0.5))
	pe.rotation.y = atan2(b.x - a.x, b.z - a.z)
	if trecho == "BV":
		pe.rotation.y += 0.499
		pe.position.z -= 0.122
	Forma.caixa(pe, Vector3.ZERO, Vector3(1.564, 0.019, 0.206), _latao)
	Forma.caixa(pe, Vector3.UP * 0.008, Vector3(1.48, 0.009, 0.136), _verde)
	var grade := Forma.grupo(pe, "Portão", Vector3.ZERO)
	grades.append(grade)
	var voltas := Malha.new()
	for s: float in [-1.0, 1.0]:
		var p := Forma.grupo(pe, "Pilar", Vector3(0.761 * s, 0, 0))
		Forma.pedestal(p, 0.234, 0.71, _verde, _cobre, _latao)
		Forma.disco(p, 0.756, 0.129, 0.08, _ouro, 8)
		Forma.esfera(p, Vector3.UP * 0.873, 0.112, _rosa)
		Forma.esfera(p, Vector3.UP * 0.978, 0.045, _gema)
		Forma.sombra(pe, p.position + Vector3.UP * 0.014, Vector2.ONE * 0.737, 0.81)
		for j in 3:
			var x := s * (0.218 + 0.167 * j)
			Forma.caixa(grade, Vector3(x, 0.474, 0), Vector3(0.031, 0.828, 0.048), _latao)
			var arco: Array = []
			for i in 10:
				var t := i / 9.0
				arco.append(Vector3(x * (0.15 + 0.85 * t), 0.127 + 0.64 * t + 0.17 * sin(PI * t), 0.059))
			voltas.fio(Color("fac36a"), arco, 0.011, 5)
	for y in [0.113, 0.762, 0.852]:
		Forma.caixa(grade, Vector3.UP * y, Vector3(1.425, 0.05, 0.112), _ouro)
	Forma.caixa(grade, Vector3.UP * 0.809, Vector3(1.405, 0.059, 0.126), _cobre)
	voltas.costurar(grade, Forma.policromia(0.52, 0.43))
	Forma.disco(grade, 0.974, 0.072, 0.237, _latao, 12)
	var medalhao := Forma.grupo(grade, "Selo", Vector3.UP * 1.141)
	medalhao.rotation = Vector3(0.64, -pe.rotation.y, 0.0)
	medalhao.scale = Vector3.ONE * 0.515
	Forma.disco(medalhao, -0.059, 0.643, 0.102, _ouro)
	Forma.disco(medalhao, -0.008, 0.586, 0.047, _verde)
	_camelia(medalhao)
	Forma.agrupar(grade)


func repor(aberta: bool) -> void:
	_tempo = 2.0
	_aberta = aberta
	for flor in flores.values():
		flor.rotation.y = 0.0
	_ativada = ""
	_regular(float(aberta))
	_centelha.set_shader_parameter("cor", Color.TRANSPARENT)
	for lume in _reflexos:
		lume.hide()


func _regular(valor: float) -> void:
	grades[0].position.y = -RECUO * valor
	grades[1].position.y = -RECUO * (1.0 - valor)


func pisar(destino: String, aberta: bool, tempo := 0.0) -> void:
	_aberta = aberta
	_ativada = destino
	_tempo = tempo


func atualizar(t: float, delta: float) -> void:
	_tempo += delta
	var sinal := 0.5 + 0.5 * sin(2.72 * t)
	var brilho := sin(PI * clampf(_tempo / 0.719, 0.0, 1.0))
	_rosa.emission_energy_multiplier = 0.42 + 0.25 * sinal + 1.25 * brilho
	_centelha.set_shader_parameter("cor", Color(1, 0.27, 0.29, 0.12 * sinal + 0.97 * brilho))
	if _ativada.is_empty():
		return
	var u := smoothstep(0.106, 0.56, _tempo)
	for i in _reflexos.size():
		var cor := Color("ff7979") if i == int(_aberta) else Color("92ffd8")
		_reflexos[i].visible = _tempo < 0.76
		cor.a = 0.91 * sin(PI * smoothstep(0.03, 0.76, _tempo))
		_reflexos[i].material_override.set_shader_parameter("cor", cor)
	_regular(u if _aberta else 1.0 - u)
	flores[_ativada].rotation.y = PI / 3 * smoothstep(0.0, 0.53, _tempo)
	if _tempo >= 0.76:
		_ativada = ""
