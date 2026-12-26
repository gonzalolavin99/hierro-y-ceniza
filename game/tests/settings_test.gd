extends Node
## Prueba automática de las opciones (Hito 9, paso 6b): cambian el juego al momento, se guardan y se vuelven a leer
## (con copia si el archivo se rompe), y se manejan con mando o teclado en la pausa y en el menú principal.
## Ejecutar: Godot --headless --path game res://tests/settings_test.tscn

const TEST_PATH: String = "user://settings_test.cfg"

var _failures: int = 0
var _subtitles: int = 0


func _ready() -> void:
	SaveGame.path = "user://save_settings_test.json"
	Settings.path = TEST_PATH
	Settings.force_active = true
	_erase()
	Settings.load_file()
	await _run()
	_erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _run() -> void:
	# 1. De serie, y volumen por canal.
	_check("Sin archivo, todo de serie", Settings.value(&"music") == 10 and Settings.value(&"blood") == 1 and Settings.value(&"graphics") == 1)
	_check("Volumen al tope = 0 dB", is_zero_approx(AudioMix.volume(AudioMix.MUSIC)))
	Settings.set_value(&"music", 0)
	_check("Con la música a 0 no suena música", _muted(AudioMix.MUSIC) and not _muted(AudioMix.VOICE) and not _muted(AudioMix.SFX))
	Settings.set_value(&"music", 5)
	await _wait(0.3)
	var half: float = AudioMix.volume(AudioMix.MUSIC)
	_check("Con la música a la mitad suena más baja, y se queda así (%.1f dB)" % half, not _muted(AudioMix.MUSIC) and absf(half + 6.0) < 0.3)
	Voice.always_speak = true
	Voice.subtitle.connect(func(_t: String, _w: String, _s: float) -> void: _subtitles += 1)
	Voice.say(&"narrator", &"story_pass_village")
	await _wait(0.6)
	_check("Al hablar alguien baja aún más (%.1f dB)" % AudioMix.volume(AudioMix.MUSIC), absf(AudioMix.volume(AudioMix.MUSIC) - half - AudioMix.DUCK_DB) < 0.5)
	_check("Con subtítulos, la frase se lee", _subtitles == 1)
	Voice.reset()

	# 2. Subtítulos, sangre y gráficos.
	Settings.set_value(&"subtitles", 0)
	Voice.say(&"narrator", &"story_pass_forest")
	_check("Sin subtítulos, la frase con voz no se escribe", _subtitles == 1)
	Voice.reset()
	Voice.say(&"frank", &"trapped")
	_check("…pero los chillidos de Frank sí (nadie los entendería)", _subtitles == 2)
	Voice.reset()
	Settings.set_value(&"subtitles", 2)
	_check("Subtítulos grandes", Settings.subtitle_size(30) == 40)
	Settings.set_value(&"blood", 0)
	_check("Sin sangre", CombatFX.blood_level == 0)
	Settings.set_value(&"graphics", 0)
	_check("Gráficos bajos: menos resolución 3D (%.2f)" % get_tree().root.scaling_3d_scale, get_tree().root.scaling_3d_scale < 0.8)
	Settings.set_value(&"graphics", 2)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	add_child(world)
	await get_tree().process_frame
	await get_tree().process_frame
	_check("Gráficos altos: un nivel nuevo recibe la sombra suave", world.environment.ssao_enabled and is_equal_approx(get_tree().root.scaling_3d_scale, 1.0))
	Settings.set_value(&"graphics", 1)
	_check("…y al volver a medios se le quita", not world.environment.ssao_enabled)

	# 3. Guardar y volver a leer, también con el archivo roto.
	Settings.load_file()
	_check("Cerrar y abrir conserva lo elegido", Settings.value(&"music") == 5 and Settings.value(&"blood") == 0 and Settings.value(&"subtitles") == 2)
	Settings.set_value(&"voice", 7)
	_write("esto no es un archivo de opciones [[[")
	Settings.load_file()
	_check("Con el archivo roto usa la copia (música %d)" % Settings.value(&"music"), Settings.value(&"music") == 5)
	_write("[opciones]\nmusic=99\nblood=\"rojo\"\nsfx=4\n")
	Settings.load_file()
	_check("Los valores imposibles se ignoran", Settings.value(&"music") == 10 and Settings.value(&"blood") == 1 and Settings.value(&"sfx") == 4)

	# 4. En la pausa: con cruceta o flechas.
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	await _wait(0.5)
	var menu := get_tree().get_first_node_in_group("pause_menu") as PauseMenu
	menu.open()
	menu._on_option(&"options")
	_check("La pausa tiene Opciones, y señala la primera (%s)" % menu._options.focused_row(), menu.showing() == &"options" and menu._options.focused_row() == &"music")
	await _press("ui_left")
	_check("Izquierda baja el volumen (%d)" % Settings.value(&"music"), Settings.value(&"music") == 9)
	await _press("ui_down")
	_check("Abajo pasa a la siguiente (%s)" % menu._options.focused_row(), menu._options.focused_row() == &"voice")
	await _press("ui_accept")
	_check("Intro pasa al siguiente valor (del tope a 0: %d)" % Settings.value(&"voice"), Settings.value(&"voice") == 0)
	await _press("ui_cancel")
	_check("B / Esc vuelve a la pausa, sobre Opciones", menu.showing() == &"main" and menu.focused_option() == &"options")
	menu._on_option(&"options_reset")
	_check("«Dejar todo como venía»", Settings.value(&"music") == 10 and Settings.value(&"voice") == 10 and not _muted(AudioMix.VOICE))
	menu.close()
	await _wait(0.3)

	# La vibración, solo con mando y si está puesta.
	InputSetup.using_pad = true
	InputSetup.last_rumble = Vector3.ZERO
	CombatFX.shake(0.5)
	_check("Lo que tiembla en pantalla vibra en el mando", InputSetup.last_rumble.y > 0.4 and InputSetup.last_rumble.z < 0.5)
	# El temblor de la cámara se quita aparte.
	var rig := get_tree().root.find_children("*", "CameraRig", true, false)[0] as CameraRig
	Settings.set_value(&"shake", 0)
	CombatFX.shake(0.8)
	rig._apply_shake(0.0)
	_check("Sin temblor, la cámara no se mueve", is_zero_approx(rig.camera.h_offset) and is_zero_approx(rig.camera.v_offset))
	Settings.set_value(&"shake", 2)
	rig._apply_shake(0.0)
	_check("…y con temblor, sí", absf(rig.camera.h_offset) + absf(rig.camera.v_offset) > 0.001)
	# Fondo de los subtítulos, del ancho de la frase.
	var hud := get_tree().get_first_node_in_group("hud")
	Settings.set_value(&"subtitle_box", 1)
	hud._on_subtitle("Corto.", "Kael", 1.0)
	var label: Label = hud._subtitle_label
	_check("Los subtítulos pueden llevar fondo, ajustado a la frase (%.0f de ancho)" % label.size.x, label.has_theme_stylebox_override("normal") and label.size.x < 400.0)
	Settings.set_value(&"subtitle_box", 0)
	hud._on_subtitle("Corto.", "Kael", 1.0)
	_check("…o no llevarlo", not label.has_theme_stylebox_override("normal") and is_equal_approx(label.size.x, hud.SUBTITLE_HALF * 2.0))
	Settings.set_value(&"vibration", 0)
	InputSetup.last_rumble = Vector3.ZERO
	CombatFX.shake(0.5)
	_check("Con la opción en «No», nada", InputSetup.last_rumble == Vector3.ZERO)
	Settings.set_value(&"vibration", 1)
	InputSetup.using_pad = false
	CombatFX.shake(0.5)
	_check("Con teclado, tampoco", InputSetup.last_rumble == Vector3.ZERO)

	# 5. El mando se desconecta jugando.
	InputSetup.using_pad = false
	Input.joy_connection_changed.emit(0, false)
	_check("Jugando con teclado, desconectar un mando no pausa", not menu.is_open())
	InputSetup.using_pad = true
	Input.joy_connection_changed.emit(0, false)
	_check("Jugando con mando, al desconectarse se pausa solo", menu.is_open() and get_tree().paused)
	menu.close()
	await _wait(0.3)

	# 6. En el menú principal.
	var title := (load(GameInfo.MENU_SCENE) as PackedScene).instantiate() as MainMenu
	title.dry_run = true
	add_child(title)
	title.press(&"options")
	_check("El menú principal tiene Opciones", title._options_page.visible and title._options.focused_row() == &"music")
	title.press(&"options_back")
	_check("…y se vuelve", title._main.visible and not title._options_page.visible)


func _muted(bus: StringName) -> bool:
	return AudioServer.is_bus_mute(AudioMix.bus_index(bus))


func _write(content: String) -> void:
	var file := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	file.store_string(content)
	file.close()


func _erase() -> void:
	for file: String in [TEST_PATH, TEST_PATH + ".bak", SaveGame.path]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file))


func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
		await get_tree().process_frame
		await get_tree().process_frame


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
