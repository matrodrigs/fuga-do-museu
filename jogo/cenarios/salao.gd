extends "res://cenarios/ala.gd"

var madeira := Forma.material("5c2524", 0.16, 0.42)
var laca := Forma.material("130f1a", 0.36, 0.24)
var rubi := Forma.material("8c1d32", 0.08, 0.84)
var marfim := Forma.material("f6deba", 0.06, 0.34, 0.12)
var bronze := Forma.material("8c512b", 0.44, 0.38)
var tubos := Forma.material("e9bd82", 0.65, 0.23, 0.093)
var cortina := Malha.new()
var bordado := Malha.new()


func _decorar() -> void:
	esmalte = Forma.material("381a25", 0.28, 0.42)
	_piso(preload("res://materiais/parque.gdshader"))
	Forma.caixa(self, Vector3(0, 1.95, -4.987), Vector3(17.46, 4.2, 0.25), laca)
	for y in [0.108, 0.413, 0.566, 2.88]:
		Forma.caixa(self, Vector3(0, y, -4.796), Vector3(17.32, 0.058, 0.158), latao)
	for s: float in [-1.0, 1.0]:
		_orgao(s)
		for x in [1.62, 3.076, 6.927, 8.076]:
			_pano(s * x, 0.549)
		_sanefa(s * 4.964, 2.119)
		_luminarias(s)
	_sanefa(0.0, 1.83, 0.646)
	_piano()
	_harpa()
	_plateia()
	cortina.costurar(self, Forma.policromia(0.03, 0.86))
	bordado.costurar(self, relevo)
	cortina = null
	bordado = null


func _orgao(s: float) -> void:
	var palco := Forma.grupo(self, "Órgão", Vector3(s * 4.98, 0, -4.592))
	for item in [
		[0.215, 4.284, 0.418, 0.626, madeira],
		[0.052, 4.305, 0.082, 0.681, latao],
		[0.382, 4.305, 0.029, 0.657, ouro],
		[0.464, 4.342, 0.051, 0.713, bronze],
		[0.508, 4.349, 0.038, 0.741, latao]
	]:
		Forma.caixa(palco, Vector3.UP * item[0], Vector3(item[1], item[2], item[3]), item[4])
	for j in range(-11, 12):
		var x := j * 0.15
		var h := 1.316 + 1.043 * pow(1.0 - absf(x) / 1.811, 1.45) + 0.318 * cos(4.158 * x)
		var p := Forma.grupo(palco, "Tubo", Vector3(x, 0.53, 0.019))
		Forma.disco(p, h * 0.5, 0.067, h, tubos if j % 2 == 0 else latao, 12)
		for y in [0.218, 0.361, h - 0.083]:
			Forma.disco(p, y, 0.074, 0.028, ouro, 12)
		Forma.disco(p, h, 0.061, 0.014, sombra, 12)
		Forma.caixa(p, Vector3(0.0, 0.281, 0.064), Vector3(0.073, 0.081, 0.009), laca)
		Forma.caixa(p, Vector3(0.0, 0.339, 0.068), Vector3(0.078, 0.024, 0.027), ouro)
	for i in 3:
		Forma.caixa(palco, Vector3(0, 0.91 + i * 0.057, 0.142), Vector3(3.697, 0.016, 0.041), bronze)
	Forma.luz(self, Vector3(s * 4.98, 0.99, -3.88), Color("ffba5a"), 1.452, 3.071)


func _pano(x: float, largura: float) -> void:
	var base := cortina.pontos.size()
	var tom := Color("a81e38")
	var n := 56
	for i in 18:
		var u := i / 17.0
		var y := u * 3.83
		var cinto := cosh((u - 0.336) * 9.0)
		var r := largura * (0.961 - 0.545 / cinto + 0.237 * u)
		var centro := Vector3(x + signf(x) * 0.094 / cinto, y, -4.439 + 0.098 / cinto)
		var k := cortina.pontos.size()
		cortina.anel(centro, Vector3.RIGHT * r, Vector3.BACK * 0.276, n, tom)
		for j in n:
			var a := TAU * j / n
			var onda := cos(14.0 * a - u * 0.719)
			cortina.pontos[k + j].z += 0.083 * onda
			cortina.cores[k + j] = tom.darkened(0.29 - 0.215 * onda)
		if i == 6:
			for faixa in 3:
				var linha := []
				for j in 25:
					var a := PI * j / 24.0
					linha.append(centro + Vector3(r * 1.14 * cos(a), 0.06 * faixa - 0.14 * sin(a), 0.379 * sin(a)))
				bordado.fio(Color("f9be55"), linha, 0.025, 5)
			var p := centro + Vector3(signf(x) * r * 0.66, -0.061, 0.302)
			bordado.fio(Color("bf8836"), [p, p - Vector3.UP * 0.339], 0.021, 6)
			bordado.oval(Color("edb456"), p - Vector3.UP * 0.35, Vector3(0.056, 0.08, 0.056))
			bordado.oval(Color("d99a44"), p - Vector3.UP * 0.493, Vector3(0.066, 0.121, 0.061))
	cortina.fechar(base, n)


