extends RefCounted

const Articulacao = preload("res://personagens/articulacao.gd")
const DUARTE = preload("res://personagens/duarte.res")
const VIEIRA = preload("res://personagens/vieira.res")

const BOLSA := Vector3(0.135, 0.104, -0.073)
const SUPORTE := Transform3D(Basis(Vector3.UP, -1.016) * Basis(Vector3.RIGHT, 0.211), BOLSA)
const DOBRADICA := Vector3(0.0, -0.052, -0.001)
const CABO := Vector3(0.024, -0.043, -0.081)
const RAIO := 0.020
const LENTE := 0.180

var modelo: Resource
var tecido: ShaderMaterial
var rosto := ShaderMaterial.new()
var farda: bool
var bolsa: Skeleton3D
var coluna: Node3D
var cabelo: MeshInstance3D
var chapeu: MeshInstance3D
var inercia := Vector3.ZERO
var instante := -INF


func _init(policial: bool, material: ShaderMaterial):
	farda = policial
	modelo = VIEIRA if policial else DUARTE
	tecido = material
	tecido.set_shader_parameter("farda", policial)
	rosto.shader = preload("res://materiais/pele.gdshader")
	rosto.set_shader_parameter("farda", farda)
	rosto.set_shader_parameter("orientacao", -1.0 if farda else 1.0)


func vestir(pai: Node3D, chave: StringName) -> MeshInstance3D:
	var peca := MeshInstance3D.new()
	peca.name = chave
	peca.mesh = modelo.get_meta(chave)
	peca.material_override = rosto if chave == &"Rosto" else tecido
	peca.extra_cull_margin = 0.2
	pai.add_child(peca)
	return peca


func cabeca(no: Node3D):
	vestir(no, &"Rosto")
	cabelo = vestir(no, &"Cabelo")
	chapeu = vestir(no, &"Chapeu")
	vestir(no, &"Orelhas")


func acompanhar(t: float, impulso: float, giro: float, ritmo: float) -> void:
	var dt := absf(t - instante)
	instante = t
	var gesto := Vector3(impulso, clampf(giro, -1.0, 1.0), ritmo)
	inercia = gesto if dt > 0.25 else inercia.lerp(gesto, 1.0 - exp(-dt * 11.0))
	tecido.set_shader_parameter("inercia", inercia)
	var freio := inercia.z - ritmo
	var oscilacao := Vector3(0.038 * freio, -0.031 * inercia.y, 0.027 * inercia.x)
	var apoio := Vector3(0.0, 0.196, 0.0)
	cabelo.rotation = oscilacao
	cabelo.position = apoio - cabelo.basis * apoio
	chapeu.rotation = oscilacao * (0.23 if farda else 0.45)
	chapeu.position = apoio - chapeu.basis * apoio
	if bolsa:
		var balanco := Vector3(0.10 * freio, -0.046 * inercia.y, -0.092 * inercia.x)
		bolsa.basis = SUPORTE.basis * Basis.from_euler(balanco)


func tronco(busto: Node3D):
	coluna = busto
	vestir(busto, &"Paleto")
	vestir(busto, &"Pescoco")
	vestir(busto, &"Cinto")
	if not farda:
		bolsa = Skeleton3D.new()
		bolsa.name = "Bolsa"
		bolsa.transform = SUPORTE
		busto.add_child(bolsa)
		bolsa.add_bone("Estojo")
		bolsa.add_bone("Fecho")
		bolsa.set_bone_rest(1, Transform3D(Basis.IDENTITY, DOBRADICA))
		bolsa.reset_bone_poses()
		var estojo := vestir(bolsa, &"Bolsa")
		estojo.skeleton = NodePath("..")
		estojo.skin = bolsa.create_skin_from_rest_transforms()


func abrir(peso: float) -> Vector3:
	var giro := Quaternion(Vector3.RIGHT, -0.877 * peso)
	bolsa.set_bone_pose_rotation(1, giro)
	return DOBRADICA + giro * (Vector3(-0.0063, 0.08725, -0.0048) - DOBRADICA)


func manga(braco: Node3D, antebraco: Node3D, i: int) -> Articulacao:
	var cotovelo := Articulacao.new()
	cotovelo.vestir(braco, braco, antebraco, modelo.get_meta("Manga%d" % i), tecido, 0.308)
	return cotovelo


func perna(pai: Node3D, coxa: Node3D, canela: Node3D, cintura: Node3D, i: int, largura: float) -> Articulacao:
	var joelho := Articulacao.new()
	var lateral := largura * (2.0 * i - 1.0)
	joelho.coluna = coluna
	joelho.vestir(pai, coxa, canela, modelo.get_meta("Perna%d" % i), tecido, 0.45, cintura, lateral)
	return joelho
