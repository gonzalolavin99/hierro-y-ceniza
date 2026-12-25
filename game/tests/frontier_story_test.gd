extends Node
## Prueba automática de lo que se cuenta en la Frontera (Acto IV, docs/22): la llegada, el Regente en el camino (una vez cada
## una), la sopa del Abrigo (no da nada, y Aren lo sabrá), el corneta que se rinde sin morir, las luces que se apagan, la nana,
## y la puerta que Kael abre solo si Aren cae.
## Ejecutar: Godot --headless --path game res://tests/frontier_story_test.tscn

const TEST_PATH: String = "user://save_frontier_story_test.json"

var _failures: int = 0
var _player: Player
var _said: Array[String] = []
var _shots: Array[StringName] = []


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	add_child(load("res://scenes/levels/frontier.tscn").instantiate())
	await _wait(0.4)
	_player = get_tree().get_first_node_in_group("player") as Player
	Voice.spoken.connect(func(speaker: StringName, event: StringName, _id: String) -> void: _said.append("%s/%s" % [speaker, event]))
	_check("Sin haber vencido a Orme, no hay escena", _scene() == null)
	Story.mark_heard(StoryMarks.BOSS_ORME)
	Story.mark_heard(StoryMarks.FRANK_MET)
	Story.mark_heard(StoryMarks.FRANK_FREED)
	await _arrival()
	await _regent()
	await _soup()
	await _song()
	await _bugler()
	await _door()
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _arrival() -> void:
	_put(Vector3(0.0, 0.1, 4.0))
	await _until(func() -> bool: return _scene() != null, 2.0)
	_check("La llegada", _scene() is FrontierArrival)
	await _play()
	_check("Sus planos, en orden %s" % str(_shots), _shots == [&"pass", &"wheels", &"carter", &"frank", &"border"])
	_check("Queda marcada, y Kael puede andar", Story.heard(StoryMarks.SCENE_FRONTIER) and _player.state_machine.current.name == &"Ground")
	await _wait(1.0)
	_check("No se repite", _scene() == null)


func _regent() -> void:
	_put(Vector3(1.0, 0.1, 29.0))
	await _until(func() -> bool: return _scene() != null, 2.0)
	_check("El Regente, junto al carro", _scene() is RegentScene)
	await _play()
	_check("Pregunta por el camino, y Kael contesta", _said.has("regent/road_long") and _said.has("kael_scene/road_2"))
	_check("Sin la carta, no se habla de Orme", not _said.has("regent/road_orme"))
	_check("Pide lo de Aren", _said.has("regent/road_aren") and Story.heard(StoryMarks.SCENE_REGENT))
	await _wait(1.0)
	_check("Tampoco se repite", _scene() == null)


func _soup() -> void:
	var seat := get_tree().get_first_node_in_group("soup_seat") as SoupSeat
	_player.global_position = seat.to_global(Vector3(-0.9, 0.1, -0.3))
	_player.reset_physics_interpolation()
	await _wait(0.5)
	_check("Hay un sitio libre en la mesa", seat.offers_interaction(_player) and seat.girl != null)
	_player.health.current = 40.0
	Input.action_press("interact")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("interact")
	await _until(func() -> bool: return _scene() != null, 1.0)
	_check("Se sienta", _scene() is SoupScene)
	var held: Array[bool] = [false]
	await _play(func() -> void: held[0] = held[0] or not seat.bowl.visible)
	_check("Come, con el cuenco en las manos", held[0] and seat.bowl.visible)
	_check("La niña pregunta por la cinta", _said.has("villager/soup_who") and _said.has("kael_scene/soup_2") and _said.has("villager/soup_mother"))
	_check("Una vez", Story.heard(StoryMarks.SHELTER_SOUP) and not seat.offers_interaction(_player))
	_check("No da nada: ni vida", is_equal_approx(_player.health.current, 40.0))
	_player.restore()


func _song() -> void:
	var song := get_tree().get_first_node_in_group("lullaby") as Lullaby
	_check("Lejos no se oye la nana", not song.can_be_heard())
	_put(FrontierLayout.LAST_FIRE + Vector3(2.0, 0.1, 2.0))
	_check("Desde la última fogata, alguien canta", song.stream != null and await _until(func() -> bool: return song.playing, 5.0))


