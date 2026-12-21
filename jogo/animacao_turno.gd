extends RefCounted

const Museu = preload("res://cenarios/museu.gd")
const Mapa = preload("res://logica/mapa.gd")
const Trajeto = preload("res://personagens/trajeto.gd")
const Personagem = preload("res://personagens/personagem.gd")

const RITMO_COLETA := 0.696

var antes: Dictionary
var depois: Dictionary
var origens: Array[Vector3]
var destinos: Array[Vector3]
var angulos: Array[float]
var trilhas: Array[Trajeto] = [null, null]
var passos := [0, 0]
var tempo := 0.0
var rebobinando := false
var retorno := 0.0
var duracao: float
var duracao_ladra: float
var escolha_em: float
var inicio_inspetora: float
var duracao_inspetora := 0.47
var inicio_giro := INF
var girando := false
var chegou := false
var espera: bool
var coleta: bool
var nota: bool
var usa_duto: bool
var captura_direta: bool

var _jogo
var _ponto_de_volta: float
var _contato: float
var _estimulo: bool
var _duracao_volta: float
var _saida_aberta: bool
var _fuga: bool
var _captura: bool
var _destravar: bool
var _passagem: bool
var _rumo_inspetora: float
var _luz_inicial: Vector3
var _alvo_final: Vector3


func _init(palco, anterior: Dictionary, proximo: Dictionary):
	_jogo = palco
	antes = anterior
	depois = proximo
	var ladra: Personagem = palco.atores[0]
	var inspetora: Personagem = palco.atores[1]
	espera = antes.ladra == depois.ladra
	coleta = depois.broche and not antes.broche
	usa_duto = Mapa.liga(Mapa.DUTO, antes.ladra, depois.ladra)
	_destravar = antes.abrindo == "" and depois.abrindo != ""
	_passagem = Mapa.liga(palco.partida.mapa.porta, antes.ladra, depois.ladra)
	_captura = depois.fim == "captura"
	_fuga = depois.fim == "fuga"
	captura_direta = _captura and antes.policial == depois.ladra
	nota = not espera and not captura_direta and depois.ladra in palco.partida.mapa.notas
	var posicoes: Dictionary = palco.partida.mapa.posicoes
	origens = [posicoes[antes.ladra], posicoes[antes.policial]]
	destinos = [posicoes[depois.ladra], posicoes[depois.policial]]
	angulos = [ladra.rotation.y, inspetora.rotation.y]
	_luz_inicial = inspetora.to_local(palco.alvo_luz)
	if coleta:
		var vitrine = palco.sala.vitrine
		ladra.encaixe = vitrine.encaixe() - destinos[0]
		ladra.borda = vitrine.to_global(vitrine.BORDA) - destinos[0]
	if captura_direta and not usa_duto:
		destinos[0] = destinos[0].move_toward(origens[0], 0.68)
	elif _captura and not captura_direta:
		destinos[1] = destinos[1].move_toward(origens[1], 0.71)
	_alvo_final = destinos[0] if _captura else palco.alvo_da_lanterna(depois)
	_rumo_inspetora = Mapa.rumo(destinos[1], _alvo_final)
	if _captura and not captura_direta:
		_rumo_inspetora = Mapa.rumo(origens[1], destinos[1])
	duracao_ladra = 1.653 if usa_duto else (0.118 if _captura else 0.36)
	if not espera and not usa_duto:
		var rumo := Mapa.rumo(origens[0], destinos[0])
		if _fuga:
			rumo = palco.desfecho.rumo_da_porta()
		elif coleta:
			rumo = 0.0
		trilhas[0] = Trajeto.new(
			origens[0], destinos[0], angulos[0], rumo, false, antes.alerta or _fuga, _fuga, captura_direta
		)
		duracao_ladra = trilhas[0].duracao
	var flagrante: bool = not antes.alerta and depois.alerta
	_estimulo = coleta or nota or antes.flor != depois.flor or flagrante
	_contato = duracao_ladra
	if coleta:
		_contato += 0.246 / RITMO_COLETA
	elif nota or antes.flor != depois.flor:
		_contato = trilhas[0].pisada_na_placa(0.56)
	elif flagrante:
		if usa_duto:
			_contato *= 0.681
		elif espera:
			_contato = 0.042
		else:
			var raio := clampf(0.18 * origens[1].distance_to(destinos[0]), 0.396, 0.847)
			_contato = trilhas[0].entrada_no_feixe(raio)
	if origens[1] != destinos[1]:
		var investigar: bool = (nota or antes.eco > 0) and origens[1].distance_to(destinos[1]) > 4.0
		var correr: bool = depois.alerta or investigar
		trilhas[1] = Trajeto.new(
			origens[1], destinos[1], angulos[1], _rumo_inspetora, true, correr, false, _captura
		)
		duracao_inspetora = trilhas[1].duracao
	elif not captura_direta:
		var giro := absf(angle_difference(angulos[1], _rumo_inspetora))
		duracao_inspetora = maxf(0.47, 0.201 + 0.136 * giro)
		if _destravar:
			duracao_inspetora = 0.812 + 0.061 * giro
	inicio_inspetora = _inicio_reacao()
	var corte := 0.116 if _captura else 0.0
	duracao = duracao_ladra if _fuga or captura_direta else inicio_inspetora + duracao_inspetora - corte
	if coleta and not captura_direta and not _captura:
		duracao = maxf(duracao, duracao_ladra + 0.881 / RITMO_COLETA)
	if palco.partida.mapa.ponte and depois.fim == "":
		inicio_giro = duracao
		duracao += palco.sala.ala.ponte.TEMPO
	var janela := 0.22 if inicio_giro < INF else 0.43
	escolha_em = maxf(_contato, duracao - janela) if depois.fim == "" else duracao


