extends Node
## Prueba automática de Aren (Acto IV, docs/20 §7): espera sentado y no se le puede golpear; la conversación termina en
## pregunta solo con cuatro gestos; bajar la espada no abre la pelea; al volver tras morir no se repite la conversación, y se
## puede bajar entonces; tres fases, cada una con lo suyo; en la tercera suelta el escudo; morir lo reinicia todo.
## Ejecutar: Godot --headless --path game res://tests/aren_test.tscn

var _failures: int = 0
var _player: Player
var _yard: ArenYard
var _said: Array[String] = []
var _ends: Array[StringName] = []


func _ready() -> void:
	SaveGame.path = "user://save_aren_test.json"
	SaveGame.force_active = true
	SaveGame.erase()
	add_child(load("res://scenes/levels/frontier.tscn").instantiate())
	await _wait(0.6)
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.aggro_range = 0.0
	_player = get_tree().get_first_node_in_group("player") as Player
	_yard = get_tree().root.find_child("ArenYard", true, false) as ArenYard
	for child in _yard.ended.get_connections():  # Aquí no hacen falta los finales.
		_yard.ended.disconnect(child.callable)
	_yard.ended.connect(func(which: StringName) -> void: _ends.append(which))
	Voice.spoken.connect(func(speaker: StringName, event: StringName, _id: String) -> void: _said.append("%s/%s" % [speaker, event]))
	var aren: Aren = _yard.aren
	_check("Aren espera sentado, sin el escudo en el brazo", aren.waiting and aren.body.acting.manner == &"sit" and not aren.has_shield() and _yard._shield.visible)
	_check("Mientras espera, no se le puede golpear", aren.receive_hit(HitData.create(_player, 50.0, 50.0)) == HitData.Result.IGNORED and aren.health.ratio() == 1.0)
	await _talk_without(aren)
	await _phases(aren)
	await _death(aren)
	await _lowering(aren)
	SaveGame.erase()
	for path in ArenYard.MUSIC:
		_check("Suena %s" % path.get_file(), ResourceLoader.exists(path))
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Sin gestos: no hay pregunta.
func _talk_without(aren: Aren) -> void:
	_stand(Vector3(0.0, 0.1, -1.0))
	_check("Al acercarse, hablan", await _until(func() -> bool: return _yard.scene != null, 2.0))
	Engine.time_scale = 8.0
	var asked: Array[bool] = [false]
	_check("La conversación termina sola", await _until(func() -> bool:
		asked[0] = asked[0] or (_yard.scene != null and _yard.scene.shot == &"choice")
		return _yard.scene == null, 160.0))
	Engine.time_scale = 1.0
	_check("Sin los cuatro gestos no hay pregunta: Kael la levanta", not asked[0] and _said.has("kael_scene/aren_raise") and _said.has("kael_scene/aren_silent"))
	_check("Sabe que no ha tocado a los suyos, y que no ha comido", _said.has("aren/clean") and not _said.has("aren/fought") and not _said.has("aren/soup"))
	_check("Lo han dicho todo", ["intro_1", "intro_2", "intro_3", "intro_4", "intro_5", "intro_6", "raise"].all(func(e: String) -> bool: return _said.has("aren/" + e)))
	_check("Empieza el duelo, con escudo y barra", _yard.is_active() and aren.has_shield() and aren.shield and not aren.waiting and _yard._bar.is_showing())
	_check("Está de pie, en guardia", aren.body.acting.manner == &"")


func _phases(aren: Aren) -> void:
	aren.state_machine.transition_to(&"Idle", {"wait": 60.0})
	_check("Fase 1: el muro", _yard.phase() == 1 and &"shield_combo" in aren.moveset and aren.mind.can_grab == false)
	# De frente, el escudo para también mientras ataca.
	_stand(Vector3(0.0, 0.1, -1.0))
	await _wait(0.4)
	aren.state_machine.transition_to(&"Attack", {"pattern": &"aren_measure"})
	await _wait(0.2)
	_check("El escudo para de frente, incluso atacando", aren.receive_hit(HitData.create(_player, 20.0, 10.0)) == HitData.Result.BLOCKED)
	aren.receive_deathblow(_player)
	await _wait(0.2)
	_check("Fase 2: el maestro", _yard.phase() == 2 and not aren.shield and &"aren_bram" in aren.moveset and aren.has_shield() and _said.has("aren/phase_2"))
	await _until(func() -> bool: return aren.state_name() != &"Rally", 4.0)
	for pattern: StringName in Aren.LESSONS:
		Voice.reset()
		aren.state_machine.transition_to(&"Attack", {"pattern": pattern})
		await get_tree().process_frame
		_check("Nombra de quién es: %s" % pattern, _said.has("aren/%s" % Aren.LESSONS[pattern]))
		await _until(func() -> bool:
			_heal()  # Kael está quieto: si muriera, el patio se reiniciaría (como debe) y no habría fase 3.
			return aren.state_name() != &"Attack", 6.0)
	Voice.reset()
	aren.state_machine.transition_to(&"Idle", {"wait": 60.0})
	aren.receive_deathblow(_player)
	await _wait(0.2)
	_check("Fase 3: a dos manos", _yard.phase() == 3 and &"aren_two_hand" in aren.moveset and aren.mind.delay_chance() >= 0.4 and _said.has("aren/phase_3"))
	await _wait(2.0)
	_check("Ha soltado el escudo, y se queda en el suelo", not aren.has_shield() and _yard._shield.visible and _yard._shield.position.y < 0.2)
	await _until(func() -> bool: return aren.state_name() != &"Rally", 4.0)
	# Cada ataque suyo hiere a quien se queda quieto.
	for pattern: StringName in [&"aren_measure", &"aren_varga", &"aren_bram", &"aren_ilse", &"aren_two_hand", &"aren_late", &"aren_feint"]:
		_heal()
		aren.state_machine.transition_to(&"Idle", {"wait": 60.0})
		var spot: Vector3 = aren.global_position - _yard.global_position
		if maxf(absf(spot.x), absf(spot.z)) > 9.0:
			aren.global_position = _yard.global_position
		_player.global_position = aren.global_position + Vector3(0.0, 0.05, -1.9)
		_player.velocity = Vector3.ZERO
		_player.state_machine.transition_to(&"Ground")
		aren.model.rotation.y = 0.0
		await _wait(0.5)
		var life: float = _player.health.current
		aren.state_machine.transition_to(&"Attack", {"pattern": pattern, "delay": 0.0})
		await _until(func() -> bool: return _player.health.current < life or aren.state_name() != &"Attack", 6.0)
		_check("Hiere: %s (−%.0f)" % [pattern, life - _player.health.current], _player.health.current < life)


