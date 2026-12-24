extends Node
## Prueba automática de Frank en la Montaña Alta: comenta las zonas, avisa de los cepos que Kael tiene delante,
## encuentra a Ilse cuando se esconde, da pistas de los enemigos nuevos y se calla cuando ella muere.
## Ejecutar: Godot --headless --path game res://tests/frank_mountain_test.tscn

var _player: Player
var _frank: Frank
var _arena: IlseArena
var _failures: int = 0
var _spoken: Array[String] = []


func _ready() -> void:
	SaveGame.path = "user://save_frank_mountain_test.json"
	SaveGame.force_active = true
	SaveGame.erase()
	Story.reset()
	Voice.always_speak = true
	Voice.spoken.connect(func(speaker: StringName, event: StringName, _id: String) -> void: _spoken.append("%s/%s" % [speaker, event]))
	add_child(load("res://scenes/levels/high_mountain.tscn").instantiate())
	_player = get_tree().get_first_node_in_group("player") as Player
	_arena = get_tree().get_first_node_in_group("arenas") as IlseArena
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
	await _wait(0.3)
	for mark: StringName in [&"story_prologue", Frank.STORY_MET, StoryMarks.SCENE_ILSE, &"story_mountain_start", &"story_ilse_before"]:
		Story.mark_heard(mark)
	Story.changed.emit()
	await _wait(0.5)
	_frank = _player.frank
	_frank.chat_gap = 0.0
	_frank.advisor.idle_long_after = 1e9
	await _run()
	Voice.always_speak = false
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _run() -> void:
	_check("Frank sube con Kael a la montaña", _frank.mode == Frank.Mode.PERCHED)
	_check("Sin cepos cerca, no avisa", not _spoken.has("frank/warn_trap"))
	Story.narrate(&"story_mountain_bridge")
	_check("Comenta el puente", await _hears("frank/zone_bridge", 14.0))
	_quiet()
	Story.narrate(&"story_mountain")
	_check("…y el pueblo", await _hears("frank/zone_refuge", 14.0))

	# Un cepo delante: avisa y lo señala. Detrás, no.
	_quiet()
	var snare := Snare.new()
	add_child(snare)
	snare.global_position = _player.global_position - _player.get_facing() * 3.0
	await _wait(0.4)
	_check("Un cepo a la espalda no lo avisa", not _spoken.has("frank/warn_trap"))
	snare.global_position = _player.global_position + _player.get_facing() * 3.0
	_check("Un cepo delante, sí", await _hears("frank/warn_trap", 2.0))
	_quiet()
	snare.global_position = _player.global_position
	_check("Si Kael lo pisa, se lo recuerda", await _hears("frank/trap_held", 4.0))
	snare.queue_free()

	# Pistas al morir varias veces contra los enemigos nuevos.
	var hints: Dictionary = {"Trampero": &"hint_trapper", "Guardia con escudo": &"hint_shield", "Ilse, la Cazadora": &"hint_ilse"}
	for who: String in hints:
		_check("Pista contra %s" % who, _frank.advisor.respawn_event(who, 2) == hints[who])
	_check("Los nombres son los de sus escenas", _names_match(hints.keys()))

	# Ilse se esconde: la encuentra.
	_player.global_position = _arena.to_global(Vector3(0.0, 0.05, 12.0))
	_player.reset_physics_interpolation()
	await _wait(0.4)
	_quiet()
	var ilse: Ilse = _arena.ilse
	ilse.state_machine.transition_to(&"Hide")
	_check("Ilse se esconde: Frank ve el brillo", await _hears("frank/find_ilse", 5.0) and ilse.is_hiding())

	# Muere: se queda callado y triste.
	ilse.deathblows_left = 1
	ilse.state_machine.transition_to(&"Broken")
	_quiet()
	ilse.receive_deathblow(_player)
	await _wait(0.3)
	_check("Cuando ella cae, no bromea", _spoken.has("ilse/death") and _frank.advisor.is_quiet() and _frank.pose == Frank.Pose.SAD)


func _names_match(names: Array) -> bool:
	var real: Array[String] = []
	for file in ["trapper", "shield_guard", "ilse"]:
		var enemy := (load("res://scenes/enemies/%s.tscn" % file) as PackedScene).instantiate() as Enemy
		real.append(enemy.display_name)
		enemy.free()
	return names.all(func(n: String) -> bool: return n in real)


func _quiet() -> void:
	Voice.reset()
	_spoken.clear()


func _hears(line: String, seconds: float) -> bool:
	for i in int(seconds * 20.0):
		if _spoken.has(line):
			return true
		await _wait(0.05)
	return _spoken.has(line)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
