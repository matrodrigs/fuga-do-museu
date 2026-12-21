extends Control

const Partida = preload("res://logica/partida.gd")
const Mapa = preload("res://logica/mapa.gd")
const TITULO = preload("res://fontes/cinzel.res")
const CORPO = preload("res://fontes/jost.res")

const FUNDO := Color("#061b20")
const MARFIM := Color("#f8ecd1")
const OURO := Color("#cc9958")
const PALHA := Color("#eac58d")
const MENTA := Color("#8de9c4")
const AMBAR := Color("#ffbd6e")
const NEVOA := Color("#b6cbc5")
const TRACO := Color("#52716f")
const BASE := Color("#0a252a")
const POS := {
	"E": Vector2(96, 430),
	"A": Vector2(220, 430),
	"B": Vector2(220, 302),
	"D": Vector2(220, 558),
	"V": Vector2(400, 302),
	"R": Vector2(400, 430),
	"F": Vector2(400, 558),
	"Q": Vector2(580, 302),
	"P": Vector2(580, 430),
	"C": Vector2(580, 558),
	"S": Vector2(704, 494)
}
const ROTULOS := {
	"A": Vector2(50, -40), "E": Vector2(0, 53), "R": Vector2(-57, -40), "P": Vector2(64, -40), "S": Vector2(0, -53)
}

var _mapa: Mapa
var _dados: Dictionary = {}
var _grafos: Array[Dictionary] = []
var _caminhos: Array[Array] = []
var _luzes: Array = []
var _rotulo := FontVariation.new()
var _destaque := FontVariation.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rotulo.base_font = CORPO
	_rotulo.spacing_glyph = 3
	_rotulo.variation_embolden = 0.24
	_destaque.base_font = CORPO
	_destaque.variation_embolden = 0.55


func mostrar(partida: Partida) -> void:
	_mapa = partida.mapa
	_dados = partida.estado.duplicate()
	_grafos = [partida.grafo_ladra, partida.grafo_policial]
	var rota := partida.perseguicao()
	if rota.back() != partida.alvo_da_perseguicao():
		rota.clear()
	_caminhos = [partida.caminho_ate_objetivo(), rota]
	_luzes = [] if partida.estado.alerta else partida.feixe()
	queue_redraw()


func _draw() -> void:
	if _dados.is_empty():
		return
	draw_rect(Rect2(0, 0, 1600, 900), FUNDO)
	_moldura()
	_cabecalho()
	for lado in 2:
		draw_set_transform(Vector2(800 * lado, 0))
		_painel(lado)
	draw_set_transform(Vector2.ZERO)
	_legenda()


