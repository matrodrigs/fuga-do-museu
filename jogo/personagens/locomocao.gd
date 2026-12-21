extends RefCounted

const Sapato = preload("res://personagens/sapatos.gd")
const OMBRO := 4
const PE := 8
const LADO := 6
const CANAIS := OMBRO + 2 * LADO
const FRENTE := [0.458, 0.447, 0.253]
const APOIO := [1.1875, 1.0625, 0.64583333]
const LARGURA := [0.067, 0.070, 0.066]
const AMOSTRAS := 96
const CALCANHAR := 0.118

var espera: PackedVector3Array
var andar: PackedVector3Array
var corrida: PackedVector3Array
var pose := PackedVector3Array()
var marcas: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var ponta := Vector2.ZERO
var rumo := Vector2.ZERO
var altura := Vector2.ZERO
var pinos: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var peso := Vector2.ZERO
var direcao := Vector2.ZERO
var elevacao := Vector2.ZERO
var pe_inclinado := Vector2.ZERO
var posicao: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]


func vestir(modelo: Resource) -> void:
	espera = modelo.get_meta(&"espera")
	andar = modelo.get_meta(&"andar")
	corrida = modelo.get_meta(&"correr")
	pose.resize(CANAIS)


func amostrar(tempo: float, fase: float, m: float, pressa: float, impulso := 0.0) -> void:
	var t := fposmod(fase / TAU, 1.0) * AMOSTRAS
	var a := int(t) % AMOSTRAS * CANAIS
	var b := (a + CANAIS) % andar.size()
	var w := t - floorf(t)
	var u := fposmod(tempo / 5.0, 1.0) * AMOSTRAS
	var c := int(u) % AMOSTRAS * CANAIS
	var d := (c + CANAIS) % espera.size()
	var f := u - floorf(u)
	var peito := m + 0.414 * impulso
	var braco := m - 0.219 * impulso
	for i in CANAIS:
		var valor := andar[a + i].lerp(andar[b + i], w)
		if pressa != 0.0:
			var rapido := corrida[a + i].lerp(corrida[b + i], w)
			valor = valor.lerp(rapido, pressa)
		if i < OMBRO or (i - OMBRO) % LADO < PE - OMBRO:
			var peso_pose := m if i < 2 else (peito if i < OMBRO else braco)
			valor = espera[c + i].lerp(espera[d + i], f).lerp(valor, peso_pose)
		pose[i] = valor


static func rodar(p: float) -> float:
	var raio := -Sapato.SALTO if p < 0.0 else Sapato.APOIO
	return -0.09 * sin(p) - raio * (1.0 - cos(p))


static func base_pe(i: int, farda: bool, ereta: float) -> Vector3:
	var s := -1.0 if i == 0 else 1.0
	var z := s * 0.182 if farda else lerpf(-s * 0.194 - 0.012, s * 0.143 - 0.02, ereta)
	return Vector3(s * (0.093 + 0.022 * ereta), 0, z)


func pes(m: float, passo: float, ereta: float, farda: bool, pivo: float) -> void:
	for i in 2:
		var k := PE + LADO * i
		var s := -1.0 if i == 0 else 1.0
		var base := base_pe(i, farda, ereta)
		var p := CALCANHAR * (1.0 - ereta) if not farda and i == 0 else 0.0
		var giro := pose[k + 1]
		ponta[i] = lerpf(p, giro.x, m)
		rumo[i] = lerpf(-s * 0.069, giro.y, m)
		altura[i] = pose[k].y * m + 0.079 * maxf(0.0, pivo * s)
		marcas[i] = Vector3(pose[k].x, 0, pose[k].z * passo)
		var delta := marcas[i]
		delta += Basis(Vector3.UP, rumo[i]).z * rodar(ponta[i])
		posicao[i] = base.lerp(delta, m)
		posicao[i].z *= 1.0 - 0.643 * absf(pivo)


func firmar(i: int, local: Vector3, angulo: float, forca: float, nivel := -0.1, rotacao := 0.0) -> void:
	pinos[i] = Vector3(local.x, 0.0, local.z)
	peso[i] = forca
	direcao[i] = angulo + (1.0 - 2.0 * i) * 0.069
	elevacao[i] = nivel
	pe_inclinado[i] = rotacao


func aplicar(pes_ator: Array[Sapato]) -> void:
	for i in 2:
		var pe := pes_ator[i]
		if peso[i] > 0.0:
			var w := peso[i]
			if elevacao[i] >= 0.0:
				ponta[i] = lerpf(ponta[i], pe_inclinado[i], w)
				altura[i] = lerpf(altura[i], elevacao[i], w)
			rumo[i] = lerp_angle(rumo[i], direcao[i], w)
			var delta := Basis(Vector3.UP, rumo[i]).z * rodar(ponta[i])
			posicao[i] = posicao[i].lerp(pinos[i] + delta, w)
			peso[i] = 0.0
		pe.position = posicao[i] + Vector3.UP * (pe.pisar(ponta[i], altura[i]) + altura[i])
		pe.rotation = Vector3(-ponta[i], rumo[i], 0.0)
