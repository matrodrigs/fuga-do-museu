extends "res://interface/desenho.gd"

const Mapa = preload("res://logica/mapa.gd")
const CAPA = preload("res://arte/noite.png")
const EQUIPE := ["Mateus Rodrigues", "Emanuele Bellarosa Gomes Moraes", "Gillia Lima Silveira"]
const CENTRO_CAPA := 354.0

var jogo
var areas: Dictionary = {}
var t := 0.0


func limpar():
	areas.clear()


func _botao(k: String, s: String, x: float, y: float, w: float, tipo: int = 0, h: float = 52.0) -> void:
	var r := Rect2(x - w * 0.5, y - h * 0.5, w, h)
	areas[k] = r
	var hover: bool = jogo.sobre == k
	var cor := MENTA if hover else PALHA
	if tipo == 1:
		var borda := _contorno(r, 11.0)
		if hover:
			_brilho(Vector2(x, y), w * 0.68, Color(MENTA, 0.105))
		draw_colored_polygon(borda, cor)
		draw_polyline(_contorno(r.grow(-4.5), 8.0), Color("69451e") if not hover else Color("346658"), 1.5, true)
		for i in [-1, 1]:
			_los(Vector2(x + i * (w * 0.5 - 22.0), y), 4.0, PETROLEO, true)
		if k == "comecar":
			_maiusculas(s, x, y + 9, 26, PETROLEO, 6.0)
		else:
			_texto(s, x, y + 8, 24, PETROLEO)
		return
	if tipo == 0:
		var borda := _contorno(r, 8.0)
		draw_colored_polygon(borda, Color("123838") if hover else Color("031417b0"))
		draw_polyline(borda, cor, 1.25, true)
	_texto(s, x, y + 7, 22, cor if hover or tipo == 0 else MARFIM)


func _som(x: float, y: float):
	var cor := MENTA if jogo.sobre == "som" else PALHA
	areas.som = Rect2(x - 29, y - 28, 58, 56)
	draw_colored_polygon(
		PackedVector2Array(
			[
				Vector2(x - 15, y - 4),
				Vector2(x - 10, y - 4),
				Vector2(x - 2, y - 11),
				Vector2(x - 2, y + 11),
				Vector2(x - 10, y + 4),
				Vector2(x - 15, y + 4)
			]
		),
		cor
	)
	if jogo.mudo:
		_linha(x + 4, y - 5, x + 14, y + 5, cor, 2.5)
		_linha(x + 4, y + 5, x + 14, y - 5, cor, 2.5)
	else:
		for i in [9.0, 16.0]:
			draw_arc(Vector2(x - 2, y), i, -0.74, 0.74, 16, cor, 2.3, true)


func _poeira(fundo: bool):
	for i in 62:
		var p := Vector2(
			fposmod(i * 257.4 + 8.0 * t, 1600.0), fposmod(812.0 - i * 54.65 - t * (5.0 + i % 6), 844.0)
		)
		var v: float = (0.5 + 0.5 * sin(i * 2.39 + t * 1.12)) * (0.47 if fundo else 0.19)
		draw_circle(p, 0.9 + (i % 3) * 0.44, Color(PALHA, v), true, -1, true)


func _draw():
	if jogo == null:
		return
	areas.clear()
	t = jogo.tempo_modo
	match jogo.modo:
		"menu", "creditos":
			_capa()
			if jogo.modo == "creditos":
				_creditos()
			else:
				_menu()
		"regras":
			draw_texture_rect(CAPA, TELA, false)
			_manual()
		"filme":
			_intro()
		"jogo":
			_jogo()
		"captura", "fuga":
			_resultado()
		"pausa":
			_pausa()
		"ajuda", "ajuda_pausa":
			_manual()
	if jogo.corte_pular > 0.0:
		draw_rect(TELA, Color(Color("020708"), smoothstep(0.0, 1.0, jogo.corte_pular)))


func _setas(x: float) -> void:
	var ativas: bool = jogo.memoria.liberadas > 1
	for lado in [-1.0, 1.0]:
		var id := "esquerda" if lado < 0 else "direita"
		var p := Vector2(x + 165.0 * lado, 645)
		if ativas:
			areas[id] = Rect2(p - Vector2(28, 28), Vector2(56, 56))
		var cor := MENTA if jogo.sobre == id else PALHA
		if not ativas:
			cor = Color("998566")
		draw_circle(p, 18.5, Color("05171ad9"), true, -1, true)
		draw_arc(p, 18.5, 0, TAU, 48, Color(cor, 0.64 if ativas else 0.4), 1.4, true)
		var ponta := Vector2(lado * 3.7, 0)
		draw_polyline(
			PackedVector2Array([p - ponta + Vector2.UP * 8, p + ponta, p - ponta + Vector2.DOWN * 8]),
			cor,
			2.25,
			true
		)


func _cadeado(p: Vector2, extra: bool, realce: bool) -> void:
	var cor := PALHA if extra else Color("c9a96e")
	if realce:
		cor = MARFIM
	var r := 5.0 if extra else 3.8
	var arco := p + Vector2(0, -3.8)
	var corpo := Rect2(p + Vector2(-6, -2.5), Vector2(12, 10))
	if extra:
		corpo = corpo.grow(1.8)
	draw_arc(arco, r, PI, TAU, 16, cor, 1.9, true)
	for lado in [-1.0, 1.0]:
		var base: Vector2 = arco + Vector2.RIGHT * r * lado
		draw_line(base, base + Vector2.DOWN * 3, cor, 1.9, true)
	draw_colored_polygon(_contorno(corpo, 2.5 if extra else 1.5), cor)
	if extra:
		var lua := corpo.get_center()
		draw_circle(lua, 4.6, PETROLEO, true, -1, true)
		draw_circle(lua + Vector2(1.9, -0.4), 3.7, cor, true, -1, true)
		for s in [-1, 1]:
			_los(p + Vector2(10.5 * s, 3), 1.7, PALHA, true)
	else:
		var centro := corpo.get_center()
		draw_circle(centro + Vector2.UP, 1.6, PETROLEO, true, -1.0, true)
		draw_line(centro, centro + Vector2.DOWN * 2.5, PETROLEO, 1.6, true)


