extends "apoio/cena.gd"

const CAPTURAS := {
	"Lanterna": [0, "DF"],
	"Porta em abertura": [0, "BVR"],
	"Travessia da porta": [0, "BVV"],
	"Saída do duto": [0, "BVBDB"],
	"Casa ocupada": [1, "DF"],
	"Espera": [1, "DD"],
	"Perseguição": [1, "DBE"],
	"Vitrine": [1, "BVQ"],
	"Jardim": [3, "AR"],
	"Salão": [4, "DA"],
	"Observatório": [5, "A"],
	"Cúpula": [6, "BVQ"],
	"Alcance pelas costas": [6, "BVBADARVVQ"],
	"Contratempo": [7, "DFC"],
	"Vigília": [2, "DARVQP"]
}

var cam: Transform3D
var vista: Transform3D


func andar(k: String):
	verificar(k in jogo.opcoes, "Jogada disponível " + k)
	jogo._andar(k)
	for i in 190:
		if jogo.acao == null:
			return
		if jogo.acao.captura_direta:
			verificar(jogo.acao.duracao == jogo.acao.duracao_ladra, "Sem tempo morto na captura")
		elif jogo.acao.depois.fim == "captura" and jogo.acao.duracao - jogo.acao.tempo <= 0.05:
			var ladra = jogo.atores[0]
			var alvo: Vector3 = ladra.position.direction_to(jogo.atores[1].position)
			var frente: float = -ladra.basis.z.dot(alvo)
			if frente < 0.45 and jogo.acao.trilhas[0] and not jogo.acao.coleta:
				var olhar: Vector3 = -ladra._rosto.global_basis.z.normalized()
				verificar(olhar.dot(alvo) > frente + 0.26, "Duarte percebe a aproximação antes do corte")
		jogo._process(0.05)
		if jogo.modo == "jogo":
			var p = jogo.atores[1]
			verificar(
				p.lente.global_transform.is_equal_approx(jogo.lanterna.global_transform), "Emissor fixo no bocal"
			)
			var luz: Vector3 = p.global_basis.inverse() * (-jogo.lanterna.global_basis.z)
			var angulo := absf(atan2(luz.x, -luz.z))
			verificar(angulo < 0.78, "Lanterna acompanha a curva")
			if jogo.acao != null and jogo.acao.tempo < jogo.acao.inicio_inspetora and not jogo.acao.captura_direta:
				verificar(absf(angle_difference(jogo.acao.angulos[1], p.rotation.y)) < 0.0001, "Aguarda a ladra")
	verificar(false, "Animação terminou em " + k)


func novo(nivel: int, rota: String) -> Dictionary:
	jogo.nivel = nivel
	jogo._agir("repetir")
	var anterior: Dictionary
	for k in rota:
		anterior = jogo.partida.estado
		andar(k)
	verificar(jogo.desfecho.ativo and jogo.desfecho.em_cena(), "Desfecho ativo")
	verificar(jogo.partida.estado.fim == jogo.modo and jogo.opcoes.is_empty(), "Resultado imutável")
	return anterior


func avancar(t: float):
	jogo.tempo_modo = t - 0.0001
	jogo._process(0.0001)
	verificar(jogo.camera.position.is_finite(), "Câmera em posição finita")
	verificar(jogo.direcao.tela.visible, "Ótica na tomada")
	for a in jogo.atores:
		for punho in a._punhos:
			verificar(punho.global_transform.is_finite(), "Pulso")
		for pe in a._pes:
			verificar(pe.global_transform.is_finite(), "Tornozelo")


