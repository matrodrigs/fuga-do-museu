extends SceneTree

const ORIGEM := "def547a76b6e7d81ea7b1f3398cc8ddcebcc2723f71b480d3b2833252cd6893a"
const DESTINO := "res://personagens/gestos.res"
const DEDOS := ["index", "middle", "ring", "pinky", "thumb"]
const NOMES := ["Indicador", "Médio", "Anelar", "Mínimo", "Polegar"]
const MOVIMENTOS := ["Rest", "Stretch", "Flinch", "Halt", "Pinch"]


func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or FileAccess.get_sha256(args[0]) != ORIGEM:
		push_error("Use o arquivo hands.glb indicado em licencas/Recursos.txt.")
		quit(1)
		return
	var gltf := GLTFDocument.new()
	var dados := GLTFState.new()
	var resultado := gltf.append_from_file(args[0], dados)
	if resultado != OK:
		push_error(error_string(resultado))
		quit(1)
		return
	var cena := gltf.generate_scene(dados, 60.0, true, false)
	var player: AnimationPlayer = cena.find_children("*", "AnimationPlayer", true, false)[0]
	var biblioteca := AnimationLibrary.new()
	for nome in MOVIMENTOS:
		var original := player.get_animation(nome + "_r")
		var gesto := Animation.new()
		gesto.resource_scene_unique_id = nome
		gesto.length = original.length
		gesto.step = 1.0 / 60.0
		for i in DEDOS.size():
			for falange in 3:
				var osso := "root/Skeleton3D:%s_0%d_r" % [DEDOS[i], falange + 1]
				var canal := original.find_track(NodePath(osso), Animation.TYPE_ROTATION_3D)
				assert(canal != -1)
				var id := gesto.add_track(Animation.TYPE_ROTATION_3D)
				gesto.track_set_path(id, NodePath("Palma:" + NOMES[i] + str(falange)))
				for k in original.track_get_key_count(canal):
					var q: Quaternion = original.track_get_key_value(canal, k)
					var r := Quaternion(q.z, -q.x, -q.y, q.w).normalized()
					gesto.rotation_track_insert_key(id, original.track_get_key_time(canal, k), r)
		biblioteca.add_animation(nome, gesto)
	cena.free()
	resultado = ResourceSaver.save(biblioteca, DESTINO, ResourceSaver.FLAG_COMPRESS)
	print(biblioteca.get_animation_list(), " · ", error_string(resultado))
	quit(0 if resultado == OK else 1)
