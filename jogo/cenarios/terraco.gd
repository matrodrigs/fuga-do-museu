extends Node3D

const Forma = preload("res://geometria/formas.gd")
const ORIGEM := Vector3(0.0, 0.0, -40.0)
var ceu := ShaderMaterial.new()
var pedra := ShaderMaterial.new()
var noite := Forma.material("082227", 0.18, 0.71)
var jade := Forma.material("16423e", 0.3, 0.49)
var dourado := Forma.material("d79138", 0.53, 0.27, 0.133)
var latao := Forma.material("7a4629", 0.43, 0.36, 0.059)
var farol := Forma.material("ffde9d", 0.0, 0.36, 1.74)
var brilho := Forma.material("f9c266", 0.43, 0.24, 0.392)
var vidro := Forma.material("fb9d3b", 0.0, 0.29, 0.74)
var folhas := []
var fundo: Node3D


func montar():
	position = ORIGEM
	var luar := DirectionalLight3D.new()
	luar.rotation_degrees = Vector3(-24, 146, 0)
	luar.light_energy = 0.48
	luar.light_color = Color("a4e8ed")
	add_child(luar)
	name = "Terraço"
	var horizonte := QuadMesh.new()
	horizonte.size = Vector2(76.8, 43.2)
	ceu.shader = preload("res://materiais/baia.gdshader")
	ceu.set_shader_parameter("tela", preload("res://arte/guanabara.png"))
	fundo = Forma.modelo(self, horizonte, ceu, Vector3.ZERO)
	enquadrar_fundo(false)
	fundo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pedra.shader = preload("res://materiais/lajota.gdshader")
	var base := PlaneMesh.new()
	base.size = Vector2(19.0, 10.955)
	Forma.modelo(self, base, pedra, Vector3(0.0, 0.0, 2.5))
	Forma.caixa(self, Vector3(0.0, -0.18, 2.5), Vector3(18.96, 0.35, 10.955), noite)
	_grade()
	for s in [-1.0, 1.0]:
		_coluna(Vector3(4.93 * s, 0.0, -2.76), 0.396)
		_coluna(Vector3(4.93 * s, 0.0, 1.68), 0.458)
		_poste(Vector3(2.82 * s, 0.0, -2.7))
		_palmeira(Vector3(3.91 * s, 0.24, -2.36), s)
	Forma.luz(self, Vector3(-1.68, 2.91, 0.52), Color("ffb36b"), 1.3, 4.9)
	Forma.luz(self, Vector3(1.54, 2.68, -2.0), Color("ffc46c"), 1.5, 5.0)
	Forma.luz(self, Vector3(0.75, 1.34, 0.66), Color("75cedc"), 0.54, 3.27)
	Forma.agrupar(self)
	hide()


func _grade():
	var barra := Forma.grupo(self, "Balaustrada", Vector3(0.0, 0.0, -2.75))
	for p in [
		[0.096, 0.192, 0.39, noite],
		[0.203, 0.027, 0.4, dourado],
		[0.245, 0.055, 0.368, jade],
		[0.28, 0.016, 0.29, latao],
		[0.89, 0.047, 0.14, noite],
		[0.946, 0.082, 0.191, jade],
		[0.992, 0.021, 0.214, dourado]
	]:
		Forma.caixa(barra, Vector3.UP * p[0], Vector3(18.5, p[1], p[2]), p[3])
	for i in range(-8, 9):
		var x := i * 1.13
		var b := Forma.grupo(barra, "Leque", Vector3(x, 0.282, 0.0))
		Forma.caixa(b, Vector3(0.565, 0.31, 0), Vector3(0.044, 0.642, 0.061), noite)
		Forma.caixa(b, Vector3(0.565, 0.31, 0.029), Vector3(0.011, 0.63, 0.016), dourado)
		for j in range(-3, 4):
			var ponta := Vector3(0.152 * j, 0.605, 0.0)
			var inicio := Vector3(0.025 * j, 0.023, 0.0)
			Forma.haste(b, inicio, ponta, 0.013 if j % 3 else 0.021, latao if j % 3 else dourado)
			Forma.esfera(b, ponta + Vector3.DOWN * 0.083, 0.022, brilho)
		for lado in [-1.0, 1.0]:
			Forma.haste(b, Vector3(0.564 * lado, 0.12, 0.0), Vector3(0.0, 0.46, 0.0), 0.029, noite)
			Forma.haste(b, Vector3(0.564 * lado, 0.148, 0.013), Vector3(0.0, 0.488, 0.013), 0.008, dourado)
		Forma.caixa(b, Vector3(0.0, 0.18, 0.026), Vector3(0.15, 0.15, 0.027), dourado).rotation.z = 0.7854
		Forma.caixa(b, Vector3(0.0, 0.18, 0.047), Vector3(0.121, 0.121, 0.028), noite).rotation.z = 0.7854


