extends Node3D

const Direcao = preload("res://cinema/direcao.gd")
const Desfecho = preload("res://cinema/desfecho.gd")
const Trajeto = preload("res://personagens/trajeto.gd")
const AnimacaoTurno = preload("res://animacao_turno.gd")
const Mapa = preload("res://logica/mapa.gd")
const Forma = preload("res://geometria/formas.gd")
const Personagem = preload("res://personagens/personagem.gd")
const Partida = preload("res://logica/partida.gd")
const Museu = preload("res://cenarios/museu.gd")
const Interface = preload("res://interface/painel.gd")
const Grafos = preload("res://interface/grafos.gd")
const Som = preload("res://som/trilha.gd")
const ALVO := Vector3(0, 0.58, 0)
const OLHO := ALVO + Vector3(0, 21.70, 20.27)
const TEMPO_PULAR := 0.9

var direcao := Direcao.new()
var desfecho := Desfecho.new()
var camera := Camera3D.new()
var sala := Museu.new()
var partida := Partida.new()
var som := Som.new()
var hud := Interface.new()
var grafos := Grafos.new()
var atores: Array[Personagem] = [Personagem.new(), Personagem.new()]
var lanterna := SpotLight3D.new()
var feixe := ImmediateMesh.new()
var recorte := MeshInstance3D.new()
var halo: MeshInstance3D
var modo := "menu"
var tempo := 0.0
var tempo_modo := 0.0
var _sem_foco := false
var _inatividade := 0.0
var progresso_pular := 0.0
var corte_pular := 0.0
var _comando_pular := 0
var tempo_parado := 0.0
var nivel := 0
var mudo := false
var alvo_luz := Vector3.ZERO
var passo := [0.0, 0.0]
var acao: AnimacaoTurno
var opcoes := []
var pontos := {}
var foco := ""
var proximo := ""
var sobre := ""
var memoria := preload("res://logica/progresso.gd").new()
var posicao_mouse := Vector2(-50, -50)
var teclado := false
var ultimo_turno: AnimacaoTurno
var acabamento := ShaderMaterial.new()
var papel := ColorRect.new()
var brilho := 0.0
var mensagem := ""
var aviso := 0.0
var salvar := true
var saindo := false
var abertura: bool:
	get:
		return modo == "filme" and nivel == Mapa.PRIMEIRA
var pulo_longo: bool:
	get:
		return abertura or (desfecho.epilogo and desfecho.em_cena())
var intencao: String:
	get:
		return proximo if proximo != "" else foco


func _ready() -> void:
	get_tree().auto_accept_quit = false
	if salvar:
		memoria.load("user://galeria.cfg")
	memoria.carregar()
	nivel = memoria.ultima
	mudo = memoria.get_value("jogo", "mudo", false)
	add_child(camera)
	camera.current = true
	add_child(sala)
	sala.montar(camera)
	for i in 2:
		add_child(atores[i])
		atores[i].montar(i == 1)
	for grupo in [sala.vitrine, atores[0], atores[1]]:
		for objeto in grupo.find_children("*", "GeometryInstance3D", true, false):
			objeto.set_layer_mask_value(2, true)
	_lanterna()
	add_child(direcao)
	direcao.montar(self)
	desfecho.montar(self)
	_acabamento()
	_preparar_planos()
	add_child(som)
	som.silenciar(mudo)
	var tela := CanvasLayer.new()
	add_child(tela)
	hud.jogo = self
	tela.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_viewport().size_changed.connect(hud.queue_redraw)
	tela.add_child(grafos)
	grafos.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grafos.hide()
	_iniciar()
	_modo("menu")


func _preparar_planos() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var visiveis := find_children("*", "VisualInstance3D", true, false)
	for t in [0.2, 3.55, 8.5, 10.96, 15.5, 20.94, 27.94]:
		direcao.anterior = t
		direcao.rodar(t + Direcao.PROLOGO)
		_renderizar_plano(visiveis)
	direcao.desativar()
	desfecho.iniciar(true)
	desfecho.epilogo = true
	for t in [0.0, 1.26, 3.3, 14.8]:
		direcao.anterior = t
		desfecho.rodar(t)
		_renderizar_plano(visiveis)
	desfecho.sair()


func _renderizar_plano(visiveis: Array[Node]) -> void:
	for objeto: VisualInstance3D in visiveis:
		objeto.force_update_transform()
	camera.force_update_transform()
	RenderingServer.force_draw(false, 0.0)