func _rondas(x: float) -> void:
	_setas(x)
	var nome: String = Mapa.RONDAS[jogo.nivel].nome
	if jogo.nivel == Mapa.VIGILIA:
		nome = "Extra · " + nome
	_texto(nome, x, 653, 25, MARFIM)
	const PASSO := 30.0
	var meio := (Mapa.ORDEM.size() - 1) * 0.5
	for i in Mapa.ORDEM.size():
		var nivel: int = Mapa.ORDEM[i]
		var p := Vector2(x + (i - meio) * PASSO, 693)
		var id := "ronda" + str(nivel)
		areas[id] = Rect2(p - Vector2(PASSO * 0.5, 16), Vector2(PASSO, 32))
		if not jogo.memoria.liberada(nivel):
			_cadeado(p, nivel == Mapa.VIGILIA, jogo.sobre == id)
			continue
		var escolhida: bool = jogo.nivel == nivel
		var completa: bool = jogo.memoria.recorde(nivel) > 0
		var cor := MENTA if jogo.sobre == id or completa else PALHA
		if nivel == Mapa.VIGILIA:
			_lua(p, 6.8, cor)
		else:
			_los(p, 5.0, cor, completa or escolhida, 1.5)
		if escolhida:
			_los(p, 13.0 if nivel == Mapa.VIGILIA else 9.5, PALHA, false, 1.5)
	var chave := "ronda" + str(jogo.nivel)
	var recorde: int = jogo.memoria.recorde(jogo.nivel)
	if jogo.sobre.begins_with("ronda") and jogo.sobre != chave:
		var indice := int(jogo.sobre.trim_prefix("ronda"))
		if jogo.memoria.liberada(indice):
			_texto(Mapa.RONDAS[indice].nome, x, 731, 19, PALHA)
	elif recorde > 0:
		_texto("Recorde de %d turnos" % recorde, x, 731, 20, MENTA, true, false, true)


func _capa() -> void:
	draw_texture_rect(CAPA, TELA, false)
	_degrade(Rect2(0, 692, 1600, 208), 1, Color("021416b3"))
	_degrade(Rect2(0, 496, 730, 590), 3, Color("021214e6"))
	_degrade(Rect2(237, 502, 500, 428), 3, Color("041415cd"))
	_poeira(true)
	_brilho(Vector2(914, 379), 58.0, Color(PALHA, 0.14 + 0.07 * sin(t * 1.9)))
	_brasa(Vector2(914, 379), 29.0, pow(0.5 + 0.5 * sin(t * 1.79), 6.0))
	_brasa(Vector2(851, 446), 13.0, pow(0.5 + 0.5 * sin(t * 1.79 + 2.8), 6.0))
	var x := CENTRO_CAPA
	_joia(Vector2(x, 130), 24.0)
	_brasa(Vector2(x + 11, 130), 9, 0.49 + 0.35 * sin(t * 1.68))
	for s in [-1.0, 1.0]:
		_linha(x + s * 56, 134, x + s * 149, 134, BRONZE, 1.15)
		_los(Vector2(x + s * 154.0, 134), 3.2, BRONZE, true)


func _creditos() -> void:
	var x := CENTRO_CAPA
	_maiusculas("FUGA DO MUSEU", x, 224, 20, PALHA, 6.0)
	_texto("Créditos", x, 325, 76, MARFIM, true, true)
	_cenefa(x, 379, 199)
	for i in EQUIPE.size():
		var y := 461.0 + 87.0 * i
		var u := smoothstep(0.04 + 0.08 * i, 0.41 + 0.08 * i, t)
		_texto(EQUIPE[i], x, y + 9.0 * (1.0 - u), 29, Color(MARFIM, u), true, false, true)
		if i < EQUIPE.size() - 1:
			_estrela(Vector2(x, y + 34.0), 5.0, Color(OURO, u))
	_cenefa(x, 701, 199)
	_voltar(x, 822)


func _menu():
	var x := CENTRO_CAPA
	_maiusculas("FUGA", x, 264, 118, Color("fff0c6"), 19.0, true)
	_maiusculas("DO", x, 303, 28, OURO, 7.0, true)
	for s in [-1.0, 1.0]:
		_linha(x + s * 47, 292, x + s * 200, 292, BRONZE, 1.0)
		_los(Vector2(x + s * 45, 292), 3.2, OURO, true)
	_maiusculas("MUSEU", x, 408, 118, Color("f6cb80"), 1.0, true)
	_maiusculas(Mapa.RONDAS[jogo.nivel].sala.to_upper(), x, 464, 20, Color("d1bea2"), 7.0)
	var acao := "JOGAR" if jogo.memoria.percurso(jogo.nivel).is_empty() else "CONTINUAR"
	_botao("comecar", acao, x, 566, 352, 1, 67)
	_rondas(x)
	_som(x - 192, 822)
	_botao("regras", "Como jogar", x - 71, 822, 147, 2)
	_botao("creditos", "Créditos", x + 75, 822, 113, 2)
	_botao("sair", "Sair", x + 184, 822, 77, 2)
	for px in [x - 151, x + 10, x + 140]:
		_linha(px, 811, px, 833, Color(BRONZE, 0.62), 1.25)
	if t < 0.7:
		draw_rect(TELA, Color(Color("030f11"), 1.0 - smoothstep(0.06, 0.7, t)))


func _cinemascope(q: float):
	var cena = jogo.direcao
	var luz: float = cena.claridade
	if cena.reflexo > 0.0:
		var reflexo: float = cena.reflexo
		var p: Vector2 = cena.posicao_facho
		if p.y < 860.0:
			_brilho(p, 358.0, Color(Color("ff9e36"), 0.49 * reflexo))
			_brasa(p, 43.0, reflexo)
			_brilho(p.lerp(Vector2(800, 450), 1.41), 65.0, Color(Color("447679"), 0.45 * reflexo))
	if luz > 0.0:
		draw_rect(TELA, Color(Color("ffce8b"), luz * 0.68))
	draw_rect(Rect2(0, 0, 1600, 110 * q), Color("020708"))
	draw_rect(Rect2(0, 900 - 110 * q, 1600, 110 * q), Color("020708"))


