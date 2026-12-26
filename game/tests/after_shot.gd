extends Node
## Herramienta: capturas de cada plano de la escena que queda después de un jefe (AfterScene). Con ventana.
## Godot --path game res://tests/after_shot.tscn -- <carpeta> <nivel> <nodo del patio> <marca del jefe>
## Con ANTES="x,z" (dónde se pone Kael, en las medidas del patio), en vez de eso, una foto de cada frase de la escena de antes de pelear.
## Por ejemplo: … -- G:/Game-pruebas/bram iron_pass BramYard boss_bram

func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	SaveGame.path = "user://save_after_shot.json"
	SaveGame.force_active = true
	SaveGame.erase()
	var level: Node = load("res://scenes/levels/%s.tscn" % args[1]).instantiate()
	add_child(level)
	await _wait(0.8)
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.aggro_range = 0.0
	var player := get_tree().get_first_node_in_group("player") as Player
	var arena := level.find_child(args[2], true, false) as BossArena
	if OS.get_environment("ANTES") != "":
		await _before(args[0], player, arena)
		get_tree().quit()
		return
	Story.mark_heard(StringName(args[3]))
	Story.changed.emit()  # Que el patio quite a su jefe.
	player.global_position = arena.to_global(Vector3(0.6, 0.1, -2.6))
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	await _wait(0.6)
	for other: LevelCutscene in get_tree().get_nodes_in_group("cutscene"):  # En una partida nueva puede salir la del comienzo.
		print("Se salta otra escena: ", (other.get_script() as Script).resource_path)
		other._skip()
	await _wait(1.5)
	arena._tell_after(StringName(args[3]), &"", Callable())
	var scenes: Array = arena.get_children().filter(func(n: Node) -> bool: return n is AfterScene)
	if scenes.is_empty():
		var watching: Array = get_tree().get_nodes_in_group("enemies").filter(func(e: Enemy) -> bool: return not e.is_dead() and e.has_target())
		print("OJO: la escena no ha salido (Kael %s, otras escenas %s, lo persiguen %s)" % [player.state_machine.current.name, get_tree().get_nodes_in_group("cutscene"), watching])
		get_tree().quit(1)
		return
	var scene: AfterScene = scenes[0]
	var last: StringName = &""
	var since: float = 0.0
	var index: int = 0
	while is_instance_valid(scene) and not scene.is_done():
		await _wait(0.25)
		if not is_instance_valid(scene):
			break
		if scene.shot != last:
			last = scene.shot
			since = 0.0
		since += 0.25
		if is_equal_approx(since, 2.5):
			index += 1
			await _shot(args[0], "%02d_%s" % [index, last])
	await _wait(1.5)
	await _shot(args[0], "99_despues")
	SaveGame.erase()
	get_tree().quit()


func _before(out: String, player: Player, arena: BossArena) -> void:
	var at: PackedFloat64Array = OS.get_environment("ANTES").split_floats(",")
	player.global_position = arena.to_global(Vector3(at[0], 0.2, at[1]))
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	await _wait(0.8)
	if arena.get("intro") == null:
		arena.call("start_fight")
	var said: Array[String] = []
	Voice.spoken.connect(func(_speaker: StringName, _event: StringName, id: String) -> void: said.append(id))
	var taken: int = 0
	while is_instance_valid(arena.get("intro")):
		await _wait(0.2)
		if said.size() > taken:
			taken = said.size()
			await _wait(1.0)
			await _shot(out, "%02d_%s" % [taken, said[-1]])


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(out: String, name_: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	image.resize(960, 540)
	image.save_png(out.path_join(name_ + ".png"))
