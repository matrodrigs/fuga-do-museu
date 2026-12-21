extends RefCounted

const Personagem = preload("res://personagens/personagem.gd")
const EIXO := Vector3(0, 0.34, 0.94)
const BACIA := Vector3(0, 0.95, 0)

var volante: Node3D
var chave: Node3D
var manete: Node3D


func montar(modelo: Node3D) -> void:
	volante = modelo.get_node("Volante")
	manete = modelo.get_node("Manete")
	chave = modelo.get_node("Chave")


func sair(ladra: Personagem) -> void:
	ladra.relaxar()
	ladra.rotation = Vector3.ZERO
	for peca in [volante, chave, manete]:
		peca.basis = Basis.IDENTITY


func rodar(t: float, ladra: Personagem, lancha: Node3D) -> void:
	var ignicao := smoothstep(6.937, 7.134, t) - 0.43 * smoothstep(7.296, 7.409, t)
	var acelerar := smoothstep(13.134, 13.628, t)
	var velocidade := smoothstep(13.25, 15.7, t)
	var curva := velocidade * (0.223 * sin(1.24 * t + 1.6) + 0.058 * sin(2.13 * t))
	var volante_local := Basis(EIXO.normalized(), curva)
	var chave_local := Basis(Vector3.BACK, -1.05 * ignicao)
	var manete_local := Basis(Vector3.RIGHT, -0.65 * acelerar)
	volante.basis = volante_local
	chave.basis = chave_local
	manete.basis = manete_local
	var embarque := _embarcar(ladra, t)
	ladra.global_transform = lancha.global_transform * embarque
	_posar(ladra, t, velocidade, curva)
	var local := embarque.inverse()
	_volante(ladra, t, local, volante_local)
	_comando(ladra, t, local, chave_local, manete_local)
	for i in [0, 2]:
		ladra.juntas[i].mover()


func _embarcar(d: Personagem, t: float) -> Transform3D:
	var passo := smoothstep(4.395, 5.618, t)
	var descer := smoothstep(5.188, 5.958, t)
	var sentar := smoothstep(5.793, 6.39, t)
	var giro := 1.318 * (1.0 - smoothstep(4.722, 5.82, t))
	var quadril := Vector3(1.734, 1.731, 0.021).lerp(Vector3(0.445, 1.366, -0.07), passo)
	quadril.y += 0.119 * sin(PI * passo) - 0.383 * descer
	quadril = quadril.lerp(Vector3(0.38, 0.65, 0.10), sentar)
	quadril.y -= 0.019 * exp(-pow((t - 6.338) / 0.097, 2.0))
	var base := Transform3D(Basis(Vector3.UP, giro), quadril - BACIA)
	var pouso := smoothstep(4.45, 4.842, t)
	var cruzar := smoothstep(4.786, 5.333, t)
	var dentro := smoothstep(5.153, 5.881, t)
	var apoiar := smoothstep(5.508, 6.207, t)
	var esq := Vector3(1.67, 0.84, 0.182).lerp(Vector3(0.371, 0.54, -0.034), cruzar)
	esq += Vector3(0.0, 0.268, -0.08) * sin(PI * cruzar)
	esq = esq.lerp(Vector3(0.246, 0.105, -0.415), apoiar)
	esq += Vector3(-0.132, 0.156, -0.073) * sin(PI * apoiar)
	var dir := Vector3(1.849, 0.84, -0.098).lerp(Vector3(0.971, 0.852, -0.136), pouso)
	dir.y += 0.147 * sin(PI * pouso)
	dir = dir.lerp(Vector3(0.531, 0.105, -0.461), dentro)
	dir += Vector3(-0.101, 0.188, -0.044) * sin(PI * dentro)
	var a := base.inverse() * esq
	var b := base.inverse() * dir
	d.ciclo.firmar(0, a, 1.22 - giro - 1.24 * cruzar, 1, a.y, 0.26 * sin(PI * cruzar))
	d.ciclo.firmar(1, b, 0.73 - giro - 0.71 * dentro, 1, b.y, 0.16 * sin(PI * dentro))
	return base


