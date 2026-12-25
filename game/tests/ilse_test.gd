extends Node
## Prueba automática del duelo con Ilse: empieza al entrar, dos fases, vuelve a empezar si Kael muere o se va, y queda
## vencida para siempre con su recompensa.
## Ejecutar: Godot --headless --path game res://tests/ilse_test.tscn

var _player: Player
var _arena: IlseArena
var _failures: int = 0
var _spoken: Array[String] = []


func _ready() -> void:
	SaveGame.path = "user://save_%s.json" % name.to_lower()
	SaveGame.force_active = true
	SaveGame.erase()
	Story.reset()
	Story.mark_heard(StoryMarks.SCENE_ILSE)
	Voice.spoken.connect(func(speaker: StringName, event: StringName, _id: Variant) -> void: _spoken.append("%s/%s" % [speaker, event]))
	add_child(load("res://scenes/levels/high_mountain.tscn").instantiate())
	_player = get_tree().get_first_node_in_group("player") as Player
	_arena = get_tree().get_first_node_in_group("arenas") as IlseArena
	for node in get_tree().get_nodes_in_group("enemies"):
		if node != _arena.ilse:
			(node as Enemy).process_mode = Node.PROCESS_MODE_DISABLED
	await _wait(0.4)
	await _run()
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Kael en este punto de la arena (metros desde su centro), mirando a Ilse.
func _put(at: Vector3) -> void:
	_player.global_position = _arena.to_global(at + Vector3.UP * 0.05)
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	await _wait(0.1)
	if _arena.ilse:
		_player.snap_facing(_arena.ilse.global_position - _player.global_position)


func _until(done: Callable, seconds: float) -> bool:
	for i in int(seconds * 30.0):
		if done.call():
			return true
		await _wait(1.0 / 30.0)
	return done.call()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1


func _run() -> void:
	var ilse: Ilse = _arena.ilse
	var bar: BossBar = _arena.find_children("*", "BossBar", true, false)[0]
	_check("Ilse espera en su sitio, tranquila", ilse != null and not _arena.is_active() and not ilse.has_target() and ilse.deathblows_left == 2)
	await _intro()
	await _put(Vector3(0.0, 0.0, 12.0))
	await _until(func() -> bool: return _arena.is_active(), 2.0)
	_check("Al entrar en el rellano empieza el duelo, con su barra", _arena.is_active() and bar.is_showing() and ilse.has_target())
	_check("…y el anciano lo cuenta", Story.heard(&"story_ilse_before"))
	ilse.idle_wait = Vector2(50.0, 50.0)

	# Kael se va: ella no lo persigue.
	ilse.health.take_damage(60.0)
	await _put(Vector3(0.0, 0.0, 27.0))
	await _wait(0.4)
	_check("Si Kael se va, el duelo acaba y ella vuelve a su sitio, entera", not _arena.is_active() and not bar.is_showing() and ilse.health.ratio() == 1.0
		and ilse.global_position.distance_to(_arena.to_global(IlseArena.ILSE_AT)) < 0.5)
	await _put(Vector3(0.0, 0.0, 12.0))
	await _until(func() -> bool: return _arena.is_active(), 2.0)
	_check("Al volver, empieza otra vez", _arena.is_active())

	# Primer golpe mortal: fase 2.
	Voice.reset()  # El anciano sigue contando: sin esto, ella esperaría su turno.
	await _deathblow(ilse)
	_check("El primer golpe mortal no la vence: fase 2", not ilse.is_dead() and ilse.phase() == 2 and bar.dots_left() == 1)
	_check("…con el abanico, el tiro rasante y más cepos", &"ilse_fan" in ilse.ranged_patterns and &"ilse_low" in ilse.ranged_patterns and ilse.max_snares == 4)
	_check("…y dice su frase", _spoken.has("ilse/phase"))

	# Kael muere mientras ella está escondida: todo vuelve al principio.
	await _until(func() -> bool: return ilse.state_name() != &"Rally", 4.0)
	ilse.state_machine.transition_to(&"Hide")
	ilse.drop_snare()
	await _wait(0.6)
	_player.state_machine.transition_to(&"Dead")
	await _until(func() -> bool: return not _player.is_dead(), 8.0)
	await _wait(0.3)
	_check("Kael muere: Ilse vuelve a su sitio, a la vista y en la fase 1", ilse.visible and ilse.model.visible and ilse.is_in_group("enemies")
		and ilse.phase() == 1 and ilse.max_snares == 2 and not &"ilse_low" in ilse.ranged_patterns and not _arena.is_active())
	_check("…y sus cepos desaparecen", get_tree().get_nodes_in_group("snares").all(func(s: Snare) -> bool: return not s.temporary))

	# Revancha hasta el final.
	await _put(Vector3(0.0, 0.0, 12.0))
	await _until(func() -> bool: return _arena.is_active(), 2.0)
	await _deathblow(ilse)
	await _until(func() -> bool: return ilse.state_name() != &"Rally", 4.0)
	await _listen(ilse)
	await _wait(0.4)
	_check("Muere igual, con otra frase", _spoken.has("ilse/death_heard") and not _spoken.has("ilse/death"))
	_check("El segundo la vence", ilse.is_dead() and not _arena.is_active())
	_check("Queda guardado", Story.heard(StoryMarks.BOSS_ILSE) and "boss_ilse" in SaveGame.read().get("story", {}).get("heard", []))
	await _until(func() -> bool: return get_tree().get_node_count_in_group("cutscene") > 0, 6.0)
	var calm := get_tree().get_first_node_in_group("cutscene") as AfterScene
	_check("Después, un momento de calma", calm != null)
	if calm:
		calm._finish()
	await _wait(0.2)
	_check("Deja la bolsa de los mensajeros y ninguna técnica", &"messenger_bag" in _player.key_items and _arena.find_children("*", "RewardNotice", true, false).size() == 1)
	await _until(func() -> bool: return Story.heard(&"story_ilse_after"), 6.0)
	_check("El anciano cierra el capítulo", Story.heard(&"story_ilse_after"))
	Camps.reset_world()
	await _wait(0.3)
	_check("Descansar no la devuelve", ilse.is_dead())


