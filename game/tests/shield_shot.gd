extends Node
## Herramienta: el soldado con escudo peleando de verdad (animaciones del juego), en tira de fotos. Necesita ventana.
## OUT=<carpeta> [WHO=shield_guard] [PATTERN=...] Godot --path game res://tests/shield_shot.tscn

func _ready() -> void:
	DebugOverlay.hide()
	SaveGame.path = "user://zz_shield.json"
	get_window().size = Vector2i(1280, 720)
	var who: String = OS.get_environment("WHO") if OS.has_environment("WHO") else "shield_guard"
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	var player := get_tree().get_first_node_in_group("player") as Player
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		node.queue_free()
	await get_tree().create_timer(0.3).timeout
	var enemy := load("res://scenes/enemies/%s.tscn" % who).instantiate() as Enemy
	add_child(enemy)
	enemy.global_position = player.global_position + Vector3(0, 0, -3.0)
	enemy.mind.predictable = true
	var camera := Camera3D.new()
	camera.fov = 40.0
	add_child(camera)
	await get_tree().create_timer(0.6).timeout
	var shots: Array[Image] = []
	for pattern: StringName in [&"shield_combo", &"shield_cut", &"shield_bash", &"thrust"] if who == "shield_guard" else enemy.moveset:
		enemy.state_machine.transition_to(&"Attack", {"pattern": pattern})
		for i: int in 6:
			await get_tree().create_timer(0.22).timeout
			var front: Vector3 = -enemy.body.global_basis.z.normalized()
			camera.look_at_from_position(enemy.global_position + front.rotated(Vector3.UP, 0.75) * 4.0 + Vector3.UP * 1.5, enemy.global_position + Vector3.UP * 0.95)
			camera.make_current()
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var image: Image = get_viewport().get_texture().get_image()
			image = image.get_region(Rect2i(340, 0, 600, 720))
			image.resize(300, 360)
			image.convert(Image.FORMAT_RGB8)
			shots.append(image)
	var sheet := Image.create(1800, 360 * int(ceil(shots.size() / 6.0)), false, Image.FORMAT_RGB8)
	for i: int in shots.size():
		sheet.blit_rect(shots[i], Rect2i(0, 0, 300, 360), Vector2i(i % 6 * 300, i / 6 * 360))
	sheet.save_jpg(OS.get_environment("OUT").path_join("%s_golpes.jpg" % who), 0.92)
	get_tree().quit()
