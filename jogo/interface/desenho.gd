extends Control

const PALHA = Color("ffda8d")
const BRONZE = Color("bd9455")
const MARFIM = Color("fff2d4")
const PETROLEO = Color("071d20")
const MENTA = Color("96f5d2")
const CORAL = Color("ff9e7a")
const NEVOA = Color("b1c6bd")
const TELA = Rect2(0, 0, 1600, 900)
const OURO = Color("eec679")

var titulo := FontVariation.new()
var fonte := FontVariation.new()
var fades: Dictionary = {}
var _espacadas: Dictionary[Vector2i, FontVariation] = {}


func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	titulo.base_font = preload("res://fontes/cinzel.res")
	titulo.variation_opentype = {"wght": 620}
	fonte.base_font = preload("res://fontes/jost.res")
	fonte.variation_opentype = {"wght": 490}
	for i in 4:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color.WHITE, Color.TRANSPARENT])
		g.offsets = PackedFloat32Array([0.0, 1.0])
		var grad := GradientTexture2D.new()
		grad.gradient = g
		grad.width = 256
		grad.height = 256
		grad.fill_from = [Vector2.ZERO, Vector2(0, 1), Vector2.ZERO, Vector2(0.5, 0.5)][i]
		grad.fill_to = [Vector2(0, 1), Vector2.ZERO, Vector2.RIGHT, Vector2(1, 0.5)][i]
		if i == 3:
			grad.fill = GradientTexture2D.FILL_RADIAL
		fades[i] = grad


func _texto(
	s: String,
	x: float,
	y: float,
	tam: int,
	cor: Color = MARFIM,
	centro: bool = true,
	especial: bool = false,
	sombra: bool = false
) -> void:
	var f := titulo if especial else fonte
	var p := Vector2(x, y)
	if centro:
		p.x -= f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x * 0.5
	p = p.round()
	if sombra:
		draw_string_outline(f, p + Vector2(0, 2), s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 7, Color("031316b0"))
	draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)


func _degrade(rect: Rect2, i: int, cor: Color) -> void:
	draw_texture_rect(fades[i], rect, false, cor)


func _brilho(p: Vector2, tam: float, cor: Color) -> void:
	_degrade(Rect2(p - Vector2.ONE * tam, Vector2.ONE * tam * 2), 3, cor)


func _linha(x: float, y: float, z: float, w: float, cor: Color = BRONZE, l: float = 1.4):
	draw_line(Vector2(x, y), Vector2(z, w), cor, l, true)


func _los(p: Vector2, r: float, c: Color, solid: bool = false, l: float = 2.0):
	if r < 0.5 or c.a <= 0.0:
		return
	var v := PackedVector2Array(
		[p + Vector2.UP * r, p + Vector2.RIGHT * r, p + Vector2.DOWN * r, p + Vector2.LEFT * r, p + Vector2.UP * r]
	)
	if solid:
		draw_colored_polygon(v, c)
	else:
		draw_polyline(v, c, l, true)


func _estrela(p: Vector2, r: float, c: Color) -> void:
	if r < 0.5 or c.a <= 0.0:
		return
	var v := PackedVector2Array()
	for i in 8:
		v.append(p + Vector2.from_angle(i * PI * 0.25) * r * (1.0 if i % 2 == 0 else 0.202))
	draw_colored_polygon(v, c)


func _lua(p: Vector2, tam: float, cor: Color):
	var v := PackedVector2Array()
	for i in 39:
		var a := lerpf(1.057, TAU - 1.057, float(i) / 38.0)
		v.append(p + Vector2.from_angle(a) * tam)
	for i in 37:
		var a := lerpf(TAU - 1.524, 1.524, float(i) / 36.0)
		v.append(p + Vector2(tam * 0.45, 0) + Vector2.from_angle(a) * tam * 0.872)
	draw_colored_polygon(v, cor)
	_estrela(p + Vector2(tam * 0.46, 0), tam * 0.39, cor)


