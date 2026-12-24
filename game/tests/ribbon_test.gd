extends Node
## Prueba automática de la cinta de Lira (docs/15 §G, 7c): cuelga de la muñeca de Kael, se queda atrás al correr, no se
## estira y se recoloca al reaparecer. Ejecutar: Godot --headless --path game res://tests/ribbon_test.tscn

var _failures: int = 0
var _tail: RibbonTail


func _ready() -> void:
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	await _wait(1.0)
	var player := get_tree().get_first_node_in_group("player") as Player
	_tail = player.body.find_child("RibbonTail", true, false)
	_check("Kael lleva la cinta con su cabo suelto", _tail != null and _tail.points.size() == RibbonTail.POINTS)
	_check("Quieto, cuelga hacia abajo (%.2f)" % _lean(), _lean() < 0.35)
	Input.action_press("move_forward")
	var most: float = 0.0
	var longest: float = 0.0
	for i in 60:
		await get_tree().process_frame
		await _wait(0.016)
		longest = maxf(longest, _length())
		if i > 20:
			var trail: Vector3 = _tail.points[-1] - _tail.points[0]
			most = maxf(most, -trail.dot(player.velocity.normalized()) / _length())
	Input.action_release("move_forward")
	_check("Corriendo se queda atrás (%.2f)" % most, most > 0.4)
	var rest: float = RibbonTail.SPACING * (RibbonTail.POINTS - 1)
	_check("No se estira (%.2f m de %.2f)" % [longest, rest], longest < rest * 1.4)
	player.global_position += Vector3(20, 0, 0)
	player.reset_physics_interpolation()
	await _wait(0.3)
	_check("Al reaparecer lejos, va con él", _tail.points[-1].distance_to(player.global_position) < 2.5)
	_check("Los soldados no la llevan", get_tree().get_nodes_in_group("enemies").all(func(e: Node) -> bool: return (e.find_child("LeftWrist", true, false) != null) == (e.name == &"Varga")))
	for path in DirAccess.get_files_at("res://scenes/enemies"):
		if not path.ends_with(".tscn"):
			continue
		var enemy: Node = (load("res://scenes/enemies/" + path) as PackedScene).instantiate()
		for body in enemy.find_children("*", "Mannequin", true, false):
			_check("%s: la cinta azul solo la lleva Varga, como Kael" % path, (body as Mannequin).ribbon == (path == "varga.tscn"))
		enemy.free()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Cuánto se aparta de la vertical (0 = colgando recta).
func _lean() -> float:
	var hang: Vector3 = (_tail.points[-1] - _tail.points[0]).normalized()
	return Vector2(hang.x, hang.z).length()


func _length() -> float:
	var total: float = 0.0
	for i in range(1, _tail.points.size()):
		total += _tail.points[i].distance_to(_tail.points[i - 1])
	return total


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
