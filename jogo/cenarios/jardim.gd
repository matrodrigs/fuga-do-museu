extends "res://cenarios/ala.gd"

const Floreira = preload("res://cenarios/floreira.gd")
var lago := ShaderMaterial.new()
var folhas := Floreira.new()


func _decorar() -> void:
	_piso(preload("res://materiais/mosaico.gdshader"))
	_estufa()
	lago.shader = preload("res://materiais/lago.gdshader")
	for s: float in [-1.0, 1.0]:
		_canteiros(s)
		_renda(s)
		for j: float in [-1.0, 1.0]:
			_espelho(Vector3(2.535 * s, 0, 1.31 * j), 1 if s == j else 2)
	folhas.plantar(self)
	folhas = null


func atualizar(t: float, delta: float) -> void:
	super.atualizar(t, delta)
	lago.set_shader_parameter("instante", t)


func _estufa() -> void:
	var panorama := Sprite3D.new()
	panorama.texture = preload("res://arte/guanabara.png")
	panorama.pixel_size = 20.86 / panorama.texture.get_width()
	panorama.transparent = false
	var janela := Vector2(17.334, 4.62) / panorama.pixel_size
	panorama.region_enabled = true
	panorama.region_rect = Rect2(panorama.texture.get_size() * Vector2(0.581, 0.224) - janela * 0.5, janela)
	panorama.position = Vector3(0.0, 2.21, -5.05)
	panorama.modulate = Color("e1edf6")
	panorama.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(panorama)
	var moldura := Malha.new()
	for x in range(-3, 4):
		var centro := x * 2.44
		for s: float in [-1.0, 1.0]:
			var guia: Array = []
			var contorno: Array = []
			for i in 17:
				var angulo := i * PI / 32.0
				guia.append(Vector3(centro + s * 1.19 * sin(angulo), 1.32 + 1.43 * cos(angulo), -4.85))
				contorno.append(Vector3(centro + s * 1.095 * sin(angulo), 1.32 + 1.31 * cos(angulo), -4.77))
			guia.append(Vector3(centro + s * 1.19, 0.17, -4.85))
			contorno.append(Vector3(centro + s * 1.095, 0.17, -4.77))
			moldura.fio(Color("103535"), guia, 0.062, 8, Vector3.BACK)
			moldura.fio(Color("e8b767"), contorno, 0.018, 6, Vector3.BACK)
			for i in range(0, 16, 4):
				moldura.fio(Color("b17a34"), [guia[i], contorno[i]], 0.019, 6)
			var friso := centro + s * 0.53
			Forma.caixa(self, Vector3(friso, 1.3, -4.855), Vector3(0.032, 2.45, 0.069), esmalte)
		Forma.caixa(self, Vector3(centro, 1.32, -4.89), Vector3(2.38, 0.044, 0.079), esmalte)
		var losango := Forma.caixa(self, Vector3(centro, 2.67, -4.74), Vector3(0.153, 0.153, 0.046), ouro)
		losango.rotation.z = PI * 0.25
	for i in range(-4, 4):
		var x := (i + 0.5) * 2.44
		var coluna := Forma.grupo(self, "Montante", Vector3(x, 0, -4.707))
		Forma.disco(coluna, 1.713, 0.109, 3.427, esmalte, 10)
		for h in [0.17, 0.518, 1.27, 2.161, 2.49]:
			Forma.disco(coluna, h, 0.147, 0.036, latao, 10)
		Forma.caixa(coluna, Vector3(0, 1.31, 0.11), Vector3(0.019, 2.61, 0.018), latao)
		if absf(x) > 3.0 and absf(x) < 8.0:
			Forma.caixa(coluna, Vector3(0, 1.526, 0.155), Vector3(0.115, 0.05, 0.241), latao)
			_arandela(Vector3(x, 1.562, -4.46), 0.93)
	moldura.costurar(self, relevo)
	Forma.caixa(self, Vector3(0, 0.158, -4.77), Vector3(17.28, 0.32, 0.35), esmalte)
	Forma.caixa(self, Vector3(0, 0.322, -4.77), Vector3(17.28, 0.04, 0.43), latao)


func _espelho(pos: Vector3, flor: int) -> void:
	var b := Forma.grupo(self, "Espelho d'água", pos)
	b.scale = Vector3(0.799, 1.0, 0.402)
	for item in [
		[0.028, 1.444, 0.056, sombra],
		[0.062, 1.414, 0.017, latao],
		[0.098, 1.392, 0.059, esmalte],
		[0.135, 1.413, 0.022, ouro],
		[0.151, 1.368, 0.014, sombra],
		[0.162, 1.282, 0.014, latao],
		[0.175, 1.248, 0.013, lago]
	]:
		Forma.disco(b, item[0], item[1], item[2], item[3], 64)
	var borda := TorusMesh.new()
	borda.inner_radius = 1.28
	borda.outer_radius = 1.346
	borda.rings = 64
	borda.ring_segments = 8
	Forma.modelo(b, borda, latao, Vector3.UP * 0.174)
	folhas.nenufares(pos + Vector3.UP * 0.185, flor)
	Forma.sombra(self, pos + Vector3.UP * 0.006, Vector2(2.96, 1.54), 0.73)


