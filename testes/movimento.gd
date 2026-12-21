extends "apoio/cena.gd"

const Sapato = preload("res://personagens/sapatos.gd")

var deslizamento := 0.0
var sola := 0.0
var max_velocidade := 0.0
var pegadas := 0


func apoio(a, i: int, marcas: Array):
	var c = a.ciclo
	var pe: Node3D = a._pes[i]
	if c.altura[i] > 0.000001:
		marcas[i] = null
		return
	var z := Sapato.SALTO if pe.rotation.x > 0.0 else -Sapato.APOIO
	var ponto := pe.to_global(Vector3(0.0, -0.09, z))
	ponto.y = z
	if marcas[i] == null or not is_equal_approx(marcas[i].y, z):
		marcas[i] = ponto
		pegadas += 1
	else:
		deslizamento = maxf(deslizamento, ponto.distance_to(marcas[i]))


func base_da_sola(pe: Sapato) -> Array:
	var dados: Array = pe.get_child(0).mesh.surface_get_arrays(0)
	var pontos := PackedVector3Array()
	var pesos := PackedFloat32Array()
	for j in dados[Mesh.ARRAY_VERTEX].size():
		var ponto: Vector3 = dados[Mesh.ARRAY_VERTEX][j]
		if ponto.y > -0.07:
			continue
		var peso := 0.0
		for k in 4:
			if dados[Mesh.ARRAY_BONES][j * 4 + k] == 1:
				peso += dados[Mesh.ARRAY_WEIGHTS][j * 4 + k]
		pontos.append(ponto)
		pesos.append(peso)
	return [pontos, pesos]


func altura_da_sola(pe: Sapato, sola_pe: Array) -> float:
	var frente := pe.get_bone_pose(1) * pe.get_bone_rest(1).affine_inverse()
	var menor := INF
	var pontos: PackedVector3Array = sola_pe[0]
	var pesos: PackedFloat32Array = sola_pe[1]
	var mundo := pe.global_transform
	for j in pontos.size():
		var p := pontos[j]
		menor = minf(menor, (mundo * p.lerp(frente * p, pesos[j])).y)
	return menor


func repetir(policial: bool, corrida: bool):
	var a = jogo.atores[1 if policial else 0]
	var marcas := [null, null]
	a.relaxar()
	a.rotation = Vector3.ZERO
	a.position = Vector3.ZERO
	a.passada = 0.953 if corrida else 0.682
	a.corrida = 1.0 if corrida else 0.0
	var duracao := 0.284 if corrida else (0.53 if policial else 0.402)
	var pes := []
	var duplo := 0
	var voo := 0
	var pulso := []
	for p in a._pes:
		pes.append(base_da_sola(p))
	for n in 193:
		var fase := float(n) / 96.0
		a.position.z = -fase * a.passada
		a.posar(duracao * fase, PI * fase, 1.0)
		var onde: Vector3 = a._punhos[1].global_position
		pulso.append(a.to_local(onde).z)
		var apoios := 0
		for i in 2:
			var y := altura_da_sola(a._pes[i], pes[i])
			var esperado: float = a.ciclo.altura[i]
			sola = maxf(sola, absf(y - esperado))
			verificar(y >= -0.0003 and absf(y - esperado) < 0.0008, "Sola no piso em %d / %d" % [n, i])
			if y < 0.001:
				apoios += 1
			apoio(a, i, marcas)
			verificar(a._canelas[i].scale.y > 0.974 and a._canelas[i].scale.y < 1.036, "Comprimento da canela")
		if apoios == 2:
			duplo += 1
		if apoios == 0:
			voo += 1
		verificar(a._canelas[0].position.distance_to(a._canelas[1].position) > 0.122, "Joelhos separados")
	verificar(pulso.max() - pulso.min() > 0.21, "Braço livre acompanha o tronco")
	if corrida:
		verificar(voo > 25, "Fase de voo da corrida")
	elif policial:
		verificar(duplo > 17 and voo == 0, "Apoio duplo na ronda")
	else:
		verificar(voo == 0 and duplo > 4, "Passo baixo com apoio contínuo")