## Morir: todo vuelve a su sitio.
func _death(aren: Aren) -> void:
	_player.global_position = Relief.to_world(FrontierLayout.LAST_FIRE + Vector3(2.0, 0.1, 0.0))
	get_tree().call_group("arenas", "reset_arena")
	await _wait(0.4)
	_check("Al morir Kael, Aren vuelve a sentarse en su sitio", aren.waiting and aren.body.acting.manner == &"sit" and _yard.phase() == 1 and aren.global_position.distance_to(_yard.to_global(ArenYard.SEAT_AT)) < 0.3)
	_check("…con el escudo y los valores del principio", aren.shield and not aren.has_shield() and _yard._shield.visible and aren.damage_scale < 1.31 and &"shield_combo" in aren.moveset)
	_said.clear()
	_stand(Vector3(0.0, 0.1, -7.0))
	await _wait(1.0)
	_check("Al volver, se levanta y no repite la conversación", await _until(func() -> bool: return _said.has("aren/again"), 2.0) and _yard.scene == null and aren.body.acting.manner == &"calm")
	_check("Sin los gestos no se ofrece bajarla", not _yard.offers_interaction(_player))
	_check("Al rato empieza él", await _until(func() -> bool: return _yard.is_active(), ArenYard.PATIENCE + 1.0))
	_player.global_position = Relief.to_world(FrontierLayout.LAST_FIRE + Vector3(2.0, 0.1, 0.0))
	_yard.reset_arena()
	await _wait(0.3)


## Con cuatro gestos.
func _lowering(aren: Aren) -> void:
	for mark: StringName in [StoryMarks.DOV_TRUTH, StoryMarks.ILSE_LISTENED, StoryMarks.CAPITAL_REGISTER]:
		Story.mark_heard(mark)
	_check("Con tres no basta", not Endings.can_lower_sword())
	Story.mark_heard(StoryMarks.DESERTER_SPARED)
	await _wait(0.2)
	_check("Dov está a su lado", _yard.dov.visible)
	_stand(Vector3(0.0, 0.1, -8.0))
	await _until(func() -> bool: return _yard._noticed, 2.0)
	_check("Al volver tras morir se puede bajar la espada", _yard.offers_interaction(_player))
	# La conversación entera, con la pregunta. Esta vez Kael se sentó a comer, y también hizo caer a alguno.
	_yard.reset_arena()
	Story.mark_heard(StoryMarks.SHELTER_SOUP)
	Story.mark_heard(StoryMarks.CORDON_FOUGHT)
	Story.unmark(StoryMarks.SCENE_AREN)
	_said.clear()
	_stand(Vector3(0.0, 0.1, -1.0))
	await _until(func() -> bool: return _yard.scene != null, 2.0)
	Engine.time_scale = 8.0
	_check("Con cuatro, llega la pregunta", await _until(func() -> bool: return _yard.scene != null and _yard.scene.shot == &"choice", 160.0))
	_check("Kael sabe la fecha y Dov habla", _said.has("kael_scene/aren_knows") and _said.has("dov/aren_side"))
	_check("Sabe las dos cosas", _said.has("aren/soup") and _said.has("aren/fought") and not _said.has("aren/clean"))
	_yard.scene.box.choose(1)
	await _until(func() -> bool: return _yard.scene == null, 100.0)
	Engine.time_scale = 1.0
	_check("Baja la espada y enseña lo que tiene", _said.has("kael_scene/aren_lower") and _said.has("aren/lower") and _said.has("kael_scene/aren_proof"))
	_check("Se sienta a su lado", _yard.bridge != null and Potato.has(aren.body) and not _player.sword_lowered)
	Engine.time_scale = 4.0
	await _until(func() -> bool: return _yard.bridge == null, 60.0)
	Engine.time_scale = 1.0
	_check("Aren le da una patata", _said.has("aren/peel"))
	_check("No hay pelea: empieza el juicio", _ends == [&"trial"] and not _yard.is_active() and aren.waiting)


func _stand(at: Vector3) -> void:
	_player.global_position = _yard.to_global(at)
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	_player.snap_facing(Vector3.BACK)


func _heal() -> void:
	_player.health.heal(9999.0)
	_player.posture.reset()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _until(done: Callable, seconds: float) -> bool:
	var left: float = seconds
	while left > 0.0 and not done.call():
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	return done.call()


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