func _notification(evento: int) -> void:
	if evento == NOTIFICATION_WM_CLOSE_REQUEST:
		_encerrar()
	elif evento == NOTIFICATION_WM_WINDOW_FOCUS_OUT or evento == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_sem_foco = true
		_comando_pular = 0
	elif evento == NOTIFICATION_WM_WINDOW_FOCUS_IN or evento == NOTIFICATION_APPLICATION_FOCUS_IN:
		_sem_foco = false
		_inatividade = 0.0
	elif evento == NOTIFICATION_WM_MOUSE_EXIT and _comando_pular == MOUSE_BUTTON_LEFT:
		_comando_pular = 0


func _encerrar() -> void:
	if saindo:
		return
	saindo = true
	set_process(false)
	set_process_input(false)
	som.encerrar()
	await get_tree().create_timer(0.18).timeout
	get_tree().quit()


func _guardar() -> void:
	if not salvar:
		return
	memoria.set_value("jogo", "mudo", mudo)
	memoria.save("user://galeria.cfg")


func _registrar() -> void:
	memoria.registrar(partida)
	_guardar()


func _modo(novo: String) -> void:
	var volta_a_capa := novo == "menu" and modo in ["regras", "creditos"]
	_comando_pular = 0
	progresso_pular = 0.0
	corte_pular = 0.0
	modo = novo
	_inatividade = 0.0
	OS.low_processor_usage_mode = modo in ["pausa", "ajuda", "ajuda_pausa", "grafos"]
	tempo_modo = 0.7 if volta_a_capa else 0.0
	proximo = ""
	_selecionar("")
	_destacar("")
	teclado = false
	hud.limpar()
	hud.queue_redraw()
	grafos.visible = modo == "grafos"
	var cena_3d := modo not in ["menu", "regras", "creditos", "grafos"]
	get_viewport().disable_3d = not cena_3d
	papel.visible = cena_3d
	sala.visible = cena_3d
	for a in atores:
		a.visible = sala.visible
	if modo == "grafos":
		grafos.mostrar(partida)
	match modo:
		"menu":
			som.musica("menu")
		"filme":
			som.musica("intro" if abertura else "ronda", nivel)
		"jogo":
			som.acompanhar(estado_visivel(), nivel)
		"pausa", "ajuda", "grafos":
			som.musica("pausa")
		"captura":
			som.musica("captura")
			desfecho.iniciar(false)
		"fuga":
			som.musica("fim")
			desfecho.iniciar(true)
			som.efeito("epilogo" if desfecho.epilogo else "vitoria")


func estado_visivel() -> Dictionary:
	if acao != null:
		return acao.depois if acao.chegou else acao.antes
	return partida.estado


func _iniciar(continuar := false) -> void:
	ultimo_turno = null
	partida.iniciar(nivel)
	if continuar:
		memoria.retomar(partida)
	sala.preparar(partida.mapa)
	for i in 2:
		atores[i].reflexo.preparar(partida.mapa, i == 1)
	passo = [PI, 0.0]
	_restaurar()


func _restaurar() -> void:
	desfecho.sair()
	direcao.desativar()
	_tabuleiro()
	var e := partida.estado
	acao = null
	tempo_parado = 0.0
	brilho = 0.0
	aviso = 0.0
	acabamento.set_shader_parameter("rebobinar", 0.0)
	opcoes = partida.destinos()
	atores[0].position = partida.mapa.posicoes[e.ladra]
	atores[1].position = partida.mapa.posicoes[e.policial]
	var anterior := partida.anterior_ao_movimento()
	if anterior.ladra == e.ladra:
		atores[0].rotation.y = -1.92
	elif e.broche and not anterior.broche:
		atores[0].rotation.y = 0.0
	else:
		atores[0].rotation.y = Mapa.rumo(partida.mapa.posicoes[anterior.ladra], atores[0].position)
	alvo_luz = alvo_da_lanterna()
	atores[1].rotation.y = Mapa.rumo(atores[1].position, alvo_luz)
	sala.repor(e, partida.saida_livre())
	som.parar_efeitos()
	som.gramofone(e.eco > 0)
	for i in 2:
		var ator = atores[i]
		ator.relaxar()
		ator.ciclo.prontidao = float(e.alerta)
		if i == 1:
			ator.cabeca.y = vigiar()
		ator.posar(tempo, passo[i], 0.0)
	_direcionar(alvo_luz)
	_projetar()
	_selecionar("")


