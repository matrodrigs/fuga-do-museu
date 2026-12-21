extends Node3D

const Broche = preload("res://cenarios/broche.gd")
const Trajeto = preload("res://personagens/trajeto.gd")
const Locomocao = preload("res://personagens/locomocao.gd")
const Figurino = preload("res://personagens/figurino.gd")
const Sapato = preload("res://personagens/sapatos.gd")
const Articulacao = preload("res://personagens/articulacao.gd")
const Mao = preload("res://personagens/mao.gd")

const MEIO_QUADRIL := 0.089
const SALTO := Vector3(0, -0.09, Sapato.SALTO)

var ciclo := Locomocao.new()
var reflexo := preload("res://personagens/reflexo.gd").new()
var figurino: Figurino
var juntas: Array[Articulacao] = []
var maos: Array[Mao] = []
var ereta := 0.0
var surpresa := 0.0
var abordagem := -1.0
var apoio := 0.0
var apoio_duto := 0.0
var batente := Vector3.ZERO
var paralisar := 0.0
var ajuste_pulso := Vector3.ZERO
var angulo_pulso := Vector3.ZERO
var joia: Broche
var retirar := 0.0
var espanto := 0.0
var ternura := 0.0
var mostrar := 0.0
var render_se := 0.0
var fechar_mao := 0.0
var vento := 0.0
var quadril := Vector3.ZERO
var torso := Vector3.ZERO
var lente: Node3D
var levantar_luz := 0.0
var passo_luz := 0.0
var coleta := -1.0
var encaixe := Vector3.ZERO
var borda := Vector3.ZERO
var passada := 0.66
var corrida := 0.0
var inclinacao := 0.0
var gesto := 0.0
var patrulha := 0.0
var olhar := Vector2.ZERO
var cabeca := Vector3.ZERO
var suspeita := 0.0
var tensao := 0.0
var sorriso := 0.0
var piscar := 0.0
var iluminacao := 0.0

var _fecho := Vector3.ZERO
var _abertura := 0.0
var _presa := Basis.IDENTITY
var _eixo_da_mao := Basis.IDENTITY
var _farda: bool
var _material := ShaderMaterial.new()
var _cintura: Node3D
var _busto: Node3D
var _calca: Node3D
var _rosto: Node3D
var _giro_cervical := 0.0
var _acompanhar := 0.0
var _saia: Node3D
var _lenco: Node3D
var _bracos: Array[Node3D] = []
var _cotovelos: Array[Node3D] = []
var _punhos: Array[Node3D] = []
var _coxas: Array[Node3D] = []
var _canelas: Array[Node3D] = []
var _pes: Array[Sapato] = []


func _pivo(pai: Node3D, titulo: String, centro := Vector3.ZERO) -> Node3D:
	var p := Node3D.new()
	p.name = titulo
	pai.add_child(p)
	p.position = centro
	return p


func montar(policial: bool) -> void:
	_farda = policial
	add_child(reflexo)
	_material.shader = preload("res://materiais/guache.gdshader")
	figurino = Figurino.new(policial, _material)
	ciclo.vestir(figurino.modelo)
	_cintura = _pivo(self, "Quadril")
	_busto = _pivo(_cintura, "Coluna")
	_rosto = _pivo(_busto, "Cabeca", Vector3(0, 0.567, -0.030) if policial else Vector3(0, 0.583, -0.032))
	figurino.cabeca(_rosto)
	_calca = _pivo(_cintura, "Cós")
	figurino.tronco(_busto)
	if policial:
		_saia = _pivo(_cintura, "Sobretudo", Vector3(0, 0.124, 0))
		figurino.vestir(_saia, &"Casaco").lod_bias = 3.1
	else:
		_lenco = _pivo(_busto, "Lenco", Vector3(0, 0.552, -0.018))
		figurino.vestir(_lenco, &"Lenco")
	for i in 2:
		var lado := -1.0 if i == 0 else 1.0
		_manga(i, lado)
		_perna(i)
	if not policial:
		joia = Broche.new()
		add_child(joia)
		joia.name = "A Lua"
		joia.hide()
	posar(0.0, 0.0, 0.0)


func pontos_do_reflexo(pontos: PackedVector3Array) -> void:
	for i in 2:
		pontos[i] = _pes[i].to_global(SALTO)
		pontos[i + 2] = _pes[i].to_global(Sapato.BASE)
		pontos[i + 4] = _canelas[i].global_position
		pontos[i + 6] = _punhos[i].global_position
	pontos[8] = _cintura.global_position
	pontos[9] = _rosto.global_position
	pontos[10] = _rosto.to_global(Vector3(0, 0.13, -0.012))
	pontos[11] = lente.global_position if lente else global_position