func _pular(s: float):
	if jogo.pulo_longo:
		_segurando_pular(s)
		return
	areas.pular = Rect2(1396, 12, 180, 80)
	var cor := MENTA if jogo.sobre == "pular" else Color(Color("bda880"), 1.0 - 0.62 * smoothstep(0.92, 2.82, s))
	_maiusculas("PULAR", 1463, 62, 16, cor, 3.0)
	_linha(1512, 48, 1518, 56, cor, 1.6)
	_linha(1512, 64, 1518, 56, cor, 1.6)


func _segurando_pular(s: float) -> void:
	areas.pular = Rect2(1306, 15, 269, 80)
	var p: float = jogo.progresso_pular
	if p > 0.85:
		draw_rect(TELA, Color(Color("020708"), smoothstep(0.85, 1.0, p)))
	var centro := Vector2(1532, 55)
	var aceso := smoothstep(0.0, 0.14, p)
	var fechar := smoothstep(0.84, 0.98, p)
	var raio := 18.0 + 3.0 * aceso - 1.5 * fechar
	var destaque := 1.0 if jogo.sobre == "pular" else aceso
	var alfa := lerpf(1.0 - 0.49 * smoothstep(1.6, 3.3, s), 1.0, destaque)
	var cor := Color(PALHA.lerp(MENTA, destaque), alfa)
	_texto("Segure para pular", 1409, 62, 21, cor)
	draw_arc(centro, raio, 0, TAU, 72, Color(cor, alfa * 0.49), 1.65, true)
	if p > 0.0:
		var fim := p * TAU - PI * 0.5
		var ponta := centro + Vector2.from_angle(fim) * raio
		_brilho(centro, 43, Color(MENTA, 0.18 * aceso + 0.36 * fechar))
		draw_arc(centro, raio, -PI * 0.5, fim, 72, MENTA, 3.1, true)
		_brilho(ponta, 15, Color(PALHA, 0.79 * aceso))
		_estrela(ponta, 7.2 * aceso, MARFIM)
		if fechar > 0.0:
			draw_arc(centro, raio + 10 * fechar, 0, TAU, 72, Color(MENTA, sin(PI * fechar) * 0.64), 1.4, true)
	for x in [-5.5, 1.5]:
		var a := centro + Vector2(x + 1.5 * fechar, 0)
		var seta := PackedVector2Array([a + Vector2(0, -6), a + Vector2(5.3, 0), a + Vector2(0, 6)])
		draw_polyline(seta, cor, 2.1, true)


func _intro():
	var s: float = jogo.tempo_modo
	if not jogo.abertura:
		var fim: float = jogo.Direcao.VISITA
		_cinemascope(1.0 - smoothstep(fim - 1.37, fim, s))
		draw_rect(TELA, Color(Color("010304"), 1.0 - smoothstep(0.0, 0.438, s)))
		if s < fim - 1.3:
			var a := smoothstep(0.14, 0.737, s) * (1.0 - smoothstep(fim - 1.98, fim - 1.37, s))
			var ronda: Dictionary = Mapa.RONDAS[jogo.nivel]
			var titulo: String = (
				ronda.nome if jogo.nivel in [Mapa.TROCA, Mapa.VIGILIA, Mapa.ECLIPSE] else ronda.sala
			)
			_maiusculas(titulo.to_upper(), 800, 852, 25, Color(PALHA, a), 7.0, true)
			_pular(s)
		return
	s -= jogo.Direcao.PROLOGO
	var q := 1.0 - smoothstep(26.5, 27.97, s)
	_cinemascope(q)
	var escuro := 1.0 - smoothstep(0.0, 0.86, t)
	escuro += 0.36 * (1.0 - smoothstep(0.0, 0.18, absf(s - 3.54)))
	escuro += 0.48 * (1.0 - smoothstep(0.0, 0.167, absf(s - 15.18)))
	escuro += 0.34 * (1.0 - smoothstep(0.0, 0.14, absf(s - 20.93)))
	if escuro > 0.0:
		draw_rect(TELA, Color(Color("010304"), escuro))
	if t < 6.0:
		var entrada := smoothstep(2.37, 3.26, t) * (1.0 - smoothstep(5.31, 5.95, t))
		_maiusculas("RIO DE JANEIRO", 800, 852, 21, Color(PALHA, entrada), 7.0, true)
	for legenda in [
		[3.82, 7.25, "Minha mãe me prometeu a Lua."],
		[7.68, 10.78, "Fez uma de ouro e pérolas."],
		[11.13, 15.12, "O museu ficou com a joia. E apagou o nome dela."],
		[15.88, 19.32, "A inspetora Vieira fazia a última ronda."],
		[19.62, 23.22, "Esperei a luz passar."],
		[23.74, 27.25, "Hoje a Lua volta pra casa."]
	]:
		if s > legenda[0] and s < legenda[1]:
			var a := (
				smoothstep(legenda[0], legenda[0] + 0.27, s)
				* (1.0 - smoothstep(legenda[1] - 0.29, legenda[1], s))
				* q
			)
			_texto(legenda[2], 800, 853, 32, Color(MARFIM, a))
	if s < 26.68 or jogo.progresso_pular > 0.0:
		_pular(t)