func _projetar() -> void:
	for ator in atores:
		ator.reflexo.projetar(ator, camera)


func _tabuleiro() -> void:
	_camera(OLHO, ALVO, 20.0)
	var painel := sala.galeria.PAINEL if sala.galeria.visible else Vector3.ZERO
	recorte.material_override.set_shader_parameter("painel", painel)
	pontos.clear()
	for k in partida.mapa.locais:
		pontos[k] = camera.unproject_position(partida.mapa.posicoes[k] + Vector3.UP * 0.05)


func _camera(onde: Vector3, para: Vector3, lente: float) -> void:
	camera.position = onde
	camera.look_at(para)
	camera.fov = lente


func vigiar() -> float:
	var e := partida.estado
	return -0.258 if e.turno == 0 and e.policial == "P" else 0.0


func alvo_da_lanterna(e: Dictionary = partida.estado) -> Vector3:
	var posicoes := partida.mapa.posicoes
	var origem: Vector3 = posicoes[e.policial]
	if e.abrindo != "":
		return posicoes[e.abrindo] + Vector3.UP * 0.83
	if e.eco > 0:
		var fonte := sala.ala.vitrola.boca
		fonte.y = 0.0
		return origem.move_toward(fonte, 1.266)
	if e.pista != "":
		if e.pista == e.policial:
			return origem.move_toward(posicoes.B if e.policial == "E" else posicoes.E, 2.18)
		return posicoes[e.pista]
	if e.corte != "" and e.corte != e.policial:
		return posicoes[e.corte]
	if e.alerta:
		return posicoes[e.ladra] + Vector3.UP * 0.91
	var cobertos := partida.feixe(e)
	if e.policial == "P" and cobertos == ["R"]:
		return partida.mapa.posicoes.R + Vector3(0.0, 0.0, -0.583)
	return partida.mapa.posicoes[cobertos.back()] if not cobertos.is_empty() else partida.mapa.posicoes["E"]


func _cinema() -> void:
	if tempo_modo >= (Direcao.DURACAO if abertura else Direcao.VISITA):
		_jogar()
	elif abertura:
		direcao.rodar(tempo_modo)
	else:
		direcao.visitar(tempo_modo)


func _jogar() -> void:
	_modo("jogo")
	_restaurar()


func _selecionar(k: String) -> void:
	if foco == k:
		return
	foco = k
	if k != "":
		som.efeito("foco")


func pode_escolher() -> bool:
	if modo != "jogo" or partida.estado.fim != "":
		return false
	return acao == null or (not acao.rebobinando and acao.tempo >= acao.escolha_em)


func olhar_destino() -> float:
	var ladra = atores[0]
	var rumo := Mapa.rumo(ladra.position, partida.mapa.posicoes[intencao])
	return 0.669 * tanh(1.054 * Trajeto.girar(ladra.rotation.y, rumo))


func _andar(destino: String) -> void:
	if not pode_escolher() or destino not in opcoes:
		return
	if acao != null:
		if proximo != destino:
			som.efeito("clique", -5.2)
		proximo = destino
		return
	var antes := partida.estado
	var depois := partida.mover(destino)
	opcoes = partida.destinos()
	acao = AnimacaoTurno.new(self, antes, depois)
	tempo_parado = 0.0
	ultimo_turno = acao
	if acao.usa_duto:
		som.efeito("duto", -3.0)
	elif proximo == "":
		som.efeito("clique", -5.2)
	proximo = ""
	aviso = 0.0
	_selecionar("")


func _concluir_turno():
	var turno := acao
	var e := partida.estado
	if sala.ala and sala.ala.vitrola:
		sala.ala.vitrola.compasso(e.eco)
		som.gramofone(e.eco > 0 and e.fim.is_empty())
	acao = null
	if turno.rebobinando:
		opcoes = partida.destinos()
		sala.repor(e, partida.saida_livre())
		for ator in atores:
			ator.relaxar()
		alvo_luz = alvo_da_lanterna()
		_observar(0.0)
		_destacar("")
		return
	if proximo != "":
		_andar(proximo)
		return
	if e.fim != "":
		_modo(e.fim)
	elif turno.coleta:
		_recado("Broche em mãos.", 2.2)
	elif not turno.antes.alerta and e.alerta:
		_recado("Vieira viu você.", 2.7)
	if not teclado and modo == "jogo":
		_passar(posicao_mouse)


