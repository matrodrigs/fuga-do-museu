extends "apoio/cena.gd"

var deslocamentos := 0
var tempo_andando := 0.0


func testar() -> void:
	trilha_das_salas()
	passos_por_piso()
	var duracao: float = jogo.som.INTRO.get_length()
	verificar(absf(duracao - jogo.Direcao.DURACAO) < 0.07, "Duração do áudio")
	for tipo in ["passo", "corrida", "bota"]:
		for indice in 5:
			var som: AudioStream = jogo.som.FX[tipo + str(indice)]
			verificar(som.get_length() > 0.15, "Impacto de " + tipo)
			if tipo == "corrida":
				var fim: float = jogo.desfecho.ULTIMO_PASSO + som.get_length() / 0.96 + 1.0 / 30.0
				verificar(fim < jogo.desfecho.CLOSE_BOLSA, "A freada termina antes do close da bolsa")
	for nivel in jogo.Mapa.ORDEM:
		jogo._agir("menu")
		jogo._agir("ronda" + str(nivel))
		verificar(jogo.nivel == nivel and jogo.memoria.liberada(nivel), "Ronda liberada pela anterior")
		jogo._iniciar()
		pular_abertura()
		for fps in [24, 60, 144]:
			completar_ronda(fps)
		await process_frame
	var media := tempo_andando / deslocamentos
	print("Deslocamentos comuns · média de %.3f s" % media)
	verificar(media < 2.61, "Ronda e movimento cabem no mesmo turno curto")
	await brilho_do_broche()


func passos_por_piso() -> void:
	var som = jogo.som
	var mapa = jogo.Mapa
	verificar(som.has_method("pisar"), "Passos sobre os materiais do museu")
	if not som.has_method("pisar"):
		return
	som.silenciar(false)
	for caso in [
		[mapa.PRIMEIRA, "R", ""], [mapa.PRIMEIRA, "D", "metal"],
		[mapa.JARDIM, "A", "lajota"], [mapa.ECOS, "P", "madeira"],
		[mapa.ASTROS, "R", "metal"], [mapa.ASTROS, "B", ""], [mapa.TROCA, "P", "veludo"]
	]:
		var sala = mapa.new(caso[0])
		som.pisar("passo", sala.posicoes[caso[1]], sala)
		var vozes := 0
		for canal in som._canais:
			if canal is AudioStreamPlayer2D and canal.playing:
				vozes += 1
				if not canal.stream.resource_path.contains("passo"):
					verificar(canal.stream == som.FX[caso[2]], "Timbre de " + caso[2])
				var centro: float = jogo.get_viewport().get_visible_rect().get_center().x
				verificar((canal.position.x - centro) * sala.posicoes[caso[1]].x >= 0, "Lado do impacto")
		verificar(vozes == (1 if caso[2] == "" else 2), "Camadas do passo em " + sala.locais[caso[1]])
		som.parar_efeitos()
	som.silenciar(true)


func trilha_das_salas() -> void:
	var som = jogo.som
	var temas := {}
	verificar(som.MENU.loop and som.DISCO.loop and not som.INTRO.loop, "Repetição das músicas")
	for nivel in jogo.Mapa.ORDEM:
		som.musica("ronda", nivel)
		var sala: String = jogo.Mapa.RONDAS[nivel].sala
		var base: AudioStreamOggVorbis = som._partitura.get_sync_stream(0)
		var alerta: AudioStreamOggVorbis = som._partitura.get_sync_stream(1)
		verificar(base.loop and alerta.loop and base != alerta, "Camadas de " + sala)
		verificar(base.get_length() == alerta.get_length(), "Duração sincronizada em " + sala)
		var batidas := base.get_length() * base.bpm / 60.0
		verificar(base.bpm > 0 and absf(batidas - roundf(batidas)) < 0.001, "Pulso de " + sala)
		if temas.has(sala):
			verificar(temas[sala] == base, "Retorno à mesma sala")
		else:
			verificar(base != som.MENU and base not in temas.values(), "Tema próprio de " + sala)
			temas[sala] = base
		som.musica("alerta")
		som._process(1.0)
		verificar(som._partitura.get_sync_stream_volume(1) == 0.0, "Perseguição em " + sala)
		var execucao = som._faixas.jogo.get_stream_playback()
		som.musica("busca")
		som._process(1.0)
		var fundo: float = som._partitura.get_sync_stream_volume(1)
		verificar(fundo < -9.0 and fundo > -20.0, "Tensão contida ao perder a pista em " + sala)
		verificar(som._faixas.jogo.get_stream_playback() == execucao, "A busca mantém o compasso de " + sala)
		som.musica("ronda", nivel)
		som._process(1.0)
		verificar(som._partitura.get_sync_stream_volume(1) < -70.0, "Desfazer o alerta em " + sala)
	som.musica("menu")


