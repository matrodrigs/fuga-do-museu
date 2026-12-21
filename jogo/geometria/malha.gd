extends RefCounted

var pontos := PackedVector3Array()
var normais := PackedVector3Array()
var cores := PackedColorArray()
var indices := PackedInt32Array()
var eixo := Transform3D.IDENTITY


func anel(centro: Vector3, lado: Vector3, fundo: Vector3, n: int, cor: Color, gomos := 0) -> void:
	for i in n:
		var a := TAU * i / n
		var r := 1.0 + 0.052 * cos(float(gomos) * a) if gomos else 1.0
		pontos.append(eixo * (centro + (lado * sin(a) - fundo * cos(a)) * r))
		cores.append(cor)


func fechar(base: int, n: int, tampas := true) -> void:
	var fim := pontos.size() - n
	normais.resize(pontos.size())
	for j in range(base, fim + 1, n):
		var anterior := maxi(base, j - n)
		var proximo := mini(j + n, fim)
		for i in n:
			var u := j + i
			var v := j + (i + 1) % n
			var a := pontos[v] - pontos[j + (i + n - 1) % n]
			var b := pontos[proximo + i] - pontos[anterior + i]
			normais[u] = b.cross(a).normalized()
			if j > base:
				indices.append_array([u - n, v - n, u, u, v - n, v])
	if tampas:
		for i in range(1, n - 1):
			indices.append_array([base, base + i + 1, base + i, fim, fim + i, fim + i + 1])


func molde(cor: Color, perfil: Array, n := 16) -> void:
	var base := pontos.size()
	for v in perfil:
		var z: float = v[3] if v.size() > 3 else 0.0
		var x: float = v[4] if v.size() > 4 else 0.0
		var tom: Color = v[5] if v.size() > 5 else cor
		anel(Vector3(x, v[0], z), Vector3(v[1], 0, 0), Vector3(0, 0, v[2]), n, tom)
	fechar(base, n)


func oval(cor: Color, centro: Vector3, raios: Vector3, giro := Vector3.ZERO, n := 12) -> void:
	var base := pontos.size()
	var b := Basis.from_euler(giro).scaled_local(raios)
	var h := maxi(4, n / 2)
	for j in h + 1:
		var a := lerpf(-1.555, 1.555, float(j) / h)
		anel(centro + b.y * sin(a), b.x * cos(a), b.z * cos(a), n, cor)
	fechar(base, n)


func fio(cor: Color, linha: Array, raio: float, n := 7, eixo_maior := Vector3.RIGHT, espessura := 1.0) -> void:
	var base := pontos.size()
	for j in linha.size():
		var y: Vector3 = (linha[mini(linha.size() - 1, j + 1)] - linha[maxi(0, j - 1)]).normalized()
		var z := eixo_maior.cross(y)
		if z.length_squared() < 0.01:
			z = Vector3.UP.cross(y)
		z = z.normalized()
		eixo_maior = y.cross(z)
		anel(linha[j], eixo_maior * raio, z * raio * espessura, n, cor)
	fechar(base, n)


func placa(cor: Color, linha: Array) -> void:
	var base := pontos.size()
	var a: Vector3 = (linha[1] - linha[0]).cross(linha[2] - linha[0]).normalized()
	var frente := a.z > 0.0
	var normal := eixo.basis * (-a if frente else a)
	for v in linha:
		pontos.append(eixo * v)
		normais.append(normal)
		cores.append(cor)
	for i in range(1, linha.size() - 1):
		var k := base + i
		if frente:
			indices.append_array([base, k, k + 1])
		else:
			indices.append_array([base, k + 1, k])


func dados_de_superficie() -> Array:
	var dados := []
	dados.resize(Mesh.ARRAY_MAX)
	dados[Mesh.ARRAY_VERTEX] = pontos
	dados[Mesh.ARRAY_NORMAL] = normais
	dados[Mesh.ARRAY_COLOR] = cores
	dados[Mesh.ARRAY_INDEX] = indices
	return dados


func costurar(pai: Node3D, acabamento: Material) -> MeshInstance3D:
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dados_de_superficie())
	var modelo := MeshInstance3D.new()
	modelo.mesh = malha
	modelo.material_override = acabamento
	modelo.extra_cull_margin = 0.2
	pai.add_child(modelo)
	return modelo
