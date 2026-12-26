extends Node
## Herramienta: lo que cuesta dibujar a Frank. Lo quita y lo pone varias veces en el mismo sitio y compara (así da igual que la
## tarjeta se vaya calentando). Con ventana: Godot --path game res://tests/frank_cost.tscn


func _ready() -> void:
	SaveGame.path = "user://save_frank_cost.json"
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	add_child(load("res://scenes/levels/iron_pass.tscn").instantiate())
	var player := get_tree().get_first_node_in_group("player") as Player
	await get_tree().create_timer(2.0).timeout
	Story.mark_heard(StoryMarks.FRANK_MET)
	player.frank.sync_with_story()
	var total: Array[float] = [0.0, 0.0]
	var draws: Array[int] = [0, 0]
	for i in 16:
		var on: int = i % 2
		player.frank.visible = on == 1
		await get_tree().create_timer(0.3).timeout
		var from: int = Time.get_ticks_usec()
		var frames: int = 0
		while Time.get_ticks_usec() - from < 1500000:
			await get_tree().process_frame
			frames += 1
		total[on] += (Time.get_ticks_usec() - from) / 1000.0 / frames / 8.0
		draws[on] = int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	print("COSTE sin Frank %.2f ms, con Frank %.2f ms: %.2f ms (triángulos %d -> %d)" % [total[0], total[1], total[1] - total[0], draws[0], draws[1]])
	get_tree().quit()