func _trilho(de: String, ate: String) -> PackedVector2Array:
	var a: Vector2 = jogo.pontos[de]
	var b: Vector2 = jogo.pontos[ate]
	var sobe := b.y < a.y
	var base := a if sobe else b
	var topo := b if sobe else a
	var trecho := de + ate if sobe else ate + de
	var piso: String = jogo.partida.mapa.flores + jogo.partida.mapa.notas
	var controle_base: Vector2
	var controle_topo: Vector2
	var inicio := 0.094
	var fim := 0.926
	var segmentos := 28
	match trecho:
		"EB" when Mapa.na_galeria(jogo.nivel):
			controle_base = base + Vector2(-176, -38)
			controle_topo = topo + Vector2(-216, -43)
			inicio = 0.063
			fim = 0.955
		"DE" when Mapa.na_galeria(jogo.nivel):
			controle_base = base + Vector2(-117, -24)
			controle_topo = topo + Vector2(2, 107)
			inicio = 0.071
		"DB":
			controle_base = base + Vector2(72 if jogo.nivel == Mapa.VIGILIA else 112, -81)
			controle_topo = topo + Vector2(4, 95)
			inicio = 0.059
			segmentos = 44
		"DA" when jogo.nivel == Mapa.VIGILIA:
			controle_base = base + Vector2(127, -20)
			controle_topo = topo + Vector2(-9, 93)
			inicio = 0.058
			fim = 0.805
		"RV", "FR", "PQ" when jogo.nivel in [Mapa.PRIMEIRA, Mapa.TROCA]:
			var desvio := -92.0 if trecho in ["RV", "FR"] else 127.0
			controle_base = base + Vector2(desvio, -26)
			controle_topo = topo + Vector2(desvio, 20)
		_ when absf(base.x - topo.x) < (base.y - topo.y) * 0.84:
			var lado := 1.0 if topo.x > base.x else -1.0
			controle_base = base + Vector2(123.0 * lado, -23.0)
			controle_topo = topo + Vector2(41.0 * lado, 37.0)
			inicio = 0.21 if trecho[0] in piso else 0.066
			fim = 0.72 if trecho[1] in piso else 0.88
		_:
			var recuo := 59.0 if de in piso else 20.0
			var margem := 59.0 if ate in piso else 20.0
			return PackedVector2Array([a.move_toward(b, recuo), b.move_toward(a, margem)])
	var pontos := PackedVector2Array()
	for i in segmentos + 1:
		pontos.append(
			base.bezier_interpolate(controle_base, controle_topo, topo, lerpf(inicio, fim, float(i) / segmentos))
		)
	if not sobe:
		pontos.reverse()
	return pontos


func _caminho(de: String, ate: String, cor: Color, esp: float, pontilhado: bool = false) -> void:
	var trilho := _trilho(de, ate)
	draw_polyline(trilho, Color("00161685") if esp > 2.0 else Color("00161632"), esp + 1.7, true)
	if not pontilhado:
		draw_polyline(trilho, cor, esp, true)
	elif trilho.size() == 2:
		draw_dashed_line(trilho[0], trilho[1], cor, esp, 8.0)
	else:
		draw_multiline(trilho.slice(0, -1), cor, esp, true)
	if esp > 2.0:
		var meio := floori(trilho.size() * 0.5)
		var p := trilho[0].lerp(trilho[1], 0.48) if meio == 1 else trilho[meio]
		var d := (trilho[meio] - trilho[meio - 1]).normalized() * 12.0
		draw_polyline(PackedVector2Array([p - d.rotated(0.59), p, p - d.rotated(-0.59)]), cor, 3.0, true)


func _caminhos(e: Dictionary, em_movimento: String) -> void:
	var mapa: Mapa = jogo.partida.mapa
	var livre := em_movimento.is_empty()
	var turno: int = e.turno if livre else jogo.acao.antes.turno
	for trecho: String in mapa.rotas:
		if trecho[0] in em_movimento or trecho[1] in em_movimento:
			continue
		if not mapa.passagem(trecho, e.flor, turno):
			continue
		var duto: bool = trecho == Mapa.DUTO
		var disponivel: bool = livre and trecho.contains(e.ladra)
		var inverter: bool = disponivel and trecho[1] == e.ladra
		var tinta := (
			Color(MENTA, 0.9 if not duto else 0.70) if disponivel else Color(PALHA, 0.26 if not duto else 0.15)
		)
		var esp := 2.15 if disponivel else 1.05
		var de: String = trecho[1] if inverter else trecho[0]
		var ate: String = trecho[0] if inverter else trecho[1]
		_caminho(de, ate, tinta, esp, duto)
		if duto and disponivel and jogo.nivel != Mapa.VIGILIA:
			_texto("DUTO", 500, 496, 16, MENTA, true, false, true)


func _nome_destino(destino: String, ponto: Vector2, cor: Color) -> void:
	var nome: String = jogo.partida.mapa.locais[destino]
	var largura := fonte.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 37.0
	var lado := -1.0 if destino in ["E", "Q", "P", "C"] else 1.0
	var centro := ponto + Vector2(lado * (largura * 0.5 + 48.0), 38.0)
	var placa := Rect2(centro.x - largura * 0.5, centro.y - 19, largura, 38)
	var borda := _contorno(placa, 7.0)
	draw_colored_polygon(borda, Color("05191afa"))
	draw_polyline(borda, Color(cor, 0.58), 1.1, true)
	_texto(nome, centro.x, centro.y + 7, 22, cor)