func _sanefa(x: float, largura: float, altura := 0.0) -> void:
	var base := cortina.pontos.size()
	var n := 88
	var ouro_velho := Color("d59e51")
	for i in 15:
		var u := i / 14.0
		var k := cortina.pontos.size()
		var h := 3.12 + altura + u * 1.043
		cortina.anel(Vector3(x, h, -4.112), Vector3.RIGHT * largura, Vector3.BACK * 0.126, n, Color.WHITE)
		for j in n:
			var angulo := TAU * j / n
			var onda := cos(7.0 * PI * u + 0.872 * cos(6.0 * angulo))
			var v := cortina.pontos[k + j]
			v.y -= (1.0 - u) * 0.773 * absf(cos(angulo))
			v.z += onda * 0.063
			cortina.pontos[k + j] = v
			cortina.cores[k + j] = Color("a42438").darkened(0.22 - 0.198 * onda)
	var curva := []
	for j in 41:
		var a := PI * j / 40.0
		var p := Vector3(x + cos(a) * largura, 3.13 + altura - 0.781 * sin(a), -4.078 + 0.161 * sin(a))
		curva.append(p)
		bordado.fio(ouro_velho, [p, p - Vector3.UP * 0.077], 0.009, 4)
	bordado.fio(ouro_velho, curva, 0.021, 7)
	cortina.fechar(base, n)


func _luminarias(s: float) -> void:
	for x in [2.372, 7.829]:
		_arandela(Vector3(s * x, 1.935, -4.07), 1.119)
		Forma.haste(self, Vector3(s * x, 1.894, -4.07), Vector3(s * x, 1.649, -4.62), 0.07, latao)
		Forma.luz(self, Vector3(s * x, 1.966, -3.646), Color("ffb962"), 1.342, 4.27)
	for i in 3:
		var base := Vector3(s * 8.272, 1.586, i * 3.01 - 2.66)
		if i != 1 or s < 0:
			Forma.caixa(self, base + Vector3(0.06 * s, -0.061, 0), Vector3(0.447, 0.092, 0.39), bronze)
			_arandela(base, 0.92)


func _caixa_piano(pai: Node3D, perfis: Array, material: Material) -> void:
	var contorno := PackedVector2Array(
		[
			Vector2(-0.438, -0.982),
			Vector2(-0.245, -1.002),
			Vector2(-0.041, -0.976),
			Vector2(0.112, -0.864),
			Vector2(0.211, -0.692),
			Vector2(0.267, -0.405),
			Vector2(0.311, -0.239),
			Vector2(0.437, -0.089),
			Vector2(0.642, 0.014),
			Vector2(0.738, 0.124),
			Vector2(0.768, 0.242),
			Vector2(0.768, 0.568),
			Vector2(-0.768, 0.568),
			Vector2(-0.768, -0.509),
			Vector2(-0.711, -0.769),
			Vector2(-0.64, -0.867),
			Vector2(-0.547, -0.935)
		]
	)
	var m := Malha.new()
	for faixa in perfis:
		for ponto in contorno:
			var v := Vector2(0.024, 0.199).lerp(ponto, faixa[1])
			m.pontos.append(Vector3(v.x, faixa[0], v.y))
			m.cores.append(Color.WHITE)
	m.fechar(0, contorno.size(), false)
	m.costurar(pai, material)


