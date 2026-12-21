extends "apoio/cena.gd"

enum Superficie { PAPEL, CABO, BATENTE }

const FOLHA := preload("res://cinema/folha.gd").TAMANHO * 0.5
const Figurino = preload("res://personagens/figurino.gd")


func folgas(mao, referencia: Transform3D, superficie: Superficie, verso := false) -> Array[float]:
	var malha: Array = mao.esqueleto.get_child(0).mesh.surface_get_arrays(0)
	var ossos: Array[Transform3D] = []
	for i in mao.esqueleto.get_bone_count():
		ossos.append(
			(
				referencia
				* mao.esqueleto.get_bone_global_pose(i)
				* mao.esqueleto.get_bone_global_rest(i).affine_inverse()
			)
		)
	var distancias: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
	for i in malha[Mesh.ARRAY_VERTEX].size():
		var ponto := Vector3.ZERO
		for k in 4:
			var id: int = malha[Mesh.ARRAY_BONES][4 * i + k]
			var peso: float = malha[Mesh.ARRAY_WEIGHTS][4 * i + k]
			ponto += ossos[id] * malha[Mesh.ARRAY_VERTEX][i] * peso
		var osso: int = malha[Mesh.ARRAY_BONES][4 * i]
		var parte := ceili(osso / 3.0)
		var distancia := 1.0
		match superficie:
			Superficie.PAPEL:
				if absf(ponto.x) <= FOLHA.x and absf(ponto.z) <= FOLHA.y:
					distancia = -ponto.y if verso and parte == 5 else ponto.y
			Superficie.CABO:
				var centro := ponto - Figurino.CABO
				distancia = Vector2(centro.x, centro.y).length() - Figurino.RAIO
			Superficie.BATENTE:
				if absf(ponto.z) <= 0.145:
					distancia = ponto.x + 0.825
		distancias[parte] = minf(distancias[parte], distancia)
	return distancias


func desenho():
	jogo.nivel = jogo.Mapa.PRIMEIRA
	jogo._agir("comecar")
	verificar(jogo.abertura, "A cena da folha faz parte da abertura")
	var cena = jogo.direcao
	var luva = cena.luva
	var folha = cena.folha
	var contato := Vector3.ZERO
	var braco: MeshInstance3D = cena.manga.get_child(0)
	var vertices: PackedVector3Array = braco.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for i in 68:
		jogo.tempo_modo = jogo.Direcao.PROLOGO + 7.55 + 0.05 * i - 0.001
		jogo._process(0.001)
		var local: Transform3D = folha.transform.affine_inverse() * luva.transform
		var distancias := folgas(luva, local, Superficie.PAPEL, jogo.tempo_modo > jogo.Direcao.PROLOGO + 8.9)
		var pulso: float = luva.basis.y.angle_to(cena.manga.basis.y)
		verificar(pulso < deg_to_rad(18.0), "Pulso alinhado ao pegar a folha")
		verificar(distancias.min() > -0.0004, "Sem atravessar a folha em %.3f s" % jogo.tempo_modo)
		var antebraco: Transform3D = cena.manga.transform * braco.transform
		var altura := INF
		for v in vertices:
			altura = minf(altura, (antebraco * v).y)
		verificar(altura > 0.0, "Manga acima da mesa")
		if i == 8:
			var inicio: Vector2 = jogo.camera.unproject_position(luva.global_position)
			var ponta: Vector2 = jogo.camera.unproject_position(luva.to_global(luva.pontas[1]))
			verificar(inicio.y - ponta.y > absf(inicio.x - ponta.x) * 2.0, "Mão na vertical sobre a lua")
			verificar(distancias[1] < 0.001 and distancias[2] < 0.002, "Dedos pousam no desenho")
		if i == 28:
			verificar(distancias[5] == 1.0, "O polegar contorna a borda antes de entrar por baixo")
		if i == 35:
			verificar(distancias[2] < 0.001, "Dedo médio apoia a folha ao segurá-la")
			contato = local * luva.pinca
			verificar(contato.distance_to(folha.BORDA) < 0.011, "Pinça perto da borda da folha")
		if i >= 35:
			verificar(distancias[1] < 0.001 and distancias[5] < 0.001, "Indicador em cima e polegar por baixo")
			verificar(contato.distance_to(local * luva.pinca) < 0.0002, "Papel firme entre os dedos")
		if i == 46:
			var borda: Vector3 = folha.transform * folha.BORDA
			verificar(borda.y > folha.ALTURA + 0.14, "A ponta do desenho é erguida primeiro")
	verificar(folha.position.z > 1.0 and folha.position.y > 0.26, "A folha sai da mesa")
	jogo.tempo_modo = jogo.Direcao.PROLOGO + 6.0
	jogo._process(0.001)
	verificar(folha.desenho.get_shader_parameter("arco") == Vector2.ZERO, "A folha volta a ficar plana")
	verificar(folha.position.is_equal_approx(Vector3.UP * folha.ALTURA), "Desenho volta à mesa ao rever o filme")