func _marcas(e: Dictionary) -> void:
	var livre: bool = jogo.pode_escolher()
	var opcoes: Array = jogo.opcoes if livre else []
	var feixe: Array = [] if e.alerta else jogo.partida.feixe(e)
	var p: Dictionary = jogo.pontos
	var foco: String = jogo.foco
	var em_movimento := ""
	var abrir := 1.0
	if livre and jogo.acao:
		abrir = smoothstep(0.0, 0.123, jogo.acao.tempo - jogo.acao.escolha_em)
	elif not livre:
		var antes: Dictionary = jogo.acao.antes
		var depois: Dictionary = jogo.acao.depois
		em_movimento = antes.ladra + antes.policial + depois.ladra + depois.policial
		if jogo.acao.girando:
			em_movimento += "R"
	_caminhos(e, em_movimento)
	for k in p:
		if k in em_movimento:
			continue
		var a: Vector2 = p[k]
		var pode: bool = k in opcoes and k != e.ladra
		var ativo: bool = foco == k
		var escolhido: bool = k == jogo.proximo
		var vigia: bool = k in feixe
		var placa: bool = k in jogo.partida.mapa.notas or k in jogo.partida.mapa.flores
		var saida: bool = k == "S" and jogo.sala.saida_aberta
		var cor := PALHA if k == "V" and not e.broche else (MENTA if saida else Color("e5c78b"))
		if placa and pode and not jogo.teclado and not vigia and k != e.policial:
			var r := 65.0 + (a.y - 482) * 0.025 + 1.16 * sin(t * 3.15) - 5.0 * (1.0 - abrir)
			draw_set_transform(a, 0.0, Vector2(1.0, 0.735 + (a.y - 482) * 0.00043))
			var arco_livre := 0.697 if escolhido else 0.192 + 0.124 * abrir
			for i in 4:
				var arco := PI * 0.5 * i
				var centro := Vector2.from_angle(arco) * (5.2 if ativo else 0.0)
				draw_arc(centro, r, arco - arco_livre, arco + arco_livre, 16, Color("03191aba"), 5.3, true)
				draw_arc(centro, r, arco - arco_livre, arco + arco_livre, 16, MENTA, 2.76, true)
			draw_set_transform(Vector2.ZERO)
		elif pode:
			var risco: bool = vigia or k == e.policial
			cor = CORAL if risco else MENTA
			var tinta := PETROLEO if escolhido else cor
			var raio: float = 16.0 + 5.0 * abrir + (4.0 if ativo else 0.0) + 1.15 * sin(t * 3.35)
			_brilho(a, 71.0 if ativo else 47.0, Color(cor, 0.35))
			_los(a, raio + 3, Color("03191aee"), true)
			_los(a, raio, cor, escolhido, 2.7)
			if ativo:
				_los(a, raio + 7, Color(cor, 0.87), false, 1.4)
			if jogo.teclado:
				_texto(str(opcoes.find(k) + 1), a.x, a.y + 7, 21, tinta)
			elif risco:
				_texto("!", a.x, a.y + 7, 22, tinta)
			else:
				_estrela(a, 11.0 if ativo else 8.0, tinta)
			if risco and jogo.teclado:
				_texto("!", a.x - 34, a.y + 5, 25, CORAL, true, false, true)
		elif livre and k == e.ladra:
			draw_arc(a, 24, -PI if escolhido else -0.03, PI + 0.03, 40, Color(MENTA, 0.88), 2.65, true)
			_estrela(a + Vector2(0, 26), 6, MENTA)
		elif not (livre and k == e.policial) and (not placa or vigia):
			_los(a, 7.8, Color("05171999"), true)
			_los(a, 7.8, CORAL if vigia else Color(cor, 0.76), false, 1.45)
			if vigia or saida or (k == "V" and not e.broche):
				_los(a, 4.0, CORAL if vigia else cor, true)
		if k == "V" and not e.broche and livre:
			_estrela(a + Vector2(8, -137), 11.0 + 5.0 * sin(t * 3.7), PALHA)
		if saida:
			_estrela(a + Vector2(41, -45), 14.0 + 4.0 * sin(t * 3.3), MENTA)
	if livre and foco != e.ladra and foco in opcoes:
		var ocupado: bool = foco == e.policial or foco in feixe
		_nome_destino(foco, p[foco], CORAL if ocupado else MENTA)
	if livre and e.abrindo != "":
		var fim: Vector2 = p[e.abrindo]
		draw_arc(fim, 35.0, 0.0, TAU, 48, PALHA, 2.0, true)


func _acao(k: String, bot: String, txt: String, direita: float, habil: bool) -> float:
	var largura := 37.0 + fonte.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	var x := direita - largura
	var hover: bool = jogo.sobre == k and habil
	var c := MENTA if hover else MARFIM
	if not habil:
		c = Color("7b8580")
	else:
		areas[k] = Rect2(x - 20, 820, largura + 68, 68)
	var y := 854.0
	var icon := MENTA if hover else (PALHA if habil else c)
	var p := Vector2(x + 12, y)
	match k:
		"esperar":
			draw_arc(p, 11, 0, TAU, 36, icon, 1.94, true)
			draw_polyline(PackedVector2Array([p + Vector2(0, -6.5), p, p + Vector2(5.0, 3.0)]), icon, 1.85, true)
		"voltar":
			p.x -= 2.0
			draw_arc(p, 10.0, -PI * 0.73, PI * 0.73, 32, icon, 2.0, true)
			draw_polyline(
				PackedVector2Array([p + Vector2(-4, -14), p + Vector2(-8, -6), p + Vector2(0.0, -4.0)]),
				icon,
				2.0,
				true
			)
		"grafo":
			p.x += 2.0
			var pts := PackedVector2Array([p + Vector2(-10, 7), p + Vector2(0, -9), p + Vector2(10, 7)])
			draw_polyline(pts, icon, 1.9, true)
			for pt in pts:
				draw_circle(pt, 3.6, icon, true, -1, true)
	_texto(txt, x + 37, y + 7, 21, c, false)
	if jogo.teclado:
		_tecla(bot, direita + 46, y, icon)
	return x - 78.0


func _turno(e: Dictionary) -> String:
	if jogo.pode_escolher():
		return "Esperar um turno" if jogo.intencao == e.ladra else "Sua vez"
	if jogo.acao.rebobinando:
		return "Rebobinando"
	return "Esperando a ronda" if jogo.acao.espera else "Em movimento"


func _andamento(livre: bool) -> void:
	var centro := Vector2(57, 854)
	if livre:
		_los(centro, 7.0, MENTA, false, 1.8)
		return
	_los(centro, 9.0, Color(MENTA, 0.24))
	var curso: float = 4.0 * jogo.acao.tempo / jogo.acao.escolha_em
	for i in 4:
		if curso <= i:
			break
		var lado := Vector2.UP.rotated(i * PI / 2.0) * 9.0
		var ponta := lado.lerp(lado.rotated(PI / 2.0), minf(1.0, curso - i))
		draw_line(centro + lado, centro + ponta, MENTA, 2.0, true)


