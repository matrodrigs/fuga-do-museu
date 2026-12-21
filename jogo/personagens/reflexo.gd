extends MeshInstance3D

const Mapa = preload("res://logica/mapa.gd")

var material := ShaderMaterial.new()
var pontos := PackedVector3Array()


func _init() -> void:
	name = "Reflexo"
	top_level = true
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	var plano := PlaneMesh.new()
	plano.size = Vector2(3.32, 3.94)
	mesh = plano
	material.shader = preload("res://materiais/reflexo.gdshader")
	material.render_priority = -12
	material_override = material
	pontos.resize(12)


func preparar(mapa: Mapa, farda: bool) -> void:
	material.set_shader_parameter("farda", farda)
	material.set_shader_parameter("poco", Mapa.RAIO_PONTE if mapa.ponte else 0.0)
	var tapete := Mapa.PASSADEIRA
	var faixa := Vector2(tapete.position.x, tapete.end.x) if mapa.nivel == Mapa.TROCA else Vector2.ZERO
	material.set_shader_parameter("tapete", faixa)
	material.set_shader_parameter("polimento", 0.63 if mapa.nivel == Mapa.ECOS else 1.0)


func projetar(ator, camera: Camera3D) -> void:
	var base: Vector3 = ator.global_position
	visible = ator.visible and base.y > -0.16
	if not visible:
		return
	global_position = Vector3(base.x, 0.012, base.z + 0.733)
	var olho := camera.global_position
	ator.pontos_do_reflexo(pontos)
	for i in pontos.size():
		var p := pontos[i]
		var altura := maxf(p.y, 0.0)
		var reflexo := p.lerp(olho, altura / maxf(0.1, olho.y + altura))
		pontos[i] = Vector3(reflexo.x, reflexo.z, altura)
	material.set_shader_parameter("pontos", pontos)
	material.set_shader_parameter("presenca", smoothstep(-0.16, -0.014, base.y))
