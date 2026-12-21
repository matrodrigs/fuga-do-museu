extends "res://cenarios/ala.gd"

const Floreira = preload("res://cenarios/floreira.gd")

var eclipse: bool
var minuto: Node3D
var hora: Node3D
var planetas: Array[Node3D] = []
var globo: MeshInstance3D
var ceu := ShaderMaterial.new()


func _decorar() -> void:
	eclipse = nivel != Mapa.ASTROS
	esmalte = Forma.material("342138" if eclipse else "1a3457", 0.32, 0.37)
	var piso := _piso(preload("res://materiais/abobada.gdshader"))
	piso.set_shader_parameter("eclipse", eclipse)
	piso.set_shader_parameter("raio", Ponte.RAIO)
	_cupula()
	_frontao()
	if eclipse:
		_estufa()
	else:
		_biblioteca()
		_luneta()
		for s: float in [-1.0, 1.0]:
			for z in [-3.682, 3.695]:
				_espigao(s, z)


func _cupula() -> void:
	var vidro := QuadMesh.new()
	vidro.size = Vector2(17.37, 4.83)
	ceu.shader = preload("res://materiais/ceu.gdshader")
	ceu.set_shader_parameter("eclipse", eclipse)
	ceu.set_shader_parameter("parcial", nivel == Mapa.CONTRATEMPO)
	var vista := Forma.modelo(self, vidro, ceu, Vector3(0, 2.162, -5.077))
	vista.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var aros := Malha.new()
	var coluna_luz := 5.849 if eclipse else 5.685
	for s: float in [-1.0, 1.0]:
		for x in [1.379 if eclipse else 1.093, coluna_luz, 8.462]:
			var eixo := Forma.grupo(self, "Longarina", Vector3(x * s, 0.0, -4.713))
			var r := 0.15 if x < 3.0 else 0.224
			Forma.disco(eixo, 1.815, r, 3.631, esmalte, 12)
			for h in [0.09, 0.31, 1.651, 1.776, 2.924]:
				Forma.disco(eixo, h, r * 1.279, 0.047, latao, 12)
			for i in range(-2, 3):
				var ang := i * PI / 6.0
				var p := Vector3(sin(ang) * r, 1.377, cos(ang) * r)
				Forma.caixa(eixo, p, Vector3(0.019, 2.753, 0.019), latao).rotation.y = ang
			if x == coluna_luz:
				if s > 0 or not eclipse:
					Forma.caixa(eixo, Vector3(0, 1.016, 0.301), Vector3(0.185, 0.062, 0.273), latao)
					_arandela(Vector3(x * s, 1.061, -4.4), 1.017)
				var p := Vector3(x * s, 1.407, -4.08)
				Forma.luz(self, p, Color("ff9a5f") if eclipse else Color("8fc8ff"), 1.683, 4.09)
		for j in 3:
			var curva: Array = []
			for i in 31:
				var a := i * PI / 60.0
				var pos := Vector3(cos(a) * s * (8.388 - j * 0.177), sin(a) * (3.701 - j * 0.135), -4.895)
				curva.append(pos)
				if j == 0 and i % 2 == 0:
					var p := pos - Vector3(0.414 * cos(a) * s, 0.327 * sin(a), 0)
					aros.fio(Color("d0a557"), [p, pos], 0.024, 5, Vector3.BACK)
			var cor := Color("193451" if not eclipse else "622837") if j == 1 else Color("e8af57")
			aros.fio(cor, curva, 0.109 if j == 1 else 0.029, 7, Vector3.BACK)
		for i in 5:
			var p := Vector3(s * (0.862 + i * 1.428), 0.306, -4.755)
			Forma.caixa(self, p, Vector3(0.051, 0.6, 0.047), latao)
			Forma.esfera(self, p + Vector3.UP * 0.313, 0.067, ouro)
	aros.costurar(self, relevo)
	for y in [0.121, 0.538]:
		Forma.caixa(self, Vector3(0, y, -4.772), Vector3(17.38, 0.057, 0.109), ouro)
	Forma.caixa(self, Vector3(0, 0.092, -4.819), Vector3(17.378, 0.18, 0.237), esmalte)
	for i in 60:
		var no := Vector3(i * 0.285 - 8.415, 0.315, -4.799)
		Forma.caixa(self, no, Vector3(0.024, 0.383, 0.032), latao)


