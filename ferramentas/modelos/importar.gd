extends SceneTree

const Movimento = preload("res://personagens/locomocao.gd")
const Sapato = preload("res://personagens/sapatos.gd")


func ciclo(d: Dictionary) -> PackedVector3Array:
	var dados := Marshalls.base64_to_raw(d.ciclo).to_vector3_array()
	for n in range(0, dados.size(), Movimento.CANAIS):
		for i in 2:
			var j := n + Movimento.PE + i * Movimento.LADO
			var giro := dados[j + 1]
			var pe := dados[j] - Basis(Vector3.UP, giro.y).z * Movimento.rodar(giro.x)
			pe.y -= Sapato.sola(giro.x, giro.z)
			pe.y = 0.0 if pe.y < 0.000002 else pe.y
			pe.z /= d.passada
			dados[j] = pe
	return dados


func nivel_distante(dados: Array) -> Dictionary:
	var base := ImporterMesh.new()
	base.add_surface(Mesh.PRIMITIVE_TRIANGLES, dados)
	var ossos := []
	if dados[Mesh.ARRAY_BONES] != null:
		ossos.resize(Array(dados[Mesh.ARRAY_BONES]).max() + 1)
		ossos.fill(Transform3D.IDENTITY)
	base.generate_lods(24.0, 75.0, ossos)
	if base.get_surface_arrays(0)[Mesh.ARRAY_VERTEX].size() != dados[Mesh.ARRAY_VERTEX].size():
		return {}
	for j in range(base.get_surface_lod_count(0) - 1, -1, -1):
		var indices := base.get_surface_lod_indices(0, j)
		if base.get_surface_lod_size(0, j) <= 0.0038 and indices.size() >= 3000:
			return {0.004: indices}
	return {}


func peca(d: Dictionary) -> ArrayMesh:
	var malha := ArrayMesh.new()
	var dados := []
	dados.resize(Mesh.ARRAY_MAX)
	dados[Mesh.ARRAY_VERTEX] = Marshalls.base64_to_raw(d.pontos).to_vector3_array()
	dados[Mesh.ARRAY_NORMAL] = Marshalls.base64_to_raw(d.normais).to_vector3_array()
	dados[Mesh.ARRAY_COLOR] = Marshalls.base64_to_raw(d.cores).to_color_array()
	dados[Mesh.ARRAY_TEX_UV] = Marshalls.base64_to_raw(d.tecido).to_vector2_array()
	dados[Mesh.ARRAY_INDEX] = Marshalls.base64_to_raw(d.indices).to_int32_array()
	if d.has("fios"):
		dados[Mesh.ARRAY_TANGENT] = Marshalls.base64_to_raw(d.fios).to_float32_array()
	if d.has("ossos"):
		dados[Mesh.ARRAY_BONES] = Marshalls.base64_to_raw(d.ossos).to_int32_array()
		dados[Mesh.ARRAY_WEIGHTS] = Marshalls.base64_to_raw(d.pesos).to_float32_array()
	for campo in ["juntas", "pega"]:
		if d.has(campo):
			malha.set_meta(campo, Marshalls.base64_to_raw(d[campo]).to_vector3_array())
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dados, [], nivel_distante(dados))
	return malha


func _initialize():
	var caminho := OS.get_cmdline_user_args()[0]
	var modelos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	for nome in modelos:
		var recurso := Resource.new()
		var acoes := 0
		for chave in modelos[nome]:
			var dados: Dictionary = modelos[nome][chave]
			if dados.has("ciclo"):
				var curvas := ciclo(dados)
				if curvas.size() != Movimento.AMOSTRAS * Movimento.CANAIS:
					push_error("Número de quadros incorreto em " + chave)
					quit(1)
					return
				recurso.set_meta(chave, curvas)
				acoes += 1
				continue
			var malha := peca(dados)
			if malha.get_surface_count() != 1:
				push_error("Não foi possível importar " + chave)
				quit(1)
				return
			malha.resource_name = chave
			recurso.set_meta(chave, malha)
		var destino := "res://personagens/%s.res" % nome
		var erro := ResourceSaver.save(recurso, destino, ResourceSaver.FLAG_COMPRESS)
		if erro != OK:
			push_error("%s · %s" % [destino, error_string(erro)])
			quit(1)
			return
		print("%s · %d peças e %d ações" % [nome.capitalize(), modelos[nome].size() - acoes, acoes])
	quit()
