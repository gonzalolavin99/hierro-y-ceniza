extends Node
## Fotos de revisión de un personaje (skill revisar-personajes): cámaras fijas, sin perspectiva, a la misma escala y con los
## pies en la misma línea. Con textura, en gris mate y en malla; y en reposo, andando y en un golpe.
## Ejecutar (necesita pantalla): WHO=kael OUT=/carpeta TAG=antes_ [OLD=1] [LINE=1] Godot --path game res://tests/character_sheet.tscn
## OLD=1 usa el cuerpo anterior (SculptedBody apagado). También escribe <TAG><quien>.json con las medidas, y con GLB=1 el modelo.

const TALL: float = 2.0  # Metros que caben en la foto.
const VIEWS: Dictionary = {"frente": Vector3(0, 0, -5), "tres": Vector3(3.2, 0, -3.84), "perfil": Vector3(5, 0, 0), "espalda": Vector3(0, 0, 5)}

const POSES: Dictionary = {
	"paso": {"down": 0.04, "LeftArm": [-28, 0, -78], "RightArm": [22, 0, 78], "LeftForeArm": [0, -25, 0], "RightForeArm": [0, 45, 0], "LeftUpLeg": [26, 0, 0], "LeftLeg": [18, 0, 0], "RightUpLeg": [-32, 0, 0], "RightLeg": [14, 0, 0], "Spine1": [4, 8, 0]},
	"guardia": {"down": 0.16, "Hips": [0, -28, 0], "Spine1": [10, 0, 0], "RightArm": [0, 62, 38], "RightForeArm": [0, 70, 0], "LeftArm": [0, -70, -40], "LeftForeArm": [0, -60, 0], "LeftUpLeg": [-52, 0, 8], "LeftLeg": [58, 0, 0], "RightUpLeg": [8, 0, -14], "RightLeg": [40, 0, 0], "Neck": [0, 18, 0]},
	"rodilla": {"down": 0.42, "LeftArm": [-20, 0, -70], "RightArm": [-35, 0, 66], "RightForeArm": [0, 50, 0], "LeftUpLeg": [-88, 0, 0], "LeftLeg": [92, 0, 0], "RightUpLeg": [2, 0, 0], "RightLeg": [88, 0, 0], "Spine": [12, 0, 0]}}

var _out: String = OS.get_environment("OUT")
var _tag: String = OS.get_environment("TAG")
var _camera := Camera3D.new()


func _ready() -> void:
	SaveGame.path = "user://zz_sheet.json"
	DebugOverlay.hide()
	if ResourceLoader.exists("res://scenes/characters/sculpted_body.gd"):
		load("res://scenes/characters/sculpted_body.gd").set("enabled", OS.get_environment("OLD") == "")
	_studio()
	if OS.get_environment("DETAIL") != "":
		for who: String in OS.get_environment("WHO").split(","):
			await _detail(who)
	elif OS.get_environment("LINE") != "":
		await _line(OS.get_environment("WHO").split(","))
	else:
		for who: String in OS.get_environment("WHO").split(","):
			await _sheet(who)
	print("ZZ fin")
	get_tree().quit()


func _studio() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("b4b2ac")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("c4ccd6")
	world.environment.ambient_light_energy = 0.7
	world.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("fff0dc")
	add_child(sun)
	sun.name = "Sun"
	add_child(_camera)
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.size = TALL
	_camera.make_current()