func _recado(texto: String, segundos: float) -> void:
	mensagem = texto
	aviso = segundos


func _voltar() -> void:
	if desfecho.em_cena() or (acao != null and acao.rebobinando):
		return
	var depois := partida.estado
	var saida_aberta := partida.saida_livre()
	if not partida.desfazer():
		_recado("Você ainda está na entrada.", 1.25)
		return
	proximo = ""
	_registrar()
	if desfecho.ativo or ultimo_turno == null:
		_restaurar()
		_modo("jogo")
	if ultimo_turno == null:
		ultimo_turno = AnimacaoTurno.new(self, partida.estado, depois)
		ultimo_turno.tempo = ultimo_turno.duracao
	acao = ultimo_turno
	ultimo_turno = null
	aviso = 0.0
	brilho = 0.0
	hud.limpar()
	_selecionar("")
	som.parar_efeitos()
	acao.rebobinar(saida_aberta)
	som.acompanhar(estado_visivel(), nivel)
	som.efeito("desfazer")
	_direcionar(alvo_luz)


func _agir(k: String) -> void:
	if modo == "menu" and k.begins_with("ronda"):
		var escolha := int(k.trim_prefix("ronda"))
		if not memoria.liberada(escolha):
			som.efeito("cadeado")
			return
		nivel = escolha
		som.efeito("clique")
		return
	if modo == "jogo" and k in opcoes:
		_andar(k)
		return
	match k:
		"som":
			mudo = not mudo
			som.silenciar(mudo)
			hud.queue_redraw()
			_guardar()
		"tela":
			var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_WINDOWED if cheia else DisplayServer.WINDOW_MODE_FULLSCREEN
			)
			hud.queue_redraw()
		"sair":
			_encerrar()
		"voltar":
			_voltar()
		"esquerda", "direita":
			if memoria.liberadas == 1:
				return
			var indice := Mapa.ORDEM.find(nivel)
			nivel = Mapa.ORDEM[posmod(indice + (1 if k == "direita" else -1), memoria.liberadas)]
		"pular":
			if desfecho.ativo:
				desfecho.pular()
			else:
				_jogar()
		"comecar", "proxima", "repetir":
			var destino := Mapa.seguinte(nivel) if k == "proxima" else nivel
			if not memoria.liberada(destino):
				return
			nivel = destino
			_iniciar(k != "repetir")
			_registrar()
			_modo("jogo" if k == "repetir" or partida.estado.turno > 0 else "filme")
		"retomar":
			_modo("jogo")
		"menu":
			if modo == "fuga":
				nivel = memoria.ultima
			if modo not in ["regras", "creditos"]:
				_iniciar()
			_modo("menu")
		"pausa", "ajuda", "ajuda_pausa", "regras", "creditos":
			_modo(k)
		"grafo":
			_modo("grafos")
		"esperar":
			_andar(partida.estado.ladra)
		_:
			return
	if k not in ["esperar", "voltar", "sair"]:
		som.efeito("clique")


func _opcao(p: Vector2) -> String:
	if modo == "ajuda_pausa":
		return "pausa"
	if modo == "grafos" or modo == "ajuda":
		return "retomar"
	if modo in ["regras", "creditos"]:
		return "menu"
	for k in hud.areas:
		if hud.areas[k].has_point(p):
			return k
	if pode_escolher():
		for k in opcoes:
			if k == partida.estado.ladra:
				continue
			var a: Vector2 = pontos[k]
			if (
				p.distance_to(a) < (73.0 if k in partida.mapa.notas or k in partida.mapa.flores else 56.0)
				or (k == "V" and Rect2(742, 106, 116, 197).has_point(p))
				or (k == "S" and Rect2(1439, 274, 136, 238).has_point(p))
			):
				return k
	return ""


func _destacar(opcao: String) -> void:
	if opcao == sobre:
		return
	if opcao.is_empty() != sobre.is_empty():
		Input.set_default_cursor_shape(Input.CURSOR_ARROW if opcao.is_empty() else Input.CURSOR_POINTING_HAND)
	sobre = opcao
	hud.queue_redraw()


