extends RefCounted

const Museu = preload("res://cenarios/museu.gd")
const Mapa = preload("res://logica/mapa.gd")
const Trajeto = preload("res://personagens/trajeto.gd")
const Personagem = preload("res://personagens/personagem.gd")

const RITMO_COLETA := 0.764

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
var inicio_inspetora: float
var duracao_inspetora := 0.47
var inicio_giro := INF
var girando := false
var chegou := false
var espera: bool
var coleta: bool
var nota: bool
var usa_porta: bool
var usa_duto: bool
var captura_direta: bool

var _jogo
var _ponto_de_volta: float
var _duracao_volta: float
var _saida_aberta: bool
var _fuga: bool
var _captura: bool
var _rumo_inspetora: float
var _luz_inicial: Vector3


func _init(palco, anterior: Dictionary, proximo: Dictionary):
	_jogo = palco
	antes = anterior
	depois = proximo
	var ladra: Personagem = palco.atores[0]
	var inspetora: Personagem = palco.atores[1]
	espera = antes.ladra == depois.ladra
	coleta = depois.broche and not antes.broche
	usa_duto = Mapa.liga(Mapa.DUTO, antes.ladra, depois.ladra)
	usa_porta = antes.abrindo != "" or Mapa.liga(palco.partida.mapa.porta, antes.ladra, depois.ladra)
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
		ladra.encaixe = palco.sala.vitrine.encaixe() - destinos[0]
	if captura_direta and not usa_duto:
		destinos[0] = destinos[0].move_toward(origens[0], 0.68)
	elif _captura and not captura_direta:
		destinos[1] = destinos[1].move_toward(origens[1], 0.71)
	var alvo: Vector3 = (
		destinos[0] if (depois.alerta and depois.eco == 0) or _captura else palco.alvo_da_lanterna(depois)
	)
	_rumo_inspetora = Mapa.rumo(destinos[1], alvo)
	if _captura and not captura_direta:
		_rumo_inspetora = Mapa.rumo(origens[1], destinos[1])
	duracao_ladra = 1.442 if usa_duto else (0.118 if _captura else 0.36)
	if not espera and not usa_duto:
		var rumo := Mapa.rumo(origens[0], destinos[0])
		if _fuga:
			rumo = palco.sala.batente.get_parent().rotation.y
		elif coleta:
			rumo = 0.0
		trilhas[0] = Trajeto.new(
			origens[0], destinos[0], angulos[0], rumo, false, antes.alerta or _fuga, _fuga, captura_direta
		)
		duracao_ladra = trilhas[0].duracao
	if origens[1] != destinos[1]:
		trilhas[1] = Trajeto.new(
			origens[1], destinos[1], angulos[1], _rumo_inspetora, true, depois.alerta, false, _captura
		)
		duracao_inspetora = trilhas[1].duracao
	elif not captura_direta:
		var giro := absf(angle_difference(angulos[1], _rumo_inspetora))
		duracao_inspetora = maxf(0.47, 0.201 + 0.136 * giro)
	inicio_inspetora = duracao_ladra + (0.449 / RITMO_COLETA if coleta else 0.0)
	if antes.flor != depois.flor and not _captura:
		inicio_inspetora += 0.32
	if nota and not _captura:
		inicio_inspetora += 0.194
	var corte := 0.116 if _captura else 0.0
	duracao = duracao_ladra if _fuga or captura_direta else inicio_inspetora + duracao_inspetora - corte
	if coleta and not captura_direta and not _captura:
		duracao = maxf(duracao, duracao_ladra + 0.881 / RITMO_COLETA)
	if palco.partida.mapa.ponte and depois.fim == "":
		inicio_giro = duracao
		duracao += palco.sala.ala.ponte.TEMPO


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
	var no_destino := ladra.coleta >= 0.246 if coleta else tempo >= duracao_ladra
	if rebobinando:
		chegou = no_destino
		_reverter_sala()
	elif not chegou and no_destino:
		_chegada()
	var progresso := clampf(tempo / duracao_ladra, 0.0, 1.0)
	var reacao := clampf((tempo - inicio_inspetora) / duracao_inspetora, 0.0, 1.0)
	_mover(0, progresso, dt)
	_mover(1, reacao, dt)
	_iluminar(reacao)
	if coleta:
		_jogo.sala.vitrine.retirar(ladra.coleta, ladra.maos[1])
		if tempo >= duracao:
			ladra.coleta = -1.0
			_jogo.sala.vitrine.cristal.position.y = 0.0
	if inicio_giro < INF and (tempo >= inicio_giro or rebobinando):
		if not girando and not rebobinando:
			_jogo.som.efeito("giro")
		girando = tempo >= inicio_giro
		var ponte = _jogo.sala.ala.ponte
		ponte.girar(antes.turno, (tempo - inicio_giro) / ponte.TEMPO)
	return retorno >= 1.0 if rebobinando else tempo >= duracao