## De cerca: el puño con el arma, la mano suelta, los pies, los hombros y la espalda. Con DETAIL=1.
func _detail(who: String) -> void:
	for armed: bool in [true, false]:
		var body := load("res://scenes/characters/mannequin.tscn").instantiate() as Mannequin
		body.outfit = StringName(who)
		body.weapon = Mannequin.Weapon.SWORD if armed else Mannequin.Weapon.NONE
		body.ribbon = who == "kael"
		add_child(body)
		if not armed:
			body.at_ease(&"calm")
		await get_tree().create_timer(0.8).timeout
		var hand: Vector3 = body.bone_attachment(Bones.name(&"RightHand" if armed else &"LeftHand")).global_position
		await get_tree().process_frame
		hand = body.bone_attachment(Bones.name(&"RightHand" if armed else &"LeftHand")).global_position
		_camera.size = 0.42
		var side: float = signf(hand.x)
		for shot: Array in [["fuera", Vector3(side * 4, 0.6, 1.2)], ["delante", Vector3(side * 0.8, 0.6, 4)], ["dentro", Vector3(-side * 3.0, 0.3, 3)]]:
			await _aim(hand + shot[1], hand + Vector3.DOWN * 0.06, "%s_d_%s_%s" % [who, "puno" if armed else "mano", shot[0]])
		if not armed:
			_camera.size = 0.6
			for shot: Array in [["frente", Vector3(0, 0.5, 4)], ["tres", Vector3(-3, 1.0, 3)], ["perfil", Vector3(-4, 0.4, 0)], ["atras", Vector3(2, 0.8, -4)]]:
				await _aim(Vector3(0, 0.2, 0) + shot[1], Vector3(0, 0.2, 0.05), "%s_d_pies_%s" % [who, shot[0]])
			_camera.size = 0.75
			for shot: Array in [["frente", Vector3(0, 0.2, 4)], ["tres", Vector3(-2.6, 0.8, 3)], ["perfil", Vector3(-4, 0.2, 0)], ["atras", Vector3(2.4, 0.9, -3)]]:
				await _aim(Vector3(0, 1.36, 0) + shot[1], Vector3(0, 1.36, 0), "%s_d_hombros_%s" % [who, shot[0]])
			_camera.size = 0.42
			for shot: Array in [["izquierda", Vector3(-4, 0, 0)], ["cuarto", Vector3(-3, 0.3, 3)], ["nuca", Vector3(-2.5, 0.2, -3)]]:
				await _aim(Vector3(0, 1.68, 0) + shot[1], Vector3(0, 1.66, 0.02), "%s_d_cabeza_%s" % [who, shot[0]])
		body.queue_free()
	_camera.size = TALL


func _aim(from: Vector3, to: Vector3, file: String) -> void:
	_camera.look_at_from_position(from, to)
	(get_node("Sun") as Node3D).global_basis = _camera.global_basis * Basis.from_euler(Vector3(-0.6, 0.65, 0))
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [_out, _tag, file])


## Todos en fila, a la misma escala y pisando la misma línea: en gris y con textura, de frente y de perfil. Con LINE=1.
func _line(all: PackedStringArray) -> void:
	var row: Array[Mannequin] = []
	for i in all.size():
		var body := load("res://scenes/characters/mannequin.tscn").instantiate() as Mannequin
		body.outfit = StringName(all[i])
		body.weapon = Mannequin.Weapon.NONE
		add_child(body)
		body.position.x = (all.size() - 1) * 0.5 - i
		body.at_ease(&"calm")
		row.append(body)
	await get_tree().create_timer(0.8).timeout
	_camera.size = 2.6
	for i in row.size():
		_measure(row[i], all[i])
	for look: String in ["color", "gris"]:
		for body in row:
			_dress(body, look)
		for view: String in ["frente", "perfil"]:
			for body in row:
				body.rotation.y = 0.0 if view == "frente" else PI * 0.5
			await _shoot("frente", "fila_%s_%s" % [look, view], Vector3(0, 1.2, 0))


func _sheet(who: String) -> void:
	var body := load("res://scenes/characters/mannequin.tscn").instantiate() as Mannequin
	body.outfit = StringName(who)
	body.weapon = Mannequin.Weapon.NONE
	body.body_color = Color(0.37, 0.3, 0.24)
	add_child(body)
	body.at_ease(&"calm")
	await get_tree().create_timer(0.8).timeout
	_measure(body, who)
	if OS.get_environment("GLB") != "":
		_export(body, who)
	for look: String in ["color", "gris", "malla"]:
		_dress(body, look)
		for view: String in VIEWS:
			await _shoot(view, "%s_%s_%s" % [who, look, view])
	_dress(body, "color")
	var head: Vector3 = body.bone_attachment(Bones.name(&"Head")).global_position + Vector3.UP * 0.07
	_camera.size = 0.46
	for look: String in ["color", "gris"]:
		_dress(body, look)
		for view: String in VIEWS:
			await _shoot(view, "%s_cabeza_%s_%s" % [who, look, view], head)
	_camera.size = TALL
	_dress(body, "color")
	for move: Array in [["slash_a", 0.5], ["kneel", 0.8], ["block_hold", 0.5]]:
		body.play_action(StringName(move[0]), 0.0, 1.0, 0.0)
		await get_tree().create_timer(move[1]).timeout
		await _shoot("tres", "%s_%s" % [who, move[0]])
	for pose: String in POSES:
		_pose(body, POSES[pose])
		for view: String in ["tres", "perfil", "espalda"]:
			await _shoot(view, "%s_%s_%s" % [who, pose, view])
	body.queue_free()


