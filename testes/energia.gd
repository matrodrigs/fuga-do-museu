extends "apoio/cena.gd"


func testar() -> void:
	tecla(KEY_ENTER)
	jogo._process(0.05)
	verificar(jogo.abertura and Engine.max_fps == 60, "Abertura a 60 FPS")
	jogo._agir("pular")
	for i in 90:
		jogo._process(1.0 / 30.0)
	verificar(Engine.max_fps == 30 and not OS.low_processor_usage_mode, "Espera mantém animações a 30 FPS")
	var mouse := InputEventMouseMotion.new()
	mouse.position = jogo.pontos.B
	jogo._input(mouse)
	jogo._process(1.0 / 30.0)
	verificar(Engine.max_fps == 60 and jogo.foco == "B", "Escolher um destino restaura 60 FPS")
	clique(jogo.pontos.B)
	jogo._process(0.05)
	var tempo: float = jogo.acao.tempo
	tecla(KEY_P)
	jogo._process(0.05)
	await process_frame
	await process_frame
	verificar(OS.low_processor_usage_mode and jogo.hud.areas.has("retomar"), "Pausa desenhada sob demanda")
	tecla(KEY_F1)
	verificar(OS.low_processor_usage_mode and jogo.modo == "ajuda_pausa", "Ajuda mantém a pausa")
	tecla(KEY_ESCAPE)
	verificar(jogo.acao.tempo == tempo, "Pausa preserva o instante do passo")
	tecla(KEY_ESCAPE)
	jogo._process(0.05)
	verificar(not OS.low_processor_usage_mode and Engine.max_fps == 60, "Retomada fluida")
	verificar(jogo.acao.tempo > tempo, "O passo continua ao retomar")
	concluir_acao(60)
	jogo._notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	jogo._process(0.05)
	verificar(Engine.max_fps <= 15 and Engine.max_fps > 0, "Tabuleiro inativo em segundo plano")
	jogo._notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_IN)
	jogo._process(0.05)
	verificar(Engine.max_fps == 60, "O jogo recupera o foco")
	tecla(KEY_Z)
	jogo._process(0.05)
	verificar(jogo.acao.rebobinando and Engine.max_fps == 60, "Rebobinar a 60 FPS")
	concluir_acao(60)
	tecla(KEY_G)
	verificar(OS.low_processor_usage_mode and jogo.grafos.visible, "Grafo estático")
	tecla(KEY_ESCAPE)
	verificar(not OS.low_processor_usage_mode and jogo.modo == "jogo", "Saída do grafo")
	for destino in "DF":
		jogo._andar(destino)
		concluir_acao(60)
	verificar(jogo.modo == "captura", "Captura para testar a entrada do resultado")
	for i in 135:
		jogo._process(1.0 / 30.0)
	verificar(Engine.max_fps == 60, "A transição do resultado mantém a fluidez da cena")
	for i in 65:
		jogo._process(1.0 / 30.0)
	verificar(Engine.max_fps == 30, "Resultado em repouso")
