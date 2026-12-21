extends "apoio/cena.gd"

const Mapa = preload("res://logica/mapa.gd")


func testar() -> void:
	jogo.memoria.liberadas = jogo.Mapa.ORDEM.size()
	for nivel in [Mapa.JARDIM, Mapa.ECOS, Mapa.ASTROS, Mapa.CONTRATEMPO, Mapa.ECLIPSE]:
		jogo.nivel = nivel
		jogo._agir("repetir")
		conferir_sala()
		var rota: String = ROTAS[nivel]
		var angulos: Array[Vector2] = []
		for k in rota.left(-1):
			angulos.append(_rumos())
			var antes: Dictionary = jogo.partida.estado
			var previa: Dictionary = jogo.partida.prever(k)
			verificar(k in jogo.opcoes, "Casa disponível")
			if k == antes.ladra:
				tecla(KEY_E)
			else:
				clique(jogo.pontos[k])
			verificar(jogo.acao != null and jogo.acao.depois == previa, "Destino pela tela")
			var t: float = jogo.acao.duracao_ladra
			var mapa = jogo.partida.mapa
			var placa: bool = k != antes.ladra and (k in mapa.flores or k in mapa.notas)
			if placa:
				avancar_ate(t - 0.025)
				conferir_sinais(antes)
				avancar_ate(t + 0.185)
				pausar()
				if k in mapa.flores:
					var portoes = jogo.sala.ala.portoes
					for grade in portoes.grades:
						var curso: float = -grade.position.y / portoes.RECUO
						verificar(curso > 0.01 and curso < 0.99, "Grade entre os extremos")
				else:
					verificar(jogo.som._ouvindo, "A agulha toca o disco")
					var gramofone = jogo.sala.ala.vitrola
					verificar(gramofone._tocando > 0 and gramofone._giro > 0, "Disco em movimento")
			if mapa.ponte:
				var giro: float = jogo.acao.inicio_giro
				avancar_ate(giro)
				conferir_ponte(antes.turno)
				var duarte: Vector3 = jogo.atores[0].position
				var vieira: Vector3 = jogo.atores[1].position
				var apoios := []
				for ator in jogo.atores:
					for pe in ator._pes:
						apoios.append(pe.global_position)
				avancar_ate(giro + 0.261)
				verificar(jogo.acao.girando, "Giro após a ronda")
				var x: float = absf(jogo.sala.ala.ponte.passarela.basis.x.x)
				verificar(x > 0.55 and x < 0.85, "Travessia durante o giro")
				verificar(duarte == jogo.atores[0].position and vieira == jogo.atores[1].position, "Pivô fixo")
				for ator in jogo.atores:
					for pe in ator._pes:
						verificar(
							pe.global_position.distance_to(apoios.pop_front()) < 0.001, "Apoio durante o giro"
						)
				pausar()
			if placa or (mapa.ponte and k == "R"):
				tecla(KEY_Z)
				fim_turno()
				verificar(jogo.partida.estado == antes, "Desfazer durante o movimento")
				conferir_sala()
				jogo._andar(k)
			fim_turno()
			verificar(jogo.partida.estado == previa, "Mesmo resultado após pausar e refazer")
			conferir_sala()
			tecla(KEY_G)
			await process_frame
			verificar(jogo.grafos._grafos[0] == jogo.partida.grafo_ladra, "BFS atualizado")
			verificar(jogo.grafos._grafos[1] == jogo.partida.grafo_policial, "Dijkstra atualizado")
			tecla(KEY_ESCAPE)
		while not angulos.is_empty():
			var fim := _rumos()
			tecla(KEY_Z)
			verificar(jogo.acao.rebobinando and _mesmos_rumos(fim), "Rebobinar sem mudar de direção")
			var turno: int = jogo.partida.estado.turno
			jogo._process(0.06)
			tecla(KEY_Z)
			verificar(jogo.partida.estado.turno == turno, "Não consumir dois turnos na mesma animação")
			pausar()
			fim_turno()
			verificar(_mesmos_rumos(angulos.pop_back()), "Orientação das personagens restaurada")
			conferir_sala()
		tecla(KEY_R)
		verificar(jogo.partida.estado.turno == 0, "Recomeço")
		conferir_sala()
	jogo.nivel = Mapa.PRIMEIRA
	jogo._agir("repetir")
	verificar(jogo.sala.ala == null and jogo.sala.galeria.visible, "Voltar à Galeria da Lua")


