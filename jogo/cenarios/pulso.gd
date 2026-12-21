extends MeshInstance3D

var duracao: float
var luz := ShaderMaterial.new()


func _init(chave: String, canal: PackedVector3Array) -> void:
	name = "Pulso" + chave
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	hide()
	var curva := Curve3D.new()
	curva.bake_interval = 0.093
	for i in canal.size():
		var antes := canal[maxi(0, i - 1)]
		var depois := canal[mini(canal.size() - 1, i + 1)]
		var direcao := antes.direction_to(depois)
		var entrada := -direcao * minf(0.6, 0.32 * antes.distance_to(canal[i]))
		var saida := direcao * minf(0.6, 0.32 * depois.distance_to(canal[i]))
		curva.add_point(canal[i], entrada, saida)
	var pontos := curva.get_baked_points()
	var distancia := curva.get_baked_length()
	var faixa := SurfaceTool.new()
	faixa.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var trecho := 0.0
	for i in pontos.size():
		var a := pontos[maxi(0, i - 1)]
		var b := pontos[mini(pontos.size() - 1, i + 1)]
		var lateral := a.direction_to(b).cross(Vector3.UP)
		trecho += a.distance_to(pontos[i])
		for s: float in [-1.0, 1.0]:
			faixa.set_uv(Vector2(trecho / distancia, s))
			faixa.add_vertex(pontos[i] + Vector3.UP * 0.026 + lateral * (0.154 * s))
	mesh = faixa.commit()
	duracao = minf(0.367, 0.139 + 0.021 * distancia)
	luz.shader = preload("res://materiais/pulso.gdshader")
	luz.set_shader_parameter("duracao", duracao)
	material_override = luz


func propagar(t: float, cor: Color) -> void:
	visible = t > 0.0 and t < duracao + 0.31
	if visible:
		luz.set_shader_parameter("tempo", t)
		luz.set_shader_parameter("cor", cor)
