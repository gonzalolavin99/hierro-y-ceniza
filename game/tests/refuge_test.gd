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
	await _dov()
	await _boy_spared()
	await _boy_killed()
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
	await _put(Relief.to_world(Vector3(0.0, 5.1, 1.0)))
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
			await _put(Relief.to_world(HighMountainLayout.door_of(house[0], house[1], 1.5) + Vector3.UP * 0.1))
			await _until(func() -> bool: return _spoken.has(event), 12.0)
			_check("Tras la puerta %d se oye «%s»" % [i + 1, event], _spoken.count(event) == 1)
	await _load_level()
	folk = get_tree().get_first_node_in_group("refuge_folk") as RefugeFolk
	_check("Al cargar la partida siguen dentro", folk.fled and not folk.is_anyone_outside())


func _dov() -> void:
	for answer in 2:
		SaveGame.erase()
		Story.reset()
		_spoken.clear()
		await _load_level()
		var dov := get_tree().get_first_node_in_group("dov") as Dov
		await _put(dov.global_position + Vector3(1.4, 0.1, 1.0))
		_check("Junto a Dov se puede hablar", dov.offers_interaction(_player))
		dov.talk()
		await _wait(0.3)
		var scene: DovScene = dov.scene
		_check("La escena empieza, con Kael al otro lado del fuego", scene != null and _player.global_position.distance_to(dov.guest_spot()) < 0.6)
		if answer == 0:
			await _until(func() -> bool: return scene.box.is_asking(), 90.0)
			_check("Hablan, y Dov pregunta", _spoken.filter(func(s: String) -> bool: return s.begins_with("dov") or s.begins_with("kael_scene")) == ["dov/scene_1", "dov/scene_1b", "kael_scene/dov_1b", "dov/scene_1c", "kael_scene/dov_1", "dov/scene_2", "dov/scene_3", "kael_scene/dov_2", "dov/scene_4", "dov/scene_5"])
		else:
			scene._skip()
			await _until(func() -> bool: return scene.box.is_asking(), 3.0)
			_check("Saltar la escena lleva a la pregunta, no la salta", scene.box.is_asking())
			scene._skip()
			await _wait(0.2)
			_check("…y la pregunta no se puede saltar", scene.box.is_asking() and not scene.is_done())
		scene.box.choose(answer)
		await _until(func() -> bool: return dov.scene == null, 40.0)
		_check("Queda apuntado lo que contestó", Story.heard(StoryMarks.DOV_TRUTH) == (answer == 0) and Story.heard(StoryMarks.DOV_ORDERS) == (answer == 1))
		_check("…Dov responde a eso", _spoken.has("dov/truth" if answer == 0 else "dov/orders"))
		_check("…y Kael vuelve a moverse", _state() == &"Ground" and not dov.can_talk())
	Story.mark_heard(StoryMarks.BOSS_ILSE)
	await _until(func() -> bool: return _spoken.has("dov/after"), 12.0)
	_check("Sin Ilse, Dov dice otra cosa", _spoken.has("dov/after"))


func _state() -> StringName:
	return _player.state_machine.current.name


func _boy() -> MountainBoy:
	return _level.find_child("MountainBoy", true, false) as MountainBoy


func _boy_spared() -> void:
	SaveGame.erase()
	Story.reset()
	await _load_level()
	var boy := _boy()
	_check("El muchacho está en su sitio y pelea", boy != null and boy.is_in_group("enemies") and not boy.surrendered)
	await _put(boy.global_position + Vector3(1.6, 0.1, 0.0))
	var hit := HitData.create(_player, 45.0, 10.0)
	boy.state_machine.transition_to(&"Recoil")
	boy.receive_hit(hit)
	_check("Con poca vida se rinde", boy.surrendered and boy.state_name() == &"Surrender" and Story.heard(StoryMarks.BOY_SURRENDERED))
	_check("…y ya no es un enemigo", not boy.is_in_group("enemies") and not boy.can_be_deathblowed() and not boy.has_target())
	await _until(func() -> bool: return _spoken.has("boy/surrender"), 8.0)
	_check("…y suplica", _spoken.has("boy/surrender"))
	await _put(Relief.to_world(Vector3(6.0, HighMountainLayout.HIGH_Y + 0.1, -64.0)))
	await _wait(0.2)
	_check("Kael se va: perdonado, sin que muera", MountainBoy.is_spared() and boy.visible and not boy.is_dead())
	Camps.reset_world()
	await _wait(0.2)
	_check("Tras descansar ya no está allí", not boy.visible)
	await _put(Relief.to_world(RefugeFolk.BOY_AT + Vector3(0.0, 0.1, 2.0)))
	await _until(func() -> bool: return _spoken.has("boy/home"), 14.0)
	_check("…sino en el pueblo, y dice una cosa", _spoken.count("boy/home") == 1)
	await _load_level()
	var folk := get_tree().get_first_node_in_group("refuge_folk") as RefugeFolk
	_check("Al cargar la partida sigue en el pueblo", not _boy().visible and folk.boy.visible)


func _boy_killed() -> void:
	SaveGame.erase()
	Story.reset()
	await _load_level()
	var boy := _boy()
	await _put(boy.global_position + Vector3(1.6, 0.1, 0.0))
	boy.posture.add(1000.0)
	_check("Con la postura rota también se rinde", boy.surrendered)
	var xp: int = _player.xp
	boy.receive_hit(HitData.create(_player, 10.0, 10.0))
	_check("Un golpe lo mata, y no da nada", boy.is_dead() and Story.heard(StoryMarks.BOY_KILLED) and _player.xp == xp)
	Camps.reset_world()
	await _wait(0.2)
	var folk := get_tree().get_first_node_in_group("refuge_folk") as RefugeFolk
	_check("No vuelve, ni está en el pueblo", not boy.visible and not folk.boy.visible)
	await _load_level()
	_check("Al cargar la partida, tampoco", not _boy().visible)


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