func _luneta() -> void:
	var pe := Forma.grupo(self, "Luneta", Vector3(-6.666, 0, 2.756))
	pe.rotation.y = -0.344
	Forma.sombra(pe, Vector3.UP * 0.007, Vector2(2.214, 1.779), 0.825)
	var madeira := Forma.material("793d2e", 0.19, 0.512)
	for i in 3:
		var a := i * TAU / 3.0
		var v := Vector3(sin(a), 0.0, cos(a))
		var p := v * 0.659
		var q := Vector3.UP * 1.164 + v * 0.086
		Forma.haste(pe, p, q, 0.092, madeira)
		Forma.haste(pe, p.lerp(q, 0.48), Vector3.UP * 0.42, 0.027, ouro)
		Forma.haste(pe, p, p.lerp(q, 0.131), 0.115, latao)
		Forma.haste(pe, p.lerp(q, 0.773), q, 0.118, latao)
		Forma.esfera(pe, p + Vector3.UP * 0.033, 0.098, sombra)
	Forma.disco(pe, 1.093, 0.183, 0.162, esmalte, 24)
	Forma.disco(pe, 1.216, 0.159, 0.074, ouro, 24)
	Forma.disco(pe, 1.362, 0.107, 0.321, latao, 24)
	var tubo := Forma.grupo(pe, "Refrator", Vector3(0, 1.465, 0))
	tubo.rotation.z = 1.025
	var lente := Forma.material("175572", 0.43, 0.188, 0.39)
	for f in [
		[-0.976, 0.118, 0.103, sombra],
		[-0.907, 0.081, 0.171, ouro],
		[-0.709, 0.127, 0.246, esmalte],
		[-0.769, 0.139, 0.047, ouro],
		[-0.557, 0.183, 0.082, ouro],
		[-0.18, 0.163, 0.716, latao],
		[0.413, 0.204, 0.713, esmalte],
		[0.128, 0.216, 0.092, ouro],
		[0.724, 0.221, 0.036, ouro],
		[0.864, 0.259, 0.189, latao],
		[0.962, 0.268, 0.061, ouro],
		[1.003, 0.241, 0.054, sombra],
		[1.036, 0.215, 0.016, lente]
	]:
		Forma.disco(tubo, f[0], f[1], f[2], f[3], 24)
	for i in 8:
		Forma.disco(tubo, -0.468 + 0.034 * i, 0.168, 0.012, ouro, 24)
	for s: float in [-1.0, 1.0]:
		Forma.esfera(pe, Vector3(0, 1.471, s * 0.184), 0.147, ouro).scale.z *= 0.541
		Forma.esfera(pe, Vector3(0, 1.471, s * 0.251), 0.082, sombra).scale.z *= 0.49
	Forma.luz(self, pe.position + Vector3(-0.231, 2.163, 1.114), Color("ffd18b"), 1.047, 3.04)


func montar(mapa: Mapa) -> void:
	super.montar(mapa)
	if eclipse:
		_relogio()
	else:
		_planetario()


func atualizar(t: float, delta: float) -> void:
	super.atualizar(t, delta)
	ceu.set_shader_parameter("instante", t)
	if eclipse:
		minuto.rotation.y = -t * TAU / 60.0
		hora.rotation.y = PI * 0.34 - t * TAU / 720.0
	else:
		for i in planetas.size():
			planetas[i].rotation.y += delta * 0.236 / (i + 1)
		globo.rotation.y = t * 0.083


func _aro(pai: Node3D, raio: float, fio: float, material: Material) -> MeshInstance3D:
	var arco := TorusMesh.new()
	arco.rings = 64
	arco.ring_segments = 6
	arco.inner_radius = raio - fio
	arco.outer_radius = raio + fio
	return Forma.modelo(pai, arco, material, Vector3.ZERO)


