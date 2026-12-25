extends Node
## Prueba automática de bajar la espada (Acto IV, docs/20 §3): los hombres de Aren dan el alto; con la espada bajada
## Kael camina entre ellos y nadie lo ataca; sacarla otra vez no es una pelea, pero golpear a uno sí; los saqueadores no
## entienden de treguas; lejos de todos, Kael la recupera solo.
## Ejecutar: Godot --headless --path game res://tests/truce_test.tscn

const TEST_PATH: String = "user://save_truce_test.json"

var _failures: int = 0
var _said: Array[StringName] = []
var _player: Player


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	add_child(load("res://scenes/levels/frontier.tscn").instantiate())
	await _wait(0.4)
	_player = get_tree().get_first_node_in_group("player") as Player
	Voice.spoken.connect(func(_speaker: StringName, event: StringName, _id: String) -> void: _said.append(event))
	var truce := find_children("*", "Truce", true, false)[0] as Truce
	var guards: Array = get_tree().get_nodes_in_group("enemies").filter(func(e: Enemy) -> bool: return e.cordon)
	guards.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.z < b.global_position.z)
	var first: Enemy = guards[0]
	_check("Lejos de todos no hay aviso", not truce.offers_interaction(_player))
	_put(first.global_position + Vector3(0, 0.1, -9))
	await _wait(0.6)
	_check("El primero da el alto sin atacar (%s)" % first.state_name(), first.state_name() == &"Warn" and first.has_warned and not first.alerted)
	_check("…y sale «Bajar la espada»", truce.offers_interaction(_player) and _player.interaction_nearby())
	await _tap("interact")
	_check("Kael la envaina, y no da una patada", _player.sword_lowered and _player.body.is_sheathed() and _player.state_machine.current.name == &"Ground")

	Input.action_press("move_forward")
	await _wait(0.8)
	var speed: float = Vector2(_player.velocity.x, _player.velocity.z).length()
	Input.action_release("move_forward")
	_check("Camina, no corre (%.1f m/s)" % speed, speed > 1.0 and speed < 3.2)
	_put(first.global_position + Vector3(1.2, 0.1, 0))
	await _wait(7.0)
	_check("El que dio el alto se lo agradece", _said.has(&"thanks"))
	_check("Pegado a él, y mucho rato: nadie ataca", guards.all(func(e: Enemy) -> bool: return not e.alerted))
	for guard: Enemy in guards:
		_put(Relief.to_world(Relief.to_plan(guard.global_position) + Vector3(1.6, 0.15, -1.5)))
		await _wait(0.5)
	_check("Se cruza entre todos (%d) sin una pelea" % guards.size(), _player.sword_lowered and guards.all(func(e: Enemy) -> bool: return not e.alerted))

	_put(Vector3(0, 0.1, 140))
	await _wait(2.0)
	_check("Lejos de ellos, la recupera solo", not _player.sword_lowered and not _player.body.is_sheathed())

	_put(first.global_position + Vector3(0, 0.1, -8))
	await _wait(0.6)
	await _tap("interact")
	await _tap("jump")
	await _wait(0.2)
	_check("Saltar la saca", not _player.sword_lowered)
	await _wait(0.8)
	_check("…pero sacarla no es atacar", not first.alerted)
	await _tap("interact")
	_check("Se puede volver a bajar", _player.sword_lowered)
	_player.raise_sword()
	first.receive_hit(_player.make_hit(10.0, 10.0))
	await _wait(0.2)
	_check("Golpear a uno sí es una pelea, y ya no hay trato", first.alerted and not truce.offers_interaction(_player))

	var looter: Enemy = get_tree().get_nodes_in_group("enemies").filter(func(e: Enemy) -> bool: return e.display_name == "Saqueador")[0]
	_player.restore()
	_player.lower_sword()
	_put(looter.global_position + Vector3(0, 0.1, -5))
	for i in 12:  # Están hablando de lo que huele; al verlo, atacan.
		await _wait(0.4)
		if looter.alerted:
			break
	_check("Los saqueadores no entienden de treguas", not looter.cordon and looter.alerted and looter.has_target())
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _put(at: Vector3) -> void:
	_player.global_position = at
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	Squad.update_sleep()


func _tap(action: String) -> void:
	Input.action_press(action)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(action)
	await _wait(0.1)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