func _inicio_reacao() -> float:
	if _fuga or captura_direta:
		return duracao_ladra
	if _estimulo:
		return _contato + 0.15
	if espera:
		return 0.12
	if _captura:
		return maxf(0.16, duracao_ladra - 0.26)
	var cruzamento := minf(duracao_ladra * 0.70, duracao_inspetora * 0.83)
	return maxf(0.26, duracao_ladra - cruzamento)


func rebobinar(saida_aberta: bool) -> void:
	rebobinando = true
	_saida_aberta = saida_aberta
	_ponto_de_volta = minf(tempo, duracao)
	_duracao_volta = clampf(0.55 + 0.1 * _ponto_de_volta, 0.55, 1.05)
	for i in 2:
		_jogo.atores[i].position = origens[i]
		_jogo.atores[i].rotation.y = angulos[i]
	avancar(0.0)


func avancar(dt: float) -> bool:
	if rebobinando:
		retorno = minf(1.0, retorno + dt / _duracao_volta)
		var u := retorno - 0.45 * sin(TAU * retorno) / TAU
		tempo = _ponto_de_volta * (1.0 - u)
	else:
		tempo += dt
	var ladra: Personagem = _jogo.atores[0]
	if coleta:
		ladra.coleta = (tempo - duracao_ladra) * RITMO_COLETA
		var reconhecer := smoothstep(-0.065, 0.218, ladra.coleta) * (1.0 - smoothstep(0.368, 0.687, ladra.coleta))
		ladra.ternura = 0.81 * reconhecer
		ladra.sorriso = 0.44 * reconhecer * smoothstep(0.18, 0.346, ladra.coleta)
	var no_destino := tempo >= _contato
	if rebobinando:
		if chegou and not no_destino:
			_jogo.som.acompanhar(antes)
		chegou = no_destino
		_reverter_sala()
	elif not chegou and no_destino:
		_chegada()
	var progresso := clampf(tempo / duracao_ladra, 0.0, 1.0)
	var reacao := clampf((tempo - inicio_inspetora) / duracao_inspetora, 0.0, 1.0)
	_mover(1, reacao, dt)
	_mover(0, progresso, dt)
	if _destravar or _passagem or antes.abrindo != "":
		_abrir_passagem(progresso, reacao, dt)
	_iluminar(reacao)
	if coleta:
		_jogo.sala.vitrine.retirar(ladra.coleta, ladra.maos[1])
		if tempo >= duracao:
			ladra.coleta = -1.0
			_jogo.sala.vitrine.cristal.position.y = 0.0
	if inicio_giro < INF:
		var ponte = _jogo.sala.ala.ponte
		var aviso: float = inicio_giro - ponte.PREPARO
		if not rebobinando and tempo >= aviso and tempo - dt < aviso:
			_jogo.som.efeito("trava")
		if tempo >= inicio_giro and not girando and not rebobinando:
			_jogo.som.efeito("giro")
		girando = tempo >= inicio_giro
		if tempo >= aviso or rebobinando:
			ponte.girar(antes.turno, tempo - inicio_giro)
	return retorno >= 1.0 if rebobinando else tempo >= duracao


