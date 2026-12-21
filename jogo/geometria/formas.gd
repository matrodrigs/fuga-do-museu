extends RefCounted


static func material(
	cor: String, metal: float = 0.0, rugosidade: float = 0.6, brilho: float = 0.0
) -> StandardMaterial3D:
	var superficie := StandardMaterial3D.new()
	superficie.albedo_color = Color(cor)
	superficie.metallic = metal
	superficie.roughness = rugosidade
	if brilho > 0:
		superficie.emission_enabled = true
		superficie.emission = superficie.albedo_color
		superficie.emission_energy_multiplier = brilho
	return superficie


static func grupo(pai: Node, titulo: String, local: Vector3) -> Node3D:
	var objeto := Node3D.new()
	objeto.name = titulo
	objeto.position = local
	pai.add_child(objeto)
	return objeto


static func modelo(pai: Node3D, malha: Mesh, acabamento: Material, local: Vector3) -> MeshInstance3D:
	var objeto := MeshInstance3D.new()
	objeto.mesh = malha
	objeto.material_override = acabamento
	objeto.position = local
	pai.add_child(objeto)
	return objeto


static func caixa(pai: Node3D, centro: Vector3, tamanho: Vector3, acabamento: Material) -> MeshInstance3D:
	var malha := BoxMesh.new()
	malha.size = tamanho
	return modelo(pai, malha, acabamento, centro)


static func disco(
	pai: Node3D, altura: float, raio: float, espessura: float, acabamento: Material, lados: int = 48
) -> MeshInstance3D:
	var malha := CylinderMesh.new()
	malha.radial_segments = lados
	malha.rings = 0
	malha.top_radius = raio
	malha.bottom_radius = raio
	malha.height = espessura
	return modelo(pai, malha, acabamento, Vector3.UP * altura)


static func esfera(pai: Node3D, centro: Vector3, raio: float, acabamento: Material) -> MeshInstance3D:
	var malha := SphereMesh.new()
	malha.radius = raio
	malha.height = 2.0 * raio
	var pequena := raio < 0.059
	malha.radial_segments = 12 if pequena else 20
	malha.rings = 5 if pequena else 10
	return modelo(pai, malha, acabamento, centro)


static func haste(pai: Node3D, a: Vector3, b: Vector3, largura: float, acabamento: Material) -> void:
	var tamanho := Vector3(largura, a.distance_to(b), largura)
	var barra := caixa(pai, (a + b) / 2.0, tamanho, acabamento)
	barra.quaternion = Quaternion(Vector3.UP, (b - a).normalized())


static func sombra(pai: Node3D, centro: Vector3, tamanho: Vector2, intensidade: float) -> void:
	var plano := PlaneMesh.new()
	plano.size = tamanho
	var contato := ShaderMaterial.new()
	contato.shader = preload("res://materiais/sombra.gdshader")
	contato.set_shader_parameter("intensidade", intensidade)
	var objeto := modelo(pai, plano, contato, centro)
	objeto.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func halo(
	pai: Node3D, centro: Vector3, tamanho: Vector2, cor: Color, dureza: float = 2.5
) -> MeshInstance3D:
	var malha := QuadMesh.new()
	malha.size = tamanho
	var luz := ShaderMaterial.new()
	luz.shader = preload("res://materiais/halo.gdshader")
	luz.set_shader_parameter("cor", cor)
	luz.set_shader_parameter("dureza", dureza)
	luz.render_priority = 5
	var plano := modelo(pai, malha, luz, centro)
	plano.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return plano


static func agrupar(raiz: Node3D, moveis: Array = []) -> void:
	var inversa := raiz.global_transform.affine_inverse()
	var lotes := {}
	for no in raiz.find_children("*", "MeshInstance3D", true, false):
		var m := no as MeshInstance3D
		if not (m.mesh is BoxMesh or m.mesh is CylinderMesh or m.mesh is SphereMesh):
			continue
		if not m.material_override is StandardMaterial3D:
			continue
		if not moveis.is_empty() and moveis.any(func(pai): return pai == m or pai.is_ancestor_of(m)):
			continue
		if m.mesh is CylinderMesh and m.mesh.top_radius != m.mesh.bottom_radius:
			continue
		var tipo := m.mesh.get_class()
		var lados: int = 0 if m.mesh is BoxMesh else m.mesh.radial_segments
		var chave := [tipo, m.material_override, lados, m.cast_shadow]
		if not lotes.has(chave):
			lotes[chave] = []
		lotes[chave].append(m)
	for grupo in lotes.values():
		if grupo.size() < 4:
			continue
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		var amostra: MeshInstance3D = grupo[0]
		var acabamento := amostra.material_override
		var sombras := amostra.cast_shadow
		if amostra.mesh is BoxMesh:
			multi.mesh = BoxMesh.new()
		elif amostra.mesh is SphereMesh:
			var esfera_base := SphereMesh.new()
			esfera_base.radial_segments = amostra.mesh.radial_segments
			esfera_base.rings = amostra.mesh.rings
			multi.mesh = esfera_base
		else:
			var base := CylinderMesh.new()
			base.radial_segments = amostra.mesh.radial_segments
			base.rings = 0
			base.height = 1.0
			multi.mesh = base
		multi.instance_count = grupo.size()
		for i in grupo.size():
			var p: MeshInstance3D = grupo[i]
			var t: Transform3D = inversa * p.global_transform
			var s := Vector3.ONE
			if p.mesh is BoxMesh:
				s = p.mesh.size
			elif p.mesh is SphereMesh:
				s = Vector3.ONE * p.mesh.radius * 2.0
			else:
				s = Vector3(p.mesh.top_radius * 2.0, p.mesh.height, p.mesh.top_radius * 2.0)
			multi.set_instance_transform(i, t.scaled_local(s))
			p.free()
		var lote := MultiMeshInstance3D.new()
		lote.cast_shadow = sombras
		lote.material_override = acabamento
		lote.multimesh = multi
		raiz.add_child(lote)


static func pedestal(
	pai: Node3D, largura: float, altura: float, mat: Material, fundo: Material, latao: Material
) -> void:
	for item in [
		[0.5, 0.91, 0.96, mat],
		[0.07, 1.0, 0.1, fundo],
		[0.135, 1.0, 0.035, latao],
		[0.92, 0.98, 0.04, latao],
		[0.97, 1.02, 0.08, mat]
	]:
		caixa(
			pai,
			Vector3.UP * altura * item[0],
			Vector3(largura * item[1], altura * item[2], largura * item[1]),
			item[3]
		)


static func luz(pai: Node3D, p: Vector3, c: Color, e: float, r: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = c
	l.light_energy = e
	l.omni_range = r
	pai.add_child(l)
	return l


static func policromia(metal := 0.0, fosco := 0.55) -> StandardMaterial3D:
	var superficie := material("ffffff", metal, fosco)
	superficie.vertex_color_use_as_albedo = true
	superficie.vertex_color_is_srgb = true
	return superficie