func _planeta(pai: Node3D, p: Vector3, raio: float, cor: String, relevo_cor: String, tipo := "") -> MeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://materiais/astro.gdshader")
	mat.set_shader_parameter("fundo", Color(cor))
	mat.set_shader_parameter("relevo", Color(relevo_cor))
	mat.set_shader_parameter("atlas", tipo == "atlas")
	mat.set_shader_parameter("sol", tipo == "sol")
	var esfera := SphereMesh.new()
	esfera.height = raio * 2
	esfera.radius = raio
	esfera.rings = 18
	esfera.radial_segments = 36
	return Forma.modelo(pai, esfera, mat, p)


func _pedestal(p: Vector3, tamanho: float) -> Node3D:
	var pe := Forma.grupo(self, "Plinto", p)
	pe.scale = Vector3.ONE * tamanho
	for f in [
		[0.051, 0.813, 0.087, sombra],
		[0.106, 0.784, 0.047, latao],
		[0.169, 0.732, 0.086, esmalte],
		[0.231, 0.691, 0.026, ouro],
		[0.363, 0.616, 0.236, esmalte],
		[0.496, 0.646, 0.036, latao],
		[0.555, 0.694, 0.062, sombra],
		[0.612, 0.723, 0.046, ouro],
		[0.634, 0.659, 0.022, esmalte]
	]:
		Forma.disco(pe, f[0], f[1], f[2], f[3], 32)
	for i in 24:
		var a := i * TAU / 24.0
		var v := Vector3(sin(a) * 0.615, 0.362, cos(a) * 0.615)
		Forma.caixa(pe, v, Vector3(0.021, 0.23, 0.041), latao).rotation.y = a
	Forma.sombra(pe, Vector3.UP * 0.006, Vector2.ONE * 2.42, 0.91)
	Forma.agrupar(pe)
	return pe


func _planetario() -> void:
	var p := _pedestal(Vector3(-2.941, 0, -3.437), 0.986)
	Forma.disco(p, 1.259, 0.069, 1.284, latao, 18)
	for y in [0.733, 0.858, 1.193, 1.362, 1.51]:
		Forma.disco(p, y, 0.118, 0.047, ouro, 18)
	var centro := Forma.grupo(p, "Planetário", Vector3.UP * 1.904)
	_planeta(centro, Vector3.ZERO, 0.238, "ae380c", "ffb952", "sol")
	Forma.halo(centro, Vector3(0, 0.127, 0.311), Vector2.ONE * 2.125, Color(1, 0.48, 0.081, 0.681))
	Forma.luz(self, p.position + Vector3.UP * 1.966, Color("ffd67b"), 0.771, 3.695)
	var superficies := [[0.094, "ce4b28", "e79041"], [0.119, "247394", "9aeed2"], [0.148, "ba6140", "f9d6a1"]]
	for i in 3:
		var orbita := Forma.grupo(centro, "Órbita", Vector3.ZERO)
		orbita.position.y = [0.209, -0.117, -0.103][i]
		var r: float = [0.392, 0.686, 1.053][i]
		var braco := Forma.grupo(orbita, "Braço", Vector3.ZERO)
		braco.rotation.y = [2.267, 2.891, -1.636][i]
		planetas.append(braco)
		var v := Vector3(r, 0, 0)
		var base := Vector3.DOWN * (0.322 + i * 0.163 + orbita.position.y)
		_aro(orbita, r, 0.011, latao).position = base
		Forma.haste(braco, base, base + v, 0.028, latao)
		Forma.haste(braco, base + v, v, 0.029, ouro)
		Forma.esfera(braco, base + v, 0.041, latao)
		var s: Array = superficies[i]
		var mundo := _planeta(braco, v, s[0], s[1], s[2])
		mundo.rotation.z = 0.365
		if i == 2:
			_aro(mundo, 0.193, 0.014, ouro)
	for f in [[1.312, 0.021, latao, 1.107, 0.413], [1.399, 0.015, ouro, 0.975, -0.757]]:
		var anel := _aro(centro, f[0], f[1], f[2])
		anel.rotation = Vector3(f[3], f[4], 0.0)
		var q := centro.position + anel.basis.z * float(f[0])
		Forma.haste(p, Vector3(q.x, 0, q.z).normalized() * 0.577 + Vector3.UP * 0.636, q, 0.054, latao)
		Forma.esfera(p, q, 0.049, ouro)
	var suporte := _pedestal(Vector3(6.479, 0.0, -3.351), 1.052)
	Forma.disco(suporte, 0.72, 0.095, 0.193, latao, 12)
	var atlas := Forma.grupo(suporte, "Globo", Vector3.UP * 1.447)
	atlas.rotation.z = -0.384
	Forma.haste(atlas, Vector3.DOWN * 0.806, Vector3.UP * 0.806, 0.063, ouro)
	_aro(atlas, 0.721, 0.028, ouro).rotation.x = PI * 0.5
	_aro(atlas, 0.821, 0.034, latao).rotation.z = 0.384
	for lado: float in [-1.0, 1.0]:
		Forma.haste(suporte, Vector3(lado * 0.581, 0.637, 0), Vector3(lado * 0.821, 1.448, 0), 0.048, latao)
		Forma.esfera(suporte, Vector3(lado * 0.821, 1.448, 0), 0.063, ouro)
	globo = _planeta(atlas, Vector3.ZERO, 0.615, "195583", "c1a064", "atlas")
	for i in 36:
		var a := TAU * i / 36.0
		var q := Vector3(cos(a), sin(a), 0) * 0.727
		var marca := Forma.caixa(atlas, q, Vector3(0.08, 0.018, 0.087), ouro)
		marca.rotation.z = a
	Forma.agrupar(atlas)


