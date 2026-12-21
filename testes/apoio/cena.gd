@abstract
extends SceneTree

const ROTAS := [
	"BVQPS", "BVRFCS", "DARVQVBEDBVRPCS", "BVRFRPS", "DFRVQPCS", "BEAARVVRPS", "BVBADARVVRPCS", "DADARVVRPCS"
]
const LIMITE_TURNO_SEGUNDOS := 6

var jogo
var _verificacoes := 0
var _falhas := 0


func _initialize() -> void:
	call_deferred("_executar")


func _executar() -> void:
	jogo = load("res://palco.tscn").instantiate()
	jogo.salvar = false
	root.add_child(jogo)
	jogo.set_process(false)
	jogo.som.silenciar(true)
	await testar()
	jogo.som.encerrar()
	await create_timer(0.4).timeout
	print("%d verificações · %d falhas" % [_verificacoes, _falhas])
	quit(1 if _falhas else 0)


@abstract func testar() -> void


func verificar(condicao: bool, contexto: String) -> void:
	_verificacoes += 1
	if not condicao:
		_falhas += 1
		if _falhas <= 8:
			push_error(contexto)


func concluir_acao(fps: int) -> void:
	for quadro in LIMITE_TURNO_SEGUNDOS * fps:
		if jogo.acao == null:
			return
		jogo._process(1.0 / fps)
	verificar(jogo.acao == null, "Turno inacabado em " + jogo.partida.percurso())


func tecla(codigo: Key, pressionada := true) -> void:
	var evento := InputEventKey.new()
	evento.pressed = pressionada
	evento.keycode = codigo
	jogo._input(evento)


func clique(posicao: Vector2, botao := MOUSE_BUTTON_LEFT, pressionado := true) -> void:
	var evento := InputEventMouseButton.new()
	evento.pressed = pressionado
	evento.position = posicao
	evento.button_index = botao
	jogo._input(evento)
