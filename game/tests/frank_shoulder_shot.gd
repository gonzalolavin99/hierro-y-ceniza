extends Node
## Herramienta: los gestos de Frank en el hombro de Kael, en el nivel, junto a la madre y la niña.
## OUT=<carpeta> POSES=IDLE,GROOM Godot --path game res://tests/frank_shoulder_shot.tscn   (con ventana)


func _ready() -> void:
	SaveGame.path = "user://save_frank_shoulder.json"
	Story.mark_heard(StoryMarks.FRANK_MET)
	Story.mark_heard(StoryMarks.SCENE_PROLOGUE)
	add_child(load("res://scenes/levels/iron_pass.tscn").instantiate())
	var player := get_tree().get_first_node_in_group("player") as Player
	for group: StringName in [&"overheard", &"enemies", &"path_talks"]:
		for node in get_tree().get_nodes_in_group(group):
			node.queue_free()
	await get_tree().create_timer(1.0).timeout
	var mother: Villager
	for node in get_tree().get_nodes_in_group("villagers"):
		if (node as Villager).event == &"mother":
			mother = node
	player.global_position = mother.global_position + mother.global_basis.z * 2.4
	player.model.rotation.y = mother.global_rotation.y
	player.reset_physics_interpolation()
	player.frank.sync_with_story()
	player.frank.perch()
	player.frank.advisor._fidget_in = 1e9
	DebugOverlay.hide()
	var cam := Camera3D.new()
	cam.fov = 30.0
	add_child(cam)
	cam.make_current()
	await get_tree().create_timer(0.8).timeout
	for pose_name in OS.get_environment("POSES").split(","):
		player.frank.gesture(Frank.Pose[pose_name], 60.0)
		await get_tree().create_timer(0.9).timeout
		var at: Vector3 = player.frank.global_position + Vector3.UP * 0.16
		var ahead: Vector3 = -player.model.global_basis.z
		cam.global_position = at + ahead * 1.25 - player.model.global_basis.x * 0.3 + Vector3.UP * 0.12
		cam.look_at(at + player.model.global_basis.x * 0.12)
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(OS.get_environment("OUT").path_join("%s_hombro.jpg" % pose_name.to_lower()), 0.93)
	player.frank.gesture(Frank.Pose.PEEK, 60.0)  # De lejos, con la madre delante, como se ve jugando.
	cam.fov = 50.0
	cam.global_position = player.global_position - (-player.model.global_basis.z) * 2.6 + Vector3.UP * 2.0 - player.model.global_basis.x * 0.9
	cam.look_at(mother.global_position + Vector3.UP * 1.2)
	await get_tree().create_timer(1.4).timeout
	get_viewport().get_texture().get_image().save_jpg(OS.get_environment("OUT").path_join("madre_hombro.jpg"), 0.93)
	get_tree().quit()
