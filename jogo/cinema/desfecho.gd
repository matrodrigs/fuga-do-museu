extends RefCounted

const Direcao = preload("res://cinema/direcao.gd")
const Personagem = preload("res://personagens/personagem.gd")
const Forma = preload("res://geometria/formas.gd")
const FUGA := 5.94
const EXPOSICAO := 2.3
const EMBARQUE := 4.7
const EPILOGO := 27.0
const CAPTURA := 4.18
const VIRADA := 0.87
const RETRATO := 3.556
const ORLA := Vector3(-1.48, -0.009, -3.74)
const CORTE := 0.716
const RITMO := 1.11
const PASSADA := Personagem.Trajeto.PASSADA_FUGA
const FREADA := 1.587
const ULTIMO_PASSO := 2.114
const CLOSE_BOLSA := 2.36
const ASSENTAR := 2.394
const VOLTAR := Vector3(-0.237, 0.0, -0.537)
const RENDICAO := 2.71
const ROSTO_NA_PORTA := Vector3(0.06, 0.165, 0.0)
const TEMPO_EM_CORRIDA := (FREADA + ASSENTAR) * 0.5

var jogo
var direcao: Direcao
var ativo := false
var ganhou := false
var epilogo := false
var duracao := 0.0
var caminho := Curve3D.new()
var travessia := preload("res://cinema/travessia.gd").new()
var fase: float
var porta: Node3D
var vao: Node3D
var vista_original: Transform3D
var sol := DirectionalLight3D.new()


func montar(palco) -> void:
	jogo = palco
	direcao = jogo.direcao
	direcao.baia.add_child(travessia)
	travessia.montar(jogo)
	porta = jogo.sala.batente.get_parent()
	vista_original = direcao.terraco.global_transform
	caminho.bake_interval = 0.021
	caminho.add_point(porta.to_local(jogo.Mapa.POSICOES.S) - ORLA, Vector3.ZERO, Vector3(-0.181, 0.0, -1.891))
	caminho.add_point(VOLTAR, Vector3(1.54, 0.0, 1.446))
	vao = Forma.grupo(porta, "Vestíbulo", Vector3.ZERO)
	var s = jogo.sala.galeria
	for sinal in [-1.0, 1.0]:
		var parede := Forma.grupo(vao, "Lambril", Vector3(sinal, 0.0, -0.061))
		Forma.caixa(parede, Vector3(sinal * 1.486, 1.772, -0.068), Vector3(3.07, 3.54, 0.286), s.escuro)
		for y in [0.073, 0.139, 0.931, 1.902, 2.545, 2.723]:
			Forma.caixa(parede, Vector3(1.48 * sinal, y, 0.093), Vector3(3.08, 0.038, 0.072), s.latao)
		for i in 4:
			Forma.caixa(
				parede, Vector3(sinal * (0.12 + 0.067 * i), 1.288, 0.125), Vector3(0.031, 2.545, 0.029), s.dourado
			)
		for y in [0.084, 0.182, 2.393, 2.552]:
			Forma.caixa(parede, Vector3(1.46 * sinal, y, -0.221), Vector3(3.11, 0.045, 0.055), s.latao)
		for i in 5:
			var x: float = sinal * (0.051 + i * 0.071)
			Forma.caixa(parede, Vector3(x, 1.232, -0.239), Vector3(0.045, 2.39, 0.065), s.verde)
			Forma.caixa(parede, Vector3(x, 1.232, -0.274), Vector3(0.012, 2.41, 0.011), s.latao)
		var arandela := Forma.grupo(parede, "Aplique", Vector3(0.687 * sinal, 1.629, -0.336))
		Forma.disco(arandela, 0.0, 0.132, 0.712, s.luz_quente)
		for y in [-0.386, 0.386]:
			Forma.disco(arandela, y, 0.16, 0.078, s.latao)
		for j in 9:
			var r := Vector3(0.137 * sin(j * TAU / 9.0), 0.0, 0.137 * cos(j * TAU / 9.0))
			Forma.caixa(arandela, r, Vector3(0.015, 0.717, 0.016), s.escuro)
		Forma.halo(arandela, Vector3(0.0, 0.0, -0.15), Vector2(1.528, 1.63), Color(1.0, 0.494, 0.166, 0.48))
		Forma.luz(arandela, Vector3(0, 0, -0.247), Color("ffb565"), 1.55, 3.25)
		var poste := Forma.grupo(parede, "Sanca", Vector3(0.745 * sinal, 1.557, 0.22))
		Forma.disco(poste, 0.0, 0.083, 0.587, s.luz_quente)
		for y in [-0.326, 0.326]:
			Forma.disco(poste, y, 0.122, 0.076, s.latao)
		for j in 8:
			var v := Vector3(0.085 * sin(j * PI * 0.25), 0.0, 0.085 * cos(j * PI * 0.25))
			Forma.caixa(poste, v, Vector3(0.015, 0.617, 0.016), s.latao)
		Forma.halo(poste, Vector3(0.0, 0.0, 0.133), Vector2(1.19, 1.33), Color(1.0, 0.54, 0.16, 0.52))
	Forma.caixa(vao, Vector3(0.0, 2.954, -0.08), Vector3(2.27, 0.938, 0.168), s.escuro)
	Forma.caixa(vao, Vector3(0.0, 0.026, 0.0), Vector3(1.69, 0.052, 0.187), s.latao)
	for i in 2:
		var p := -1.15 - 2.42 * i
		var lampiao := Forma.grupo(vao, "Lustre", Vector3(p, 2.23, 4.09))
		Forma.disco(lampiao, 0.0, 0.17, 0.588, s.luz_quente)
		for y in [-0.335, 0.335]:
			Forma.disco(lampiao, y, 0.191, 0.082, s.latao)
		Forma.disco(lampiao, 0.75, 0.023, 1.02, s.dourado)
		Forma.halo(lampiao, Vector3(0.0, 0.0, -0.21), Vector2(1.66, 1.66), Color(1.0, 0.527, 0.206, 0.5))
	_fundo_da_galeria()
	Forma.agrupar(vao)
	direcao.terraco.add_child(sol)
	sol.light_color = Color("ffe6b5")
	sol.rotation_degrees = Vector3(-41.0, -54.0, 0.0)
	sol.light_energy = 0.791
	sol.shadow_enabled = true
	sol.shadow_bias = 0.029
	sol.shadow_opacity = 0.52
	sol.directional_shadow_max_distance = 13.1
	sol.hide()
	vao.hide()


