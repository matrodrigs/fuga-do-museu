@abstract
extends SceneTree

const ROTAS := ["BVQPS", "BVRFCS", "BBBVQPS", "BVRFRPS", "DFRVQPCS", "BEAARVVRPS", "BVBADARVVRPCS", "DADARVVRPCS"]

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


func tecla(codigo: Key) -> void:
	var evento := InputEventKey.new()
	evento.pressed = true
	evento.keycode = codigo
	jogo._input(evento)


func clique(posicao: Vector2, botao := MOUSE_BUTTON_LEFT) -> void:
	var evento := InputEventMouseButton.new()
	evento.pressed = true
	evento.position = posicao
	evento.button_index = botao
	jogo._input(evento)
