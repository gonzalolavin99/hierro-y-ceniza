extends Node
## Herramienta: los aldeanos de un `guise`, uno por cara de FolkBody.WHO, de cuerpo entero y de cerca. Necesita ventana.
## GUISE=woman OUT=<carpeta> Godot --path game res://tests/folk_shot.tscn

const ROBES: Array[Color] = [StylePalette.EARTH, StylePalette.SLATE, StylePalette.LEATHER, StylePalette.ASH]

var _camera := Camera3D.new()


func _ready() -> void:
	DebugOverlay.hide()
	var out: String = OS.get_environment("OUT")
	var guise := StringName(OS.get_environment("GUISE"))
	get_window().size = Vector2i(1600, 900)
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
	sun.rotation_degrees = Vector3(-35, 150, 0)
	add_child(sun)
	add_child(_camera)
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var count: int = FolkBody.WHO[guise].size()
	var people: Array[Node3D] = []
	for i: int in count:
		var person := Node3D.new()
		var body := MeshInstance3D.new()
		body.mesh = FolkBody.body(guise, ROBES[i % ROBES.size()], [-1.0, 1.0], 1.0, 0.0, i)
		var head := MeshInstance3D.new()
		head.mesh = FolkBody.head(guise, ROBES[i % ROBES.size()], 1.0, i)
		head.position.y = FolkBody.HEAD
		person.add_child(body)
		person.add_child(head)
		person.position.x = (count - 1) * 0.45 - i * 0.9
		add_child(person)
		people.append(person)
	for view: Array in [["frente", 180.0], ["tres", 145.0], ["perfil", 90.0], ["espalda", 0.0]]:
		for person: Node3D in people:
			person.rotation_degrees.y = view[1]
		for shot: Array in [["cuerpo", 2.05, 0.95], ["cara", 0.9 * count * 9.0 / 16.0, 1.6]]:
			_camera.size = shot[1]
			_camera.look_at_from_position(Vector3(0, shot[2], -5), Vector3(0, shot[2], 0))
			if shot[0] == "cara":  # Juntas, para que las caras llenen la foto.
				_camera.size = 0.5
				for i: int in count:
					people[i].position.x = ((count - 1) * 0.5 - i) * 0.24
			else:
				for i: int in count:
					people[i].position.x = ((count - 1) * 0.5 - i) * 0.9
			for step: int in 3:
				await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg(out.path_join("%s_%s_%s.jpg" % [guise, shot[0], view[0]]), 0.92)
	get_tree().quit()