func jogar(nivel: int, rota: String):
	jogo.nivel = nivel
	jogo._agir("repetir")
	var duarte = jogo.atores[0]
	for k in rota:
		verificar(
			duarte._cintura.position.y < 0.88 and duarte._busto.rotation.x < -0.29,
			"Duarte se abaixa ao aguardar a escolha"
		)
		verificar(k in jogo.opcoes, "Próximo ponto livre")
		jogo._andar(k)
		var m = jogo.acao
		var marcas := [[null, null], [null, null]]
		var anterior := [[], []]
		for i in 2:
			for no in jogo.atores[i]._pes:
				anterior[i].append(no.global_position)
		for quadro in ceili(m.duracao * 96) + 1:
			if jogo.acao == null:
				break
			jogo._process(1.0 / 96.0)
			if jogo.modo != "jogo":
				break
			for i in 2:
				var tr = m.trilhas[i]
				if tr == null or tr.tempo <= 0.0 or tr.tempo >= tr.passos:
					continue
				var a = jogo.atores[i]
				if i == 0 and tr.peso > 0.99 and a.coleta < -0.15:
					verificar(a._cintura.position.y > 0.878 and absf(a._busto.rotation.x) < 0.19, "Passada ereta")
				if tr.tempo < 1.3:
					verificar(maxf(a.ciclo.altura.x, a.ciclo.altura.y) < 0.115, "Altura da primeira passada")
				verificar(a._pes[0].position.distance_to(a._pes[1].position) > 0.116, "Espaço entre os pés")
				verificar(
					a._canelas[0].position.distance_to(a._canelas[1].position) > 0.118, "Espaço na curva para " + k
				)
				for j in 2:
					var atual: Vector3 = a._pes[j].global_position
					if a.ciclo.altura[j] < 0.001:
						verificar(absf(wrapf(a._pes[j].rotation.y, -PI, PI)) < PI * 0.5, "Pé orientado na curva")
					max_velocidade = maxf(max_velocidade, 96.0 * atual.distance_to(anterior[i][j]))
					anterior[i][j] = atual
					if a.ereta < 0.001 or tr.continua:
						apoio(a, j, marcas[i])
		verificar(jogo.acao == null, "Tempo do turno")
		for i in 2:
			var tr = m.trilhas[i]
			if tr == null or jogo.modo == "captura":
				continue
			verificar(m.passos[i] == tr.passos, "Uma batida por contato")
			verificar(is_equal_approx(tr.tempo, float(tr.passos)), "Trecho concluído")
	verificar(jogo.modo == "fuga", "Fuga após a perseguição")
	var l = jogo.atores[0]
	var pontos := [null, null]
	for j in range(212, 340):
		jogo.tempo_modo = j / 120.0 - 0.001
		jogo._process(0.001)
		for i in 2:
			apoio(l, i, pontos)
		verificar(l._pes[0].position.distance_to(l._pes[1].position) > 0.124, "Plantio na meia-volta")


