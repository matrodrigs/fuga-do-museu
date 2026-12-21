extends ConfigFile

const Mapa = preload("res://logica/mapa.gd")
const Partida = preload("res://logica/partida.gd")

var liberadas := 1
var ultima := Mapa.PRIMEIRA


func carregar() -> void:
	ultima = int(get_value("jogo", "nivel", Mapa.PRIMEIRA))
	if has_section_key("jogo", "liberadas"):
		liberadas = clampi(int(get_value("jogo", "liberadas")), 1, Mapa.ORDEM.size())
	else:
		liberadas = 1
		for i in range(Mapa.ORDEM.size() - 1):
			var n: int = Mapa.ORDEM[i]
			if n == ultima:
				liberadas = maxi(liberadas, i + 1)
			if recorde(n) > 0:
				liberadas = i + 2
	if not liberada(ultima):
		ultima = Mapa.ORDEM[liberadas - 1]


func liberada(nivel: int) -> bool:
	var i := Mapa.ORDEM.find(nivel)
	return i >= 0 and i < liberadas


func _chave(nivel: int) -> String:
	if nivel == Mapa.VIGILIA:
		return "vigilia"
	return ("ronda" if Mapa.na_galeria(nivel) else "campanha") + str(nivel)


func recorde(nivel: int) -> int:
	return get_value(_chave(nivel), "melhor", 0)


func percurso(nivel: int) -> String:
	return get_value(_chave(nivel), "percurso", "")


func registrar(partida: Partida) -> void:
	var nivel := partida.mapa.nivel
	var chave := _chave(nivel)
	var e := partida.estado
	ultima = nivel
	if e.fim == "fuga":
		var melhor := recorde(nivel)
		if melhor == 0 or e.turno < melhor:
			set_value(chave, "melhor", e.turno)
		if liberadas < Mapa.ORDEM.size() and nivel == Mapa.ORDEM[liberadas - 1]:
			ultima = Mapa.ORDEM[liberadas]
			liberadas += 1
	if e.fim == "" and e.turno > 0:
		set_value(chave, "percurso", partida.percurso())
		set_value(chave, "desfez", partida.desfez)
	elif has_section_key(chave, "percurso"):
		erase_section_key(chave, "percurso")
		if has_section_key(chave, "desfez"):
			erase_section_key(chave, "desfez")
	set_value("jogo", "nivel", ultima)
	set_value("jogo", "liberadas", liberadas)


func retomar(partida: Partida) -> void:
	var nivel := partida.mapa.nivel
	for casa in percurso(nivel):
		var passo := partida.mover(casa)
		if passo.is_empty():
			break
		if passo.fim != "":
			partida.desfazer()
			break
	partida.desfez = partida.estado.turno > 0 and get_value(_chave(nivel), "desfez", false)
