extends Node3D

const Mao = preload("res://personagens/mao.gd")
const Forma = preload("res://geometria/formas.gd")
const Broche = preload("res://cenarios/broche.gd")

const EIXO := Broche.VITRINE
const LENTE := Vector3(0.0, 1.627, 0.386)
const CONTATO := 0.158
const PINO := Vector3(0.056, 1.411, 0.293)
const BORDA := Vector3(-0.337, 1.083, 0.387)

var ouro := Forma.material("efa439", 0.62, 0.20, 0.25)
var friso := Forma.material("e8b364", 0.52, 0.31, 0.19)
var bronze := Forma.material("90603b", 0.64, 0.31, 0.10)
var marmore := Forma.material("153939", 0.19, 0.37)
var sombra := Forma.material("091f24", 0.23, 0.42)
var perola := Forma.material("ffe6b5", 0.16, 0.19, 0.64)
var joia: Broche
var ampliacao := 1.0
var cristal: Node3D


func _ready() -> void:
	_base()
	cristal = Forma.grupo(self, "Redoma", Vector3.ZERO)
	_caixa_de_vidro()
	joia = Broche.new()
	joia.name = "Broche"
	add_child(joia)
	_expositor()
	repor(true)
	Forma.agrupar(cristal)
	Forma.agrupar(self, [cristal, joia])
	Forma.halo(self, Vector3(0.0, 1.62, -0.31), Vector2(1.8, 1.65), Color(1.0, 0.63, 0.16, 0.42))
	Forma.halo(self, Vector3(-0.48, 2.31, 0.42), Vector2(0.36, 0.36), Color(1.0, 0.85, 0.47, 0.68))


func _expositor():
	var ouro_fosco := Forma.material("bc7e37", 0.71, 0.36, 0.08)
	var moldura := Forma.grupo(cristal, "Lente", Vector3(0.0, 1.627, 0.376))
	moldura.rotation.x = PI * 0.5
	Forma.disco(moldura, -0.051, 0.491, 0.019, bronze, 96)
	Forma.disco(moldura, -0.04, 0.484, 0.009, ouro_fosco, 96)
	Forma.disco(moldura, -0.033, 0.465, 0.008, sombra, 96)
	Forma.disco(moldura, -0.026, 0.438, 0.005, friso, 96)
	Forma.disco(moldura, -0.021, 0.433, 0.006, Forma.material("0a232b", 0.15, 0.79), 96)
	for i in 4:
		var a := i * PI * 0.5
		var d := Vector3(cos(a), 0.0, sin(a))
		Forma.haste(moldura, d * 0.451, d * 0.537, 0.01, bronze)
		Forma.esfera(moldura, d * 0.455, 0.014, friso)


func repor(cheia: bool):
	cristal.position.y = 0.0
	joia.visible = cheia
	ampliacao = 1.0 if cheia else 0.0
	_exibir(0.0)


func _exibir(tempo: float) -> void:
	var giro := Basis(Vector3.UP, 0.133 * sin(tempo * 1.25)) * Basis(Vector3.RIGHT, PI)
	joia.position = PINO.lerp(LENTE, ampliacao)
	joia.basis = Basis.from_euler(EIXO).slerp(giro, ampliacao)
	joia.scale = Vector3.ONE * lerpf(Broche.ESCALA / scale.x, 0.873, ampliacao)


func atualizar(tempo: float):
	if ampliacao > 0.0:
		_exibir(tempo)


func encaixe() -> Vector3:
	return to_global(PINO + Basis.from_euler(EIXO) * joia.borda * (Broche.ESCALA / scale.x))


func retirar(tempo: float, mao: Mao):
	cristal.position.y = 1.07 * smoothstep(-0.284, 0.06, tempo) * (1.0 - smoothstep(0.449, 0.821, tempo))
	ampliacao = 1.0 - smoothstep(-0.275, CONTATO, tempo)
	joia.visible = tempo < Broche.SOLTAR
	if tempo >= CONTATO and joia.visible:
		joia.seguir(mao, Broche.coleta(tempo))


