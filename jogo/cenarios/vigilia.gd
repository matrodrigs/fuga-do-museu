extends "res://cenarios/ala.gd"


func _decorar() -> void:
	var piso := _piso(preload("res://materiais/piso.gdshader"))
	var grade: Vector3 = Mapa.POSICOES.D
	piso.set_shader_parameter("duto", Vector3(grade.x, grade.z, 0.545))
	piso.set_shader_parameter("poco", Ponte.RAIO)
	piso.set_shader_parameter("jade", Color("36223c"))
	piso.set_shader_parameter("pedra", Color("af8173"))
	var veludo := Forma.material("a12935", 0.07, 0.62)
	Forma.cordao(self, [Vector3(-4.156, 0, -0.887), Vector3(-3.147, 0, -1.565)], latao, ouro, veludo)
	Forma.cordao(self, [Vector3(-2.31, 0, 1.933), Vector3(-2.31, 0, 3.175)], latao, ouro, veludo)
	Forma.luz(self, Vector3(-2.0, 2.39, -3.68), Color("ff995a"), 1.32, 4.84)
	Forma.luz(self, Vector3(3.38, 1.9, -3.51), Color("ffb47d"), 0.96, 4.15)