func _reverter_sala() -> void:
	var sala: Museu = _jogo.sala
	var desde := tempo - duracao_ladra
	if antes.flor != depois.flor:
		sala.ala.portoes.pisar(depois.ladra, depois.flor, maxf(0.0, desde))
	if nota or antes.eco != depois.eco:
		var restam: int = depois.eco if chegou else antes.eco
		sala.ala.vitrola.compasso(restam)
		_jogo.som.gramofone(restam > 0)
	if coleta or antes.flor != depois.flor:
		var inicio: bool = _jogo.partida.saida_livre()
		sala.saida_aberta = _saida_aberta if chegou else inicio
		var curso := maxf(0.0, desde - (0.246 / RITMO_COLETA if coleta else 0.0))
		sala.batente.rotation.y = move_toward(
			-1.41 if inicio else 0.0, -1.41 if _saida_aberta else 0.0, curso * 1.76
		)
	if usa_porta or depois.abrindo != "":
		sala.portao.position.y = -0.68 if antes.abrindo != "" else -minf(0.68, tempo * 3.0)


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
		_jogo.som.efeito("joia")
	if not antes.alerta and depois.alerta:
		_jogo.som.musica("alerta")
		_jogo.som.efeito("alarme")
	if depois.abrindo != "":
		_jogo.som.efeito("porta")


func _iluminar(reacao: float):
	var alvo: Vector3 = (
		_jogo.atores[0].position + Vector3.UP * 1.01 if _captura else _jogo.alvo_da_lanterna(depois)
	)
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
		else:
			pos = pos.lerp(destino, smoothstep(0.25, 1.0, reacao))
	_jogo.alvo_luz = _jogo.atores[1].to_global(pos)


func _mover(i: int, u: float, dt: float):
	var ator: Personagem = _jogo.atores[i]
	var curva := 0.0
	var movimento := 0.0
	var fase: float = _jogo.passo[i]
	var trilha: Trajeto = trilhas[i]
	ator.pivo = 0.0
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
		if i == 1 and u == 0.0:
			curva *= smoothstep(0.46, 0.91, tempo / duracao_ladra)
		var evento := floori(trilha.fase) - trilha.inicial
		if not rebobinando and evento > passos[i]:
			passos[i] = evento
			var som := "bota" if i == 1 else ("corrida" if trilha.estilo == 2 else "passo")
			var ganho := -1.9 if not trilha.continua and evento == trilha.passos else 0.0
			_jogo.som.efeito(som, ganho)
		if u >= 1.0:
			_jogo.passo[i] = fposmod(fase, TAU)
			if not trilha.continua:
				trilha = null
	elif i == 0 and usa_duto:
		_atravessar_duto(ator, u)
	elif i == 1 and usa_duto and captura_direta:
		_recuar_da_grade(ator)
	elif i == 1:
		var v := clampf((tempo / duracao_ladra - 0.16) / 0.815, 0.0, 1.0) if captura_direta else u
		var ang := angle_difference(angulos[i], _rumo_inspetora)
		ator.rotation.y = lerp_angle(angulos[i], _rumo_inspetora, smoothstep(0.0, 1.0, v))
		ator.pivo = sin(TAU * v) * clampf(ang, -1.0, 1.0)
		curva = clampf(ang, -0.29, 0.29) * sin(PI * v)
		if not rebobinando and v >= 0.81 and absf(ang) > 1.1 and passos[i] == 0:
			_jogo.som.efeito("bota")
			passos[i] = 1
	if i == 0:
		if _fuga:
			ator.ereta = 0.63 * smoothstep(0.16, 0.884, u)
			ator.vento = 0.29 * movimento
		if _captura:
			var susto := smoothstep(duracao - 0.243, duracao - 0.011, tempo)
			ator.ereta = susto
			ator.surpresa = susto
			ator.espanto = susto * 0.914
			movimento *= 1.0 - susto
	ator.observar(curva, dt, true, movimento)
	ator.tensao = lerpf(ator.tensao, 0.6 * movimento, 1.0 - exp(-dt * 10.0))
	ator.posar(_jogo.tempo, fase, movimento, trilha)


func _atravessar_duto(ladra: Personagem, u: float) -> void:
	_jogo.sala.galeria.abrir_duto(antes.ladra, u)
	if not rebobinando and u >= 0.52 and passos[0] == 0:
		_jogo.som.efeito("duto", -4.0)
		passos[0] = 1
	if not rebobinando and u >= 0.945 and passos[0] == 1:
		_jogo.som.efeito("passo", -2.4)
		passos[0] = 2
	var rumo := Mapa.rumo(origens[0], destinos[0])
	var t := minf(u, 1.0 - u)
	var sair := u > 0.5
	var impulso := smoothstep(0.0, 0.05, t) * (1.0 - smoothstep(0.05, 0.131, t))
	var encolher := smoothstep(0.06, 0.202, t) * (1.0 - smoothstep(0.255, 0.473, t))
	var salto := 0.094 * smoothstep(0.05, 0.112, t)
	var queda := minf(2.56, 39.7 * pow(maxf(t - 0.112, 0.0), 2.0))
	ladra.rotation.y = angulos[0] + Trajeto.girar(angulos[0], rumo) * smoothstep(0.354, 0.646, u)
	ladra.position = origens[0].lerp(destinos[0], smoothstep(0.396, 0.604, u))
	ladra.position.y = salto - queda
	ladra.quadril = Vector3(0.026 * impulso, -0.15 * impulso, 0.085 * encolher)
	ladra.torso = Vector3(
		(0.091 if sair else -0.308) * encolher - 0.084 * impulso, 0.175 * impulso, -0.089 * encolher
	)
	ladra.gesto = encolher * (-0.89 if sair else 0.643)
	ladra.vento = encolher * (0.36 if sair else -0.08)
	ladra.ciclo.firmar(0, Vector3(-0.133, 0, 0.25), 0.0, encolher, 0.114 if sair else 0.065, 0.81)
	ladra.ciclo.firmar(1, Vector3(0.136, 0, -0.12), 0.0, encolher, 0.18 if sair else 0.10, 0.42)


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
			_jogo.som.efeito("bota", -1.2)
			passos[1] += 1