func _reverter_sala() -> void:
	var sala: Museu = _jogo.sala
	var desde := maxf(0.0, tempo - _contato)
	if antes.flor != depois.flor:
		sala.ala.portoes.pisar(depois.ladra, depois.flor, desde)
	if nota or antes.eco != depois.eco:
		var restam: int = depois.eco if chegou else antes.eco
		if nota:
			sala.ala.vitrola.tocar(depois.ladra, restam, desde)
		else:
			sala.ala.vitrola.compasso(restam)
		_jogo.som.gramofone(restam > 0)
	if coleta or antes.flor != depois.flor:
		var inicio: bool = _jogo.partida.saida_livre()
		sala.saida_aberta = _saida_aberta if chegou else inicio
		sala.batente.rotation.y = move_toward(
			-1.41 if inicio else 0.0, -1.41 if _saida_aberta else 0.0, desde * 1.76
		)


func _abrir_passagem(progresso: float, reacao: float, dt: float) -> void:
	var curso := 1.0
	if antes.abrindo != "":
		curso -= smoothstep(0.761, 1.0, reacao)
	elif _destravar:
		var toque := inicio_inspetora + 0.539 * duracao_inspetora
		if not rebobinando and tempo >= toque and tempo - dt < toque:
			_jogo.som.efeito("porta")
		curso = inverse_lerp(0.539, 0.973, reacao)
	elif _passagem:
		curso = smoothstep(0.09, 0.366, progresso) - smoothstep(0.741, 1.0, progresso)
	_jogo.sala.abrir_passagem(curso)


func _chegada():
	chegou = true
	if nota:
		_jogo.som.efeito("agulha")
		_jogo.som.gramofone(true)
		_jogo.sala.ala.vitrola.tocar(depois.ladra, _jogo.partida.mapa.duracao_eco)
	if antes.flor != depois.flor:
		_jogo.som.efeito("flor" if depois.flor else "flor_volta")
		_jogo.sala.ala.portoes.pisar(depois.ladra, depois.flor)
	_jogo.sala.saida_aberta = _jogo.partida.saida_livre()
	if coleta:
		_jogo.brilho = 1.0
		_jogo.som.efeito("joia", -3.5)
	_jogo.som.acompanhar(depois)
	if not antes.alerta and depois.alerta:
		_jogo.som.efeito("alarme", -2.0 if coleta else 0.0)


func _iluminar(reacao: float):
	var alvo: Vector3 = _jogo.atores[0].position + Vector3.UP * 1.01 if _captura else _alvo_final
	var pos := _luz_inicial
	var distancia := Vector2(alvo.x - destinos[1].x, alvo.z - destinos[1].z).length()
	var destino := Vector3(0.0, alvo.y, -maxf(0.53, distancia))
	if captura_direta:
		pos = pos.lerp(Vector3(0.0, 1.04, -1.29), smoothstep(0.55, 1.0, tempo / duracao_ladra))
	elif not _fuga:
		if origens[1] != destinos[1]:
			pos = pos.lerp(
				Vector3(0.0, 0.019, -1.292 if nota or antes.eco > 0 else -3.204), smoothstep(0.0, 0.39, reacao)
			)
			pos = pos.lerp(destino, smoothstep(0.61, 1.0, reacao))
		elif _destravar:
			var fecho: Vector3 = _jogo.atores[1].to_local(_jogo.sala.fecho.global_position)
			pos = pos.lerp(fecho, smoothstep(0.354, 0.598, reacao))
			pos = pos.lerp(destino, smoothstep(0.68, 1.0, reacao))
		else:
			pos = pos.lerp(destino, smoothstep(0.25, 1.0, reacao))
	_jogo.alvo_luz = _jogo.atores[1].to_global(pos)


func _prontidao(i: int) -> float:
	var alerta := float(antes.alerta)
	if not antes.alerta and depois.alerta:
		if coleta and i == 0:
			alerta = smoothstep(0.67, 0.84, _jogo.atores[0].coleta)
		else:
			alerta = smoothstep(_contato, inicio_inspetora + 0.24, tempo)
	if _captura or _fuga:
		alerta *= 1.0 - smoothstep(duracao - 0.36, duracao, tempo)
	return alerta


