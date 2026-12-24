extends Node
## Prueba automática de las compuertas (docs/19 §3): lleno corta el paso y devuelve a Kael, sin daño, a la orilla de la que
## venía; vacío se cruza; se lleva a los enemigos del fondo; ellos no se meten solos; se guarda; y nadie queda atrapado.
## Ejecutar: Godot --headless --path game res://tests/sluice_test.tscn

const TEST_PATH: String = "user://save_sluice_test.json"

var _failures: int = 0
var _player: Player


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	add_child(load("res://scenes/levels/river_city.tscn").instantiate())
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		enemy.aggro_range = 0.0
		enemy.state_machine.transition_to(&"Idle", {"wait": 1000.0})
	Squad.sleep_distance = 0.0
	Squad.update_sleep()
	_player = get_tree().get_first_node_in_group("player") as Player
	await _wait(1.0)
	var first: Canal = _canal(&"aqueduct")
	var second: Canal = _canal(&"mills")
	var third: Canal = _canal(&"office")
	_check("Tres canales con dos ruedas cada uno", Canal.all.size() == 3 and get_tree().get_nodes_in_group("sluice_wheels").size() == 6)
	_check("El primero y el de la oficina, llenos; el de los Molinos, vacío", first.is_full() and third.is_full() and not second.is_full())
	_check("Cada uno con su color", first.mark != second.mark and second.mark != third.mark)
	for canal: Canal in Canal.all:
		await _swim(canal, -1.0)
		await _swim(canal, 1.0)
	await _jump_past(first)

	# Las ruedas: se ofrecen, vacían, se guardan y se deshacen desde la otra orilla.
	var wheels: Array[Node] = first.get_children().filter(func(n: Node) -> bool: return n is SluiceWheel)
	for wheel: SluiceWheel in wheels:
		var full: bool = first.is_full()
		await _put(first, first.to_local(wheel.global_position) + Vector3(0.0, 0.1, signf(wheel.position.z) * 1.1))
		_check("Junto a la rueda se ofrece girarla", wheel.offers_interaction(_player) and _player.interaction_nearby())
		await get_tree().process_frame
		Input.action_press("interact")
		await _wait(0.1)
		Input.action_release("interact")
		_check("…y mientras se mueve el agua no se puede tocar", first.is_moving() and not wheel.offers_interaction(_player))
		await _wait(Canal.FILL_TIME + 0.2)
		_check("…el agua cambia", first.is_full() != full and is_equal_approx(first.level, 0.0 if full else 1.0))
	first.turn()
	await _wait(Canal.FILL_TIME + 0.2)
	await _put(first, Vector3(0.0, 0.1, -7.0))
	_player.set_physics_process(true)
	Input.action_press("move_forward")
	var crossed: bool = await _walk_to(first, 6.2)
	Input.action_release("move_forward")
	_check("Vacío, se cruza andando", crossed)
	SaveGame.save(_player)
	Story.reset()
	_check("(Partida nueva: lleno otra vez)", first.is_full() and first.level == 1.0)
	Story.from_dict(SaveGame.read()["story"])
	_check("Se queda vacío en la partida guardada", not first.is_full() and first.level == 0.0)
	Camps.reset_world()
	_check("…y al descansar", not first.is_full())

	# El lancero del fondo.
	await _wait(0.5)
	var spear: Enemy
	for node in get_tree().get_nodes_in_group("enemies"):
		if second.to_local((node as Enemy).global_position).length() < 4.0:
			spear = node
	_check("Hay un lancero en el fondo del segundo canal", spear != null)
	spear.aggro_range = 0.0
	var life: float = spear.health.current
	await _put(second, Vector3(0.0, 0.1, -8.0))
	second.turn()
	var swept: bool = await _until(func() -> bool: return spear.state_name() == &"Swept", 4.0)
	_check("Al llenarlo, el agua se lo lleva", swept)
	await _until(func() -> bool: return spear.state_name() == &"Dazed", 7.0)
	_check("…y sale a una orilla, mareado y sin daño", spear.state_name() == &"Dazed" and spear.health.current == life and absf(second.to_local(spear.global_position).z) > 5.5)
	await _wait(2.0)
	# Persigue a Kael, que está en la otra orilla: no se mete en el agua.
	var side: float = signf(second.to_local(spear.global_position).z)
	await _put(second, Vector3(0.0, 0.1, -side * 8.0))
	spear.aggro_range = 40.0
	spear.alert()
	var wet: bool = await _until(func() -> bool: return spear.state_name() == &"Swept", 5.0)
	_check("Los enemigos no se meten solos en el agua", not wet)

	Story.mark_heard(StoryMarks.BOSS_ORME)
	Story.changed.emit()
	_check("Tras Orme, el agua baja marrón", (first._surface.material_override as ShaderMaterial).get_shader_parameter("water") == Canal.MUDDY)
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Mete a Kael en el agua llena desde una orilla: vuelve a esa orilla, sin daño y de pie.
func _swim(canal: Canal, side: float) -> void:
	var was: float = canal.level
	canal._set_level(1.0)
	await _put(canal, Vector3(0.0, 0.1, side * 6.5))
	var life: float = _player.health.current
	_player.global_position = canal.to_global(Vector3(0.0, -1.6, side * 2.6))
	_player.reset_physics_interpolation()
	var out: bool = await _until(func() -> bool: return _player.state_machine.current.name == &"Swept", 0.5)
	out = out and await _until(func() -> bool: return _player.state_machine.current.name == &"Ground", 5.0)
	await _wait(0.3)
	var at: Vector3 = canal.to_local(_player.global_position)
	_check("%s, orilla %d: el agua lo devuelve a su orilla %s" % [canal.canal_id, side, at.snappedf(0.1)], out and signf(at.z) == side and absf(at.z) > 5.5 and absf(at.y) < 0.3 and _player.is_on_floor())
	_check("…sin daño", _player.health.current == life)
	canal._set_level(was)


## Con un salto no se pasa: aunque caiga más allá de la mitad, vuelve a la orilla de la que venía.
func _jump_past(canal: Canal) -> void:
	await _put(canal, Vector3(0.0, 0.1, -6.5))
	_player.global_position = canal.to_global(Vector3(0.0, -1.6, 2.0))
	await _until(func() -> bool: return _player.state_machine.current.name == &"Swept", 0.5)
	await _until(func() -> bool: return _player.state_machine.current.name == &"Ground", 7.0)
	_check("Ni de un salto largo se pasa al otro lado", canal.to_local(_player.global_position).z < -5.5)


func _walk_to(canal: Canal, z: float) -> bool:
	return await _until(func() -> bool:
		var rig: Node3D = get_viewport().get_camera_3d()
		var way: Vector3 = canal.global_basis.z
		# El mando va según la cámara: se elige la tecla que lleva hacia el otro lado.
		var ahead: Vector3 = -rig.global_basis.z if rig else way
		for key: String in ["move_forward", "move_back"]:
			Input.action_release(key)
		Input.action_press("move_forward" if ahead.dot(way) > 0.0 else "move_back")
		return canal.to_local(_player.global_position).z > z, 8.0)


func _canal(id: StringName) -> Canal:
	return Canal.all.filter(func(c: Canal) -> bool: return c.canal_id == id)[0]


func _put(canal: Canal, local: Vector3) -> void:
	_player.global_position = canal.to_global(local)
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	if _player.state_machine.current.name != &"Ground":
		_player.state_machine.transition_to(&"Ground")
	await _wait(0.3)


func _until(done: Callable, seconds: float) -> bool:
	var left: float = seconds
	while left > 0.0:
		if done.call():
			return true
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	return done.call()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
