extends Skeleton3D

const APOIO := 0.126
const SALTO := 0.0645
const BASE := Vector3(0.0, -0.09, -APOIO)


func _init():
	add_bone("Calcanhar")
	add_bone("Ponta")
	add_bone("Tornozelo")
	set_bone_rest(1, Transform3D(Basis.IDENTITY, BASE))
	reset_bone_poses()


func calcar(modelo: MeshInstance3D):
	modelo.skeleton = NodePath("..")
	modelo.skin = create_skin_from_rest_transforms()
	modelo.custom_aabb = AABB(Vector3(-0.1, -0.14, -0.25), Vector3(0.2, 0.42, 0.4))


func pisar(ponta: float, altura: float) -> float:
	var flexao := clampf(ponta, 0.0, 0.81) * (1.0 - smoothstep(0.0, 0.149, altura))
	set_bone_pose_rotation(1, Quaternion(Vector3.RIGHT, flexao))
	return sola(ponta, flexao)


static func sola(ponta: float, flexao: float) -> float:
	if ponta < 0.0:
		return 0.09 * cos(ponta) - SALTO * sin(ponta)
	var s := sin(ponta - flexao)
	var c := cos(ponta - flexao)
	var meio := maxf(0.019 * s, 0.046 * s - 0.001 * c)
	var frente := maxf(0.063 * s - 0.004 * c, 0.075 * s - 0.008 * c)
	return 0.09 * cos(ponta) + APOIO * sin(ponta) + maxf(maxf(meio, frente), 0.081 * s - 0.011 * c)


func alinhar(canela: Basis):
	var local := basis.inverse() * canela.orthonormalized()
	set_bone_pose_rotation(2, local.get_rotation_quaternion())