func _girar_inspetora(inspetora: Personagem, u: float) -> float:
	var v := clampf((tempo / duracao_ladra - 0.16) / 0.815, 0.0, 1.0) if captura_direta else u
	var abaixar := 0.0
	if _destravar:
		v = minf(1.0, u / 0.615)
		abaixar = smoothstep(0.352, 0.637, u) * (1.0 - smoothstep(0.703, 1.0, u))
	var ang := Trajeto.girar(angulos[1], _rumo_inspetora, 1)
	inspetora.rotation.y = angulos[1] + ang * smoothstep(0.0, 1.0, v)
	var contatos := inspetora.ciclo.giro_no_lugar(ang, v)
	var curva := clampf(ang, -0.29, 0.29) * sin(PI * v)
	var peso := inspetora.ciclo.elevacao.x - inspetora.ciclo.elevacao.y
	inspetora.quadril = Vector3(0.35 * peso, -0.22 * absf(peso), 0.0) + Vector3(-0.025, -0.032, 0.026) * abaixar
	inspetora.torso = Vector3(0, 0.43 * curva, -0.42 * peso) + Vector3(-0.183, -0.076, 0.042) * abaixar
	if not rebobinando and contatos > passos[1] and absf(ang) > 0.49:
		_jogo.som.pisar("bota", inspetora.position, _jogo.partida.mapa, -3.9 if contatos == 2 else -7.4)
		passos[1] = contatos
	return curva


func _mover(i: int, u: float, dt: float):
	var ator: Personagem = _jogo.atores[i]
	var apoio := -1
	var curva := 0.0
	var movimento := 0.0
	var fase: float = _jogo.passo[i]
	var trilha: Trajeto = trilhas[i]
	var alerta := _prontidao(i)
	ator.ciclo.prontidao = alerta
	ator.inclinacao = 0.0
	if trilha != null:
		trilha.avaliar(u)
		ator.position = trilha.posicao
		ator.rotation.y = trilha.corpo
		ator.inclinacao = trilha.inclinar
		ator.passada = trilha.tamanho
		ator.corrida = 1.0 if trilha.estilo == 2 else 0.0
		movimento = trilha.peso
		fase = PI * trilha.fase
		curva = trilha.olhar
		var evento := floori(trilha.fase) - trilha.inicial
		if not rebobinando and evento > passos[i]:
			passos[i] = evento
			apoio = floori(trilha.fase) % 2
		if u >= 1.0:
			_jogo.passo[i] = fposmod(fase, TAU)
			if not trilha.continua:
				trilha = null
	elif i == 0 and usa_duto:
		_atravessar_duto(ator, u)
	elif i == 0 and espera:
		curva = _aguardar(ator)
	elif i == 1 and usa_duto and captura_direta:
		_recuar_da_grade(ator)
	elif i == 1:
		curva = _girar_inspetora(ator, u)
	if i == 1:
		curva = _escutar(ator, curva, dt)
	else:
		if trilhas[0] and not coleta and not _fuga and not _captura:
			curva = _esquivar(ator, trilhas[0], u)
		if _fuga:
			ator.ereta = 0.63 * smoothstep(0.16, 0.884, u)
			var porta := smoothstep(0.63, 1.0, u)
			ator.vento = 0.29 * movimento + 0.42 * porta
			ator.torso = Vector3(-0.008, 0.0, 0.042) * porta
			ator.fechar_mao = 0.41 * porta
		if _captura:
			var susto := smoothstep(duracao - 0.243, duracao - 0.011, tempo)
			if trilhas[0] and not coleta and not captura_direta:
				var rumo := Mapa.rumo(destinos[0], origens[1])
				var giro := clampf(Trajeto.girar(trilhas[0].angulo, rumo), -1.1, 1.1)
				curva = lerpf(curva, giro * 0.78, smoothstep(duracao - 0.48, duracao - 0.15, tempo))
				ator.torso = Vector3(0.082, giro * 0.31, giro * 0.046) * susto
			ator.ereta = susto
			ator.surpresa = susto
			ator.espanto = susto * 0.914
			movimento *= 1.0 - susto
	var previa: bool = i == 0 and u == 1.0 and _jogo.pode_escolher() and (not coleta or ator.coleta > 0.718)
	if previa and _jogo.intencao != "" and _jogo.intencao != depois.ladra:
		curva = _jogo.olhar_destino()
	ator.observar(curva, dt, not previa, movimento)
	if i == 0 and _fuga:
		var alinhar := smoothstep(0.67, 1.0, u)
		ator.cabeca = ator.cabeca.lerp(_jogo.desfecho.ROSTO_NA_PORTA, alinhar)
		ator.olhar *= 1.0 - alinhar
	ator.tensao = lerpf(ator.tensao, 0.57 * movimento + 0.37 * alerta, 1.0 - exp(-dt * 10.0))
	ator.posar(_jogo.tempo, fase, movimento, trilha)
	if apoio >= 0:
		var som := "bota" if i == 1 else ("corrida" if trilhas[i].estilo == 2 else "passo")
		var ganho := -1.9 if not trilhas[i].continua and passos[i] == trilhas[i].passos else 0.0
		_jogo.som.pisar(som, ator.to_global(ator.ciclo.posicao[apoio]), _jogo.partida.mapa, ganho)


