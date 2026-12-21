@abstract
extends Node3D

const Forma = preload("res://geometria/formas.gd")
const Malha = preload("res://geometria/malha.gd")
const Mapa = preload("res://logica/mapa.gd")
const Portoes = preload("res://cenarios/portoes.gd")
const Vitrola = preload("res://cenarios/vitrola.gd")
const Ponte = preload("res://cenarios/ponte.gd")

var nivel: int
var vitrola: Vitrola
var portoes: Portoes
var ponte: Ponte
var latao := Forma.material("ca903f", 0.52, 0.34, 0.10)
var ouro := Forma.material("f8ce7d", 0.48, 0.3, 0.22)
var opala := Forma.material("ffe8bc", 0.03, 0.28, 1.35)
var sombra := Forma.material("07191e", 0.18)
var esmalte := Forma.material("144544", 0.34, 0.44)
var relevo := Forma.policromia(0.44, 0.36)


func montar(mapa: Mapa) -> void:
	nivel = mapa.nivel
	_decorar()
	Forma.agrupar(self)
	if not mapa.flores.is_empty():
		portoes = Portoes.new()
		add_child(portoes)
		portoes.montar(mapa)
	if not mapa.notas.is_empty():
		vitrola = Vitrola.new()
		add_child(vitrola)
		vitrola.montar(mapa)
	if mapa.ponte:
		ponte = Ponte.new()
		add_child(ponte)
		ponte.montar()


@abstract func _decorar() -> void


func _piso(shader: Shader) -> ShaderMaterial:
	var piso := ShaderMaterial.new()
	piso.shader = shader
	var plano := PlaneMesh.new()
	plano.size = Vector2(17.5, 9.9)
	Forma.modelo(self, plano, piso, Vector3.ZERO)
	Forma.caixa(self, Vector3(0, -0.938, 0), Vector3(17.42, 0.21, 9.84), sombra)
	for lado in [-1.0, 1.0]:
		Forma.caixa(self, Vector3(0, -0.43, 4.89 * lado), Vector3(17.4, 0.858, 0.12), esmalte)
		Forma.caixa(self, Vector3(8.67 * lado, -0.43, 0), Vector3(0.15, 0.858, 9.9), esmalte)
		Forma.caixa(self, Vector3(0, -0.114, 4.93 * lado), Vector3(17.5, 0.044, 0.095), latao)
	return piso


func _arandela(p: Vector3, escala: float) -> void:
	var a := Forma.grupo(self, "Opalina", p)
	a.scale = Vector3.ONE * escala
	Forma.disco(a, 0.0, 0.174, 0.046, latao, 12)
	Forma.disco(a, 0.048, 0.134, 0.064, esmalte, 12)
	Forma.disco(a, 0.091, 0.142, 0.03, ouro, 12)
	Forma.esfera(a, Vector3.UP * 0.246, 0.183, opala).scale.y = 1.34
	Forma.disco(a, 0.46, 0.084, 0.037, latao, 12)
	Forma.esfera(a, Vector3.UP * 0.532, 0.059, ouro)
	Forma.halo(a, Vector3(0.0, 0.37, 0.19), Vector2.ONE * 1.69, Color(1.0, 0.56, 0.17, 0.61))


func repor(estado: Dictionary) -> void:
	if portoes:
		portoes.repor(estado.flor)
	if vitrola:
		vitrola.repor(estado.eco)
	if ponte:
		ponte.girar(estado.turno, 0.0)


func atualizar(t: float, delta: float) -> void:
	if portoes:
		portoes.atualizar(t, maxf(delta, 0.0))
	if vitrola:
		vitrola.atualizar(t, delta)