func _rumos() -> Vector2:
	return Vector2(jogo.atores[0].rotation.y, jogo.atores[1].rotation.y)


func _mesmos_rumos(rumos: Vector2) -> bool:
	for i in 2:
		if not is_zero_approx(angle_difference(rumos[i], jogo.atores[i].rotation.y)):
			return false
	return true


func conferir_sala() -> void:
	var sala = jogo.sala
	var mapa = jogo.partida.mapa
	var e: Dictionary = jogo.partida.estado
	verificar(sala.saida_aberta == (e.broche and not jogo.partida.grafo_ladra.S.is_empty()), "Saída acessível")
	verificar(not sala.galeria.visible and sala.ala.nivel == mapa.nivel, "Uma sala por ronda")
	verificar(jogo.opcoes == jogo.partida.destinos(), "Destinos atualizados")
	verificar(sala.barreira.visible != mapa.ponte, "Barreira central")
	if mapa.ponte:
		conferir_ponte(e.turno)
	conferir_sinais(e)
	for k in jogo.opcoes:
		if k != e.ladra:
			verificar(jogo._opcao(jogo.pontos[k]) == k, "Ponto clicável " + k)
	for i in 2:
		var origem: String = e.ladra if i == 0 else e.policial
		verificar(jogo.atores[i].position.is_equal_approx(mapa.posicoes[origem]), "Posição no vértice")


func conferir_sinais(e: Dictionary) -> void:
	var ala = jogo.sala.ala
	if ala.portoes:
		verificar(is_zero_approx(ala.portoes.grades[int(e.flor)].position.y), "Portão fechado")
		var recolhido: float = ala.portoes.grades[1 - int(e.flor)].position.y
		verificar(is_equal_approx(recolhido, -ala.portoes.RECUO), "Portão recolhido")
	if ala.vitrola:
		verificar(jogo.som._ouvindo == (e.eco > 0), "A valsa acompanha a distração")
		verificar(ala.vitrola._tocando == e.eco, "Sinal do gramofone e atenção da inspetora")
		verificar(ala.vitrola.ecos.size() == jogo.partida.mapa.duracao_eco, "Duração do som na sala")
		for i in ala.vitrola.ecos.size():
			verificar(ala.vitrola.ecos[i].visible == (i < e.eco), "Ondas mostram o tempo restante")


func conferir_ponte(turno: int) -> void:
	var passarela = jogo.sala.ala.ponte.passarela
	var eixo: Vector3 = Vector3.RIGHT if turno % 2 == 0 else Vector3.BACK
	verificar(is_equal_approx(absf(passarela.basis.x.dot(eixo)), 1.0), "Alinhamento da ponte")


func pausar() -> void:
	var tempo: float = jogo.acao.tempo
	var ala = jogo.sala.ala
	var giro: float = ala.ponte.passarela.rotation.y if ala.ponte else 0.0
	var disco: float = ala.vitrola.disco.rotation.y if ala.vitrola else 0.0
	tecla(KEY_ESCAPE)
	jogo._process(0.22)
	verificar(jogo.modo == "pausa" and jogo.acao.tempo == tempo, "Pausa no meio da reação")
	if ala.ponte:
		verificar(ala.ponte.passarela.rotation.y == giro, "Ponte em pausa")
	if ala.vitrola:
		verificar(ala.vitrola.disco.rotation.y == disco, "Gramofone em pausa")
	tecla(KEY_ESCAPE)


func avancar_ate(alvo: float) -> void:
	for quadro in 206:
		if not jogo.acao or jogo.acao.tempo >= alvo:
			return
		jogo._process(minf(1.0 / 30.0, alvo - jogo.acao.tempo))


func fim_turno() -> void:
	if jogo.acao:
		avancar_ate(jogo.acao.duracao + 0.01)
	verificar(jogo.acao == null, "A animação termina")
