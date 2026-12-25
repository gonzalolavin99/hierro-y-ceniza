extends Node
## Prueba automática de la Plaza de los Pozos (docs/19 §5 C) en el nivel real: la cola ante el pozo, lo que dice cada uno
## antes y después de Orme (una sola vez), que se aparten de Kael y que la cola se deshaga al descansar, no antes.
## Ejecutar: Godot --headless --path game res://tests/plaza_test.tscn

const TEST_PATH: String = "user://save_plaza_test.json"

var _failures: int = 0
var _player: Player
var _folk: PlazaFolk
var _spoken: Array[String] = []


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	Voice.spoken.connect(func(_speaker: StringName, event: StringName, _id: String) -> void: _spoken.append(String(event)))
	add_child(load("res://scenes/levels/river_city.tscn").instantiate())
	await get_tree().create_timer(0.6).timeout
	Engine.time_scale = 4.0
	_player = get_tree().get_first_node_in_group("player") as Player
	_folk = get_tree().get_first_node_in_group("plaza_folk") as PlazaFolk
	_check("Hay cola ante el pozo, con cubos", _seen() == PlazaFolk.PEOPLE.size() and not _folk.scattered)
	var near: Array = get_tree().get_nodes_in_group("enemies").filter(func(e: Enemy) -> bool:
		return e.global_position.distance_to(Relief.to_world(RiverCityLayout.PLAZA_FIRE)) < 25.0)
	_check("Nadie pelea en la plaza", near.is_empty())
	for villager in _folk.people:
		_check("%s no está dentro de nada" % villager.event, _clear(villager))

	for i in _folk.people.size():
		await _visit(i)
	_check("Hablan los tres, una vez cada uno %s" % [_queue()], _queue() == ["river_queue_1", "river_queue_2", "river_queue_3"])

	var first: Villager = _folk.people[0]
	_put(first.global_position + Vector3(-1.0, 0.1, 0.0))
	var before: float = first.global_position.x
	await get_tree().create_timer(3.0).timeout
	_check("Se aparta de Kael (%.2f m)" % (first.global_position.x - before), first.global_position.x - before > 0.3)

	_spoken.clear()
	Story.mark_heard(StoryMarks.BOSS_ORME)
	await get_tree().create_timer(0.5).timeout
	_check("Recién caído Orme, la cola sigue esperando", _seen() == PlazaFolk.PEOPLE.size())
	Camps.reset_world()
	await get_tree().create_timer(0.5).timeout
	_check("Al descansar, la cola se deshace y quedan tres", _seen() == 3 and _folk.scattered)
	for villager in _folk.people:
		if villager.visible:
			_check("%s tampoco está dentro de nada" % villager.event, _clear(villager))
	for i in _folk.people.size():
		if _folk.people[i].visible:
			await _visit(i)
	_check("…y dicen otra cosa %s" % [_queue()], _queue() == ["river_queue_1_after", "river_queue_2_after", "river_queue_3_after"])
	Engine.time_scale = 1.0
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _seen() -> int:
	return _folk.people.filter(func(v: Villager) -> bool: return v.visible).size()


func _queue() -> Array:
	var said: Array = _spoken.filter(func(e: String) -> bool: return e.begins_with("river_queue"))
	said.sort()
	return said


## Se le acerca hasta que diga lo suyo (si tiene algo que decir).
func _visit(i: int) -> void:
	var villager: Villager = _folk.people[i]
	_put(villager.global_position + Vector3(-1.6, 0.1, -1.6))
	var left: float = 40.0
	while left > 0.0 and not villager.has_spoken():
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()


func _put(at: Vector3) -> void:
	_player.global_position = at
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()


func _clear(villager: Villager) -> bool:
	var shape := SphereShape3D.new()
	shape.radius = 0.25
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform.origin = villager.global_position + Vector3.UP * 0.9
	query.collision_mask = 1
	query.exclude = _folk.people.map(func(v: Villager) -> RID: return v._wall.get_rid())
	return villager.get_world_3d().direct_space_state.intersect_shape(query).is_empty()


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