func _objetivo(e: Dictionary) -> void:
	_degrade(Rect2(0, 0, 1600, 172), 0, Color("021215ed"))
	_degrade(Rect2(0, 0, 1600, 99), 0, Color("021214f2"))
	_lua(Vector2(61, 47), 20, PALHA if not e.broche else MENTA)
	_texto(
		"Pegue o broche lunar" if not e.broche else "Fuja com o broche",
		98,
		57,
		28,
		MARFIM if not e.broche else MENTA,
		false,
		false,
		true
	)
	_maiusculas("TURNO  %02d" % e.turno, 1400, 55, 19, MARFIM, 2.7)
	areas.pausa = Rect2(1504, 8, 76, 78)
	var cpausa := MENTA if jogo.sobre == "pausa" else PALHA
	draw_arc(Vector2(1541, 47), 21.0, 0, TAU, 46, Color(cpausa, 0.64), 1.45, true)
	for k in [-1, 1]:
		var x: int = 1541 + 4 * k
		_linha(x, 40, x, 54, cpausa, 3.0)


func _comandos(e: Dictionary) -> void:
	_degrade(Rect2(0, 742, 1600, 158), 1, Color("011114c6"))
	_degrade(Rect2(0, 762, 1600, 138), 1, Color("011114d3"))
	draw_rect(Rect2(0, 809, 1600, 91), Color("05181af8"))
	_linha(42, 809, 1558, 809, Color("b2915287"), 1.0)
	_los(Vector2(42, 809), 3.2, BRONZE, true)
	_los(Vector2(1558, 809), 3.2, BRONZE, true)
	var livre: bool = jogo.acao == null
	var escolha: bool = jogo.pode_escolher()
	var volta: bool = not livre and jogo.acao.rebobinando
	if volta:
		var u: float = jogo.acao.retorno
		var p := Vector2(57, 854)
		var a := -PI * 0.5 - TAU * u
		draw_arc(p, 14, a, a + TAU * u, 52, MENTA, 1.7, true)
		for i in 12:
			var v := Vector2.from_angle(i * TAU / 12)
			draw_line(p + 11 * v, p + 13 * v, PALHA, 1.2, true)
		draw_line(p, p + Vector2.from_angle(a) * 10, MENTA, 2.0, true)
		draw_circle(p, 2.3, MENTA, true, -1.0, true)
	else:
		_andamento(escolha)
	_texto(_turno(e), 86, 861, 22, MENTA if volta else (MARFIM if escolha else NEVOA), false)
	var direita := _acao("grafo", "G", "Grafos", 1510, livre)
	direita = _acao("voltar", "Z", "Desfazer", direita, jogo.partida.estado.turno > 0 and not volta)
	_acao("esperar", "E", "Esperar", direita, escolha)


