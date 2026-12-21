extends "apoio/cena.gd"


func cruzam(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	for i in range(1, a.size()):
		for j in range(1, b.size()):
			if Geometry2D.segment_intersects_segment(a[i - 1], a[i], b[j - 1], b[j]) != null:
				return true
	return false


func testar() -> void:
	for nivel in jogo.Mapa.ORDEM:
		jogo.nivel = nivel
		jogo._iniciar()
		var mapa = jogo.partida.mapa
		for origem in mapa.locais:
			var linhas := {}
			for trecho in mapa.rotas:
				if origem not in trecho or trecho == mapa.SERVICO:
					continue
				var destino: String = trecho[1] if trecho[0] == origem else trecho[0]
				var linha: PackedVector2Array = jogo.hud._trilho(origem, destino)
				for outra in linhas:
					verificar(
						not cruzam(linha, linhas[outra]), "%d · %s para %s e %s" % [nivel, origem, destino, outra]
					)
				linhas[destino] = linha
