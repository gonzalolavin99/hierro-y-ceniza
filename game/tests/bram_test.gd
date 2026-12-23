extends Node
## Prueba automática de Bram, el Carcelero (Hito 9, paso 5): en un suelo vacío con su patio, para que sea rápida.
## Quieto con Kael lejos; pelea al entrar; se calma al salir; cada golpe avisa, hiere si no se esquiva y termina.
## Ejecutar: Godot --headless --path game res://tests/bram_test.tscn

const TEST_PATH: String = "user://save_bram_test.json"
## Kael delante de Bram a esta distancia (dentro de su alcance).
const NEAR: float = 2.6
const FAR := Vector3(0.0, 0.1, 30.0)

var _player: Player
var _yard: BramYard
var _failures: int = 0


func _ready() -> void:
	SaveGame.path = TEST_PATH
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
	await _run()
	Engine.time_scale = 1.0
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _run() -> void:
	await _enter_and_leave()
	await _moves()


# --- 1. Entrar y salir del patio ---------------------------------------------------------

func _enter_and_leave() -> void:
	var bram: Enemy = _yard.bram
	var bar: BossBar = _yard.find_children("*", "BossBar", true, false)[0]
	_check("Con Kael lejos, quieto y sin barra", bram.state_name() == &"Scripted" and not bar.is_showing())
	await _teleport(Vector3(0.0, 0.1, 6.0))
	await _wait(0.4)
	_check("Al entrar en el patio despierta y sale su barra (%s)" % bram.state_name(), bram.state_name() != &"Scripted" and bram.has_target() and bar.is_showing())
	await _teleport(FAR)
	await _wait(0.4)
	_check("Al salir se calma (%s)" % bram.state_name(), bram.state_name() == &"Scripted" and not bram.has_target())


# --- 2. Sus golpes -------------------------------------------------------------------------

func _moves() -> void:
	var bram: Enemy = _yard.bram
	for pattern: StringName in bram.moveset:
		var result: Dictionary = await _attack(pattern, NEAR)
		_check("%s avisa al menos 1 s (%.2f s)" % [pattern, result["warning"]], result["warning"] >= 1.0)
		_check("%s hiere a quien se queda delante (−%.0f)" % [pattern, result["damage"]], result["damage"] > 25.0)
		_check("%s termina y no lo mueve del sitio" % pattern, result["ended"] and bram.global_position.length() < 0.3)

	var side: Dictionary = await _attack(&"bram_hammer", NEAR, 1.8)
	_check("Un paso a un lado esquiva el martillazo (−%.0f)" % side["damage"], side["damage"] == 0.0)
	_check("…y se queda clavado, expuesto (%s)" % bram.state_name(), bram.state_name() == &"Recoil")
	bram.posture.reset()
	bram.receive_hit(HitData.create(_player, 10.0, 20.0))
	_check("…con la postura entera, no a medias (%.0f)" % bram.posture.current, bram.posture.current >= 19.0)
	await _wait(1.8)
	_check("…y luego se rehace (%s)" % bram.state_name(), bram.state_name() == &"Idle")
	var back: Dictionary = await _attack(&"bram_hammer", 4.4)
	_check("Desde más atrás tampoco llega (−%.0f)" % back["damage"], back["damage"] == 0.0)
	var wide: Dictionary = await _attack(&"bram_swing", NEAR, 1.8)
	_check("Ese paso corto no basta contra el barrido amplio (−%.0f)" % wide["damage"], wide["damage"] > 25.0)
	# Con los dos golpes, los alterna.
	bram.mind.predictable = false
	var seen: Dictionary = {}
	for i in 40:
		seen[bram.mind.pick_pattern(NEAR)] = true
	_check("Alterna los dos golpes %s" % [seen.keys()], seen.has(&"bram_swing") and seen.has(&"bram_hammer"))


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
	return {"damage": life - _player.health.current, "warning": warning, "ended": ended}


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
