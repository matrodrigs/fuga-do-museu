extends "apoio/cena.gd"

const Progresso = preload("res://logica/progresso.gd")


func retomadas() -> void:
	var memoria := Progresso.new()
	var partida := Progresso.Partida.new()
	for indice in jogo.Mapa.ORDEM.size():
		var nivel: int = jogo.Mapa.ORDEM[indice]
		verificar(memoria.liberadas == indice + 1 and memoria.ultima == nivel, "Ordem dos desbloqueios")
		partida.iniciar(nivel)
		for casa in ROTAS[nivel]:
			var e := partida.mover(casa)
			memoria.registrar(partida)
			var copia := Progresso.new()
			copia.parse(memoria.encode_to_text())
			copia.carregar()
			memoria = copia
			if e.fim == "fuga":
				verificar(
					memoria.percurso(nivel).is_empty() and memoria.recorde(nivel) == e.turno, "Vitória salva"
				)
			else:
				verificar(memoria.liberadas == indice + 1, "Turno sem vitória não libera fase")
				partida.iniciar(nivel)
				memoria.retomar(partida)
				verificar(partida.estado == e, "Retomar o turno da ronda %d" % nivel)
	partida.iniciar(0)
	partida.mover("D")
	partida.mover("F")
	memoria.registrar(partida)
	verificar(memoria.liberadas == 8 and memoria.percurso(0).is_empty(), "Captura após concluir a campanha")
	memoria.clear()
	memoria.set_value("jogo", "nivel", jogo.Mapa.ECOS)
	memoria.carregar()
	verificar(memoria.ultima == jogo.Mapa.ECOS and memoria.liberadas == 4, "Seleção de versão anterior")
	memoria.set_value("campanha7", "melhor", 11)
	memoria.carregar()
	verificar(memoria.liberada(jogo.Mapa.ECLIPSE) and not memoria.liberada(jogo.Mapa.VIGILIA), "Recorde antigo")
	memoria.set_value("ronda2", "melhor", 7)
	memoria.set_value("ronda2", "percurso", "BBBV")
	memoria.set_value("campanha6", "melhor", 13)
	memoria.carregar()
	verificar(memoria.liberada(jogo.Mapa.VIGILIA), "O extra continua liberado")
	verificar(memoria.recorde(jogo.Mapa.VIGILIA) == 0 and memoria.percurso(jogo.Mapa.VIGILIA).is_empty(),
		"A nova planta da galeria tem recorde e percurso próprios")
	verificar(memoria.get_value("ronda2", "melhor") == 7, "O recorde da edição original fica intacto")
	partida.iniciar(jogo.Mapa.ASTROS)
	memoria.set_value(memoria._chave(jogo.Mapa.ASTROS), "percurso", "BBAA")
	memoria.retomar(partida)
	verificar(partida.percurso() == "B" and not partida.desfez, "Preservar o último turno válido de um save antigo")
	verificar(partida.desfazer() and partida.estado.turno == 0, "O histórico do save antigo continua jogável")


func conferir_destinos():
	if jogo.modo != "jogo":
		return
	var origem: String = jogo.partida.estado.ladra
	var cabeca: Vector3 = jogo.atores[0]._rosto.to_global(Vector3(0.0, 0.175, -0.045))
	var centro: Vector2 = jogo.camera.unproject_position(cabeca)
	var setas: Array[Vector2] = []
	for destino in jogo.opcoes:
		if destino == origem:
			continue
		var trecho: String = origem + destino
		verificar(jogo._opcao(jogo.pontos[destino]) == destino, "Losango selecionável em " + trecho)
		var linha: PackedVector2Array = jogo.hud._trilho(origem, destino)
		var distancia := INF
		for i in range(1, linha.size()):
			var ponto := Geometry2D.get_closest_point_to_segment(centro, linha[i - 1], linha[i])
			distancia = minf(distancia, centro.distance_to(ponto))
		verificar(distancia > 19.0, "Traço fora do rosto em " + trecho)
		var meio := linha.size() >> 1
		var seta := linha[0].lerp(linha[1], 0.48) if meio == 1 else linha[meio]
		for outra in setas:
			verificar(seta.distance_to(outra) > 36.0, "Espaço entre as setas em " + trecho)
		setas.append(seta)


