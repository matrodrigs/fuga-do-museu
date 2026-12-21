extends Node

const Mapa = preload("res://logica/mapa.gd")
const MENU := preload("res://som/musicas/menu.ogg")
const INTRO := preload("res://som/musicas/intro.ogg")
const CAPTURA := preload("res://som/musicas/captura.ogg")
const DISCO := preload("res://som/musicas/gramofone.ogg")
const GALERIA := [preload("res://som/musicas/galeria.ogg"), preload("res://som/musicas/galeria_alerta.ogg")]
const CUPULA := [preload("res://som/musicas/cupula.ogg"), preload("res://som/musicas/cupula_alerta.ogg")]
const TEMAS := {
	Mapa.PRIMEIRA: GALERIA,
	Mapa.TROCA: GALERIA,
	Mapa.VIGILIA: GALERIA,
	Mapa.JARDIM: [preload("res://som/musicas/jardim.ogg"), preload("res://som/musicas/jardim_alerta.ogg")],
	Mapa.ECOS: [preload("res://som/musicas/salao.ogg"), preload("res://som/musicas/salao_alerta.ogg")],
	Mapa.ASTROS:
	[preload("res://som/musicas/observatorio.ogg"), preload("res://som/musicas/observatorio_alerta.ogg")],
	Mapa.CONTRATEMPO: CUPULA,
	Mapa.ECLIPSE: CUPULA
}
const ENTRADAS := {Mapa.TROCA: 8.0 / 32, Mapa.VIGILIA: 16.0 / 32, Mapa.ECLIPSE: 16.0 / 48}
const FX := {
	"agulha": preload("res://som/efeitos/agulha.wav"),
	"alarme": preload("res://som/efeitos/alarme.wav"),
	"batente": preload("res://som/efeitos/batente.wav"),
	"bota0": preload("res://som/efeitos/bota0.wav"),
	"bota1": preload("res://som/efeitos/bota1.wav"),
	"bota2": preload("res://som/efeitos/bota2.wav"),
	"bota3": preload("res://som/efeitos/bota3.wav"),
	"bota4": preload("res://som/efeitos/bota4.wav"),
	"brilho": preload("res://som/efeitos/brilho.wav"),
	"cadeado": preload("res://som/efeitos/cadeado.wav"),
	"clique": preload("res://som/efeitos/clique.wav"),
	"corrida0": preload("res://som/efeitos/corrida0.wav"),
	"corrida1": preload("res://som/efeitos/corrida1.wav"),
	"corrida2": preload("res://som/efeitos/corrida2.wav"),
	"corrida3": preload("res://som/efeitos/corrida3.wav"),
	"corrida4": preload("res://som/efeitos/corrida4.wav"),
	"desfazer": preload("res://som/efeitos/desfazer.wav"),
	"duto": preload("res://som/efeitos/duto.wav"),
	"fecho": preload("res://som/efeitos/fecho.wav"),
	"flor": preload("res://som/efeitos/flor.wav"),
	"flor_volta": preload("res://som/efeitos/flor_volta.wav"),
	"foco": preload("res://som/efeitos/foco.wav"),
	"giro": preload("res://som/efeitos/giro.wav"),
	"joia": preload("res://som/efeitos/joia.wav"),
	"lajota": preload("res://som/efeitos/lajota.wav"),
	"lanterna": preload("res://som/efeitos/lanterna.wav"),
	"madeira": preload("res://som/efeitos/madeira.wav"),
	"metal": preload("res://som/efeitos/metal.wav"),
	"papel": preload("res://som/efeitos/papel.wav"),
	"passo0": preload("res://som/efeitos/passo0.wav"),
	"passo1": preload("res://som/efeitos/passo1.wav"),
	"passo2": preload("res://som/efeitos/passo2.wav"),
	"passo3": preload("res://som/efeitos/passo3.wav"),
	"passo4": preload("res://som/efeitos/passo4.wav"),
	"porta": preload("res://som/efeitos/porta.wav"),
	"relogio": preload("res://som/efeitos/relogio.wav"),
	"tecido": preload("res://som/efeitos/tecido.wav"),
	"trava": preload("res://som/efeitos/trava.wav"),
	"veludo": preload("res://som/efeitos/veludo.wav"),
	"epilogo": preload("res://som/musicas/epilogo.ogg"),
	"vitoria": preload("res://som/musicas/vitoria.wav")
}
const NIVEL := {
	"menu": 0.51, "intro": 0.64, "ronda": 0.51, "busca": 0.398, "alerta": 0.46,
	"captura": 0.708, "fim": 0.0, "pausa": 0.0
}
const TENSAO := {"ronda": 0.0, "busca": 0.276, "alerta": 1.0}

