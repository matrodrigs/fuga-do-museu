extends RefCounted

const Forma = preload("res://geometria/formas.gd")
const Malha = preload("res://geometria/malha.gd")
const FOLHAS := [
	Color("18523e"), Color("357558"), Color("78a551"), Color("277a65"), Color("809940"), Color("306743")
]

var _ramos := Malha.new()
var _sorte := RandomNumberGenerator.new()


func _init(semente := 13) -> void:
	_sorte.seed = semente


func _folha(de: Vector3, arco: Vector3, ate: Vector3, largura: float, cor: Color, petala := false) -> void:
	var lado := (ate - de).cross(Vector3.UP).normalized()
	var base := cor.darkened(0.45)
	var secoes := 4 if petala else 6
	for i in secoes:
		var u := float(i) / (secoes - 1)
		var a := de.lerp(arco, u)
		var b := arco.lerp(ate, u)
		var centro := a.lerp(b, u)
		var raio := largura * (0.028 + pow(absf(sin(u * PI)), 0.76) * (0.55 + u if petala else 1.19 - 0.29 * u))
		if petala and i == secoes - 1:
			raio = largura * 0.35
		var normal := lado.cross(b - a).normalized()
		var tom := base.lerp(cor, smoothstep(0.0, 0.79, u))
		var k := _ramos.pontos.size()
		var dobra := raio * (-0.34 if petala else 0.234)
		_ramos.pontos.append(centro - lado * raio)
		_ramos.pontos.append(centro + normal * dobra)
		_ramos.pontos.append(centro + lado * raio)
		_ramos.cores.append(tom.darkened(0.114))
		_ramos.cores.append(tom.lightened(0.18 if petala else 0.126))
		_ramos.cores.append(tom)
		_ramos.normais.append((normal - 0.35 * lado).normalized())
		_ramos.normais.append(normal)
		_ramos.normais.append((normal + 0.35 * lado).normalized())
		if i > 0:
			_ramos.indices.append_array(
				[k - 3, k, k - 2, k - 2, k, k + 1, k - 2, k + 1, k - 1, k - 1, k + 1, k + 2]
			)


func _verde() -> Color:
	return FOLHAS[_sorte.randi_range(0, FOLHAS.size() - 1)]


func tufo(pe: Vector3, altura: float, quantidade: int) -> void:
	for i in quantidade:
		var a := 2.4 * i + _sorte.randf_range(-0.4, 0.4)
		var lado := Vector3(sin(a), 0, cos(a))
		var r := _sorte.randf_range(0.16, 0.65)
		var h := altura * (1.15 - 1.54 * r) * _sorte.randf_range(0.68, 1.3)
		var arco := pe + Vector3.UP * (h + altura * 0.27) + lado * r * altura * 0.48
		var ponta := pe + lado * r * altura + Vector3.UP * h
		_folha(pe, arco, ponta, altura * _sorte.randf_range(0.064, 0.132), _verde())


func palmeira(pe: Vector3, altura: float) -> void:
	for i in 7:
		var a := i * 2.4 + _sorte.randf()
		var lado := Vector3(sin(a), 0, cos(a))
		var transversal := lado.cross(Vector3.UP)
		var l := _sorte.randf_range(0.318, 0.83)
		var arco := pe + altura * (lado * l * 0.31 + Vector3.UP * 1.26)
		var ponta := pe + altura * (lado * l + Vector3.UP * (1.24 - l))
		var linha := [pe]
		for j in 8:
			var u := 0.28 + j * 0.10
			var inicio := pe.lerp(arco, u)
			var fim := arco.lerp(ponta, u)
			var p := inicio.lerp(fim, u)
			linha.append(p)
			var tangente := (fim - inicio).normalized()
			for s: float in [-1.0, 1.0]:
				var asa := transversal * s * (0.18 - 0.14 * u)
				var d := tangente * (0.141 + 0.027 * sin(j)) + asa
				_folha(p, p + d * altura * 0.67, p + altura * (d - Vector3.UP * 0.093), altura * 0.032, _verde())
		_ramos.fio(Color("8d9540"), linha, altura * 0.008, 5)


func flor(p: Vector3, escala: float, tom: Color) -> void:
	for i in 10:
		var a := 2.40 * i
		var raio := Vector3(sin(a), 0, cos(a))
		var r := escala * (0.55 if i < 5 else 0.93)
		var ponto := p + raio * r + Vector3.UP * escala * (0.91 if i < 5 else 0.38)
		_folha(p, p + raio * r * 0.74, ponto, escala * 0.283, tom.lightened(0.19 if i < 5 else 0.0), true)
	_ramos.oval(Color("ffd874"), p + Vector3.UP * escala * 0.49, Vector3.ONE * escala * 0.261, Vector3.ZERO, 8)


