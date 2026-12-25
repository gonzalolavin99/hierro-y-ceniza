extends Node
## Prueba automática de los hombres de Aren (Acto IV, docs/20 §4): el veterano para de frente, contesta con el escudo y
## guarda su sitio (no persigue lejos, y al volver ofrece trato otra vez); el corneta se aparta, toma aire y toca: acuden
## los suyos con la guardia entera; un golpe a tiempo lo interrumpe.
## Ejecutar: Godot --headless --path game res://tests/cordon_test.tscn

const TEST_PATH: String = "user://save_cordon_test.json"

var _failures: int = 0
var _player: Player


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	add_child(load("res://scenes/levels/frontier.tscn").instantiate())
	await _wait(0.4)
	_player = get_tree().get_first_node_in_group("player") as Player
	_player.health.max_health = 100000.0
	_player.health.heal(100000.0)
	var guards: Array = get_tree().get_nodes_in_group("enemies").filter(func(e: Enemy) -> bool: return e.cordon)
	guards.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.z < b.global_position.z)
	var veteran: Enemy = guards[0]
	var post: Vector3 = veteran.global_position
	_check("El primero es un veterano, con escudo", veteran.display_name == "Veterano del cordón" and veteran.shield)
	_put(post + Vector3(0, 0.1, -1.6))
	veteran.alert()
	await _wait(0.4)
	veteran.state_machine.transition_to(&"Idle", {"wait": 50.0})
	veteran.model.rotation.y = 0.0
	var health: float = veteran.health.current
	var answered: bool = false
	for i in 4:
		_check("Golpe %d: de frente lo para" % (i + 1), veteran.receive_hit(_player.make_hit(20.0, 12.0)) == HitData.Result.BLOCKED)
		await get_tree().physics_frame
		answered = answered or veteran.state_name() == &"Attack"
	_check("…sin perder vida, y contesta", is_equal_approx(veteran.health.current, health) and answered)

	# Se lo lleva lejos: vuelve a su puesto.
	veteran.global_position = post + Vector3(0, 0, -13.6)
	veteran.reset_physics_interpolation()
	veteran.state_machine.transition_to(&"Chase")
	_put(post + Vector3(0, 0.1, -15.4 + 1.0))
	_player.global_position = post + Vector3(6.0, 0.1, -15.0)
	await _wait(0.3)
	_check("Lejos de su puesto deja de perseguir", veteran.returning and not veteran.alerted)
	await _wait(6.5)
	_check("…y vuelve a él (a %.1f m)" % veteran.global_position.distance_to(post), veteran.global_position.distance_to(post) < 1.0 and not veteran.returning)

	_check("Un paso de la animación nunca lanza a nadie", Mannequin.step_velocity(Vector3(0, 0, 0.3), 0.0004).length() <= Mannequin.MAX_STEP_SPEED + 0.01 and is_equal_approx(Mannequin.step_velocity(Vector3(0, 0, 0.05), 0.0166667).z, 3.0))

	# El corneta y los de la puerta.
	var horn: Corneta = guards.filter(func(e: Enemy) -> bool: return e is Corneta)[0]
	var others: Array[Enemy] = horn.listeners()
	_check("Al corneta lo oirían los de la puerta (%d)" % others.size(), others.size() == 3)
	for other in others:
		other.posture.add(40.0)
	_put(horn.global_position + Vector3(0, 0.1, -7))
	await _wait(0.3)
	horn.alert()
	await _until(func() -> bool: return horn.state_name() == &"Horn", 2.0)
	_check("Al empezar la pelea, se aparta a tocar", horn.state_name() == &"Horn" and not horn.can_block)
	await _until(func() -> bool: return horn.horn.visible, 2.0)
	horn.receive_hit(_player.make_hit(8.0, 5.0))
	await get_tree().physics_frame
	_check("Un golpe a tiempo lo interrumpe (%s)" % horn.state_name(), horn.state_name() == &"Recoil" and not horn.horn.visible and horn.can_block)
	for other in others:
		other.reset_to_post()
		other.posture.add(40.0)
	horn.respawn()
	horn.alert()
	horn.state_machine.transition_to(&"Horn")
	await _until(func() -> bool: return others.all(func(e: Enemy) -> bool: return e.alerted and e.called_until > 0.0), 5.0)
	_check("Si lo dejan, toca: acuden todos con la guardia entera", others.all(func(e: Enemy) -> bool: return e.alerted and e.called_until > Squad.clock() and e.posture.current < 5.0))
	_check("Suena el cuerno", ResourceLoader.exists("res://assets/audio/sfx/horn_1.wav") and Sfx.VOLUMES.has(&"horn"))
	var looters: Array = get_tree().get_nodes_in_group("enemies").filter(func(e: Enemy) -> bool: return e.display_name == "Saqueador")
	_check("Los saqueadores no acuden", looters.all(func(e: Enemy) -> bool: return e.called_until < 0.0))
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _put(at: Vector3) -> void:
	_player.global_position = at
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	Squad.update_sleep()


func _until(ready: Callable, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0 and not ready.call():
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