func _relogio() -> void:
	var pe := _pedestal(Vector3(6.913, 0, -3.364), 1.106)
	Forma.disco(pe, 0.685, 0.336, 0.098, latao)
	Forma.disco(pe, 0.842, 0.208, 0.234, esmalte)
	Forma.disco(pe, 0.937, 0.237, 0.046, ouro)
	var caixa := Forma.grupo(pe, "Relógio astronômico", Vector3.UP * 1.433)
	caixa.rotation = Vector3(0.947, -0.523, 0.0)
	for f in [
		[0.0, 0.739, 0.218, sombra],
		[0.113, 0.767, 0.046, ouro],
		[0.151, 0.696, 0.047, esmalte],
		[0.179, 0.591, 0.021, latao],
		[0.198, 0.546, 0.02, sombra],
		[0.223, 0.352, 0.024, latao],
		[0.242, 0.336, 0.014, esmalte]
	]:
		Forma.disco(caixa, f[0], f[1], f[2], f[3])
	_aro(caixa, 0.843, 0.016, ouro)
	for i in 60:
		var a := TAU * i / 60.0
		var eixo := Vector3(sin(a), 0.0, cos(a))
		var marca := Forma.caixa(caixa, eixo * 0.632 + Vector3.UP * 0.186, Vector3(0.021, 0.019, 0.072), ouro)
		marca.rotation.y = a
		if i % 5 == 0:
			var d := Forma.caixa(caixa, eixo * 0.456 + Vector3.UP * 0.218, Vector3(0.076, 0.023, 0.076), ouro)
			d.rotation.y = a + PI * 0.25
			Forma.esfera(caixa, eixo * 0.84, 0.054, ouro)
			if i % 15 == 0:
				Forma.haste(caixa, eixo * 0.734, eixo * 0.842, 0.041, latao)
	for i in 24:
		var a := i * TAU / 24
		var dir := Vector3(sin(a), 0, cos(a))
		var haste := Forma.caixa(caixa, dir * 0.212 + Vector3.UP * 0.254, Vector3(0.009, 0.006, 0.151), latao)
		haste.rotation.y = a
		if i % 3 == 0:
			Forma.esfera(caixa, dir * 0.306 + Vector3.UP * 0.256, 0.014, ouro)
	Forma.disco(caixa, 0.316, 0.087, 0.117, ouro, 20)
	Forma.disco(caixa, 0.383, 0.056, 0.012, sombra, 16)
	Forma.agrupar(caixa)
	minuto = Forma.grupo(caixa, "Minutos", Vector3.UP * 0.325)
	Forma.caixa(minuto, Vector3.FORWARD * 0.193, Vector3(0.024, 0.019, 0.698), ouro)
	hora = Forma.grupo(caixa, "Horas", Vector3.UP * 0.287)
	Forma.caixa(hora, Vector3.FORWARD * 0.123, Vector3(0.045, 0.021, 0.472), ouro)
	Forma.caixa(hora, Vector3.FORWARD * 0.354, Vector3(0.071, 0.028, 0.071), ouro).rotation.y = PI * 0.25


