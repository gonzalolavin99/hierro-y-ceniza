extends Node
## Prueba automática de la escena del prólogo: solo sale en partida nueva de la escena principal, pausa el
## juego, recorre sus planos (fogata, sala, primeros planos de Kael y del Regente, cinta, título), se puede saltar manteniendo A, no deja
## abrir el menú de pausa, y al terminar queda marcada como vista (y guardada).
## Ejecutar: Godot --headless --path game res://tests/prologue_test.tscn

const TEST_PATH: String = "user://save_prologue_test.json"

var _player: Player
var _failures: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	_player = get_tree().get_first_node_in_group("player") as Player
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
	await _wait(0.4)
	await _run()
	Engine.time_scale = 1.0
	get_tree().paused = false
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _run() -> void:
	_check("En las pruebas no sale sola (no es la escena principal)", get_tree().get_node_count_in_group("cutscene") == 0 and not Story.should_play_prologue())
	_check("Kael lleva la cinta de Lira en la muñeca", _player.body.find_child("Ribbon", true, false) != null)

	# 1. Saltarla: pausa el juego; Start no abre el menú de pausa; mantener A 1 s la salta.
	var scene: PrologueScene = Story.play_prologue()
	await _wait(0.3)
	_check("Pausa el juego mientras dura", get_tree().paused)
	_check("Empieza en la fogata (%s)" % scene.shot, scene.shot == &"fire")
	_tap("pause")
	await _wait(0.2)
	_check("Start no abre el menú de pausa durante la escena", not Camps.pause_menu.is_open())
	Input.action_press("ui_accept")
	await _wait(0.5)
	_check("Un toque corto no la salta", not scene.is_done())
	await _wait(0.8)
	Input.action_release("ui_accept")
	_check("Mantener A la salta", scene.is_done())
	_check("…y el juego sigue", not get_tree().paused)
	_check("Queda vista (no se repite)", Story.heard(&"scene_prologue") and not Story.should_play_prologue())
	_check("La zona del inicio no repite la frase del prólogo", Story.heard(&"story_prologue"))
	_check("Se guarda al terminar", "scene_prologue" in SaveGame.read().get("story", {}).get("heard", []))
	await _wait(1.6)
	_check("La escena se quita del todo", get_tree().get_node_count_in_group("cutscene") == 0)

	# 1b. Venir del menú de pausa ("Empezar de nuevo"): el menú quita su pausa un instante después de
	# cerrarse; si para entonces ya empezó la escena, el juego debe seguir congelado.
	Story.reset()
	Camps.pause_menu.open()
	Camps.pause_menu.close()
	scene = Story.play_prologue()
	await _wait(0.4)
	_check("Tras cerrar el menú de pausa, la escena sigue con el juego congelado", get_tree().paused and not scene.is_done())
	Input.action_press("ui_accept")
	await _wait(1.3)
	Input.action_release("ui_accept")
	await _wait(1.6)

	# 2. Entera (a velocidad x9): pasa por todos los planos; en la elección, el jugador elige con el mando.
	Story.reset()
	var spoken: Array[String] = []
	var on_spoken := func(speaker: StringName, event: StringName, _id: String) -> void: spoken.append("%s/%s" % [speaker, event])
	Voice.spoken.connect(on_spoken)
	Engine.time_scale = 9.0
	scene = Story.play_prologue()
	var shots: Array[StringName] = []
	var music_in_hall: bool = false
	var tinted_memory: bool = false
	var chose: bool = false
	var sting: bool = false
	var faces_hidden: bool = true
	var token_down: bool = false
	var has_sword: bool = false
	var sword_early: bool = false
	for i in 1500:  # Hasta 150 s reales (la escena dura unos nueve minutos a velocidad normal; aquí, ~60 s).
		await _wait(0.1)
		if not scene.shot in shots:
			shots.append(scene.shot)
		if scene.shot == &"hall" and scene._music.playing:
			music_in_hall = true
		if scene.shot == &"memory" and scene._tint.visible:
			tinted_memory = true
		if scene.shot in [&"fire", &"embers"] and scene._talkers() == scene._fire_cast and not scene._fire_cast.still:
			faces_hidden = false
		if scene.shot == &"alone" and scene._tokens[0].rotation.z > 1.0:
			token_down = true
		if scene.shot == &"gate" and scene._road_kael.is_sheathed():
			has_sword = true
		if scene.shot in [&"hall", &"regent", &"kael", &"map"] and scene._kael.is_sheathed():
			sword_early = true
		if scene.shot == &"title" and scene._sting.playing:
			sting = true
		if scene.is_choosing() and not chose:
			chose = true
			_check("En la elección se ven las dos respuestas", scene._choice_box.visible and scene._choice_labels[0].text.contains("Los detendré"))
			await _tap(&"ui_down")
			await _wait(0.1)
			_check("La cruz cambia de respuesta", scene.choice_index == 1)
			await _tap(&"ui_accept")
		if scene.is_done():
			break
	Engine.time_scale = 1.0
	Voice.spoken.disconnect(on_spoken)
	_check("Recorre los planos en orden %s" % str(shots),
		shots == [&"fire", &"city", &"well", &"cloth", &"hall", &"regent", &"memory", &"door", &"guard", &"bed", &"embers", &"kael", &"map", &"vision", &"choice", &"sword", &"alone", &"candle",
			&"gate", &"road", &"carter", &"ribbon", &"title"])
	_check("Música cálida en el salón", music_in_hall)
	_check("El Regente baja y le dice que se levante; habla de Lira antes que de nada",
		spoken.find("regent/prologue_rise") >= 0 and spoken.find("regent/prologue_lira") < spoken.find("regent/prologue_hope"))
	_check("El recuerdo: imagen cálida, Lira de niña y la cama vacía",
		tinted_memory and spoken.has("lira/memory_promise") and spoken.has("narrator/story_prologue_memory"))
	var names: Array[String] = ["bram", "varga", "ilse", "orme", "aren"]
	var in_order: bool = true
	var last: int = -1
	for name in names:
		var at: int = spoken.find("regent/prologue_" + name)
		in_order = in_order and at > last
		last = at
	_check("Los cinco, uno a uno y en orden", in_order)
	_check("Eligió «Acabaré con ellos» y el Regente estuvo de acuerdo",
		scene.vow == &"end" and spoken.has("kael_scene/prologue_choice_end") and spoken.has("regent/prologue_vow_end"))
	_check("La elección queda guardada en la partida", Story.heard(&"vow_end") and not Story.heard(&"vow_stop"))
	_check("El niño pide la historia, y ni él ni el anciano vuelven la cara", spoken.find("child/prologue_ask") == 0 and faces_hidden)
	_check("La capital come del Regente, y en una puerta hay tela gris", spoken.has("villager/prologue_bread") and spoken.has("narrator/story_prologue_cloth"))
	_check("Lira no le abre; él promete volver en cinco días y tarda seis",
		spoken.find("lira/memory_stay") < spoken.find("kael_scene/memory_orders") and spoken.find("lira/memory_then") < spoken.find("narrator/story_prologue_six"))
	_check("La guardia: el Regente pregunta dónde vive ella, promete su médico… y Kael tarda seis días",
		spoken.find("regent/prologue_where") >= 0 and spoken.find("regent/prologue_where") < spoken.find("regent/prologue_two") and spoken.find("regent/prologue_two") < spoken.find("narrator/story_prologue_six"))
	_check("El niño pregunta por qué no abrió la puerta", spoken.has("child/prologue_why") and spoken.has("narrator/story_prologue_could"))
	_check("La última noche enciende la vela de Lira", scene._candle.all(func(part: Node3D) -> bool: return part.visible))
	_check("Los que vuelven del Paso traen pan de Varga", spoken.has("villager/prologue_bread_back"))
	_check("Entra sin espada; se la da el Regente y sale con ella", not sword_early and has_sword and spoken.has("regent/prologue_sword"))
	_check("A solas, el Regente tumba la primera ficha", token_down)
	_check("Dov hace la pregunta que Kael no hace", spoken.has("dov/prologue_sword"))
	_check("Al final, la nota grave que no cuadra", sting)
	_check("Termina sola y devuelve el juego", scene.is_done() and not get_tree().paused)
	await _wait(1.6)


func _tap(action: StringName) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	await get_tree().process_frame
	var release := InputEventAction.new()
	release.action = action
	release.pressed = false
	Input.parse_input_event(release)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