func _posar(d: Personagem, t: float, velocidade: float, curva: float) -> void:
	var ar := sin(t * 2.75)
	var inclinar := 1.0 - smoothstep(5.82, 6.46, t)
	var abaixar := smoothstep(6.02, 6.692, t) - smoothstep(7.56, 8.187, t)
	var ver := smoothstep(8.124, 8.984, t) - smoothstep(10.575, 11.322, t)
	var guardar := smoothstep(10.654, 11.21, t) - smoothstep(11.337, 12.157, t)
	var partir := smoothstep(12.505, 13.354, t)
	var impulso := sin(PI * smoothstep(13.335, 14.209, t))
	var balanco := velocidade * (0.018 * sin(6.58 * t) + 0.013 * sin(10.13 * t))
	var flexao := 0.211 * inclinar + 0.135 * abaixar + 0.102 * guardar + 0.138 * partir
	var tronco := Vector3(
		-0.124 - flexao + 0.11 * ver + 0.011 * ar + balanco + 0.075 * impulso,
		-0.113 * abaixar - 0.158 * ver - 0.073 * guardar + 0.26 * curva,
		-0.089 * abaixar + 0.068 * inclinar - 0.037 * guardar + 0.43 * curva
	)
	var olhos := smoothstep(11.55, 12.29, t)
	var aba := smoothstep(7.501, 8.068, t) - smoothstep(8.212, 8.705, t)
	var rosto := Vector3(
		-0.294 + 0.085 * ver + 0.29 * olhos - 0.212 * (guardar + aba) - 0.032 * inclinar + 0.42 * balanco,
		-0.299 - 0.083 * abaixar - 0.297 * ver + 0.311 * olhos + 0.69 * curva + 0.346 * inclinar,
		0.016 * ar + 0.09 * ver + 0.142 * curva
	)
	d.ciclo.amostrar(t + 1.8, 0, 0, 0)
	d.ereta = 1.0
	d.corrida = 0.0
	d.inclinacao = 0.0
	d.apoio = 0.0
	d.quadril = BACIA - d.ciclo.pose[0] - Vector3(0, 0.097, -0.047)
	d.torso = tronco - d.ciclo.pose[2] - Vector3(0.313, 0.066, 0)
	d.cabeca = rosto - d.ciclo.pose[3] - d.torso
	var horizonte := smoothstep(11.486, 11.711, t)
	d.olhar = Vector2(
		0.36 + 0.17 * ver - 0.38 * horizonte - 1.34 * curva, -0.94 + 0.43 * ver + 1.06 * horizonte
	)
	d.piscar = maxf(_piscar(t, 7.637), maxf(_piscar(t, 10.394), _piscar(t, 11.62)))
	d.ternura = 0.884 * ver
	d.sorriso = 5.14 * smoothstep(9.514, 10.286, t) - 3.55 * smoothstep(11.17, 12.674, t)
	d.suspeita = -0.462 * ver
	d.iluminacao = 0.116 + 0.208 * ver
	d.tensao = 0.5 * inclinar + 0.24 * partir
	d.vento = 0.306 + 0.051 * ar + velocidade * (0.622 + 0.118 * sin(6.14 * t))
	d.retirar = clampf((t - 7.538) / 0.546, 0, 1) - clampf((t - 11.304) / 0.548, 0, 1)
	d.mostrar = clampf((t - 8.084) / 0.836, 0, 1) - clampf((t - 10.431) / 0.873, 0, 1)
	d.ajuste_pulso = Vector3(-0.021, 0.019 + 0.008 * ar, -0.049 - 0.014 * sin(2.06 * t))
	d.angulo_pulso = Vector3(0.018, -0.029 + 0.039 * ar, -0.107 + 0.036 * sin(t * 3.47))
	d.posar(t, 0, 0)


func _piscar(t: float, instante: float) -> float:
	return 1.0 - smoothstep(0.007, 0.097, absf(t - instante))


