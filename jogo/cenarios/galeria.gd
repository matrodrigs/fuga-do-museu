extends Node3D

const Mapa = preload("res://logica/mapa.gd")
const Forma = preload("res://geometria/formas.gd")
const BIOMBO := Vector3(-5.218, 0.0, 0.175)
const PAINEL := Vector3(1.34, 1.83, 0.18)
const EIXO_BIOMBO := PI * 0.5 + 0.318
var latao := Forma.material("d49a46", 0.51, 0.29, 0.1)
var luz_quente := Forma.material("ffd285", 0.0, 0.4, 1.6)
var escuro := Forma.material("09282c", 0.2, 0.5)
var verde := Forma.material("154342", 0.34, 0.48)

var marfim := Forma.material("ffe2b6", 0.13, 0.4, 0.08)
var jacaranda := Forma.material("66302a", 0.16, 0.55)
var dourado := Forma.material("efbd68", 0.45, 0.36, 0.25)
var fundo := Forma.material("041718")
var agua := ShaderMaterial.new()
var corrente := ShaderMaterial.new()
var grades := Node3D.new()
var biombo: Node3D
var _original := Node3D.new()
var relogio := preload("res://cenarios/relogio.gd").new()
var piso := ShaderMaterial.new()
var folhagem := ArrayMesh.new()


func montar() -> void:
	agua.shader = preload("res://materiais/agua.gdshader")
	corrente.shader = preload("res://materiais/corrente.gdshader")
	piso.shader = preload("res://materiais/piso.gdshader")
	add_child(_original)
	_laje(piso, 0.09, 8.75, 4.95, 0.18)
	_laje(escuro, 0.5, 8.715, 4.93, 0.77)
	_laje(latao, 0.2, 8.77, 4.975, 0.03)
	_folhas()
	_paredes()
	_fonte()
	_busto()
	_biombo()
	_deposito()
	_quadros()
	Forma.agrupar(self, [grades, _original])
	Forma.agrupar(_original)
	add_child(relogio)
	relogio.montar()


func preparar(nivel: int) -> void:
	_original.visible = nivel != Mapa.VIGILIA
	var troca := nivel == Mapa.TROCA
	relogio.visible = troca
	relogio.tempo = 0.0
	piso.set_shader_parameter("jade", Color("202645") if troca else Color("112f30"))
	var passadeira := Mapa.PASSADEIRA
	piso.set_shader_parameter("eixo", passadeira.get_center().x if troca else 0.0)
	piso.set_shader_parameter("medida", passadeira.size * 0.5)


func _coluna(base: Vector3, raio: float, iluminada: bool) -> void:
	var coluna := Forma.grupo(self, "Coluna", base)
	Forma.disco(coluna, 1.825, raio, 3.65, verde if iluminada else escuro, 28)
	for i in 12:
		var a := TAU * i / 12
		var centro := Vector3(sin(a) * raio, 1.82, cos(a) * raio)
		var filete := Forma.caixa(
			coluna, centro, Vector3(raio * 0.065, 3.45, raio * 0.066), latao if i % 3 == 0 else escuro
		)
		filete.rotation.y = a
	for item in [
		[0.055, 1.54, 0.11, escuro],
		[0.12, 1.47, 0.028, latao],
		[0.24, 1.29, 0.21, verde],
		[0.356, 1.32, 0.036, latao],
		[0.404, 1.12, 0.05, escuro],
		[0.446, 1.13, 0.026, latao],
		[2.46, 1.02, 0.017, latao],
		[2.52, 1.03, 0.041, latao],
		[3.50, 1.06, 0.038, latao],
		[3.568, 1.14, 0.107, verde],
		[3.634, 1.20, 0.025, latao],
		[3.682, 1.27, 0.073, escuro]
	]:
		Forma.disco(coluna, item[0], raio * item[1], item[2], item[3], 32)
	Forma.sombra(self, base + Vector3.UP * 0.006, Vector2.ONE * raio * 5.8, 0.8)
	if iluminada:
		var suporte := Forma.grupo(coluna, "Arandela", Vector3(0, 1.98, raio + 0.061))
		Forma.caixa(suporte, Vector3.ZERO, Vector3(0.16, 0.47, 0.08), latao)
		Forma.caixa(suporte, Vector3(0, 0, 0.055), Vector3(0.117, 0.392, 0.037), luz_quente)
		Forma.caixa(suporte, Vector3(0, 0, 0.081), Vector3(0.011, 0.418, 0.016), latao)
		Forma.halo(suporte, Vector3(0, 0, 0.10), Vector2(1.03, 1.48), Color(1.0, 0.52, 0.12, 0.48))