## En la última postura rota, Kael no la remata.
func _listen(ilse: Ilse) -> void:
	ilse.posture.add(ilse.posture.max_posture + 10.0)
	await _wait(0.1)
	_player.state_machine.transition_to(&"Ground")
	await _put(_arena.to_local(ilse.global_position) + Vector3(0.0, 0.0, 1.6))
	await _wait(1.8)
	_check("A los dos segundos aún no dice nada", not _arena.is_listening())
	await _until(func() -> bool: return _arena.is_listening(), 2.0)
	_check("A los tres, habla", _arena.is_listening() and _spoken.has("ilse/listen_1"))
	_check("…y aún no cuenta como escuchada", not Story.heard(StoryMarks.ILSE_LISTENED))
	await _until(func() -> bool: return _spoken.has("ilse/listen_3"), 16.0)
	_check("Hasta la última frase: queda apuntado, y ella sigue de rodillas", Story.heard(StoryMarks.ILSE_LISTENED) and ilse.state_name() == &"Broken")
	await _wait(1.0)
	_check("Se la puede rematar", _player.try_deathblow())
	await _wait(0.8)


## La primera vez, la escena; saltarla deja todo listo para pelear.
func _intro() -> void:
	Story.reset()
	await _put(Vector3(0.0, 0.0, 12.0))
	await _until(func() -> bool: return _arena.intro != null, 2.0)
	_check("La primera vez hablan antes", _arena.intro != null and _arena.ilse.state_name() == &"Scripted")
	_arena.intro._finish()
	await _wait(0.2)
	_check("Al terminar (o saltarla) empieza el duelo", _arena.intro == null and _arena.is_active() and Story.heard(StoryMarks.SCENE_ILSE) and _player.state_machine.current.name != &"Scripted")
	_arena.reset_arena()
	await _put(Vector3(0.0, 0.0, 30.0))
	await _wait(0.2)


## Rompe su postura y le da el golpe mortal, como lo haría Kael.
func _deathblow(ilse: Ilse) -> void:
	ilse.posture.add(ilse.posture.max_posture + 10.0)
	await _wait(0.2)
	_player.state_machine.transition_to(&"Ground")
	await _put(_arena.to_local(ilse.global_position) + Vector3(0.0, 0.0, 1.6))
	_check("Rota, se la puede rematar", _player.try_deathblow())
	await _wait(0.8)