func restaurado():
	for i in 40:
		if jogo.acao == null:
			break
		jogo._process(1.0 / 30.0)
	verificar(jogo.acao == null, "Retorno ao tabuleiro concluído")
	verificar(
		not jogo.desfecho.ativo and not jogo.desfecho.vao.visible and jogo.sala.parede_saida.visible, "Vestíbulo"
	)
	verificar(jogo.direcao.terraco.global_transform.is_equal_approx(vista), "Posição original do terraço")
	verificar(
		jogo.camera.global_transform.is_equal_approx(cam) and is_equal_approx(jogo.camera.fov, 20.0),
		"Câmera do tabuleiro"
	)
	verificar(
		not jogo.direcao.tela.visible and not jogo.direcao.terraco.visible and not jogo.direcao.poeira.visible,
		"Ótica desligada"
	)
	verificar(
		jogo.recorte.visible and jogo.lanterna.visible and jogo.halo.visible and jogo.direcao.facho == 0.0,
		"Lanterna restaurada"
	)
	verificar(
		(
			not jogo.atores[0].joia.visible
			and jogo.atores[0].ereta == 0.0
			and jogo.atores[0].mostrar == 0.0
			and jogo.atores[0].render_se == 0.0
		),
		"Ladra restaurada"
	)
	verificar(jogo.atores[1].patrulha == 0.0 and jogo.atores[1].paralisar == 0.0, "Inspetora restaurada")
	verificar(
		(
			jogo.atores[0].position == jogo.partida.mapa.posicoes[jogo.partida.estado.ladra]
			and jogo.atores[1].position == jogo.partida.mapa.posicoes[jogo.partida.estado.policial]
		),
		"Posição das personagens"
	)
	for k in jogo.partida.mapa.locais:
		var casa: Vector3 = jogo.partida.mapa.posicoes[k] + Vector3.UP * 0.05
		var projecao: Vector2 = jogo.camera.unproject_position(casa)
		verificar(jogo.pontos[k].distance_to(projecao) < 0.01, "Posição da casa " + k)
	verificar(jogo.sala.vitrine.joia.visible != jogo.partida.estado.broche, "Broche restaurado")
	verificar(jogo.modo == "menu" or jogo.opcoes == jogo.partida.destinos(), "Ações disponíveis")


func testar() -> void:
	jogo.memoria.liberadas = jogo.Mapa.ORDEM.size()
	cam = jogo.camera.global_transform
	vista = jogo.direcao.terraco.global_transform
	await fugas()
	await abordagens()
	atalhos()
	epilogo()


func epilogo() -> void:
	novo(jogo.Mapa.ECLIPSE, ROTAS[jogo.Mapa.ECLIPSE])
	var cena = jogo.direcao
	var fim = jogo.desfecho
	var barco = fim.travessia.lancha
	var pilota = fim.travessia.pilota
	var duarte = jogo.atores[0]
	verificar(fim.epilogo and jogo.som.FX.epilogo.get_length() >= fim.duracao, "Música até a fuga na baía")
	avancar(1.55)
	verificar(cena.terraco.visible and duarte.visible, "Duarte no terraço")
	avancar(3.8)
	verificar(cena.exposicao.visible and not cena.terraco.visible, "Desenho de Helena na vitrine")
	verificar(not duarte.visible and jogo.sala.vitrine.is_visible_in_tree(), "Expositor original de Eclipse")
	verificar(not jogo.sala.vitrine.joia.visible, "O desenho ocupa o lugar do broche")
	avancar(5.5)
	verificar(cena.baia.visible and not cena.exposicao.visible and barco.is_visible_in_tree(), "Embarque")
	verificar(not cena.baia.abertura.visible and duarte.visible, "Baía da fuga")
	avancar(7.21)
	verificar(pilota.chave.rotation.z < -0.8, "Duarte gira a chave")
	avancar(9.264)
	verificar(duarte.joia.is_visible_in_tree() and cena.reflexo > 0.5, "Broche na mão de Duarte")
	avancar(13.77)
	verificar(
		not duarte.joia.is_visible_in_tree() and pilota.manete.rotation.x < -0.5,
		"Acelera com o broche guardado"
	)
	avancar(16.65)
	verificar(barco.position.z < -24 and fim.travessia.espuma.visible, "Lancha em velocidade")
	verificar(barco.to_local(duarte.position).length() < 1.0, "Pilota acompanha a curva")
	avancar(18.93)
	verificar(jogo.atores[1].visible and jogo.lanterna.visible and not duarte.visible, "Vieira no cais")
	var altura: float = jogo.lanterna.position.y
	avancar(21.21)
	verificar(jogo.lanterna.position.y < altura - 0.1, "Vieira abaixa a lanterna")
	avancar(25.0)
	verificar(duarte.visible and not jogo.lanterna.visible and barco.position.z < -125, "Fuga na baía")
	verificar(cena.lente.get_shader_parameter("potencia") == 0.0, "Sem facho na panorâmica")
	avancar(fim.duracao + 0.6)
	verificar(not fim.em_cena() and cena.baia.visible, "Resultado sobre a baía")
	tecla(KEY_ENTER)
	verificar(jogo.modo == "menu" and not cena.baia.visible, "Encerramento da campanha")
	verificar(not fim.travessia.visible and cena.baia.abertura.visible, "Baía da abertura restaurada")
	novo(jogo.Mapa.ECLIPSE, ROTAS[jogo.Mapa.ECLIPSE])
	tecla(KEY_SPACE)
	for i in 23:
		jogo._process(1.0 / 60.0)
	tecla(KEY_SPACE, false)
	tecla(KEY_ENTER)
	for i in 45:
		jogo._process(1.0 / 60.0)
	verificar(fim.em_cena(), "Pressões parciais não se somam")
	jogo._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	for i in 20:
		jogo._process(1.0 / 60.0)
	verificar(fim.em_cena() and jogo.progresso_pular == 0, "Perder o foco cancela o pulo")
	tecla(KEY_ENTER, false)
	tecla(KEY_SPACE)
	for i in 55:
		jogo._process(1.0 / 60.0)
	tecla(KEY_SPACE, false)
	verificar(not fim.em_cena() and barco.is_visible_in_tree(), "Pular direto da porta para o resultado")
	tecla(KEY_R)
	verificar(jogo.modo == "jogo" and duarte.visible and not cena.baia.visible, "Recomeçar Eclipse")
	verificar(is_zero_approx(duarte.rotation.x) and is_zero_approx(duarte.rotation.z), "Inclinação restaurada")