func _biombo() -> void:
	biombo = Forma.grupo(self, "Biombo de entrada", BIOMBO)
	biombo.rotation.y = EIXO_BIOMBO
	Forma.caixa(biombo, Vector3(0.0, PAINEL.y * 0.5, 0.0), PAINEL, escuro)
	Forma.sombra(self, BIOMBO + Vector3(0.0, 0.004, 0.01), Vector2(1.107, 1.968), 0.78)
	for v in [
		[0.052, 1.443, 0.104, 0.382, escuro],
		[0.114, 1.45, 0.024, 0.386, latao],
		[0.169, 1.392, 0.087, 0.325, verde],
		[0.225, 1.399, 0.018, 0.328, dourado],
		[1.744, 1.396, 0.021, 0.276, latao],
		[1.787, 1.386, 0.063, 0.265, verde],
		[1.831, 1.406, 0.023, 0.298, latao],
		[1.872, 1.018, 0.071, 0.243, escuro],
		[1.915, 1.042, 0.018, 0.261, latao],
		[1.961, 0.702, 0.077, 0.217, verde],
		[2.007, 0.713, 0.018, 0.226, latao],
		[2.02, 0.658, 0.014, 0.173, escuro]
	]:
		Forma.caixa(biombo, Vector3(0.0, v[0], 0.0), Vector3(v[1], v[2], v[3]), v[4])
	for j in [-1.0, 0.0, 1.0]:
		var q := Forma.caixa(biombo, Vector3(j * 0.164, 2.029, 0.0), Vector3(0.056, 0.008, 0.056), latao)
		q.rotation.y = PI * 0.25
	for lado in [-1.0, 1.0]:
		Forma.caixa(biombo, Vector3(lado * 0.638, 0.99, 0.0), Vector3(0.099, 1.512, 0.247), verde)
		for faixa in [-1.0, 1.0]:
			Forma.caixa(biombo, Vector3(lado * 0.671, 0.984, 0.086 * faixa), Vector3(0.031, 1.517, 0.031), latao)
		Forma.caixa(biombo, Vector3(lado * 0.684, 0.98, 0.0), Vector3(0.02, 1.525, 0.052), escuro)
		var face := Forma.grupo(biombo, "Leque", Vector3(0.0, 0.0, lado * 0.09))
		if lado < 0.0:
			face.rotation.y = PI
		Forma.caixa(face, Vector3(0.0, 0.986, 0.0), Vector3(1.19, 1.517, 0.019), verde)
		Forma.caixa(face, Vector3(0.0, 0.994, 0.014), Vector3(1.041, 1.414, 0.017), latao)
		Forma.caixa(face, Vector3(0.0, 0.993, 0.023), Vector3(1.015, 1.391, 0.017), escuro)
		for k in [-1.0, 1.0]:
			Forma.caixa(face, Vector3(k * 0.559, 0.985, 0.022), Vector3(0.018, 1.483, 0.022), dourado)
			Forma.caixa(face, Vector3(k * 0.31, 0.473, 0.039), Vector3(0.016, 0.33, 0.012), latao)
			for i in 4:
				var x: float = k * (0.128 + i * 0.09)
				Forma.haste(
					face, Vector3(x * 0.184, 0.728, 0.035), Vector3(x, 1.678 - i * 0.084, 0.035), 0.008, latao
				)
		for y in [0.553, 1.389]:
			Forma.caixa(face, Vector3(0.0, y, 0.036), Vector3(0.015, 0.481, 0.018), latao)
		for f in [[0.261, 0.035, latao], [0.244, 0.044, verde], [0.09, 0.056, dourado]]:
			var diamante := Forma.caixa(face, Vector3(0.0, 0.913, f[1]), Vector3(f[0], f[0], 0.016), f[2])
			diamante.rotation.z = PI * 0.25