func completar():
	concluir_acao(30)
	conferir_destinos()


func testar() -> void:
	retomadas()
	verificar(
		root.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS, "Renderização em resolução nativa"
	)
	verificar(jogo.modo == "menu", "Abertura no menu")
	await process_frame
	await process_frame
	verificar(jogo.memoria.liberadas == 1 and jogo.nivel == jogo.Mapa.PRIMEIRA, "Nova campanha")
	await conferir_creditos()
	var primeiro: Rect2 = jogo.hud.areas.ronda0
	for i in range(1, jogo.Mapa.ORDEM.size()):
		var id := "ronda" + str(jogo.Mapa.ORDEM[i])
		verificar(jogo.hud.areas.has(id), "Cadeado recebe clique")
		clique(primeiro.get_center() + Vector2.RIGHT * primeiro.size.x * i)
		verificar(jogo.sobre == id and jogo.modo == "menu", "Clique no cadeado mantém o menu")
		tecla(KEY_RIGHT)
		tecla(KEY_LEFT)
		verificar(jogo.nivel == jogo.Mapa.PRIMEIRA, "A seleção não atravessa o cadeado")
	tecla(KEY_ENTER)
	tecla(KEY_ENTER, false)
	jogo._process(0.05)
	await process_frame
	await process_frame
	var pular: Vector2 = jogo.hud.areas.pular.get_center()
	clique(pular)
	for i in 12:
		jogo._process(1.0 / 30.0)
	verificar(jogo.abertura and jogo.progresso_pular > 0.4, "O anel avança sem interromper o filme")
	clique(pular, MOUSE_BUTTON_LEFT, false)
	for i in 25:
		jogo._process(1.0 / 30.0)
	verificar(jogo.abertura and jogo.progresso_pular == 0, "Soltar o clique cancela o pulo")
	clique(pular)
	jogo._process(0.05)
	jogo._passar(Vector2.ZERO)
	for i in 30:
		jogo._process(1.0 / 30.0)
	verificar(jogo.abertura and jogo.progresso_pular == 0, "Arrastar para fora cancela o pulo")
	clique(pular, MOUSE_BUTTON_LEFT, false)
	jogo.tempo_modo = jogo.Direcao.DURACAO - 1.45
	clique(pular)
	for i in 53:
		jogo._process(1.0 / 60.0)
	await process_frame
	await process_frame
	verificar(jogo.abertura and jogo.hud.areas.has("pular"), "O botão permanece até completar a pressão")
	jogo._passar(pular + Vector2.RIGHT)
	jogo._process(1.0 / 60.0)
	clique(pular, MOUSE_BUTTON_LEFT, false)
	verificar(jogo.modo == "jogo" and jogo.partida.estado.turno == 0, "Segurar o clique pula a abertura")
	for k in "BV":
		jogo._andar(k)
		completar()
	var estado: Dictionary = jogo.partida.estado.duplicate()
	jogo._agir("menu")
	tecla(KEY_ENTER)
	verificar(jogo.modo == "jogo" and jogo.partida.estado == estado, "Retomar sem repetir o filme")
	verificar(not jogo.sala.vitrine.joia.visible and jogo.sala.saida_aberta, "Broche e saída ao continuar")
	tecla(KEY_Z)
	completar()
	verificar(jogo.partida.estado.ladra == "B", "Histórico preservado")
	for k in "VQPS":
		jogo._andar(k)
		completar()
	verificar(jogo.memoria.liberadas == 2, "A vitória libera uma única ronda")
	jogo._agir("menu")
	verificar(jogo.nivel == jogo.Mapa.TROCA, "Voltar ao menu após vencer seleciona a próxima ronda")
	tecla(KEY_RIGHT)
	verificar(jogo.nivel == jogo.Mapa.PRIMEIRA, "Setas circulam pelas rondas disponíveis")
	jogo.memoria.liberadas = jogo.Mapa.ORDEM.size()
	jogo.hud.queue_redraw()
	await process_frame
	await process_frame
	for indice in jogo.Mapa.ORDEM:
		var area: Rect2 = jogo.hud.areas["ronda" + str(indice)]
		var delta: Vector2 = area.get_center() - primeiro.get_center()
		verificar(delta.x == primeiro.size.x * jogo.Mapa.ORDEM.find(indice), "Espaçamento regular")
		clique(area.get_center())
		verificar(jogo.nivel == indice and jogo.modo == "menu", "Escolha pelo losango")
		tecla(KEY_RIGHT)
		verificar(
			jogo.nivel == jogo.Mapa.ORDEM[(jogo.Mapa.ORDEM.find(indice) + 1) % jogo.Mapa.ORDEM.size()],
			"Ordem das rondas"
		)
	tecla(KEY_F1)
	verificar(jogo.modo == "regras", "Manual no menu")
	tecla(KEY_ESCAPE)
	tecla(KEY_ENTER)
	verificar(jogo.modo == "filme", "Iniciar filme")
	for i in int(30 * jogo.Direcao.DURACAO) + 4:
		jogo._process(1.0 / 30.0)
	verificar(jogo.modo == "jogo", "Fim do filme")
	for n in 3:
		await process_frame
		jogo.nivel = n
		jogo._agir("menu")
		tecla(KEY_ENTER)
		tecla(KEY_ESCAPE)
		if n == jogo.Mapa.PRIMEIRA:
			verificar(jogo.abertura, "Toque no Esc não pula a abertura")
			for i in 55:
				jogo._process(1.0 / 60.0)
			tecla(KEY_ESCAPE, false)
		verificar(jogo.modo == "jogo", "Pular o filme")
		conferir_destinos()
		jogo._process(1.0 / 60.0)
		await process_frame
		await process_frame
		verificar(not jogo.hud.areas.has("dica"), "Barra sem sugestão de jogada")
		verificar(jogo.hud.areas.has("esperar") and jogo.hud.areas.has("grafo"), "Ações da partida")
		tecla(KEY_P)
		verificar(jogo.modo == "pausa", "P abre a pausa")
		tecla(KEY_F1)
		verificar(jogo.modo == "ajuda_pausa", "Manual acessível na pausa")
		tecla(KEY_ESCAPE)
		verificar(jogo.modo == "pausa", "Manual volta para a pausa")
		tecla(KEY_P)
		verificar(jogo.modo == "jogo", "P retoma a partida")
		tecla(KEY_G)
		verificar(jogo.grafos.visible, "Modo de grafos")
		clique(Vector2(11, 11))
		tecla(KEY_H)
		verificar(jogo.foco == "" and jogo.aviso == 0.0, "Nenhuma sugestão automática")
		tecla(KEY_TAB)
		verificar(jogo.foco == "B", "Seleção do primeiro destino")
		if ROTAS[n][0] == "D":
			tecla(KEY_TAB)
		verificar(jogo.hud._turno(jogo.partida.estado) == "Sua vez", "O destino não revela a reação")
		tecla(KEY_ENTER)
		jogo._process(0.1)
		tecla(KEY_ESCAPE)
		var p = jogo.atores[0].position
		jogo._process(0.032)
		verificar(jogo.modo == "pausa" and jogo.atores[0].position == p, "Pausar no meio de um turno")
		tecla(KEY_ENTER)
		completar()
		verificar(jogo.partida.estado.ladra == ROTAS[n][0], "Confirmação por teclado")
		for k in ROTAS[n].substr(1):
			if k == jogo.partida.estado.ladra:
				tecla(KEY_E)
			else:
				clique(jogo.pontos[k])
			completar()
		verificar(jogo.modo == "fuga" and jogo.partida.estado.turno == ROTAS[n].length(), "Fuga pela galeria")
		verificar(not jogo.sala.vitrine.joia.visible and jogo.sala.saida_aberta, "Joia e porta")
		tecla(KEY_R)
		verificar(jogo.sala.vitrine.joia.visible and not jogo.sala.saida_aberta, "Restaurar cenário")
	jogo.nivel = 1
	jogo._agir("repetir")
	for k in "BVQ":
		jogo._passar(jogo.pontos[k])
		verificar(jogo.hud._turno(jogo.partida.estado) == "Sua vez", "Sem aviso antecipado de captura")
		clique(jogo.pontos[k])
		completar()
	verificar(jogo.modo == "captura", "Captura")
	jogo._process(0.63)
	await process_frame
	await process_frame
	verificar(
		jogo.hud.areas.size() == 1 and jogo.hud.areas.has("pular"), "Durante a captura só há a ação de pular"
	)
	tecla(KEY_Z)
	clique(Vector2(100, 55), MOUSE_BUTTON_RIGHT)
	verificar(jogo.desfecho.em_cena(), "Sem desfazer durante a cena")
	clique(jogo.hud.areas.pular.get_center())
	tecla(KEY_Z)
	completar()
	verificar(jogo.modo == "jogo" and jogo.partida.estado.ladra == "V", "Desfazer captura")
	verificar(jogo.partida.desfez, "Desfazer não apaga o uso de uma segunda chance")
	for k in "BDFCS":
		clique(jogo.pontos[k])
		completar()
	verificar(jogo.modo == "fuga", "Fuga pelo duto")
	verificar(jogo.memoria.recorde(1) == 6, "A volta pelo duto preserva o melhor tempo")
	tecla(KEY_R)
	verificar(not jogo.partida.desfez, "Nova tentativa recupera o bônus sem desfazer")
	tecla(KEY_2)
	jogo._process(0.04)
	tecla(KEY_P)
	tecla(KEY_P)
	verificar(jogo.som._modo == "ronda", "Retomar antes da chegada não antecipa o alarme")
	var duarte = jogo.atores[0]
	var vieira = jogo.atores[1]
	var raio := 0.0
	var energia: float = jogo.lanterna.light_energy
	for quadro in LIMITE_TURNO_SEGUNDOS * 60:
		if not jogo.acao or jogo.som._modo != "ronda":
			break
		verificar(is_equal_approx(jogo.lanterna.light_energy, energia), "A lanterna aguarda o flagrante")
		verificar(vieira.suspeita < 0.015, "Vieira não reage antes de ver Duarte")
		jogo._process(1.0 / 60.0)
		raio = duarte.position.distance_to(jogo.partida.mapa.posicoes.D)
	verificar(raio > 0.32 and raio < 1.1, "O alarme soa quando Duarte entra no feixe, ainda em movimento")
	verificar(vieira.position.is_equal_approx(jogo.partida.mapa.posicoes.C), "O alarme antecede a perseguição")
	completar()
	verificar(jogo.som._modo == "alerta", "Perseguição começa na chegada")
	verificar(jogo.partida.estado.visto and jogo.partida.estado.alerta, "O feixe dispara o alarme")
	var luz: float = jogo.lanterna.light_energy
	tecla(KEY_Z)
	verificar(is_equal_approx(luz, jogo.lanterna.light_energy), "Rebobinar mantém a luz do último quadro")
	verificar(jogo.som._modo == "alerta", "Rebobinar preserva o alarme até sair do feixe")
	tecla(KEY_P)
	tecla(KEY_P)
	verificar(jogo.som._modo == "alerta", "A pausa acompanha o quadro da volta")
	completar()
	verificar(jogo.som._modo == "ronda", "Rebobinar também desfaz a perseguição na música")
	verificar(not jogo.partida.estado.alerta, "Desfazer alarme")
	tecla(KEY_TAB)
	tecla(KEY_ENTER)
	tecla(KEY_Z)
	completar()
	verificar(jogo.partida.estado.turno == 0, "Desfazer durante movimento")
	for destino in "DE":
		clique(jogo.pontos[destino])
		completar()
	verificar(jogo.modo == "jogo" and jogo.partida.estado.ladra == "E", "Retorno pela entrada")
	tecla(KEY_R)
	tecla(KEY_1)
	jogo._process(0.08)
	await process_frame
	await process_frame
	verificar(jogo.hud.areas.has("voltar"), "Desfazer disponível já no primeiro passo")
	clique(jogo.hud.areas.voltar.get_center())
	verificar(jogo.acao.rebobinando, "O botão inverte o movimento sem concluir a jogada")
	completar()
	verificar(jogo.partida.estado.turno == 0, "Botão e atalho restauram a entrada")
	investigacao()
	escolhas_antecipadas()
	retomar_na_escolha()
	rotas_por_teclado()
	await process_frame