func fugas() -> void:
	for nivel in 3:
		novo(nivel, ROTAS[nivel])
		var estado: Dictionary = jogo.partida.estado.duplicate()
		verificar(
			jogo.modo == "fuga" and jogo.som.FX.vitoria.get_length() >= jogo.desfecho.duracao, "Música da fuga"
		)
		var antes_z := 2.0
		for s in [0.016, 0.17, 0.26, 0.36, 0.51, 0.785]:
			avancar(s)
			verificar(jogo.desfecho.vao.visible, "Porta com passagem")
			var z: float = jogo.desfecho.porta.to_local(jogo.atores[0].position).z
			verificar(z < antes_z, "Cruzou a porta sem parar")
			antes_z = z
			if s > 0.51:
				verificar(z < 0.0, "Saiu do museu")
			verificar(jogo.sala.visible and jogo.atores[0].visible, "Fuga pela galeria")
		if nivel == 0:
			tecla(KEY_R)
			restaurado()
			novo(0, "BVQPS")
			avancar(0.41)
			await process_frame
			await process_frame
			verificar(jogo.hud.areas.has("pular"), "Controle para pular")
			clique(Vector2(1456, 51))
			verificar(not jogo.desfecho.em_cena(), "Pular com o mouse")
		elif nivel == 1:
			for s in [1.59, 2.12, 3.38, 4.74, 5.28, 5.91]:
				avancar(s)
				verificar(
					jogo.direcao.terraco.visible and not jogo.sala.visible and not jogo.lanterna.visible,
					"Terraço no corte"
				)
			tecla(KEY_ESCAPE)
		else:
			for frame in 426:
				jogo._process(1.0 / 60.0)
				verificar(jogo.partida.estado == estado, "Sem turno extra")
		verificar(jogo.modo == "fuga" and not jogo.desfecho.em_cena(), "Fuga terminada")
		verificar(
			(
				jogo.atores[0].joia.is_visible_in_tree()
				and jogo.atores[0].mostrar > 0.99
				and jogo.atores[0].ereta > 0.99
			),
			"Broche erguido"
		)
		verificar(
			jogo.atores[0].mao().distance_to(jogo.atores[0].joia.to_global(jogo.atores[0].joia.borda)) < 0.001,
			"Broche nos dedos"
		)
		verificar(jogo.partida.estado == estado, "Fuga preservada")
		tecla(KEY_ENTER)
		if nivel != jogo.Mapa.VIGILIA:
			var proxima = jogo.Mapa.TROCA if nivel == jogo.Mapa.PRIMEIRA else jogo.Mapa.JARDIM
			verificar(jogo.modo == "filme" and jogo.nivel == proxima, "Entrada na próxima ronda")
			tecla(KEY_ESCAPE)
		verificar(jogo.modo == ("menu" if nivel == 2 else "jogo"), "Avanço após vitória")
		restaurado()


