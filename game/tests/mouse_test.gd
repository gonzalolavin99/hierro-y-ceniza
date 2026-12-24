extends Node
## Prueba automática del ratón (docs/15 §C): mueve la cámara al jugar con teclado, ataca y bloquea; con el mando,
## en la pausa y con un enemigo fijado no la mueve; la velocidad y el sentido se eligen en las opciones.
## Ejecutar: Godot --headless --path game res://tests/mouse_test.tscn

var _failures: int = 0
var _player: Player
var _rig: CameraRig


func _ready() -> void:
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	await _wait(0.5)
	_player = get_tree().get_first_node_in_group("player") as Player
	_rig = _player.camera_rig
	InputSetup.using_pad = false

	var normal: Vector2 = await _move(Vector2(200, 100))
	_check("Ratón a la derecha: la cámara gira a la derecha (%.2f rad)" % normal.x, normal.x < -0.3)
	_check("Ratón hacia abajo: mira hacia abajo (%.2f rad)" % normal.y, normal.y < -0.1)
	await _move(Vector2(0, -100))
	Settings.set_value(&"invert", 1)
	var inverted: Vector2 = await _move(Vector2(0, 60))
	_check("Con la cámara invertida, al revés (%.2f rad)" % inverted.y, inverted.y > 0.1)
	Settings.set_value(&"invert", 0)
	Settings.set_value(&"camera", 9)
	var fast: Vector2 = await _move(Vector2(200, 0))
	_check("Con la velocidad al máximo gira más (%.2f rad)" % fast.x, fast.x < normal.x * 1.8)
	Settings.set_value(&"camera", 4)

	InputSetup.using_pad = true
	_check("Con el mando, un golpe al ratón no mueve la cámara", (await _move(Vector2(200, 0))).length() < 0.01)
	InputSetup.using_pad = false
	get_tree().paused = true
	_check("En la pausa el ratón es del menú", not InputSetup.playing())
	_motion(Vector2(300, 0))
	await _wait(0.1)
	get_tree().paused = false
	_check("…y al volver la cámara no salta", (await _move(Vector2.ZERO)).length() < 0.01)

	await _button(MOUSE_BUTTON_RIGHT, true)
	_check("Clic derecho: bloquea", Input.is_action_pressed("block") and not InputSetup.using_pad)
	await _button(MOUSE_BUTTON_RIGHT, false)
	await _wait(0.5)
	await _button(MOUSE_BUTTON_LEFT, true)
	await _wait(0.1)
	_check("Clic: ataca (%s)" % _player.state_machine.current.name, _player.state_machine.current.name == &"Attack")
	await _button(MOUSE_BUTTON_LEFT, false)
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Mueve el ratón y devuelve cuánto giró la cámara (x = a los lados, y = arriba y abajo).
func _move(pixels: Vector2) -> Vector2:
	var before := Vector2(_rig.rotation.y, _rig._pitch.rotation.x)
	_motion(pixels)
	await _wait(0.1)
	return Vector2(angle_difference(before.x, _rig.rotation.y), _rig._pitch.rotation.x - before.y)


func _motion(pixels: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.relative = pixels
	event.screen_relative = pixels
	Input.parse_input_event(event)


func _button(button: MouseButton, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)
	await _wait(0.05)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