var _faixas: Dictionary[String, AudioStreamPlayer] = {}
var _canais := []
var _partitura := AudioStreamSynchronized.new()
var _nivel := Mapa.PRIMEIRA
var _modo := "fim"
var _ativo := ""
var _intensidade := 0.0
var _rampa := 0.0
var _mudo := false
var _ouvindo := false
var _ultimo_foco := -200
var _passos := {"passo": 0, "corrida": 0, "bota": 0}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	MENU.set_loop(true)
	DISCO.set_loop(true)
	CAPTURA.set_loop(true)
	CAPTURA.set_loop_offset(6.0)
	_partitura.stream_count = 2
	_faixas["menu"] = _canal(MENU)
	_faixas["intro"] = _canal(INTRO)
	_faixas["captura"] = _canal(CAPTURA)
	_faixas["jogo"] = _canal(_partitura)
	_faixas["disco"] = _canal(DISCO)
	_escolher_tema(_nivel)
	for i in 12:
		_canais.append(_canal(null))
		var piso := AudioStreamPlayer2D.new()
		piso.max_distance = 100000
		piso.panning_strength = 1.37
		add_child(piso)
		_canais.append(piso)


func _canal(fluxo: AudioStream) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = fluxo
	player.volume_db = -80.0
	add_child(player)
	return player


func _escolher_tema(nivel: int) -> void:
	_nivel = nivel
	_faixas.jogo.stop()
	_faixas.jogo.volume_db = -80.0
	for i in 2:
		var camada: AudioStreamOggVorbis = TEMAS[nivel][i]
		camada.set_loop(true)
		_partitura.set_sync_stream(i, camada)


func acompanhar(estado: Dictionary, nivel := -1) -> void:
	musica("busca" if estado.pista != "" else ("alerta" if estado.alerta else "ronda"), nivel)


func musica(modo: String, nivel := -1) -> void:
	if modo in TENSAO and nivel >= 0 and nivel != _nivel:
		_escolher_tema(nivel)
	elif not NIVEL.has(modo) or modo == _modo:
		return
	if _modo == "pausa" or modo == "pausa":
		for canal in _canais:
			if canal.stream != FX.clique and (canal.playing or canal.stream_paused):
				canal.stream_paused = modo == "pausa"
	_modo = modo
	if modo == "pausa":
		return
	for p in _faixas.values():
		p.stream_paused = false
	if modo == "fim":
		_ativo = ""
		return
	var nova := "jogo" if modo in TENSAO else modo
	var faixa := _faixas[nova]
	if nova != _ativo or not faixa.playing:
		var inicio := 0.0
		if nova == "jogo":
			inicio = ENTRADAS.get(_nivel, 0.0) * _partitura.get_sync_stream(0).get_length()
			_misturar(TENSAO[modo])
		faixa.play(inicio)
		if nova == "captura" and not _mudo:
			faixa.volume_linear = NIVEL.captura
	elif nova == "jogo":
		var base: AudioStreamOggVorbis = _partitura.get_sync_stream(0)
		var pulso := 60.0 / base.bpm
		var virada := 0.19 + fposmod(-faixa.get_playback_position() - 0.19, pulso)
		_rampa = absf(TENSAO[modo] - _intensidade) / virada
	_ativo = nova
	faixa.stream_paused = false


