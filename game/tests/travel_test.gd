extends Node
## Prueba automática de la partida con varios niveles (Hito 11, paso 3): al viajar de un acto a otro Kael se lleva
## la experiencia, los atributos, los objetos, las técnicas y la historia; "Continuar" abre el nivel guardado; y el
## morral que se quedó en un nivel sigue allí al volver.
## Ejecutar: Godot --headless --path game res://tests/travel_test.tscn

const TEST_PATH: String = "user://save_travel_test.json"
const ARRIVAL: Vector3 = Vector3(3.0, 0.0, -4.0)

var _failures: int = 0
var _player: Player


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	_check("Todos los niveles de la lista existen", GameInfo.LEVELS.values().all(func(p: String) -> bool: return ResourceLoader.exists(p)))
	_check("Sin partida, se empieza por el Paso", SaveGame.saved_scene() == GameInfo.GAME_SCENE)
	await _enter("iron_pass")
	_player.xp = 900
	_player.raise_attribute(&"vigor")
	var xp: int = _player.xp
	_player.key_items.append(&"varga_banner")
	_player.arts.unlock(&"art_flurry")
	Story.mark_heard(StoryMarks.BOSS_VARGA)
	# Un morral que se queda en el Paso.
	XpSatchel.spawn(_player.get_parent(), Vector3(9.0, 0.0, 9.0), 77)
	_check("A un nivel que no existe no se viaja", not SaveGame.travel(_player, &"no_such_level", ARRIVAL, 0.0))
	_check("Viaja a la montaña", SaveGame.travel(_player, &"high_mountain", ARRIVAL, 90.0))
	_check("«Continuar» abre la montaña", SaveGame.saved_scene() == GameInfo.LEVELS[&"high_mountain"])

	await _enter("high_mountain")
	_check("Llega al punto de llegada (%s)" % _player.global_position, Vector2(_player.global_position.x - ARRIVAL.x, _player.global_position.z - ARRIVAL.z).length() < 0.5)
	_check("Con su experiencia (%d)" % _player.xp, _player.xp == xp)
	_check("…sus atributos", _player.attributes.level() == 2)
	_check("…sus objetos y técnicas", &"varga_banner" in _player.key_items and &"art_flurry" in _player.arts.unlocked)
	_check("…y su historia", Story.heard(StoryMarks.BOSS_VARGA))
	_check("El morral del Paso no aparece en la montaña", _bags().is_empty())
	SaveGame.save(_player)
	_check("…pero la partida lo recuerda", int(SaveGame.read().get("satchel", {}).get("amount", 0)) == 77)

	SaveGame.travel(_player, &"iron_pass", Vector3.ZERO, 0.0)
	await _enter("iron_pass")
	_check("Al volver al Paso, el morral sigue donde estaba", _bags().size() == 1 and _bags()[0].amount == 77 and _bags()[0].global_position.distance_to(Vector3(9.0, 0.0, 9.0)) < 0.5)

	# Si cae otro morral en otro nivel, el primero se pierde (solo hay uno, como siempre).
	SaveGame.travel(_player, &"high_mountain", ARRIVAL, 0.0)
	await _enter("high_mountain")
	XpSatchel.spawn(_player.get_parent(), Vector3(1.0, 0.0, 9.0), 5)
	SaveGame.save(_player)
	_check("Un morral nuevo reemplaza al que quedó lejos", int(SaveGame.read()["satchel"]["amount"]) == 5 and SaveGame.read()["satchel"]["level"] == "high_mountain")

	# Una partida guardada antes de que hubiera varios niveles: su morral no dice en cuál.
	SaveGame.write_safely(JSON.stringify({"version": 2, "level": "iron_pass", "xp": 3, "satchel": {"at": [2, 0, 2], "amount": 8}}))
	await _enter("iron_pass")
	_check("Una partida de antes sigue cargando bien, con su morral", _player.xp == 3 and _bags().size() == 1)
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## "Entra" en un nivel: aquí basta un suelo y un Kael nuevo (el mapa de verdad tiene su propia prueba).
func _enter(level: String) -> void:
	for child in get_children():
		child.free()
	SaveGame.force_level = level
	var world := Node3D.new()
	add_child(world)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(80.0, 1.0, 80.0)
	shape.shape = box
	shape.position.y = -0.5
	body.add_child(shape)
	world.add_child(body)
	_player = (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	_player.start_with_all_arts = false
	_player.position = Vector3(20.0, 0.1, 20.0)
	world.add_child(_player)
	await get_tree().create_timer(0.4).timeout


func _bags() -> Array[XpSatchel]:
	var bags: Array[XpSatchel] = []
	for node in get_tree().get_nodes_in_group("xp_satchels"):
		if not node.is_queued_for_deletion():
			bags.append(node as XpSatchel)
	return bags


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