func _biblioteca() -> void:
	var cores := [
		Forma.material("a24639"),
		Forma.material("25545f"),
		Forma.material("9c5725"),
		Forma.material("592536"),
		Forma.material("173751"),
		Forma.material("412619")
	]
	var madeira := Forma.material("522b27", 0.176, 0.475)
	var papel := Forma.material("e3c287", 0.032, 0.661)
	var mesa := Forma.grupo(self, "Mapoteca", Vector3(-6.758, 0, -3.566))
	mesa.rotation.y = -0.078
	Forma.sombra(mesa, Vector3.UP * 0.009, Vector2(3.816, 1.934), 0.853)
	for f in [
		[0.062, 2.464, 0.088, 0.881, madeira],
		[0.125, 2.482, 0.037, 0.901, latao],
		[0.341, 2.347, 0.429, 0.773, sombra],
		[0.597, 2.467, 0.068, 0.854, madeira],
		[0.631, 2.499, 0.029, 0.862, ouro],
		[1.184, 2.469, 0.089, 0.887, madeira],
		[1.244, 2.49, 0.032, 0.92, latao]
	]:
		Forma.caixa(mesa, Vector3.UP * f[0], Vector3(f[1], f[2], f[3]), f[4])
	for j in range(-1, 2):
		Forma.caixa(mesa, Vector3(1.157 * j, 0.868, 0), Vector3(0.074, 0.55, 0.788), madeira)
		for i in 2:
			var gaveta := Vector3(0.768 * j, 0.244 + 0.212 * i, 0.4)
			Forma.caixa(mesa, gaveta, Vector3(0.739, 0.175, 0.054), madeira)
			Forma.caixa(mesa, gaveta + Vector3.BACK * 0.037, Vector3(0.257, 0.091, 0.041), latao)
			Forma.esfera(mesa, gaveta + Vector3.BACK * 0.074, 0.043, ouro)
	for s: float in [-1.0, 1.0]:
		for j in 9:
			var h := 0.406 + 0.052 * sin(j * 3.741 + s)
			var pos := Vector3(s * (0.136 + 0.107 * j), 0.646 + h * 0.5, 0.052 + 0.023 * sin(j))
			var livro := Forma.grupo(mesa, "Volume", pos)
			if j == 8:
				livro.rotation.z = -s * 0.232
				livro.position.x += s * h * 0.118
				livro.position.y += 0.006
			Forma.caixa(livro, Vector3.ZERO, Vector3(0.101, h, 0.538), cores[posmod(j * 5 + int(s), 6)])
			for k in [-0.28, 0.17, 0.33]:
				Forma.caixa(livro, Vector3(0, h * k, 0.271), Vector3(0.098, 0.014, 0.01), latao)
	_arandela(mesa.to_global(Vector3(-0.728, 1.254, 0)), 1.056)
	var suporte := Forma.grupo(mesa, "Atlas", Vector3(0.279, 1.26, 0.017))
	suporte.rotation.y = 0.16
	for i in 3:
		var livro := Forma.grupo(suporte, "Cartas", Vector3.UP * (i * 0.141 + 0.071))
		livro.rotation.y = i * 0.203
		Forma.caixa(livro, Vector3.ZERO, Vector3(0.506, 0.116, 0.687), papel)
		Forma.caixa(livro, Vector3(-0.266, 0, 0), Vector3(0.039, 0.122, 0.716), cores[i])
		for s: float in [-1.0, 1.0]:
			Forma.caixa(livro, Vector3.UP * s * 0.059, Vector3(0.568, 0.023, 0.733), cores[i])
	for s: float in [-1.0, 1.0]:
		var b := Forma.grupo(self, "Balcão", Vector3(s * 5.123, 0, 4.413))
		Forma.caixa(b, Vector3.UP * 0.237, Vector3(5.803, 0.465, 0.893), esmalte)
		Forma.caixa(b, Vector3.UP * 0.482, Vector3(5.88, 0.053, 0.906), latao)
		Forma.caixa(b, Vector3.UP * 0.522, Vector3(5.86, 0.05, 0.892), madeira)
		for i in 8:
			var x := (0.544 * i - 1.949) * s
			Forma.caixa(b, Vector3(x, 0.252, 0.456), Vector3(0.487, 0.289, 0.044), sombra)
			Forma.caixa(b, Vector3(x, 0.252, 0.489), Vector3(0.134, 0.045, 0.061), ouro)
		for x in [2.688, 7.675]:
			_arandela(Vector3(s * x, 0.548, 4.272), 1.193)
		Forma.luz(self, Vector3(s * 3.644, 1.892, 4.089), Color("93c9ff"), 1.113, 3.748)
		for i in 3:
			var folha := Forma.grupo(b, "Carta celeste", Vector3((i * 1.024 - 1.115) * s, 0.554, 0.0))
			folha.rotation.y = 0.124 * sin(i + s)
			Forma.caixa(folha, Vector3.ZERO, Vector3(0.847, 0.014, 0.619), papel)
			Forma.caixa(folha, Vector3.UP * 0.011, Vector3(0.794, 0.006, 0.556), esmalte)
			_carta(folha, i, s > 0)
			var rolo := Forma.grupo(b, "Pergaminho", Vector3(s * 1.797, 0.64, 0.227 - 0.227 * i))
			rolo.rotation.z = PI * 0.5
			rolo.rotation.y = 0.048 * sin(i)
			Forma.disco(rolo, 0.0, 0.086, 0.641 + 0.073 * sin(i), papel, 12)
			Forma.disco(rolo, 0.0, 0.093, 0.096, cores[0], 12)


