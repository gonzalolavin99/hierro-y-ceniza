extends Node
## Prueba automática de la pantalla de «Cargando…»: sale antes de ponerse a cargar, tapa todo, dice a dónde se va,
## no atiende a una segunda pulsación y se quita cuando el nivel ya está. Y cargar no lee la misma forma dos veces.
## Ejecutar: Godot --headless --path game res://tests/loading_test.tscn

const TEST_PATH: String = "user://save_loading_test.json"

var _failures: int = 0


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.erase()
	for id in GameInfo.LEVELS:
		_check("El nivel %s tiene nombre" % id, GameInfo.level_title(GameInfo.LEVELS[id]) != "")
	# Esta prueba cambia de escena: se cuelga de la raíz para no irse con la suya.
	_run.call_deferred()


func _run() -> void:
	reparent(get_tree().root)
	var here := Node.new()
	get_tree().root.add_child(here)
	get_tree().current_scene = here
	var file := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify({"version": SaveGame.VERSION, "level": "river_city", "xp": 10}))
	file.close()
	var menu := (load(GameInfo.MENU_SCENE) as PackedScene).instantiate() as MainMenu
	here.add_child(menu)
	await get_tree().process_frame
	var screen: LoadingScreen = Camps.loading
	_check("Sin cargar nada, no se ve", not screen.visible and not screen.busy)

	menu.press(&"continue")
	_check("Al pulsar Continuar sale enseguida", screen.visible and screen.busy and screen._root.modulate.a == 1.0)
	_check("…tapa también el prólogo", screen.layer > 70)
	_check("…dice Cargando y a dónde se va", _texts(screen).has("Cargando…") and _texts(screen).has("La Ciudad del Río"))
	_check("…y el nivel todavía no ha empezado a cargar", get_tree().current_scene == here)
	menu.chosen = &""
	menu.press(&"new")
	_check("Otra pulsación no hace nada", menu.chosen == &"" and not menu._confirm.visible and SaveGame.exists())
	await get_tree().scene_changed
	_check("El nivel es el guardado", get_tree().current_scene.scene_file_path == GameInfo.LEVELS[&"river_city"])
	_check("…y la pantalla sigue mientras aparece", screen.visible)
	await get_tree().create_timer(1.5).timeout
	_check("Luego se quita y el juego corre", not screen.visible and not screen.busy and not get_tree().paused)

	var shapes: int = BlockBatch._shapes.size()
	var box := BoxMesh.new()
	box.size = Vector3(1.3, 0.7, 2.9)
	var other := BoxMesh.new()
	other.size = Vector3(4.1, 5.3, 0.6)
	var mesh: ArrayMesh = BlockBatch.merge([[box, Transform3D(), Color.RED], [other, Transform3D(), Color.RED]])
	_check("Dos cajas distintas salen de la misma forma ya leída", BlockBatch._shapes.size() == shapes)
	_check("…y cada una con su tamaño", mesh.get_aabb().size.is_equal_approx(Vector3(4.1, 5.3, 2.9)))
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _texts(node: Node) -> Array:
	return node.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