func observar(direcao: float, dt: float, andando := false, movimento := 0.0) -> void:
	var velocidade := 18.0 if andando else 12.04
	var decaimento := exp(-velocidade * dt)
	var distancia := cabeca.y - direcao
	var impulso := _giro_cervical + velocidade * distancia
	cabeca.y = direcao + (distancia + impulso * dt) * decaimento
	_giro_cervical = (_giro_cervical - velocidade * impulso * dt) * decaimento
	var espiar := 0.0 if andando else cabeca.y * (suspeita if _farda else 1.0)
	_acompanhar = lerpf(_acompanhar, 0.451 * espiar, 1.0 - exp(-dt * (12.0 if andando else 8.3)))
	cabeca.x = lerpf(cabeca.x, 0.032 * movimento - 0.062 * absf(espiar), 1.0 - decaimento)
	cabeca.z = lerpf(cabeca.z, -0.48 * inclinacao - 0.044 * espiar, 1.0 - decaimento)
	var olhos := Vector2(
		-direcao * (1.48 if andando else 1.18) - 0.31 * (direcao - cabeca.y), -0.268 * absf(espiar)
	)
	olhar = olhar.lerp(olhos, 1.0 - exp(-dt * 31.0))


func perder_pista(t: float) -> void:
	var aperto := smoothstep(0.42, 0.776, t) * (1.0 - smoothstep(1.09, 1.756, t))
	sorriso = -0.563 * aperto
	fechar_mao = 0.879 * aperto


func posar(tempo: float, fase: float, movimento: float, trajeto: Trajeto = null) -> void:
	var m := clampf(movimento, 0.0, 1.0)
	var t := tempo + (0.0 if _farda else 1.8)
	var ar := sin(t * 2.5)
	var arranque := trajeto.impulso if trajeto != null else 0.0
	var carga := trajeto.carga if trajeto != null else Vector3.ZERO
	var torcao := trajeto.torcao if trajeto != null else 0.0
	ciclo.amostrar(t, fase, m, corrida, arranque)
	var impulso := -ciclo.pose[0].x * 41.0 * m
	var esticar := 0.0 if _farda else smoothstep(-0.146, 0.158, coleta) * (1.0 - smoothstep(0.244, 0.61, coleta))
	var guardar := smoothstep(0.071, 0.158, coleta) * (1.0 - smoothstep(0.65, 0.815, coleta))
	var alto := ereta * (1.0 - m) if not _farda else 0.0
	var curva := ciclo.pose[2].x + 0.313 * alto - 0.116 * esticar + gesto * 0.072
	var virar := 0.066 * alto + 0.45 * esticar + _acompanhar
	curva -= (0.151 if _farda else 0.128) * arranque
	curva += 1.39 * carga.y
	var giro := ciclo.pose[2].y + virar + torcao
	var nivel := ciclo.pose[2].z - carga.x
	var ombreira := ciclo.pose[1].z * (1.0 - alto)
	var pelvis := ciclo.pose[1].y + 0.37 * virar * (1.0 - m) - 0.35 * torcao
	_material.set_shader_parameter("instante", tempo)
	var ritmo := m * (0.53 + 0.47 * corrida)
	figurino.acompanhar(tempo, impulso, 9.0 * inclinacao + 0.098 * _giro_cervical, ritmo)
	_material.set_shader_parameter("corrida", ritmo)
	if not _farda:
		_material.set_shader_parameter("vento", vento)
		_material.set_shader_parameter("agachar", clampf(-1.42 * curva, 0.0, 1.0))
	_material.set_shader_parameter("impulso", impulso)
	var avanco := absf(_acompanhar)
	_cintura.position = (
		ciclo.pose[0]
		+ Vector3(0.0, 0.097, -0.047) * alto
		+ Vector3(-0.068 * _acompanhar, -0.026 * avanco, -0.046 * avanco)
		+ Vector3(0, 0.051, -0.201) * esticar
		+ Vector3(0.0, -0.048 * absf(arranque), -0.066 * arranque)
		+ carga
		+ quadril
	)
	_calca.rotation = Vector3(ciclo.pose[1].x + (curva - ciclo.pose[2].x) * 0.366, pelvis, ombreira)
	var quadris := Basis.from_euler(Vector3(0.0, pelvis, ombreira)).x * MEIO_QUADRIL
	_apoiar_pes(trajeto, m, quadris)
	_busto.rotation = Vector3(curva, giro, nivel + inclinacao) + torso
	_expressao(t, esticar, guardar)
	if _farda:
		_saia.rotation = Vector3(0.017 + 0.016 * impulso, lerpf(0.4 * giro, 0.67 * pelvis, m), ombreira * 0.61)
	else:
		_lenco.rotation = Vector3(
			-curva - 0.084 * m + 0.038 * impulso,
			0.062 * sin(t * 2.0) - giro - 0.13 * impulso,
			0.03 * ar - inclinacao * 1.45
		)
	var pinca := 0.0
	if not _farda:
		var soltar := smoothstep(0.39, 0.583, retirar) * (1.0 - smoothstep(0.31, 0.618, mostrar))
		var entrada := smoothstep(0.256, 0.475, coleta) * (1.0 - smoothstep(0.715, 0.871, coleta))
		_abertura = maxf(entrada, soltar)
		_fecho = figurino.abrir(_abertura)
		var trava := smoothstep(0.164, 0.362, retirar)
		var suspender := smoothstep(0.57, 0.764, retirar) * (1.0 - smoothstep(0.764, 0.987, retirar))
		var toque := trava - 0.264 * suspender
		pinca = maxf(maxf(esticar, guardar), maxf(mostrar, toque))
	for i in 2:
		var s := 2.0 * i - 1.0
		_dobrar_perna(i, s, quadris)
		_mover_mao(i, s, tempo, m, ar, impulso, pinca if i == 1 else 0.0)
		_mover_braco(i, s, ar, m, curva)
	if coleta > -0.207 and coleta < 0.873:
		_recolher()
	if joia != null:
		joia.visible = retirar > 0.285 or mostrar > 0.0 or (coleta >= Broche.SOLTAR and _abertura > 0.0)
		if retirar >= 1.0 or mostrar > 0.0:
			joia.seguir(maos[1], _presa)
		elif joia.visible:
			joia.transform = _na_bolsa(_abertura).scaled_local(Vector3.ONE * Broche.ESCALA)
	for junta in juntas:
		junta.mover()
	if _farda:
		var local := (_cintura.transform * _saia.transform).affine_inverse()
		var cos_local := (
			local * _cintura.transform * _busto.transform * Transform3D(Basis.IDENTITY, _saia.position)
		)
		_material.set_shader_parameter("cos_casaco", cos_local)
		_material.set_shader_parameter("joelho_e", local * _canelas[0].position)
		_material.set_shader_parameter("joelho_d", local * _canelas[1].position)
		_material.set_shader_parameter("tornozelo_e", local * _pes[0].position)
		_material.set_shader_parameter("tornozelo_d", local * _pes[1].position)


