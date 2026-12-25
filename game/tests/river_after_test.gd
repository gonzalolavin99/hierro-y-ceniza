extends Node
## Prueba automática de lo que cambia al caer Orme (docs/19 §8) en los niveles reales: los notarios llegan al descansar, no
## antes; la carta del Regente; Dov, solo si se le dijo la verdad (y entonces ya no está en la montaña); y lo que preguntan
## en el Paso y en Alto Refugio. Ejecutar: Godot --headless --path game res://tests/river_after_test.tscn

const TEST_PATH: String = "user://save_river_after_test.json"

var _failures: int = 0
var _player: Player
var _level: Node
var _spoken: Array[String] = []


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	Voice.spoken.connect(func(speaker: StringName, event: StringName, _id: String) -> void: _spoken.append("%s/%s" % [speaker, event]))
	await _load("res://scenes/levels/river_city.tscn")
	var notaries := get_tree().get_first_node_in_group("river_notaries") as RiverNotaries
	var letter := _level.find_child("LetterOrme", true, false) as SealedLetter
	_check("Con Orme en pie, ni notarios ni carta", not notaries.visible and notaries.world.collision_layer == 0 and not letter.visible)
	Story.mark_heard(StoryMarks.BOSS_ORME)
	await _wait(0.3)
	_check("Recién caído, llega la carta; los notarios, todavía no", letter.visible and not notaries.visible)
	Camps.reset_world()
	await _wait(0.3)
	_check("Al descansar, los notarios", notaries.visible and notaries.world.collision_layer == 1)
	_check("Dov no está si no se le dijo la verdad", not notaries.dov.visible)
	for man in notaries.men:
		_check("Un notario, sobre las losas y sin nada encima", _clear(man))
	await _go(notaries.men[0].global_position + Vector3(2.6, 0.1, 0.0), "villager/river_notary")
	_check("El notario apunta en voz alta", _spoken.has("villager/river_notary"))
	Story.mark_heard(StoryMarks.DOV_TRUTH)
	Camps.reset_world()
	await _wait(0.3)
	_check("Dov, si se le dijo la verdad", notaries.dov.visible)
	await _go(notaries.dov.global_position + Vector3(1.6, 0.1, -1.0), "dov/river_1")
	_check("…y cuenta qué llevan los carros", _spoken.has("dov/river_1"))
	_check("La tercera carta es la más corta", _text(&"letter_orme").length() < _text(&"letter_ilse").length())
	var marks: Array[StringName] = [StoryMarks.BOSS_ORME, StoryMarks.BOSS_ILSE, StoryMarks.BOSS_VARGA, StoryMarks.DOV_TRUTH]

	await _load("res://scenes/levels/high_mountain.tscn")
	for mark in marks:
		Story.mark_heard(mark)
	await _wait(0.3)
	_check("En la montaña ya no está Dov", not (get_tree().get_first_node_in_group("dov") as Dov).visible)
	Story.mark_heard(StoryMarks.villager(&"mountain_flee"))
	await _wait(0.2)
	var house: Array = HighMountainLayout.HOUSES[0]
	await _go(Relief.to_world(HighMountainLayout.door_of(house[0], house[1], 1.4) + Vector3.UP * 0.1), "villager/river_ask_mountain")
	_check("En Alto Refugio preguntan por el agua", _spoken.has("villager/river_ask_mountain"))

	await _load("res://scenes/levels/iron_pass.tscn")
	for mark in marks:
		Story.mark_heard(mark)
	await _wait(0.2)
	for villager: Villager in get_tree().get_nodes_in_group("villagers"):
		if villager.event == &"sweeper":
			await _go(villager.global_position + Vector3(2.0, 0.1, 0.0), "villager/river_ask_pass")
	_check("Y en el Paso, también", _spoken.has("villager/river_ask_pass"))
	Engine.time_scale = 1.0
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _load(path: String) -> void:
	Engine.time_scale = 1.0
	if _level:
		_level.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	SaveGame.erase()
	_level = load(path).instantiate()
	add_child(_level)
	await _wait(0.6)
	_player = get_tree().get_first_node_in_group("player") as Player
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.aggro_range = 0.0


func _go(at: Vector3, waits_for: String) -> void:
	Engine.time_scale = 4.0
	_player.global_position = at
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	var left: float = 40.0
	while left > 0.0 and not _spoken.has(waits_for):
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	Engine.time_scale = 1.0


func _text(id: StringName) -> String:
	return ItemLore.ITEMS[id].text


func _clear(man: Villager) -> bool:
	var space: PhysicsDirectSpaceState3D = man.get_world_3d().direct_space_state
	var shape := SphereShape3D.new()
	shape.radius = 0.25
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform.origin = man.global_position + Vector3.UP * 0.9
	query.collision_mask = 1
	query.exclude = [man._wall.get_rid()]
	return space.intersect_shape(query).is_empty()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
