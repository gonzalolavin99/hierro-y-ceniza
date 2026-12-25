extends Node
## Prueba automática de los créditos: suben enteros y acaban solos, A los acelera, Esc los salta, no abren el menú de pausa,
## no cuentan que hay otro final, y nombran lo que pide CREDITOS.md. Ejecutar: Godot --headless --path game res://tests/credits_test.tscn

var _failures: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var credits: Credits = _open()
	await _wait(0.5)
	var top: float = credits._column.position.y
	_check("Empiezan por debajo de la pantalla", top > 0.0)
	await _wait(0.5)
	var slow: float = top - credits._column.position.y
	Input.action_press("ui_accept")
	top = credits._column.position.y
	await _wait(0.5)
	Input.action_release("ui_accept")
	_check("Suben, y con A más deprisa", slow > 5.0 and top - credits._column.position.y > slow * 2.0)
	var pause := InputEventAction.new()
	pause.action = "pause"
	pause.pressed = true
	Input.parse_input_event(pause)
	await _wait(0.1)
	_check("Start no abre el menú de pausa", not Camps.pause_menu.is_open())
	Engine.time_scale = 12.0
	for i in 200:
		if credits.done:
			break
		await _wait(0.05)
	Engine.time_scale = 1.0
	_check("Acaban solos", credits.done)
	credits.free()
	credits = _open()
	await _wait(0.1)
	var back := InputEventAction.new()
	back.action = "ui_cancel"
	back.pressed = true
	Input.parse_input_event(back)
	await _wait(0.1)
	_check("Esc los salta", credits.done)
	var text: String = str(Credits.BLOCKS).to_lower()
	_check("No dicen que haya otro final", not text.contains("final"))
	for name in ["godot", "mixamo", "kokoro"]:
		_check("Nombran a %s" % name, text.contains(name))
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _open() -> Credits:
	var credits := (load(GameInfo.CREDITS_SCENE) as PackedScene).instantiate() as Credits
	credits.dry_run = true
	add_child(credits)
	return credits


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