func escolhas(fps: int):
	jogo.nivel = 0
	jogo._agir("repetir")
	var dt := 1.0 / fps
	var ladra = jogo.atores[0]
	var lateral := 0.0
	var velocidade := 0.0
	for origem in "EBV":
		if origem != "E":
			jogo._andar(origem)
			while jogo.acao != null:
				jogo._process(dt)
		var anterior: Basis = ladra._rosto.global_basis.orthonormalized()
		for rota in jogo.opcoes.duplicate() + [""]:
			jogo._selecionar(rota)
			for i in ceili(0.44 * fps):
				jogo._process(dt)
				var atual: Basis = ladra._rosto.global_basis.orthonormalized()
				var angulo := anterior.get_rotation_quaternion().angle_to(atual.get_rotation_quaternion())
				lateral = maxf(lateral, absf(asin(atual.x.y)))
				velocidade = maxf(velocidade, angulo / dt)
				anterior = atual
			var rumo: Vector3 = ladra.global_basis.inverse() * (-anterior.z)
			var giro := atan2(-rumo.x, -rumo.z)
			if rota != "" and rota != origem:
				var alvo: float = jogo.Mapa.rumo(ladra.position, jogo.partida.mapa.posicoes[rota])
				var sentido: float = jogo.Trajeto.girar(ladra.rotation.y, alvo)
				verificar(absf(sentido) < 0.17 or giro * sentido > 0.0, "Rosto acompanha a opção " + rota)
			else:
				verificar(absf(giro) < 0.126, "O olhar volta ao centro")
		verificar(jogo.partida.estado.ladra == origem, "Prévia preserva a posição")
	verificar(lateral < deg_to_rad(4.0), "Cabeça nivelada ao escolher o caminho")
	verificar(velocidade < deg_to_rad(363.0), "Movimento contínuo do pescoço")
	print(
		fps,
		" FPS · inclinação lateral ",
		snappedf(rad_to_deg(lateral), 0.01),
		"° · giro ",
		snappedf(rad_to_deg(velocidade), 0.1),
		"°/s"
	)


func curvas_e_duto():
	jogo.nivel = 0
	var l = jogo.atores[0]
	var p = jogo.atores[1]
	var dt := 1.0 / 60.0
	for rota in ["BE", "DBE", "BDE", "BBVB", "BVQV", "BVBDB"]:
		jogo._agir("repetir")
		for alvo in rota:
			jogo._selecionar(alvo)
			for j in 25:
				jogo._process(dt)
			var olhar: float = l.cabeca.y
			jogo._andar(alvo)
			var turno = jogo.acao
			var trajeto = turno.trilhas[0]
			if trajeto and absf(olhar) > 0.2:
				verificar(olhar * trajeto.curva > 0.0, "O primeiro passo segue a prévia em " + rota)
			var subsolo := false
			var altura: float = l._cintura.position.y
			for j in 335:
				if not jogo.acao:
					break
				jogo._process(dt)
				if jogo.modo != "jogo":
					break
				if trajeto:
					var y: float = l._cintura.position.y
					verificar(absf(y - altura) < 0.056, "Altura da pelve em " + rota)
					altura = y
				if turno.usa_duto:
					subsolo = subsolo or l.position.y < -1.65
					if turno.captura_direta and l.position.y < -0.4:
						if turno.tempo / turno.duracao_ladra > 0.5:
							verificar(
								p.position.distance_to(turno.destinos[0]) > 0.78, "A inspetora libera a grade"
							)
				for ator in jogo.atores:
					var a: Vector3 = ator._canelas[0].position
					var b: Vector3 = ator._canelas[1].position
					verificar(a.distance_to(b) > 0.118, "Joelhos na curva de " + rota)
			verificar(jogo.acao == null, "Fim da ação em " + rota)
			if turno.usa_duto:
				verificar(subsolo, "Travessia abaixo do piso")
				for quadro in jogo.sala.galeria.grades.get_children():
					for folha in quadro.get_children():
						verificar(is_equal_approx(folha.scale.x, 1.0), "Fechamento da grade")
	verificar(jogo.modo == "captura", "Captura na saída do duto")


func testar() -> void:
	jogo.memoria.liberadas = jogo.Mapa.ORDEM.size()
	for fps in [30, 60, 120]:
		escolhas(fps)
	for policial in [false, true]:
		for corrida in [false, true]:
			repetir(policial, corrida)
	print("Ciclos · folga ", sola, " · erro ", deslizamento)
	curvas_e_duto()
	for i in ROTAS.size():
		jogar(i, ROTAS[i])
	verificar(max_velocidade < 10.0, "Continuidade da passada")
	verificar(deslizamento < 0.001, "Pontos de apoio no piso")
	print(
		pegadas,
		" contatos · deslizamento máximo ",
		snappedf(deslizamento * 1000.0, 0.001),
		" mm · sola ",
		snappedf(sola * 1000.0, 0.001),
		" mm · velocidade ",
		snappedf(max_velocidade, 0.01),
		" m/s"
	)
