extends Node
## Prueba automática del ballestero (docs/19 §4): se queda tras su escudo y dispara; el virote, parado con la guardia, sube
## casi toda la postura y desviado casi nada; recarga mucho rato, expuesto; el escudo para los golpes de frente, se tira de
## una patada y vuelve al descansar.
## Ejecutar: Godot --headless --path game res://tests/crossbow_test.tscn

var _failures: int = 0
var _player: Player
var _foe: Enemy


func _ready() -> void:
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	_player = get_tree().get_first_node_in_group("player") as Player
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
		(node as Enemy).global_position += Vector3(0.0, 0.0, -90.0)
	_foe = (load("res://scenes/enemies/crossbowman.tscn") as PackedScene).instantiate()
	_foe.position = Vector3(0.0, 0.0, -10.0)
	_foe.rotation.y = PI  # Mira al sur, a Kael.
	add_child(_foe)
	await _put(Vector3(0.0, 0.1, 0.0))
	await _wait(0.4)
	var post: Vector3 = _foe.global_position
	_check("Planta el escudo delante", _foe.pavise.standing and _foe.pavise.global_position.z > post.z + 0.6)

	# Guardia quieta: casi toda la postura, sin daño.
	_check("Dispara", await _until(func() -> bool: return _foe.state_name() == &"Shoot", 6.0))
	var results: Array[int] = []
	var life: float = _player.health.current
	_player.deflect_timer = 0.0
	Input.action_press("block")
	await _until(func() -> bool: return _player.posture.current > 1.0, 4.0)
	_check("Parado con la guardia: %.0f de %.0f de postura, sin daño" % [_player.posture.current, _player.posture.max_posture],
			_player.posture.current > _player.posture.max_posture * 0.7 and not _player.posture.is_broken and _player.health.current == life)
	Input.action_release("block")
	var shoot := _foe.state_machine.current as EnemyCrossbowShoot
	_check("Luego recarga", await _until(func() -> bool: return shoot.is_reloading(), 2.0))
	var start: int = Engine.get_physics_frames()
	_foe.posture.reset()
	var exposed: float = await _hit(false, post + Vector3(0.0, 0.0, -1.5))
	_check("…expuesto: un golpe le sube toda la postura", is_equal_approx(exposed, 20.0))
	await _until(func() -> bool: return not shoot.is_reloading(), 6.0)
	var took: float = (Engine.get_physics_frames() - start) / 60.0
	_check("…durante mucho rato (%.1f s)" % took, took > 2.8)
	_check("No se ha movido de detrás del escudo", _foe.global_position.distance_to(post) < 0.4)

	# Desvío a tiempo.
	_player.posture.reset()
	await _until(func() -> bool: return not get_tree().get_nodes_in_group("enemy_projectiles").is_empty(), 8.0)
	Input.action_press("block")
	_player.state_machine.transition_to(&"Block")
	for i in 3:
		await get_tree().physics_frame
	_player.deflect_timer = 1.0  # Como pulsada justo antes de que llegue.
	await _until(func() -> bool: return get_tree().get_nodes_in_group("enemy_projectiles").is_empty(), 2.0)
	_check("Desviado a tiempo: %.0f de postura" % _player.posture.current, _player.posture.current < 25.0 and _player.health.current == life)
	Input.action_release("block")

	# El escudo.
	_foe.health.heal(500.0)
	_foe.posture.reset()
	await _hit(false, post + Vector3(0.0, 0.0, 2.5))
	_check("De frente, el escudo lo para todo", _foe.health.current == _foe.health.max_health and _foe.posture.current == 0.0)
	await _hit(true, post + Vector3(0.0, 0.0, 2.0))
	_check("Una patada lo tira y lo deja expuesto", not _foe.pavise.standing and _foe.state_name() == &"Recoil")
	await _hit(false, post + Vector3(0.0, 0.0, 2.0))
	_check("…y sin escudo, le duele", _foe.health.current < _foe.health.max_health)
	_foe.reset_to_post()
	await _wait(0.2)
	_check("Al descansar, el escudo vuelve a estar en pie", _foe.pavise.standing and not _foe.pavise._shape.disabled)
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Un golpe de Kael desde `from`. Devuelve la postura que sube.
func _hit(kick: bool, from: Vector3) -> float:
	var back: Vector3 = _player.global_position
	var before: float = _foe.posture.current
	_player.global_position = from
	var data := HitData.create(_player, 10.0, 20.0)
	data.guard_break = kick
	_foe.receive_hit(data)
	_player.global_position = back
	return _foe.posture.current - before


func _put(at: Vector3) -> void:
	_player.global_position = at
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	_player.snap_facing(Vector3.FORWARD)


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