func pular_abertura() -> void:
	var camera = jogo.camera.global_transform
	var alvo = jogo.alvo_luz
	var pontos = jogo.pontos.duplicate()
	var tempos := [
		0.1,
		2.0,
		3.45,
		6.93,
		7.55,
		10.08,
		12.75,
		14.76,
		16.43,
		17.06,
		18.46,
		19.67,
		20.62,
		22.48,
		23.97,
		24.52,
		25.37,
		26.55,
		27.83,
		29.97,
		32.55,
		jogo.Direcao.DURACAO - 0.17
	]
	if jogo.nivel != jogo.Mapa.PRIMEIRA:
		tempos = [0.12, 1.07, 1.95, 2.663, 3.21, jogo.Direcao.VISITA - 0.1]
	for t in tempos:
		jogo._agir("menu")
		jogo._agir("comecar")
		jogo.tempo_modo = t - 0.01
		jogo._process(0.01)
		verificar(jogo.modo == "filme", "Filme")
		jogo._agir("pular")
		verificar(jogo.modo == "jogo", "Modo")
		verificar(jogo.camera.global_transform.is_equal_approx(camera), "Posição da câmera")
		verificar(jogo.alvo_luz.is_equal_approx(alvo) and jogo.recorte.visible and jogo.lanterna.visible, "Luz")
		verificar(
			(
				not jogo.direcao.tela.visible
				and not jogo.direcao.poeira.visible
				and not jogo.direcao.bancada.visible
				and not jogo.direcao.terraco.visible
				and not jogo.direcao.baia.visible
			),
			"Ateliê"
		)
		verificar(
			(
				jogo.atores[0].gesto == 0.0
				and jogo.atores[1].patrulha == 0.0
				and jogo.atores[0].piscar == 0.0
				and jogo.atores[1].piscar == 0.0
			),
			"Expressão"
		)
		verificar(
			(
				jogo.atores[0].position == jogo.partida.mapa.posicoes.E
				and jogo.atores[1].position == jogo.partida.mapa.posicoes[jogo.Mapa.RONDAS[jogo.nivel].inicio]
			),
			"Pontos de partida"
		)
		for k in pontos:
			verificar(pontos[k].distance_to(jogo.pontos[k]) < 0.01, "Projeção")
	if jogo.nivel != jogo.Mapa.PRIMEIRA:
		jogo._agir("comecar")
		for quadro in int(jogo.Direcao.VISITA * 30) + 2:
			jogo._process(1.0 / 30)
			verificar(jogo.camera.global_transform.is_finite(), "Travelling de entrada")
		verificar(jogo.modo == "jogo" and jogo.partida.estado.turno == 0, "Fim da entrada")
		verificar(jogo.camera.global_transform.is_equal_approx(camera), "Câmera após a visita")


func completar_ronda(fps: int) -> void:
	jogo._agir("repetir")
	for destino in ROTAS[jogo.nivel]:
		jogo._andar(destino)
		var anterior := 0.0
		var origem: Vector3 = jogo.acao.origens[0]
		var duto: bool = jogo.acao.usa_duto
		var situacao: String = jogo.hud._turno(jogo.estado_visivel())
		var estavel := true
		var total: float = origem.distance_to(jogo.acao.destinos[0])
		var duracao: float = jogo.acao.duracao
		var deslocamento := minf(duracao, jogo.acao.inicio_giro)
		if not jogo.acao.coleta and not jogo.acao.espera and not jogo.acao.usa_duto and jogo.acao.depois.fim == "":
			deslocamentos += 1
			tempo_andando += duracao
		verificar(deslocamento < 4.3, "Duração máxima dos deslocamentos")
		verificar(duracao - deslocamento < 0.55, "Duração máxima da rotação")
		for quadro in ceili(duracao * fps) + 1:
			if jogo.acao == null:
				break
			jogo._process(1.0 / fps)
			var pos: Vector3 = jogo.atores[0].position
			var distancia := origem.distance_to(pos)
			if duto:
				distancia = origem.distance_to(Vector3(pos.x, origem.y, pos.z))
				if distancia > 0.01 and distancia < total - 0.01:
					verificar(pos.y < -2.0, "Duarte se desloca sob o piso do duto")
			verificar(distancia + 0.0001 >= anterior and distancia < total + 0.001, "Trajeto até " + destino)
			if jogo.modo == "jogo":
				if not jogo.pode_escolher():
					estavel = estavel and jogo.hud._turno(jogo.estado_visivel()) == situacao
				var folga: float = jogo.atores[0].position.distance_to(jogo.atores[1].position)
				verificar(folga > 0.72, "As duas passam sem se atravessar")
			anterior = distancia
		verificar(estavel, "Uma única indicação durante o movimento até " + destino)
		verificar(jogo.acao == null, "Fim do turno")
	verificar(jogo.modo == "fuga" and jogo.partida.estado.turno == jogo.Mapa.RONDAS[jogo.nivel].meta, "Conclusão")


func brilho_do_broche() -> void:
	jogo._agir("repetir")
	for intensidade in [1.0, 0.19, 0.12, 0.044, 0.011, 0.001, 0.00001, 0.0]:
		jogo.brilho = intensidade
		jogo.hud.queue_redraw()
		await process_frame
	verificar(jogo.modo == "jogo" and jogo.partida.estado.turno == 0, "O brilho não avança o turno")