func _volante(d: Personagem, t: float, local: Transform3D, roda: Basis) -> void:
	var alcance := smoothstep(5.189, 5.961, t)
	var soltar := smoothstep(8.319, 9.078, t) - smoothstep(10.634, 12.225, t)
	var giro := roda * Basis(EIXO.normalized(), -0.392)
	var apoio := volante.position - 0.197 * giro.x
	var mao := giro * Basis(Vector3.RIGHT, 1.481 + 0.375 * smoothstep(5.864, 6.413, t))
	mao *= Basis(Vector3.BACK, 0.222)
	var origem := apoio - mao * Vector3(0.024, -0.054, -0.009)
	var pulso := local * origem
	var base := local.basis * mao
	var alto := d._punhos[1].global_position
	var acolher := d.to_local(alto) + Vector3(-0.133, -0.102, -0.006)
	acolher = acolher.lerp(Vector3(0.058, 1.293, -0.18), smoothstep(10.615, 11.028, t))
	pulso = pulso.lerp(acolher, soltar) + Vector3(0.0, -0.062, 0.029) * sin(PI * soltar)
	var contornar := smoothstep(11.394, 11.907, t) - smoothstep(12.03, 12.261, t)
	pulso += Vector3(-0.056, 0.034, 0) * contornar
	pulso.z += 0.097 * (smoothstep(11.308, 11.853, t) - smoothstep(11.932, 12.258, t))
	base = base.slerp(Basis.from_euler(Vector3(0.26, 0.088, 2.063)), soltar)
	var agarrar := smoothstep(5.817, 6.088, t) - smoothstep(8.13, 8.444, t) + smoothstep(12.141, 12.418, t)
	if alcance < 1.0:
		var passo := sin(6.71 * (t - 4.87))
		var alvo := BACIA + Vector3(-0.306 - 0.062 * passo, 0.184 - 0.081 * passo, -0.368 + 0.123 * passo)
		d._braco_em(0, alvo, Vector3(-0.39, -1, 0.3), Vector3(1.23, 0.45, -0.31), 1.0)
	d._braco_em(0, pulso, Vector3(-0.38 - 0.773 * agarrar, -1, 0.037), base.get_euler(), alcance)
	d._alinhar_pulso(0, 1.0 - agarrar)
	var abrir := smoothstep(11.809, 12.104, t) - smoothstep(12.25, 12.37, t)
	d.maos[0].articular(0.137 + 0.758 * agarrar + 0.129 * soltar, 0, 0.17 + 0.81 * abrir, 0)


func _comando(d: Personagem, t: float, local: Transform3D, giro: Basis, manivela: Basis) -> void:
	var tocar := smoothstep(5.769, 6.761, t) - smoothstep(7.463, 7.932, t)
	var segurar := smoothstep(11.439, 12.662, t)
	var m := d.maos[1]
	if t < 6.58:
		var arco := sin((t - 4.836) * 4.782)
		var recuo := 1.0 - smoothstep(5.127, 6.131, t)
		var pos := BACIA + Vector3(0.303 + 0.086 * arco, 0.072 - 0.086 * arco, -0.14 + 0.179 * arco)
		d._braco_em(1, pos, Vector3(0.59, -0.24, 0.88), Vector3(0.362, -0.17, -0.462), recuo)
		d._alinhar_pulso(1, recuo)
	if tocar > 0:
		var pinca := smoothstep(6.454, 6.862, t) - smoothstep(7.437, 7.71, t)
		m.interpretar(&"Pinch", 65.0, pinca)
		m.articular(0.152, pinca, 0.14, 0)
		var pin := local.basis * giro * Basis(Vector3.UP, 0.323) * Basis(Vector3.RIGHT, 1.745)
		var pega := chave.position + Vector3.BACK * 0.04
		var alvo := local * (pega + giro * Vector3(0.009, -0.006, 0.002)) - pin * m.pinca
		alvo += Vector3(0.072, 0.075, 0.034) * sin(tocar * PI)
		d._braco_em(1, alvo, Vector3(0.376, -0.827, 0.15), pin.get_euler(), tocar)
	elif segurar > 0:
		var pegar := smoothstep(12.312, 12.815, t)
		m.articular(0.148 + 0.466 * pegar, 0, 0.21, 0)
		var pulso := local.basis * Basis(Vector3.BACK, 0.751) * Basis.from_euler(Vector3(1.602, -0.314, 0))
		var pomo := manete.position + manivela * Vector3.UP * 0.163
		var alvo := local * pomo - pulso * Vector3(-0.041, -0.074, 0.0)
		alvo += Vector3(0.014, 0.067, -0.026) * sin(segurar * PI)
		d._braco_em(1, alvo, Vector3(0.459, -0.818, 0.21), pulso.get_euler(), segurar)