func _pendente(centro: Vector3) -> void:
	var luminaria := Forma.grupo(self, "Pendente", centro)
	Forma.disco(luminaria, 0.96, 0.008, 1.78, latao, 8)
	Forma.disco(luminaria, 0.0, 0.096, 0.29, luz_quente, 8)
	Forma.disco(luminaria, 0.17, 0.109, 0.052, latao, 8)
	Forma.disco(luminaria, -0.14, 0.106, 0.026, latao, 8)
	Forma.disco(luminaria, -0.176, 0.055, 0.053, luz_quente, 8)
	for i in 8:
		var a := TAU * i / 8
		Forma.caixa(luminaria, Vector3(0.096 * sin(a), 0, 0.096 * cos(a)), Vector3(0.009, 0.295, 0.009), latao)
	Forma.halo(luminaria, Vector3(0, 0, 0.12), Vector2.ONE * 1.32, Color(1.0, 0.55, 0.11, 0.54))


func _mureta(origem: Vector3, frente: bool) -> void:
	var m := Forma.grupo(self, "Mureta", origem)
	var sentido := 1.0 if frente else -1.0
	var largura := 0.378 if frente else 0.566
	var meio := Vector3(0, 0.33, sentido * (0.232 + largura * 0.5))
	Forma.caixa(m, meio, Vector3(0.31, 0.66, largura), escuro)
	Forma.caixa(m, meio + Vector3.UP * 0.35, Vector3(0.38, 0.055, largura), latao)
	Forma.caixa(m, meio + Vector3.UP * 0.40, Vector3(0.33, 0.055, largura), verde)
	for i in [0.34, 0.50] if frente else [0.31, 0.47, 0.63]:
		Forma.caixa(m, Vector3(0, 0.34, sentido * i), Vector3(0.336, 0.63, 0.027), latao)
	for i in 2 if frente else 1:
		var col := Forma.grupo(m, "Terminal", Vector3(0, 0, 0.842 * i))
		Forma.pedestal(col, 0.52, 0.83, verde, fundo, latao)
		Forma.disco(col, 0.855, 0.147, 0.04, latao)
		Forma.disco(col, 0.884, 0.111, 0.024, escuro)
		Forma.esfera(col, Vector3.UP * 0.993, 0.134, luz_quente)
		Forma.halo(col, Vector3(0, 0.99, 0.18), Vector2.ONE * 0.76, Color(1, 0.64, 0.18, 0.5))
		Forma.sombra(m, col.position + Vector3.UP * 0.006, Vector2.ONE * 1.12, 0.77)


func _paredes() -> void:
	var largura := 17.4
	Forma.caixa(self, Vector3(0, 1.96, -5.02), Vector3(largura, 4, 0.23), verde)
	var janela := Sprite3D.new()
	janela.texture = preload("res://arte/janela.png")
	janela.pixel_size = 6.0 / janela.texture.get_width()
	janela.transparent = false
	janela.modulate = Color("c9d6d3")
	janela.position = Vector3(0, 1.82, -4.85)
	janela.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(janela)
	for s in [-1, 1]:
		Forma.caixa(self, Vector3(5.78 * s, 1.77, -4.84), Vector3(5.56, 3.49, 0.10), jacaranda)
		for y in [0.0, 0.22, 3.23, 3.55]:
			Forma.caixa(self, Vector3(5.78 * s, y, -4.72), Vector3(5.57, 0.04, 0.075), latao)
		for x in [1.46, 2.97, 7.57]:
			_coluna(Vector3(x * s, 0, -4.55), 0.23 if x > 2 else 0.136, x > 2)
		for z in [-2.85, 3.71]:
			_coluna(Vector3(8.4 * s, 0, z), 0.28, true)
		for x in [2.17, 2.53]:
			_pendente(Vector3(x * s, 2.62 if x < 2.4 else 2.28, -4.04))
		_mureta(Vector3(2.97 * s, 0, -3.61), false)
		_mureta(Vector3(3.08 * s, 0, 3.58), true)
		_planta(Vector3(2.02 * s, 0, -3.78), 0.93)
		_planta(Vector3(2.24 * s, 0, 3.99), 0.93)
		_planta(Vector3(7.39 * s, 0, -3.52), 1.1)
		Forma.caixa(self, Vector3(4.97 * s, 0.125, 4.83), Vector3(7.42, 0.25, 0.24), verde)
		Forma.caixa(self, Vector3(4.97 * s, 0.262, 4.83), Vector3(7.42, 0.032, 0.25), latao)
		Forma.luz(self, Vector3(5.45 * s, 2.7, -3.91), Color("ffbe77"), 1.56, 4.36)
		Forma.luz(self, Vector3(3.14 * s, 1.4, 2.29), Color("ffbb61"), 0.69, 2.8)
	for i in 25:
		var a := i * PI / 24.0
		Forma.haste(
			self,
			Vector3(1.3 * cos(a), 1.45 + 1.79 * sin(a), -4.779),
			Vector3(1.39 * cos(a), 1.45 + 2.08 * sin(a), -4.779),
			0.026,
			latao
		)
	Forma.caixa(self, Vector3(0, 0.14, -4.69), Vector3(17.2, 0.28, 0.18), escuro)
	Forma.caixa(self, Vector3(0, 0.286, -4.61), Vector3(17.2, 0.037, 0.18), dourado)


