extends Node
## Herramienta: los aldeanos que gesticulan (la madre que tapa los ojos a la niña y el que se hace visera), en reposo, a medias y
## con el gesto hecho. Necesita ventana. OUT=<carpeta> TAG=<antes_|ahora_> Godot --path game res://tests/gesture_shot.tscn

func _ready() -> void:
	DebugOverlay.hide()
	get_window().size = Vector2i(1500, 750)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("b4b2ac")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("c4ccd6")
	world.environment.ambient_light_energy = 0.7
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	add_child(sun)
	var mother := _villager(&"mother", Vector3(-0.75, 0, 0), 1.0, &"")
	var girl := _villager(&"", Vector3(-0.1, 0, 0.05), 0.7, &"")
	var man := _villager(&"road_man", Vector3(0.6, 0, 0), 1.0, &"gaze")
	mother.cover_eyes_of(girl)
	for one: Villager in [mother, girl, man]:
		one.set_physics_process(false)
		one.set_process(false)
	var camera := Camera3D.new()
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 1.35
	var sheet := Image.create(1500, 1500, false, Image.FORMAT_RGB8)
	var at: int = 0
	for view: Vector3 in [Vector3(0, 0.3, 5), Vector3(3.4, 0.8, 3.6)]:
		for amount: float in [0.0, 0.5, 1.0]:
			mother._hand_pos = mother._hand_rest.lerp(mother._cover_point(), amount)
			man._hand_pos = man._hand_rest.lerp(man._head.transform * Villager.SHADE_AT, amount)
			mother._place_arm()
			man._place_arm()
			camera.look_at_from_position(view + Vector3(0, 1.15, 0), Vector3(0, 1.15, 0))
			for step: int in 3:
				await RenderingServer.frame_post_draw
			var image: Image = get_viewport().get_texture().get_image()
			image.convert(Image.FORMAT_RGB8)
			image.resize(1000, 500)
			sheet.blit_rect(image, Rect2i(125, 0, 750, 500), Vector2i(at % 2 * 750, at / 2 * 500))
			at += 1
	sheet.save_jpg(OS.get_environment("OUT").path_join(OS.get_environment("TAG") + "gestos.jpg"), 0.92)
	get_tree().quit()


func _villager(event: StringName, at: Vector3, size: float, gesture: StringName) -> Villager:
	var made := Villager.new()
	made.event = event
	made.size = size
	made.gesture = gesture
	made.position = at
	add_child(made)
	return made
