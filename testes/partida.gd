extends SceneTree

const Mapa = preload("res://logica/mapa.gd")
const Partida = preload("res://logica/partida.gd")
const VITORIAS := {"P": "BVQPS", "C": "BVRFCS", "F": "DARVQVBEDBVRPCS"}
const ARMADILHAS := {"P": "BVR", "C": "BVQ", "F": "DARVQP"}
const FUGAS_ATE_SETE := {"P": {5: 1, 6: 1, 7: 4}, "C": {6: 1, 7: 8}, "F": {}}

var verificacoes := 0
var falhas := 0


func _initialize() -> void:
	_grafos()
	_previa_e_porta()
	_espera_ou_duto()
	_alerta()
	_despiste()
	_interceptacao()
	_sem_caminho()
	_salas()
	_campanha()
	for inicio: String in VITORIAS:
		_desafio(inicio)
	print("Partida · %d verificações · %d falhas" % [verificacoes, falhas])
	quit(1 if falhas else 0)


func _verificar(condicao: bool, contexto: String) -> void:
	verificacoes += 1
	if not condicao:
		falhas += 1
		push_error(contexto)


func _grafos() -> void:
	var p := Partida.new()
	for grafo: Dictionary in [p.grafo_ladra, p.grafo_policial]:
		_verificar(grafo.size() == 10, "Dez vértices em cada grafo")
		var arcos := 0
		for a: String in grafo:
			for b: String in grafo[a]:
				arcos += 1
				_verificar(grafo[a][b] == grafo[b][a], "Simetria de %s–%s" % [a, b])
		_verificar(arcos == 26 and not grafo.R.has("P"), "Treze arestas na troca da guarda")
	_verificar(p.grafo_ladra.B.has("D") and not p.grafo_policial.B.has("D"), "Duto")
	_verificar(p.grafo_policial.R.has("D") and not p.grafo_ladra.R.has("D"), "Serviço")
	_verificar(p.grafo_ladra.R.V == 1 and p.grafo_policial.R.V == 2, "Peso da porta")
	_verificar(p.caminho_ate_objetivo() == ["E", "B", "V"], "BFS na ida")
	_verificar(p.perseguicao() == ["C", "F", "D", "E"], "Caminho da policial")
	p.estado.ladra = "V"
	p.estado.policial = "P"
	_verificar(p.perseguicao() == ["P", "Q", "V"], "Menor tempo em vez de menos arestas")
	p.estado.policial = "D"
	_verificar(p.perseguicao() == ["D", "E", "B", "V"], "Empate por portas")
	p.estado.policial = "C"
	p.estado.ladra = "R"
	_verificar(p.perseguicao() == ["C", "F", "R"], "Empate por ordem alfabética")


func _previa_e_porta() -> void:
	var p := Partida.new()
	p.iniciar(Mapa.PRIMEIRA)
	_verificar(p.destinos() == ["B", "D", "E"], "Somente vizinhos e espera")
	_verificar(p.mover("V").is_empty() and p.prever("").is_empty(), "Entrada inválida")
	_verificar(not p.desfazer() and p.estado.turno == 0, "Nenhum gasto por ação inválida")
	var origem := p.estado
	var previa := p.prever("B")
	_verificar(p.estado == origem and origem.turno == 0, "Prévia preserva a partida")
	_verificar(p.mover("B") == previa and origem.turno == 0, "Confirmação sem mutação")
	var porta := p.mover("V")
	_verificar(porta.broche and porta.alerta and not porta.visto, "Alarme pelo broche")
	_verificar(porta.policial == "R" and porta.abrindo == "V", "Abertura custa uma ação")
	_verificar(p.perseguicao() == ["R", "V"], "Travessia pendente")
	_verificar(p.caminho_ate_objetivo() == ["V", "Q", "P", "S"], "BFS na fuga")
	_verificar(p.prever("R").fim == "captura", "Origem permanece ocupada")
	_verificar(p.prever("V").fim == "captura", "Travessia alcança ladra parada")
	var desvio := p.mover("B")
	_verificar(desvio.policial == "V" and desvio.abrindo == "", "Travessia comprometida")
	_verificar(p.desfazer() and p.estado == porta, "Restaurar a abertura pendente")
	_verificar(p.desfazer() and not p.estado.broche and not p.estado.alerta, "Restaurar joia")
	p.iniciar(Mapa.VIGILIA)
	_verificar(not p.desfazer() and p.estado.policial == "F", "Reinício limpa o histórico")


