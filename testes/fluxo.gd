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


func conferir_destinos():
	if jogo.modo != "jogo":
		return
	var origem: String = jogo.partida.estado.ladra
	var cabeca: Vector3 = jogo.atores[0]._rosto.to_global(Vector3(0.0, 0.175, -0.045))
	var centro: Vector2 = jogo.camera.unproject_position(cabeca)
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


func completar():
	for i in 146:
		if jogo.acao == null:
			conferir_destinos()
			return
		jogo._process(1.0 / 30.0)
	verificar(false, "Turno inacabado")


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
	tecla(KEY_ESCAPE)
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
		verificar(jogo.hud._turno(jogo.partida.estado) == "Sua vez", "O destino não revela a reação")
		tecla(KEY_ENTER)
		jogo._process(0.1)
		tecla(KEY_ESCAPE)
		var p = jogo.atores[0].position
		jogo._process(0.032)
		verificar(jogo.modo == "pausa" and jogo.atores[0].position == p, "Pausar no meio de um turno")
		tecla(KEY_ENTER)
		completar()
		verificar(jogo.partida.estado.ladra == "B", "Confirmação por teclado")
		for k in ROTAS[n].substr(1):
			if k == jogo.partida.estado.ladra:
				tecla(KEY_E)
			else:
				clique(jogo.pontos[k])
			completar()
		verificar(jogo.modo == "fuga" and jogo.partida.estado.turno == n + 5, "Fuga em %d" % (n + 5))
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
	completar()
	verificar(jogo.som._modo == "alerta", "Perseguição começa na chegada")
	verificar(jogo.partida.estado.visto and jogo.partida.estado.alerta, "O feixe dispara o alarme")
	tecla(KEY_Z)
	completar()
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
	await process_frame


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
