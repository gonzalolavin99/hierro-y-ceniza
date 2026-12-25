extends Node
## Prueba automática de las pisadas: Kael pisa al correr (no quieto), más seguido corriendo que agachado; suenan a
## tierra, madera o piedra según el suelo; también los soldados.
## Ejecutar: Godot --headless --path game res://tests/footsteps_test.tscn

var _failures: int = 0
var _player: Player
var _steps: Footsteps


func _ready() -> void:
	SaveGame.path = "user://save_footsteps_test.json"
	add_child(load("res://scenes/levels/iron_pass.tscn").instantiate())
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
	await _wait(0.6)
	_player = get_tree().get_first_node_in_group("player") as Player
	_steps = _of(_player)
	var before: int = _steps.count
	await _wait(0.6)
	_check("Quieto no hay pisadas", _steps.count == before)
	var run: int = await _walk(1.5)
	_check("Corriendo pisa (%d en 1,5 s), en tierra" % run, run >= 4 and run <= 8 and _steps.last_surface == &"earth")
	_check("Al trote no levanta polvo", _steps.scuffs == 0)
	_player.crouching = true
	var sneak: int = await _walk(1.5)
	_check("Agachado, menos pasos (%d)" % sneak, sneak >= 1 and sneak < run)
	_player.crouching = false
	await _place(Vector3(25.0, 1.9, 37.0))
	_check("La rampa del arquero suena a madera", _steps.surface_under() == &"wood")
	await _place(Vector3(-15.0, 0.1, -14.0))
	_check("El bosque, a hierba", _steps.surface_under() == &"grass")
	await _place(Vector3(5.0, 0.1, -18.0))
	_check("…y su sendero, a tierra", _steps.surface_under() == &"earth")
	await _place(Vector3(0.0, 4.1, -90.0))
	_check("La fortaleza suena a piedra", _steps.surface_under() == &"stone")
	await _place(IronPassLayout.ARENA_AT + Vector3(0, 0.1, 0))
	_check("El patio de Varga, también (%s)" % _steps.surface_under(), _steps.surface_under() == &"stone")
	before = _steps.count
	_player.global_position += Vector3.UP * 1.5
	await _wait(1.0)
	_check("Al caer suena la caída y levanta polvo", _steps.count == before + 1 and _steps.scuffs == 1)
	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemies")
	_check("Los soldados también pisan; Bram tiene las suyas", enemies.all(func(e: Node) -> bool: return (_of(e) != null) == ((e as Enemy).heavy_step <= 0.0)))
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _of(node: Node) -> Footsteps:
	for child in node.get_children():
		if child is Footsteps:
			return child
	return null


func _walk(seconds: float) -> int:
	await _place(Vector3(1.0, 0.1, 64.0))  # Con sitio para correr hacia donde mira la cámara.
	var before: int = _steps.count
	Input.action_press("move_forward")
	await _wait(seconds)
	Input.action_release("move_forward")
	var steps: int = _steps.count - before
	await _wait(0.4)
	return steps


func _place(at: Vector3) -> void:
	_player.global_position = Relief.to_world(at)
	_player.velocity = Vector3.ZERO
	await _wait(0.4)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