func _piano() -> void:
	var p := Forma.grupo(self, "Piano de cauda", Vector3(-2.613, 0, -2.788))
	p.rotation.y = 0.356
	p.scale *= 1.087
	Forma.sombra(p, Vector3(0, 0.007, 0.11), Vector2(2.641, 3.38), 0.834)
	for ponto in [Vector2(-0.667, 0.472), Vector2(0.667, 0.472), Vector2(-0.283, -0.805)]:
		var pe := Forma.grupo(p, "Pé", Vector3(ponto.x, 0.0, ponto.y))
		Forma.disco(pe, 0.063, 0.079, 0.121, latao, 10)
		Forma.caixa(pe, Vector3.UP * 0.354, Vector3(0.096, 0.541, 0.096), laca)
		Forma.caixa(pe, Vector3.UP * 0.561, Vector3(0.146, 0.173, 0.146), laca)
		Forma.caixa(pe, Vector3.UP * 0.475, Vector3(0.139, 0.026, 0.139), ouro)
	_caixa_piano(p, [[0.58, 0.001], [0.58, 1.0], [0.834, 1.0], [0.834, 0.908], [0.695, 0.908]], laca)
	_caixa_piano(p, [[0.682, 1.004], [0.705, 1.004]], latao)
	_caixa_piano(p, [[0.724, 0.967], [0.724, 0.001]], bronze)
	for i in range(-6, 7):
		var x := 0.094 * i
		var z := 0.203 + 0.982 * smoothstep(-0.584, -0.227, x) * (1.0 - smoothstep(-0.041, 0.359, x))
		Forma.haste(p, Vector3(x, 0.75, 0.413), Vector3(x - 0.04, 0.759, 0.336 - z), 0.009, ouro)
	for i in 3:
		Forma.haste(
			p, Vector3(-0.427 + i * 0.394, 0.79, 0.476), Vector3(-0.394 + i * 0.26, 0.789, -0.708), 0.036, ouro
		)
	var tampa := Forma.grupo(p, "Tampa", Vector3(-0.739, 0.843, 0.0))
	tampa.rotation.z = 0.557
	var tabua := Forma.grupo(tampa, "Laca", Vector3(0.739, 0.0, 0.0))
	_caixa_piano(tabua, [[0, 0.001], [0, 1.0], [0.028, 1.012], [0.057, 1.0], [0.058, 0.001]], laca)
	_caixa_piano(tabua, [[0.017, 1.014], [0.029, 1.014]], latao)
	_caixa_piano(tabua, [[0.06, 0.951], [0.06, 0.931]], latao)
	Forma.haste(p, Vector3(0.673, 0.769, 0.326), tampa.transform * Vector3(1.376, -0.028, 0.283), 0.027, latao)
	Forma.caixa(p, Vector3(0, 0.614, 0.663), Vector3(1.537, 0.089, 0.284), laca)
	Forma.caixa(p, Vector3(0, 0.656, 0.803), Vector3(1.536, 0.016, 0.017), latao)
	for i in 36:
		var x := (i - 17.5) * 0.0396
		Forma.caixa(p, Vector3(x, 0.68, 0.682), Vector3(0.0374, 0.043, 0.206), marfim)
		if i % 7 not in [2, 6] and i < 35:
			Forma.caixa(p, Vector3(x + 0.0198, 0.721, 0.64), Vector3(0.024, 0.046, 0.134), laca)
	for s: float in [-1.0, 1.0]:
		Forma.caixa(p, Vector3(0.746 * s, 0.705, 0.661), Vector3(0.057, 0.168, 0.269), laca)
		Forma.caixa(p, Vector3(0.078 * s, 0.332, 0.482), Vector3(0.05, 0.576, 0.052), laca)
		Forma.caixa(p, Vector3(0.056 * s, 0.062, 0.564), Vector3(0.054, 0.049, 0.187), ouro)
	var banco := Forma.grupo(p, "Banqueta", Vector3(0.022, 0, 1.217))
	Forma.sombra(banco, Vector3.UP * 0.011, Vector2(1.186, 0.786), 0.83)
	for s: float in [-1.0, 1.0]:
		Forma.caixa(banco, Vector3(0.289 * s, 0.199, 0), Vector3(0.082, 0.404, 0.303), laca)
	Forma.caixa(banco, Vector3(0, 0.397, 0), Vector3(0.792, 0.077, 0.391), latao)
	Forma.caixa(banco, Vector3(0, 0.471, 0), Vector3(0.785, 0.083, 0.398), rubi)
	for i in range(-2, 3):
		Forma.esfera(banco, Vector3(0.141 * i, 0.514, 0), 0.015, ouro)


