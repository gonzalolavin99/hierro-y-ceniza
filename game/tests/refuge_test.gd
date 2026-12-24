extends Node
## Prueba automática de Alto Refugio (Hito 11, pasos 7 a 9), en el nivel real: la gente huye de Kael a sus casas, una
## sola vez por partida, y detrás de las puertas se oye una frase, y otra cuando Ilse ya no está.
## Ejecutar: Godot --headless --path game res://tests/refuge_test.tscn

const TEST_PATH: String = "user://save_refuge_test.json"

var _level: Node
var _player: Player
var _failures: int = 0
var _spoken: Array[String] = []


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.force_level = "high_mountain"
	SaveGame.erase()
	Voice.spoken.connect(func(speaker: StringName, event: StringName, _id: String) -> void:
		_spoken.append("%s/%s" % [speaker, event]))
	await _load_level()
	await _folk()
	Engine.time_scale = 1.0
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _folk() -> void:
	var folk := get_tree().get_first_node_in_group("refuge_folk") as RefugeFolk
	var space: PhysicsDirectSpaceState3D = folk.get_world_3d().direct_space_state
	for i in folk.people.size():
		var from: Vector3 = folk.people[i].global_position + Vector3.UP
		var query := PhysicsRayQueryParameters3D.create(from, folk._targets[i] + Vector3.UP, 1, folk.people.map(func(v: Villager) -> RID: return v._wall.get_rid()))
		_check("El camino %d a su puerta está libre" % i, space.intersect_ray(query).is_empty())
	_check("Con Kael lejos están en la calle", not folk.fled and folk.is_anyone_outside())
	await _put(Vector3(0.0, 5.1, 1.0))
	_check("Al llegar Kael, huyen", folk.fled)
	await _until(func() -> bool: return _spoken.has("villager/mountain_flee"), 6.0)
	_check("…y alguien grita", _spoken.has("villager/mountain_flee"))
	await _until(func() -> bool: return not folk.is_anyone_outside(), 8.0)
	_check("…y se meten todos en casa", not folk.is_anyone_outside())
	Camps.reset_world()
	await _wait(0.3)
	_check("Descansar no los saca otra vez", not folk.is_anyone_outside())
	for after in [false, true]:
		if after:
			Story.mark_heard(StoryMarks.BOSS_ILSE)
		for i in RefugeFolk.DOORS:
			var event: String = "villager/%s" % RefugeFolk.door_event(i)
			var house: Array = HighMountainLayout.HOUSES[i]
			await _put(HighMountainLayout.door_of(house[0], house[1], 1.5) + Vector3.UP * 0.1)
			await _until(func() -> bool: return _spoken.has(event), 12.0)
			_check("Tras la puerta %d se oye «%s»" % [i + 1, event], _spoken.count(event) == 1)
	await _load_level()
	folk = get_tree().get_first_node_in_group("refuge_folk") as RefugeFolk
	_check("Al cargar la partida siguen dentro", folk.fled and not folk.is_anyone_outside())


func _load_level() -> void:
	if _level:
		_level.free()
	_level = load("res://scenes/levels/high_mountain.tscn").instantiate()
	add_child(_level)
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
		(node as Enemy).knows_snares = true
	await _wait(0.5)
	_player = get_tree().get_first_node_in_group("player") as Player


func _put(at: Vector3) -> void:
	_player.global_position = at
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	await _wait(0.3)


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
