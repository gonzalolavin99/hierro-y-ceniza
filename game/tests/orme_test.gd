extends Node
## Prueba automática de Orme, fase 1 (docs/19 §6) en el nivel real: va subido en su máquina; los golpes a las patas le
## cuentan a él; cada pata rota la frena; sus tres ataques; el agua la hace resbalar; con la postura rota cae al alcance de
## Kael, vuelve a subir si no lo remata, y con el golpe mortal la máquina queda rota y sigue a pie; morir lo reinicia todo.
## Ejecutar: Godot --headless --path game res://tests/orme_test.tscn

const TEST_PATH: String = "user://save_orme_test.json"

var _failures: int = 0
var _player: Player
var _yard: OrmeYard
var _machine: OrmeMachine


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	add_child(load("res://scenes/levels/river_city.tscn").instantiate())
	await _wait(0.6)
	for node in get_tree().get_nodes_in_group("enemies"):
		if not node is Orme:
			(node as Enemy).aggro_range = 0.0
	_player = get_tree().get_first_node_in_group("player") as Player
	_yard = get_tree().root.find_child("OrmeYard", true, false) as OrmeYard
	_machine = _yard.machine
	var orme: Orme = _yard.orme
	_check("Orme está subido en su máquina, quieta", orme.riding and orme.global_position.y > RiverCityLayout.DAM_Y + 1.8 and _machine.move == OrmeMachine.Move.PARKED)
	_stand(Vector3(0.0, 0.1, -12.0))
	_check("La primera vez, antes, la escena", await _until(func() -> bool: return _yard.intro != null, 2.0) and _machine.move == OrmeMachine.Move.PARKED)
	Engine.time_scale = 6.0
	var said: Array[String] = []
	var listen := func(speaker: StringName, event: StringName, _id: String) -> void: said.append("%s/%s" % [speaker, event])
	Voice.spoken.connect(listen)
	_check("Hablan los dos, y termina sola", await _until(func() -> bool: return _yard.intro == null, 90.0) and said.has("orme/intro_4") and said.has("kael_scene/orme_2"))
	Voice.spoken.disconnect(listen)
	Engine.time_scale = 1.0
	_check("…y Orme sigue arriba, con su postura", orme.riding and orme.state_name() == &"Ride" and orme.body.acting.manner == &"heavy")
	_check("Empieza el duelo", await _until(func() -> bool: return _yard.is_active() and _machine.move != OrmeMachine.Move.PARKED, 2.0))
	_check("…con su barra y su música", _yard._bar.is_showing() and _yard.music_track() == 0)
	await _attacks()
	await _legs(orme)
	await _water()
	await _fall(orme)
	_check("Sin daño raro: Kael sigue en el patio", absf(_player.global_position.y - RiverCityLayout.DAM_Y) < 1.0)
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _attacks() -> void:
	# Los virotes, de lejos.
	_place(Vector3(0.0, 0.0, 6.0))
	_stand(Vector3(0.0, 0.1, -5.0))
	var life: float = _player.health.current
	_machine._start_aim()
	var most: Array[int] = [0]
	await _until(func() -> bool:
		most[0] = maxi(most[0], get_tree().get_node_count_in_group("enemy_projectiles"))
		return _machine.move == OrmeMachine.Move.ROLL, 4.0)
	await _wait(0.7)
	_check("Dispara, y los virotes hieren a quien se queda quieto", most[0] > 0 and _player.health.current < life)
	# La embestida, de frente.
	_place(Vector3(0.0, 0.0, 6.0))
	_stand(Vector3(0.0, 0.1, -2.5))
	life = _player.health.current
	_machine._draw_back()
	await _until(func() -> bool: return _machine.move == OrmeMachine.Move.ROLL, 5.0)
	_check("La embestida alcanza de frente", _player.health.current < life)
	_place(Vector3(0.0, 0.0, 6.0))
	_stand(Vector3(0.0, 0.1, -2.5))
	var before: float = _yard.orme.posture.current
	_machine._draw_back()
	Input.action_press("block")
	await _until(func() -> bool:
		_player.deflect_timer = 1.0
		return _machine.move in [OrmeMachine.Move.HELD, OrmeMachine.Move.ROLL], 5.0)
	Input.action_release("block")
	_check("Desviada, se queda parada y a Orme le duele la postura (+%.0f)" % (_yard.orme.posture.current - before), _machine.move == OrmeMachine.Move.HELD and _yard.orme.posture.current > before + 15.0)
	_place(Vector3(0.0, 0.0, -12.0))
	_stand(Vector3(14.0, 0.1, 10.0))
	_machine._draw_back()
	_machine._timer = OrmeMachine.DRAW_TIME
	_check("Contra el muro, se clava", await _until(func() -> bool: return _machine.move == OrmeMachine.Move.HELD, 2.0))
	# El giro, a quien se le pega.
	for jumps: bool in [false, true]:
		_place(Vector3(0.0, 0.0, 6.0))
		_stand(Vector3(2.6, 0.1, 6.0))
		life = _player.health.current
		_machine._wind(_player)
		await _until(func() -> bool: return _machine.move != OrmeMachine.Move.WIND or _machine._timer > OrmeMachine.WIND_TIME - 0.1, 2.0)
		if jumps:
			_player.do_jump()
			_player.state_machine.transition_to(&"Air")
		await _until(func() -> bool: return _machine.move == OrmeMachine.Move.ROLL, 2.0)
		_check("El giro %s" % ("se salta" if jumps else "alcanza al que está al lado"), (_player.health.current < life) != jumps)


