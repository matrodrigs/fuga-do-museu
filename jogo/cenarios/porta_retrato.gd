extends Node3D

const Forma = preload("res://geometria/formas.gd")
const Malha = preload("res://geometria/malha.gd")
const ONIX := Color("16131a")
const JADE := Color("154444")
const COBRE := Color("83442089")
const OURO := Color("b47a3d89")
const MARFIM := Color("dfb36789")
const MEIA_FOTO := Vector2(0.239, 0.247)
var metal := ShaderMaterial.new()
var retrato := ShaderMaterial.new()
var face: Node3D


func _perimetro(largura: float, z: float) -> PackedVector3Array:
	var x := MEIA_FOTO.x + largura
	var y := MEIA_FOTO.y + largura
	var c := 0.026 + 0.586 * largura
	return PackedVector3Array(
		[
			Vector3(-x + c, y, z),
			Vector3(x - c, y, z),
			Vector3(x, y - c, z),
			Vector3(x, -y + c, z),
			Vector3(x - c, -y, z),
			Vector3(-x + c, -y, z),
			Vector3(-x, -y + c, z),
			Vector3(-x, y - c, z)
		]
	)


func _moldura(t: Malha) -> void:
	var anterior := _perimetro(0.054, -0.024)
	t.placa(ONIX, Array(anterior))
	for friso in [
		[0.061, -0.017, ONIX],
		[0.061, 0.008, JADE],
		[0.058, 0.011, COBRE],
		[0.056, 0.014, MARFIM],
		[0.054, 0.013, OURO],
		[0.052, 0.012, COBRE],
		[0.048, 0.016, JADE],
		[0.046, 0.016, MARFIM],
		[0.019, 0.016, JADE],
		[0.017, 0.016, MARFIM],
		[0.014, 0.016, JADE],
		[0.012, 0.019, COBRE],
		[0.009, 0.020, MARFIM],
		[0.004, 0.015, OURO],
		[0.002, 0.012, COBRE],
		[0.000, 0.009, ONIX]
	]:
		var borda := _perimetro(friso[0], friso[1])
		for i in 8:
			var j := (i + 1) % 8
			var normal := (borda[i] - anterior[i]).cross(anterior[j] - anterior[i]).normalized()
			var base := t.pontos.size()
			for p in [anterior[i], anterior[j], borda[i], borda[j]]:
				t.pontos.append(p)
				t.normais.append(normal)
				t.cores.append(friso[2])
			t.indices.append_array([base, base + 1, base + 2, base + 2, base + 1, base + 3])
		anterior = borda
	t.placa(Color.TRANSPARENT, Array(anterior))


func _marchetaria(t: Malha) -> void:
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			var canto := Vector3(sx * (MEIA_FOTO.x + 0.01), sy * (MEIA_FOTO.y + 0.01), 0.0168)
			var diagonal := Vector3(sx, sy, 0).normalized()
			var lado := Vector3(sx, -sy, 0).normalized()
			for d: int in [-1, 1]:
				var raiz := canto + lado * 0.017 * d
				var fim := raiz + lado * 0.013 * d
				t.placa(OURO, [raiz, fim, raiz + diagonal * 0.011])
				t.placa(OURO, [raiz, fim, raiz - diagonal * 0.011])
				var eixo := Vector3(0, -sy, 0) if d == 1 else Vector3(-sx, 0, 0)
				var p := canto + lado * 0.03 * d
				t.fio(MARFIM, [p, p + eixo * 0.075], 0.0011, 6)
			t.placa(
				OURO,
				[canto + diagonal * 0.013, canto + lado * 0.018, canto - diagonal * 0.013, canto - lado * 0.018]
			)
			t.placa(
				ONIX,
				[
					canto + diagonal * 0.010 + Vector3.BACK * 0.001,
					canto + lado * 0.014 + Vector3.BACK * 0.001,
					canto - diagonal * 0.010 + Vector3.BACK * 0.001,
					canto - lado * 0.014 + Vector3.BACK * 0.001
				]
			)
			t.oval(MARFIM, canto + Vector3.BACK * 0.002, Vector3(0.0056, 0.0056, 0.003), Vector3.ZERO, 12)


func _apoio(t: Malha) -> void:
	for sinal in [-1.0, 1.0]:
		var x: float = 0.193 * sinal
		t.molde(
			ONIX,
			[
				[0.005, 0.024, 0.021, 0.098, x],
				[0.008, 0.024, 0.021, 0.098, x],
				[0.009, 0.024, 0.021, 0.098, x, COBRE],
				[0.013, 0.024, 0.021, 0.098, x, MARFIM],
				[0.015, 0.021, 0.018, 0.098, x, OURO],
				[0.018, 0.017, 0.015, 0.098, x, COBRE],
				[0.022, 0.016, 0.014, 0.098, x],
				[0.028, 0.016, 0.014, 0.098, x],
				[0.031, 0.021, 0.017, 0.098, x, COBRE],
				[0.035, 0.021, 0.017, 0.098, x, OURO],
				[0.043, 0.019, 0.014, 0.098, x, COBRE]
			]
		)
		Forma.sombra(self, Vector3(x + 0.014, 0.006, 0.098), Vector2(0.167, 0.118), 1.0)
	var madeira := Forma.material("301a16", 0.06, 0.73)
	var suporte := Forma.caixa(self, Vector3(0, 0.161, -0.067), Vector3(0.12, 0.359, 0.019), madeira)
	suporte.rotation.x = 0.51
	Forma.sombra(self, Vector3(0.035, 0.006, 0.082), Vector2(0.91, 0.34), 0.74)


func montar() -> void:
	name = "Helena e filha"
	metal.shader = preload("res://materiais/relicario.gdshader")
	retrato.shader = preload("res://materiais/retrato.gdshader")
	retrato.set_shader_parameter("meia_foto", MEIA_FOTO)
	retrato.set_shader_parameter("pintura", preload("res://arte/helena.png"))
	var apoio := Malha.new()
	_apoio(apoio)
	apoio.costurar(self, metal)
	face = Forma.grupo(self, "Miniatura", Vector3(0, 0.337, 0.05))
	face.rotation.x = -0.157
	var quadro := Malha.new()
	_moldura(quadro)
	_marchetaria(quadro)
	quadro.costurar(face, retrato)