func _fundo_da_galeria() -> void:
	var s = jogo.sala.galeria
	var fundo := Forma.grupo(vao, "Janelas da ala sul", Vector3.ZERO)
	fundo.global_transform = Transform3D(Basis(Vector3.UP, PI), Vector3(4.71, 0.0, 4.974))
	Forma.caixa(fundo, Vector3(4.71, 2.39, -0.082), Vector3(17.44, 4.85, 0.156), s.escuro)
	for deslocamento in [0.0, 7.53]:
		var janela := Sprite3D.new()
		janela.texture = preload("res://arte/janela.png")
		janela.pixel_size = 7.48 / janela.texture.get_width()
		janela.transparent = false
		janela.modulate = Color("708d8b")
		janela.position = Vector3(deslocamento, 1.818, 0.016)
		janela.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fundo.add_child(janela)
	for y in [0.299, 3.39, 3.453]:
		Forma.caixa(fundo, Vector3(3.82, y, 0.063), Vector3(15.16, 0.044, 0.067), s.latao)
	for i in 5:
		var coluna := Forma.grupo(fundo, "Montante", Vector3(-3.737 + 3.761 * i, 1.84, 0.102))
		Forma.disco(coluna, 0.0, 0.168, 3.68, s.verde)
		for y in [-1.52, 1.225, 1.348, 1.604]:
			Forma.disco(coluna, y, 0.192, 0.064, s.latao)
		Forma.disco(coluna, 0.081, 0.041, 0.488, s.luz_quente).position.z = 0.222
		Forma.halo(coluna, Vector3(0.0, 0.081, 0.287), Vector2(0.9, 1.369), Color(1.0, 0.535, 0.164, 0.46))


func rumo_da_porta() -> float:
	var frente := caminho.sample_baked(0.068) - caminho.get_point_position(0)
	return porta.rotation.y + atan2(-frente.x, -frente.z)