func abordagens() -> void:
	for tipo in CAPTURAS:
		var caso: Array = CAPTURAS[tipo]
		var anterior := novo(caso[0], caso[1])
		verificar(jogo.modo == "captura", "Captura por " + tipo)
		verificar(jogo.partida.estado.turno == caso[1].length(), "Turno da captura em " + tipo)
		var trilha: AudioStreamOggVorbis = jogo.som.CAPTURA
		verificar(
			trilha.loop and trilha.loop_offset > 0.0 and trilha.loop_offset < trilha.get_length(),
			"Loop após a captura"
		)
		for s in [0.001, 0.16, 0.63, 1.44, 1.706, 1.96, 2.67, 2.84, 3.41, 4.41, 5.25, 5.76, 9.3]:
			avancar(s)
			if jogo.partida.mapa.ponte:
				var piso: Node3D = jogo.sala.ala.ponte.passarela
				for atriz in jogo.atores:
					for pe in atriz._pes:
						var p := piso.to_local(pe.global_position)
						verificar(absf(p.z) < 0.46 or p.length() < 0.62, "Apoio na ponte durante a abordagem")
			verificar(
				jogo.atores[0].ereta > 0.99 and jogo.atores[0]._rosto.global_position.y > 1.464,
				"Ladra em pé durante a abordagem"
			)
			verificar(
				jogo.atores[1].lente.global_transform.is_equal_approx(jogo.lanterna.global_transform),
				"Luz da mão na abordagem"
			)
			if s == 1.44:
				verificar(jogo.atores[1].paralisar > 0.98 and jogo.atores[1].patrulha > 0.98, "Voz de prisão")
			if s == 1.706:
				var centro: Vector2 = jogo.camera.unproject_position(jogo.lanterna.global_position)
				verificar(
					jogo.direcao.reflexo > 0.5 and jogo.direcao.posicao_facho.distance_to(centro) < 1.0,
					"Reflexo na abordagem"
				)
			if s > 3.12:
				verificar(jogo.atores[1].patrulha < 0.1, "Luz baixa com a rendição")
				verificar(jogo.atores[0].render_se > 0.99, "Rendição")
				for punho in jogo.atores[0]._punhos:
					var p: Vector2 = jogo.camera.unproject_position(punho.global_position)
					verificar(Rect2(365, 120, 1185, 669).has_point(p), "Duas mãos em quadro")
		verificar(not jogo.desfecho.em_cena() and jogo.modo == "captura", "Captura terminada")
		tecla(KEY_ENTER)
		verificar(jogo.partida.estado == anterior, "Voltar uma jogada")
		restaurado()
		if jogo.partida.mapa.ponte:
			var passarela: Node3D = jogo.sala.ala.ponte.passarela
			var eixo := Vector3.RIGHT if anterior.turno % 2 == 0 else Vector3.BACK
			verificar(absf(passarela.basis.x.dot(eixo)) > 0.999, "A ponte retoma o turno anterior à captura")
		await process_frame


func atalhos() -> void:
	for t in [0.055, 0.82, 2.12, 3.12, 4.61]:
		novo(1, "BVQ")
		avancar(t)
		if t < 4.0:
			tecla(KEY_Z)
			tecla(KEY_R)
			clique(Vector2.ZERO, MOUSE_BUTTON_RIGHT)
			verificar(jogo.desfecho.em_cena() and jogo.modo == "captura", "Apenas pular interrompe a cena")
			tecla(KEY_SPACE)
			verificar(
				jogo.modo == "captura" and not jogo.desfecho.em_cena() and jogo.atores[0].render_se > 0.98,
				"Pular captura"
			)
			tecla(KEY_Z)
		else:
			clique(Vector2(444, 412), MOUSE_BUTTON_RIGHT)
		verificar(jogo.acao != null and jogo.acao.rebobinando, "Rebobinar a captura a partir do resultado")
		restaurado()
		verificar(jogo.modo == "jogo" and jogo.partida.estado.ladra == "V", "Voltar ao tabuleiro")
	novo(1, "BVQ")
	avancar(2.17)
	tecla(KEY_ESCAPE)
	tecla(KEY_R)
	restaurado()
	verificar(jogo.partida.estado.turno == 0, "Reiniciar depois de pular a captura")