func dedos():
	var l = jogo.atores[0]
	var p = jogo.atores[1]
	for distancia in folgas(p.maos[0], Transform3D.IDENTITY, Superficie.CABO):
		verificar(absf(distancia) < 0.0009, "Contato com o cabo da lanterna")
	for nome in l.maos[0].GESTOS.get_animation_list():
		var curva: Animation = l.maos[0].GESTOS.get_animation(nome)
		verificar(curva.get_track_count() == 15, "Cinco dedos com três articulações")
		for mao in [l.maos[0], l.maos[1], p.maos[0]]:
			mao.interpretar(nome, 51.3, 1.0)
			mao.articular(0.3, 0.0, 0.4, 0.1)
		for i in 5:
			var a: Vector3 = l.maos[0].pontas[i]
			var b: Vector3 = l.maos[1].pontas[i]
			verificar(a.is_equal_approx(Vector3(-b.x, b.y, b.z)), "Simetria das mãos em " + str(nome))
		var pega = p.maos[0].pontas.duplicate()
		p.maos[0].articular(0.3, 0.0, 0.4, 0.1)
		verificar(pega == p.maos[0].pontas, "Mão da lanterna mantém a empunhadura")


func empunhadura():
	var p = jogo.atores[1]
	var m = p.maos[0]
	var maior := 0.0
	p.relaxar()
	for i in 32:
		p.patrulha = i / 31.0
		for j in 24:
			p.corrida = 1.0 if j >= 12 else 0.0
			p.posar(i / 20.0, TAU * j / 12.0, 1.0)
			for alvo in [
				Vector3(0.0, 0.0, -4.0),
				Vector3(0.3, 0.1, -1.62),
				Vector3(0.66, 1.47, -2.48),
				Vector3(0.0, 0.195, -9.0)
			]:
				p.mirar(p.to_global(alvo), 1.0)
				var punho: Node3D = p._punhos[0]
				var cotovelo: Node3D = p._cotovelos[0]
				var ante := cotovelo.global_position.direction_to(punho.global_position)
				var meio: Vector3 = m.to_global((m._centros[3] + m._centros[6]) * 0.5)
				var direita := punho.global_position.direction_to(meio)
				var ang := ante.angle_to(direita)
				maior = maxf(maior, ang)
				verificar(ang < deg_to_rad(22.0), "Antebraço e palma acompanham a mira")
				verificar(punho.basis.y.y > cos(deg_to_rad(19.0)), "Pulso alinhado")
				var eixo: Vector3 = m.to_global(Figurino.CABO)
				var foco: Vector3 = -p.lente.global_basis.z
				verificar(
					(eixo + Figurino.LENTE * foco).distance_to(p.lente.global_position) < 0.0001,
					"Lente no eixo da mão"
				)
				verificar(foco.dot(eixo.direction_to(p.to_global(alvo))) > 0.999, "Facho acompanha o alvo")
	print("Maior ângulo entre antebraço e centro da palma ", snappedf(rad_to_deg(maior), 0.01), " graus")
	p.relaxar()