func _espera_ou_duto() -> void:
	var p := Partida.new()
	p.iniciar(Mapa.TROCA)
	p.mover("B")
	_verificar(p.caminho_ate_objetivo() == ["B", "V"], "Vitrine a um passo")
	_verificar(p.prever("B").policial == "Q", "Vieira ronda os quadros")
	p.mover("V")
	_verificar(p.prever("Q").fim == "captura", "A inspetora chegou primeiro aos quadros")
	for destino in "BDFCS":
		p.mover(destino)
	_verificar(p.estado.fim == "fuga" and p.estado.turno == 7, "Fuga alternativa pelo duto")
	p.iniciar(Mapa.TROCA)
	for destino in "BBV":
		p.mover(destino)
	_verificar(p.estado.fim == "captura", "Esperar no busto deixa a vitrine vigiada")


func _alerta() -> void:
	var p := Partida.new()
	_verificar(p.feixe() == ["F", "D"], "Feixe inicial")
	var isca := p.mover("D")
	_verificar(isca.visto and isca.alerta and not isca.broche, "Detecção prévia")
	_verificar(isca.policial == "F", "Isca chama a inspetora")
	_verificar(p.desfazer() and not p.estado.visto, "Desfazer detecção")
	for ponto in "DBBVQPS":
		p.mover(ponto)
	_verificar(p.estado.fim == "fuga" and p.estado.visto, "A isca perde o bônus")
	p.iniciar()
	for ponto in "BVBDFCS":
		p.mover(ponto)
	_verificar(p.estado.fim == "fuga" and not p.estado.visto, "Recuperação pelo duto")
	p.iniciar()
	p.estado.ladra = "P"
	_verificar(p.prever("S").fim == "", "Saída sem broche")
	p.estado.broche = true
	p.estado.alerta = true
	_verificar(p.prever("S").policial == "C" and p.prever("S").fim == "fuga", "Fuga antes da reação")
	p.estado.policial = "S"
	_verificar(p.prever("S").fim == "captura", "Saída ocupada")


func _despiste() -> void:
	var p := Partida.new()
	p.iniciar(Mapa.PRIMEIRA)
	for destino in "BBBVB":
		p.mover(destino)
	var antes := p.estado
	var busca := p.prever("D")
	_verificar(busca.policial == "V", "Vieira segue até a grade por onde Duarte sumiu")
	_verificar(p.estado == antes and p.mover("D") == busca, "Prévia da investigação")
	_verificar(p.perseguicao() == ["V", "B"], "Dijkstra aponta para o último ponto visto")
	_verificar(p.desfazer() and p.estado == antes, "Desfazer o despiste")
	p.mover("D")
	p.mover("D")
	_verificar(p.estado.policial == "B" and p.perseguicao() == ["B"], "A inspetora confere a grade")
	p.mover("F")
	_verificar(p.perseguicao().back() == "F", "Perseguição retomada ao sair da cobertura")
	p.iniciar(Mapa.TROCA)
	p.mover("D")
	p.mover("E")
	_verificar(p.perseguicao() == ["D"], "O biombo oculta a entrada da galeria")
	_verificar(p.prever("E").fim == "captura", "Esperar à vista da inspetora é arriscado")
	p.iniciar(Mapa.PRIMEIRA)
	for k in "BBVBV":
		p.mover(k)
	_verificar(p.estado.pista == "V" and p.estado.policial == "E", "Vieira também perde a visão atrás do biombo")
	for k in "QRV":
		_verificar(p.prever(k).policial == "B", "A escolha oculta de Duarte não altera o primeiro passo de Vieira")
	p.mover("R")
	_verificar(p.estado.pista == "" and p.alvo_da_perseguicao() == "R", "Visão recuperada ao contornar o biombo")
	p.iniciar(Mapa.VIGILIA)
	for k in "DARVQVBDDBVQ":
		p.mover(k)
	_verificar(p.estado.ladra == "Q" and p.estado.pista == "V", "A ponte parada não revela o destino escondido")
	_verificar(p.perseguicao().back() == "V", "A rota permanece na última pista visível")


