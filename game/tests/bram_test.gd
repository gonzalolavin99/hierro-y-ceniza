extends Node
## Prueba automática de Bram, el Carcelero (Hito 9, paso 5): en un suelo vacío con su patio, para que sea rápida.
## Quieto con Kael lejos; pelea al entrar; se calma al salir; cada golpe avisa, hiere si no se esquiva y termina.
## Ejecutar: Godot --headless --path game res://tests/bram_test.tscn (y bram_chain_test.tscn y bram_end_test.tscn, para la cadena y la victoria)

## Kael delante de Bram a esta distancia (dentro de su alcance).
const NEAR: float = 2.6
const FAR := Vector3(0.0, 0.1, 30.0)

## Qué parte prueba esta escena (bram_test: "golpes"; bram_chain_test: "cadena"; bram_end_test: "final"; bram_walk_test: "paseo"), para lanzarlas a la vez.
@export var part: String = "golpes"

var _player: Player
var _yard: BramYard
var _failures: int = 0


func _ready() -> void:
	SaveGame.path = "user://save_bram_test_%s.json" % part
	SaveGame.force_active = true
	SaveGame.erase()
	_floor()
	_player = (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	_player.start_with_all_arts = false
	_player.position = FAR
	add_child(_player)
	_yard = BramYard.new()
	_yard.rotation.y = PI  # Mira hacia +Z, por donde llega Kael.
	add_child(_yard)
	await _wait(0.5)
	Story.mark_heard(StoryMarks.SCENE_BRAM)
	await _run()
	Engine.time_scale = 1.0
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _run() -> void:
	match part:
		"golpes":
			await _enter_and_leave()
			await _moves()
		"final":
			await _victory()
		"paseo":
			await _walk()
		"cadena":
			await _chain()
			await _shackle()


# --- 1. Entrar y salir del patio ---------------------------------------------------------

func _enter_and_leave() -> void:
	var bram: Enemy = _yard.bram
	var bar: BossBar = _yard.find_children("*", "BossBar", true, false)[0]
	# La primera vez, antes de pelear, hablan.
	Story.reset()
	await _teleport(Vector3(0.0, 0.1, 6.0))
	await _wait(0.4)
	_check("La primera vez sale su escena, y Bram espera", _yard.intro != null and not _yard.is_active() and bram.state_name() == &"Scripted")
	_yard.intro._finish()
	await _wait(0.3)
	_check("…y al acabar empieza la pelea (solo una vez)", _yard.intro == null and _yard.is_active() and Story.heard(StoryMarks.SCENE_BRAM))
	await _teleport(FAR)
	await _wait(0.6)
	_check("Con Kael lejos, quieto y sin barra", bram.state_name() == &"Scripted" and not bar.is_showing())
	await _teleport(Vector3(0.0, 0.1, 6.0))
	await _wait(0.4)
	_check("Al entrar en el patio despierta y sale su barra (%s)" % bram.state_name(), bram.state_name() != &"Scripted" and bram.has_target() and bar.is_showing())
	_check("…y suena su música, fase 1 (%d)" % _yard.music_track(), _yard.is_active() and _yard.music_track() == 0)
	await _teleport(FAR)
	await _wait(0.4)
	_check("Al salir se calma (%s)" % bram.state_name(), bram.state_name() == &"Scripted" and not bram.has_target() and not _yard.is_active())
	# Con el primer golpe mortal, fase 2; al reiniciarse el mundo (Kael muere o descansa), otra vez la 1.
	await _teleport(Vector3(0.0, 0.1, 9.0))
	await _wait(0.4)
	bram.receive_deathblow(_player)
	await _wait(1.5)
	_check("El primer golpe mortal no lo vence: pasa a la fase 2 y cambia la música", _yard.phase() == 2 and _yard.music_track() == 1 and &"bram_double" in bram.mind.normal_patterns)
	await _teleport(FAR)
	Camps.reset_world()
	await _wait(0.4)
	_check("Al descansar o morir vuelve a la fase 1, curado", _yard.phase() == 1 and not &"bram_double" in bram.mind.normal_patterns and bram.health.ratio() == 1.0 and is_equal_approx(bram.idle_wait.x, 0.7) and bram.deathblows_left == 2)


# --- 2. Sus golpes -------------------------------------------------------------------------

func _moves() -> void:
	var bram: Enemy = _yard.bram
	for pattern: StringName in bram.moveset:
		var result: Dictionary = await _attack(pattern, NEAR)
		_check("%s avisa al menos 1 s (%.2f s)" % [pattern, result["warning"]], result["warning"] >= 1.0)
		_check("%s hiere a quien se queda delante (−%.0f)" % [pattern, result["damage"]], result["damage"] > 25.0)
		_check("%s termina, con un paso corto como mucho (%.2f m)" % [pattern, result["moved"]], result["ended"] and result["moved"] < 0.4)

	var side: Dictionary = await _attack(&"bram_hammer", NEAR, 1.8)
	_check("Un paso a un lado esquiva el martillazo (−%.0f)" % side["damage"], side["damage"] == 0.0)
	_check("…y se queda clavado, expuesto (%s)" % bram.state_name(), bram.state_name() == &"Recoil")
	bram.posture.reset()
	bram.receive_hit(HitData.create(_player, 10.0, 20.0))
	_check("…con la postura entera, no a medias (%.0f)" % bram.posture.current, bram.posture.current >= 19.0)
	await _wait(1.3)
	_check("…y luego se rehace (%s)" % bram.state_name(), bram.state_name() == &"Idle")
	var back: Dictionary = await _attack(&"bram_hammer", 4.4)
	_check("Desde más atrás tampoco llega (−%.0f)" % back["damage"], back["damage"] == 0.0)
	var wide: Dictionary = await _attack(&"bram_swing", NEAR, 1.8)
	_check("Ese paso corto no basta contra el barrido amplio (−%.0f)" % wide["damage"], wide["damage"] > 25.0)
	# Si Kael le pega sin parar, responde.
	bram.state_machine.transition_to(&"Idle")
	for i in 3:
		bram.receive_hit(HitData.create(_player, 5.0, 1.0))
	_check("A los tres golpes seguidos responde (%s)" % bram.state_name(), bram.state_name() == &"Attack")
	var slap: Dictionary = await _attack(&"bram_backhand", NEAR)
	_check("…con un manotazo que hiere (−%.0f)" % slap["damage"], slap["damage"] > 15.0)
	# Con los dos golpes, los alterna.
	bram.mind.predictable = false
	var seen: Dictionary = {}
	for i in 40:
		seen[bram.mind.pick_pattern(NEAR)] = true
	_check("Alterna los dos golpes %s" % [seen.keys()], seen.has(&"bram_swing") and seen.has(&"bram_hammer"))


# --- 3. La cadena -------------------------------------------------------------------------

func _chain() -> void:
	var bram: Enemy = _yard.bram
	var chain: EnemyChain = bram.chain
	_check("Lleva la cadena colgando", chain != null and chain.current_move() == EnemyChain.Move.REST)
	_check("La cadena está entre sus golpes rojos", &"bram_chain" in bram.mind.danger_patterns and bram.mind.danger_ratio > 0.0)
	var seen: Array = [-1.0]
	var peek := func() -> void:
		seen[0] = maxf(seen[0], chain.tip().y - bram.global_position.y)
	get_tree().physics_frame.connect(peek)
	var hit: Dictionary = await _attack(&"bram_chain", NEAR)
	get_tree().physics_frame.disconnect(peek)
	_check("Avisa girándola en alto (%.1f m) más de 1 s (%.2f s)" % [seen[0], hit["warning"]], seen[0] > 2.5 and hit["warning"] >= 1.0)
	_check("Quieto, hiere (−%.0f)" % hit["damage"], hit["damage"] > 25.0)
	var far: Dictionary = await _attack(&"bram_chain", 5.0)
	_check("También a 5 m (−%.0f)" % far["damage"], far["damage"] > 25.0)
	var jump: Dictionary = await _attack(&"bram_chain", 4.0, 0.0, func() -> void: _player.do_jump())
	_check("Saltando no toca a Kael (−%.0f)" % jump["damage"], jump["damage"] == 0.0)
	var out: Dictionary = await _attack(&"bram_chain", 6.6)
	_check("Fuera de su alcance no llega (−%.0f)" % out["damage"], out["damage"] == 0.0)
	# A media distancia (sin entrar en el alcance de sus puños) también pelea. Sin andar, para que siga lejos.
	bram.walk_speed = 0.0
	bram.idle_wait = Vector2(0.2, 0.4)
	_player.health.heal(9999.0)
	await _teleport(Vector3(0.0, 0.05, 4.6))
	bram.state_machine.transition_to(&"Idle")
	var used: bool = false
	for i in 60 * 8:
		_player.health.heal(9999.0)  # Que no muera aquí: Bram se calmaría y lo siguiente fallaría por azar.
		await get_tree().physics_frame
		used = used or chain.current_move() in [EnemyChain.Move.WHIRL, EnemyChain.Move.AIM]
	_check("A media distancia usa la cadena o el grillete", used)
	bram.walk_speed = 1.3


# --- 4. El grillete -----------------------------------------------------------------------

func _shackle() -> void:
	var bram: Enemy = _yard.bram
	var hit: Dictionary = await _attack(&"bram_shackle", 5.5)
	_check("El grillete avisa más de 1 s (%.2f s) y hiere a 5,5 m (−%.0f)" % [hit["warning"], hit["damage"]], hit["warning"] >= 1.0 and hit["damage"] > 20.0)
	var gap: float = bram.distance_to_target()
	_check("…y arrastra a Kael a sus pies (%.1f m)" % gap, gap > 1.4 and gap < 3.2)
	var side: Dictionary = await _attack(&"bram_shackle", 4.5, 1.8)
	_check("Un paso a un lado lo esquiva (−%.0f)" % side["damage"], side["damage"] == 0.0)
	_check("…y Bram queda expuesto mientras lo recoge (%s)" % bram.state_name(), bram.state_name() == &"Recoil")
	var jump: Dictionary = await _attack(&"bram_shackle", 4.0, 0.0, func() -> void: _player.do_jump())
	_check("Saltando tampoco engancha (−%.0f)" % jump["damage"], jump["damage"] == 0.0)
	await _wait(1.0)
	_check("La cadena vuelve a su mano", bram.chain.current_move() == EnemyChain.Move.REST and bram.chain.tip().distance_to(bram.global_position) < 2.5)


# --- 5. Vencerlo --------------------------------------------------------------------------

func _victory() -> void:
	var bram: Enemy = _yard.bram
	await _teleport(Vector3(0.0, 0.1, 6.0))
	await _wait(0.6)
	_check("Al entrar por primera vez, el anciano lo presenta", Story.heard(&"story_bram_before"))
	_check("Las puertas del lazareto, cerradas", not _yard.doors_open())
	var xp: int = _player.xp
	await _teleport(Vector3(0.0, 0.1, 1.6))
	bram.posture.add(bram.posture.max_posture + 1.0)
	await get_tree().physics_frame
	_check("Con la postura rota queda de rodillas (%s)" % bram.state_name(), bram.can_be_deathblowed())
	bram.receive_deathblow(_player)
	await _wait(3.0)
	_check("Con el primero se rehace, más fuerte", not bram.is_dead() and _yard.phase() == 2)
	bram.receive_deathblow(_player)
	await _wait(0.3)
	_check("El segundo golpe mortal lo vence", bram.is_dead() and not _yard.is_active())
	_check("Da su llave y enseña el Golpe de Martillo", &"bram_key" in _player.key_items and &"art_hammer" in _player.arts.unlocked)
	_check("Da experiencia (+%d)" % (_player.xp - xp), _player.xp > xp)
	var saved: Dictionary = SaveGame.read()
	_check("Todo queda guardado, también la experiencia", "boss_bram" in saved["story"]["heard"] and "bram_key" in saved["key_items"] and "art_hammer" in saved["arts"] and int(saved["xp"]) == _player.xp)
	_check("El aviso de lo ganado espera a que acabe la escena", _yard.find_children("*", "RewardNotice", true, false).is_empty())
	await _wait(3.6)
	var scenes: Array = _yard.get_children().filter(func(n: Node) -> bool: return n is AfterScene)
	_check("Sale la escena de lo que queda: el jergón", scenes.size() == 1 and (scenes[0] as AfterScene).shot == &"first")
	(scenes[0] as AfterScene)._skip()
	await _wait(0.3)
	var notices: Array[Node] = _yard.find_children("*", "RewardNotice", true, false)
	_check("Al acabar, un aviso en pantalla dice qué se ha ganado", notices.size() == 1 and (notices[0] as RewardNotice).text().contains("Golpe de Martillo"))
	_check("El lazareto sigue cerrado: ahora decide Kael", not _yard.doors_open() and _yard.people == null and LazaretDoor.undecided())
	_check("La música se apaga", _yard.music_track() == -1)
	# Partida antigua: Bram ya vencido, pero sin la recompensa.
	_player.key_items.clear()
	_player.arts.reset_unlocked()
	await _teleport(FAR)
	await _wait(0.2)
	bram.queue_free()
	await _wait(0.2)
	await _teleport(Vector3(0.0, 0.1, 6.0))
	await _wait(0.3)
	_check("Una partida antigua con Bram vencido recoge la recompensa al volver", &"bram_key" in _player.key_items and &"art_hammer" in _player.arts.unlocked)


# --- 6. Camina despacio y vuelve a su puerta ----------------------------------------------

func _walk() -> void:
	var bram: Enemy = _yard.bram
	# Solo se prueba el andar: sin ataques.
	bram.ranged_patterns = []
	bram.idle_wait = Vector2(1000.0, 1000.0)
	await _teleport(Vector3(0.0, 0.1, 9.5))
	await _wait(3.0)
	var walked: float = bram.global_position.length()
	_check("Con Kael lejos, camina hacia él despacio (%.1f m en 3 s)" % walked, walked > 2.0 and walked < 4.5)
	await _wait(3.0)
	var gap: float = bram.distance_to_target()
	_check("…hasta tenerlo a su alcance (%.1f m)" % gap, gap < bram.attack_range + 0.1)
	await _teleport(FAR)
	await _wait(1.0)
	_check("Al irse Kael se calma y vuelve hacia su puerta", bram.state_name() == &"Scripted" and bram.velocity.z < -0.5)
	await _wait(6.0)
	_check("…llega y vuelve a mirar al patio (a %.1f m)" % bram.global_position.length(), bram.global_position.length() < 0.5 and bram.get_facing().z > 0.9)


# --- Ayudantes ------------------------------------------------------------------------------

## Kael quieto delante de Bram a `distance` metros (`side`: hacia un lado) recibe ese ataque.
## `before_impact` se llama 0,1 s antes del golpe. Devuelve daño, aviso y si terminó.
func _attack(pattern: StringName, distance: float, side: float = 0.0, before_impact: Callable = Callable()) -> Dictionary:
	var bram: Enemy = _yard.bram
	bram.mind.predictable = true
	bram.idle_wait = Vector2(1000.0, 1000.0)
	bram.posture.reset()
	_player.posture.reset()
	_player.health.heal(9999.0)
	await _teleport(Vector3(0.0, 0.05, distance))
	await _wait(0.15)
	bram.state_machine.transition_to(&"Idle")
	bram.global_position = Vector3(0.0, bram.global_position.y, 0.0)
	bram.model.rotation.y = 0.0
	var life: float = _player.health.current
	bram.state_machine.transition_to(&"Attack", {"pattern": pattern, "delay": 0.0})
	# El paso a un lado llega cuando Bram ya no gira hacia Kael.
	var warning: float = -1.0
	var elapsed: float = 0.0
	var called: bool = false
	var ended: bool = false
	var windup: float = AttackPattern.find(pattern).swings[0].windup
	while elapsed < 9.0:
		await get_tree().physics_frame
		elapsed += get_physics_process_delta_time()
		if not called and elapsed >= windup - 0.1:
			called = true
			if side != 0.0:
				_player.global_position += Vector3(side, 0.0, 0.0)
			if before_impact.is_valid():
				before_impact.call()
		if warning < 0.0 and bram.hitbox.is_active():
			warning = elapsed
		if bram.state_name() != &"Attack":
			ended = true
			break
	return {"moved": Vector2(bram.global_position.x, bram.global_position.z).length(), "damage": life - _player.health.current, "warning": warning, "ended": ended}


func _floor() -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(100.0, 1.0, 100.0)
	shape.shape = box
	shape.position.y = -0.5
	body.add_child(shape)
	add_child(body)


func _teleport(at: Vector3) -> void:
	_player.global_position = at
	_player.velocity = Vector3.ZERO
	_player.push = Vector3.ZERO
	_player.reset_physics_interpolation()
	if not _player.is_dead():
		_player.state_machine.transition_to(&"Ground")
	await get_tree().physics_frame


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
