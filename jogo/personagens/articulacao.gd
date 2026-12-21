extends Skeleton3D

var inicio: Node3D
var fim: Node3D
var cintura: Node3D
var coluna: Node3D


func vestir(
	pai: Node3D,
	a: Node3D,
	b: Node3D,
	peca: ArrayMesh,
	material: ShaderMaterial,
	centro: float,
	bacia: Node3D = null,
	lateral := 0.0
):
	pai.add_child(self)
	inicio = a
	fim = b
	cintura = bacia
	for osso in ["Raiz", "Dobra", "Ponta"]:
		add_bone(osso)
	if cintura:
		add_bone("Cintura")
	add_bone("DobraInterna")
	if coluna:
		add_bone("Coluna")
	for i in range(1, get_bone_count()):
		var p := Vector3.LEFT * lateral if (i == 3 or i == 5) and cintura else Vector3.DOWN * centro
		set_bone_rest(i, Transform3D(Basis.IDENTITY, p))
	reset_bone_poses()
	var modelo := MeshInstance3D.new()
	modelo.mesh = peca
	modelo.material_override = material
	add_child(modelo)
	modelo.skeleton = NodePath("..")
	modelo.skin = create_skin_from_rest_transforms()
	modelo.custom_aabb = AABB(Vector3(-1.0, -0.7, -1.4), Vector3(2.0, 3.0, 2.8))


func mover():
	var qa := Quaternion.IDENTITY
	if inicio != get_parent():
		var a := inicio.transform
		qa = a.basis.orthonormalized().get_rotation_quaternion()
		set_bone_pose_position(0, a.origin)
		set_bone_pose_rotation(0, qa)
		set_bone_pose_scale(0, a.basis.get_scale())
	var b := fim.transform
	var qb := b.basis.orthonormalized().get_rotation_quaternion()
	var meio := qa.slerp(qb, 0.50)
	var angulo := qa.angle_to(qb)
	var flexao := smoothstep(0.15, 2.38, angulo)
	set_bone_pose_position(1, b.origin + meio * (Vector3.FORWARD * (0.0038 if cintura else -0.0034) * flexao))
	set_bone_pose_rotation(1, meio)
	set_bone_pose_scale(1, Vector3(1.0 + flexao * 0.036, 1.0 - flexao * 0.08, 1.0 - flexao * 0.018))
	var fundo := 4 if cintura else 3
	var espessura := 0.057 if cintura else -0.049
	var curva := 1.0 / maxf(0.416, cos(0.5 * angulo)) - 1.0
	var correcao := Vector3.BACK * espessura * (0.88 * curva + 0.114 * flexao)
	set_bone_pose_position(fundo, b.origin + meio * correcao)
	set_bone_pose_rotation(fundo, meio)
	set_bone_pose_scale(fundo, Vector3(1.0 + flexao * 0.038, 1.0 - flexao * 0.81, 1.0))
	set_bone_pose_position(2, b.origin)
	set_bone_pose_rotation(2, qb)
	set_bone_pose_scale(2, b.basis.get_scale())
	if cintura:
		var quadril := (cintura.get_parent() as Node3D).transform
		set_bone_pose(3, quadril * cintura.transform)
		set_bone_pose(5, quadril * coluna.transform)
