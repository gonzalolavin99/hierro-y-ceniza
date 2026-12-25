extends Node
## Prueba automática de la historia del Acto II que se cuenta alrededor de la pelea (guion §5 y §6), en el nivel real:
## las cartas del Regente, la promesa del prólogo, lo que hay en los escondites y lo que cambia según lo que hizo Kael.
## Ejecutar: Godot --headless --path game res://tests/act2_story_test.tscn

const TEST_PATH: String = "user://save_act2_story_test.json"

var _level: Node
var _player: Player
var _failures: int = 0
var _spoken: Array[String] = []


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.force_level = "high_mountain"
	SaveGame.erase()
	Voice.spoken.connect(func(speaker: StringName, event: StringName, _id: String) -> void:
		_spoken.append("%s/%s" % [speaker, event]))
	await _load_level()
	await _letters()
	await _vow()
	await _finds()
	await _mother()
	await _dov()
	await _wagons()
	Engine.time_scale = 1.0
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _letters() -> void:
	Story.mark_heard(StoryMarks.FRANK_MET)
	Story.changed.emit()
	await _wait(0.3)
	for step: Array in [["LetterVarga", StoryMarks.BOSS_VARGA, &"letter_varga"], ["LetterIlse", StoryMarks.BOSS_ILSE, &"letter_ilse"]]:
		var letter := _level.find_child(step[0], true, false) as SealedLetter
		await _put(letter.global_position + Vector3(1.0, 0.1, 0.0))
		_check("%s: antes de caer el jefe no hay carta" % step[0], not letter.visible and not letter.can_pick(_player))
		Story.mark_heard(step[1])
		await _wait(0.3)
		_check("…después sí, y se puede recoger", letter.visible and letter.can_pick(_player))
		for node in get_tree().get_nodes_in_group("campfires"):
			_check("…sin estorbar a la fogata", not (node as Campfire).in_range(_player))
		var xp: int = _player.xp
		letter.pick(_player)
		await _wait(0.2)
		_check("…queda en el inventario, sin experiencia", step[2] in _player.key_items and _player.xp == xp and not letter.visible)
		_check("…el Regente la lee", _spoken.count("regent/%s" % step[2]) == 1)
		_check("…y Frank se agarra a Kael", _player.frank.mode == Frank.Mode.PERCHED and _player.frank.pose == Frank.Pose.CLING)
	_check("La segunda es más corta que la primera", _text(&"letter_ilse").length() < _text(&"letter_varga").length())
	await _load_level()
	_check("Al cargar la partida no vuelven a salir", not (_level.find_child("LetterIlse", true, false) as SealedLetter).visible
		and &"letter_ilse" in _player.key_items)


func _vow() -> void:
	for promise: Array in [[StoryMarks.VOW_STOP, "narrator/story_vow_stop"], [StoryMarks.VOW_END, "narrator/story_vow_end"], [&"", ""]]:
		SaveGame.erase()
		Story.reset()
		_spoken.clear()
		await _load_level()
		if promise[0] != &"":
			Story.mark_heard(promise[0])
		Voice.reset()
		await _put(Relief.to_world(Vector3(0.0, HighMountainLayout.REFUGE_Y + 0.1, -46.0)))
		Voice.say(&"narrator", &"story_mountain_healthy")  # Ocupado: la frase de la promesa tiene que esperar.
		await _put(Relief.to_world(Vector3(0.0, HighMountainLayout.REFUGE_Y + 3.6, -53.0)))
		if promise[0] == &"":
			await _until(func() -> bool: return false, 9.0)
			_check("Sin promesa guardada, el anciano no la nombra", not _spoken.any(func(s: String) -> bool: return s.begins_with("narrator/story_vow")))
		else:
			await _until(func() -> bool: return _spoken.has(promise[1]), 12.0)
			_check("Camino de Ilse, el anciano recuerda la promesa (%s)" % promise[1], _spoken.count(promise[1]) == 1)


func _finds() -> void:
	for find: Array in [[&"mountain_lookout", &"pass_tablet"], [&"mountain_refuge", &"refuge_count"]]:
		for node in get_tree().get_nodes_in_group("hidden_caches"):
			var cache := node as HiddenCache
			if cache.cache_id == find[0]:
				await _put(cache.global_position + Vector3(0.0, 0.2, 0.8))
				_check("El escondite %s se alcanza" % find[0], cache.can_pick(_player))
				cache.pick(_player)
		_check("…y da «%s»" % ItemLore.ITEMS[find[1]]["name"], find[1] in _player.key_items)