func _interceptacao() -> void:
	var p := Partida.new()
	for ponto in "DBV":
		p.mover(ponto)
	_verificar(p.perseguicao() == ["F", "C"], "A troca da guarda protege o corredor")
	p.mover("Q")
	_verificar(p.prever("P").fim == "captura", "A isca precisa de tempo para funcionar")
	p.iniciar(Mapa.JARDIM)
	for ponto in "BVRAD":
		p.mover(ponto)
	_verificar(p.estado.flor and p.estado.corte and p.estado.policial == "F", "Antecipar a placa de lótus")
	p.iniciar(Mapa.ASTROS)
	p.mover("B")
	_verificar(p.feixe() == ["B"] and p.prever("B").fim == "captura", "Vieira confere o Atlas")
	p.mover("E")
	_verificar(p.feixe() == ["E"] and p.prever("E").fim == "captura", "A lanterna varre a entrada")
	p.iniciar(Mapa.ASTROS)
	for ponto in "BEAARVVR":
		p.mover(ponto)
	var antes := p.estado
	var espera := p.mover("R")
	_verificar(espera.corte and espera.policial == antes.policial, "Vieira aguarda a ponte na vitrine")
	_verificar(p.prever("R").fim == "captura", "A ponte aproxima a inspetora")
	_verificar(p.desfazer() and p.estado == antes, "Repor o sentido da ponte e a tática")
	p.iniciar(Mapa.CONTRATEMPO)
	for ponto in "DADARVQ":
		p.mover(ponto)
	_verificar(p.estado.corte and p.estado.policial == "P", "Vieira defende a passagem depois do eco")
	p.iniciar(Mapa.VIGILIA)
	for k in "DARV":
		p.mover(k)
	_verificar(p.estado.corte == "C" and p.estado.policial == "C", "Vieira defende o corredor da galeria")
	for k in "QVBEDB":
		p.mover(k)
	_verificar(p.estado.pista == "D" and p.estado.flor, "Duto com a saída bloqueada")


func _sem_caminho() -> void:
	var p := Partida.new()
	p.grafo_ladra.E.clear()
	p.grafo_policial.C.clear()
	p.estado.alerta = true
	_verificar(p.perseguicao() == ["C"], "Policial sem rota permanece na origem")
	_verificar(p.prever("E").policial == "C", "Resposta sem rota")
	_verificar(p.caminho_ate_objetivo().is_empty(), "Objetivo inacessível")
	_verificar(p.destinos() == ["E"], "Sem ligação, só resta esperar")


func _salas() -> void:
	var p := Partida.new()
	p.iniciar(Mapa.JARDIM)
	_verificar(not p.grafo_ladra.B.has("V") and p.grafo_policial.P.has("S"), "Grades em repouso")
	var previa := p.prever("B")
	_verificar(previa.flor and not p.estado.flor and not p.grafo_ladra.B.has("V"), "Prévia da flor")
	p.mover("B")
	for g in [p.grafo_ladra, p.grafo_policial]:
		_verificar(g.B.has("V") and not g.P.has("S") and g.S.is_empty(), "Grades ligadas à flor")
	_verificar(p.mover("B").flor, "Esperar na flor não inverte a grade")
	p.desfazer()
	p.desfazer()
	_verificar(not p.estado.flor and p.grafo_ladra.P.has("S"), "Desfazer a primeira flor")
	p.iniciar(Mapa.ECOS)
	p.mover("D")
	_verificar(p.estado.eco == 2 and p.estado.policial == "R", "A inspetora ouviu o gramofone")
	_verificar(p.perseguicao().back() == "B" and p.feixe().is_empty(), "Investigar o som")
	p.mover("F")
	p.mover("R")
	p.mover("V")
	_verificar(p.estado.eco == 0 and p.estado.alerta, "A música termina e a perseguição continua")
	p.mover("Q")
	_verificar(p.estado.policial == "B" and p.estado.eco == 0, "Chegar ao gramofone interrompe a música")
	_verificar(p.desfazer() and p.desfazer() and p.desfazer() and p.estado.eco == 1, "Repor o tempo de distração")
	p.iniciar(Mapa.ASTROS)
	_verificar("A" in p.feixe() and p.prever("A").fim == "captura", "Vieira sinaliza a travessia")
	for k in "BEA":
		p.mover(k)
	_verificar(not p.destinos().has("R") and p.grafo_policial.R.has("V"), "Ponte vertical")
	p.mover("A")
	_verificar(p.destinos().has("R") and not p.grafo_policial.R.has("V"), "Ponte horizontal")
	p.mover("R")
	_verificar(p.destinos().has("V") and not p.destinos().has("P"), "Giro sob a ladra")
	_verificar(p.desfazer() and p.grafo_ladra.R.has("A"), "Desfazer o giro da ponte")
	p.iniciar(Mapa.CONTRATEMPO)
	_verificar(p.mover("D").eco == 1 and p.mover("A").eco == 0, "Vieira retoma a ronda mais cedo")
	p.iniciar(Mapa.CONTRATEMPO)
	for k in "DEDARVVRPQPQPCFRABEDFCS":
		p.mover(k)
	_verificar(p.estado.fim == "fuga" and p.estado.turno == 23, "Recuperação após voltar à entrada")
	p.iniciar(Mapa.ECLIPSE)
	for k in "BVBAD":
		p.mover(k)
	_verificar(p.estado.flor and p.estado.eco == 1 and p.grafo_ladra.R.has("F"), "Três mecanismos")
	_verificar(not p.saida_livre() and p.estado.broche, "A grade ainda bloqueia a saída")
	p.mover("A")
	var antes := p.estado
	var corte := p.mover("R")
	_verificar(corte.corte and corte.policial == "F" and p.saida_livre(), "Interceptação depois do giro")
	_verificar(p.desfazer() and p.estado == antes and not p.estado.corte, "Desfazer interceptação")
	_verificar(p.desfazer() and p.estado.eco == 1 and p.estado.flor, "Desfazer simultâneo")


