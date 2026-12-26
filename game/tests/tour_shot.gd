extends Node
## Herramienta: fotos de cada zona de un nivel (las de perf_probe), con la cámara del juego, mirando adelante y atrás.
## OUT=<carpeta> Godot --path game res://tests/tour_shot.tscn -- iron_pass   (necesita ventana)
## Con AT="x,y,z,grados;…", solo esos sitios (una foto de cada uno).

const Probe := preload("res://tests/perf_probe.gd")


func _ready() -> void:
	DebugOverlay.hide()
	var level: String = OS.get_cmdline_user_args()[0]
	var out: String = OS.get_environment("OUT")
	SaveGame.path = "user://save_tour_shot.json"
	get_window().size = Vector2i(1280, 720)
	add_child(load("res://scenes/levels/%s.tscn" % level).instantiate())
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
	await get_tree().create_timer(1.5).timeout
	var player := get_tree().get_first_node_in_group("player") as Player
	var number: int = 0
	if OS.get_environment("AT") != "":
		for spot: String in OS.get_environment("AT").split(";"):
			var v: PackedFloat64Array = spot.split_floats(",")
			number += 1
			player.set_spawn(Probe.floor_near(self, Vector3(v[0], v[1], v[2])), v[3])
			player.respawn()
			await get_tree().create_timer(1.6).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg(out.path_join("%s_x%d.jpg" % [level, number]), 0.9)
		get_tree().quit()
		return
	for zone: Array in Probe.ZONES[level]:
		number += 1
		for turn: float in [0.0, 180.0]:
			player.set_spawn(Probe.floor_near(self, zone[1]), zone[2] + turn)
			player.respawn()
			await get_tree().create_timer(1.6).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg(out.path_join("%s_%d%s.jpg" % [level, number, "a" if turn == 0.0 else "b"]), 0.9)
	get_tree().quit()
