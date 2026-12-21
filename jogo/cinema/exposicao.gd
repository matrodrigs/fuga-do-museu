extends Node3D

const Forma = preload("res://geometria/formas.gd")
const Broche = preload("res://cenarios/broche.gd")
const Folha = preload("res://cinema/folha.gd")
const CINZEL = preload("res://fontes/cinzel.res")
const JOST = preload("res://fontes/jost.res")
const ALLURA = preload("res://fontes/allura.res")
const PARECER := Vector3(0.412, 0.148, 0.012)
const PLACA := Vector3(0, -0.23, 0.077)
const VITRINE := Vector3(4, 0, 0)
const MARFIM := Color("ffe5a9")
const TINTA := Color("502619")

var direcao
var broche := Broche.new()
var sol := SpotLight3D.new()
var veludo := Forma.material("053037", 0.16, 0.9)
var esmalte := Forma.material("082226", 0.37, 0.31)
var ouro := Forma.material("edb962", 0.56, 0.26, 0.16)
var bronze := Forma.material("975124", 0.64, 0.38, 0.1)
var vidro := ShaderMaterial.new()


func montar(palco) -> void:
	hide()
	position = Vector3(42, 0, 0)
	direcao = palco.direcao
	vidro.shader = preload("res://materiais/vidraca.gdshader")
	vidro.render_priority = 4
	_arquivo()
	_vitrine()
	Forma.agrupar(self)
	add_child(sol)
	sol.spot_angle = 27.0
	sol.light_color = Color("ffdaa4")
	sol.spot_range = 5.1
	sol.spot_attenuation = 0.56
	sol.shadow_enabled = true
	sol.shadow_bias = 0.024
	sol.shadow_normal_bias = 0.4


func _aro(no: Node3D, raio: float, largura: float, z: float, mat: Material) -> void:
	var aro := TorusMesh.new()
	aro.inner_radius = raio - largura
	aro.outer_radius = raio + largura
	aro.rings = 128
	aro.ring_segments = 8
	Forma.modelo(no, aro, mat, Vector3.BACK * z).rotation.x = PI * 0.5


func _medalha(no: Node3D, raio: float, z: float, mat: Material) -> void:
	var d := Forma.disco(no, 0, raio, 0.018, mat, 96)
	d.rotation.x = PI * 0.5
	d.position.z = z


func _friso(no: Node3D, w: float, h: float, z: float, esp: float, mat: Material) -> void:
	for sinal in [-1.0, 1.0]:
		Forma.caixa(no, Vector3(sinal * w, 0, z), Vector3(esp, 2 * h - esp, esp), mat)
		Forma.caixa(no, Vector3(0, sinal * h, z), Vector3(2 * w + esp, esp, esp), mat)


