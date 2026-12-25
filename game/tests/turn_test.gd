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
	# Un tajo tras girar 90° avanza igual que sin girar. (La animación de Mixamo ya da un pasito de lado, unos 6 cm:
	# por eso se compara con el mismo tajo y no con una línea recta.)
	var straight: Vector3 = await _slash(player, Vector3.RIGHT)
	var turned: Vector3 = await _slash(player, Vector3.FORWARD)
	_check("El giro no tuerce el avance del tajo (%.2f m; diferencia %.3f)" % [turned.length(), turned.distance_to(straight)], turned.distance_to(straight) < 0.03)
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Lo que avanza un tajo hacia la derecha si antes miraba hacia `before`. El giro del cuerpo se deja parado a medias
## durante todo el tajo: en los 0,1 s que dura de verdad casi no hay avance y un error no se notaría.
func _slash(player: Player, before: Vector3) -> Vector3:
	player.snap_facing(before)
	await _wait(1.5)
	var from: Vector3 = player.global_position
	player.snap_facing(Vector3.RIGHT)
	player.state_machine.transition_to(&"Attack", {"move": &"light_1"})
	player.body._turn_speed = 0.0
	for i in 30:
		await get_tree().physics_frame
	player.body._turn_speed = PI / Mannequin.TURN_SECONDS
	var moved: Vector3 = player.global_position - from
	moved.y = 0.0
	return moved


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