func _carta(folha: Node3D, i: int, orbita: bool) -> void:
	if orbita:
		_aro(folha, 0.206, 0.006, latao).position.y = 0.019
		_aro(folha, 0.113, 0.006, latao).position.y = 0.019
		Forma.esfera(folha, Vector3.UP * 0.02, 0.032, ouro)
		for r: float in [0.113, 0.206]:
			var a := 26.0 * r + i * 2.44
			Forma.esfera(folha, Vector3(r * sin(a), 0.021, r * cos(a)), 0.019, opala)
		return
	var mapas := [
		[[-4, 1], [-3, -2], [0, -1], [2, -3], [4, 0]],
		[[-5, -1], [-2, -2], [-1, -1], [0, 1], [3, 2], [4, 0], [1, -1]],
		[[-3, 2], [-2, -1], [0, 0], [3, -2], [2, 1]]
	]
	var anterior := Vector3.ZERO
	for ponto in mapas[i]:
		var p := Vector3(0.068 * ponto[0], 0.021, 0.065 * ponto[1])
		if anterior != Vector3.ZERO:
			Forma.haste(folha, anterior, p, 0.012, latao)
		Forma.esfera(folha, p, 0.017, opala)
		anterior = p


func _frontao() -> void:
	var arco := Malha.new()
	var tom := Color("f0b650") if eclipse else Color("d4a755")
	var cobre := Color("8a452f") if eclipse else Color("375176")
	var pe := Forma.grupo(self, "Meridiano", Vector3(0, 0, 4.601))
	if eclipse:
		pe.scale.y = 0.41
	for s: float in [-1.0, 1.0]:
		for i in 4:
			var raio := 1.46 + 0.212 * i
			var curva := []
			for j in 15:
				var u := j / 14.0
				var p := Vector3(s * raio * u, 0.682 - u * 0.528 + 0.118 * i, -0.038 * i)
				p.y -= sin(u * PI) * 0.156
				curva.append(p)
			arco.fio(tom if i % 2 else cobre, curva, 0.035 if i % 2 else 0.065, 6, Vector3.BACK)
		for i in 7:
			var p := Vector3(s * (0.595 + 0.144 * i), 0.364 - 0.021 * i, -0.054)
			arco.fio(tom, [p - Vector3.UP * 0.315, p + Vector3.UP * (0.472 - 0.034 * i)], 0.015, 6)
	Forma.caixa(pe, Vector3.UP * 0.087, Vector3(4.22, 0.162, 0.437), esmalte)
	Forma.caixa(pe, Vector3.UP * 0.181, Vector3(4.25, 0.031, 0.442), latao)
	arco.costurar(pe, relevo)
	var medalha := Forma.grupo(self, "Medalhão", Vector3(0, 0.508 if eclipse else 0.817, 4.632))
	medalha.scale *= 0.423 if eclipse else 0.842
	medalha.rotation.x = 0.822
	Forma.disco(medalha, 0.012, 0.581, 0.045, ouro)
	Forma.disco(medalha, 0.041, 0.521, 0.033, esmalte)
	for i in 16:
		var a := i * TAU / 16
		var eixo := Vector3(sin(a), 0, cos(a))
		var q := Forma.caixa(medalha, eixo * 0.342 + Vector3.UP * 0.069, Vector3(0.033, 0.013, 0.204), ouro)
		q.rotation.y = a
	Forma.disco(medalha, 0.091, 0.212, 0.066, opala)
	Forma.disco(medalha, 0.141, 0.173, 0.052, sombra).position.x = 0.0 if eclipse else 0.078