## Dobla el esqueleto a mano (grados sobre los ejes del cuerpo, desde el reposo de brazos en cruz): sirve sin las animaciones de Mixamo.
func _pose(body: Mannequin, pose: Dictionary) -> void:
	for tree in body.find_children("*", "AnimationTree", true, false):
		(tree as AnimationTree).active = false
	var skeleton := body.get_node("YBot/Skeleton3D") as Skeleton3D
	for modifier in skeleton.find_children("*", "SkeletonModifier3D", true, false):
		(modifier as SkeletonModifier3D).active = false
	body.set_process(false)
	skeleton.reset_bone_poses()
	skeleton.set_bone_pose_position(skeleton.find_bone(Bones.name(&"Hips")), skeleton.get_bone_rest(skeleton.find_bone(Bones.name(&"Hips"))).origin + Vector3.DOWN * float(pose.get("down", 0.0)))
	for bone: String in pose:
		if bone == "down":
			continue
		var b: int = skeleton.find_bone(Bones.name(StringName(bone)))
		var turn := Quaternion.from_euler(Vector3(pose[bone][0], pose[bone][1], pose[bone][2]) * PI / 180.0)
		var rest: Quaternion = skeleton.get_bone_global_rest(b).basis.get_rotation_quaternion()
		skeleton.set_bone_pose_rotation(b, skeleton.get_bone_rest(b).basis.get_rotation_quaternion() * (rest.inverse() * turn * rest))


func _dress(body: Mannequin, look: String) -> void:
	get_viewport().debug_draw = Viewport.DEBUG_DRAW_WIREFRAME if look == "malla" else Viewport.DEBUG_DRAW_DISABLED
	var grey := StandardMaterial3D.new()
	grey.albedo_color = Color(0.62, 0.62, 0.62)
	grey.roughness = 1.0
	grey.cull_mode = BaseMaterial3D.CULL_DISABLED
	for node in body.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if look == "gris" and not mesh.has_meta("own"):
			mesh.set_meta("own", mesh.material_override if mesh.material_override else false)
			mesh.material_override = grey
		elif look != "gris" and mesh.has_meta("own"):
			mesh.material_override = mesh.get_meta("own") if mesh.get_meta("own") else null
			mesh.remove_meta("own")


func _shoot(view: String, file: String, at := Vector3(0, TALL * 0.48, 0)) -> void:
	_camera.look_at_from_position(at + VIEWS[view], at)
	(get_node("Sun") as Node3D).global_basis = _camera.global_basis * Basis.from_euler(Vector3(-0.6, 0.65, 0))
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [_out, _tag, file])