func investigacao() -> void:
	jogo.nivel = jogo.Mapa.PRIMEIRA
	jogo._agir("repetir")
	var normal: float = jogo.lanterna.light_energy
	var abertura: float = jogo.lanterna.spot_angle
	for k in "BBBVBD":
		jogo._andar(k)
		completar()
	var mapa = jogo.partida.mapa
	verificar(jogo.alvo_luz.distance_to(mapa.posicoes.B) < 0.2, "Lanterna investiga a última pista")
	verificar(jogo.som._modo == "busca", "O tema respira ao perder Duarte no duto")
	jogo._agir("menu")
	jogo._agir("comecar")
	verificar(jogo.partida.estado.pista == "B", "Retomar preserva a investigação")
	verificar(jogo.som._modo == "busca", "Retomar preserva o clima de investigação")
	verificar(jogo.alvo_luz.distance_to(mapa.posicoes.B) < 0.2, "A lanterna não revela o esconderijo")
	jogo._andar("D")
	completar()
	var inicio: Vector3 = jogo.alvo_luz
	var amplitude := 0.0
	var inspetora = jogo.atores[1]
	var impaciencia := 0.0
	var punho := 0.0
	var lados := Vector2.ZERO
	for i in 65:
		jogo._process(1.0 / 30.0)
		amplitude = maxf(amplitude, inicio.distance_to(jogo.alvo_luz))
		impaciencia = maxf(impaciencia, -inspetora.sorriso)
		punho = maxf(punho, inspetora.fechar_mao)
		lados.x = minf(lados.x, inspetora.cabeca.y)
		lados.y = maxf(lados.y, inspetora.cabeca.y)
	verificar(amplitude > 0.2 and amplitude < 1.3, "Vieira examina o chão ao perder a ladra")
	verificar(lados.x < -0.32 and lados.y > 0.32, "Vieira confere os dois lados")
	verificar(impaciencia > 0.3 and punho > 0.65, "Expressão e punho ao perder a pista")
	var busca: float = jogo.lanterna.light_energy
	var alcance: float = jogo.lanterna.global_position.distance_to(jogo.alvo_luz)
	var raio := alcance * tan(deg_to_rad(jogo.lanterna.spot_angle))
	verificar(raio > 0.45 and jogo.lanterna.spot_angle > abertura, "O facho abre para varrer o chão na busca")
	jogo._andar("F")
	completar()
	verificar(jogo.som._modo == "busca" and jogo.partida.estado.pista == "F", "A entrada encobre a fonte")
	verificar(jogo.alvo_luz.distance_to(mapa.posicoes.F) < 0.02, "A luz permanece na última pista")
	jogo._andar("C")
	completar()
	verificar(jogo.partida.estado.policial == "D", "Vieira contorna o biombo para reencontrar Duarte")
	verificar(jogo.som._modo == "alerta", "A perseguição retorna com o contato visual")
	var cintura: Vector3 = jogo.atores[0]._cintura.global_position
	verificar(inspetora.fechar_mao < 0.01 and absf(inspetora.sorriso) < 0.01, "Retomar a perseguição")
	verificar(jogo.alvo_luz.distance_to(cintura) < 0.15, "A lanterna volta ao corpo de Duarte")
	verificar(busca < normal and normal < jogo.lanterna.light_energy, "O foco acompanha a atenção da inspetora")