func _passagem(aberta: bool) -> void:
	if aberta == vao.visible:
		return
	vao.visible = aberta
	jogo.sala.parede_saida.visible = not aberta
	direcao.terraco.global_transform = porta.global_transform.translated_local(ORLA) if aberta else vista_original


func iniciar(vitoria: bool) -> void:
	ativo = true
	ganhou = vitoria
	epilogo = ganhou and jogo.nivel == jogo.Mapa.ECLIPSE
	duracao = FUGA if ganhou else CAPTURA
	if epilogo:
		duracao = EPILOGO
	fase = jogo.passo[0]
	direcao.anterior = -0.1
	jogo.recorte.hide()
	if not ganhou and jogo.partida.mapa.ponte:
		var ponte = jogo.sala.ala.ponte
		ponte.girar(3, 0.68 * ponte.TEMPO)
	for a in jogo.atores:
		a.relaxar()
	rodar(0.0)


func em_cena() -> bool:
	return ativo and jogo.tempo_modo < duracao


func pular() -> void:
	if em_cena():
		jogo.tempo_modo = duracao + 0.75
		direcao.anterior = jogo.tempo_modo
		jogo.som.parar_efeitos()
		rodar(jogo.tempo_modo)
		jogo._direcionar(jogo.alvo_luz)
		jogo.hud.limpar()


func sair() -> void:
	if not ativo:
		return
	ativo = false
	if epilogo:
		travessia.sair()
	jogo.som.parar_efeitos()
	epilogo = false
	_passagem(false)
	direcao.terraco.enquadrar_fundo(false)
	sol.hide()


func rodar(t: float) -> void:
	var ladra: Personagem = jogo.atores[0]
	var inspetora: Personagem = jogo.atores[1]
	direcao.claridade = 0.0
	direcao.reflexo = 0.0
	direcao.facho = 0.0
	var final := epilogo and t >= EXPOSICAO
	direcao.exposicao.visible = final and t < EMBARQUE
	direcao.baia.visible = final and t >= EMBARQUE
	ladra.visible = not final
	direcao.terraco.visible = ganhou and not final
	sol.visible = ganhou and t >= VIRADA and not final
	jogo.sala.visible = not ganhou or t < VIRADA or direcao.exposicao.visible
	direcao.poeira.visible = not direcao.baia.visible
	inspetora.visible = not ganhou
	_passagem(ganhou and t < VIRADA)
	jogo.lanterna.visible = inspetora.visible
	jogo.halo.visible = inspetora.visible
	if direcao.exposicao.visible:
		direcao.exposicao.rodar(t - EXPOSICAO)
	elif direcao.baia.visible:
		travessia.rodar(t)
	elif ganhou:
		_fuga(t, ladra)
	else:
		_captura(t, ladra, inspetora)
	direcao.anterior = t


func _apoiar_ladra(
	ladra: Personagem, i: int, local: Vector3, rumo: float, peso: float, elevar: float, ponta: float
) -> void:
	var alvo: Vector3 = direcao.terraco.to_global(local)
	ladra.ciclo.firmar(
		i, ladra.to_local(alvo), direcao.terraco.rotation.y + rumo - ladra.rotation.y, peso, elevar, ponta
	)


func _curva(i: int, deslocamento: float) -> Vector3:
	var contato := deslocamento + 0.253 * PASSADA
	var limite := caminho.get_baked_length()
	var x := clampf(contato, 0.0, limite)
	var p := caminho.sample_baked(x, true)
	var avanco := (
		(caminho.sample_baked(minf(limite, x + 0.068)) - caminho.sample_baked(maxf(0.0, x - 0.068))).normalized()
	)
	return p + avanco * (contato - x) + avanco.cross(Vector3.UP) * (0.066 * (2.0 * i - 1.0))