func _bugler() -> void:
	var corneta := get_tree().get_nodes_in_group("enemies").filter(func(e: Enemy) -> bool: return e is Corneta)[0] as Corneta
	var lights := get_tree().get_first_node_in_group("shelter_lights") as ShelterLights
	var tents: Array = lights.tents()
	_check("Las tiendas están encendidas", tents.size() >= 4 and tents.all(func(t: LitTent) -> bool: return t.lit))
	corneta.blow()
	await _wait(1.0)
	_check("Suena el cuerno: se apagan una a una", lights.dark and tents.any(func(t: LitTent) -> bool: return not t.lit) and tents.any(func(t: LitTent) -> bool: return t.lit))
	_check("…y la nana se calla", not (get_tree().get_first_node_in_group("lullaby") as Lullaby).can_be_heard())
	await _wait(tents.size() * ShelterLights.EVERY + 0.5)
	_check("Todo a oscuras", tents.all(func(t: LitTent) -> bool: return not t.lit) or not lights.dark)
	_said.clear()
	Voice.reset()
	_player.global_position = corneta.global_position + Vector3(1.5, 0.1, -2.0)
	_player.reset_physics_interpolation()
	corneta.receive_deathblow(_player)
	await _wait(0.4)
	_check("El corneta suelta el cuerno y lo dice", corneta.is_dead() and not corneta.horn.visible and corneta.visible and _said.has("guard/horn_quits"))
	_check("Aren lo sabrá", Story.heard(StoryMarks.CORDON_FOUGHT))
	_check("Se va por la puerta", await _until(func() -> bool: return not corneta.visible, Corneta.GONE_AFTER + 1.0))
	corneta.reset_to_post()
	await _wait(0.1)
	_check("Al descansar, vuelve a su puesto", corneta.visible and corneta._dropped == null and not corneta.is_dead())
	_put(FrontierLayout.LAST_FIRE + Vector3(2.0, 0.1, 2.0))
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.aggro_range = 0.0
		if enemy.cordon:
			enemy.reset_to_post()
	_check("En calma, vuelven las luces", await _until(func() -> bool: return tents.all(func(t: LitTent) -> bool: return t.lit), ShelterLights.CALM + tents.size() * ShelterLights.EVERY + 3.0))


func _door() -> void:
	var yard := get_tree().root.find_child("ArenYard", true, false) as ArenYard
	for child in yard.ended.get_connections():
		yard.ended.disconnect(child.callable)
	var ends: Array[StringName] = []
	yard.ended.connect(func(which: StringName) -> void: ends.append(which))
	Story.mark_heard(StoryMarks.SCENE_AREN)
	_player.global_position = yard.to_global(Vector3(0.0, 0.1, 2.0))
	_player.reset_physics_interpolation()
	yard.start_fight()
	await _wait(0.3)
	yard.aren.deathblows_left = 1
	yard.aren.receive_deathblow(_player)
	await _until(func() -> bool: return yard.bridge != null, ArenYard.AFTER_FALL + 2.0)
	_check("Si Aren cae, sigue la escena de la puerta", yard.bridge != null and ends.is_empty())
	await _play()
	_check("La tienda, la puerta y el camino %s" % str(_shots), _shots == [&"tent", &"door", &"beyond"])
	_check("Y entonces, la leyenda", ends == [&"legend"])


func _scene() -> LevelCutscene:
	return get_tree().get_first_node_in_group("cutscene") as LevelCutscene


## Deja correr la escena entera (deprisa) y apunta sus planos.
func _play(each: Callable = Callable()) -> void:
	_shots.clear()
	Engine.time_scale = 6.0
	var scene: LevelCutscene = _scene()
	_check("La escena termina sola", await _until(func() -> bool:
		if not is_instance_valid(scene) or scene.is_done():
			return true
		if scene.shot != &"" and scene.shot not in _shots:
			_shots.append(scene.shot)
		if each.is_valid():
			each.call()
		return false, 150.0))
	Engine.time_scale = 1.0
	await _wait(0.4)


func _put(at: Vector3) -> void:
	_player.global_position = Relief.to_world(at)
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()


func _until(done: Callable, seconds: float) -> bool:
	var left: float = seconds
	while left > 0.0:
		if done.call():
			return true
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	return done.call()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