func _vidraca(no: Node3D) -> void:
	var painel := QuadMesh.new()
	painel.size = Vector2(4, 3)
	var frente := Forma.modelo(no, painel, vidro, Vector3.BACK * 0.19)
	frente.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _arquivo() -> void:
	var arquivo := Forma.grupo(self, "Registro", Vector3.ZERO)
	_vidraca(arquivo)
	Forma.caixa(arquivo, Vector3(0, 0, -0.059), Vector3(4, 3, 0.08), veludo)
	var projeto := Forma.grupo(arquivo, "Passe-partout", Vector3(-0.32, 0.255, 0))
	Forma.caixa(projeto, Vector3.ZERO, Vector3(0.802, 0.918, 0.043), esmalte)
	_friso(projeto, 0.402, 0.46, 0.033, 0.031, bronze)
	_friso(projeto, 0.386, 0.445, 0.043, 0.009, ouro)
	_friso(projeto, 0.357, 0.418, 0.022, 0.003, ouro)
	var folha := Folha.new()
	projeto.add_child(folha)
	folha.montar()
	folha.repousar()
	folha.rotation.x = PI * 0.5
	folha.position = Vector3.BACK * 0.023
	for i in [-1.0, 1.0]:
		for j in [-1.0, 1.0]:
			Forma.haste(
				projeto, Vector3(0.35 * i, 0.384 * j, 0.029), Vector3(0.322 * i, 0.413 * j, 0.029), 0.016, ouro
			)
	var ficha := Forma.grupo(arquivo, "Parecer", PARECER)
	var cartao := Forma.material("ceb190", 0.0, 0.89)
	Forma.caixa(ficha, Vector3.ZERO, Vector3(0.49, 0.332, 0.109), esmalte)
	Forma.caixa(ficha, Vector3.BACK * 0.056, Vector3(0.519, 0.358, 0.012), ouro)
	Forma.caixa(ficha, Vector3.BACK * 0.071, Vector3(0.505, 0.343, 0.01), cartao)
	_friso(ficha, 0.234, 0.153, 0.076, 0.002, bronze)
	direcao._letreiro(ficha, "P A R E C E R", Vector3(0, 0.105, 0.078), 0.019, TINTA, JOST)
	direcao._letreiro(ficha, "Autoria confirmada", Vector3(0, 0.044, 0.078), 0.035, TINTA, CINZEL)
	direcao._letreiro(ficha, "Inspetora Vieira", Vector3(-0.025, -0.047, 0.078), 0.049, TINTA, ALLURA)
	for i in [-1.0, 1.0]:
		Forma.caixa(ficha, Vector3(0.145 * i, 0.104, 0.077), Vector3(0.09, 0.0015, 0.001), bronze)
		Forma.caixa(ficha, Vector3(0.099 * i, 0.104, 0.077), Vector3(0.005, 0.005, 0.001), bronze).rotation.z = (
			PI * 0.25
		)
	_lacre(ficha)
	for j in range(-5, 6):
		Forma.haste(
			arquivo,
			Vector3(PARECER.x + j * 0.009, 0.27, 0),
			Vector3(PARECER.x + j * 0.069, 0.74 - absi(j) * 0.029, 0),
			0.009,
			bronze
		)
	Forma.luz(arquivo, Vector3(0.95, 0.1, 0.69), Color("f9eece"), 0.202, 1.86)


func _lacre(ficha: Node3D) -> void:
	var selo := Forma.grupo(ficha, "Lacre", Vector3(0.17, -0.114, 0.085))
	var cera := Forma.material("781326", 0.16, 0.29)
	var fita := Forma.material("931f29", 0.15, 0.75)
	for i in [-1.0, 1.0]:
		var f := Forma.grupo(selo, "Fita", Vector3.FORWARD * (0.003 + i * 0.00177))
		f.rotation.z = 0.15 + i * 0.264
		Forma.caixa(f, Vector3(0, -0.052, 0), Vector3(0.035, 0.105, 0.003), fita)
		for j in [-1.0, 1.0]:
			Forma.caixa(f, Vector3(j * 0.013, -0.052, 0.0015), Vector3(0.0017, 0.105, 0.001), bronze)
	_medalha(selo, 0.053, 0, cera)
	_aro(selo, 0.049, 0.007, 0.007, cera)
	_aro(selo, 0.036, 0.001, 0.01, ouro)
	_aro(selo, 0.04, 0.001, 0.01, ouro)
	for i in 8:
		var a := i * PI * 0.25
		var d := Vector3(cos(a), sin(a), 0)
		var z := Vector3.BACK * 0.011
		for j in [-1, 1]:
			var p := d.rotated(Vector3.BACK, PI * 0.125 * j)
			Forma.haste(selo, d * (0.031 if i % 2 == 0 else 0.022) + z, p * 0.009 + z, 0.0019, ouro)
	Forma.esfera(selo, Vector3.BACK * 0.01, 0.004, ouro)


func _gravar(placa: Node3D, frase: String, y: float, tam: float, fonte: Font) -> void:
	var letra: Label3D = direcao._letreiro(placa, frase, Vector3(0, y, 0.039), tam, MARFIM, fonte)
	letra.render_priority = 1
	var relevo := letra.duplicate() as Label3D
	placa.add_child(relevo)
	relevo.modulate = Color("9f5115")
	relevo.position += Vector3(0.0005, -0.0012, -0.0018)
	relevo.render_priority = 0