func _apoiar_pes(trajeto: Trajeto, m: float, quadris: Vector3) -> void:
	ciclo.pes(m if trajeto == null else 1.0, passada, ereta, _farda)
	if trajeto != null:
		trajeto.ajustar(ciclo)
	ciclo.aplicar(_pes)
	var limite := 0.921 if _farda else 0.905
	for i in 2:
		var perna: Vector3 = _pes[i].position - _cintura.position - quadris * (2.0 * i - 1.0)
		var maximo := sqrt(maxf(0.0625, limite * limite - perna.x * perna.x - perna.z * perna.z))
		var falta := -perna.y - maximo
		_cintura.position.y -= 0.5 * (falta + sqrt(falta * falta + 0.00132)) * m


func _expressao(t: float, esticar: float, guardar: float) -> void:
	var baixar := guardar * smoothstep(0.301, 0.552, coleta)
	var mirar := smoothstep(0.268, 0.437, coleta) * (1.0 - smoothstep(0.594, 0.715, coleta))
	var horizonte := ciclo.pose[3] + Vector3(
		-0.119 * esticar - 0.641 * baixar, -0.117 * esticar - 0.428 * baixar, inclinacao - 0.051 * baixar
	)
	var vista := Basis.from_euler(horizonte + cabeca + torso)
	var local := _busto.basis.inverse() * vista
	var tamanho := Vector3(0.807, 0.855, 0.845) if _farda else Vector3(0.824, 0.856, 0.848)
	_rosto.basis = local.scaled_local(tamanho)
	var eixo := _rosto.position
	_material.set_shader_parameter("giro_nuca", Transform3D(local, eixo - local * eixo))
	var olho := fposmod(t + 0.48 * sin(0.8 * t), 4.17)
	var cara := figurino.rosto
	cara.set_shader_parameter("fechar", maxf(piscar, 1.0 - smoothstep(0.01, 0.091, absf(olho - 0.1))))
	cara.set_shader_parameter("olhar", olhar + Vector2(0.32, -0.19) * esticar + Vector2(0.513, -0.96) * mirar)
	cara.set_shader_parameter("suspeita", suspeita)
	cara.set_shader_parameter("tensao", tensao)
	cara.set_shader_parameter("canto", sorriso)
	cara.set_shader_parameter("espanto", espanto)
	cara.set_shader_parameter("ternura", ternura)
	cara.set_shader_parameter("luz", iluminacao)
	_material.set_shader_parameter("luz_rosto", iluminacao)


