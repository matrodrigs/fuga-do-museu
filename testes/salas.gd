extends "apoio/cena.gd"

const Mapa = preload("res://logica/mapa.gd")


func testar() -> void:
	jogo.memoria.liberadas = jogo.Mapa.ORDEM.size()
	for nivel in [Mapa.JARDIM, Mapa.ECOS, Mapa.ASTROS, Mapa.CONTRATEMPO, Mapa.ECLIPSE, Mapa.VIGILIA]:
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
			var mapa = jogo.partida.mapa
			var placa: bool = k != antes.ladra and (k in mapa.flores or k in mapa.notas)
			if placa:
				avancar_ate(jogo.acao.duracao_ladra - 0.62)
				conferir_sinais(antes)
				var mecanismo = jogo.sala.ala.portoes if k in mapa.flores else jogo.sala.ala.vitrola
				var botao: Node3D = mecanismo.flores[k] if k in mapa.flores else mecanismo.teclas[k]
				var altura := botao.position.y
				var t := pisada_na_placa()
				avancar_ate(t + 0.185)
				pausar()
				if k in mapa.flores:
					verificar(botao.position.y < altura - 0.005, "A flor cede sob o pé")
					var portoes = jogo.sala.ala.portoes
					for grade in portoes.grades:
						var curso: float = -grade.position.y / portoes.RECUO
						verificar(curso > 0.01 and curso < 0.99, "Grade entre os extremos")
					var pulsos := 0
					for luz in portoes.get_children():
						if luz is MeshInstance3D and luz.visible and luz.name.begins_with("Pulso"):
							pulsos += 1
					verificar(pulsos == 2, "Dois pulsos ligam a flor aos portões")
				else:
					verificar(jogo.som._ouvindo, "A agulha toca o disco")
					var gramofone = jogo.sala.ala.vitrola
					verificar(gramofone._tocando > 0 and gramofone._giro > 0, "Disco em movimento")
					verificar(botao.position.y < altura - 0.005, "As teclas cedem sob o pé")
					var pulso := gramofone.get_node_or_null("Pulso" + k) as MeshInstance3D
					verificar(pulso != null and pulso.visible, "A nota percorre o piso até a vitrola")
					verificar(gramofone.braco.rotation.y > -0.18, "A agulha começa na borda")
			if mapa.ponte:
				var giro: float = jogo.acao.inicio_giro
				var ponte = jogo.sala.ala.ponte
				avancar_ate(giro - 0.32)
				var dente: Vector3 = ponte._roda.basis.x
				avancar_ate(giro - 0.085)
				conferir_ponte(antes.turno)
				verificar(dente.angle_to(ponte._roda.basis.x) > 0.09, "Engrenagem prepara o giro")
				var proximo = ponte._sinais[previa.turno % 2]
				verificar(proximo.emission_energy_multiplier > 0.38, "O próximo encaixe se ilumina")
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
			if nivel == Mapa.VIGILIA and antes.turno == 0:
				verificar(jogo.grafos._caminhos[1].is_empty(), "Sem rota entre as duas metades da galeria")
			tecla(KEY_ESCAPE)
		while not angulos.is_empty():
			var fim := _rumos()
			tecla(KEY_Z)
			verificar(jogo.acao.rebobinando and _mesmos_rumos(fim), "Rebobinar sem mudar de direção")
			var turno: int = jogo.partida.estado.turno
			var instante: float = jogo.tempo
			jogo._process(0.06)
			if nivel == Mapa.VIGILIA:
				var agua = jogo.sala.galeria.agua.get_shader_parameter("instante")
				verificar(is_equal_approx(agua, jogo.tempo) and agua < instante, "A fonte volta no tempo ao desfazer")
				var jatos = jogo.sala.galeria.corrente.get_shader_parameter("instante")
				verificar(jatos == agua, "Os jatos acompanham o espelho d'água")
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
	esperar_na_entrada()
	abrir_passagem()
	seguir_o_som()