func _planta(p: Vector3, tam: float) -> void:
	var a := Forma.grupo(self, "Palmeira", p)
	Forma.sombra(self, p + Vector3.UP * 0.01, Vector2.ONE * 1.65, 0.94)
	a.scale = Vector3.ONE * tam
	a.rotation.y = 0.73 * p.x + 0.34 * p.z
	Forma.disco(a, 0.30, 0.28, 0.57, escuro)
	for h in [0.075, 0.48, 0.56]:
		Forma.disco(a, h, 0.30, 0.032, dourado)
	Forma.modelo(a, folhagem, null, Vector3.ZERO)


func _folhas() -> void:
	var cores := ["246445", "498152", "11392f", "699251"]
	for cor in cores.size():
		var material := Forma.material(cores[cor])
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		s.set_material(material)
		var base := 0
		for i in range(cor, 15, cores.size()):
			s.set_smooth_group(i)
			var t := i * 2.4
			var raio := 0.44 + 0.18 * cos(4.33 * i)
			var h := 1.43 + 0.33 * sin(1.2 * i)
			var dir := Vector3(sin(t), 0, cos(t))
			var normal := dir.cross(Vector3.UP)
			for j in 8:
				var f := j / 7.0
				var c := Vector3.UP * (0.49 + (h - 0.49) * sin(f * 2.08)) + dir * f * raio
				var l := 0.109 * pow(sin(f * 3.14158), 0.72)
				for k in [-1, 0, 1]:
					s.add_vertex(c + l * (normal * k + Vector3.UP * (0.54 if k == 0 else 0.0)))
				if j > 0:
					for k in 2:
						var n := base - 3 + k
						for m in [n, n + 1, n + 3, n + 1, n + 4, n + 3]:
							s.add_index(m)
				base += 3
		s.generate_normals()
		s.commit(folhagem)