func _vitrine() -> void:
	var vitrine := Forma.grupo(self, "A Lua", VITRINE)
	_vidraca(vitrine)
	Forma.caixa(vitrine, Vector3(0, 0, -0.124), Vector3(4, 3, 0.055), veludo)
	var ninho := Forma.grupo(vitrine, "Ouro e pérolas", Vector3(0, 0.179, 0))
	for i in 64:
		var a := TAU * i / 64.0
		var d := Vector3(cos(a), sin(a), 0)
		var z := Vector3.FORWARD * 0.084
		Forma.haste(
			ninho, d * 0.203 + z, d * (0.399 if i % 4 == 0 else 0.332) + z, 0.008 if i % 4 == 0 else 0.003, bronze
		)
		if i % 4 == 0:
			Forma.caixa(ninho, d * 0.402 + z, Vector3(0.0168, 0.0168, 0.009), ouro).rotation.z = a + PI * 0.25
		if i % 4 == 2:
			Forma.esfera(ninho, d * 0.368 + z, 0.006, ouro)
	_medalha(ninho, 0.219, -0.035, bronze)
	_medalha(ninho, 0.208, -0.018, esmalte)
	_aro(ninho, 0.212, 0.005, -0.026, ouro)
	_aro(ninho, 0.194, 0.0018, -0.01, ouro)
	_aro(ninho, 0.314, 0.005, -0.069, ouro)
	_aro(ninho, 0.298, 0.0016, -0.069, bronze)
	_aro(ninho, 0.431, 0.003, -0.071, bronze)
	ninho.add_child(broche)
	broche.scale = Vector3.ONE * 0.401
	broche.position = Vector3(-0.003, 0, 0.034)
	broche.rotation.x = PI
	_placa(vitrine)
	_arandelas(vitrine)


func _placa(vitrine: Node3D) -> void:
	var placa := Forma.grupo(vitrine, "A ourives", PLACA)
	Forma.caixa(placa, Vector3.ZERO, Vector3(1.024, 0.322, 0.054), bronze)
	Forma.caixa(placa, Vector3.BACK * 0.028, Vector3(1.008, 0.302, 0.015), esmalte)
	_friso(placa, 0.508, 0.156, 0.03, 0.01, ouro)
	_friso(placa, 0.49, 0.139, 0.036, 0.002, ouro)
	for i in [-1.0, 1.0]:
		Forma.esfera(placa, Vector3(0.449 * i, 0, 0.036), 0.012, ouro)
		Forma.caixa(placa, Vector3(0.449 * i, 0, 0.0472), Vector3(0.014, 0.0019, 0.0019), bronze).rotation.z = (
			PI * 0.27
		)
		for j in [-1.0, 1.0]:
			var q := Vector3(0.448 * i, 0.096 * j, 0.036)
			Forma.haste(placa, q + Vector3(0.042 * i, 0, 0), q + Vector3(0, 0.043 * j, 0), 0.003, ouro)
			Forma.caixa(placa, q + Vector3(0.027 * i, 0.027 * j, 0), Vector3(0.008, 0.008, 0.003), ouro).rotation.z = (
				PI * 0.25
			)
		Forma.caixa(placa, Vector3(0.182 * i, 0.081, 0.036), Vector3(0.109, 0.002, 0.002), ouro)
		Forma.caixa(placa, Vector3(0.127 * i, 0.081, 0.036), Vector3(0.009, 0.009, 0.002), ouro).rotation.z = (
			PI * 0.25
		)
	_gravar(placa, "A    L U A", 0.081, 0.044, CINZEL)
	_gravar(placa, "Helena Duarte", 0, 0.091, CINZEL)
	_gravar(placa, "O U R I V E S", -0.088, 0.033, JOST)


