extends Node
## Prueba automática de la vuelta completa: Aren → final → créditos → menú → "Continuar" → la última fogata, con Aren
## esperando otra vez. Cambia de escena de verdad. Ejecutar: Godot --headless --path game res://tests/ending_loop_test.tscn

var _failures: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveGame.path = "user://save_ending_loop_test.json"
	SaveGame.erase()
	_run.call_deferred()


func _run() -> void:
	# Se queda fuera de la escena actual, para seguir vivo al cambiarla.
	get_tree().current_scene = null
	for ending: StringName in [&"trial", &"legend"]:
		get_tree().change_scene_to_file(GameInfo.LEVELS[&"frontier"])
		_check("Carga la Frontera", await _until(func() -> bool: return _in(GameInfo.LEVELS[&"frontier"]), 20.0))
		await _wait(0.6)
		Story.mark_heard(StoryMarks.SCENE_AREN)
		(get_tree().current_scene.find_child("ArenYard", true, false) as ArenYard).ended.emit(ending)
		await _wait(0.3)
		_check("Empieza el final (%s)" % ending, get_tree().get_node_count_in_group("cutscene") == 1 and get_tree().paused)
		Input.action_press("ui_accept")
		_check("Después, los créditos", await _until(func() -> bool: return _in(GameInfo.CREDITS_SCENE), 8.0))
		Input.action_release("ui_accept")
		_check("Nada queda en pausa, y las voces vuelven a lo suyo", not get_tree().paused and not Voice.staged)
		(get_tree().current_scene as Credits)._leave()
		_check("Después, el menú", await _until(func() -> bool: return _in(GameInfo.MENU_SCENE), 8.0))
		(get_tree().current_scene as MainMenu).press(&"continue")
		_check("Continuar vuelve a la Frontera", await _until(func() -> bool: return _in(GameInfo.LEVELS[&"frontier"]), 20.0))
		await _wait(0.8)
		var player := get_tree().get_first_node_in_group("player") as Player
		_check("…junto a la última fogata (%s)" % player.global_position, player.global_position.distance_to(Relief.arrival(&"frontier", FrontierLayout.LAST_FIRE)) < 4.0)
		var aren := get_tree().current_scene.find_child("Aren", true, false) as Aren
		_check("…con Aren sentado, y la conversación por delante", aren != null and aren.waiting and not Story.heard(StoryMarks.SCENE_AREN))
		_check("…y el final, apuntado", Story.heard(StoryMarks.ENDING_TRIAL if ending == &"trial" else StoryMarks.ENDING_LEGEND))
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _in(path: String) -> bool:
	return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == path


func _until(done: Callable, seconds: float) -> bool:
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if done.call():
			return true
		await get_tree().process_frame
	return false


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