func escolhas_antecipadas() -> void:
	jogo.nivel = jogo.Mapa.PRIMEIRA
	for acao in ["clique", "teclado", "trocar", "cancelar", "pausar", "muito cedo", "apontar"]:
		jogo._agir("repetir")
		clique(jogo.pontos.B)
		clique(jogo.pontos.V)
		for quadro in LIMITE_TURNO_SEGUNDOS * 60:
			if jogo.acao.duracao - jogo.acao.tempo <= 0.2:
				break
			jogo._process(1.0 / 60.0)
		if acao in ["teclado", "trocar"]:
			tecla(KEY_RIGHT)
			tecla(KEY_ENTER)
			if acao == "trocar":
				tecla(KEY_DOWN)
				verificar(jogo.foco == "D" and jogo.proximo == "V", "Explorar sem substituir a reserva")
				tecla(KEY_ENTER)
				verificar(jogo.proximo == "D", "Enter reserva o destino em foco")
		elif acao == "apontar":
			verificar(jogo.foco == "V", "O destino sob o cursor acende quando a escolha é liberada")
		elif acao != "muito cedo":
			clique(jogo.pontos.V)
			clique(jogo.pontos.V)
		if acao in ["clique", "teclado", "apontar"]:
			var ladra = jogo.atores[0]
			var apoio: Vector3 = ladra._pes[0].global_position
			for i in 9:
				jogo._process(1.0 / 60.0)
			var alvo: float = jogo.Mapa.rumo(ladra.position, jogo.partida.mapa.posicoes.V)
			var giro: float = jogo.Trajeto.girar(ladra.rotation.y, alvo)
			verificar(giro * ladra.cabeca.y > 0.055, "Duarte antecipa o olhar antes do próximo turno")
			verificar(apoio.distance_to(ladra._pes[0].global_position) < 0.001, "Prévia sem arrastar o pé")
		verificar(jogo.partida.estado.turno == 1, "Seleção não antecipa o estado da vitrine")
		if acao == "cancelar":
			tecla(KEY_Z)
		if acao == "pausar":
			tecla(KEY_P)
			tecla(KEY_P)
		completar()
		var esperado: String = {"clique": "BV", "teclado": "BV", "trocar": "BD", "cancelar": ""}.get(acao, "B")
		verificar(jogo.partida.percurso() == esperado, "Antecipar um único destino com " + acao)


