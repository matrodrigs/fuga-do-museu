extends RefCounted

const Caminhos = preload("res://logica/caminhos.gd")
const Mapa = preload("res://logica/mapa.gd")

var mapa: Mapa
var estado: Dictionary
var grafo_ladra: Dictionary
var grafo_policial: Dictionary
var desfez := false
var _historico: Array[Dictionary] = []


func _init() -> void:
	iniciar()


func iniciar(nivel: int = Mapa.TROCA) -> void:
	mapa = Mapa.new(nivel)
	_historico.clear()
	desfez = false
	estado = {
		"ladra": "E",
		"policial": Mapa.RONDAS[nivel].inicio,
		"broche": false,
		"alerta": false,
		"abrindo": "",
		"pista": "",
		"corte": "",
		"fim": "",
		"turno": 0,
		"visto": false,
		"flor": false,
		"eco": 0,
	}
	_atualizar_grafos()


func _atualizar_grafos() -> void:
	grafo_ladra = mapa.grafo(false, estado.flor, estado.turno)
	grafo_policial = mapa.grafo(true, estado.flor, estado.turno)


func destinos() -> Array:
	if estado.fim != "":
		return []
	var opcoes: Array = grafo_ladra[estado.ladra].keys()
	opcoes.append(estado.ladra)
	return opcoes


func saida_livre() -> bool:
	return estado.broche and not grafo_ladra.S.is_empty()


func feixe(atual: Dictionary = estado) -> Array:
	if atual.eco > 0:
		return []
	return mapa.luz.get(atual.policial, [])


func prever(destino: String) -> Dictionary:
	if estado.fim != "" or (destino != estado.ladra and not grafo_ladra[estado.ladra].has(destino)):
		return {}
	var proximo := estado.duplicate()
	proximo.corte = ""
	proximo.pista = ""
	proximo.turno += 1
	proximo.ladra = destino
	var policial: String = estado.policial
	if destino == policial:
		proximo.fim = "captura"
		return proximo
	proximo.broche = estado.broche or destino == "V"
	if proximo.broche and destino == "S":
		proximo.fim = "fuga"
		return proximo
	var iluminado: bool = destino in feixe()
	proximo.visto = estado.visto or (iluminado and not proximo.broche)
	proximo.alerta = estado.alerta or proximo.broche or iluminado
	proximo.pista = _ultima_pista(destino)
	var caminhos := grafo_policial
	if destino != estado.ladra:
		if destino in mapa.flores:
			proximo.flor = not estado.flor
			caminhos = mapa.grafo(true, proximo.flor, estado.turno)
		if destino in mapa.notas:
			proximo.eco = mapa.duracao_eco
	_reagir(proximo, caminhos)
	if proximo.alerta and Mapa.na_galeria(mapa.nivel) and destino not in "EBD":
		if proximo.policial != "E":
			proximo.pista = ""
		elif policial != "E":
			proximo.pista = destino
			proximo.corte = ""
	if proximo.eco > 0:
		proximo.eco = 0 if proximo.policial == Mapa.GRAMOFONE else proximo.eco - 1
	if proximo.policial == destino:
		proximo.fim = "captura"
	return proximo


func mover(destino: String) -> Dictionary:
	var proximo := prever(destino)
	if proximo.is_empty():
		return {}
	_historico.append(estado)
	estado = proximo
	_atualizar_grafos()
	return estado


func desfazer() -> bool:
	if _historico.is_empty():
		return false
	desfez = true
	estado = _historico.pop_back()
	_atualizar_grafos()
	return true


func percurso() -> String:
	var rota := ""
	for i in range(1, _historico.size()):
		rota += _historico[i].ladra
	return rota + estado.ladra if estado.turno > 0 else ""


func anterior_ao_movimento() -> Dictionary:
	for i in range(_historico.size() - 1, -1, -1):
		if _historico[i].ladra != estado.ladra:
			return _historico[i]
	return estado


func _ultima_pista(destino: String) -> String:
	if not estado.alerta or not Mapa.na_galeria(mapa.nivel):
		return ""
	if Mapa.liga(Mapa.DUTO, estado.ladra, destino):
		return estado.ladra
	if destino in grafo_policial[estado.policial]:
		return ""
	if estado.policial == "E":
		return estado.ladra if estado.ladra in "BD" or estado.pista == "" else estado.pista
	if estado.pista != "" and destino in "EBD":
		return "E" if estado.pista == estado.policial else estado.pista
	return estado.ladra if destino == "E" else ""


func _reagir(proximo: Dictionary, caminhos: Dictionary) -> void:
	var origem: String = proximo.policial
	if proximo.abrindo != "":
		proximo.policial = proximo.abrindo
		proximo.abrindo = ""
		return
	var alvo: String
	if proximo.eco > 0:
		alvo = Mapa.GRAMOFONE
	elif proximo.pista != "":
		alvo = proximo.pista
	elif not proximo.alerta:
		alvo = mapa.patrulha[origem]
		if caminhos[origem].has(alvo):
			proximo.policial = alvo
			return
	else:
		alvo = _interceptar(proximo, caminhos)
		if alvo != proximo.ladra:
			proximo.corte = alvo
	var caminho := Caminhos.dijkstra(caminhos, origem, alvo)
	if caminho.size() <= 1:
		return
	var passo: String = caminho[1]
	if caminhos[origem][passo] == Mapa.CUSTO_PORTA:
		proximo.abrindo = passo
	else:
		proximo.policial = passo


func _interceptar(atual: Dictionary, caminhos: Dictionary) -> String:
	var ladra: String = atual.ladra
	var origem: String = atual.policial
	if not atual.broche or mapa.nivel in [Mapa.PRIMEIRA, Mapa.ECOS]:
		return ladra
	var alcance: Dictionary = caminhos[origem]
	if alcance.has(ladra):
		return ladra
	var futuro := mapa.grafo(false, atual.flor, atual.turno)
	if atual.flor:
		for placa in mapa.flores:
			if alcance.has(placa) and futuro[ladra].has(placa):
				return placa
		return ladra
	if mapa.nivel == Mapa.JARDIM:
		return ladra
	if mapa.nivel == Mapa.ASTROS:
		return origem if futuro[origem].has(ladra) else ladra
	if mapa.ponte and origem == "R" and ladra in "AF" and futuro.R.has(ladra):
		return origem
	if mapa.nivel == Mapa.TROCA and origem in "DE" and ladra in "QV":
		return "C"
	if mapa.nivel == Mapa.VIGILIA and ladra in "BVDE":
		return "C"
	var fuga := Caminhos.busca_em_largura(futuro, ladra, "S")
	if fuga.size() > 2 and alcance.has(fuga[1]):
		if mapa.nivel != Mapa.CONTRATEMPO or fuga[1] in "QPC":
			return fuga[1]
	return ladra


func caminho_ate_objetivo() -> Array:
	var objetivo := "S" if estado.broche else "V"
	return Caminhos.busca_em_largura(grafo_ladra, estado.ladra, objetivo)


func alvo_da_perseguicao() -> String:
	if estado.eco > 0:
		return Mapa.GRAMOFONE
	if estado.pista != "":
		return estado.pista
	return estado.corte if estado.corte != "" else estado.ladra


func perseguicao() -> Array:
	var alvo := alvo_da_perseguicao()
	if estado.abrindo != "" and estado.fim == "":
		return [estado.policial] + Caminhos.dijkstra(grafo_policial, estado.abrindo, alvo)
	return Caminhos.dijkstra(grafo_policial, estado.policial, alvo)