func _legs(orme: Orme) -> void:
	_place(Vector3(0.0, 0.0, 6.0))
	orme.posture.reset()
	orme.health.heal(999.0)
	_stand(Vector3(-2.9, 0.1, 4.0))
	_player.snap_facing(Vector3.RIGHT)
	_machine._hold(60.0)
	var life: float = orme.health.current
	await get_tree().process_frame
	Input.action_press("attack")
	await _wait(0.1)
	Input.action_release("attack")
	await _until(func() -> bool: return orme.health.current < life, 2.0)
	_check("Un tajo de verdad en la pata le cuenta a Orme (%.0f)" % (life - orme.health.current), orme.health.current < life and _machine.legs[0] < OrmeMachine.LEG_STRENGTH)
	await _wait(0.6)
	var quick: float = _machine._lame()
	var posture: float = orme.posture.current
	_machine.receive_hit(HitData.create(_player, 70.0, 4.0))
	_check("La pata más cercana cede, y duele", _machine.legs[0] <= 0.0 and _machine.broken_legs() == 1 and orme.posture.current > posture + 30.0)
	_check("…y la máquina va más lenta", _machine._lame() < quick)
	_check("Un golpe ya no cuenta en la pata rota, sino en otra", _machine.nearest_leg(_player.global_position) > 0)


func _water() -> void:
	var lane: FloodLane = _yard.lanes[0]
	_place(Vector3(0.0, 0.0, 6.0))
	_stand(Vector3(0.0, 0.1, -14.0))
	lane.open()
	await _wait(1.0)
	_check("El agua llega a todo el carril", lane.is_wet(_yard.to_global(Vector3(15.0, 0.0, -6.0))) and not lane.is_wet(_yard.to_global(Vector3.ZERO)))
	_yard.orme.posture.reset()
	_machine._charge()
	_check("Embestir sobre el agua la hace resbalar", await _until(func() -> bool: return _machine.move == OrmeMachine.Move.SLIP, 3.0))
	_check("…y queda expuesta", _machine.is_exposed() and _yard.orme.posture.current >= OrmeMachine.SLIP_POSTURE - 2.0)