func retomar_na_escolha() -> void:
	jogo.nivel = jogo.Mapa.PRIMEIRA
	jogo._agir("repetir")
	for destino in "BV":
		jogo._andar(destino)
		for quadro in LIMITE_TURNO_SEGUNDOS * 60:
			jogo._process(1.0 / 60.0)
			if jogo.pode_escolher():
				break
		verificar(jogo.acao != null and jogo.pode_escolher(), "Escolha antes do fim da animação")
		var estado: Dictionary = jogo.partida.estado.duplicate()
		jogo._andar(jogo.opcoes[0])
		tecla(KEY_P)
		jogo._agir("menu")
		jogo._agir("comecar")
		verificar(
			jogo.modo == "jogo" and jogo.partida.estado == estado, "Retomar o turno sem executar a reserva"
		)
		if jogo.modo != "jogo":
			return


func rotas_por_teclado() -> void:
	for nivel in jogo.Mapa.ORDEM:
		jogo.nivel = nivel
		jogo._agir("repetir")
		for destino in ROTAS[nivel]:
			if destino == jogo.partida.estado.ladra:
				tecla(KEY_SPACE)
			else:
				for seta in [KEY_UP, KEY_RIGHT, KEY_DOWN, KEY_LEFT]:
					tecla(seta)
					if jogo.foco == destino:
						break
				verificar(jogo.foco == destino, "Alcançar %s com as setas na ronda %d" % [destino, nivel])
				if jogo.foco != destino:
					break
				tecla(KEY_ENTER)
			concluir_acao(30)
		verificar(jogo.modo == "fuga", "Completar a ronda %d pelo teclado" % nivel)


func conferir_creditos() -> void:
	var progresso: String = jogo.memoria.encode_to_text()
	var credito: Rect2 = jogo.hud.areas.creditos
	for id in ["som", "regras", "sair", "comecar"]:
		verificar(not credito.intersects(jogo.hud.areas[id]), "Créditos não sobrepõem " + id)
	clique(credito.get_center())
	verificar(jogo.modo == "creditos" and root.disable_3d, "Créditos abertos pelo menu")
	verificar(jogo.som._modo == "menu", "Tema do menu continua nos créditos")
	tecla(KEY_ESCAPE)
	verificar(jogo.modo == "menu", "Esc volta à capa")
	tecla(KEY_C)
	verificar(jogo.modo == "creditos", "Créditos pelo teclado")
	clique(Vector2(800, 820))
	verificar(jogo.modo == "menu" and jogo.memoria.encode_to_text() == progresso, "Voltar sem mudar o progresso")
	jogo._process(0.01)
	await process_frame
	await process_frame
