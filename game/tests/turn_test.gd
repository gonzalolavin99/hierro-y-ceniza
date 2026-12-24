extends Node
## Prueba automática de los giros (docs/15 §G, 7c): al encararse de golpe, el juego usa ya la dirección nueva, pero el
## cuerpo recorre el giro en 0,1 s; el avance del tajo no se tuerce.
## Ejecutar: Godot --headless --path game res://tests/turn_test.tscn

var _failures: int = 0


func _ready() -> void:
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	await _wait(0.5)
	var player := get_tree().get_first_node_in_group("player") as Player
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
	player.snap_facing(Vector3.FORWARD)
	await _wait(0.3)
	var body: Mannequin = player.body
	await get_tree().physics_frame
	player.snap_facing(Vector3.BACK)
	_check("La dirección cambia al momento", player.get_facing().dot(Vector3.BACK) > 0.99)
	_check("…pero el cuerpo todavía mira al otro lado", (-body.global_basis.z).dot(Vector3.FORWARD) > 0.99)
	await _wait(0.05)
	var half: float = absf(body.rotation.y)
	_check("A los 0,05 s va por la mitad (%.1f rad)" % half, half > 0.5 and half < 2.7)
	await _wait(0.1)
	_check("A los 0,15 s ya ha girado", is_zero_approx(body.rotation.y))
	# Un tajo tras girar 90°: avanza recto hacia donde mira.
	player.snap_facing(Vector3.FORWARD)
	await _wait(0.3)
	var from: Vector3 = player.global_position
	player.snap_facing(Vector3.RIGHT)
	player.state_machine.transition_to(&"Attack", {"move": &"light_1"})
	var aim: Vector3 = player.get_facing()
	await _wait(0.5)
	var moved: Vector3 = player.global_position - from
	moved.y = 0.0
	_check("El avance del tajo va recto (%.2f m, desvío %.2f)" % [moved.length(), absf(moved.cross(aim).y)], moved.length() < 0.05 or absf(moved.cross(aim).y) < 0.03)
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