func _mover_braco(i: int, s: float, ar: float, m: float, curva: float) -> void:
	var k := Locomocao.OMBRO + i * Locomocao.LADO
	var ombro := ciclo.pose[k + 1]
	var cotovelo := ciclo.pose[k + 2]
	var punho := ciclo.pose[k + 3]
	_bracos[i].position = ciclo.pose[k]
	if _farda and i == 0:
		var eixo := (Basis.from_euler(ciclo.pose[2]) * Basis.from_euler(ombro)).y
		var erguer := atan2(eixo.z, eixo.y)
		var pronta := maxf(patrulha, ciclo.prontidao * (0.67 - 0.25 * m))
		levantar_luz = lerpf(pronta, 1.0, m * lerpf(0.136, 0.482, corrida))
		passo_luz = 0.624 * (erguer - lerpf(0.108, lerpf(0.272, 0.748, corrida), m))
		_empunhar(Vector3.ZERO, 0.0)
		return
	ombro.x += ciclo.pose[2].x - curva + s * _acompanhar * 0.139
	if _farda:
		ombro.x -= 0.185 * fechar_mao
		cotovelo.x += 0.474 * fechar_mao
	else:
		ombro.x += gesto * (0.37 if i == 1 else -0.21)
		ombro.z -= 0.087 * _acompanhar
		cotovelo.x += gesto * (-0.182 if i == 1 else 0.046)
		punho.x += gesto * (0.242 if i == 1 else 0.594)
		if i == 1:
			cotovelo.x += tensao * 0.174 * (1.0 - m)
	_bracos[i].rotation = ombro
	_cotovelos[i].basis = Basis.from_euler(cotovelo, EULER_ORDER_XYZ)
	_punhos[i].rotation = punho
	_afastar_mao(i, s)
	if not _farda:
		_gestos_da_ladra(i, s, m, ar)
	elif paralisar > 0.0:
		_braco_em(
			i,
			Vector3(0.231, 1.425 + 0.011 * ar, -0.508),
			Vector3(0.251, -1.0, 0.085),
			Vector3(0.065, 1.407, 3.132),
			paralisar
		)
		_alinhar_pulso(i, paralisar, 0.883)


func _gestos_da_ladra(i: int, s: float, m: float, ar: float) -> void:
	if apoio_duto > 0.0:
		var palma := Basis(Vector3.UP, -s * 0.858) * Basis(Vector3.RIGHT, -0.077)
		palma *= Basis(Vector3.UP * s, Vector3.BACK, Vector3.RIGHT * s)
		var recuo := smoothstep(1.292, 1.862, -position.y)
		var soltar := smoothstep(-0.94, -0.685, position.y)
		var altura := minf(1.69, 0.028 - position.y + 0.096 * recuo + 0.066 * soltar)
		var ponto := Vector3((0.566 - 0.26 * recuo) * s, altura, -0.157)
		var alvo := ponto - palma * maos[i].pontas[1]
		_braco_em(i, alvo, Vector3(0.237 * s, 0.056, 0.83), palma.get_euler(), apoio_duto)
		_alinhar_pulso(i, recuo * recuo, 0.823)
		return
	var descanso := ereta * (1.0 - m)
	if i == 0:
		if coleta > -0.192 and coleta < 0.544:
			_apoiar_na_vitrine()
		var cintura := _peso_na_cintura(i, m)
		if cintura > 0.0:
			var base := _cintura.transform * _busto.transform
			var pouso := base * Vector3(-0.163, 0.17, 0.014)
			var giro_mao := base.basis * Basis.from_euler(Vector3(1.134, -0.507, 0.007))
			_braco_em(i, pouso, base.basis * Vector3(-0.621, -0.337, 0.77), giro_mao.get_euler(), cintura)
		if apoio > 0.0:
			var empurrar := smoothstep(-0.482, -0.235, batente.z)
			var soltar := smoothstep(0.072, 0.298, batente.z)
			var palma := Vector3(-0.904 + 0.57 * empurrar + 0.511 * soltar, -0.248, 3.228)
			_braco_em(i, batente, Basis.from_euler(palma).y, palma, apoio)
			_alinhar_pulso(i, 1.0 - smoothstep(0.716, 0.986, apoio), 0.746)
	elif descanso > 0.0:
		_apresentar(descanso, ar)
	if surpresa > 0.0:
		_reagir(i, s, ar)
	if render_se > 0.0:
		var alto := Vector3(0.415 * s, 1.536 + (0.026 * ar - 0.023) * s, -0.132 - 0.025 * s)
		var erguer := smoothstep(0.039 - 0.039 * s, 0.964 - 0.036 * s, render_se)
		_braco_em(i, alto, Vector3(s * 0.67, -0.79, 0.26), Vector3(0.125, 1.55 * s, 2.92 * s), erguer)