func _frear(ladra: Personagem, t: float, avanco: float, angulo: float) -> void:
	for i in 2:
		var u := fposmod(fase / PI + avanco / PASSADA + i, 2.0)
		var peso := 1.0 - smoothstep(0.646, 0.925, u) + smoothstep(1.728, 2.0, u)
		var pisada := avanco - PASSADA * (u if u < 1.0 else u - 2.0)
		_apoiar_ladra(ladra, i, _curva(i, pisada), angulo, peso, -0.1, 0.0)
	if t < 1.709:
		return
	var lado := Vector3(-0.192, 0.0, -0.743)
	var primeiro := smoothstep(1.709, ULTIMO_PASSO, t)
	var segundo := smoothstep(2.092, 2.443, t)
	var fim := smoothstep(2.408, 2.765, t)
	var esquerdo := _curva(0, 5.5 * PASSADA).lerp(lado, primeiro)
	var direito := _curva(1, 6.5 * PASSADA)
	var postura := Basis(Vector3.UP, 3.33)
	esquerdo = esquerdo.lerp(VOLTAR + postura * Vector3(-0.115, 0.0, -0.163), fim)
	direito = direito.lerp(VOLTAR + postura * Vector3(0.115, 0.0, 0.123), segundo)
	var levantar := 0.133 * sin(PI * primeiro) + 0.063 * sin(PI * fim)
	var ponta := 0.655 * (1.0 - primeiro) + 0.204 * sin(PI * fim)
	_apoiar_ladra(
		ladra,
		0,
		esquerdo,
		lerpf(0.59, 1.762, primeiro) + 1.568 * fim,
		smoothstep(1.709, 1.817, t),
		levantar,
		ponta
	)
	var apoio := smoothstep(1.742, 1.824, t)
	var ponta_d := 0.286 * sin(PI * segundo)
	_apoiar_ladra(ladra, 1, direito, lerpf(0.824, 3.33, segundo), apoio, 0.082 * sin(PI * segundo), ponta_d)


func _fuga(tempo: float, ladra: Personagem) -> void:
	direcao._sinal(tempo, 0.284, "batente")
	direcao._sinal(tempo, 2.489, "fecho")
	direcao._sinal(tempo, 3.33, "tecido")
	direcao._sinal(tempo, 4.24, "brilho")
	var t := tempo + 0.74
	direcao.terraco.atualizar(tempo)
	var giro := smoothstep(1.788, 2.863, tempo)
	var freio := 1.0 - smoothstep(FREADA, ASSENTAR, tempo)
	var q := clampf((tempo - FREADA) / (ASSENTAR - FREADA), 0.0, 1.0)
	var dist: float = caminho.get_baked_length()
	var avanco: float = (
		clampf(
			(minf(tempo, ASSENTAR) - (ASSENTAR - FREADA) * q * q * q * (1.0 - q * 0.5)) / TEMPO_EM_CORRIDA,
			0.0,
			1.0
		)
		* dist
	)
	var corpo := caminho.sample_baked(avanco, true)
	var frente := caminho.sample_baked(minf(dist, avanco + 0.068))
	var tras := caminho.sample_baked(maxf(0.0, avanco - 0.041))
	var tangente := tras.direction_to(frente)
	var angulo := atan2(-tangente.x, -tangente.z)
	_passos_da_fuga(tempo, dist)
	ladra.position = direcao.terraco.to_global(corpo)
	ladra.rotation.y = direcao.terraco.rotation.y + lerp_angle(angulo, 3.33, giro)
	ladra.ereta = 0.63 + 0.37 * (1.0 - freio)
	ladra.corrida = freio
	ladra.passada = PASSADA
	var ver := smoothstep(3.095, 4.374, tempo)
	var subir := smoothstep(5.367, 6.23, t)
	var respirar := sin(t * 2.23)
	ladra.vento = 0.48 + 0.18 * respirar + 0.061 * freio
	ladra.apoio = smoothstep(0.071, 0.321, tempo) * (1.0 - smoothstep(0.507, 0.786, tempo))
	if ladra.apoio > 0.0:
		var soltar := smoothstep(0.444, 0.584, tempo)
		var puxar := 0.051 * (1.0 - smoothstep(0.213, 0.319, tempo))
		ladra.batente = ladra.to_local(
			porta.to_global(
				Vector3(
					-0.8011 + puxar + 0.0012 * smoothstep(0.32, 0.45, tempo) + 0.153 * soltar,
					1.387 - 0.063 * soltar,
					-0.024 - 0.067 * soltar
				)
			)
		)
		var recolher := smoothstep(0.447, 0.602, tempo)
		ladra.batente = ladra.batente.lerp(Vector3(-0.389, 1.136, 0.214), recolher)
	ladra.mostrar = clampf((tempo - 3.047) / 1.416, 0.0, 1.0)
	ladra.retirar = clampf((tempo - 2.204) / 0.818, 0.0, 1.0)
	ladra.ajuste_pulso = Vector3(
		0.053 + 0.024 * subir, 0.001 + 0.018 * subir, -0.048 + 0.015 * subir + 0.009 * respirar
	)
	ladra.angulo_pulso = Vector3(
		0.041 + 0.007 * subir, -0.042 - 0.033 * subir, -0.046 - 0.055 * subir + 0.015 * respirar
	)
	ladra.fechar_mao = 0.41 * (1.0 - ver)
	ladra.inclinacao = -0.094 * sin(giro * PI) + 0.144 * ladra.apoio
	ladra.torso = Vector3(
		-0.036 * freio + 0.028 * (1.0 - smoothstep(0.0, 0.175, tempo)) - 0.048 * sin(giro * PI),
		0.275 * sin(giro * PI),
		-0.025 * ver + 0.042 * freio
	)
	ladra.cabeca = ROSTO_NA_PORTA * freio + Vector3(
		-0.287 * giro + 0.085 * ver + 0.375 * subir,
		0.51 * sin(PI * giro) - 0.31 * ladra.apoio - 0.718 * ver + 0.567 * subir,
		0.092 * ver - 0.084 * subir
	)
	ladra.olhar = Vector2(0.39 * giro + 0.482 * ver - 0.66 * subir, -0.87 * giro - 0.066 * ver + 1.33 * subir)
	ladra.piscar = 1.0 - smoothstep(0.015, 0.136, absf(t - 5.54))
	ladra.suspeita = -0.459 * ver
	ladra.ternura = 0.82 * ver
	ladra.tensao = 0.61 * freio
	ladra.sorriso = 4.89 * smoothstep(4.32, 5.28, t)
	ladra.iluminacao = 0.14 * ver + 0.201 * exp(-pow((t - 4.99) / 0.26, 2.0))
	_frear(ladra, tempo, avanco, angulo)
	ladra.posar(t, fase + PI * avanco / PASSADA, freio)
	_enquadrar_fuga(ladra, tempo, t)