func orquideas(pe: Vector3, h: float, cor: Color) -> void:
	var inclinacao := _sorte.randf_range(-0.34, 0.34)
	for i in 3:
		var dir := Vector3(i - 1.0 + inclinacao, 0, _sorte.randf_range(-0.4, 0.93))
		var caule := [pe, pe + Vector3.UP * h * 0.56]
		for j in 3:
			var p := pe + h * (Vector3.UP * (0.776 + 0.128 * j - absf(i - 1) * 0.164) + dir * (0.116 + 0.11 * j))
			caule.append(p)
			var tom := cor.lightened(_sorte.randf_range(0.03, 0.32))
			var raio := h * (0.128 - j * 0.02)
			for k in 5:
				var a := k * TAU / 5 + i * 0.26 + j * 0.34
				var rumo := Vector3(sin(a) + 0.218 * dir.x, cos(a) * 0.78, 0.39 - cos(a) * 0.53)
				var ponta := p + rumo * raio
				_folha(p, p.lerp(ponta, 0.73) - Vector3.BACK * raio * 0.34, ponta, raio * 0.43, tom, true)
			_ramos.oval(
				Color("ffd486"), p + Vector3.BACK * raio * 0.4, Vector3.ONE * raio * 0.242, Vector3.ZERO, 6
			)
		_ramos.fio(Color("8d9852"), caule, 0.008, 4)


func laranjeira(pe: Vector3, h: float) -> void:
	var raiz := pe + Vector3.UP * h * 0.37
	_ramos.fio(Color("573629"), [pe, pe + Vector3(-0.055, h * 0.26, 0), raiz], h * 0.031)
	for i in 13:
		var a := i * 2.4
		var rumo := Vector3(sin(a), 0, cos(a)) * (0.306 - 0.018 * i)
		var p := raiz + h * (rumo + Vector3.UP * (0.143 + 0.032 * i))
		_ramos.fio(Color("725134"), [raiz, p - Vector3.UP * 0.12, p], 0.021, 6)
		for j in 20:
			var ang := a + j * 2.4
			var v := h * Vector3(sin(ang), 0, cos(ang)) * _sorte.randf_range(0.104, 0.225)
			var d := Vector3.UP * h * _sorte.randf_range(-0.133, 0.19)
			var folha := _verde().darkened(0.092) if j % 3 != 0 else Color("6d9949")
			_folha(p, p + v * 0.64 + d + Vector3.UP * 0.17, p + v + d, 0.053 * h, folha)
			if j < 2 and i % 4 != 1:
				var cor := Color("ffaf38") if j == 0 else Color("df6421")
				var fruta := p + v * 0.79 + d * 0.58 - Vector3.UP * 0.069
				_ramos.oval(cor, fruta, Vector3.ONE * h * _sorte.randf_range(0.052, 0.075), Vector3.ZERO, 10)


func nenufares(p: Vector3, k: int) -> void:
	var folhas := [
		Vector3(0.024, 0.061, 0.114),
		Vector3(-0.329, 0.132, 0.191),
		Vector3(0.311, -0.109, 0.182),
		Vector3(0.694, 0.023, 0.148),
		Vector3(-0.69, -0.065, 0.152),
		Vector3(-0.342, -0.223, 0.129),
		Vector3(0.314, 0.231, 0.131),
		Vector3(0.029, -0.223, 0.113)
	]
	for i in folhas.size():
		var f: Vector3 = folhas[i]
		var v := p + Vector3(f.x * signf(p.z), 0.0, f.y * signf(p.x))
		var giro := _sorte.randf_range(0.0, TAU)
		var cor := _verde().lerp(Color("398065"), 0.32)
		var centro := _ramos.pontos.size()
		_ramos.pontos.append(v)
		_ramos.normais.append(Vector3.UP)
		_ramos.cores.append(cor.darkened(0.41))
		for j in 25:
			var a := giro + j * (TAU - 0.54) / 24
			var rumo := Vector3(cos(a), 0, sin(a))
			var altura := 0.006 + 0.005 * sin(3.0 * a)
			_ramos.pontos.append(v + rumo * f.z + Vector3.UP * altura)
			_ramos.normais.append((Vector3.UP - 0.17 * rumo).normalized())
			_ramos.cores.append(cor.lightened(0.093 if j % 3 == 0 else 0.0))
			if j:
				_ramos.indices.append_array([centro, centro + j, centro + j + 1])
		if i == k or i == k + 3:
			flor(v + Vector3.UP * 0.005, f.z * 0.894, Color("ffc7ac"))


func hera(p: Vector3, h: float) -> void:
	var n := _sorte.randi_range(3, 7)
	var ramo := [p]
	for i in n:
		var q := p + Vector3(0.047 * sin(2.49 * i), -i * h * 0.26, 0.067 * cos(i))
		ramo.append(q)
		var s := -1.0 if i % 2 else 1.0
		var v := Vector3(0.139 * s, -0.106, 0.094 * sin(1.547 * i))
		_folha(q, q + v + Vector3.UP * 0.092, q + v - Vector3.UP * 0.061, 0.087, _verde())
	_ramos.fio(Color("538341"), ramo, 0.011, 4)


func plantar(pai: Node3D) -> void:
	var verde := Forma.policromia(0.0, 0.64)
	verde.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ramos.costurar(pai, verde)