func _esquivar(ladra: Personagem, trilha: Trajeto, u: float) -> float:
	var inspetora: Personagem = _jogo.atores[1]
	var relativo := inspetora.to_local(ladra.position)
	var curso := smoothstep(0.0, 0.162, u) * (1.0 - smoothstep(0.827, 0.997, u))
	var perto := (1.0 - smoothstep(1.82, 2.46, relativo.length())) * curso
	var relance := 0.0
	var luz := 0.0
	if antes.alerta:
		var distancia := origens[0].distance_to(origens[1])
		var urgencia := 1.0 - smoothstep(3.1, 5.8, distancia)
		relance = urgencia * smoothstep(0.21, 0.43, u) * (1.0 - smoothstep(0.53, 0.76, u))
		if antes.pista == "" and antes.eco == 0:
			luz = 0.48 * urgencia * (1.0 - smoothstep(0.11, 0.32, u)) * curso
	elif antes.eco == 0 and relativo.z < -0.68:
		var largura := -0.185 * relativo.z
		var alcance := 1.0 - smoothstep(0.0, 1.06, _luz_inicial.z - relativo.z)
		luz = (1.0 - smoothstep(0.042, largura + 0.3, absf(relativo.x))) * alcance * curso
	var lateral := clampf((inspetora.position - ladra.position).dot(trilha.rumo.x), -1.0, 1.0)
	var olhar := Trajeto.girar(trilha.angulo, Mapa.rumo(origens[0], origens[1]))
	var curva := lerpf(trilha.olhar, clampf(olhar, -0.789, 0.789), relance)
	curva = lerpf(curva, -0.681 * lateral, perto)
	var gesto := maxf(perto, 0.41 * luz)
	ladra.quadril = Vector3(-0.053 * lateral, -0.074, 0.03) * gesto
	ladra.torso = Vector3(-0.149 * gesto, 0.19 * curva * maxf(relance, perto), 0.097 * lateral * gesto)
	ladra.gesto = 0.51 * gesto
	ladra.espanto = maxf(0.58 * perto, maxf(0.245 * relance, 0.423 * luz))
	ladra.piscar = 0.37 * luz
	return curva


func _aguardar(ladra: Personagem) -> float:
	var t := tempo / minf(duracao, 1.22)
	var peso := smoothstep(0.0, 0.265, t) * (1.0 - smoothstep(0.586, 1.0, t))
	var espiar := smoothstep(0.04, 0.341, t) * (1.0 - smoothstep(0.694, 1.0, t))
	var ombro := Trajeto.girar(angulos[0], Mapa.rumo(origens[0], destinos[1]))
	var rumo := Mapa.rumo(origens[0], _jogo.atores[1].position) - angulos[0]
	var olhar := clampf(ombro + angle_difference(ombro, rumo), -0.72, 0.72) * espiar
	ladra.quadril = Vector3(-0.066 * olhar, -0.045 * peso, 0.029 * peso)
	ladra.torso = Vector3(-0.091 * peso, 0.262 * olhar, 0.057 * olhar)
	ladra.gesto = 0.53 * peso
	ladra.fechar_mao = 0.36 * espiar
	return olhar