func _passos_da_fuga(tempo: float, dist: float) -> void:
	if tempo >= CLOSE_BOLSA:
		return
	var primeiro := 1.0 - fposmod(fase / PI, 1.0)
	for n in 6:
		var marca := (n + primeiro) * PASSADA * TEMPO_EM_CORRIDA / dist
		direcao._sinal(tempo, marca, "corrida")
	direcao._sinal(tempo, 1.824, "corrida", -1.6)
	direcao._sinal(tempo, ULTIMO_PASSO, "corrida", -4.1)


func _enquadrar_fuga(ladra: Personagem, tempo: float, t: float) -> void:
	var origem: Vector3 = direcao.terraco.ORIGEM
	direcao.terraco.enquadrar_fundo(true, tempo >= RETRATO)
	direcao.poeira.position = ladra.position + Vector3(0.18, 1.579, 0.235)
	if tempo < VIRADA:
		var f := clampf(tempo / VIRADA, 0.0, 1.0)
		var cam := porta.to_global(Vector3(-1.453 - 0.814 * f, 0.588 + 0.729 * f, -2.559 - 0.096 * f))
		var alvo: Vector3 = (
			ladra.position
			+ Vector3.UP * (1.061 + 0.134 * f)
			+ porta.global_basis * Vector3(-0.277 + 0.26 * f, 0.0, -0.188 - 0.254 * f)
		)
		direcao._tomada(cam, alvo, 41.96 - 2.51 * f, ladra._busto.global_position, 0.72, 0.968, -0.075, 0.976)
	elif tempo < CLOSE_BOLSA:
		var u: float = direcao._mov(tempo, VIRADA, 3.066)
		var alvo := origem + Vector3(0.919 - 1.089 * u, 1.072 - 0.033 * u, 1.61 - 2.113 * u)
		var cam := origem + Vector3(0.014 - 1.158 * u, 0.631 + 0.51 * u, 6.698 - 1.991 * u)
		direcao._tomada(cam, alvo, 33.61 - 3.091 * u, ladra._busto.global_position, 0.611, 0.95, -0.03, 0.961)
	elif tempo < RETRATO:
		var u: float = direcao._mov(tempo, CLOSE_BOLSA, RETRATO)
		var arco := smoothstep(3.073, 3.82, tempo)
		var estojo: Vector3 = ladra._busto.to_global(ladra.figurino.BOLSA)
		var alvo := estojo + Vector3(-0.025 - 0.079 * arco, 0.059 + 0.137 * arco, 0.048)
		var cam := alvo + Vector3(-0.675 + 0.282 * u, 0.283 + 0.055 * u, 0.739 + 0.023 * u)
		var foco := estojo.lerp(ladra.joia.global_position, smoothstep(2.915, 3.33, tempo))
		direcao._tomada(cam, alvo, 24.1 + 3.04 * arco, foco, 0.645, 0.961, 0.23, 0.951)
	else:
		var u: float = direcao._mov(t, 3.806, 6.49)
		var quadro := smoothstep(5.97, 7.30, t)
		var alvo := origem + Vector3(-0.474 + 0.121 * u - 0.514 * quadro, 1.405 + 0.11 * u, -0.512)
		var cam := origem + Vector3(-1.336 + 0.227 * u, 1.376 + 0.213 * u, 2.256 - 0.464 * u + 0.163 * quadro)
		var foco: Vector3 = ladra._rosto.global_position
		foco = foco.lerp(ladra.joia.global_position, 0.676 * sin(PI * smoothstep(4.289, 5.52, t)))
		direcao.brilhar(ladra.joia, 0.95 * exp(-pow((t - 4.984) / 0.169, 2.0)), ladra.joia.brilho)
		direcao._tomada(cam, alvo, 26.45 - 3.26 * u + 5.21 * quadro, foco, 1.472, 0.967, 0.29, 0.932)