func _coluna(p: Vector3, raio: float):
	var coluna := Forma.grupo(self, "Pórtico", p)
	for v in [
		[0.06, 1.47, 0.12, noite],
		[0.123, 1.43, 0.02, brilho],
		[0.227, 1.36, 0.209, jade],
		[0.351, 1.28, 0.061, latao],
		[0.414, 1.19, 0.058, dourado],
		[0.478, 1.13, 0.057, noite],
		[3.49, 1.0, 6.0, jade]
	]:
		Forma.disco(coluna, v[0], raio * v[1], v[2], v[3])
	for i in 24:
		var a := TAU * i / 24.0
		var friso := Vector3(sin(a) * raio, 3.51, cos(a) * raio)
		Forma.caixa(coluna, friso, Vector3(0.036, 6.0, 0.019), noite).rotation.y = a
	for y in [0.56, 0.604, 3.876, 3.924]:
		Forma.disco(coluna, y, raio * 1.032, 0.016, dourado)


func _poste(p: Vector3):
	var poste := Forma.grupo(self, "Lampião", p)
	for v in [
		[0.49, 0.34, 0.982, noite],
		[0.930, 0.365, 0.047, dourado],
		[0.993, 0.393, 0.103, jade],
		[1.056, 0.413, 0.031, brilho]
	]:
		Forma.caixa(poste, Vector3.UP * v[0], Vector3(v[1], v[2], v[1]), v[3])
	for v in [
		[1.09, 0.143, 0.045, latao],
		[1.145, 0.094, 0.072, noite],
		[1.18, 0.104, 0.014, dourado],
		[1.35, 0.046, 0.333, noite],
		[1.44, 0.059, 0.061, dourado],
		[1.508, 0.123, 0.082, jade],
		[1.566, 0.177, 0.032, latao],
		[1.596, 0.184, 0.025, dourado],
		[1.818, 0.124, 0.438, farol],
		[2.04, 0.19, 0.028, brilho],
		[2.082, 0.164, 0.061, noite],
		[2.131, 0.142, 0.046, latao],
		[2.182, 0.09, 0.061, dourado],
		[2.229, 0.033, 0.066, noite]
	]:
		Forma.disco(poste, v[0], v[1], v[2], v[3], 12)
	Forma.esfera(poste, Vector3.UP * 2.281, 0.042, brilho)
	for i in 8:
		var a := i * TAU / 8.0
		var r := Vector3(sin(a), 0, cos(a))
		Forma.caixa(poste, r * 0.141 + Vector3.UP * 1.82, Vector3(0.03, 0.46, 0.024), noite).rotation.y = a
		Forma.caixa(poste, r * 0.15 + Vector3.UP * 1.82, Vector3(0.008, 0.393, 0.011), dourado).rotation.y = a
		Forma.caixa(poste, r * 0.107 + Vector3.UP * 1.843, Vector3(0.085, 0.365, 0.051), vidro).rotation.y = (
			a + 0.19
		)
	Forma.halo(poste, Vector3(0.0, 1.827, 0.178), Vector2(1.23, 1.35), Color(1.0, 0.46, 0.086, 0.66))
	Forma.luz(self, p + Vector3.UP * 1.81, Color("ffac48"), 1.83, 2.47)


func _palmeira(p: Vector3, s: float):
	var vaso := Forma.grupo(self, "Palmeira", p)
	var cor := [Color("092424"), Color("1a4b38"), Color("0a3029"), Color("12453e")]
	for v in [
		[0.134, 0.338, 0.25, noite],
		[0.387, 0.377, 0.276, jade],
		[0.54, 0.418, 0.049, latao],
		[0.58, 0.42, 0.034, dourado]
	]:
		Forma.disco(vaso, v[0], v[1], v[2], v[3], 24)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		var a := i * 2.39
		var dir := Vector3(cos(a) * s, 0.0, sin(a))
		var vetor := dir.cross(Vector3.UP)
		var h := 1.44 + 0.47 * cos(i * 1.03)
		var r := 0.97 + 0.3 * sin(i * 2.13)
		for j in 18:
			var u := j / 18.0
			var v := (j + 1.0) / 18.0
			var ini := Vector3.UP * (h * sin(u * 2.05)) + dir * u * r
			var fim := Vector3.UP * (h * sin(v * 2.05)) + dir * v * r
			for k in [-1.0, 1.0]:
				var q: Vector3 = vetor * k * 0.14 * sin(pow(u, 0.7) * PI)
				var ponta: Vector3 = ini + q + 0.12 * dir - Vector3.UP * 0.086
				var borda: Vector3 = fim + q + 0.089 * dir - Vector3.UP * 0.06
				for pos in [ini, ponta, fim, fim, ponta, borda]:
					st.set_color(cor[i % 4])
					st.add_vertex(pos)
	st.generate_normals()
	var palha := Forma.modelo(vaso, st.commit(), m, Vector3.UP * 0.487)
	folhas.append(palha)


func enquadrar_fundo(fuga: bool, retrato := false):
	if retrato:
		fundo.position = Vector3(15.54, -3.93, -43.0)
		fundo.basis = Basis(Vector3.UP, -0.307) * Basis.from_scale(Vector3(-0.81, 0.81, 1.0))
	else:
		fundo.position = Vector3(-1.983, 0.641, -43.0) if fuga else Vector3(2.18, -0.927, -42.0)
		fundo.basis = Basis(Vector3.UP, -0.119 if fuga else 0.0)


func atualizar(t: float):
	ceu.set_shader_parameter("tempo", t)
	pedra.set_shader_parameter("instante", t)
	for i in folhas.size():
		folhas[i].rotation.z = 0.046 * sin(1.98 * t + float(i)) - 0.026 * cos(t * 3.1 + 0.3)