func _fall(orme: Orme) -> void:
	_place(Vector3(0.0, 0.0, 6.0))
	_stand(Vector3(-3.4, 0.1, 6.0))
	orme.broken_duration = 1.0
	orme.posture.add(999.0)
	await _wait(0.7)
	_check("Con la postura rota cae al suelo, junto a Kael", not orme.riding and orme.can_be_deathblowed() and orme.global_position.y < RiverCityLayout.DAM_Y + 0.5
			and orme.global_position.distance_to(_player.global_position) < 3.0)
	_check("Si no lo rematan, vuelve a subir", await _until(func() -> bool: return orme.riding and orme.global_position.distance_to(_machine.seat()) < 0.2, 4.0))
	_check("…y la máquina sigue", _machine.move == OrmeMachine.Move.ROLL)
	orme.broken_duration = 4.5
	_place(Vector3(0.0, 0.0, 6.0))
	_stand(Vector3(-3.4, 0.1, 6.0))
	orme.posture.add(999.0)
	await _wait(0.7)
	_check("Kael lo remata", _player.try_deathblow())
	await _until(func() -> bool: return orme.phase() == 2, 2.0)
	_check("La máquina queda rota y él sigue a pie", _machine.move == OrmeMachine.Move.WRECK and orme.phase() == 2 and not orme.riding)
	_check("Cambia la música", await _until(func() -> bool: return _yard.music_track() == 1, 5.0))
	_check("Sus hombres se van", await _until(func() -> bool: return _machine.crew.all(func(m: Mannequin) -> bool: return not m.visible), 13.0))
	_check("…y Orme pelea", not orme.riding and orme.state_name() not in [&"Ride", &"Rally"])
	for pattern: StringName in [&"orme_mallet", &"orme_bolt"]:
		orme.state_machine.transition_to(&"Idle", {"wait": 99.0})
		_stand(Vector3(8.0, 0.1, -12.0))
		var gap: float = 1.8 if pattern == &"orme_mallet" else 7.0
		orme.global_position = _player.global_position + Vector3(-gap, 0.0, 0.0)
		orme.reset_physics_interpolation()
		await _wait(0.1)
		var life: float = _player.health.current
		orme.state_machine.transition_to(&"Attack", {"pattern": pattern, "delay": 0.0})
		_check("A pie: %s alcanza a quien se queda quieto" % pattern, await _until(func() -> bool: return _player.health.current < life, 3.0))
	Camps.reset_world()
	await _wait(0.5)
	_check("Al morir o descansar, todo vuelve a empezar", orme.riding and orme.phase() == 1 and _machine.move == OrmeMachine.Move.PARKED and _machine.broken_legs() == 0
			and _machine.crew[0].visible and not _yard.is_active())
	Story.mark_heard(StoryMarks.ORME_LETTER)
	orme.riding = false
	orme.machine.wreck()
	orme.deathblows_left = 1
	orme.receive_deathblow(_player)
	await _wait(0.5)
	_check("Vencido: queda guardado y Kael tiene sus cuadernos", Story.heard(StoryMarks.BOSS_ORME) and OrmeYard.KEY_ITEM in _player.key_items)
	_check("Con la carta guardada, el anciano se corrige", await _until(func() -> bool: return Story.heard(&"story_orme_after"), 12.0))


## Pone la máquina (en el patio) mirando al norte, tranquila.
func _place(at: Vector3) -> void:
	_machine.global_transform = Transform3D(Basis(), _yard.to_global(at + Vector3.UP * 0.02))
	_machine.reset_physics_interpolation()
	_machine._rest = 60.0
	_machine._go(OrmeMachine.Move.ROLL)
	_yard.orme.posture.reset()


func _stand(at: Vector3) -> void:
	_player.global_position = _yard.to_global(at)
	_player.velocity = Vector3.ZERO
	_player.push = Vector3.ZERO
	_player.health.heal(999.0)
	_player.posture.reset()
	_player.reset_physics_interpolation()
	_player.snap_facing(Vector3.BACK)
	if _player.state_machine.current.name != &"Ground":
		_player.state_machine.transition_to(&"Ground")


func _until(done: Callable, seconds: float) -> bool:
	var left: float = seconds
	while left > 0.0 and not done.call():
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	return done.call()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
