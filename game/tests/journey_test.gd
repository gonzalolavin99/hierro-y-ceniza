extends Node
## Prueba automática del viaje entero, con los niveles de verdad: Paso → Montaña → Ciudad del Río → Frontera. En cada uno cae
## su jefe, se abre el portón y se cruza; Kael llega de pie al otro lado, con lo suyo, y "Continuar" abre donde quedó.
## Al final vuelve atrás: el jefe vencido no reaparece. Ejecutar: Godot --headless --path game res://tests/journey_test.tscn

const STEPS: Array = [[&"iron_pass", &"high_mountain", StoryMarks.BOSS_VARGA], [&"high_mountain", &"river_city", StoryMarks.BOSS_ILSE],
	[&"river_city", &"frontier", StoryMarks.BOSS_ORME]]

var _failures: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveGame.path = "user://save_journey_test.json"
	SaveGame.erase()
	SaveGame.write_safely(JSON.stringify({"version": 2, "level": "iron_pass", "xp": 3, "story": {"heard": ["scene_prologue"]}}))
	_run.call_deferred()


func _run() -> void:
	get_tree().current_scene = null  # Se queda fuera, para seguir vivo al cambiar de nivel.
	get_tree().change_scene_to_file(GameInfo.LEVELS[&"iron_pass"])
	await _arrives(&"iron_pass")
	var xp: int = 0
	for step: Array in STEPS:
		var gate: TravelPoint = _gate(step[1])
		_check("%s: el portón está cerrado con el jefe en pie" % step[0], gate != null and not gate.is_unlocked())
		await _beat_boss(step[2])
		_check("%s: cae el jefe y se abre" % step[0], gate.is_unlocked())
		xp = _player().xp
		_player().global_position = gate.global_position + gate.global_basis.z * 1.6 + Vector3.UP * 0.1
		_player().reset_physics_interpolation()
		Engine.time_scale = 1.0
		_check("%s: se puede cruzar" % step[0], await _until(func() -> bool: return gate.offers_interaction(_player()), 6.0))
		gate.travel()
		await _arrives(step[1])
		var player: Player = _player()
		_check("…con su experiencia y su historia", player.xp >= xp and Story.heard(step[2]))
		_check("…y «Continuar» abre ahí", SaveGame.saved_scene() == GameInfo.LEVELS[step[1]])
	# Atrás: el jefe de antes sigue vencido.
	var back: TravelPoint = _gate(&"river_city")
	_check("Desde la Frontera se puede volver", back != null and back.is_unlocked())
	await _out_of_scenes()
	back.travel()
	await _arrives(&"river_city")
	_check("Orme no reaparece", get_tree().get_nodes_in_group("enemies").all(func(e: Enemy) -> bool: return not e.boss or e.is_dead() or not e.visible))
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Espera a estar en `level`, de pie y con el mando.
func _arrives(level: StringName) -> void:
	_check("Llega a %s" % level, await _until(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == GameInfo.LEVELS[level] and _player() != null, 40.0))
	await _wait(1.0)
	var at: Vector3 = _player().global_position
	await _out_of_scenes()
	await _wait(0.5)
	_check("…de pie en el suelo, sin caerse (%s)" % _player().global_position, _player().is_on_floor() and not _player().is_dead() and absf(_player().global_position.y - at.y) < 3.0)
	_player().health.max_health = 100000.0
	_player().health.heal(100000.0)


## Si hay una escena, la salta (manteniendo A).
func _out_of_scenes() -> void:
	await _wait(1.5)
	Input.action_press("ui_accept")
	Engine.time_scale = 4.0
	_check("Ninguna escena se queda colgada", await _until(func() -> bool: return get_tree().get_node_count_in_group("cutscene") == 0, 25.0))
	Engine.time_scale = 1.0
	Input.action_release("ui_accept")
	await _wait(0.3)


func _beat_boss(mark: StringName) -> void:
	var boss: Enemy = null
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.boss and not enemy.display_name.begins_with("Bram"):
			boss = enemy
		elif not enemy.boss:
			enemy.aggro_range = 0.0
	_check("Hay un jefe", boss != null)
	if boss == null:
		return
	var arena: Node = boss
	while arena and not arena.has_method("start_fight"):
		arena = arena.get_parent()
	arena.start_fight()
	await _wait(0.3)
	boss.deathblows_left = 1
	boss.receive_deathblow(_player())
	_check("%s vencido" % boss.display_name, await _until(func() -> bool: return Story.heard(mark), 20.0))
	await _out_of_scenes()


func _gate(to: StringName) -> TravelPoint:
	for node: TravelPoint in get_tree().get_nodes_in_group("travel_points"):
		if node.to_level == to:
			return node
	return null


func _player() -> Player:
	return get_tree().get_first_node_in_group("player") as Player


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
