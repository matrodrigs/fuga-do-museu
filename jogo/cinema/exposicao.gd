extends Node3D

const Forma = preload("res://geometria/formas.gd")
const Folha = preload("res://cinema/folha.gd")
const Vitrine = preload("res://cenarios/vitrine.gd")

var direcao
var sol := SpotLight3D.new()


func montar(palco) -> void:
	hide()
	direcao = palco.direcao
	global_transform = palco.sala.vitrine.global_transform
	var folha := Folha.new()
	add_child(folha)
	folha.montar()
	folha.repousar()
	folha.basis = Basis(Vector3.BACK, -0.058) * Basis(Vector3.RIGHT, PI * 0.5)
	folha.position = Vitrine.LENTE
	var latao: Material = palco.sala.vitrine.bronze
	var ouro: Material = palco.sala.vitrine.friso
	Forma.caixa(self, Vitrine.LENTE + Vector3(0, 0.418, 0.004), Vector3(0.084, 0.061, 0.011), latao)
	Forma.caixa(self, Vitrine.LENTE + Vector3(0, 0.422, 0.012), Vector3(0.059, 0.053, 0.008), ouro)
	Forma.esfera(self, Vitrine.LENTE + Vector3(0, 0.432, 0.016), 0.009, latao)
	add_child(sol)
	sol.spot_angle = 29.0
	sol.light_color = Color("ffdaa4")
	sol.spot_range = 4.2
	sol.spot_attenuation = 0.56
	sol.shadow_enabled = true
	sol.shadow_bias = 0.024


func rodar(t: float) -> void:
	var u := smoothstep(-0.105, 2.51, t)
	var alvo := Vector3(0.146 - 0.126 * u, 1.193 + 0.417 * u, 0.27)
	var olho := Vector3(-2.357 + 2.177 * u, 1.791 - 0.236 * u, 6.19 - 3.266 * u)
	sol.position = Vector3(-0.56 + u * 0.69, 2.86 - 0.39 * u, 1.98)
	sol.look_at(to_global(Vitrine.LENTE))
	sol.light_energy = 0.63 - 0.21 * u
	var foco := to_global(Vitrine.LENTE)
	direcao.poeira.position = foco + Vector3.BACK * 0.42
	direcao._tomada(to_global(olho), to_global(alvo), 31.4, foco, 2.65, 1.0, 0.23, 0.916)