func _passos_da_abordagem(inspetora: Personagem, tempo: float, repouso: float):
	var rumo := -2.257
	var chegada := smoothstep(-0.166, 0.089, tempo)
	var passo := smoothstep(0.124, 0.523, tempo)
	var freio := smoothstep(0.486, 0.86, tempo)
	var apoio := Vector3(-1.27, 0.0, -0.533)
	var esquerdo := Vector3(-1.682, 0.0, -0.764).lerp(apoio, chegada)
	esquerdo = esquerdo.lerp(Vector3(-0.948, 0.0, -0.448), freio)
	var direito := Vector3(-1.839, 0, -0.651).lerp(Vector3(-0.807, 0.0, -0.028), passo)
	var arco := sin(PI * chegada)
	var recuar := sin(PI * freio)
	inspetora.ciclo.firmar(
		0,
		inspetora.to_local(esquerdo),
		rumo - inspetora.rotation.y,
		1.0,
		0.069 * arco + 0.093 * recuar,
		-0.193 * arco + 0.431 * recuar
	)
	inspetora.ciclo.firmar(
		1,
		inspetora.to_local(direito),
		lerpf(-2.041, -2.468, passo) - inspetora.rotation.y,
		1.0,
		0.132 * sin(PI * passo),
		0.512 * sin(TAU * passo) + 0.214 * sin(PI * passo)
	)
	inspetora.quadril = Vector3(0.037 * (freio - repouso), -0.024 * recuar, 0.028 * repouso)


func _passos_da_rendicao(ladra: Personagem, t: float):
	var recuo := smoothstep(2.488, 2.983, t)
	var assentar := smoothstep(2.972, 3.372, t)
	for i in 2:
		var u := recuo if i == 0 else assentar
		var pe := Personagem.Locomocao.base_pe(i, false, 1.0)
		var de := Vector3(0.773, 0, 0.296) + Basis(Vector3.UP, 1.603) * pe
		var para := Vector3(0.891, 0, 0.361) + Basis(Vector3.UP, 2.798) * pe
		var local := ladra.to_local(de.lerp(para, u))
		var giro := lerpf(1.603, 2.798, u) - ladra.rotation.y
		var arco := sin(PI * u)
		ladra.ciclo.firmar(i, local, giro, 1.0, arco * (0.082 if i == 0 else 0.046), arco * 0.246)