func _arandelas(vitrine: Node3D) -> void:
	var opala := Forma.material("ffdaa1", 0.1, 0.33, 0.913)
	for i in [-1.0, 1.0]:
		for j in 3:
			Forma.caixa(
				vitrine,
				Vector3((0.574 + j * 0.021) * i, 0, -0.048),
				Vector3(0.008 if j != 1 else 0.019, 2, 0.024),
				bronze
			)
		var x: float = i * 0.793
		Forma.caixa(vitrine, Vector3(x, 0, -0.002), Vector3(0.12, 2, 0.08), ouro)
		Forma.caixa(vitrine, Vector3(x, 0, 0.048), Vector3(0.086, 2, 0.057), opala)
		for j in [-1.0, 1.0]:
			Forma.caixa(vitrine, Vector3(x + 0.023 * j, 0, 0.08), Vector3(0.007, 2, 0.016), ouro)
			for k in [-1.0, 1.0]:
				var b := Vector3(x + 0.051 * k, 0.364 * j, 0.092)
				Forma.haste(vitrine, b, Vector3(x, 0.314 * j, 0.092), 0.009, bronze)
				Forma.haste(vitrine, b + Vector3.UP * j * 0.021, Vector3(x, 0.335 * j, 0.092), 0.004, bronze)
			Forma.caixa(vitrine, Vector3(x, 0.3 * j, 0.092), Vector3(0.012, 0.012, 0.009), bronze).rotation.z = (
				PI * 0.25
			)
		Forma.halo(vitrine, Vector3(x, 0, 0.088), Vector2(0.672, 2.6), Color(1, 0.62, 0.21, 0.39))
	Forma.luz(vitrine, Vector3(-0.642, 0.223, 0.41), Color("ffc17a"), 0.48, 1.41)


func rodar(t: float) -> void:
	if t < 4.0:
		var u := 1.0 - pow(1.0 - t / 4.0, 1.84)
		vidro.set_shader_parameter("luz", -0.97 + 1.84 * t / 4.0)
		var alvo := Vector3(-0.31 + 0.381 * u, 0.31 - 0.142 * u, 0.033)
		var olho := alvo + Vector3(0.387 + u * 0.024, 0.14 - u * 0.16, 1.101 + 0.59 * u)
		var foco := Vector3(-0.32, 0.318, 0.023).lerp(PARECER + Vector3.BACK * 0.078, smoothstep(0.954, 2.12, t))
		sol.position = Vector3(-0.666 + u * 0.49, 0.715, 1.26)
		sol.look_at(to_global(Vector3(-0.392 + u * 0.462, 0.19, 0)))
		sol.light_energy = 0.943
		direcao.poeira.position = to_global(alvo + Vector3.BACK * 0.13)
		direcao._tomada(to_global(olho), to_global(alvo), 30.0, to_global(foco), 3.6, 1.0, 0.34, 0.92)
	else:
		var u := 1.0 - pow(clampf((9.0 - t) / 5.0, 0.0, 1.0), 1.37)
		vidro.set_shader_parameter("luz", -0.92 + 1.92 * u)
		var alvo := VITRINE + Vector3(0.022 * (1.0 - u), -0.246 * (1.0 - u), 0.07)
		var olho := alvo + Vector3(0.527 * (1.0 - u), 0.032 * (1.0 - u), 1.397 + 1.367 * u)
		var foco := to_global(VITRINE + PLACA + Vector3.BACK * 0.039).lerp(
			broche.global_position, smoothstep(5.35, 6.92, t)
		)
		sol.position = VITRINE + Vector3(-1.07 + u * 1.932, 0.739, 1.216)
		sol.look_at(to_global(alvo))
		sol.light_energy = 1.88
		direcao.poeira.position = to_global(alvo + Vector3.BACK * 0.144)
		direcao._tomada(to_global(olho), to_global(alvo), 24.7, foco, 2.62, 1.0, 0.37, 0.921)
		direcao.brilhar(broche, 0.816 * exp(-pow((t - 7.96) / 0.197, 2)), broche.brilho * Vector3(1, -1, -1))
