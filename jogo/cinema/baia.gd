extends Node3D

const Forma = preload("res://geometria/formas.gd")
var jogo
var ceu := ShaderMaterial.new()
var fachada := ShaderMaterial.new()
var agua := ShaderMaterial.new()
var lampioes := Node3D.new()
var abertura := Node3D.new()


func montar(palco) -> void:
	jogo = palco
	position = Vector3(245, 0, 0)
	add_child(abertura)
	ceu.shader = preload("res://materiais/guanabara.gdshader")
	ceu.set_shader_parameter("panorama", preload("res://arte/guanabara.png"))
	var fundo := QuadMesh.new()
	fundo.size = Vector2(4800, 3200)
	Forma.modelo(abertura, fundo, ceu, Vector3(0, 0, -1450))
	fachada.shader = preload("res://materiais/fachada.gdshader")
	var museu := preload("res://cinema/museu.glb").instantiate()
	add_child(museu)
	for peca in museu.find_children("*", "MeshInstance3D", true, false):
		peca.material_override = fachada
		peca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var reflexo := museu.duplicate() as Node3D
	abertura.add_child(reflexo)
	reflexo.scale.y = -1.0
	jogo.direcao._letreiro(
		self, "M U S E U", Vector3(0, 8.57, 7.27), 1.03, Color("ffdb8d"), preload("res://fontes/cinzel.res")
	)
	agua.shader = preload("res://materiais/mare.gdshader")
	var plano := PlaneMesh.new()
	plano.size = Vector2(3500, 3300)
	Forma.modelo(abertura, plano, agua, Vector3(0, 0, 20))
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


func rodar(t: float) -> void:
	abertura.show()
	agua.set_shader_parameter("tempo", t)
	var cam: Vector3
	var alvo: Vector3
	var lente: float
	if t < 6.0:
		var u := t / 6.0
		cam = Vector3(27, 4.8, 114).lerp(Vector3(10, 8, 93), u)
		alvo = Vector3(0, lerpf(-23.8, 12.6, smoothstep(0.32, 4.32, t)), 0)
		lente = 34.0 - u * 1.9
	else:
		var u := (t - 6.0) / 3.54
		cam = Vector3(-4, 4.5, 35).lerp(Vector3(0, 9.1, 23.2), u)
		alvo = Vector3(0, 10.15 + u * 0.26, 6.3)
		lente = 35.0 - u * 5.8
	ceu.set_shader_parameter("giro", atan2(cam.x - alvo.x, cam.z - alvo.z) + 0.087 * (cam.x / 27.0) - 0.042)
	jogo._camera(position + cam, position + alvo, lente)
