extends Node3D

const GESTOS: AnimationLibrary = preload("res://personagens/gestos.res")
const DISTAIS := [0.019, 0.021, 0.020, 0.017, 0.027]
const NOMES := ["Indicador", "Médio", "Anelar", "Mínimo", "Polegar"]

var lado: float
var lanterna: bool
var esqueleto := Skeleton3D.new()
var pontas: Array[Vector3] = []
var pinca: Vector3:
	get:
		return pontas[0].lerp(pontas[4], 0.5)
var _centros: PackedVector3Array
var _tomada: Animation
var _tempo := 0.0
var _mistura := 0.0


func preparar(s: float, mao: ArrayMesh, material: ShaderMaterial):
	lado = s
	lanterna = mao.has_meta(&"pega")
	_centros = mao.get_meta(&"juntas")
	add_child(esqueleto)
	esqueleto.add_bone("Palma")
	for j in _centros.size():
		var i := j + 1
		esqueleto.add_bone(NOMES[j / 3] + str(j % 3))
		esqueleto.set_bone_parent(i, 0 if j % 3 == 0 else i - 1)
		var base := Basis.IDENTITY
		if i == 13 and not lanterna:
			base = (
				Basis(Vector3.RIGHT, 0.67) * Basis(Vector3.BACK, -lado * 0.584) * Basis(Vector3.UP, -lado * 0.46)
			)
		esqueleto.set_bone_rest(i, Transform3D(base, _centros[j]))
	esqueleto.reset_bone_poses()
	var malha := MeshInstance3D.new()
	malha.mesh = mao
	malha.material_override = material
	esqueleto.add_child(malha)
	malha.skeleton = NodePath("..")
	malha.skin = esqueleto.create_skin_from_rest_transforms()
	malha.custom_aabb = AABB(Vector3(-0.21, -0.22, -0.16), Vector3(0.42, 0.29, 0.32))
	if lanterna:
		for ponta in mao.get_meta(&"pega"):
			pontas.append(ponta)
	else:
		pontas.resize(5)
		_gesto(0.16, 0.0, 0.45, 0.0)


func interpretar(nome: StringName, quadro: float, peso: float):
	if lanterna or peso <= 0.0:
		return
	_tomada = GESTOS.get_animation(nome)
	_tempo = clampf(quadro / 60.0, 0.0, _tomada.length)
	_mistura = minf(peso, 1.0)


func articular(fechar: float, segurar: float, abrir: float, leve: float, cintura := 0.0):
	if lanterna:
		return
	_mistura *= 1.0 - cintura
	_gesto(clampf(fechar, 0.0, 1.0), clampf(segurar, 0.0, 1.0), clampf(abrir, 0.0, 1.0), leve, cintura)
	_tomada = null


func _gesto(fechar: float, segurar: float, abrir: float, leve: float, cintura := 0.0):
	for i in 5:
		var angulos: Vector3
		var espalhar := 0.0
		var torcer := 0.0
		if i < 4:
			var u := clampf(fechar * (0.88 + i * 0.09) + 0.028 * i + 0.041 * leve, 0.0, 1.0)
			angulos = Vector3(0.12 + 0.95 * u, 0.035 + 1.47 * u, 0.061 + 0.74 * u)
			espalhar = (1.3 - i) * (0.027 + 0.123 * abrir) * (1.0 - 0.92 * u)
			if segurar > 0.0:
				var alvo := (
					Vector3(0.20, 0.79, 0.79)
					if i == 0
					else Vector3(1.373 - 0.026 * i, 1.365 + 0.09 * i, 0.854 + 0.058 * i)
				)
				angulos = angulos.lerp(alvo, segurar)
				espalhar = lerpf(espalhar, 0.201 if i == 0 else 0.056 - 0.051 * i, segurar)
		else:
			angulos = Vector3(0.532 + 0.155 * abrir, 0.024 - 0.34 * fechar, -0.443 - 0.351 * fechar)
			espalhar = 0.563 + 0.41 * abrir - 0.224 * fechar
			torcer = -lado * (0.474 + 0.25 * fechar)
			if segurar > 0.0:
				angulos = angulos.lerp(Vector3(0.736, -0.331, -0.58), segurar)
				espalhar = lerpf(espalhar, 0.32, segurar)
				torcer = lerpf(torcer, -lado * 0.218, segurar)
		if cintura > 0.0:
			var curva := (
				Vector3(0.338 - 0.084 * i, 0.39 - 0.064 * i, 0.16 - 0.032 * i)
				if i < 4
				else Vector3(0.245, -0.02, -0.357)
			)
			angulos = angulos.lerp(curva, cintura)
			espalhar = lerpf(espalhar, (0.98 - i) * 0.085 if i < 4 else 0.843, cintura)
			torcer = lerpf(torcer, 0.0 if i < 4 else 0.22, cintura)
		dobrar(i, angulos, espalhar, torcer, segurar)


func dobrar(i: int, angulos: Vector3, espalhar: float, torcer: float, segurar := 0.0) -> void:
	var junta := Transform3D.IDENTITY
	var peso := _mistura
	if i > 0 and i < 4 and segurar > 0.0:
		peso *= 1.0 - segurar * (1.0 - smoothstep(1.19, 1.49, _tempo))
	for j in 3:
		var trilha := i * 3 + j
		var rot := Basis(Vector3.BACK, -lado * angulos[j])
		if j == 0:
			rot = Basis(Vector3.RIGHT, espalhar) * rot
			if torcer != 0.0:
				rot *= Basis(Vector3.UP, torcer)
		var q := rot.get_rotation_quaternion()
		if _tomada != null:
			var curva := _tomada.rotation_track_interpolate(trilha, _tempo)
			if lado < 0.0:
				curva = Quaternion(curva.x, -curva.y, -curva.z, curva.w)
			if i == 4 and j == 0 and segurar > 0.0:
				curva = (
					Quaternion(Vector3.BACK, 0.036 * segurar * lado)
					* Quaternion(Vector3.RIGHT, 0.297 * segurar)
					* curva
				)
			q = q.slerp(curva, peso).normalized()
			rot = Basis(q)
		esqueleto.set_bone_pose_rotation(trilha + 1, q)
		junta *= Transform3D(rot, _centros[trilha])
	pontas[i] = junta * (Vector3.DOWN * DISTAIS[i])