func _busto() -> void:
	var b := Forma.grupo(_original, "Busto", Vector3(-5.96, 0, -3.69))
	Forma.pedestal(b, 1.03, 0.94, verde, fundo, latao)
	Forma.sombra(_original, b.position + Vector3.UP * 0.01, Vector2.ONE * 2.22, 0.86)
	Forma.caixa(b, Vector3(0, 0.62, 0.48), Vector3(0.46, 0.17, 0.034), latao)
	Forma.caixa(b, Vector3(0, 0.62, 0.5), Vector3(0.428, 0.138, 0.012), escuro)
	for i in 3:
		Forma.caixa(b, Vector3(0, 0.588 + i * 0.03, 0.507), Vector3(0.244 - i * 0.05, 0.01, 0.005), dourado)
	Forma.disco(b, 0.966, 0.383, 0.045, latao)
	Forma.disco(b, 1.033, 0.343, 0.09, escuro)
	Forma.disco(b, 1.088, 0.354, 0.028, dourado)
	var pedra := Forma.material("d9c1a0", 0.03, 0.69, 0.09)
	var cachos := Forma.material("c29d79", 0.13, 0.57, 0.025)
	var modelo := preload("res://personagens/duarte.res")
	var musa := Forma.grupo(b, "Musa", Vector3(0, 1.449, 0))
	musa.rotation.y = PI + 0.871
	musa.scale = Vector3.ONE * 1.81
	Forma.esfera(musa, Vector3(0, -0.122, 0), 0.123, pedra).scale *= Vector3(1.97, 0.922, 1.14)
	Forma.disco(musa, -0.021, 0.091, 0.017, latao).scale.z *= 1.13
	for chave in [&"Rosto", &"Orelhas", &"Cabelo", &"Pescoco"]:
		var local := Vector3(0, -0.583, 0.032) if chave == &"Pescoco" else Vector3.ZERO
		Forma.modelo(musa, modelo.get_meta(chave), cachos if chave == &"Cabelo" else pedra, local)
	Forma.esfera(musa, Vector3(0, 0.249, 0.018), 0.137, cachos).scale *= Vector3(1.0, 0.544, 1.047)
	Forma.disco(musa, 0.255, 0.14, 0.015, latao).scale.z *= 1.1
	Forma.caixa(musa, Vector3(0, 0.254, -0.157), Vector3(0.042, 0.042, 0.012), dourado).rotation.z = PI / 4
	var sol := Forma.grupo(self, "Aurora", Vector3(-6.19, 1.134, -4.768))
	sol.rotation.x = PI * 0.5
	for i in range(-8, 9):
		var a := PI * i / 16.0
		var raio := Vector3(sin(a), 0.0, -cos(a))
		Forma.haste(sol, raio * 0.31, raio * (1.074 if i % 2 == 0 else 0.87), 0.021, latao)
	Forma.disco(sol, 0.0, 0.351, 0.048, latao)
	Forma.disco(sol, 0.024, 0.314, 0.012, verde)
	Forma.disco(sol, 0.032, 0.255, 0.012, dourado)


func _caixote(p: Vector3, tam: Vector3, angulo: float) -> void:
	var b := Forma.grupo(self, "Obra em trânsito", p)
	var madeira := Forma.material("8e5137", 0.075, 0.74)
	var aro := Forma.material("403531", 0.57, 0.41)
	var w := tam.x
	var h := tam.y
	var d := tam.z
	b.rotation.y = angulo
	Forma.sombra(b, Vector3.UP * 0.009, Vector2(w, d) * 1.84, 0.89)
	Forma.caixa(b, Vector3.UP * h * 0.5, Vector3(w - 0.055, h - 0.04, d - 0.055), jacaranda)
	for j in 5:
		var a: float = (j - 2) * w * 0.2
		Forma.caixa(
			b,
			Vector3(a, h - 0.014, 0),
			Vector3(0.2 * w - 0.008, 0.028, d - 0.041),
			madeira if j % 2 else jacaranda
		)
	for lado in [-1.0, 1.0]:
		for j in 4:
			var y: float = (0.125 + j * 0.25) * h
			var tabua := madeira if j % 2 else jacaranda
			var altura := 0.25 * h - 0.009
			Forma.caixa(b, Vector3(0, y, (d * 0.5 - 0.016) * lado), Vector3(w - 0.037, altura, 0.024), tabua)
			Forma.caixa(b, Vector3((w * 0.5 - 0.016) * lado, y, 0), Vector3(0.024, altura, d - 0.04), tabua)
		var puxador := Vector3(w * 0.5 * lado, h * 0.615, 0)
		Forma.caixa(b, puxador, Vector3(0.019, 0.115, 0.305), aro)
		Forma.caixa(b, puxador + Vector3(0.018 * lado, 0.035, 0), Vector3(0.028, 0.033, 0.25), latao)
		for y in [0.044, h - 0.044]:
			Forma.caixa(b, Vector3(0, y, d * 0.5 * lado), Vector3(w + 0.03, 0.088, 0.042), madeira)
			Forma.caixa(b, Vector3(w * 0.5 * lado, y, 0), Vector3(0.03, 0.088, d - 0.042), madeira)
		var x: float = w * 0.336 * lado
		Forma.caixa(b, Vector3(x, h + 0.009, 0), Vector3(0.061, 0.018, d + 0.084), aro)
		Forma.caixa(b, Vector3(x, h + 0.021, 0), Vector3(0.015, 0.008, d + 0.06), latao)
		for frente in [-1.0, 1.0]:
			var canto := Vector3(w * 0.468 * lado, 0.5 * h, d * 0.463 * frente)
			Forma.caixa(b, canto, Vector3(0.072, h - 0.01, 0.087), madeira)
			Forma.caixa(b, Vector3(x, h * 0.5, (0.5 * d + 0.031) * frente), Vector3(0.061, h, 0.022), aro)
			for y in [0.055, h - 0.055]:
				Forma.caixa(b, Vector3(x, y, (0.5 * d + 0.047) * frente), Vector3(0.072, 0.075, 0.011), latao)
	Forma.caixa(b, Vector3(0, h * 0.56, d * 0.5 + 0.005), Vector3(0.296, 0.17, 0.018), marfim)
	for x in [-0.044, 0.044]:
		Forma.caixa(b, Vector3(x, h * 0.56, d * 0.5 + 0.017), Vector3(0.016, 0.115, 0.008), escuro)
		for l in [-1.0, 1.0]:
			Forma.haste(
				b,
				Vector3(x, h * 0.56 + 0.057, d * 0.5 + 0.017),
				Vector3(x + l * 0.031, h * 0.56 + 0.017, d * 0.5 + 0.017),
				0.012,
				escuro
			)
	var etiqueta := Forma.grupo(b, "Etiqueta", Vector3(0.54 * angulo, h + 0.006, -angulo))
	etiqueta.rotation.y = angulo * 1.64
	Forma.caixa(etiqueta, Vector3.ZERO, Vector3(0.287, 0.012, 0.19), marfim)
	Forma.disco(etiqueta, 0.01, 0.029, 0.012, jacaranda, 12).position += Vector3(0.093, 0, 0.038)
	for i in 3:
		var centro := Vector3(-0.033, 0.009, -0.046 + i * 0.046)
		Forma.caixa(etiqueta, centro, Vector3(0.145 - 0.026 * i, 0.007, 0.014), escuro)


