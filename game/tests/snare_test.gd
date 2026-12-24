extends Node
## Prueba automática de los cepos (Hito 11, paso 5): sujetan a Kael y le quitan algo de vida, nunca lo matan; se
## saltan, se cruzan con el paso rápido y se desarman de un tajo; atrapan a los enemigos (al que los conoce, solo si lo
## empujan); al reiniciar el mundo vuelven a montarse, y los dejados en combate desaparecen.
## Ejecutar: Godot --headless --path game res://tests/snare_test.tscn

var _player: Player
var _enemy: Enemy
var _failures: int = 0


func _ready() -> void:
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	await _wait(0.5)
	_player = get_tree().get_first_node_in_group("player") as Player
	_enemy = get_tree().get_first_node_in_group("enemies") as Enemy
	_enemy.aggro_range = 0.0
	_enemy.state_machine.transition_to(&"Idle", {"wait": 100.0})
	var home: Vector3 = _player.global_position

	# 1. Pisarlo.
	var snare := _place(home + Vector3(0.0, 0.0, -3.0))
	var life: float = _player.health.current
	await _wait(0.3)
	_check("Montado, no salta solo", snare.is_armed())
	_put(_player, snare.global_position)
	await _wait(0.2)
	_check("Sujeta a Kael", _state() == &"Snared" and not snare.is_armed())
	_check("…y le quita algo de vida", is_equal_approx(_player.health.current, life - Snare.DAMAGE))
	var held: Vector3 = _player.global_position
	Input.action_press("move_forward")
	await _wait(0.6)
	_check("…sin dejarlo andar", _player.global_position.distance_to(held) < 0.1)
	await _wait(0.8)
	Input.action_release("move_forward")
	_check("Luego se suelta y anda", _state() != &"Snared" and _player.global_position.distance_to(held) > 0.3)
	_put(_player, snare.global_position)
	await _wait(0.3)
	_check("Un cepo ya saltado no vuelve a morder", _state() != &"Snared")

	# 2. Nunca mata, y un golpe lo saca del cepo.
	_player.health.current = 5.0
	snare.on_world_reset()
	_check("Al reiniciar el mundo vuelve a estar montado", snare.is_armed())
	await _wait(0.2)
	_check("Con un hilo de vida, no mata", _state() == &"Snared" and _player.health.current >= 1.0 and not _player.is_dead())
	_player.health.heal(1000.0)
	_player.receive_hit(HitData.create(_enemy, 10.0, 5.0))
	_check("Un golpe lo saca del cepo", _state() == &"Hitstun")
	await _wait(0.8)

	# 3. Saltarlo y cruzarlo con el paso rápido.
	_put(_player, home)
	snare.on_world_reset()
	_put(_player, snare.global_position + Vector3.UP * 0.6)
	_player.velocity.y = 4.0
	await _wait(0.15)
	_check("En el aire no lo pisa", snare.is_armed())
	_put(_player, home)
	_player.invulnerable = true
	_put(_player, snare.global_position)
	await _wait(0.15)
	_check("El paso rápido lo cruza", snare.is_armed())
	_put(_player, home)
	_player.invulnerable = false

	# 4. Desarmarlo con un tajo de verdad.
	_put(_player, snare.global_position + Vector3(0.0, 0.0, 1.5))
	_player.snap_facing(Vector3.FORWARD)
	await _wait(0.2)
	_player.state_machine.transition_to(&"Attack")
	await _wait(0.8)
	_check("Un tajo lo desarma", not snare.is_armed() and _state() != &"Snared")

	# 5. Enemigos.
	_put(_player, home + Vector3(0.0, 0.0, 6.0))
	snare.on_world_reset()
	var hp: float = _enemy.health.current
	_put(_enemy, snare.global_position)
	await _wait(0.2)
	_check("Atrapa a un soldado, que queda expuesto", _enemy.state_name() == &"Dazed" and _enemy.health.current < hp and _enemy.posture.current > 0.0)
	_enemy.reset_to_post()
	_enemy.knows_snares = true
	snare.on_world_reset()
	_put(_enemy, snare.global_position)
	await _wait(0.2)
	_check("Quien sabe de cepos no pisa los suyos", snare.is_armed())
	_enemy.push = Vector3(3.0, 0.0, 0.0)
	await _wait(0.1)
	_check("…salvo que lo empujen", not snare.is_armed() and _enemy.state_name() == &"Dazed")

	# 6. Los que se dejan en combate.
	var dropped: Snare = Snare.drop(_player.get_parent(), home + Vector3(5.0, 0.0, 0.0))
	_check("Uno recién dejado tarda en montarse", dropped != null and not dropped.is_armed())
	await _wait(Snare.ARM_TIME + 0.1)
	_check("…y luego muerde", dropped.is_armed())
	Camps.reset_world()
	await _wait(0.1)
	_check("Al reiniciar el mundo desaparece", not is_instance_valid(dropped))
	_check("Sin suelo debajo no hay cepo", Snare.drop(_player.get_parent(), Vector3(0.0, 60.0, 0.0)) == null)
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _place(at: Vector3) -> Snare:
	var snare := Snare.new()
	_player.get_parent().add_child(snare)
	snare.global_position = Vector3(at.x, 0.0, at.z)
	return snare


func _put(who: CharacterBody3D, at: Vector3) -> void:
	who.global_position = at
	who.velocity = Vector3.ZERO
	who.reset_physics_interpolation()


func _state() -> StringName:
	return _player.state_machine.current.name


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