func _harpa() -> void:
	var p := Forma.grupo(self, "Harpa", Vector3(6.629, 0, -3.035))
	p.rotation.y = -0.451
	p.scale *= 1.12
	Forma.sombra(p, Vector3.UP * 0.007, Vector2(2.09, 0.974), 0.87)
	for f in [[0.049, 0.852, 0.075, madeira], [0.118, 0.838, 0.066, latao], [0.171, 0.773, 0.061, laca]]:
		Forma.disco(p, f[0], f[1], f[2], f[3]).scale.z *= 0.44
	var coluna := Forma.grupo(p, "Coluna", Vector3(0.548, 0, 0))
	Forma.disco(coluna, 1.062, 0.071, 1.788, latao, 10)
	for h in [0.213, 0.286, 1.736, 1.826, 1.962]:
		Forma.disco(coluna, h, 0.118, 0.053, ouro, 10)
	Forma.esfera(coluna, Vector3.UP * 2.079, 0.082, ouro)
	var a := Vector3(-0.684, 1.431, 0)
	var b := Vector3(0.197, 0.38, 0)
	var c := Vector3(-0.364, 2.472, 0)
	var d := Vector3(-0.064, 1.44, 0)
	var e := Vector3(0.533, 1.928, 0)
	var m := Malha.new()
	var arco: Array = [a]
	var friso: Array = [a + Vector3.BACK * 0.081]
	for i in range(1, 25):
		var u := i / 24.0
		var ponto := a.bezier_interpolate(c, d, e, u)
		arco.append(ponto)
		friso.append(ponto + Vector3.BACK * 0.081)
		var fim := b.lerp(a, maxf(0, (b.x - ponto.x) / (b.x - a.x)))
		fim.x = ponto.x
		m.fio(Color("ffdf93") if i % 4 != 1 else Color("e44a36"), [ponto, fim], 0.0046, 4)
		m.oval(Color("9f5a27"), ponto + Vector3.BACK * 0.084, Vector3.ONE * 0.016, Vector3.ZERO, 6)
	m.fio(Color("ce9241"), arco, 0.089, 7, Vector3.BACK)
	m.fio(Color("fdce71"), friso, 0.012, 5)
	m.fio(Color("db9138"), [a, b, Vector3(0.566, 0.398, 0)], 0.111, 9)
	m.fio(Color("fdd773"), [a + Vector3.BACK * 0.11, b + Vector3.BACK * 0.106], 0.019, 5)
	m.costurar(p, relevo)
	Forma.caixa(p, Vector3(0.333, 0.297, 0), Vector3(0.517, 0.193, 0.315), madeira)


func _plateia() -> void:
	for s: float in [-1.0, 1.0]:
		_poltrona(Vector3(s * 7.274, 0, 3.311), PI - 0.584 * s)
		_poltrona(Vector3(s * 5.946, 0, 3.959), PI - 0.372 * s)
		_mesa(Vector3(s * 6.478, 0, 2.628))
		_mesa(Vector3(s * 4.737, 0, 4.211), 0.829)
		for i in 3:
			_poltrona(Vector3(s * (1.739 + i * 0.981), 0, 4.082), PI)
		_mesa(Vector3(s * 0.813, 0, 4.194))
		Forma.luz(self, Vector3(4.672 * s, 1.437, 3.952), Color("ff9f4c"), 1.14, 3.845)
		Forma.luz(self, Vector3(1.06 * s, 1.246, 4.135), Color("ffc265"), 0.691, 2.087)
		_balaustrada(s)
	_poltrona(Vector3(6.677, 0, -1.063), -0.803)
	_mesa(Vector3(5.8, 0, -0.196))
	_poltrona(Vector3(4.783, 0, -0.074), 1.418)
	_poltrona(Vector3(-7.478, 0, -2.191), 1.147)
	_mesa(Vector3(-7.637, 0, -0.793))
	_poltrona(Vector3(-7.331, 0, 1.277), 1.775)
	_cordao()
	Forma.luz(self, Vector3(5.8, 1.034, -0.196), Color("ffac58"), 0.724, 2.625)