func _laje(material: Material, y: float, x: float, z: float, espessura: float) -> void:
	var b: Vector3 = Mapa.POSICOES.B
	var d: Vector3 = Mapa.POSICOES.D
	var raio := 0.545
	for lado in [-1, 1]:
		var borda: float = b.x + lado * raio
		Forma.caixa(
			_original, Vector3((lado * x + borda) * 0.5, -y, 0), Vector3(x - lado * borda, espessura, 2.0 * z), material
		)
	for trecho in [Vector2(-z, b.z - raio), Vector2(b.z + raio, d.z - raio), Vector2(d.z + raio, z)]:
		var meio := Vector3(b.x, -y, (trecho.x + trecho.y) * 0.5)
		Forma.caixa(_original, meio, Vector3(raio * 2, espessura, trecho.y - trecho.x), material)


func _deposito() -> void:
	_caixote(Vector3(-7.51, 0, 1.78), Vector3(0.99, 1.065, 0.87), -0.13)
	_caixote(Vector3(-6.39, 0, 3.60), Vector3(1.23, 0.716, 0.919), 0.102)
	add_child(grades)
	var poco := Forma.material("031117", 0.0, 1.0)
	poco.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for ponto in Mapa.DUTO:
		var centro: Vector3 = Mapa.POSICOES[ponto]
		var borda := Forma.grupo(self, "Boca", centro)
		Forma.caixa(borda, Vector3(0, -0.80, 0), Vector3(1.12, 0.05, 1.12), poco)
		for i in 4:
			var canto := Forma.grupo(borda, "Aro", Vector3.ZERO)
			canto.rotation.y = i * PI * 0.5
			Forma.caixa(canto, Vector3(0, 0.004, 0.563), Vector3(1.107, 0.013, 0.055), latao)
			Forma.caixa(canto, Vector3(0, -0.354, 0.529), Vector3(1.072, 0.732, 0.024), fundo)
			Forma.caixa(canto, Vector3(0, 0.012, 0.525), Vector3(1.078, 0.011, 0.026), verde)
			Forma.caixa(canto, Vector3(0.56, 0.007, 0.56), Vector3(0.070, 0.02, 0.07), dourado)
		for lado in [-1, 1]:
			Forma.caixa(borda, Vector3(0.226 * lado, -0.397, -0.49), Vector3(0.029, 0.785, 0.05), verde)
		for i in 3:
			Forma.caixa(borda, Vector3(0, -0.139 - 0.23 * i, -0.47), Vector3(0.46, 0.026, 0.04), latao)
		var quadro := Forma.grupo(grades, ponto, centro)
		for lado in [-1, 1]:
			var grade := Forma.grupo(quadro, "Grade", Vector3(lado * 0.538, 0.022, 0))
			for i in 6:
				Forma.caixa(grade, Vector3(-lado * (0.044 + i * 0.09), 0, 0), Vector3(0.046, 0.012, 1.068), verde)
			Forma.caixa(grade, Vector3(-lado * 0.513, 0.003, 0), Vector3(0.014, 0.016, 1.085), latao)
			for z in [-0.402, 0.402]:
				Forma.caixa(grade, Vector3(-lado * 0.269, 0.005, z), Vector3(0.538, 0.011, 0.025), verde)
			Forma.agrupar(grade)