func _escutar(inspetora: Personagem, curva: float, dt: float) -> float:
	inspetora.fechar_mao *= exp(-dt * 10.4)
	inspetora.sorriso *= exp(-dt * 8.7)
	var inicio := _contato if _estimulo else inicio_inspetora - 0.223
	var atencao := smoothstep(inicio, inicio_inspetora, tempo)
	var reagir := atencao * (1.0 - smoothstep(inicio_inspetora, inicio_inspetora + 0.41, tempo))
	var anterior := 0.59 if antes.pista != "" or antes.eco > 0 else 0.0
	var atual := 0.59 if depois.pista != "" or depois.eco > 0 else 0.0
	var suspeita := lerpf(anterior, atual, atencao)
	if nota:
		var fonte: Vector3 = _jogo.sala.ala.vitrola.boca
		var ouvir := Trajeto.girar(angulos[1], Mapa.rumo(origens[1], fonte))
		curva = lerpf(curva, clampf(ouvir, -0.63, 0.63), reagir)
		suspeita = maxf(suspeita, 0.97 * reagir)
	elif not antes.alerta and depois.alerta:
		suspeita = 0.94 * reagir
	inspetora.suspeita = lerpf(inspetora.suspeita, suspeita, 1.0 - exp(-dt * 23.0))
	return curva * atencao


func _atravessar_duto(ladra: Personagem, u: float) -> void:
	_jogo.sala.galeria.abrir_duto(antes.ladra, u)
	if not rebobinando and u >= 0.52 and passos[0] == 0:
		_jogo.som.efeito("duto", -5.2, destinos[0])
		passos[0] = 1
	if not rebobinando and u >= 0.906 and passos[0] == 1:
		_jogo.som.pisar("passo", destinos[0], _jogo.partida.mapa, -0.8)
		passos[0] = 2
	var rumo := Mapa.rumo(origens[0], destinos[0])
	var cruzar := smoothstep(0.395, 0.562, u)
	ladra.rotation.y = angulos[0] + Trajeto.girar(angulos[0], rumo) * cruzar
	ladra.position = origens[0].lerp(destinos[0], cruzar)
	var cair := smoothstep(0.012, 0.087, u) * (1.0 - smoothstep(0.128, 0.353, u))
	var subir := smoothstep(0.524, 0.685, u)
	var impulso := smoothstep(0.64, 0.864, u)
	var pouso := smoothstep(0.872, 0.931, u) * (1.0 - smoothstep(0.931, 1.0, u))
	var queda := minf(2.26, 22.2 * pow(maxf(u - 0.068, 0.0), 2.0))
	ladra.position.y = -queda + 1.14 * subir + 1.19 * impulso - 0.07 * smoothstep(0.864, 0.906, u)
	ladra.apoio_duto = smoothstep(0.374, 0.554, u) * (1.0 - smoothstep(0.698, 0.834, u))
	var recolher := subir * (1.0 - smoothstep(0.782, 0.91, u))
	ladra.quadril = Vector3(0.034 * pouso, -0.114 * cair - 0.138 * pouso, 0.052 * recolher)
	ladra.torso = Vector3(-0.217 * cair - 0.142 * pouso, 0.123 * (cair - pouso), -0.071 * pouso)
	ladra.gesto = 0.82 * cair - 0.72 * recolher + 0.45 * pouso
	ladra.vento = 0.36 * cair - 0.148 * recolher
	var dobrar := smoothstep(0.049, 0.161, u)
	var tras := dobrar * (1.0 - smoothstep(0.81, 0.943, u))
	var frente := dobrar * (1.0 - smoothstep(0.741, 0.906, u))
	ladra.ciclo.firmar(0, Vector3(-0.133, 0, 0.19), 0.0, tras, 0.113 + 0.148 * recolher, 0.78)
	ladra.ciclo.firmar(1, Vector3(0.136, 0, -0.118), 0.0, frente, 0.168, 0.454)


func _recuar_da_grade(inspetora: Personagem) -> void:
	var t := clampf((tempo - 0.042) / 0.61, 0.0, 1.0)
	var recuo := 0.971 * smoothstep(0.0, 1.0, t)
	inspetora.position = origens[1] + inspetora.basis.z * recuo
	inspetora.quadril.y = -0.048 * sin(PI * t)
	for i in 2:
		var apoio := smoothstep(i * 0.478, 0.522 + i * 0.478, t)
		var pe := Personagem.Locomocao.base_pe(i, true, 0.0)
		pe.z += 0.971 * apoio - recuo
		inspetora.ciclo.firmar(i, pe, 0.0, 1.0, 0.083 * sin(PI * apoio))
		if not rebobinando and apoio >= 0.99 and passos[1] == i:
			_jogo.som.pisar("bota", inspetora.position, _jogo.partida.mapa, -1.2)
			passos[1] += 1
