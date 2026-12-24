extends Node
## Prueba automática de la llave de Bram (guion §6, 2) en el Paso de Hierro: sin Bram, el lazareto sigue cerrado y
## alguien habla dentro. Kael puede abrir (sale gente y en la aldea aparecen más telas grises) o dejar la llave.
## Ejecutar: Godot --headless --path game res://tests/lazaret_door_test.tscn

const TEST_PATH: String = "user://save_lazaret_door_test.json"

var _level: Node
var _player: Player
var _yard: BramYard
var _failures: int = 0
var _spoken: Array[String] = []


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	Voice.spoken.connect(func(speaker: StringName, event: StringName, _id: String) -> void:
		_spoken.append("%s/%s" % [speaker, event]))
	await _open()
	await _leave()
	await _old_save()
	Engine.time_scale = 1.0
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _beaten() -> void:
	SaveGame.erase()
	await _load_level()
	_spoken.clear()
	Voice.reset()
	Story.mark_heard(StoryMarks.BOSS_BRAM)
	Story.mark_heard(&"story_bram_before")
	_player.key_items.append(&"bram_key")
	Story.changed.emit()
	await _wait(0.3)


func _open() -> void:
	await _beaten()
	_check("Sin Bram, las puertas siguen cerradas", not _yard.doors_open() and LazaretDoor.undecided())
	_check("…y no se puede pasar", _blocked())
	await _put(LazaretDoor.HATCH_SPOT)
	_check("Se llega al ventanuco, y ofrece dejar la llave", _yard.door.choice(_player) == &"hatch")
	await _until(func() -> bool: return _spoken.has("villager/lazaret_inside"), 12.0)
	_check("Alguien pregunta desde dentro", _spoken.count("villager/lazaret_inside") == 1)
	await _put(LazaretDoor.DOOR_SPOT)
	_check("Ante la puerta ofrece abrir", _yard.door.choice(_player) == &"door" and _player.interaction_nearby())
	_yard.door.open()
	await _until(func() -> bool: return _spoken.has("narrator/story_bram_after") and _yard.doors_open(), 12.0)
	_check("Al abrir, las puertas se abren y el anciano lo cuenta", _yard.doors_open() and _spoken.has("narrator/story_bram_after"))
	_check("…y Kael puede entrar", not _blocked())
	await _until(func() -> bool: return not _yard.people.people.is_empty(), 6.0)
	_check("…y sale gente", not _yard.people.people.is_empty())
	_check("…y ya no hay nada que decidir", _yard.door.choice(_player) == &"")
	Camps.reset_world()
	_check("…y al descansar hay más telas grises en la aldea", _cloths().visible)
	await _load_level()
	_check("Al cargar también se puede entrar", not _blocked())
	_player.global_position = _yard.to_global(Vector3(3.0, 0.1, 9.0))
	await _wait(0.3)
	_check("…y dentro hay suelo y sitio donde estar", _player.is_on_floor() and _player.global_position.distance_to(_yard.to_global(Vector3(3.0, 0.0, 9.0))) < 0.3)
	_check("Al cargar sigue abierto, con las telas", _yard.doors_open() and _cloths().visible and &"bram_key" in _player.key_items)


## ¿Hay algo macizo entre el patio y el interior, a la altura del pecho?
func _blocked() -> bool:
	var ray := PhysicsRayQueryParameters3D.create(_yard.to_global(Vector3(0.3, 1.2, 2.0)), _yard.to_global(Vector3(0.3, 1.2, 8.0)), 1)
	return not get_viewport().world_3d.direct_space_state.intersect_ray(ray).is_empty()


func _leave() -> void:
	await _beaten()
	await _put(LazaretDoor.HATCH_SPOT)
	_yard.door.leave_key()
	_check("La llave ya no la tiene Kael", not &"bram_key" in _player.key_items and LazaretDoor.key_left())
	await _until(func() -> bool: return _spoken.has("narrator/story_bram_key"), 15.0)
	_check("Contestan desde dentro y el anciano lo cuenta", _spoken.has("villager/lazaret_key") and _spoken.has("narrator/story_bram_key"))
	Camps.reset_world()
	_check("No sale nadie, ni hay más telas", not _yard.doors_open() and _yard.people == null and not _cloths().visible)
	await _load_level()
	await _put(Vector3(0.0, 0.0, -2.0))
	await _wait(0.6)
	_check("Al cargar sigue igual, y volver al patio no le devuelve la llave", LazaretDoor.key_left() and not _yard.doors_open()
		and not &"bram_key" in _player.key_items)
	Story.mark_heard(StoryMarks.BOSS_VARGA)
	Voice.reset()
	await _put(LazaretDoor.HATCH_SPOT)
	await _until(func() -> bool: return _spoken.has("villager/lazaret_later"), 12.0)
	_check("Más tarde, desde dentro dan noticias", _spoken.count("villager/lazaret_later") == 1)


func _old_save() -> void:
	await _beaten()
	Story.mark_heard(&"story_bram_after")
	Story.changed.emit()
	await _wait(0.2)
	_check("Una partida de antes, con el lazareto ya abierto, sigue abierta", _yard.doors_open() and not LazaretDoor.undecided())


func _cloths() -> SpreadCloths:
	return _level.find_child("SpreadCloths", true, false) as SpreadCloths


func _load_level() -> void:
	if _level:
		_level.free()
	_level = load("res://scenes/levels/iron_pass.tscn").instantiate()
	add_child(_level)
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
	await _wait(0.5)
	_player = get_tree().get_first_node_in_group("player") as Player
	_yard = _level.find_child("BramYard", true, false) as BramYard


## Pone a Kael en un punto del patio (coordenadas de Bram).
func _put(at: Vector3) -> void:
	_player.global_position = _yard.to_global(at + Vector3.UP * 0.1)
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	await _wait(0.4)


## Espera (con el tiempo acelerado) a que se cumpla, como mucho `seconds` de juego.
func _until(done: Callable, seconds: float) -> void:
	Engine.time_scale = 4.0
	var left: float = seconds
	while left > 0.0 and not done.call():
		await get_tree().physics_frame
		left -= 1.0 / Engine.physics_ticks_per_second
	Engine.time_scale = 1.0


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
