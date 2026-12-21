extends "apoio/cena.gd"


func testar() -> void:
	trilha_das_salas()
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
	await brilho_do_broche()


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
		if temas.has(sala):
			verificar(temas[sala] == base, "Retorno à mesma sala")
		else:
			verificar(base != som.MENU and base not in temas.values(), "Tema próprio de " + sala)
			temas[sala] = base
		som.musica("alerta")
		som._process(1.0)
		verificar(som._partitura.get_sync_stream_volume(1) == 0.0, "Perseguição em " + sala)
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
		var total: float = origem.distance_to(jogo.acao.destinos[0])
		var duracao: float = jogo.acao.duracao
		var deslocamento := minf(duracao, jogo.acao.inicio_giro)
		verificar(deslocamento < 5.25, "Duração máxima dos deslocamentos")
		verificar(duracao - deslocamento < 0.55, "Duração máxima da rotação")
		for quadro in ceili(duracao * fps) + 1:
			if jogo.acao == null:
				break
			jogo._process(1.0 / fps)
			var distancia := origem.distance_to(jogo.atores[0].position)
			verificar(distancia + 0.0001 >= anterior and distancia < total + 0.001, "Trajeto até " + destino)
			anterior = distancia
		verificar(jogo.acao == null, "Fim do turno")
	verificar(jogo.modo == "fuga" and jogo.partida.estado.turno == jogo.Mapa.RONDAS[jogo.nivel].meta, "Conclusão")


func brilho_do_broche() -> void:
	jogo._agir("repetir")
	for intensidade in [1.0, 0.19, 0.12, 0.044, 0.011, 0.001, 0.00001, 0.0]:
		jogo.brilho = intensidade
		jogo.hud.queue_redraw()
		await process_frame
	verificar(jogo.modo == "jogo" and jogo.partida.estado.turno == 0, "O brilho não avança o turno")