func abrir_duto(inicio: String = "", u := 0.0) -> void:
	for quadro in grades.get_children():
		var entrada := quadro.name == inicio
		var t := u if entrada else 1.0 - u
		var abrir := smoothstep(0.035, 0.139, t) if entrada else smoothstep(0.094, 0.206, t)
		var curso := abrir * (1.0 - smoothstep(0.364, 0.496, t))
		for folha in quadro.get_children():
			folha.position.y = 0.022 - 0.044 * smoothstep(0.0, 0.136, curso)
			folha.position.x = signf(folha.position.x) * (0.538 + 0.517 * smoothstep(0.104, 1.0, curso))


func _quadros() -> void:
	var obras := [
		preload("res://arte/estrelizia.svg"), preload("res://arte/travessia.svg"), preload("res://arte/garca.svg")
	]
	for i in [-1, 0, 1]:
		var q := Forma.grupo(self, "Quadro", Vector3(5.29 + 1.27 * i, 1.79, -4.723))
		var h := 1.68 if i == 0 else 1.28
		var w := 1.175 if i == 0 else 1.02
		Forma.caixa(q, Vector3.ZERO, Vector3(w, h, 0.135), dourado)
		Forma.caixa(q, Vector3(0, 0, 0.082), Vector3(w - 0.063, h - 0.063, 0.045), escuro)
		var tela := ShaderMaterial.new()
		tela.shader = preload("res://materiais/mural.gdshader")
		tela.set_shader_parameter("tinta", obras[i + 1])
		var gravura := QuadMesh.new()
		gravura.size = Vector2(w - 0.145, h - 0.145)
		Forma.modelo(q, gravura, tela, Vector3(0, 0, 0.111))
		for lado in [-1.0, 1.0]:
			for b in [[0.014, 0.034, 0.085, latao], [0.034, 0.012, 0.121, dourado], [0.063, 0.01, 0.118, latao]]:
				Forma.caixa(q, Vector3(lado * (w * 0.5 - b[0]), 0.0, b[2]), Vector3(b[1], h - b[0], 0.021), b[3])
				Forma.caixa(q, Vector3(0.0, lado * (h * 0.5 - b[0]), b[2]), Vector3(w - b[0], b[1], 0.021), b[3])
			for s in [-1.0, 1.0]:
				var canto := Vector3(s * (w * 0.5 - 0.038), lado * (h * 0.5 - 0.039), 0.139)
				Forma.caixa(q, canto, Vector3(0.061, 0.061, 0.012), latao).rotation.z = 0.785
				Forma.esfera(q, canto + Vector3.BACK * 0.013, 0.011, dourado)
		Forma.caixa(q, Vector3(0.0, -h * 0.5 - 0.13, -0.047), Vector3(0.273, 0.089, 0.041), latao)
		Forma.caixa(q, Vector3(0.0, -h * 0.5 - 0.13, -0.025), Vector3(0.251, 0.068, 0.018), escuro)
		for j in 3:
			Forma.caixa(
				q,
				Vector3(0.0, -h * 0.5 - 0.146 + j * 0.016, -0.015),
				Vector3(0.113 - 0.023 * j, 0.005, 0.006),
				dourado
			)
	var banco := Forma.grupo(self, "Banco", Vector3(5.29, 0.43, -3.86))
	var veludo := Forma.material("943331", 0.07, 0.93)
	Forma.sombra(self, Vector3(5.29, 0.009, -3.86), Vector2(3.28, 1.1), 0.88)
	Forma.caixa(banco, Vector3.ZERO, Vector3(2.1, 0.175, 0.47), veludo)
	for i in 3:
		var x: float = (i - 1) * 0.69
		Forma.caixa(banco, Vector3(x, 0.091, 0), Vector3(0.677, 0.055, 0.46), veludo)
		for j in [-0.173, 0.173]:
			Forma.esfera(banco, Vector3(x + j, 0.112, 0), 0.021, latao)
	for lado in [-1.0, 1.0]:
		Forma.caixa(banco, Vector3(0, 0.065, 0.239 * lado), Vector3(2.1, 0.012, 0.011), latao)
		for z in [-0.213, 0.213]:
			Forma.esfera(banco, Vector3(1.048 * lado, 0.149, z), 0.044, latao)
			Forma.caixa(banco, Vector3(1.048 * lado, 0.025, z), Vector3(0.049, 0.232, 0.039), latao)
		Forma.caixa(banco, Vector3(1.048 * lado, 0.135, 0), Vector3(0.062, 0.057, 0.419), jacaranda)
	Forma.caixa(banco, Vector3.DOWN * 0.102, Vector3(2.12, 0.04, 0.49), latao)
	for x in [-0.86, 0.86]:
		Forma.caixa(banco, Vector3(x, -0.27, 0), Vector3(0.09, 0.32, 0.37), jacaranda)
		Forma.caixa(banco, Vector3(x, -0.396, 0), Vector3(0.11, 0.068, 0.393), latao)


