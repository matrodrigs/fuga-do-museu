extends Node3D

const Forma = preload("res://geometria/formas.gd")
var jogo
var ceu := ShaderMaterial.new()
var fachada := ShaderMaterial.new()
var agua := ShaderMaterial.new()
var lampioes := Node3D.new()
var gaivotas := ImmediateMesh.new()


func montar(palco) -> void:
	jogo = palco
	position = Vector3(245, 0, 0)
	ceu.shader = preload("res://materiais/guanabara.gdshader")
	ceu.set_shader_parameter("panorama", preload("res://arte/guanabara.png"))
	var fundo := QuadMesh.new()
	fundo.size = Vector2(4800, 3200)
	Forma.modelo(self, fundo, ceu, Vector3(0, 0, -1450))
	fachada.shader = preload("res://materiais/fachada.gdshader")
	var museu := preload("res://cinema/museu.glb").instantiate()
	add_child(museu)
	for peca in museu.find_children("*", "MeshInstance3D", true, false):
		peca.material_override = fachada
		peca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var reflexo := museu.duplicate() as Node3D
	add_child(reflexo)
	reflexo.scale.y = -1.0
	jogo.direcao._letreiro(
		self, "M U S E U", Vector3(0, 8.57, 7.27), 1.03, Color("ffdb8d"), preload("res://fontes/cinzel.res")
	)
	agua.shader = preload("res://materiais/mare.gdshader")
	var plano := PlaneMesh.new()
	plano.size = Vector2(3500, 3300)
	Forma.modelo(self, plano, agua, Vector3(0, 0, 20))
	var silhueta := Forma.material("493d3a")
	silhueta.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	silhueta.cull_mode = BaseMaterial3D.CULL_DISABLED
	var bando := Forma.modelo(self, gaivotas, silhueta, Vector3(-14, 22, -16))
	bando.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lampioes)
	for s in [-1, 1]:
		for i in 5:
			var p := Vector3(s * (9.4 + 5.6 * i), 5.68, 14.18)
			Forma.halo(lampioes, p, Vector2.ONE * 6.8, Color("ff982997"))
			Forma.halo(lampioes, p, Vector2.ONE * 2.0, Color("ffe8a49f"))
		Forma.halo(lampioes, Vector3(s * 4.5, 6.6, 6.97), Vector2(2.5, 8.7), Color("ff9b3156"))
	Forma.halo(lampioes, Vector3(0, 26.81, -0.64), Vector2.ONE * 11.0, Color("ffb94a8d"))
	Forma.halo(lampioes, Vector3(0, 11.53, 7.1), Vector2.ONE * 13.0, Color("f5932725"))
	Forma.halo(lampioes, Vector3(0.55, 11.53, 6.67), Vector2.ONE * 1.65, Color("ffecaf90"))


func _voo(t: float) -> void:
	if gaivotas.get_surface_count():
		gaivotas.clear_surfaces()
	if t >= 9.0:
		return
	gaivotas.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		var fase := 2.47 * i
		var centro := Vector3(-8.85 * t + i * 1.82, 1.4 * sin(fase) + 1.24 * t, -2.12 * i + 3.15 * t)
		var ritmo := 10.73 * t + fase
		var bater := smoothstep(-0.33, 0.45, sin(2.31 * t + fase))
		centro.y += 0.36 * sin(1.54 * t + fase) - 0.072 * cos(ritmo) * bater
		for lado in [-1.0, 1.0]:
			var base := Vector3(lado * 0.56, 0.18 + 0.28 * bater * cos(ritmo), 0.39 * lado)
			var ponta := base + Vector3(0.69 * lado + 0.14, -0.12 + 0.44 * bater * cos(ritmo - 0.73), 0.39 * lado)
			var dobra := base + Vector3(0.04, -0.14, 0.02)
			for p in [Vector3.DOWN * 0.07, base, dobra, base, ponta, dobra]:
				gaivotas.surface_add_vertex(centro + p)
	gaivotas.surface_end()


func rodar(t: float, dia: bool) -> void:
	lampioes.visible = not dia
	_voo(t if dia else 9.0)
	ceu.set_shader_parameter("claridade", smoothstep(1.9, 4.0, t))
	for material in [ceu, fachada, agua]:
		material.set_shader_parameter("dia", float(dia))
	agua.set_shader_parameter("tempo", t)
	var cam: Vector3
	var alvo: Vector3
	var lente: float
	if dia:
		var u := 1.0 - pow(1.0 - clampf(t / 6.0, 0.0, 1.0), 2.0)
		cam = Vector3(-12, 7.6, 88).lerp(Vector3(-32, 10.5, 104), u)
		alvo = Vector3(0, 13, 0).lerp(Vector3(-16, 11, 0), u)
		lente = 34.0
	elif t < 6.0:
		var u := t / 6.0
		cam = Vector3(27, 4.8, 114).lerp(Vector3(10, 8, 93), u)
		alvo = Vector3(0, lerpf(-23.8, 12.6, smoothstep(0.32, 4.32, t)), 0)
		lente = 34.0 - u * 1.9
	else:
		var u := (t - 6.0) / 3.54
		cam = Vector3(-4, 4.5, 35).lerp(Vector3(0, 9.1, 23.2), u)
		alvo = Vector3(0, 10.15 + u * 0.26, 6.3)
		lente = 35.0 - u * 5.8
	ceu.set_shader_parameter(
		"giro", atan2(cam.x - alvo.x, cam.z - alvo.z) + 0.087 * (cam.x / 27.0) + (0.080 if dia else -0.042)
	)
	jogo._camera(position + cam, position + alvo, lente)