func _estufa() -> void:
	var folhas := Floreira.new(157)
	for s: float in [-1.0, 1.0]:
		for i in 4:
			var p := Vector3((2.876 + i * 1.371) * s, 0, 4.371)
			var vaso := Forma.grupo(self, "Canteiro", p)
			Forma.caixa(vaso, Vector3.UP * 0.172, Vector3(1.342, 0.337, 0.87), esmalte)
			Forma.caixa(vaso, Vector3.UP * 0.322, Vector3(1.371, 0.059, 0.909), latao)
			Forma.caixa(vaso, Vector3.UP * 0.335, Vector3(1.301, 0.059, 0.813), sombra)
			var lado := -s if i % 2 == 0 else s
			var raiz := p + Vector3(lado * 0.155, 0.353, 0)
			folhas.tufo(raiz + Vector3(lado * 0.266, 0, 0.138), 0.547, 9)
			folhas.tufo(raiz + Vector3(-lado * 0.276, 0, -0.127), 0.488, 10)
			folhas.tufo(raiz, 0.85, 19)
			folhas.orquideas(raiz, 0.761, Color("fa6b45"))
			if i % 2 == 0:
				var base := Forma.grupo(self, "Baliza", p + Vector3(0.685 * s, 0.33, 0.079))
				Forma.disco(base, 0.105, 0.184, 0.21, esmalte, 12)
				_arandela(base.position + Vector3.UP * 0.223, 1.074)
		for z in [-3.788, -2.282, 3.018]:
			if z < 0 and s > 0:
				continue
			_jardineira(folhas, Vector3(7.43 * s, 0, z), 1.213)
		for z in [-2.548, 3.684]:
			_espigao(s, z)
		Forma.luz(self, Vector3(s * 5.219, 1.454, 4.165), Color("ff8e41"), 1.241, 3.324)
	_jardineira(folhas, Vector3(-6.468, 0, 2.412), 0.949)
	folhas.plantar(self)


func _jardineira(folhas: Floreira, p: Vector3, tamanho: float) -> void:
	var vaso := Forma.grupo(self, "Vaso", p)
	for f in [
		[0.061, 0.457, 0.119, latao],
		[0.288, 0.431, 0.395, esmalte],
		[0.517, 0.476, 0.067, ouro],
		[0.552, 0.427, 0.021, sombra]
	]:
		Forma.disco(vaso, f[0], f[1], f[2], f[3], 14)
	folhas.palmeira(p + Vector3.UP * 0.541, tamanho)
	folhas.tufo(p + Vector3.UP * 0.536, 0.947, 17)
	Forma.sombra(self, p + Vector3.UP * 0.013, Vector2.ONE * 1.824, 0.829)


func _espigao(s: float, z: float) -> void:
	var coluna := Forma.grupo(self, "Torre", Vector3(s * 8.396, 0.0, z))
	Forma.disco(coluna, 1.239, 0.229, 2.466, esmalte, 8)
	for y in [0.17, 0.441, 1.55, 1.64, 2.437]:
		Forma.disco(coluna, y, 0.274, 0.053, latao, 8)
	for i in 8:
		var a := i * PI / 4
		Forma.caixa(coluna, Vector3(0.229 * sin(a), 1.399, 0.229 * cos(a)), Vector3(0.024, 1.957, 0.024), ouro)
	_arandela(coluna.position + Vector3.UP * 2.464, 1.383)