func _campanha() -> void:
	var p := Partida.new()
	var anterior := 0
	var nivel := Mapa.PRIMEIRA
	for i in 7:
		_verificar(nivel == Mapa.ORDEM[i], "Ordem da campanha")
		p.iniciar(nivel)
		var minimo := _menor_fuga(p)
		_verificar(minimo == Mapa.RONDAS[nivel].meta and minimo > anterior, "Meta de " + Mapa.RONDAS[nivel].nome)
		anterior = minimo
		nivel = Mapa.seguinte(nivel)
	_verificar(nivel == -1 and Mapa.seguinte(Mapa.VIGILIA) == -1, "Desafio extra fora da campanha")
	p.iniciar(Mapa.VIGILIA)
	var extra := _menor_fuga(p)
	_verificar(extra == Mapa.RONDAS[Mapa.VIGILIA].meta and extra > anterior, "Meta da Última vigília")
	p.iniciar(Mapa.VIGILIA)
	for casa in "DARFFCFCPQVQPCS":
		p.mover(casa)
	_verificar(p.estado.fim == "fuga" and p.estado.turno == extra, "Segunda solução sem usar o duto")
	p.iniciar(Mapa.VIGILIA)
	for casa in "DADADADBEBDARVQVBEDBVRPCS":
		p.mover(casa)
	_verificar(p.estado.fim == "fuga", "A patrulha libera o acesso à ponte depois de três distrações")


func _menor_fuga(p: Partida) -> int:
	var fila := [p.estado]
	var vistos := {}
	while not fila.is_empty():
		p.estado = fila.pop_front()
		p._atualizar_grafos()
		for k in p.destinos():
			var futuro := p.prever(k)
			if futuro.fim == "fuga":
				return futuro.turno
			if futuro.fim == "":
				var chave := futuro.duplicate()
				chave.turno %= 2 if p.mapa.ponte else 1
				if not vistos.has(chave):
					vistos[chave] = true
					fila.append(futuro)
	return -1


func _desafio(inicio: String) -> void:
	var nivel: int = {"P": Mapa.PRIMEIRA, "C": Mapa.TROCA, "F": Mapa.VIGILIA}[inicio]
	var p := Partida.new()
	p.iniciar(nivel)
	_verificar(p.estado.turno == 0 and not p.desfazer(), "Início sem histórico")
	for ponto in VITORIAS[inicio]:
		var previa := p.prever(ponto)
		_verificar(p.mover(ponto) == previa, "Prévia correta na vitória de " + inicio)
	_verificar(p.estado.fim == "fuga" and not p.estado.visto, "Fuga furtiva de " + inicio)
	_verificar(p.destinos().is_empty() and p.mover("S").is_empty(), "Bloqueio após vitória")
	_verificar(p.desfazer() and p.mover("S").fim == "fuga", "Repetir vitória")
	p.iniciar(nivel)
	for ponto in ARMADILHAS[inicio]:
		p.mover(ponto)
	_verificar(p.estado.fim == "captura" and p.estado.ladra == p.estado.policial, "Encontro com a inspetora")
	_verificar(p.destinos().is_empty() and p.prever("B").is_empty(), "Bloqueio após captura")
	_verificar(p.desfazer() and not p.destinos().is_empty(), "Recuperação após captura")
	p.iniciar(nivel)
	var contagem := {}
	_enumerar(p, contagem)
	_verificar(Mapa.RONDAS[nivel].meta == VITORIAS[inicio].length(), "Fuga mínima de " + inicio)
	_verificar(contagem == FUGAS_ATE_SETE[inicio], "Fugas até sete turnos em " + inicio)


func _enumerar(p: Partida, contagem: Dictionary) -> void:
	for destino: String in p.destinos():
		var resultado := p.mover(destino)
		if resultado.fim == "fuga":
			contagem[resultado.turno] = contagem.get(resultado.turno, 0) + 1
		elif resultado.fim == "" and resultado.turno < 7:
			_enumerar(p, contagem)
		p.desfazer()