func _passar(p: Vector2) -> void:
	posicao_mouse = p
	_destacar(_opcao(p))
	if _comando_pular == MOUSE_BUTTON_LEFT and sobre != "pular":
		_comando_pular = 0
	if pode_escolher():
		_selecionar(sobre if sobre in opcoes else (str(partida.estado.ladra) if sobre == "esperar" else ""))


func _direcao(dir: Vector2) -> void:
	if opcoes.size() < 2:
		return
	var origem: Vector2 = pontos[partida.estado.ladra]
	var centro := Vector2.ZERO
	for k in opcoes:
		centro += pontos[k]
	centro /= opcoes.size()
	var melhor := 0.0
	var alvo := ""
	for k in opcoes:
		var destino: Vector2 = pontos[k]
		if dir.dot(destino - origem) <= 0.0:
			continue
		var peso := dir.dot(centro.direction_to(destino))
		if peso > melhor:
			melhor = peso
			alvo = k
	if alvo != "":
		_selecionar(alvo)


func _pedir_pulo(comando: int) -> void:
	if not pulo_longo:
		_agir("pular")
	elif _comando_pular == 0:
		_comando_pular = comando
		progresso_pular = 0.0


func _atualizar_pulo(delta: float) -> void:
	if not pulo_longo:
		_comando_pular = 0
		progresso_pular = 0.0
	elif _comando_pular == 0:
		progresso_pular = move_toward(progresso_pular, 0.0, delta * 4.0)
	else:
		progresso_pular += delta / TEMPO_PULAR
		if progresso_pular >= 1.0 or is_equal_approx(progresso_pular, 1.0):
			_comando_pular = 0
			progresso_pular = 0.0
			_agir("pular")
			corte_pular = 1.0


func _input(ev: InputEvent) -> void:
	if ev is InputEventMouse or ev is InputEventKey:
		_inatividade = 0.0
	if ev is InputEventMouseMotion:
		teclado = false
		_passar(ev.position)
		return
	if ev is InputEventMouseButton:
		if not ev.pressed:
			if ev.button_index == MOUSE_BUTTON_LEFT and _comando_pular == MOUSE_BUTTON_LEFT:
				_comando_pular = 0
			return
		if ev.button_index == MOUSE_BUTTON_LEFT:
			_passar(ev.position)
			if sobre == "pular":
				_pedir_pulo(MOUSE_BUTTON_LEFT)
			else:
				_agir(sobre)
		elif ev.button_index == MOUSE_BUTTON_RIGHT and modo in ["jogo", "captura"]:
			_voltar()
		return
	if ev is InputEventKey and not ev.echo:
		if ev.pressed:
			_tecla(ev.keycode)
		elif ev.keycode == _comando_pular:
			_comando_pular = 0


func _tecla(k: Key) -> void:
	teclado = true
	_destacar("")
	if k == KEY_F11:
		_agir("tela")
		return
	if k == KEY_M:
		_agir("som")
		return
	var ok := k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]
	if (modo == "filme" or desfecho.em_cena()) and (ok or k == KEY_ESCAPE):
		_pedir_pulo(k)
		return
	if modo == "captura" and desfecho.em_cena():
		return
	match modo:
		"menu":
			if ok:
				_agir("comecar")
			elif k == KEY_LEFT or k == KEY_RIGHT:
				_agir("esquerda" if k == KEY_LEFT else "direita")
			elif k == KEY_F1:
				_agir("regras")
			elif k == KEY_C:
				_agir("creditos")
		"creditos":
			if ok or k in [KEY_ESCAPE, KEY_C]:
				_agir("menu")
		"ajuda_pausa":
			if ok or k in [KEY_ESCAPE, KEY_F1]:
				_agir("pausa")
		"grafos", "ajuda", "regras":
			if ok or k in [KEY_ESCAPE, KEY_G, KEY_F1]:
				_agir("menu" if modo == "regras" else "retomar")
		"pausa":
			if k == KEY_F1:
				_agir("ajuda_pausa")
			elif k in [KEY_ESCAPE, KEY_P] or ok:
				_agir("retomar")
			elif k == KEY_R:
				_agir("repetir")
		"captura", "fuga":
			if k == KEY_ESCAPE:
				_agir("menu")
			elif k == KEY_R:
				_agir("repetir")
			elif modo == "captura" and (ok or k == KEY_Z):
				_voltar()
			elif modo == "fuga" and ok:
				_agir("proxima" if Mapa.seguinte(nivel) >= 0 else "menu")
		"jogo":
			_tecla_de_jogo(k)