func _fonte() -> void:
	var b := Forma.grupo(self, "Fonte", Vector3(0, 0, 4.13))
	b.scale.z = 0.584
	for t in [
		[0.076, 1.36, 0.15, escuro],
		[0.16, 1.31, 0.041, latao],
		[0.26, 1.21, 0.21, verde],
		[0.374, 1.24, 0.035, dourado],
		[0.397, 1.145, 0.019, agua],
		[0.49, 0.42, 0.18, escuro],
		[0.65, 0.19, 0.42, latao],
		[0.87, 0.49, 0.11, verde],
		[0.95, 0.51, 0.055, dourado],
		[0.989, 0.47, 0.035, agua]
	]:
		Forma.disco(b, t[0], t[1], t[2], t[3])
	var borda := TorusMesh.new()
	borda.inner_radius = 1.134
	borda.outer_radius = 1.217
	borda.rings = 64
	borda.ring_segments = 8
	Forma.modelo(b, borda, latao, Vector3.UP * 0.392)
	Forma.modelo(b, borda, latao, Vector3.UP * 0.983).scale = Vector3.ONE * 0.419
	var jatos := SurfaceTool.new()
	jatos.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14:
		var a := TAU * i / 14.0
		var radial := Vector3(cos(a), 0.0, sin(a))
		var largura := Vector3(-sin(a), 0.0, cos(a))
		for j in 12:
			for idx in [0, 1, 2, 1, 3, 2]:
				var u: float = (j + floorf(idx * 0.5)) / 12.0
				var v := float(idx % 2)
				var centro := radial * (0.407 + 0.50 * u) + Vector3.UP * (1.01 + 0.29 * u - 0.92 * u * u)
				jatos.set_uv(Vector2(v, u + i * 0.361))
				jatos.add_vertex(centro + largura * ((v - 0.5) * (0.05 - 0.016 * u)))
		var bolha := Forma.esfera(b, radial * 0.899 + Vector3.UP * 0.407, 0.058, corrente)
		bolha.scale *= Vector3(1.0, 0.44, 1.0)
	Forma.modelo(b, jatos.commit(), corrente, Vector3.ZERO).cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	Forma.sombra(self, b.position + Vector3.UP * 0.008, Vector2(3.7, 2.16), 0.88)
	Forma.luz(self, Vector3(0, 1.78, 4.08), Color("8ffbea"), 0.73, 2.62)
