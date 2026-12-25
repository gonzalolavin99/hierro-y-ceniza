extends Node
## Prueba automática de la carta de la oficina de Orme (docs/19 §7) en el nivel real: Frank la señala; se lee; la pregunta
## no se puede saltar; guardarla, dejarla (y volver a por ella) y perderla al descansar sin Orme.
## Ejecutar: Godot --headless --path game res://tests/orme_letter_test.tscn

const TEST_PATH: String = "user://save_orme_letter_test.json"

var _failures: int = 0
var _player: Player
var _letter: OrmeLetter
var _spoken: Array[String] = []


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	Voice.spoken.connect(func(speaker: StringName, event: StringName, _id: String) -> void: _spoken.append("%s/%s" % [speaker, event]))
	add_child(load("res://scenes/levels/river_city.tscn").instantiate())
	await _wait(0.6)
	Engine.time_scale = 4.0
	_player = get_tree().get_first_node_in_group("player") as Player
	_letter = get_tree().get_first_node_in_group("orme_letter") as OrmeLetter
	Story.mark_heard(StoryMarks.FRANK_MET)
	_player.frank.sync_with_story()
	_player.global_position = Relief.to_world(RiverCityLayout.OFFICE_AT + Vector3(2.6, 0.1, 0.0))
	_player.reset_physics_interpolation()
	_check("Frank ve el sello", await _until(func() -> bool: return _spoken.has("frank/seal_seen"), 20.0))
	_check("…y señala la carta", await _until(func() -> bool: return _player.frank.pose == Frank.Pose.POINT, 5.0))

	await _read()
	_check("Se oye la oferta del Regente, y lo que contestó Orme", _spoken.has("regent/orme_offer") and _spoken.has("orme/letter_back"))
	_letter.scene._skip()
	_check("La pregunta no se puede saltar", _letter.scene.box.is_asking() and not _letter.scene.is_done())
	await _answer(1)
	_check("Dejarla: sigue en la mesa y Kael no la tiene", OrmeLetter.is_there() and Story.heard(StoryMarks.ORME_LETTER_LEFT) and not OrmeLetter.ITEM in _player.key_items)
	Camps.reset_world()
	await _wait(0.4)
	_check("Descansar con Orme en pie no se la lleva", OrmeLetter.is_there())

	await _read()
	await _answer(0)
	_check("Guardarla: la lleva Kael", Story.heard(StoryMarks.ORME_LETTER) and not Story.heard(StoryMarks.ORME_LETTER_LEFT) and OrmeLetter.ITEM in _player.key_items)
	_check("…y ya no está en la mesa", not _letter.visible and not _letter.offers_interaction(_player))
	Story.mark_heard(StoryMarks.BOSS_ORME)
	Camps.reset_world()
	await _wait(0.4)
	_check("Ya guardada, no se pierde", not Story.heard(StoryMarks.ORME_LETTER_LOST))

	Story.reset()
	Story.mark_heard(StoryMarks.BOSS_ORME)
	await _wait(0.4)
	_check("Recién caído Orme, todavía está", OrmeLetter.is_there())
	Camps.reset_world()
	await _wait(0.4)
	_check("Al descansar, se la llevan los notarios", Story.heard(StoryMarks.ORME_LETTER_LOST) and not _letter.visible)
	Engine.time_scale = 1.0
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _read() -> void:
	_player.global_position = _letter.to_global(OrmeLetter.READER_AT) + Vector3(0.2, 0.1, 0.3)
	_player.reset_physics_interpolation()
	await _wait(0.4)
	_check("Junto a la mesa se puede leer", _letter.offers_interaction(_player))
	_letter.read()
	_check("Lee y le preguntan", await _until(func() -> bool: return _letter.scene.box.is_asking(), 60.0))


func _answer(which: int) -> void:
	_letter.scene.box.choose(which)
	await _until(func() -> bool: return _letter.scene == null, 10.0)
	await _wait(0.3)
	_check("Kael vuelve a moverse", _player.state_machine.current.name == &"Ground")


func _until(done: Callable, seconds: float) -> bool:
	var left: float = seconds
	while left > 0.0 and not done.call():
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	return done.call()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
