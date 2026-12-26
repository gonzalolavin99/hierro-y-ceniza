extends Node
## Herramienta: Frank durmiéndose junto al fuego. OUT=<carpeta> Godot --path game res://tests/frank_sleep_shot.tscn   (con ventana)


func _ready() -> void:
	SaveGame.path = "user://save_frank_sleep.json"
	Story.mark_heard(StoryMarks.FRANK_MET)
	add_child(load("res://scenes/levels/high_mountain.tscn").instantiate())
	var player := get_tree().get_first_node_in_group("player") as Player
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
	await get_tree().create_timer(1.0).timeout
	var fire := get_tree().root.find_children("*", "Campfire", true, false)[0] as Node3D
	player.global_position = fire.global_position + Vector3(1.6, 0.3, 0.6)
	player.model.rotation.y = atan2(1.6, 0.6)
	player.frank.sync_with_story()
	player.frank.perch()
	await get_tree().create_timer(0.8).timeout
	DebugOverlay.hide()
	player.state_machine.transition_to(&"Rest", {"fire": fire})
	await get_tree().create_timer(4.2).timeout
	Camps.level_menu.hide()
	player.frank.curl_up()
	await get_tree().create_timer(1.8).timeout
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 40.0
	cam.make_current()
	var at: Vector3 = player.frank.global_position + Vector3.UP * 0.08
	var number: int = 0
	for from: Vector3 in [Vector3(0.0, 0.75, 0.75), Vector3(0.8, 0.45, 0.0), Vector3(-0.8, 0.45, 0.0), Vector3(-1.9, 1.3, 1.9)]:
		cam.global_position = at + from
		cam.look_at(at)
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		number += 1
		get_viewport().get_texture().get_image().save_jpg(OS.get_environment("OUT").path_join("frank_%d.jpg" % number), 0.92)
	get_tree().quit()