func _reagir(i: int, s: float, ar: float) -> void:
	var t := maxf(0.0, abordagem)
	var recuo := smoothstep(0.0, 0.227, t) * (1.0 - smoothstep(0.24, 0.957, t))
	var baixar := smoothstep(0.665, 1.98, t)
	var defender := smoothstep(1.422, 1.891, t)
	var pulso: Vector3
	var palma: Vector3
	if i == 0:
		pulso = Vector3(-0.244, 1.179, -0.306)
		pulso += recuo * Vector3(0.054, 0.091, 0.051)
		pulso += baixar * Vector3(-0.014, -0.102, 0.103)
		pulso += defender * Vector3(-0.022, 0.043, -0.028)
		palma = Vector3(1.074 - 0.42 * baixar, -1.069, -1.365)
	else:
		pulso = Vector3(0.316, 1.115, -0.202)
		pulso += recuo * Vector3(-0.063, 0.071, -0.018)
		pulso += baixar * Vector3(-0.067, -0.021, 0.036)
		pulso += defender * Vector3(0.031, 0.077, -0.066)
		palma = Vector3(0.826 + 0.334 * defender, 0.628, 0.364)
	pulso.y += 0.011 * ar
	_braco_em(i, pulso, Vector3(0.451 * s, -0.869, 0.303), palma, surpresa)
	_alinhar_pulso(i, surpresa, 0.273)


func _peso_na_cintura(i: int, m: float) -> float:
	return ereta * (1.0 - m) * (1.0 - surpresa) * (1.0 - apoio) if not _farda and i == 0 else 0.0


func _mover_mao(i: int, s: float, tempo: float, m: float, ar: float, impulso: float, agarrar: float) -> void:
	if maos[i].lanterna:
		return
	var acao := (
		0.149 + 0.112 * tensao + (0.212 + 0.312 * corrida) * m
		if not _farda
		else 0.367 + (0.097 + 0.244 * corrida) * m
	)
	_dedos(i, tempo, m, agarrar)
	var soltar := maxf(render_se, paralisar)
	var abrir := maxf(maxf(apoio if i == 0 else 0.0, apoio_duto), soltar)
	if i == 0 and coleta > -0.192 and coleta < 0.544:
		abrir = maxf(abrir, _peso_na_borda())
	var flexao := lerpf(acao, fechar_mao, absf(fechar_mao)) * (1.0 - 0.97 * abrir)
	var afastamento := 0.263 + 0.651 * soltar + (0.091 - 0.178 * corrida) * m
	maos[i].articular(flexao, agarrar, afastamento, ar * s * 0.46 + impulso, _peso_na_cintura(i, m))


func _bolsa() -> Transform3D:
	return _cintura.transform * _busto.transform * figurino.bolsa.transform


func _na_bolsa(abertura := 1.0) -> Transform3D:
	var angulo := Vector3(0.052, PI, -3.077).lerp(Broche.GUARDADO, abertura)
	var lugar := Vector3(-0.004, -0.003, -0.005).lerp(Vector3(-0.004, 0.016, -0.019), abertura)
	return _bolsa() * Transform3D(Basis.from_euler(angulo), lugar)


func _apresentar(peso: float, ar: float):
	var abertura := smoothstep(0.0, 0.382, retirar)
	var buscar := smoothstep(0.56, 0.97, retirar)
	var subir := smoothstep(0.0, 0.316, mostrar)
	var virar := smoothstep(0.239, 0.96, mostrar)
	var apoio := _bolsa()
	var repouso := _na_bolsa()
	_presa = Broche.pega.slerp(Basis.from_euler(Broche.PRESA), smoothstep(0.199, 0.846, mostrar))
	var angulo := repouso.basis * Broche.pega.inverse()
	var giro := Vector3(2.558 + 0.038 * ar, 0.488, -0.198) + angulo_pulso
	var baixo := Basis.from_euler(Vector3(0.79, 0.51, -0.31))
	var pulso := baixo.slerp(angulo, abertura).slerp(Basis.from_euler(giro), virar)
	var pinca := maos[1].pinca
	var fecho := apoio * (_fecho + Vector3(-0.002, 0.0057, 0.0036))
	var ponto := fecho.lerp(repouso * (joia.borda * Broche.ESCALA), buscar)
	ponto += apoio.basis * Vector3(0.007, 0.052, -0.009) * sin(PI * buscar)
	var inicio := Vector3(0.213, 1.092, -0.176)
	var alvo := inicio.lerp(ponto - angulo * pinca, abertura) + Vector3(0.062, 0.079, -0.038) * sin(abertura * PI)
	alvo += apoio.basis * Vector3(0.0, 0.168, -0.036) * subir
	var alto := Vector3(0.345, 1.414 + 0.007 * ar, -0.243) + ajuste_pulso
	alvo = alvo.lerp(alto, virar) + Vector3(0.068, 0.018, -0.079) * sin(virar * PI)
	var cotovelo := apoio.basis * Vector3(0.976, 0.105, -0.21)
	var polo := Vector3(0.213, -0.204, 0.176).normalized().slerp(cotovelo.normalized(), abertura)
	polo = polo.slerp(Vector3(0.204, -0.201, -0.109).normalized(), smoothstep(0.024, 0.823, mostrar))
	_braco_em(1, alvo, polo, pulso.get_euler(), peso)
	_alinhar_pulso(1, peso)