func _texto(
	fonte: Font,
	frase: String,
	x: float,
	y: float,
	tamanho: int,
	tinta: Color,
	alinhamento: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER
) -> void:
	var largura := fonte.get_string_size(frase, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	if alinhamento == HORIZONTAL_ALIGNMENT_CENTER:
		x -= largura * 0.5
	elif alinhamento == HORIZONTAL_ALIGNMENT_RIGHT:
		x -= largura
	var base := (fonte.get_ascent(tamanho) - fonte.get_descent(tamanho)) * 0.5
	draw_string(fonte, Vector2(x, y + base).round(), frase, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, tinta)


func _estrela(centro: Vector2, raio: float, tinta: Color) -> void:
	var pontos := PackedVector2Array()
	for i in 8:
		var fator := 1.0 if i % 2 == 0 else 0.27
		pontos.append(centro + Vector2.from_angle(i * TAU / 8.0) * raio * fator)
	draw_colored_polygon(pontos, tinta)


func _anel(centro: Vector2, raio: float, tinta: Color, espessura: float = 1.0) -> void:
	draw_arc(centro, raio, 0, TAU, 72, tinta, espessura, true)


func _filete(x1: float, x2: float, y: float, tinta: Color, largura: float = 1.0) -> void:
	draw_line(Vector2(x1, y), Vector2(x2, y), tinta, largura, true)


func _moldura() -> void:
	draw_rect(Rect2(24, 24, 1552, 852), Color(OURO, 0.66), false, 1)
	draw_rect(Rect2(30, 30, 1540, 840), Color(OURO, 0.24), false, 1)
	for sx: int in [1, -1]:
		for sy: int in [1, -1]:
			var origem := Vector2(0 if sx > 0 else 1600, 0 if sy > 0 else 900)
			draw_set_transform(origem, 0, Vector2(sx, sy))
			var friso := PackedVector2Array(
				[
					Vector2(114, 30),
					Vector2(67, 30),
					Vector2(67, 41),
					Vector2(53, 41),
					Vector2(53, 53),
					Vector2(41, 53),
					Vector2(41, 67),
					Vector2(30, 67),
					Vector2(30, 114)
				]
			)
			draw_polyline(friso, OURO, 1.5, true)
			_estrela(Vector2(39, 39), 8, PALHA)
	draw_set_transform(Vector2.ZERO)
	for y: float in [124.0, 730.0]:
		_filete(62, 788, y, Color(OURO, 0.65))
		_filete(812, 1538, y, Color(OURO, 0.65))
		_estrela(Vector2(800, y), 10, PALHA)
	draw_line(Vector2(800, 141), Vector2(800, 713), Color(OURO, 0.38))
	for y: float in [212.0, 628.0]:
		_estrela(Vector2(800, y), 5, OURO)


func _cabecalho() -> void:
	var lua := Vector2(99, 80)
	draw_circle(lua, 23, PALHA, true, -1, true)
	draw_circle(lua + Vector2(8, -4), 21, FUNDO, true, -1, true)
	for i in 5:
		draw_circle(lua + Vector2.from_angle(PI - 0.94 + i * 0.47) * 18.0, 1.9, FUNDO, true, -1, true)
	_estrela(lua + Vector2(9, -2), 10, MENTA)
	_texto(_rotulo, Mapa.RONDAS[_mapa.nivel].sala.to_upper(), 141, 80, 17, PALHA, HORIZONTAL_ALIGNMENT_LEFT)
	_texto(TITULO, "Modo de grafos", 800, 78, 43, MARFIM)
	for sinal: int in [-1, 1]:
		var x := 800 + sinal * 223
		_filete(x, x + sinal * 93, 80, Color(OURO, 0.6))
		_estrela(Vector2(x + sinal * 98, 80), 5, OURO)
	_texto(_rotulo, "TURNO %02d" % _dados.turno, 1536, 80, 17, PALHA, HORIZONTAL_ALIGNMENT_RIGHT)


func _painel(lado: int) -> void:
	var policial := lado == 1
	var tinta := AMBAR if policial else MENTA
	var margem := 47 if policial else 65
	var direita := 736 if policial else 753
	var nome := "Inspetora" if policial else "Ladra"
	var metodo := "CUSTO MÍNIMO   /   DIJKSTRA" if policial else "BUSCA EM LARGURA   /   BFS"
	_texto(TITULO, nome, margem, 165, 31, MARFIM, HORIZONTAL_ALIGNMENT_LEFT)
	_texto(_rotulo, metodo, direita, 166, 16, tinta, HORIZONTAL_ALIGNMENT_RIGHT)
	var objetivo := "a saída" if _dados.broche else "a vitrine"
	var descricao := "Menos passos até %s, sem prever as ações da inspetora." % objetivo
	if policial:
		descricao = "Menor tempo até a ladra. A ronda continua até o alarme."
		if _dados.alerta:
			descricao = "Em alerta, a inspetora busca o caminho de menor tempo."
			if _dados.corte != "":
				descricao = "Vieira tenta bloquear a passagem pelo ponto %s." % _dados.corte
				if _dados.corte == _dados.policial:
					descricao = "Vieira mantém a posição para interceptar Duarte."
			if _dados.pista != "":
				descricao = "Vieira investiga o último ponto onde viu Duarte."
				if _dados.pista == _dados.policial:
					descricao = "Vieira examina o local onde perdeu Duarte de vista."
		if _dados.eco > 0:
			descricao = (
				"Vieira segue o som por mais %d %s." % [_dados.eco, "turno" if _dados.eco == 1 else "turnos"]
			)
		if _dados.abrindo != "":
			descricao = "Porta já aberta. Falta um turno para completar a travessia."
	_texto(CORPO, descricao, margem, 199, 20, NEVOA, HORIZONTAL_ALIGNMENT_LEFT)
	_planta(tinta)
	var grafo: Dictionary = _grafos[lado]
	var rota: Array = _caminhos[lado]
	var custo := 0
	for trecho: String in _mapa.rotas:
		var a := trecho[0]
		var b := trecho[1]
		if not grafo[a].has(b):
			continue
		var peso: int = grafo[a][b]
		var origem := rota.find(a)
		var destino := rota.find(b)
		var ativo := origem >= 0 and destino >= 0 and absi(origem - destino) == 1
		if ativo:
			custo += peso
		_aresta(trecho, peso, policial, ativo, destino < origem, tinta)
	for ponto: String in _mapa.locais:
		_vertice(ponto, ponto in rota, policial, tinta)
	if policial and _dados.abrindo != "":
		custo -= 1
	_resumo(rota, custo, policial, tinta, margem, direita)


func _planta(tinta: Color) -> void:
	var centro := Vector2(400, 430)
	for i in 48:
		var eixo := Vector2.from_angle(i * TAU / 48)
		draw_colored_polygon(
			PackedVector2Array([centro, centro + eixo * 185, centro + eixo.rotated(0.061) * 185]),
			Color(tinta, 0.021)
		)
	for raio: int in [77, 83, 157, 176, 182]:
		_anel(centro, raio, Color(tinta, 0.073))
	for x in range(80, 741, 40):
		for y in range(230, 621, 40):
			draw_circle(Vector2(x, y), 1, Color(tinta, 0.13))


func _posicao(ponto: String) -> Vector2:
	return Vector2(290, 430) if ponto == "A" and _mapa.nivel == Mapa.VIGILIA else POS[ponto]


func _aresta(trecho: String, peso: int, policial: bool, ativo: bool, inverter: bool, tinta: Color) -> void:
	var a := _posicao(trecho[0])
	var b := _posicao(trecho[1])
	var meio := (a + b) / 2
	var especial := trecho in [Mapa.DUTO, Mapa.SERVICO, _mapa.porta]
	var base := Color(PALHA, 0.73) if especial else TRACO
	var normal := (b - a).normalized().orthogonal()
	if especial:
		for i: int in [-1, 1]:
			var desvio := normal * 4.0 * i
			draw_line(a + desvio, b + desvio, base, 1, true)
	else:
		draw_line(a, b, base, 2, true)
	if ativo:
		draw_line(a, b, Color(tinta, 0.095), 12, true)
		if policial:
			draw_dashed_line(a, b, tinta, 4, 8, true, true)
		else:
			draw_line(a, b, tinta, 4, true)
		var dir := (a - b).normalized() if inverter else (b - a).normalized()
		var ponta := meio + dir * minf(31.0, meio.distance_to(a) - 39.0)
		draw_colored_polygon(
			PackedVector2Array([ponta + dir * 6, ponta - dir * 6 + normal * 7, ponta - dir * 6 - normal * 7]),
			tinta
		)
	_peso(meio, peso, tinta if ativo else PALHA if especial else NEVOA, ativo or peso > 1)
	if trecho == _mapa.porta:
		_texto(CORPO, "Porta", 449, 364, 17, PALHA)
	elif trecho == Mapa.DUTO:
		_texto(CORPO, "Duto", 169 if _mapa.nivel == Mapa.VIGILIA else 266, 430, 17, PALHA)
	elif trecho == Mapa.SERVICO:
		_texto(CORPO, "Serviço", 307, 447, 17, PALHA)


func _peso(centro: Vector2, peso: int, tinta: Color, destacar: bool) -> void:
	draw_circle(centro, 12, FUNDO, true, -1, true)
	if destacar:
		_anel(centro, 12, Color(tinta, 0.72))
	_texto(_destaque, str(peso), centro.x, centro.y, 16, tinta)


func _vertice(ponto: String, ativo: bool, policial: bool, tinta: Color) -> void:
	var centro := _posicao(ponto)
	var aqui_ladra: bool = _dados.ladra == ponto
	var aqui_policial: bool = _dados.policial == ponto
	var ocupado := aqui_ladra or aqui_policial
	var destaque := tinta if ativo else TRACO
	if ocupado:
		destaque = MENTA if aqui_ladra else AMBAR
		draw_circle(centro, 33, Color(destaque, 0.09), true, -1, true)
		_anel(centro, 29, Color(destaque, 0.52))
	if ponto in _luzes and not _dados.alerta:
		_raios(centro, policial and ativo)
	var preenchimento := destaque if ocupado else BASE
	if aqui_policial or (policial and ativo and not aqui_ladra):
		var ret := Rect2(centro - Vector2(17, 17), Vector2(34, 34))
		draw_rect(ret, preenchimento)
		draw_rect(ret, destaque, false, 2)
	else:
		draw_circle(centro, 19, preenchimento, true, -1, true)
		_anel(centro, 19, destaque, 2)
	_texto(_destaque, ponto, centro.x, centro.y - 1, 20, FUNDO if ocupado else MARFIM)
	var desvio: Vector2 = ROTULOS.get(ponto, Vector2(0, -49 if centro.y < 430 else 49))
	if _mapa.nivel == Mapa.VIGILIA and ponto in "AR":
		desvio = Vector2(0, -48) if ponto == "A" else Vector2(52, -40)
	var pos := centro + desvio
	_texto(CORPO, _mapa.locais[ponto], pos.x, pos.y, 19, destaque if ocupado else MARFIM)


func _raios(centro: Vector2, quadrado: bool = false) -> void:
	for i in 16:
		var dir := Vector2.from_angle(i * TAU / 16)
		var raio := 27 if quadrado else 24
		draw_line(centro + dir * raio, centro + dir * (raio + 6), AMBAR, 1.5, true)


func _resumo(rota: Array, custo: int, policial: bool, tinta: Color, margem: int, direita: int) -> void:
	_filete(margem, direita, 635, Color(OURO, 0.27))
	var x := margem + 8
	for i in rota.size():
		_texto(_destaque, rota[i], x, 662, 22, tinta)
		if i + 1 < rota.size():
			draw_polyline(
				PackedVector2Array([Vector2(x + 22, 657), Vector2(x + 28, 662), Vector2(x + 22, 667)]),
				Color(tinta, 0.8),
				1.8,
				true
			)
		x += 50
	var unidade := "turno" if policial else "passo"
	var total := "%d %s%s" % [custo, unidade, "" if custo == 1 else "s"]
	if rota.is_empty():
		total = "Sem passagem"
	_texto(_destaque, total, direita, 662, 23, tinta, HORIZONTAL_ALIGNMENT_RIGHT)
	var detalhe := "O duto B–D é exclusivo da ladra. Cada trecho custa um turno."
	if policial:
		detalhe = "A inspetora tem a chave de D–R. A porta R–V custa dois turnos."
		if _dados.abrindo != "":
			detalhe = "A abertura da porta R–V já consumiu o primeiro dos dois turnos."
	if Mapa.SERVICO not in _mapa.rotas:
		detalhe = "O cálculo considera as passagens deste turno."
		if _mapa.nivel == Mapa.VIGILIA:
			detalhe = "O duto B–D é exclusivo da ladra. A ponte gira a cada turno."
		if policial and not _mapa.porta.is_empty():
			detalhe = "Para a inspetora, a porta R–V custa dois turnos."
		if rota.is_empty():
			detalhe = "O objetivo está isolado na configuração atual."
	_texto(CORPO, detalhe, margem, 698, 19, NEVOA, HORIZONTAL_ALIGNMENT_LEFT)


func _legenda() -> void:
	const ICONES := [20, 18, 24, 44, 44, 28]
	const ESPACO := 84
	var itens := [
		"Ladra", "Inspetora", "Custo do trecho", "Rota da ladra", "Som" if _dados.eco > 0 else "Rota da inspetora"
	]
	if not _dados.alerta:
		itens.append("Vigiado")
	var y := 774
	var largura := float(ESPACO * (itens.size() - 1))
	var larguras: Array[float] = []
	for i in itens.size():
		var texto := CORPO.get_string_size(itens[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		larguras.append(ICONES[i] + 14 + texto)
		largura += larguras[i]
	var x := 800.0 - largura * 0.5
	for i in itens.size():
		var centro := Vector2(x + ICONES[i] * 0.5, y)
		match i:
			0:
				draw_circle(centro, 10, MENTA, true, -1, true)
			1:
				draw_rect(Rect2(x, y - 9, 18, 18), AMBAR)
			2:
				_peso(centro, 1, NEVOA, true)
			3:
				_filete(x, x + ICONES[i], y, MENTA, 4)
			4:
				draw_dashed_line(Vector2(x, y), Vector2(x + ICONES[i], y), AMBAR, 4, 7)
			5:
				draw_set_transform(centro, 0, Vector2(0.46, 0.46))
				_raios(Vector2.ZERO)
				draw_set_transform(Vector2.ZERO)
		_texto(CORPO, itens[i], x + ICONES[i] + 14, y, 19, MARFIM, HORIZONTAL_ALIGNMENT_LEFT)
		x += larguras[i] + ESPACO
	_retorno()


func _retorno() -> void:
	var frase := "ou clique para voltar ao jogo"
	var largura := CORPO.get_string_size(frase, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	var metade := (48 + 20 + largura) * 0.5
	draw_rect(Rect2(800 - metade, 814, 48, 32), Color(OURO, 0.65), false, 1)
	_texto(_destaque, "Esc", 824 - metade, 830, 17, PALHA)
	_texto(CORPO, frase, 868 - metade, 830, 21, MARFIM, HORIZONTAL_ALIGNMENT_LEFT)
	for sinal in [-1, 1]:
		_filete(800 + sinal * (metade + 25), 800 + sinal * (metade + 154), 830, Color(OURO, 0.5))