func _vaso(p: Vector3, tamanho: float) -> void:
	var obj := Forma.grupo(self, "Cachepô", p)
	obj.scale = Vector3.ONE * tamanho
	for item in [
		[0.05, 0.265, 0.096, sombra],
		[0.11, 0.287, 0.046, latao],
		[0.19, 0.291, 0.015, ouro],
		[0.409, 0.355, 0.021, latao],
		[0.456, 0.36, 0.034, ouro],
		[0.483, 0.322, 0.032, sombra]
	]:
		Forma.disco(obj, item[0], item[1], item[2], item[3], 12)
	var corpo := CylinderMesh.new()
	corpo.radial_segments = 12
	corpo.rings = 0
	corpo.height = 0.33
	corpo.top_radius = 0.344
	corpo.bottom_radius = 0.267
	Forma.modelo(obj, corpo, esmalte, Vector3.UP * 0.287)
	Forma.sombra(self, p + Vector3.UP * 0.008, Vector2.ONE * 1.52 * tamanho, 0.86)


func _canteiros(s: float) -> void:
	for z in [-3.93, 3.82]:
		var centro := Vector3(s * 7.34, 0, z)
		_vaso(centro, 1.53)
		folhas.palmeira(centro + Vector3.UP * 0.55, 2.01 if z < 0 else 1.36)
		folhas.tufo(centro + Vector3.UP * 0.52, 1.19, 18)
		folhas.orquideas(centro + Vector3(-s * 0.28, 0.55, 0.16), 1.04, Color("ffa052"))
	for i in 4:
		var p := Vector3(7.86 * s, 0.0, -2.98 + i * 0.588)
		_vaso(p, 0.768)
		folhas.tufo(p + Vector3.UP * 0.32, 1.24 - i * 0.095, 13)
		if i % 2:
			folhas.orquideas(p + Vector3.UP * 0.28, 0.785, Color("ed8167"))
	var jardim := Forma.grupo(self, "Jardineira", Vector3(3.405 * s, 0, 4.413))
	for item in [
		[0.157, 0.304, 0.78, esmalte],
		[0.063, 0.034, 0.799, latao],
		[0.318, 0.033, 0.83, latao],
		[0.341, 0.014, 0.763, sombra]
	]:
		Forma.caixa(jardim, Vector3.UP * item[0], Vector3(6.52, item[1], item[2]), item[3])
	var fileira := [0.417, 0.973, 1.944, 2.51, 3.044, 3.605, 4.589, 5.167, 5.679]
	for i in fileira.size():
		var p := Vector3(fileira[i] * s, 0.333, 4.453 + 0.088 * sin(i))
		folhas.tufo(p, 0.791 + 0.119 * sin(2.39 * i), 13)
		if i % 3 == 0:
			folhas.orquideas(p, 0.716, Color("ea5b48"))
	for x in [1.445, 4.115, 6.252]:
		var pe := Forma.grupo(self, "Suporte", Vector3(x * s, 0.333, 4.268))
		Forma.disco(pe, 0.099, 0.106, 0.201, latao, 8)
		_arandela(pe.position + Vector3.UP * 0.218, 0.98)
	for x in [1.639, 3.184, 4.013, 5.315, 6.221]:
		var p := Vector3(x * s, 0, -4.124)
		_vaso(p, 1.168 if x > 4.1 else 0.93)
		var centro := p + Vector3.UP * (0.494 if x > 4.1 else 0.426)
		if x > 3.74 and x < 5.6 and s > 0:
			folhas.laranjeira(centro, 1.351 if x > 5.0 else 1.073)
		elif x > 4.82 or x < 2.1:
			folhas.tufo(centro, 1.07, 17)
			folhas.orquideas(centro, 0.83 + 0.296 * cos(x * 2.131), Color("e9454c") if x > 3 else Color("fff2c7"))
		else:
			folhas.palmeira(centro, 1.219 if x < 3.5 else 0.849)
			folhas.tufo(centro, 0.681, 15)
	Forma.luz(self, Vector3(3.66 * s, 2.31, -3.88), Color("ffcd84"), 1.48, 4.84)
	Forma.luz(self, Vector3(5.71 * s, 1.46, 3.912), Color("ffb35c"), 1.39, 3.71)


func _renda(s: float) -> void:
	for z in [-3.393, 3.678]:
		var p := Forma.grupo(self, "Coluneta", Vector3(s * 8.41, 0.0, z))
		Forma.disco(p, 1.21, 0.193, 2.42, esmalte, 12)
		for a in 6:
			var b := a * PI / 3.0
			var tira := Forma.caixa(
				p, Vector3(sin(b) * 0.19, 1.21, cos(b) * 0.19), Vector3(0.027, 2.32, 0.018), latao
			)
			tira.rotation.y = b
		for h in [0.19, 0.34, 1.422, 2.17, 2.314]:
			Forma.disco(p, h, 0.234, 0.062, latao, 12)
		_arandela(Vector3(s * 8.41, 2.36, z), 0.87)
	var aro := Malha.new()
	for i in 3:
		var q := 1.22 + i * 2.44
		var linha := []
		for j in 17:
			var u := j / 16.0
			var p := Vector3((q + 2.44 * u) * s, 3.24 - (0.65 + 0.23 * sin(2 * i)) * sin(PI * u), -4.33)
			linha.append(p)
			if j % 2 == 0:
				folhas.hera(p, 0.44 if i != 1 else 0.279)
		aro.fio(Color("385536"), linha, 0.023, 5)
	aro.costurar(self, relevo)