func _captura(tempo: float, ladra: Personagem, inspetora: Personagem) -> void:
	direcao._sinal(tempo, 0.012, "lanterna")
	direcao._sinal(tempo, 0.089, "bota")
	direcao._sinal(tempo, 0.523, "bota")
	direcao._sinal(tempo, 0.85, "tecido")
	direcao._sinal(tempo, 2.615, "tecido")
	var t := tempo * RITMO + CORTE
	var a := smoothstep(0.026, 0.703, t)
	var aperto := smoothstep(0.62, 1.51, t)
	var pare := smoothstep(1.29, 1.869, t)
	var costas := smoothstep(2.54, 3.239, t)
	var susto := smoothstep(0.51, 0.75, t) * (1.0 - smoothstep(3.084, 3.86, t))
	var render := smoothstep(3.143, 4.08, t)
	var olhar := smoothstep(4.022, 4.56, t)
	var assumir := smoothstep(4.71, 5.66, t)
	var repouso := smoothstep(3.28, 4.79, t)
	var baixar := smoothstep(3.272, 4.52, t)
	var piscar := 1.0 - smoothstep(0.012, 0.119, absf(t - 4.618))
	direcao.facho = a * (1.0 - 0.67 * baixar)
	var avanco := smoothstep(0.458, 0.868, t) * (1.0 - smoothstep(1.366, 1.611, t))
	ladra.position = Vector3(0.773 + 0.118 * costas, 0.0, 0.296 + 0.065 * costas)
	inspetora.position = Vector3(-1.634, 0.0, -0.631).lerp(Vector3(-0.87, 0.0, -0.23), aperto)
	inspetora.rotation.y = -2.054 - 0.348 * pare + 0.267 * repouso
	ladra.rotation.y = 1.603 + 1.195 * costas
	inspetora.tensao = 0.85 * a - 0.32 * repouso
	inspetora.suspeita = 0.824 * pare
	inspetora.abordagem = tempo
	inspetora.paralisar = pare * (1.0 - 0.78 * repouso)
	inspetora.patrulha = minf(a * 0.47 + 0.58 * aperto, 1.0) * (1.0 - 0.98 * baixar)
	inspetora.cabeca = Vector3(
		-0.024 * a - 0.032 * pare + 0.03 * costas, 0.258 * pare - 0.239 * repouso, -0.052 * pare
	)
	inspetora.olhar = Vector2(-0.54 * aperto + 0.12 * repouso, -0.087 * a + 0.025 * costas)
	inspetora.piscar = 1.0 - smoothstep(0.016, 0.094, absf(t - 2.283))
	inspetora.iluminacao = 0.171 * pare
	var primeiro := smoothstep(0.62, 1.51, CORTE + 0.089 * RITMO)
	var segundo := smoothstep(0.62, 1.51, CORTE + 0.523 * RITMO)
	inspetora.passada = Vector2(0.764, 0.401).length() * (segundo - primeiro)
	_passos_da_abordagem(inspetora, tempo, repouso)
	inspetora.posar(t, PI * (aperto - primeiro) / (segundo - primeiro), avanco)
	var sobressalto := sin(PI * smoothstep(CORTE, 1.553, t))
	ladra.inclinacao = 0.046 * susto - 0.057 * sobressalto
	ladra.ereta = 1.0
	ladra.surpresa = 1.0
	ladra.abordagem = tempo
	ladra.torso = Vector3(0.098 * susto - 0.029 * render, 0.069 * susto, -0.021 * costas)
	ladra.quadril = Vector3(-0.021 * susto, 0.0, 0.041 * susto)
	ladra.torso += Vector3(0.062, -0.092, 0.039) * sobressalto
	ladra.quadril += Vector3(-0.024, -0.018, 0.028) * sobressalto
	ladra.quadril.x += 0.037 * sin(PI * costas)
	ladra.render_se = render
	ladra.cabeca = Vector3(
		0.009 * susto + 0.04 * render - 0.308 * olhar + 0.21 * assumir,
		-0.147 * a - 0.166 * costas + 0.218 * olhar - 0.33 * assumir,
		0.083 * susto - 0.123 * render + 0.09 * assumir
	)
	ladra.piscar = maxf(piscar, 1.0 - smoothstep(0.015, 0.085, absf(t - 2.935)))
	ladra.olhar = Vector2(
		-0.044 * a + 0.76 * costas - 0.44 * olhar + 0.37 * assumir, 0.117 * susto - 0.847 * olhar + 0.88 * assumir
	)
	ladra.espanto = 0.91 * susto
	ladra.cabeca.x -= 0.095 * sobressalto
	ladra.cabeca.y += 0.107 * smoothstep(1.694, 2.966, t) * (1.0 - render)
	ladra.olhar += Vector2(-0.173 * sobressalto, -0.195 * sin(PI * smoothstep(0.735, 1.841, t)))
	ladra.ternura = 0.49 * olhar
	ladra.tensao = 0.74 * a - 0.67 * render
	ladra.suspeita = -0.89 * assumir
	ladra.sorriso = -4.8 * render + 4.6 * assumir
	ladra.iluminacao = 0.26 * aperto + 0.5 * exp(-pow((t - 2.93) / 0.273, 2.0))
	_passos_da_rendicao(ladra, t)
	ladra.posar(t, 0.0, 0.0)
	_enquadrar_captura(ladra, inspetora, t, costas, baixar)