func _fresh(marks: Array) -> void:
	SaveGame.erase()
	await _load_level()
	Story.mark_heard(StoryMarks.villager(&"mountain_flee"))
	for mark: StringName in marks:
		Story.mark_heard(mark)
	Story.changed.emit()
	Camps.reset_world()
	Voice.reset()
	_spoken.clear()
	await _wait(0.2)


func _mother() -> void:
	var house: Array = HighMountainLayout.HOUSES[RefugeFolk.MOTHER_HOUSE]
	var door: Vector3 = Relief.to_world(HighMountainLayout.door_of(house[0], house[1], 1.5) + Vector3.UP * 0.1)
	for fate: Array in [[[], "villager/mountain_mother"], [[StoryMarks.BOY_SURRENDERED, StoryMarks.BOY_SPARED], "villager/mountain_mother_spared"],
			[[StoryMarks.BOY_SURRENDERED, StoryMarks.BOY_KILLED], "villager/mountain_mother_killed"]]:
		await _fresh(fate[0])
		await _put(door)
		await _until(func() -> bool: return _spoken.has(fate[1]), 12.0)
		_check("La madre del muchacho: «%s»" % fate[1], _spoken.count(fate[1]) == 1
			and _spoken.filter(func(s: String) -> bool: return s.begins_with("villager/mountain_mother")).size() == 1)
	await _fresh([StoryMarks.BOY_SPARED, StoryMarks.BOSS_ILSE])
	await _put(Relief.to_world(RefugeFolk.BOY_AT + Vector3(0.0, 0.1, 2.0)))
	await _until(func() -> bool: return _spoken.has("boy/home_after"), 12.0)
	_check("El muchacho perdonado habla de Ilse cuando ya no está", _spoken.count("boy/home_after") == 1)


func _dov() -> void:
	for answer: Array in [[StoryMarks.DOV_TRUTH, "dov/after_truth"], [StoryMarks.DOV_ORDERS, "dov/after_orders"]]:
		await _fresh([StoryMarks.SCENE_DOV, answer[0], StoryMarks.BOSS_ILSE])
		var dov := get_tree().get_first_node_in_group("dov") as Dov
		await _put(dov.global_position + Vector3(2.6, 0.1, 0.0))
		await _until(func() -> bool: return _spoken.has(answer[1]), 20.0)
		_check("Dov habla de los carros y luego recuerda la respuesta (%s)" % str(_spoken), _spoken.find("dov/after") >= 0
			and _spoken.find("dov/after") < _spoken.find(answer[1]) and _spoken.count(answer[1]) == 1)


func _wagons() -> void:
	await _fresh([])
	var wagons := _level.find_child("RegentWagons", true, false) as RegentWagons
	_check("Con Ilse no hay carros en el pueblo, ni se tropieza con ellos", not wagons.visible and wagons.world.collision_layer == 0)
	Story.mark_heard(StoryMarks.BOSS_ILSE)
	await _wait(0.2)
	_check("Sin ella, sí", wagons.visible and wagons.world.collision_layer == 1)


func _text(id: StringName) -> String:
	return VoiceLines.LINES[&"regent"][id]["lines"][0]["es"]


func _load_level() -> void:
	if _level:
		_level.free()
	_level = load("res://scenes/levels/high_mountain.tscn").instantiate()
	add_child(_level)
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
		(node as Enemy).knows_snares = true
	await _wait(0.5)
	_player = get_tree().get_first_node_in_group("player") as Player


func _put(at: Vector3) -> void:
	_player.global_position = at
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	await _wait(0.3)


## Espera (con el tiempo acelerado) a que se cumpla, como mucho `seconds` de juego.
func _until(done: Callable, seconds: float) -> void:
	Engine.time_scale = 4.0
	var left: float = seconds
	while left > 0.0 and not done.call():
		await get_tree().physics_frame
		left -= 1.0 / Engine.physics_ticks_per_second
	Engine.time_scale = 1.0


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