func _peso_na_borda() -> float:
	return smoothstep(-0.192, 0.035, coleta) * (1.0 - smoothstep(0.333, 0.544, coleta))


func _apoiar_na_vitrine():
	var palma := Basis(Vector3.UP, -0.154) * Basis(Vector3.RIGHT, -0.113)
	palma *= Basis(Vector3.DOWN, Vector3.BACK, Vector3.LEFT)
	var alvo := borda - palma * maos[0].pontas[1]
	var recuar := 1.0 - smoothstep(-0.012, 0.091, coleta) + smoothstep(0.289, 0.393, coleta)
	var elevar := 1.0 - smoothstep(0.022, 0.128, coleta) + smoothstep(0.282, 0.401, coleta)
	alvo += Vector3(-0.026 * recuar, 0.008 + 0.057 * elevar, 0.184 * recuar)
	_braco_em(0, alvo, Vector3(-0.628, -0.88, 0.257), palma.get_euler(), _peso_na_borda())


func _recolher():
	var rotacao := Broche.PULSO
	var alvo := encaixe - Basis.from_euler(rotacao) * maos[1].pinca
	var polo := Vector3(0.43, -0.917, 0.273)
	if coleta < 0.244:
		var u := smoothstep(-0.104, 0.158, coleta)
		alvo = Vector3(0.237, 1.023, -0.408).lerp(alvo, u) + Vector3(0.045, 0.102, 0.042) * sin(PI * u)
		_braco_em(1, alvo, polo, rotacao, smoothstep(-0.207, 0.006, coleta))
	else:
		var u := smoothstep(0.244, 0.503, coleta)
		var destino := _na_bolsa()
		var final := destino.basis * Broche.pega.inverse()
		var pulso := Basis.from_euler(rotacao).slerp(final, u)
		var guarda := destino * (joia.borda * Broche.ESCALA) - final * maos[1].pinca
		var descer := smoothstep(0.477, 0.619, coleta)
		guarda += _bolsa().basis * Vector3(0.0, 0.168, -0.036) * (1.0 - descer)
		alvo = alvo.lerp(guarda, u) + Vector3(0.087, 0.082, -0.057) * sin(PI * u)
		var cotovelo := _bolsa().basis * Vector3(0.976, 0.105, -0.21)
		polo = polo.normalized().slerp(cotovelo.normalized(), smoothstep(0.269, 0.503, coleta))
		var soltar := smoothstep(0.643, 0.783, coleta)
		alvo += Vector3(0.071, 0.098, -0.036) * soltar
		_braco_em(1, alvo, polo, pulso.get_euler(), 1.0 - smoothstep(0.681, 0.873, coleta))
	_alinhar_pulso(1, 1.0 - smoothstep(0.69, 0.848, coleta))


func _alinhar_pulso(i: int, peso: float, limite := 0.293):
	var punho := _punhos[i]
	var desvio := punho.basis.y.angle_to(Vector3.UP)
	if desvio > limite:
		var corrigir := (desvio - limite) / (desvio + 0.076) * peso
		punho.basis = (
			Basis(Quaternion(punho.basis.y, Vector3.UP).slerp(Quaternion.IDENTITY, 1.0 - corrigir)) * punho.basis
		)


func _dedos(i: int, t: float, m: float, agarrar: float):
	var dedos := maos[i]
	if _farda and paralisar > 0.0:
		dedos.interpretar(&"Halt", 5.0 + 55.0 * (abordagem - 0.516), 0.84 * smoothstep(0.0, 0.67, paralisar))
	elif apoio_duto > 0.0 or (i == 0 and apoio > 0.0):
		var forca := maxf(apoio_duto, apoio)
		dedos.interpretar(&"Stretch", 27.0 + 42.0 * forca, 0.78 * forca)
	elif agarrar > 0.0:
		var quadro := lerpf(39.0, 65.0, agarrar) if mostrar == 0.0 else 65.0 + 28.0 * mostrar
		dedos.interpretar(&"Pinch", quadro, smoothstep(0.0, 0.642, agarrar))
	elif render_se > 0.0:
		dedos.interpretar(
			&"Halt",
			minf(86.0, 6.0 + (abordagem - 2.155) * 39.0 - 3.0 * i),
			(0.68 + 0.12 * i) * smoothstep(0.0, 0.52, render_se)
		)
	elif abordagem >= 0.0 and not _farda:
		dedos.interpretar(
			&"Flinch", 32.0 + 58.0 * abordagem + 3.0 * i, 0.76 * (1.0 - smoothstep(1.39, 2.1, abordagem))
		)
	else:
		dedos.interpretar(
			&"Rest", fposmod(t * 53.0 + i * 43.0, 222.0), 0.47 * (1.0 - 0.7 * m) * (1.0 - fechar_mao)
		)


