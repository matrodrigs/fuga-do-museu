extends Node3D

const Mao = preload("res://personagens/mao.gd")
const Malha = preload("res://geometria/malha.gd")
const OURO := Color("ec9a3088")
const OURO_VELHO := Color("ac4a148b")
const FIO := Color("ffce658b")
const PINGO := Color("fff0ac36")
const PEROLA := Color("fff2daca")
const SECOES := 114
const PULSO := Vector3(1.026, 2.774, 2.616)
const VITRINE := Vector3(0.3, PI - 1.004, PI)
const ESCALA := 0.173
const SOLTAR := 0.639
const PRESA := Vector3(0.151, 0.852, -2.27)
const GUARDADO := Vector3(0.226, PI + 0.078, -3.077)

static var pega := Basis.from_euler(PRESA) * Basis(Vector3.BACK, -1.98)
static var pino := Basis.from_euler(PULSO).inverse() * Basis.from_euler(VITRINE)

static var _malha: ArrayMesh

var modelo := MeshInstance3D.new()
var brilho: Vector3
var borda: Vector3
var metal := ShaderMaterial.new()


static func coleta(t: float) -> Basis:
	return pino.slerp(pega, smoothstep(0.251, 0.502, t))


func _bordas(u: float) -> Array[Vector3]:
	var abertura := 0.943
	var a := lerpf(abertura, TAU - abertura, u)
	var de := 0.393
	var r := Vector2(cos(abertura) - de, sin(abertura)).length()
	var e := atan2(sin(abertura), cos(abertura) - de)
	var b := lerpf(e, TAU - e, u)
	var pos := Vector3(0.096, 0.0, 0.0)
	var q := pos + Vector3(cos(a), sin(a), 0.0) * 0.402
	var p := pos + Vector3(de + r * cos(b), r * sin(b), 0.0) * 0.402
	return [q, p]


func _ponto(u: float, w: float) -> Vector3:
	var face := _bordas(u)
	return (
		face[0].lerp(face[1], w)
		+ Vector3.BACK * sqrt(maxf(0.0, 1.0 - pow(2.0 * w - 1.0, 2.0))) * 0.054 * sin(PI * u)
	)


func _ready():
	brilho = _ponto(0.204, 0.131) + Vector3.BACK * 0.019
	borda = _ponto(0.742, 0.173)
	borda.z = -0.013
	if _malha == null:
		_montar()
	metal.shader = preload("res://materiais/metal.gdshader")
	modelo.mesh = _malha
	modelo.material_override = metal
	modelo.extra_cull_margin = 0.2
	add_child(modelo)


func _montar() -> void:
	var t := Malha.new()
	for k in SECOES + 1:
		var u := float(k) / SECOES
		var face := _bordas(clampf(u, 0.001, 0.999))
		t.anel(
			(face[0] + face[1]) * 0.5,
			(face[0] - face[1]) * 0.5,
			Vector3.BACK * (0.002 + 0.052 * sin(PI * u)),
			24,
			OURO
		)
	t.fechar(0, 24)
	var distante := t.indices.duplicate()
	_cravejar(t, distante)
	t.eixo.basis = Basis(Vector3.RIGHT, PI)
	_cravejar(t, distante)
	_malha = ArrayMesh.new()
	_malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t.dados_de_superficie(), [], {0.006: distante})


func _cravejar(t: Malha, distante: PackedInt32Array) -> void:
	var inicio := t.indices.size()
	for w in [0.051, 0.157, 0.843, 0.949]:
		var linha := []
		for i in range(1, SECOES):
			linha.append(_ponto(float(i) / SECOES, w))
		t.fio(
			FIO if w < 0.1 or w > 0.9 else OURO_VELHO,
			linha,
			0.0046 if w < 0.1 or w > 0.9 else 0.0029,
			8,
			Vector3.BACK
		)
	distante.append_array(t.indices.slice(inicio))
	for lado in [0.105, 0.895]:
		for i in 55:
			var u := 0.058 + 0.884 * i / 54.0
			var pos := _ponto(u, lado)
			var r := 0.0035 + 0.0024 * sin(PI * u)
			t.oval(FIO, pos, Vector3.ONE * r, Vector3.ZERO, 8)
	for i in range(-4, 5):
		var u := 0.5 + i * 0.088
		var pos := _ponto(u, 0.516)
		var r := 0.052 - absf(i) * 0.0087
		t.oval(OURO_VELHO, pos - Vector3.BACK * 0.007, Vector3(r * 1.21, r * 1.21, r * 0.51), Vector3.ZERO, 24)
		var anel := []
		for j in 33:
			var a := TAU * j / 32.0
			anel.append(pos + Vector3(cos(a) * r * 1.089, sin(a) * r * 1.089, 0.008))
		t.fio(FIO, anel, 0.0035, 8, Vector3.BACK)
		inicio = t.indices.size()
		t.oval(PEROLA, pos + Vector3.BACK * r * 0.483, Vector3.ONE * r, Vector3.ZERO, 26)
		distante.append_array(t.indices.slice(inicio))
		for j in 4:
			var a := PI * (j + 0.5) * 0.5
			t.oval(FIO, pos + Vector3(cos(a), sin(a), 0.853) * r, Vector3.ONE * r * 0.088, Vector3.ZERO, 10)
	for u in [0.064, 0.936]:
		t.oval(PINGO, _ponto(u, 0.5), Vector3.ONE * 0.008, Vector3.ZERO, 10)


func seguir(mao: Mao, eixo: Basis):
	global_basis = mao.global_basis * eixo.scaled(Vector3.ONE * ESCALA)
	global_position = mao.to_global(mao.pinca) - global_basis * borda
