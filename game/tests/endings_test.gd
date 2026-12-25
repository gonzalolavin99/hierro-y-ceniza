extends Node
## Prueba automática de los dos finales (Acto IV, docs/20 §8): cada uno recorre sus planos y dice lo suyo; en la fogata se
## ven las caras; el niño se va en uno y se queda en el otro; se pueden saltar; y la partida queda en la última fogata, con
## Aren por delante. Ejecutar: Godot --headless --path game res://tests/endings_test.tscn

var _failures: int = 0
var _player: Player
var _said: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveGame.path = "user://save_endings_test.json"
	SaveGame.force_active = true
	SaveGame.erase()
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	_player = get_tree().get_first_node_in_group("player") as Player
	EndingScene.stay = true  # Sin cambiar de escena al terminar.
	await _wait(0.4)
	Voice.spoken.connect(func(speaker: StringName, event: StringName, _id: String) -> void: _said.append("%s/%s" % [speaker, event]))
	Story.mark_heard(StoryMarks.SCENE_AREN)
	var seen: Array = await _watch(&"legend")
	_check("La leyenda, en orden %s" % str(seen), seen == [&"road", &"medal", &"notary", &"empty", &"houses", &"home", &"fire", &"child", &"elder", &"alone"])
	_check("…lo dicen todo", _all(["narrator/story_legend_1", "regent/legend_thanks", "villager/legend_notary", "narrator/story_legend_2", "narrator/story_legend_fire", "child/legend", "narrator/story_ending_legend"]))
	_check("Queda apuntado, y Aren vuelve a esperar", Story.heard(StoryMarks.ENDING_LEGEND) and not Story.heard(StoryMarks.SCENE_AREN))
	_check("La partida sigue en la última fogata", _player.spawn_position().distance_to(Relief.arrival(&"frontier", FrontierLayout.LAST_FIRE)) < 3.0 and "ending_legend" in SaveGame.read().get("story", {}).get("heard", []))
	# El juicio, sin papeles y sin desertor.
	seen = await _watch(&"trial")
	var plan: Array = [&"road", &"nobles", &"seal", &"judged", &"cell", &"lazaret", &"blanket", &"fire", &"elder", &"child", &"elder", &"stay"]
	_check("El juicio, en orden %s" % str(seen), seen == plan)
	_check("Sin papeles va su palabra; el niño no es nieto de nadie", _all(["narrator/story_trial_word", "child/trial_again", "narrator/story_ending_trial", "narrator/story_trial_end"]) and not _said.has("child/trial_you"))
	# Con papeles y con el desertor perdonado; de este solo hacen falta las frases: se salta a mitad.
	Story.mark_heard(StoryMarks.ORME_LETTER)
	Story.mark_heard(StoryMarks.DESERTER_SPARED)
	seen = await _watch(&"trial")
	_check("Con ellos, los papeles; y el niño es su nieto", _all(["narrator/story_trial_proof", "child/trial_grandfather", "child/trial_you"]) and not _said.has("child/trial_again"))
	# Saltarlo.
	var scene: EndingScene = Story.play_ending(&"legend")
	await _wait(0.4)
	_check("El juego queda en pausa", get_tree().paused)
	Input.action_press("ui_accept")
	await _wait(1.4)
	Input.action_release("ui_accept")
	_check("Mantener A lo salta", (not is_instance_valid(scene) or scene.is_done()) and Story.heard(StoryMarks.ENDING_LEGEND))
	EndingScene.stay = false
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Lo ve entero, deprisa. Devuelve los planos por los que pasa.
func _watch(ending: StringName) -> Array:
	_said.clear()
	Engine.time_scale = 10.0
	var scene: EndingScene = Story.play_ending(ending)
	var shots: Array = []
	var from: int = Time.get_ticks_msec()
	while is_instance_valid(scene) and not scene.is_done() and Time.get_ticks_msec() - from < 40000:
		if shots.is_empty() or shots[-1] != scene.shot:
			shots.append(scene.shot)
		await get_tree().process_frame
	Engine.time_scale = 1.0
	await _wait(0.3)
	return shots


func _all(lines: Array) -> bool:
	return lines.all(func(line: String) -> bool: return _said.has(line))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