func coleta():
	jogo._agir("repetir")
	jogo._andar("B")
	concluir_acao(30)
	var vitrine = jogo.sala.vitrine
	var plinto: Node3D = vitrine.get_node("Plinto")
	var ladra = jogo.atores[0]
	var m = ladra.maos[1]
	var livre = ladra.maos[0]
	var broche = vitrine.joia
	var apoio: Vector3 = broche.global_position
	jogo._andar("V")
	var anterior: Quaternion = m.global_basis.get_rotation_quaternion()
	var pulso: Quaternion = livre.global_basis.get_rotation_quaternion()
	var contato := false
	for quadro in LIMITE_TURNO_SEGUNDOS * 90:
		jogo._process(1.0 / 90.0)
		if jogo.acao == null:
			break
		var t: float = ladra.coleta
		var giro: Quaternion = m.global_basis.get_rotation_quaternion()
		var esquerda: Quaternion = livre.global_basis.get_rotation_quaternion()
		if t > -0.12 and t < 0.82:
			var ponta_pe := plinto.to_local(ladra._pes[1].to_global(Vector3(0, -0.08, -0.207)))
			verificar(Vector2(ponta_pe.x, ponta_pe.z).length() > 1.0, "Sapato fora da base da vitrine")
			verificar(esquerda.angle_to(pulso) < deg_to_rad(19.0), "Rotação contínua da mão de apoio")
			for ponta in livre.pontas:
				var ponto: Vector3 = vitrine.to_local(livre.to_global(ponta))
				verificar(ponto.z > 0.505 or ponto.y > 1.065, "A mão livre contorna a quina")
			verificar(giro.angle_to(anterior) < deg_to_rad(19.0), "Rotação contínua ao recolher o broche")
			for ponta in m.pontas:
				var p: Vector3 = vitrine.to_local(m.to_global(ponta))
				verificar(p.z > 0.51 or p.y > 1.097, "Dedos acima da quina da vitrine")
		pulso = esquerda
		anterior = giro
		if t > 0.143 and t < 0.282:
			var folga := INF
			for ponta in livre.pontas:
				var p: Vector3 = vitrine.to_local(livre.to_global(ponta))
				if p.z < 0.415:
					folga = minf(folga, p.y - 1.083)
			verificar(folga > 0.004 and folga < 0.012, "Mão livre apoiada na borda da vitrine")
			var rosto: Node3D = ladra._rosto
			var olhos := rosto.to_global(Vector3(0.0, 0.168, -0.096))
			var rumo := olhos.direction_to(broche.global_position)
			verificar(-rosto.global_basis.z.normalized().dot(rumo) > 0.976, "Olhar acompanha a joia")
			verificar(ladra.ternura > 0.1, "Duarte reconhece a joia")
		if t > 0.51 and t < 0.64:
			var frente: Vector3 = -ladra._rosto.global_basis.z.normalized()
			verificar(frente.y < -0.48 and frente.x > 0.23, "Duarte olha para a bolsa ao guardar o broche")
		if t < 0.87:
			verificar(broche.visible != ladra.joia.visible, "Uma joia visível até fechar a bolsa")
		if t > 0.62 and t < broche.SOLTAR:
			var centro: Vector3 = ladra._busto.to_global(ladra.figurino.BOLSA)
			verificar(centro.distance_to(broche.global_position) < 0.028, "A joia chega à bolsa")
		if t < vitrine.CONTATO:
			verificar(broche.visible, "Broche visível antes do toque")
			verificar(broche.global_basis.x.length() >= broche.ESCALA - 0.0001, "A lente preserva a joia")
		if t > 0.17 and t < 0.63:
			contato = true
			verificar(broche.visible and is_zero_approx(vitrine.ampliacao), "Uma única lua durante a coleta")
			verificar(
				broche.to_global(broche.borda).distance_to(ladra.mao()) < 0.001, "Pinça em contato com a joia"
			)
			verificar(
				is_equal_approx(broche.global_basis.x.length(), broche.ESCALA), "Tamanho do broche preservado"
			)
	verificar(jogo.acao == null, "Fim da coleta")
	verificar(contato and not broche.visible and is_zero_approx(vitrine.ampliacao), "Joia guardada")
	jogo._voltar()
	var devolvida := false
	for i in 110:
		if jogo.acao == null:
			break
		jogo._process(1.0 / 90.0)
		if ladra.coleta > vitrine.CONTATO and ladra.coleta < broche.SOLTAR:
			verificar(broche.visible and not ladra.joia.visible, "Broche único durante a devolução")
			verificar(
				broche.to_global(broche.borda).distance_to(ladra.mao()) < 0.001, "Rebobinar mantendo a pinça"
			)
			devolvida = true
	verificar(devolvida, "Duarte recoloca o broche na vitrine")
	verificar(
		(
			broche.visible
			and is_equal_approx(vitrine.ampliacao, 1.0)
			and broche.global_position.is_equal_approx(apoio)
		),
		"Vitrine restaurada ao desfazer"
	)


func fuga():
	jogo._agir("repetir")
	for k in ROTAS[jogo.nivel]:
		jogo._andar(k)
		concluir_acao(30)
	var l = jogo.atores[0]
	var cena = jogo.desfecho
	var fase: float = cena.fase
	verificar(jogo.modo == "fuga", "Fuga iniciada")
	for lado in 4:
		cena.fase = fase + PI * 0.5 * lado
		for i in range(13, 34):
			var t := i / 60.0
			jogo.tempo_modo = t - 0.001
			jogo._process(0.001)
			var m = l.maos[0]
			var local: Transform3D = cena.porta.global_transform.affine_inverse() * m.global_transform
			var d: float = folgas(m, local, Superficie.BATENTE).min()
			verificar(d > -0.001, "Sem atravessar o batente, quadro %d" % i)
			if t > 0.321 and t < 0.445:
				verificar(d < 0.0016, "Palma apoiada na porta, quadro %d" % i)
	for i in range(92, 293, 3):
		jogo.tempo_modo = i / 30.0
		jogo._process(0.0001)
		var m = l.maos[1]
		var pos: Vector3 = m.pontas[0] - m.pontas[4]
		verificar(l.joia.visible and absf(pos.length() - 0.014) < 0.0011, "Abertura para o broche")
		verificar(l.mao().distance_to(l.joia.to_global(l.joia.borda)) < 0.0001, "Broche junto à pinça")
		verificar(is_equal_approx(l.joia.scale.x, 0.173), "A joia não muda de tamanho")
		var normal: Vector3 = m.global_basis * pos.normalized()
		verificar(normal.dot(l.joia.global_basis.z.normalized()) > 0.995, "Dedos em lados opostos da joia")
		verificar(
			l._punhos[1].basis.y.angle_to(Vector3.UP) < deg_to_rad(22.0), "Pulso alinhado ao mostrar o broche"
		)
		if i == 92:
			var centro: Vector3 = l._busto.to_global(l.figurino.BOLSA)
			verificar(l.joia.global_position.distance_to(centro) < 0.031, "O broche sai da bolsa")


func testar() -> void:
	jogo.memoria.liberadas = jogo.Mapa.ORDEM.size()
	dedos()
	empunhadura()
	desenho()
	jogo.nivel = jogo.Mapa.TROCA
	coleta()
	fuga()