func _jogo() -> void:
	var estado: Dictionary = jogo.estado_visivel()
	_poeira(false)
	_marcas(estado)
	if jogo.acao != null and jogo.acao.rebobinando:
		_relogio(jogo.acao.retorno)
	_objetivo(estado)
	_comandos(estado)
	if jogo.aviso > 0.0:
		var tam := fonte.get_string_size(jogo.mensagem, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x + 67.0
		var y := 760.0 + 15.0 * (1.0 - smoothstep(0.0, 0.22, jogo.aviso))
		draw_rect(Rect2(800 - tam * 0.5, y - 25, tam, 50), Color("031a1eec"))
		_texto(jogo.mensagem, 800, y + 8, 23, PALHA)
	if jogo.brilho > 0.0:
		var a: Vector2 = jogo.camera.unproject_position(jogo.sala.vitrine.joia.global_position)
		var luz: float = jogo.brilho
		var abertura := 1.0 - luz * luz
		_brilho(a, 118.0 - 45.0 * luz, Color(PALHA, 0.27 * luz))
		_estrela(a, 11.0 * luz * luz, Color(MARFIM, 0.86 * luz))
		for i in 11:
			var z := a + Vector2.from_angle(i * 2.4) * (7.0 + abertura * (65.0 + 21.0 * sin(i)))
			_estrela(z, (4.5 + 1.7 * cos(i)) * luz, Color(PALHA, luz))
	if t < 0.33:
		if jogo.acao != null and jogo.acao.rebobinando:
			if jogo.acao.depois.fim == "captura":
				_cinemascope(1.0 - smoothstep(0.0, 0.23, t))
				draw_rect(TELA, Color(PETROLEO, 0.74 * (1.0 - smoothstep(0.0, 0.17, t))))
		else:
			draw_rect(TELA, Color(PETROLEO, 0.31 * (1.0 - smoothstep(0.0, 0.33, t))))


func _relogio(u: float) -> void:
	var abrir := smoothstep(0.0, 0.193, u)
	var fechar := smoothstep(0.794, 1.0, u)
	var luz := smoothstep(0.0, 0.126, u) * (1.0 - smoothstep(0.83, 1.0, u))
	if luz < 0.02:
		return
	var centro := Vector2(800, 455)
	var raio := 335.0 - 23.0 * abrir - 32.0 * u - 45.0 * fechar
	var giro := -TAU * u + 0.342 * sin(TAU * u)
	var faixa := abrir * (1.0 - fechar)
	var largura := 31.0 * faixa
	var ouro := Color(PALHA, luz * 0.94)
	var fundo := Color(PETROLEO, luz * 0.77)
	draw_arc(centro, raio - largura * 0.5, 0, TAU, 180, fundo, largura + 3.0, true)
	draw_arc(centro, raio + 1, 0, TAU, 180, ouro, 2.42, true)
	draw_arc(centro, raio + 6 * faixa, 0, TAU, 180, Color(PALHA, luz * 0.68), 1.21, true)
	draw_arc(centro, raio - largura, 0, TAU, 180, ouro, 1.74, true)
	for i in 60:
		var angulo := i * TAU / 60.0 + giro * 0.25
		var rumo := Vector2.from_angle(angulo)
		var p := centro + rumo * (raio - largura * 0.5)
		if i % 5 == 0:
			draw_set_transform(p, angulo, Vector2(1.859, 1.1) * faixa)
			_los(Vector2.ZERO, 6.35, ouro, true)
			_los(Vector2.ZERO, 3.25, fundo, true)
			draw_set_transform(Vector2.ZERO)
		else:
			draw_line(p + rumo * 9.4 * faixa, p - rumo * 2.4 * faixa, Color(PALHA, 0.81 * luz), 2.33, true)
	for i in 4:
		var p := centro + Vector2.from_angle(i * PI * 0.5) * (raio + 3)
		if i == 3:
			draw_circle(p, 22.0 * faixa, Color(PETROLEO, luz), true, -1.0, true)
			draw_circle(p, 22.0 * faixa, ouro, false, 2.0, true)
			_lua(p, 13.8 * faixa, ouro)
		else:
			_los(p, 12.0 * faixa, ouro, true)
			_los(p, 8.15 * faixa, Color(PETROLEO, luz), true)
			_los(p, 4.0 * faixa, Color(MENTA, luz), true)
	var arco := PackedVector2Array()
	var cores := PackedColorArray()
	for j in 36:
		var d := j / 35.0
		arco.append(Vector2.from_angle(d * (0.63 + 0.91 * faixa)) * (raio - largura))
		cores.append(Color(MENTA, luz * (1.0 - d * d)))
	for i in 2:
		var angulo := giro + PI * (i - 0.5)
		draw_set_transform(centro, angulo)
		draw_polyline_colors(arco, cores, 5.0, true)
		draw_set_transform(Vector2.ZERO)
		var ponta := centro + Vector2.from_angle(angulo) * (raio - largura)
		_brilho(ponta, 123.0, Color(MENTA, 0.45 * luz))
		_brilho(ponta, 47.0, Color(MENTA, 0.87 * luz))
		_estrela(ponta, 17.0 + 9.0 * faixa, Color(MARFIM, luz))


func _fundo(r: Rect2, nome: String, subtitulo: String):
	draw_rect(TELA, Color("020c10c6"))
	draw_rect(r.grow(9), Color("021013ef"))
	draw_rect(r, Color("06191d"))
	_degrade(r, 0, Color("16423fc2"))
	_moldura(r, BRONZE)
	draw_rect(r.grow(-6.0), Color(BRONZE, 0.28), false, 1.0)
	var centro := Vector2(800, r.position.y + 77)
	_brilho(centro, 81, Color(OURO, 0.095))
	_joia(centro, 21)
	_brasa(centro + Vector2(9.7, 0), 8.0, 0.4 + 0.24 * sin(t * 2.2))
	var largura := minf(176.0, r.size.x * 0.5 - 144.0)
	for lado in [-1.0, 1.0]:
		var canto := Vector2(800 + lado * (r.size.x * 0.5 - 6), r.position.y + 6)
		var inicio := PI * 0.5 if lado > 0 else 0.0
		for raio in [95.0, 101.0, 147.0]:
			draw_arc(canto, raio, inicio, inicio + PI * 0.5, 32, Color(BRONZE, 0.18), 1.0, true)
		for i in range(1, 12):
			var raio := Vector2.from_angle(inicio + i * PI / 24)
			draw_line(
				canto + raio * 32, canto + raio * (147 if i % 2 == 0 else 101), Color(BRONZE, 0.14), 1.0, true
			)
		var y := centro.y - 1.0
		_linha(800 + lado * 59, y, 800 + lado * largura, y, Color(BRONZE, 0.78), 1.0)
		_linha(800 + lado * 68, y + 5, 800 + lado * (largura - 28), y + 5, Color(BRONZE, 0.45), 1.0)
		_estrela(Vector2(800 + lado * 53, y), 6, PALHA)
	_texto(nome, 800, centro.y + 90, 58, MARFIM, true, true)
	_texto(subtitulo, 800, centro.y + 135, 23, PALHA)


func _ajustes(y: float) -> void:
	var som := MENTA if jogo.sobre == "som" else PALHA
	var tela := MENTA if jogo.sobre == "tela" else PALHA
	var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	_som(596, y)
	areas.som = Rect2(561, y - 29, 216, 58)
	_texto("Ativar som" if jogo.mudo else "Silenciar", 673, y + 7, 20, som)
	_tecla("M", 767, y, som)
	_linha(800, y - 17, 800, y + 17, Color(BRONZE, 0.6), 1.0)
	areas.tela = Rect2(823, y - 29, 216, 58)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			var canto := Vector2(846, y) + Vector2(sx * 12, sy * 10)
			var dx := Vector2(sx * 7, 0)
			var dy := Vector2(0, sy * 7)
			var junta := canto - dx - dy if cheia else canto
			draw_polyline(PackedVector2Array([canto - dx, junta, canto - dy]), tela, 2.0, true)
	_texto("Em janela" if cheia else "Tela cheia", 918, y + 7, 20, tela)
	_tecla("F11", 1020, y, tela)


func _pausa():
	var nome: String = Mapa.RONDAS[jogo.nivel].nome
	_fundo(Rect2(536, 103, 528, 694), "Pausa", nome + "   ·   Turno %02d" % jogo.partida.estado.turno)
	_botao("retomar", "Continuar", 800, 395, 364, 1, 63)
	_botao("repetir", "Reiniciar ronda", 800, 488, 364, 2, 60)
	_botao("ajuda_pausa", "Como jogar", 800, 552, 364, 2, 60)
	_botao("menu", "Menu principal", 800, 616, 364, 2, 60)
	_cenefa(800, 673, 214)
	_ajustes(731)


func _resultado():
	var final = jogo.desfecho
	var fuga: bool = final.ganhou
	var fim: float = final.duracao
	var aparece := smoothstep(fim - 0.559, fim + 0.467, t)
	var quadro := 1.0 - aparece
	_cinemascope(quadro)
	if t < fim:
		if t > 0.076:
			_pular(t)
		if final.epilogo:
			var a := smoothstep(22.7, 23.27, t) * (1.0 - smoothstep(25.91, 26.52, t))
			_texto("Eu te prometi que traria a Lua de volta, mãe.", 800, 853, 32, Color(MARFIM, a))
		elif fuga and t > 3.79 and t < 5.665:
			var a := smoothstep(3.79, 4.235, t) * (1.0 - smoothstep(5.238, 5.665, t))
			_texto("Consegui, mãe.", 800, 853, 32, Color(MARFIM, a))
		elif not fuga and t > 0.727 and t < 2.45:
			var a := smoothstep(0.727, 0.958, t) * (1.0 - smoothstep(2.18, 2.45, t))
			_texto("Mãos ao alto!", 800, 853, 32, Color(MARFIM, a))
	if aparece > 0.0:
		var fundo := Color(Color("021316"), aparece * 0.957)
		draw_rect(Rect2(0, 0, 391, 900), fundo)
		_degrade(Rect2(391, 0, 644, 900), 2, fundo)
		_degrade(Rect2(0, 0, 1100, 900), 2, Color(Color("051a1b"), aparece * 0.475))
	if t < fim:
		return
	var e: Dictionary = jogo.partida.estado
	var x := 365.0 - 24.0 * (1.0 - aparece)
	var cor := PALHA if fuga else CORAL
	var frase := "Ainda te devo a Lua, mãe."
	var tem_proxima: bool = Mapa.seguinte(jogo.nivel) >= 0
	if fuga:
		_joia(Vector2(x, 147), 24.0)
		for s in [-1.0, 1.0]:
			_linha(x + s * 56.0, 147, x + s * 149.0, 147, BRONZE, 1.15)
			_los(Vector2(x + s * 154.0, 147), 3.2, BRONZE, true)
		frase = "Desta vez, levo o nome dela comigo." if tem_proxima else "Amanhã, todos conhecerão a ourives."
		if final.epilogo:
			frase = "Para Helena Duarte."
	else:
		_cenefa(x, 143.0, 142.0)
	_maiusculas(
		Mapa.RONDAS[jogo.nivel].nome.to_upper() + "   ·   %d TURNOS" % e.turno, x, 219, 18, Color("e3ca9d"), 3.5
	)
	_texto("A Lua voltou" if fuga else "Em flagrante", x, 302, 64, cor, true, true)
	_texto(frase, x, 355, 27, MARFIM)
	if fuga:
		for i in 3:
			var ok: bool = [not jogo.partida.desfez, not e.visto, e.turno <= Mapa.RONDAS[jogo.nivel].meta][i]
			var tom := PALHA if ok else Color("a6b1a5")
			var cx := x + 185 * (i - 1)
			var p := Vector2(cx, 439)
			_los(p, 14.0, tom)
			if ok:
				_los(p, 8.0, tom, true)
				_brasa(p, 24.0, 0.81 * exp(-pow((t - fim - 0.372 - 0.154 * i) / 0.139, 2.0)))
			_texto(
				["Sem desfazer", "Sem ser vista", "Até %d turnos" % Mapa.RONDAS[jogo.nivel].meta][i],
				cx,
				492,
				21,
				tom
			)
		_botao(
			"proxima" if tem_proxima else "menu",
			"Próxima ronda" if tem_proxima else "Menu principal",
			x,
			585,
			365,
			1,
			63
		)
		_botao("repetir", "Jogar de novo", x, 668, 365)
		if tem_proxima:
			_botao("menu", "Menu principal", x, 738, 253, 2)
	else:
		for i in [-1.0, 1.0]:
			_linha(x + 97.0 * i, 454, x + 166.0 * i, 454, BRONZE)
		_lua(Vector2(x - 68.0, 453), 14.0, PALHA if e.broche else NEVOA)
		_texto("Com o broche" if e.broche else "Sem o broche", x + 21, 460, 21, PALHA if e.broche else NEVOA)
		_botao("voltar", "Desfazer a jogada", x, 574, 365, 1, 63)
		_botao("repetir", "Reiniciar ronda", x, 656, 365)
		_botao("menu", "Menu principal", x, 726, 253, 2)


func _manual():
	_fundo(Rect2(215, 66, 1170, 768), "Como jogar", "Pegue o broche na vitrine e fuja pela porta à direita.")
	_linha(287, 318, 1313, 318, Color(BRONZE, 0.68), 1.0)
	_linha(844, 355, 844, 685, Color(BRONZE, 0.48), 1.0)
	var regras := [
		["Sua vez", "Clique em um destino para avançar.", "Vieira reage a cada jogada.", MENTA],
		[
			"Ponto vigiado",
			"A inspetora ocupa ou ilumina esse ponto.",
			"Se ela alcançar você, a ronda termina.",
			CORAL
		],
		["Alarme", "Se você entrar na luz ou pegar o broche,", "começa a perseguição.", PALHA]
	]
	for i in regras.size():
		var y := 378 + 122 * i
		var centro := Vector2(316, y + 21)
		var cor: Color = regras[i][3]
		_brilho(centro, 48, Color(cor, 0.18))
		if i < 2:
			_los(centro, 23, cor, false, 2.4)
			if i == 0:
				_estrela(centro, 9, cor)
			else:
				_texto("!", centro.x, centro.y + 8, 24, cor)
		else:
			_lua(centro, 20, cor)
		_texto(regras[i][0], 374, y, 25, cor, false)
		_texto(regras[i][1], 374, y + 35, 21, MARFIM, false)
		_texto(regras[i][2], 374, y + 63, 21, MARFIM, false)
	var teclas := [
		["Escolher e confirmar", "Enter", "›", "Tab"],
		["Esperar um turno", "Espaço", "ou", "E"],
		["Desfazer a jogada", "Botão direito", "ou", "Z"],
		["Ver os grafos", "G"],
		["Reiniciar a ronda", "R"],
		["Pausar", "Esc"]
	]
	for i in teclas.size():
		var y := 370 + 60 * i
		_texto(teclas[i][0], 908, y + 7, 22, MARFIM, false)
		var x := _tecla(teclas[i][1], 1313, y, PALHA)
		if teclas[i].size() > 2:
			_texto(teclas[i][2], x - 21, y + 6, 25 if i == 0 else 17, NEVOA)
			_tecla(teclas[i][3], x - 42, y, PALHA)
	_linha(287, 722, 1313, 722, Color(BRONZE, 0.68), 1.0)
	_voltar(800, 775)


func _voltar(x: float, y: float) -> void:
	_tecla("Esc", x - 80, y, PALHA)
	_texto("ou clique para voltar", x - 62, y + 7, 21, NEVOA, false)
