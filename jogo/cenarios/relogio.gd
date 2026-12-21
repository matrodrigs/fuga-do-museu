extends Node3D

const Forma = preload("res://geometria/formas.gd")

var ouro := Forma.material("db9e50", 0.63, 0.31, 0.138)
var bronze := Forma.material("a36532", 0.47, 0.33)
var onix := Forma.material("0b1827", 0.31, 0.28)
var laca := Forma.material("173347", 0.25, 0.33)
var opala := Forma.material("e6c58a", 0.12, 0.48, 0.32)
var veludo := Forma.material("73152a", 0.04, 0.75, 0.025)
var segundos := Node3D.new()


func montar() -> void:
	position = Vector3(2.53, 0, 0.07)
	_cercado()
	var base := Forma.grupo(self, "Pedestal", Vector3.ZERO)
	base.rotation.y = -0.173
	Forma.sombra(base, Vector3.UP * 0.041, Vector2(2.6, 1.83), 0.95)
	for p in [
		[0.082, 1.27, 0.12, 0.96, onix],
		[0.154, 1.24, 0.034, 0.9, ouro],
		[0.207, 1.23, 0.076, 0.84, laca],
		[0.25, 1.15, 0.024, 0.79, bronze],
		[0.46, 0.94, 0.43, 0.64, onix],
		[0.69, 1.18, 0.067, 0.77, ouro],
		[0.77, 1.21, 0.097, 0.81, laca]
	]:
		Forma.caixa(base, Vector3.UP * p[0], Vector3(p[1], p[2], p[3]), p[4])
	for lado in [-1.0, 1.0]:
		for i in 3:
			var h := 0.786 - i * 0.16
			var pos := Vector3(lado * (0.475 + i * 0.125), 0.8 + h * 0.5, -0.179)
			Forma.caixa(base, pos, Vector3(0.126, h, 0.258), laca)
			Forma.caixa(base, pos + Vector3.BACK * 0.13, Vector3(0.032, h, 0.021), ouro)
			Forma.caixa(base, pos + Vector3.UP * h * 0.5, Vector3(0.135, 0.043, 0.272), ouro)
			Forma.caixa(
				base, Vector3(lado * (0.393 - 0.065 * i), 0.463, 0.328), Vector3(0.028, 0.344, 0.02), bronze
			)
	var mostrador := Forma.grupo(base, "Mostrador", Vector3(0, 1.374, 0.061))
	mostrador.rotation.x = -0.411
	for faixa in [
		[0.0, 0.619, 0.29, onix],
		[0.138, 0.625, 0.055, bronze],
		[0.173, 0.599, 0.046, ouro],
		[0.196, 0.565, 0.029, onix],
		[0.211, 0.525, 0.015, ouro],
		[0.222, 0.512, 0.013, opala],
		[0.231, 0.393, 0.013, bronze],
		[0.241, 0.381, 0.013, laca],
		[0.251, 0.343, 0.012, ouro],
		[0.258, 0.332, 0.014, onix]
	]:
		var disco := Forma.disco(mostrador, 0, faixa[1], faixa[2], faixa[3], 72)
		disco.position.z = faixa[0]
		disco.rotation.x = PI * 0.5
	for i in 60:
		var a := TAU * i / 60.0
		var hora := i % 5 == 0
		var radial := Vector3(sin(a), cos(a), 0)
		var marca := radial * (0.455 if hora else 0.48)
		var tam := Vector3(0.029, 0.079, 0.008) if hora else Vector3(0.009, 0.031, 0.008)
		Forma.caixa(mostrador, marca + Vector3.BACK * 0.233, tam, onix).rotation.z = -a
		if hora:
			Forma.haste(
				mostrador,
				radial * 0.154 + Vector3.BACK * 0.267,
				radial * 0.292 + Vector3.BACK * 0.267,
				0.008,
				bronze
			)
			Forma.caixa(mostrador, radial * 0.286 + Vector3.BACK * 0.271, Vector3(0.024, 0.024, 0.008), ouro).rotation.z = (
				PI * 0.25 - a
			)
			Forma.esfera(mostrador, radial * 0.554 + Vector3.BACK * 0.221, 0.016, opala)
	for p in [[-0.96, 0.308, 0.036, 0.295], [0.86, 0.428, 0.024, 0.325]]:
		var dir := Vector3(sin(p[0]), cos(p[0]), 0)
		var inicio: Vector3 = Vector3.BACK * p[3]
		Forma.haste(mostrador, inicio - dir * 0.076, inicio + dir * p[1], p[2], ouro)
		Forma.esfera(mostrador, inicio + dir * (p[1] - 0.061), p[2] * 0.827, opala)
	mostrador.add_child(segundos)
	Forma.caixa(segundos, Vector3(0, 0.16, 0.363), Vector3(0.016, 0.55, 0.011), veludo)
	Forma.esfera(mostrador, Vector3.BACK * 0.376, 0.038, ouro)
	Forma.agrupar(self, [segundos])


func _cercado() -> void:
	for p in [
		[0.011, 1.89, 3.22, bronze],
		[0.018, 1.84, 3.17, veludo],
		[0.024, 1.746, 3.07, ouro],
		[0.03, 1.711, 3.035, veludo]
	]:
		Forma.caixa(self, Vector3.UP * p[0], Vector3(p[1], 0.009, p[2]), p[3])
	var postes: Array[Vector3] = []
	for s in [-1, 1]:
		for z in [-1.34, 0.0, 1.34]:
			var p := Vector3(s * 0.794, 0, z * s)
			postes.append(p + Vector3.UP * 0.589)
			var poste := Forma.grupo(self, "Baliza", p)
			Forma.disco(poste, 0.072, 0.12, 0.076, bronze, 16)
			Forma.disco(poste, 0.117, 0.091, 0.029, ouro, 16)
			Forma.disco(poste, 0.371, 0.031, 0.518, ouro, 12)
			Forma.disco(poste, 0.58, 0.058, 0.044, bronze, 12)
			Forma.esfera(poste, Vector3.UP * 0.655, 0.079, ouro)
	for i in postes.size():
		var inicio := postes[i - 1]
		var fim := postes[i]
		var anterior := inicio
		for j in range(1, 13):
			var u := j / 12.0
			var ponto := inicio.lerp(fim, u) + Vector3.DOWN * (0.812 * u * (1.0 - u))
			Forma.haste(self, anterior, ponto, 0.044, veludo)
			anterior = ponto