func _tecla_de_jogo(k: Key) -> void:
	if k in [KEY_ESCAPE, KEY_P]:
		_agir("pausa")
		return
	if k in [KEY_Z, KEY_BACKSPACE]:
		_voltar()
		return
	if not pode_escolher() or (acao != null and k in [KEY_G, KEY_R, KEY_F1, KEY_QUESTION, KEY_SLASH]):
		return
	match k:
		KEY_TAB:
			_selecionar(opcoes[(opcoes.find(foco) + 1) % opcoes.size()])
		KEY_LEFT, KEY_A:
			_direcao(Vector2.LEFT)
		KEY_RIGHT, KEY_D:
			_direcao(Vector2.RIGHT)
		KEY_UP, KEY_W:
			_direcao(Vector2.UP)
		KEY_DOWN, KEY_S:
			_direcao(Vector2.DOWN)
		KEY_E, KEY_SPACE:
			_agir("esperar")
		KEY_ENTER, KEY_KP_ENTER:
			_andar(foco)
		KEY_F1, KEY_QUESTION, KEY_SLASH:
			_agir("ajuda")
		KEY_G:
			_agir("grafo")
		KEY_R:
			_agir("repetir")
		_:
			if k >= KEY_1 and k <= KEY_6 and k - KEY_1 < opcoes.size() - 1:
				_andar(opcoes[k - KEY_1])


func _lanterna() -> void:
	add_child(lanterna)
	lanterna.position = Vector3.UP
	lanterna.light_color = Color("ffc370")
	lanterna.spot_range = 10.0
	lanterna.spot_angle = 11.0
	lanterna.light_energy = 4.2
	lanterna.spot_angle_attenuation = 0.7
	lanterna.shadow_enabled = true
	lanterna.shadow_bias = 0.14
	recorte.mesh = feixe
	add_child(recorte)
	recorte.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = preload("res://materiais/feixe.gdshader")
	material.set_shader_parameter("biombo", sala.galeria.biombo.global_transform.affine_inverse())
	recorte.material_override = material
	halo = Forma.halo(self, Vector3.UP, Vector2(0.49, 0.49), Color(1.0, 0.69, 0.24, 0.97), 2.9)


func _direcionar(centro: Vector3) -> void:
	if direcao.tela.visible:
		direcao.lente.set_shader_parameter("potencia", direcao.facho if lanterna.visible else 0.0)
	if not lanterna.visible:
		return
	var rig = atores[1]
	var peso := maxf(direcao.facho, smoothstep(23.52, 25.76, tempo_modo - Direcao.PROLOGO)) if abertura else 1.0
	rig.mirar(centro, peso)
	lanterna.global_transform = rig.lente.global_transform
	var origem := lanterna.global_position
	var alcance := maxf(0.18, centro.distance_to(origem))
	var foco_luz := 0.0
	if modo == "jogo" and acao:
		var reagir := smoothstep(acao.inicio_inspetora - 0.12, acao.inicio_inspetora + 0.28, acao.tempo)
		foco_luz = lerpf(_atencao(acao.antes), _atencao(acao.depois), reagir)
	elif modo == "jogo":
		foco_luz = _atencao(partida.estado)
	lanterna.light_energy = 4.2 + foco_luz * 1.42
	lanterna.spot_angle = 11.0 - foco_luz * (6.6 if foco_luz < 0.0 else 1.7)
	centro = origem - lanterna.global_basis.z * alcance
	if direcao.tela.visible:
		direcao.lente.set_shader_parameter("lanterna", origem)
		direcao.lente.set_shader_parameter("destino", centro)
	halo.position = origem
	lanterna.spot_range = alcance + 1.52
	if not recorte.visible:
		return
	recorte.material_override.set_shader_parameter("foco", foco_luz)
	recorte.material_override.set_shader_parameter("origem", origem)
	var raio := centro - origem
	var abertura := minf(1.11, alcance * tan(deg_to_rad(lanterna.spot_angle)))
	var largura := raio.cross(Vector3.UP).normalized() * abertura
	feixe.clear_surfaces()
	feixe.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for extremidade in [-1.0, 1.0]:
		var v: float = (extremidade + 1.0) / 2.0
		feixe.surface_set_uv(Vector2(0, v))
		feixe.surface_add_vertex(origem + Vector3.UP * extremidade * 0.03)
		feixe.surface_set_uv(Vector2(1, v))
		feixe.surface_add_vertex(centro + largura * extremidade)
	feixe.surface_end()


