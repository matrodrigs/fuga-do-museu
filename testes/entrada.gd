extends "apoio/cena.gd"

var biombo: Node3D
var volume: AABB
var margem := INF


func oculto(de: Vector3, ate: Vector3) -> bool:
	return volume.intersects_segment(biombo.to_local(de), biombo.to_local(ate)) != null


func entrada():
	var l = jogo.atores[0]
	var p = jogo.atores[1]
	var olha: Vector3 = p._rosto.to_global(Vector3(0.0, 0.184, -0.115))
	var luz: Vector3 = jogo.lanterna.global_position
	var centro: Vector3 = l._rosto.to_global(Vector3(0.0, 0.17, 0.0))
	var eixo: Vector3 = -jogo.lanterna.global_basis.z.normalized()
	var relativo := luz.direction_to(centro)
	var iluminada: bool = (
		acos(clampf(eixo.dot(relativo), -1.0, 1.0)) < deg_to_rad(jogo.lanterna.spot_angle)
		and luz.distance_to(centro) < jogo.lanterna.spot_range
	)
	verificar(not iluminada, "Feixe inicial fora da ladra")
	for ponto in [centro, l._cintura.global_position, l._busto.to_global(Vector3(0.0, 0.354, 0.0))]:
		verificar(oculto(olha, ponto), "Biombo entre os olhos da guarda e a ladra na ronda %d" % jogo.nivel)
		verificar(oculto(luz, ponto), "Biombo entre o foco e a ladra na ronda %d" % jogo.nivel)
	verificar(
		"E" not in jogo.partida.feixe() and not jogo.partida.estado.visto and not jogo.partida.estado.alerta,
		"Entrada protegida"
	)
	verificar("B" in jogo.opcoes and "D" in jogo.opcoes, "Rotas iniciais preservadas")


func abertura():
	jogo.nivel = 0
	jogo._agir("comecar")
	var l = jogo.atores[0]
	var p = jogo.atores[1]
	for t in [18.22, 18.32, 18.42]:
		jogo.tempo_modo = jogo.Direcao.PROLOGO + t - 0.001
		jogo._process(0.001)
		var centro: Vector2 = jogo.camera.unproject_position(p.lente.global_position)
		verificar(
			jogo.direcao.reflexo > 0.0 and centro.distance_to(jogo.direcao.posicao_facho) < 1.0,
			"Reflexo na lente após a mira"
		)
	for n in 156:
		var t := 20.93 + n / 60.0
		jogo.tempo_modo = jogo.Direcao.PROLOGO + t - 0.001
		jogo._process(0.001)
		var rosto: Vector3 = l._rosto.global_position
		var olhos: Vector3 = p._rosto.global_position
		var feixe: Vector3 = jogo.lanterna.global_position
		var dir: Vector3 = -jogo.lanterna.global_basis.z.normalized()
		var olhar: Vector3 = -p._rosto.global_basis.z.normalized()
		var cotovelo: Vector3 = p.to_local(p._cotovelos[0].global_position)
		var pulso: Vector3 = p.to_local(p._punhos[0].global_position)
		if t < 23.36:
			verificar(
				dir.dot(feixe.direction_to(jogo.alvo_luz)) > 0.999,
				"Brilho da lente independente da direção da mira"
			)
		verificar(
			cotovelo.z - pulso.z > 0.185 and cotovelo.y - pulso.y < 0.19, "Punho à frente do cotovelo na patrulha"
		)
		verificar(feixe.y > 0.735, "Lanterna acima do joelho")
		verificar(olhar.dot(olhos.direction_to(rosto)) < 0.65, "Em patrulha de perfil")
		verificar(dir.dot(feixe.direction_to(rosto)) < 0.83, "Lanterna longe do esconderijo")
		verificar(l.visible and p.visible, "As duas personagens em cena")
		verificar(jogo.lanterna.global_transform.is_equal_approx(p.lente.global_transform), "Foco na mão")
	for n in 140:
		jogo.tempo_modo = jogo.Direcao.PROLOGO + 23.52 + n / 32.0 - 0.001
		jogo._process(0.001)
		verificar(
			not oculto(jogo.camera.global_position, l._rosto.global_position), "Sem corte de câmera no biombo"
		)
	jogo._agir("pular")
	entrada()


