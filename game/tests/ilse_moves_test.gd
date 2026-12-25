extends Node
## Prueba automática de cómo pelea Ilse: sus ataques terminan bien, las flechas hieren y se desvían, el tiro rasante se
## salta, deja cepos, se esconde al perder vida y se la puede encontrar.
## Ejecutar: Godot --headless --path game res://tests/ilse_moves_test.tscn

var _player: Player
var _arena: IlseArena
var _failures: int = 0
var _spoken: Array[String] = []


func _ready() -> void:
	SaveGame.path = "user://save_%s.json" % name.to_lower()
	SaveGame.force_active = true
	SaveGame.erase()
	Story.reset()
	Voice.spoken.connect(func(speaker: StringName, event: StringName, _id: Variant) -> void: _spoken.append("%s/%s" % [speaker, event]))
	add_child(load("res://scenes/levels/high_mountain.tscn").instantiate())
	_player = get_tree().get_first_node_in_group("player") as Player
	_arena = get_tree().get_first_node_in_group("arenas") as IlseArena
	for node in get_tree().get_nodes_in_group("enemies"):
		if node != _arena.ilse:
			(node as Enemy).process_mode = Node.PROCESS_MODE_DISABLED
	await _wait(0.4)
	Story.mark_heard(StoryMarks.SCENE_ILSE)  # Después de cargar: el nivel empieza la historia de cero.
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
	await _put(Vector3(0.0, 0.0, 12.0))
	await _until(func() -> bool: return _arena.is_active(), 2.0)
	ilse.evade_chance = 0.0
	for id in AttackPattern.all_names():
		if String(id).begins_with("ilse_"):
			await _face_off(9.0 if not id in [&"ilse_kick", &"ilse_knife"] else 2.0)
			_attack(id)
			var ended: bool = await _until(func() -> bool: return ilse.state_name() != &"Attack", 5.0)
			_check("%s termina" % id, ended and ilse.is_on_floor())
			await _wait(0.25)

	# Las flechas: hieren, se desvían, y la rasante solo se salta.
	_check("Una flecha hiere a Kael quieto", await _hurt_by(&"ilse_shot", &""))
	_check("…y con la guardia, no", not await _hurt_by(&"ilse_shot", &"block"))
	_check("El tiro rasante atraviesa la guardia", await _hurt_by(&"ilse_low", &"block"))
	_check("…y saltando se evita", not await _hurt_by(&"ilse_low", &"jump"))

	# Cepo al saltar atrás.
	await _face_off(3.0)
	var before: int = _dropped()
	_attack(&"ilse_trap_hop")
	await _wait(0.8)
	_check("Al saltar atrás deja un cepo", _dropped() == before + 1)
	get_tree().call_group("snares", "on_world_reset")

	# Se esconde al perder vida.
	await _face_off(6.0)
	_player.lock_target = ilse
	ilse.health.take_damage(ilse.health.max_health * 0.4)
	await _until(func() -> bool: return ilse.is_hiding(), 1.0)
	_check("Al perder un tercio de la vida se esconde", ilse.is_hiding() and not ilse.is_in_group("enemies") and _player.lock_target == null)
	var hide: EnemyHide = ilse.state_machine.current as EnemyHide
	await _until(func() -> bool: return hide.is_settled(), 4.0)
	_check("…sale detrás de un peñasco, a la vista, y habla", ilse.model.visible and _near_rock(ilse) and _spoken.has("ilse/hide"))
	_check("…que la tapa de Kael", not ilse.has_clear_shot())
	var shots: Array[int] = [0]
	var count := func(node: Node) -> void:
		if node is Arrow:
			shots[0] += 1
	get_tree().node_added.connect(count)
	await _until(func() -> bool: return not ilse.is_hiding(), 12.0)
	get_tree().node_added.disconnect(count)
	_check("…dispara dos veces y vuelve a la pelea (%d)" % shots[0], shots[0] == 2 and ilse.is_in_group("enemies"))

	# Encontrarla: llegar hasta ella, o un golpe.
	for way in ["acercarse", "herirla"]:
		await _hide()
		if way == "acercarse":
			await _put(_arena.to_local(ilse.global_position) + Vector3(1.5, 0.0, 0.0))
		else:
			ilse.receive_hit(HitData.create(_player, 10.0, 5.0, 0.0))
		await _wait(0.1)
		_check("La saca %s" % way, ilse.state_name() == &"Recoil" and ilse.is_in_group("enemies"))

	# Kael detrás de un peñasco: ella busca otro sitio desde donde tirar.
	await _face_off(6.0)
	ilse.global_position = _arena.to_global(Vector3(-3.0, 0.0, -4.0))
	await _put(IlseArena.ROCKS[0] + Vector3(-3.0, 0.0, -2.2))
	ilse.state_machine.transition_to(&"Idle", {"wait": 0.1})
	await _wait(0.1)
	var covered: bool = not ilse.has_clear_shot()
	_check("Tras un peñasco no hay tiro; se mueve hasta tenerlo", covered and await _until(func() -> bool: return ilse.has_clear_shot(), 8.0))


func _attack(id: StringName) -> void:
	_arena.ilse.state_machine.transition_to(&"Attack", {"pattern": id})


func _dropped() -> int:
	return get_tree().get_nodes_in_group("snares").filter(func(s: Snare) -> bool: return s.temporary and not s.is_queued_for_deletion()).size()


func _near_rock(ilse: Ilse) -> bool:
	for rock in ilse.rocks:
		if ilse.global_position.distance_to(rock) < 3.0:
			return true
	return false


func _hide() -> void:
	var ilse: Ilse = _arena.ilse
	await _face_off(6.0)
	ilse.state_machine.transition_to(&"Hide")
	var hide: EnemyHide = ilse.state_machine.current as EnemyHide
	await _until(func() -> bool: return hide.is_settled(), 4.0)
	await _wait(0.2)


## ¿Pierde vida Kael con este ataque, cubriéndose, saltando o quieto?
func _hurt_by(id: StringName, action: StringName) -> bool:
	await _face_off(8.0)
	if action == &"block":
		Input.action_press("block")
		_player.state_machine.transition_to(&"Block")
	_attack(id)
	var hurt: bool = false
	var full: float = _player.health.current
	for i in 115:
		await get_tree().physics_frame
		if action == &"jump" and get_tree().get_node_count_in_group("enemy_projectiles") > 0 and _player.is_on_floor():
			_player.velocity.y = _player.jump_velocity()
			_player.state_machine.transition_to(&"Air")
		hurt = hurt or _player.health.current < full
	if action == &"block":
		Input.action_release("block")
	return hurt


## Frente a frente a `distance` metros, sin que ella ataque sola.
func _face_off(distance: float) -> void:
	var ilse: Ilse = _arena.ilse
	ilse.state_machine.transition_to(&"Idle", {"wait": 100.0})
	ilse.health.heal(999.0)
	ilse.posture.reset()
	ilse.global_position = _arena.to_global(Vector3(0.0, 0.05, -4.0))
	ilse.velocity = Vector3.ZERO
	ilse.reset_physics_interpolation()
	_player.state_machine.transition_to(&"Ground")
	_player.health.heal(999.0)
	_player.posture.reset()
	await _put(Vector3(0.0, 0.0, -4.0 + distance))
	await _wait(0.25)