func _acabamento() -> void:
	var camada := CanvasLayer.new()
	add_child(camada)
	camada.add_child(papel)
	papel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	acabamento.shader = preload("res://materiais/papel.gdshader")
	papel.material = acabamento


func _atencao(e: Dictionary) -> float:
	if e.pista != "" or e.eco > 0:
		return -1.0
	return float(e.alerta)


func _varrer(t: float) -> float:
	var u := fposmod(maxf(0.0, t), 3.81)
	return smoothstep(0.0, 0.364, u) - 1.89 * smoothstep(0.758, 1.314, u) + 0.89 * smoothstep(2.233, 3.02, u)


func _observar(delta: float) -> void:
	tempo_parado += delta
	var e := partida.estado
	var procurar: bool = e.pista == e.policial
	if procurar:
		var centro: Vector3 = atores[1].position
		var angulo := 0.459 * _varrer(tempo_parado - 0.157)
		alvo_luz = centro + (alvo_da_lanterna() - centro).rotated(Vector3.UP, angulo)
		atores[1].perder_pista(tempo_parado)
	for i in 2:
		var ator = atores[i]
		var virar := 0.0
		if i == 0 and foco != "" and foco != e.ladra:
			virar = olhar_destino()
		elif i == 0 and foco == "" and tempo_parado > 3.51:
			var t := fposmod(tempo_parado - 3.51, 6.37 if e.alerta else 8.16)
			var perfil := Trajeto.girar(ator.rotation.y, Mapa.rumo(ator.position, atores[1].position))
			virar = clampf(perfil, -0.54, 0.54) * smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(0.78, 1.2, t))
		elif i == 1:
			virar = 0.519 * _varrer(tempo_parado) if procurar else vigiar() + 0.135 * sin(tempo * 1.43)
			ator.suspeita = lerpf(ator.suspeita, 0.59 if e.pista != "" or e.eco > 0 else 0.0, delta * 5.0)
		ator.observar(virar, delta)
		ator.ciclo.prontidao = float(partida.estado.alerta)
		ator.tensao = lerpf(ator.tensao, 0.6 if partida.estado.alerta else 0.0, delta * 5.0)
		ator.posar(tempo, passo[i], 0.0)


func _ajustar_fps(dt: float) -> void:
	var animando := modo == "filme" or acao != null or desfecho.em_cena()
	_inatividade = 0.0 if animando else _inatividade + dt
	var limite := 60
	if _sem_foco:
		limite = 30 if animando and not OS.low_processor_usage_mode else 15
	elif OS.low_processor_usage_mode or (_inatividade >= 2.0 and aviso <= 0.0):
		limite = 30
	if Engine.max_fps != limite:
		Engine.max_fps = limite


func _process(dt: float) -> void:
	_ajustar_fps(dt)
	if OS.low_processor_usage_mode:
		return
	tempo_modo += dt
	corte_pular = move_toward(corte_pular, 0.0, dt * 5.0)
	if modo in ["filme", "jogo", "captura", "fuga"]:
		var delta := minf(0.0667, dt)
		if _comando_pular or progresso_pular > 0.0:
			_atualizar_pulo(dt)
		var voltando := acao != null and acao.rebobinando
		var anterior := acao.tempo if voltando else 0.0
		if not voltando:
			tempo += delta
		aviso = maxf(0.0, aviso - delta)
		brilho = maxf(0.0, brilho - delta * 1.54)
		if modo == "jogo" and acao != null:
			var ja_liberado := pode_escolher()
			var terminou := acao.avancar(delta)
			if voltando:
				var recuo := anterior - acao.tempo
				tempo -= recuo
				delta = recuo
				acabamento.set_shader_parameter("rebobinar", sin(PI * acao.retorno) if not terminou else 0.0)
			elif not ja_liberado and (terminou or pode_escolher()):
				_registrar()
				if not terminou and not teclado:
					_passar(posicao_mouse)
			if terminou:
				_concluir_turno()
		elif desfecho.ativo:
			desfecho.rodar(tempo_modo)
		elif modo == "jogo":
			_observar(delta)
		sala.atualizar(tempo, delta, voltando)
		if modo == "filme":
			_cinema()
		_direcionar(alvo_luz)
		_projetar()
	hud.queue_redraw()