func _misturar(intensidade: float) -> void:
	_intensidade = intensidade
	var ganho := smoothstep(0.0, 1.0, intensidade)
	_partitura.set_sync_stream_volume(1, linear_to_db(maxf(0.0001, ganho)))


func gramofone(tocar: bool) -> void:
	_ouvindo = tocar
	var disco := _faixas["disco"]
	if tocar and not disco.playing:
		disco.play()


func _process(delta: float) -> void:
	if _ativo == "jogo" and _modo != "pausa":
		var alvo: float = TENSAO[_modo]
		if _intensidade != alvo:
			_misturar(move_toward(_intensidade, alvo, delta * _rampa))
	for nome in _faixas:
		var faixa := _faixas[nome]
		if not faixa.playing:
			continue
		var ativa := nome == _ativo or (nome == "disco" and _ouvindo)
		var alvo: float = NIVEL[_modo] if ativa and not _mudo else 0.0
		if nome == "jogo" and _ouvindo:
			alvo = 0.0
		var velocidade := 1.42 if nome == "disco" or _ouvindo else 0.92
		if _mudo or _modo in ["pausa", "fim", "captura"] or nome in ["intro", "captura"]:
			velocidade = 3.6
		var volume := move_toward(faixa.volume_linear, alvo, delta * velocidade)
		faixa.volume_linear = maxf(volume, 0.0001)
		if volume <= 0.0001:
			if not ativa:
				faixa.stop()
			elif _modo == "pausa":
				faixa.stream_paused = true


func pisar(nome: String, posicao: Vector3, mapa: Mapa, ganho := 0.0) -> void:
	if _mudo:
		return
	var material := mapa.piso(posicao)
	if nome == "bota":
		ganho -= 2.4
	var abafado := 7.1 if material == "veludo" else (0.0 if material == "" else 1.1)
	efeito(nome, ganho - abafado, posicao)
	if material != "":
		efeito(material, ganho + (2.1 if nome == "bota" else 0.0), posicao)


func efeito(nome: String, ganho := 0.0, posicao := Vector3.INF) -> void:
	if _mudo:
		return
	if nome == "foco":
		var agora := Time.get_ticks_msec()
		if agora - _ultimo_foco < 105:
			return
		_ultimo_foco = agora
	var chave := nome
	if _passos.has(nome):
		chave += str(_passos[nome])
		_passos[nome] = (_passos[nome] + 1) % 5
	if not FX.has(chave):
		return
	var localizado := posicao.is_finite()
	for canal in _canais:
		if (canal is AudioStreamPlayer2D) != localizado:
			continue
		if not canal.playing and not canal.stream_paused:
			canal.stream = FX[chave]
			canal.pitch_scale = randf_range(0.96, 1.04) if _passos.has(nome) else 1.0
			if localizado:
				canal.position = get_viewport().get_camera_3d().unproject_position(posicao)
				if not _passos.has(nome):
					canal.pitch_scale = randf_range(0.9, 1.11)
			canal.volume_db = -3.0 if nome in ["vitoria", "epilogo"] else -5.0
			if nome in ["clique", "cadeado"]:
				canal.volume_db = -11.5
			elif nome == "lanterna":
				canal.volume_db = -7.5
			elif nome == "tecido":
				canal.pitch_scale = randf_range(0.87, 1.12)
				canal.volume_db = -6.7
			elif nome == "papel":
				canal.volume_db = -7.3
			elif _passos.has(nome):
				canal.volume_db = randf_range(-6.0, -4.2)
			canal.volume_db += ganho
			canal.play()
			break


func parar_efeitos() -> void:
	for canal in _canais:
		canal.stop()


func silenciar(sim: bool) -> void:
	_mudo = sim
	if sim:
		parar_efeitos()


func encerrar() -> void:
	silenciar(true)
	for faixa in _faixas.values():
		faixa.stop()


func _exit_tree() -> void:
	encerrar()