## Medidas en metros, en la postura de reposo del esqueleto. Los anchos salen de cortes de la malla del cuerpo (sin Outfit),
## solo con los puntos que cuelgan de los huesos que toca.
func _measure(body: Mannequin, who: String) -> void:
	var skeleton := body.get_node("YBot/Skeleton3D") as Skeleton3D
	var mesh: ArrayMesh = null
	for child in skeleton.get_children():
		if child.is_in_group("bodies"):
			mesh = (child as MeshInstance3D).mesh
	var points := PackedVector3Array()
	var owners: Array[String] = []
	var triangles: int = 0
	for s in mesh.get_surface_count():
		var arrays: Array = mesh.surface_get_arrays(s)
		var many: int = (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if arrays[Mesh.ARRAY_INDEX] else (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		triangles += many / 3
		for i in (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
			points.append(arrays[Mesh.ARRAY_VERTEX][i])
			var best: int = 0
			for k in 4:
				if arrays[Mesh.ARRAY_WEIGHTS][i * 4 + k] > arrays[Mesh.ARRAY_WEIGHTS][i * 4 + best]:
					best = k
			owners.append(Bones.common(skeleton.get_bone_name(arrays[Mesh.ARRAY_BONES][i * 4 + best])))
	var bone := func(n: StringName) -> Vector3: return skeleton.get_bone_global_rest(skeleton.find_bone(Bones.name(n))).origin
	var cut := func(y: float, tall: float, of: Array, axis: int) -> float:
		var low: float = INF
		var high: float = -INF
		for i in points.size():
			if absf(points[i].y - y) < tall and owners[i] in of:
				low = minf(low, points[i][axis])
				high = maxf(high, points[i][axis])
		return snappedf(high - low, 0.001)
	var top: float = 0.0
	var chin: float = INF
	for i in points.size():
		top = maxf(top, points[i].y)
		if owners[i] == "Head" and points[i].z > 0.07:
			chin = minf(chin, points[i].y)
	var trunk: Array = ["Hips", "Spine", "Spine1", "Spine2"]
	var spine2: float = bone.call(&"Spine2").y
	var data: Dictionary = {"triangulos": triangles, "alto": snappedf(top, 0.001), "cabeza": snappedf(top - chin, 0.001), "alto_entre_cabeza": snappedf(top / (top - chin), 0.01),
		"cabeza_ancho": cut.call(bone.call(&"Head").y + 0.1, 0.05, ["Head"], 0), "cabeza_fondo": cut.call(bone.call(&"Head").y + 0.1, 0.05, ["Head"], 2),
		"pecho_ancho": cut.call(spine2 + 0.02, 0.05, trunk, 0), "pecho_fondo": cut.call(spine2 + 0.02, 0.05, trunk, 2),
		"cintura_ancho": cut.call(bone.call(&"Spine").y, 0.04, trunk, 0), "cintura_fondo": cut.call(bone.call(&"Spine").y, 0.04, trunk, 2),
		"muslo_fondo": cut.call(lerpf(bone.call(&"LeftUpLeg").y, bone.call(&"LeftLeg").y, 0.55), 0.05, ["LeftUpLeg"], 2),
		"gemelo_fondo": cut.call(lerpf(bone.call(&"LeftLeg").y, bone.call(&"LeftFoot").y, 0.35), 0.05, ["LeftLeg"], 2),
		"hombro_a_hombro_hueso": snappedf(bone.call(&"LeftArm").x - bone.call(&"RightArm").x, 0.001), "codo_a_muneca": snappedf(bone.call(&"LeftForeArm").distance_to(bone.call(&"LeftHand")), 0.001),
		"cadera_a_rodilla": snappedf(bone.call(&"LeftUpLeg").distance_to(bone.call(&"LeftLeg")), 0.001), "rodilla_a_tobillo": snappedf(bone.call(&"LeftLeg").distance_to(bone.call(&"LeftFoot")), 0.001)}
	print("ZZ ", who, " ", data)
	FileAccess.open("%s/%s%s.json" % [_out, _tag, who], FileAccess.WRITE).store_string(JSON.stringify(data, "\t"))


## Guarda el cuerpo cosido como .glb, para poder abrirlo en cualquier programa de 3D.
func _export(body: Mannequin, who: String) -> void:
	for child in body.get_node("YBot/Skeleton3D").get_children():
		if child.is_in_group("bodies"):
			var stage := Node3D.new()
			var copy := MeshInstance3D.new()
			copy.name = who
			copy.mesh = (child as MeshInstance3D).mesh
			stage.add_child(copy)
			copy.owner = stage
			var document := GLTFDocument.new()
			var state := GLTFState.new()
			document.append_from_scene(stage, state)
			print("ZZ glb ", document.write_to_filesystem(state, "%s/%s%s.glb" % [_out, _tag, who]))
			stage.free()