func _afastar_mao(i: int, lado: float):
	var ombro := _bracos[i]
	var local := _busto.transform * ombro.transform * _cotovelos[i].transform * _punhos[i].transform
	var ponta := local * Vector3(-0.061 * lado, -0.116, -0.011)
	var alcance := 0.218 if i == 1 else 0.197
	if _farda:
		alcance = 0.235 + 0.043 * smoothstep(0.0, 0.204, -ponta.y)
	var peso := 1.0 - smoothstep(0.119, 0.377, absf(ponta.z))
	if i == 0:
		peso *= 1.0 - smoothstep(0.0, 0.41, apoio)
	var falta := alcance - lado * ponta.x
	var folga := 0.5 * (falta + sqrt(falta * falta + 0.0001))
	var altura := maxf(0.258, 0.462 - ponta.y)
	var angulo := lado * minf(0.327, atan2(folga, altura)) * peso
	var eixo := _busto.basis.inverse() * Vector3.BACK
	ombro.basis = Basis(eixo, angulo) * ombro.basis


func _braco_em(i: int, alvo: Vector3, polo: Vector3, rotacao: Vector3, peso: float):
	if peso <= 0.0:
		return
	var torso_local := _cintura.transform * _busto.transform
	var origem: Vector3 = torso_local * _bracos[i].position
	var dir: Vector3 = (alvo - origem).normalized()
	var dist: float = clampf(origem.distance_to(alvo), 0.11, 0.566)
	var projecao: float = (0.308 * 0.308 - 0.26 * 0.26 + dist * dist) / (2.0 * dist)
	var altura := sqrt(maxf(0.0, 0.308 * 0.308 - projecao * projecao))
	var cotovelo := dir * projecao + polo.slide(dir).normalized() * altura
	var um := cotovelo.normalized()
	var dois := (dir * dist - cotovelo).normalized()
	var x := um.cross(dois).normalized()
	var bra := Basis(x, -um, um.cross(x)).orthonormalized()
	var ante := Basis(x, -dois, dois.cross(x)).orthonormalized()
	var orientacao := Basis.from_euler(rotacao)
	var qb := (torso_local.basis.inverse() * bra).get_rotation_quaternion()
	var qc := (bra.inverse() * ante).get_rotation_quaternion()
	var qp := (ante.inverse() * orientacao).get_rotation_quaternion()
	_bracos[i].quaternion = _bracos[i].quaternion.slerp(qb, peso)
	_cotovelos[i].quaternion = _cotovelos[i].quaternion.slerp(qc, peso)
	_punhos[i].quaternion = _punhos[i].quaternion.slerp(qp, peso)


func _empunhar(alvo: Vector3, peso: float) -> void:
	var corpo := _cintura.transform * _busto.transform
	var ombro: Vector3 = corpo * _bracos[0].position
	var perto := smoothstep(0.245, 0.62, atan2(ombro.y - alvo.y, maxf(0.35, -alvo.z))) * peso
	var erguer := levantar_luz * (1.0 - 0.83 * perto)
	var repouso := lerpf(-0.24, -0.036, erguer) + passo_luz * 0.31
	var giro := lerpf(0.08, -0.235, erguer) + passo_luz * 0.19
	var vertical := 0.108 + 1.14 * erguer + passo_luz * 1.38
	var lateral := 0.198 + 0.19 * erguer + 0.089 * sin(PI * erguer)
	var rumo := Vector3(-sin(lateral), -cos(lateral) * cos(vertical), -cos(lateral) * sin(vertical))
	var cotovelo := ombro + 0.308 * rumo
	var flexao := lerpf(0.129, 0.192, erguer) + passo_luz * 0.133
	var angulo := Vector3(repouso, 0.0, giro)
	var pulso := Basis.IDENTITY
	var ante := Basis.IDENTITY
	for n in 6 if peso > 0.0 else 1:
		pulso = Basis.from_euler(angulo)
		ante = pulso * _eixo_da_mao * Basis(Vector3.RIGHT, flexao)
		if peso > 0.0:
			var cabo := cotovelo - 0.26 * ante.y + pulso * Figurino.CABO
			var dir := (alvo - cabo).normalized()
			angulo.y = peso * clampf(atan2(-dir.x, -dir.z), -0.733, 0.733)
			angulo.x = lerpf(repouso, clampf(asin(clampf(dir.y, -1.0, 1.0)), -0.99, 0.59), peso)
	var braco := Basis(Quaternion(ante.y, -rumo)) * ante
	_bracos[0].basis = corpo.basis.inverse() * braco
	_cotovelos[0].basis = braco.inverse() * ante
	_punhos[0].basis = ante.inverse() * pulso * _eixo_da_mao