func _enquadrar_captura(ladra: Personagem, inspetora: Personagem, t: float, costas: float, baixar: float) -> void:
	var quadro := smoothstep(4.864, 5.958, t)
	var alvo_luz: Vector3 = ladra.position + Vector3(0.076, 1.442 + 0.129 * costas, 0.265)
	alvo_luz = alvo_luz.lerp(inspetora.position + Vector3(1.349, 0.037, 0.709), baixar)
	jogo.alvo_luz = alvo_luz
	var clarao := exp(-pow((t - 2.73) / 0.16, 2.0))
	direcao.claridade = 0.737 * clarao
	if t < 1.619:
		var u: float = direcao._mov(t, CORTE, 1.619)
		var alvo := Vector3(-0.282 + 0.32 * u, 1.195 + 0.082 * u, 0.0)
		var cam := Vector3(0.138 - 0.517 * u, 1.291 + 0.048 * u, 3.939 - 0.44 * u)
		direcao.poeira.position = alvo
		direcao._tomada(cam, alvo, 31.3, alvo, 1.16, 0.966, -0.11, 0.951)
	elif t < RENDICAO:
		var u: float = direcao._mov(t, 1.619, RENDICAO)
		var alvo: Vector3 = inspetora.position + Vector3(0.275 - 0.04 * u, 1.485 + 0.113 * u, 0.103)
		var cam := alvo + Vector3(1.36 + 0.167 * u, -0.157 + 0.099 * u, 1.924 - 0.664 * u)
		direcao.poeira.position = alvo
		jogo.alvo_luz = alvo_luz.lerp(cam, smoothstep(2.213, RENDICAO, t))
		direcao._tomada(cam, alvo, 26.44 - 1.73 * u, inspetora._rosto.global_position, 1.464, 0.96, 0.022, 0.953)
		direcao.brilhar(inspetora.lente, 0.98 * exp(-pow((t - 2.619) / 0.18, 2.0)))
	else:
		var u: float = direcao._mov(t, RENDICAO, 5.182)
		var alvo: Vector3 = (
			ladra.position
			+ Vector3(-0.23 + 0.146 * u - 0.514 * quadro, 1.431 + 0.046 * costas - 0.031 * quadro, 0.0)
		)
		var cam: Vector3 = (
			ladra.position
			+ Vector3(-2.142 + 1.132 * u, -0.231 + 0.04 * u, 2.256 - 0.627 * u + 0.724 * quadro)
			+ Vector3.UP * alvo.y
		)
		direcao.poeira.position = alvo
		direcao._tomada(
			cam, alvo, 29.3 - 0.88 * u + 3.8 * quadro, ladra._rosto.global_position, 1.65, 0.963, 0.11, 0.922
		)