func visitas():
	var mapa = jogo.Mapa
	for nivel in mapa.ORDEM.slice(1):
		for pular in [true, false]:
			jogo.nivel = nivel
			jogo._agir("comecar")
			var ala = jogo.sala.ala
			var inicio: Dictionary = jogo.partida.estado.duplicate()
			var altura: float = jogo.lanterna.global_position.y
			var ergueu := false
			var girou := false
			var ultimo: float = 0.68 if pular else jogo.Direcao.VISITA + 0.1
			for i in ceili(ultimo * 30.0):
				jogo._process(1.0 / 30.0)
				if nivel == mapa.VIGILIA and i == 27:
					var rosto: Node3D = jogo.atores[1]._rosto
					var olhos := rosto.to_global(Vector3(0, 0.18, -0.115))
					var eixo := -rosto.global_basis.z.normalized()
					verificar(eixo.dot(olhos.direction_to(jogo.camera.position)) > 0.38, "Vieira de frente na vigília")
				ergueu = ergueu or jogo.lanterna.global_position.y > altura + 0.09
				if ala and ala.ponte:
					var x: float = absf(ala.ponte.passarela.basis.x.x)
					girou = girou or (x > 0.08 and x < 0.89)
			if pular:
				if nivel == mapa.JARDIM:
					verificar(ala.portoes.grades[0].position.y < -0.05, "A grade sobe na apresentação")
				if nivel in [mapa.ECOS, mapa.CONTRATEMPO]:
					verificar(absf(ala.vitrola.disco.rotation.y) > 0.1, "O disco desacelera na apresentação")
				jogo._agir("pular")
			else:
				if ala and ala.ponte:
					verificar(girou, "A ponte faz o primeiro giro à vista do jogador")
				if nivel in [mapa.VIGILIA, mapa.ECLIPSE]:
					verificar(ergueu, "Vieira levanta a lanterna antes da ronda")
			verificar(jogo.modo == "jogo" and jogo.partida.estado == inicio, "Visita preserva o primeiro turno")
			verificar(jogo.camera.position.is_equal_approx(jogo.OLHO), "Câmera pronta para jogar")
			if ala and ala.ponte:
				verificar(ala.ponte.passarela.basis.x.is_equal_approx(Vector3.RIGHT), "Ponte na horizontal")
			if ala and ala.vitrola:
				verificar(not ala.vitrola._tocando and not jogo.som._ouvindo, "Vitrola em silêncio")
			if ala and ala.portoes:
				verificar(is_zero_approx(ala.portoes.grades[0].position.y), "Grade na posição inicial")


func caminho(k: String):
	jogo._agir("repetir")
	jogo._andar(k)
	var l = jogo.atores[0]
	for quadro in LIMITE_TURNO_SEGUNDOS * 60:
		if jogo.acao == null:
			break
		jogo._process(1.0 / 60.0)
		for no in [
			l._rosto, l._cintura, l._pes[0], l._pes[1], l._canelas[0], l._canelas[1], l._punhos[0], l._punhos[1]
		]:
			var p: Vector3 = biombo.to_local(no.global_position)
			var r: Vector3 = p.clamp(volume.position, volume.end)
			margem = minf(margem, p.distance_to(r))
			verificar(p.distance_to(r) > 0.107, "Passagem livre até " + k + " · " + str(no.name))
	verificar(jogo.acao == null, "Fim do movimento até " + k)


func testar() -> void:
	jogo.memoria.liberadas = jogo.Mapa.ORDEM.size()
	biombo = jogo.sala.galeria.get_node("Biombo de entrada")
	volume = AABB(-jogo.sala.galeria.PAINEL * Vector3(0.5, 0.0, 0.5), jogo.sala.galeria.PAINEL)
	abertura()
	visitas()
	for ronda in 3:
		jogo.nivel = ronda
		jogo._agir("repetir")
		for i in 90:
			jogo._process(1.0 / 30.0)
			entrada()
	caminho("B")
	caminho("D")
	print("Menor folga atrás do biombo ", snappedf(margem, 0.001), " m")
