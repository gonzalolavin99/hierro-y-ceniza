extends Node
## Prueba automática del zapador (docs/19 §4): el mazazo que falla levanta una onda que hiere a quien pisa el suelo y pasa
## por debajo del que salta; la maza queda clavada; parado o desviado no hay onda.
## Ejecutar: Godot --headless --path game res://tests/sapper_test.tscn

var _failures: int = 0
var _player: Player
var _foe: Enemy


func _ready() -> void:
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	_player = get_tree().get_first_node_in_group("player") as Player
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
		(node as Enemy).global_position += Vector3(0.0, 0.0, -90.0)
	_foe = (load("res://scenes/enemies/sapper.tscn") as PackedScene).instantiate()
	add_child(_foe)
	_foe.idle_wait = Vector2(99.0, 99.0)
	_foe.attack_range = 99.0  # Que no se acerque solo entre prueba y prueba.
	await _set_up(3.8)
	_check("Lleva la maza y postura de peso", _foe.body.weapon == Mannequin.Weapon.MAUL and _foe.body.acting.manner == &"heavy")

	_foe.state_machine.transition_to(&"Attack", {"pattern": &"sapper_slam", "delay": 0.0})
	var life: float = _player.health.current
	_check("Si falla, sale la onda", await _until(func() -> bool: return _waves() == 1, 3.0))
	await _until(func() -> bool: return _waves() == 0, 2.0)
	_check("De pie, la onda hiere una vez (%.0f)" % (life - _player.health.current), is_equal_approx(life - _player.health.current, GroundWave.DAMAGE * _foe.damage_scale))
	_check("…y la maza queda clavada", _foe.state_name() == &"Recoil")

	await _set_up(3.8)
	_foe.state_machine.transition_to(&"Attack", {"pattern": &"sapper_slam", "delay": 0.0})
	await _until(func() -> bool: return _waves() == 1, 3.0)
	life = _player.health.current
	_player.do_jump()
	_player.state_machine.transition_to(&"Air")
	await _until(func() -> bool: return _waves() == 0, 2.0)
	_check("Saltando, pasa por debajo", _player.health.current == life)

	await _set_up(1.8)
	_foe.state_machine.transition_to(&"Attack", {"pattern": &"sapper_slam", "delay": 0.0})
	_player.health.heal(999.0)
	var waves: Array[int] = [0]
	Input.action_press("block")
	await _until(func() -> bool:
		waves[0] = maxi(waves[0], _waves())
		return _foe.state_name() != &"Attack", 4.0)
	Input.action_release("block")
	_check("Parado con la guardia no hay onda", waves[0] == 0 and _player.posture.current > 0.0)

	for pattern: StringName in [&"sapper_swing", &"sapper_double"]:
		await _set_up(1.8)
		_player.health.heal(999.0)
		life = _player.health.current
		_foe.state_machine.transition_to(&"Attack", {"pattern": pattern, "delay": 0.0})
		await _until(func() -> bool: return _foe.state_name() != &"Attack", 5.0)
		_check("%s alcanza a quien se queda quieto" % pattern, _player.health.current < life)
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _waves() -> int:
	return get_tree().get_nodes_in_group("ground_waves").size()


func _set_up(gap: float) -> void:
	_foe.state_machine.transition_to(&"Idle", {"wait": 99.0})
	_foe.global_position = Vector3(0.0, 0.0, -gap)
	_foe.model.rotation.y = PI
	_foe.reset_physics_interpolation()
	_player.posture.reset()
	_player.global_position = Vector3(0.0, 0.05, 0.0)
	_player.velocity = Vector3.ZERO
	_player.push = Vector3.ZERO
	_player.reset_physics_interpolation()
	_player.snap_facing(Vector3.FORWARD)
	if _player.state_machine.current.name != &"Ground":
		_player.state_machine.transition_to(&"Ground")
	await get_tree().create_timer(0.7).timeout


func _until(done: Callable, seconds: float) -> bool:
	var left: float = seconds
	while left > 0.0:
		if done.call():
			return true
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	return done.call()


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