func mirar(centro: Vector3, peso: float):
	if not _farda or peso <= 0.0:
		return
	_empunhar(to_local(centro), minf(1.0, peso))
	juntas[0].mover()


func relaxar():
	ciclo.prontidao = 0.0
	figurino.instante = -INF
	_giro_cervical = 0.0
	_acompanhar = 0.0
	cabeca = Vector3.ZERO
	olhar = Vector2.ZERO
	ajuste_pulso = Vector3.ZERO
	angulo_pulso = Vector3.ZERO
	quadril = Vector3.ZERO
	torso = Vector3.ZERO
	suspeita = 0.0
	tensao = 0.0
	sorriso = 0.0
	espanto = 0.0
	ternura = 0.0
	piscar = 0.0
	iluminacao = 0.0
	inclinacao = 0.0
	patrulha = 0.0
	gesto = 0.0
	coleta = -1.0
	ereta = 0.0
	surpresa = 0.0
	abordagem = -1.0
	apoio = 0.0
	apoio_duto = 0.0
	mostrar = 0.0
	render_se = 0.0
	fechar_mao = 0.0
	paralisar = 0.0
	vento = 0.0
	retirar = 0.0
	passada = 0.66
	corrida = 0.0
	if joia != null:
		joia.hide()


func mao() -> Vector3:
	return maos[1].to_global(maos[1].pinca)


func _dobrar_perna(i: int, s: float, quadris: Vector3) -> void:
	var tornozelo := _pes[i].position
	var bacia := _cintura.position + quadris * s
	var reta := tornozelo - bacia
	var parte := 0.453 if _farda else 0.444
	var dobra := parte * parte - reta.length_squared() * 0.25
	var raio := sqrt(dobra if dobra > 0.014 else 0.014 * exp(dobra / 0.014 - 1.0))
	var abrir := minf(0.345, maxf(0.0, 0.075 - s * tornozelo.x) * 1.68)
	var frente := Vector3(s * (0.096 + abrir), 0, -1).slide(reta.normalized()).normalized()
	var joelho := bacia + reta * 0.5 + frente * raio
	_ligar(_coxas[i], bacia, joelho)
	_ligar(_canelas[i], joelho, tornozelo)
	_pes[i].alinhar(_canelas[i].basis)


func _ligar(no: Node3D, a: Vector3, b: Vector3) -> void:
	no.position = a
	no.quaternion = Quaternion(Vector3.DOWN, (b - a).normalized())
	no.scale.y = a.distance_to(b) / 0.45


func _manga(i: int, s: float):
	_bracos.append(_pivo(_busto, "Ombro%d" % i, Vector3(0.159 * s, 0.463, -0.003)))
	_cotovelos.append(_pivo(_bracos[i], "Cotovelo", Vector3(0, -0.308, 0)))
	_punhos.append(_pivo(_cotovelos[i], "Pulso", Vector3(0, -0.26, 0)))
	juntas.append(figurino.manga(_bracos[i], _cotovelos[i], i))
	var base := _punhos[i]
	if _farda and i == 0:
		base = _pivo(base, "Empunhadura")
	var dedos := Mao.new()
	base.add_child(dedos)
	dedos.preparar(s, figurino.modelo.get_meta("Mao%d" % i), _material)
	maos.append(dedos)
	if _farda and i == 0:
		var palma: Vector3 = (dedos._centros[3] + dedos._centros[6]).normalized()
		_eixo_da_mao = Basis(Quaternion(Vector3.DOWN, palma))
		base.basis = _eixo_da_mao.inverse()
		figurino.vestir(base, &"Lanterna")
		lente = _pivo(base, "Lente", Figurino.CABO + Vector3.FORWARD * Figurino.LENTE)


func _perna(i: int) -> void:
	_coxas.append(_pivo(self, "Coxa%d" % i))
	_canelas.append(_pivo(self, "Canela%d" % i))
	var pe := Sapato.new()
	pe.name = "Pe%d" % i
	add_child(pe)
	_pes.append(pe)
	juntas.append(figurino.perna(self, _coxas[i], _canelas[i], _calca, i, MEIO_QUADRIL))
	pe.calcar(figurino.vestir(pe, "Sapato%d" % i))
