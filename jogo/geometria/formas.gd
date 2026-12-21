extends RefCounted

static var _cubo := BoxMesh.new()
static var _cilindros: Dictionary[int, CylinderMesh] = {}
static var _esferas: Dictionary[int, SphereMesh] = {}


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


static func modelo(
	pai: Node3D, malha: Mesh, acabamento: Material, local: Vector3, escala := Vector3.ONE
) -> MeshInstance3D:
	var objeto := MeshInstance3D.new()
	objeto.mesh = malha
	objeto.material_override = acabamento
	objeto.transform = Transform3D(Basis.from_scale(escala), local)
	pai.add_child(objeto)
	return objeto


static func caixa(pai: Node3D, centro: Vector3, tamanho: Vector3, acabamento: Material) -> MeshInstance3D:
	return modelo(pai, _cubo, acabamento, centro, tamanho)


static func disco(
	pai: Node3D, altura: float, raio: float, espessura: float, acabamento: Material, lados: int = 48
) -> MeshInstance3D:
	if lados not in _cilindros:
		var base := CylinderMesh.new()
		base.radial_segments = lados
		base.rings = 0
		base.height = 1.0
		_cilindros[lados] = base
	var tamanho := Vector3(raio * 2.0, espessura, raio * 2.0)
	return modelo(pai, _cilindros[lados], acabamento, Vector3.UP * altura, tamanho)


static func esfera(pai: Node3D, centro: Vector3, raio: float, acabamento: Material) -> MeshInstance3D:
	var lados := 12 if raio < 0.059 else 20
	if lados not in _esferas:
		var base := SphereMesh.new()
		base.radial_segments = lados
		base.rings = 5 if lados == 12 else 10
		_esferas[lados] = base
	return modelo(pai, _esferas[lados], acabamento, centro, Vector3.ONE * raio * 2.0)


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
		var chave := [m.mesh, m.material_override, m.cast_shadow]
		if not lotes.has(chave):
			lotes[chave] = []
		lotes[chave].append(m)
	for grupo in lotes.values():
		if grupo.size() < 2:
			continue
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		var amostra: MeshInstance3D = grupo[0]
		var acabamento := amostra.material_override
		var sombras := amostra.cast_shadow
		multi.mesh = amostra.mesh
		multi.instance_count = grupo.size()
		for i in grupo.size():
			var p: MeshInstance3D = grupo[i]
			multi.set_instance_transform(i, inversa * p.global_transform)
			p.free()
		var lote := MultiMeshInstance3D.new()
		lote.cast_shadow = sombras
		lote.material_override = acabamento
		lote.multimesh = multi
		raiz.add_child(lote)


static func cordao(
	pai: Node3D, pontos: Array[Vector3], bronze: Material, ouro: Material, veludo: Material, fechado := false
) -> void:
	for i in pontos.size():
		var poste := grupo(pai, "Baliza", pontos[i])
		disco(poste, 0.072, 0.12, 0.076, bronze, 16)
		disco(poste, 0.117, 0.091, 0.029, ouro, 16)
		disco(poste, 0.371, 0.031, 0.518, ouro, 12)
		disco(poste, 0.58, 0.058, 0.044, bronze, 12)
		esfera(poste, Vector3.UP * 0.655, 0.079, ouro)
		if i == 0 and not fechado:
			continue
		var inicio := pontos[i - 1] + Vector3.UP * 0.589
		var fim := pontos[i] + Vector3.UP * 0.589
		var anterior := inicio
		for j in range(1, 13):
			var u := j / 12.0
			var ponto := inicio.lerp(fim, u) + Vector3.DOWN * (0.812 * u * (1.0 - u))
			haste(pai, anterior, ponto, 0.044, veludo)
			anterior = ponto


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