func seguir_o_som() -> void:
	for caso in [[Mapa.CONTRATEMPO, "DFD"], [Mapa.ECLIPSE, "ADFCFFD"], [Mapa.VIGILIA, "DARFCFCPRFFC"]]:
		jogo.nivel = caso[0]
		jogo._agir("repetir")
		for k in caso[1]:
			jogo._andar(k)
			var movimento = jogo.acao
			fim_turno()
			if movimento.depois.turno == caso[1].length():
				verificar(movimento.nota and not movimento.depois.alerta, "Investigar sem disparar o alarme")
				verificar(movimento.duracao < 4.2, "Resposta ágil ao gramofone do outro lado da sala")


func pisada_na_placa() -> float:
	var acao = jogo.acao
	var duarte = jogo.atores[0]
	for quadro in 80:
		var anterior: int = acao.passos[0]
		jogo._process(1.0 / 120.0)
		if anterior != acao.passos[0]:
			var pe: Node3D = duarte._pes[floori(acao.trilhas[0].fase) % 2]
			var sola: float = duarte.Sapato.SALTO if pe.rotation.x > 0.0 else -duarte.Sapato.APOIO
			var ponto := pe.to_global(Vector3(0.0, -0.09, sola))
			if ponto.distance_to(acao.destinos[0]) < 0.56:
				verificar(acao.chegou, "A placa dispara com o primeiro apoio")
				return acao.tempo
		verificar(not acao.chegou, "A placa espera o pé tocar o piso")
	verificar(false, "Faltou a pisada na placa")
	return acao.tempo


func esperar_na_entrada() -> void:
	var duarte = jogo.atores[0]
	var pes := [duarte._pes[0].global_position, duarte._pes[1].global_position]
	tecla(KEY_E)
	avancar_ate(0.28)
	verificar(duarte.quadril.y < -0.02, "Duarte recolhe o corpo ao esperar")
	for i in 2:
		verificar(pes[i].distance_to(duarte._pes[i].global_position) < 0.001, "Espera sem arrastar o pé")
	fim_turno()
	verificar(duarte.quadril.is_zero_approx() and duarte.torso.is_zero_approx(), "Fim do gesto de espera")
	jogo._agir("repetir")


func abrir_passagem() -> void:
	var portao: Node3D = jogo.sala.portao
	jogo._andar("B")
	fim_turno()
	jogo._andar("V")
	var inicio: float = jogo.acao.inicio_inspetora
	var duracao: float = jogo.acao.duracao_inspetora
	avancar_ate(inicio)
	verificar(is_zero_approx(portao.position.y), "A grade aguarda a reação de Vieira")
	avancar_ate(inicio + duracao * 0.65)
	verificar(jogo.atores[1].torso.x < -0.085, "Vieira se inclina sobre o fecho")
	var fecho := portao.position + Vector3.UP * 0.37
	verificar(jogo.alvo_luz.distance_to(fecho) < 0.14, "A lanterna ilumina o fecho da grade")
	avancar_ate(inicio + duracao * 0.81)
	var meio := portao.position.y
	verificar(meio < -0.04 and meio > -0.63, "A grade cede sob a lanterna")
	tecla(KEY_Z)
	verificar(is_equal_approx(meio, portao.position.y), "Rebobinar sem saltar a grade")
	fim_turno()
	verificar(is_zero_approx(portao.position.y), "Fecho restaurado")
	jogo._andar("V")
	fim_turno()
	verificar(portao.position.y < -0.65, "Passagem pronta para o próximo turno")
	jogo._andar("Q")
	avancar_ate(jogo.acao.inicio_inspetora + jogo.acao.duracao_inspetora * 0.55)
	verificar(portao.position.y < -0.65, "A grade permanece recolhida durante a travessia")
	fim_turno()
	verificar(is_zero_approx(portao.position.y), "A grade fecha depois de Vieira")
	tecla(KEY_Z)
	fim_turno()
	verificar(portao.position.y < -0.65, "Desfazer restaura a passagem aberta")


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
	verificar(sala.galeria.visible == Mapa.na_galeria(mapa.nivel) and sala.ala.nivel == mapa.nivel, "Sala da ronda")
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