func _poltrona(pos: Vector3, angulo: float) -> void:
	var p := Forma.grupo(self, "Poltrona", pos)
	p.rotation.y = angulo
	Forma.sombra(p, Vector3.UP * 0.009, Vector2(1.383, 1.285), 0.856)
	for s: float in [-1.0, 1.0]:
		for z in [-0.202, 0.196]:
			Forma.caixa(p, Vector3(s * 0.261, 0.138, z), Vector3(0.073, 0.271, 0.077), bronze)
		Forma.caixa(p, Vector3(s * 0.358, 0.397, 0), Vector3(0.13, 0.385, 0.684), madeira)
		Forma.esfera(p, Vector3(s * 0.353, 0.576, 0), 0.09, rubi).scale.z *= 4.09
		Forma.caixa(p, Vector3(s * 0.357, 0.528, 0), Vector3(0.148, 0.038, 0.697), latao)
	Forma.caixa(p, Vector3.UP * 0.256, Vector3(0.699, 0.12, 0.637), madeira)
	Forma.esfera(p, Vector3.UP * 0.373, 0.374, rubi).scale *= Vector3(1, 0.307, 0.954)
	Forma.caixa(p, Vector3(0, 0.564, -0.316), Vector3(0.69, 0.563, 0.142), madeira)
	Forma.esfera(p, Vector3(0, 0.792, -0.342), 0.41, madeira).scale *= Vector3(0.968, 0.551, 0.34)
	var filete: Array = []
	for j in 19:
		var a := PI * j / 18.0
		filete.append(Vector3(0.387 * cos(a), 0.761 + 0.235 * sin(a), -0.411))
	for i in range(-3, 4):
		var x := 0.109 * i
		Forma.haste(p, Vector3(x * 0.163, 0.355, -0.411), Vector3(x, 0.966 - x * x, -0.463), 0.012, latao)
	for i in range(1, filete.size()):
		Forma.haste(p, filete[i - 1], filete[i], 0.027, ouro)
	for i in range(-2, 3):
		var h := 0.603 - 0.014 * i * i
		var v := Vector3(i * 0.126, h, -0.276)
		var painel := Forma.esfera(p, v, 0.115, rubi)
		painel.scale *= Vector3(0.941, 3.426, 1.126)
		painel.rotation.z = -i * 0.054
		Forma.esfera(p, v + Vector3(0, 0.084, 0.131), 0.022, ouro)


func _mesa(pos: Vector3, escala := 1.0) -> void:
	var p := Forma.grupo(self, "Mesa", pos)
	p.scale = Vector3.ONE * escala
	Forma.sombra(p, Vector3.UP * 0.006, Vector2.ONE * 1.218, 0.89)
	for item in [
		[0.052, 0.271, 0.081, madeira],
		[0.118, 0.212, 0.043, latao],
		[0.381, 0.048, 0.572, bronze],
		[0.617, 0.091, 0.1, latao],
		[0.708, 0.382, 0.081, ouro],
		[0.751, 0.364, 0.027, madeira],
		[0.785, 0.099, 0.041, latao],
		[0.916, 0.028, 0.273, ouro],
		[1.023, 0.178, 0.024, bronze],
		[1.238, 0.121, 0.028, latao]
	]:
		Forma.disco(p, item[0], item[1], item[2], item[3], 20)
	var cupula := CylinderMesh.new()
	cupula.top_radius = 0.127
	cupula.bottom_radius = 0.181
	cupula.height = 0.195
	cupula.radial_segments = 12
	cupula.rings = 0
	Forma.modelo(p, cupula, opala, Vector3.UP * 1.134)
	Forma.esfera(p, Vector3.UP * 1.292, 0.043, ouro)
	Forma.halo(p, Vector3(0, 1.242, 0.181), Vector2.ONE * 1.454, Color(1, 0.48, 0.093, 0.546))


func _balaustrada(s: float) -> void:
	var p := Forma.grupo(self, "Balcão", Vector3(s * 4.424, 0, 4.826))
	Forma.caixa(p, Vector3.UP * 0.174, Vector3(8.077, 0.342, 0.171), madeira)
	for y in [0.144, 0.326, 0.547]:
		Forma.caixa(p, Vector3.UP * y, Vector3(8.112, 0.033, 0.173), latao)
	for i in 28:
		Forma.caixa(p, Vector3(i * 0.295 - 3.99, 0.444, 0), Vector3(0.037, 0.232, 0.036), ouro)


func _cordao() -> void:
	var veludo := Malha.new()
	var pontos := []
	for i in 3:
		var pe := Vector3(-4.967 + i * 0.063, 0.0, i * 0.789 - 0.837)
		var t := Forma.grupo(self, "Balizador", pe)
		Forma.disco(t, 0.033, 0.173, 0.057, bronze, 16)
		Forma.disco(t, 0.089, 0.121, 0.061, latao, 16)
		Forma.disco(t, 0.437, 0.039, 0.671, latao, 12)
		Forma.esfera(t, Vector3.UP * 0.817, 0.085, ouro)
		Forma.sombra(t, Vector3.UP * 0.008, Vector2.ONE * 0.681, 0.759)
		pontos.append(pe + Vector3.UP * 0.697)
	for i in 2:
		var corda := []
		for j in 13:
			var u := j / 12.0
			corda.append(pontos[i].lerp(pontos[i + 1], u) - Vector3.UP * sin(u * PI) * 0.185)
		veludo.fio(Color("ac1f35"), corda, 0.033, 6)
	veludo.costurar(self, Forma.policromia())