func _cenefa(x: float, y: float, w: float):
	for s in [-1.0, 1.0]:
		_traco(x + s * 19, y, x + s * w, y)
		_traco(x + s * 27, y + 4, x + s * w * 0.68, y + 4)
		_los(Vector2(x + s * 16, y), 3.0, BRONZE, true)
	_los(Vector2(x, y), 8.0, PALHA)
	_los(Vector2(x, y), 3.0, PALHA, true)


func _traco(x, y, z, w):
	_linha(x, y, z, w, BRONZE, 1.0)


func _moldura(r: Rect2, cor: Color = BRONZE):
	draw_rect(r, cor, false, 1.3, true)
	for p in [r.position, r.end, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y)]:
		var d: Vector2 = (r.get_center() - p).sign()
		var a = Vector2(d.x, 0)
		var b = Vector2(0, d.y)
		draw_polyline(
			PackedVector2Array(
				[
					p + 33 * a + 6 * b,
					p + 15 * a + 6 * b,
					p + 15 * a + 15 * b,
					p + 6 * a + 15 * b,
					p + 6 * a + 33 * b
				]
			),
			cor,
			1.35,
			true
		)
		_los(p + 8 * d, 3.0, cor, true)


func _contorno(r: Rect2, c: float) -> PackedVector2Array:
	var x := r.position.x
	var y := r.position.y
	var w := r.end.x
	var h := r.end.y
	return PackedVector2Array(
		[
			Vector2(x + c, y),
			Vector2(w - c, y),
			Vector2(w, y + c),
			Vector2(w, h - c),
			Vector2(w - c, h),
			Vector2(x + c, h),
			Vector2(x, h - c),
			Vector2(x, y + c),
			Vector2(x + c, y)
		]
	)


func _maiusculas(s: String, x: float, y: float, tam: int, cor: Color, esp: float, luxo: bool = false):
	var chave := Vector2i(roundi(esp), int(luxo))
	if not _espacadas.has(chave):
		var fonte_base := titulo if luxo else fonte
		var estilo := fonte_base.duplicate() as FontVariation
		estilo.spacing_glyph = chave.x
		_espacadas[chave] = estilo
	var f := _espacadas[chave]
	var largura := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x - chave.x
	draw_string(f, Vector2(roundf(x - largura * 0.5), y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)


func _joia(p: Vector2, tam: float):
	_lua(p, tam, PALHA)
	for i in range(-3, 4):
		var ra := PI + i * 0.389
		draw_circle(
			p + Vector2.from_angle(ra) * 0.705 * tam,
			(0.115 - 0.014 * absf(i)) * tam,
			Color("fff9da"),
			true,
			-1,
			true
		)
	for i in range(-8, 9):
		var a := Vector2.from_angle(PI * 1.5 + i * 0.188)
		var inicio := p + a * tam * 1.24
		var fim := p + a * tam * (1.44 + 0.38 * (1.0 - absf(i) / 8.0) + (0.26 if i % 2 == 0 else 0.0))
		draw_line(inicio, fim, BRONZE, 1.25, true)


func _brasa(p: Vector2, tam: float, valor: float):
	var luz := Color("ffcf6a", 0.42 * valor)
	_brilho(p, tam * 2.0, luz)
	_estrela(p, tam, Color("fff7d9", valor))
	_linha(p.x - tam * 1.78, p.y, p.x + tam * 1.78, p.y, Color(PALHA, 0.76 * valor), 1.0)


func _tecla(nome: String, x: float, y: float, cor: Color) -> float:
	var largura := maxf(34, fonte.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 18)
	var r := Rect2(x - largura, y - 16, largura, 32)
	var borda := _contorno(r, 4.0)
	draw_colored_polygon(borda, Color(cor, 0.045))
	draw_polyline(borda, Color(cor, 0.57), 1.0, true)
	_texto(nome, r.get_center().x, y + 6, 17, cor)
	return r.position.x
