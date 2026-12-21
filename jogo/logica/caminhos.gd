extends RefCounted


class Rota:
	var custo: int
	var portas: int
	var sequencia: Array

	func _init(tempo: int, pesadas: int, caminho: Array) -> void:
		custo = tempo
		portas = pesadas
		sequencia = caminho

	func precede(outra: Rota) -> bool:
		if custo != outra.custo:
			return custo < outra.custo
		if portas != outra.portas:
			return portas < outra.portas
		return sequencia < outra.sequencia


class FilaMinima:
	var heap: Array[Rota] = []

	func inserir(rota: Rota) -> void:
		var pos := heap.size()
		heap.append(rota)
		while pos > 0:
			var pai := (pos - 1) >> 1
			if not rota.precede(heap[pai]):
				break
			heap[pos] = heap[pai]
			pos = pai
		heap[pos] = rota

	func retirar() -> Rota:
		var minima := heap[0]
		var ultima: Rota = heap.pop_back()
		if heap.is_empty():
			return minima
		var pos := 0
		while 2 * pos + 1 < heap.size():
			var filho := 2 * pos + 1
			if filho + 1 < heap.size() and heap[filho + 1].precede(heap[filho]):
				filho += 1
			if not heap[filho].precede(ultima):
				break
			heap[pos] = heap[filho]
			pos = filho
		heap[pos] = ultima
		return minima


static func _reconstruir(anterior: Dictionary, destino: String) -> Array:
	var caminho: Array = []
	var ponto := destino
	while ponto != "":
		caminho.append(ponto)
		ponto = anterior[ponto]
	caminho.reverse()
	return caminho


static func busca_em_largura(grafo: Dictionary, origem: String, objetivo: String) -> Array:
	var fila: Array[String] = [origem]
	var anterior := {origem: ""}
	var indice := 0
	while indice < fila.size():
		var ponto := fila[indice]
		indice += 1
		if ponto == objetivo:
			return _reconstruir(anterior, ponto)
		for vizinho: String in grafo[ponto]:
			if not anterior.has(vizinho):
				anterior[vizinho] = ponto
				fila.append(vizinho)
	return []


static func dijkstra(grafo: Dictionary, origem: String, destino: String) -> Array:
	var fila := FilaMinima.new()
	var inicial := Rota.new(0, 0, [origem])
	var melhor := {origem: inicial}
	fila.inserir(inicial)
	while not fila.heap.is_empty():
		var rota := fila.retirar()
		var ponto: String = rota.sequencia.back()
		if rota != melhor[ponto]:
			continue
		if ponto == destino:
			return rota.sequencia
		for vizinho: String in grafo[ponto]:
			var peso: int = grafo[ponto][vizinho]
			var nova := Rota.new(rota.custo + peso, rota.portas + int(peso > 1), rota.sequencia + [vizinho])
			if melhor.has(vizinho) and not nova.precede(melhor[vizinho]):
				continue
			melhor[vizinho] = nova
			fila.inserir(nova)
	return [origem]