func _base() -> void:
	var plinto := Forma.grupo(self, "Plinto", Vector3.ZERO)
	plinto.scale.z = 0.815
	Forma.disco(plinto, 0.034, 0.99, 0.068, sombra, 64)
	Forma.disco(plinto, 0.075, 0.96, 0.019, friso, 64)
	Forma.disco(plinto, 0.103, 0.92, 0.045, marmore, 64)
	Forma.disco(plinto, 0.145, 0.89, 0.037, bronze, 64)
	Forma.caixa(self, Vector3.UP * 0.205, Vector3(1.24, 0.098, 1.0), sombra)
	Forma.caixa(self, Vector3.UP * 0.255, Vector3(1.18, 0.026, 0.94), friso)
	Forma.caixa(self, Vector3.UP * 0.61, Vector3(1.06, 0.69, 0.82), marmore)
	Forma.caixa(self, Vector3.UP * 0.944, Vector3(1.12, 0.035, 0.87), bronze)
	Forma.caixa(self, Vector3.UP * 0.997, Vector3(1.25, 0.073, 0.99), sombra)
	Forma.caixa(self, Vector3.UP * 1.045, Vector3(1.21, 0.024, 0.97), friso)
	Forma.caixa(self, Vector3.UP * 1.068, Vector3(1.09, 0.026, 0.83), marmore)
	for dir in [-1.0, 1.0]:
		for x in [0.44, 0.48]:
			Forma.caixa(self, Vector3(dir * x, 0.6, 0.414), Vector3(0.012, 0.64, 0.012), bronze)
	for i in range(-4, 5):
		var a := Vector3(0.013 * i, 0.292, 0.422)
		var b := Vector3(0.080 * i, 0.846 - absf(i) * 0.054, 0.422)
		Forma.haste(self, a, b, 0.018 if i % 2 else 0.032, friso if i % 2 else ouro)
	Forma.caixa(self, Vector3(0, 0.487, 0.448), Vector3(0.14, 0.14, 0.025), friso).rotation.z = PI / 4.0
	Forma.caixa(self, Vector3(0, 0.487, 0.464), Vector3(0.10, 0.10, 0.025), sombra).rotation.z = PI / 4.0
	Forma.disco(self, 1.106, 0.245, 0.05, ouro)
	Forma.disco(self, 1.137, 0.224, 0.025, sombra)
	Forma.disco(self, 1.151, 0.107, 0.014, bronze)
	Forma.disco(self, 1.162, 0.083, 0.009, friso)
	Forma.disco(self, 1.172, 0.059, 0.018, marmore)
	var apoio := PINO - Vector3(0.012, 0.036, 0.039)
	var junta := Vector3(0.033, 1.314, 0.119)
	Forma.haste(self, Vector3(0.0, 1.168, 0.0), junta, 0.023, bronze)
	Forma.esfera(self, junta, 0.018, ouro)
	Forma.haste(self, junta, apoio, 0.016, friso)
	Forma.esfera(self, apoio, 0.011, ouro)


func _caixa_de_vidro() -> void:
	Forma.caixa(self, Vector3(0, 1.693, -0.424), Vector3(1.088, 1.24, 0.017), sombra)
	for s in [-1.0, 1.0]:
		Forma.haste(self, Vector3(0.49 * s, 1.125, -0.408), Vector3(0.49 * s, 2.10, -0.408), 0.008, bronze)
		Forma.haste(self, Vector3(0.49 * s, 2.10, -0.408), Vector3(0.33 * s, 2.26, -0.408), 0.008, bronze)
	Forma.haste(self, Vector3(-0.33, 2.26, -0.408), Vector3(0.33, 2.26, -0.408), 0.008, bronze)
	var vidro := ShaderMaterial.new()
	vidro.shader = preload("res://materiais/cristal.gdshader")
	var caixa := Forma.caixa(cristal, Vector3.UP * 1.693, Vector3(1.09, 1.243, 0.85), vidro)
	caixa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in [-0.545, 0.545]:
		for z in [-0.425, 0.425]:
			Forma.caixa(cristal, Vector3(x, 1.693, z), Vector3(0.013, 1.243, 0.013), friso)
			Forma.caixa(cristal, Vector3(x, 2.315, z), Vector3(0.032, 0.032, 0.032), perola)
	for altura in [1.083, 2.314]:
		for s in [-1.0, 1.0]:
			Forma.caixa(cristal, Vector3(0, altura, s * 0.425), Vector3(1.101, 0.015, 0.015), friso)
			Forma.caixa(cristal, Vector3(s * 0.545, altura, 0), Vector3(0.015, 0.015, 0.86), friso)
