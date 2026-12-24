extends Node
## Prueba automática de los enemigos de la montaña (Hito 11, paso 6). Trampero: deja un cepo entre él y Kael al
## retirarse, como mucho dos a la vez, y no cae en los suyos. Guardia con escudo: de frente lo para todo (también
## mientras ataca) y casi no le sube la postura; la patada lo abre, por la espalda recibe, y desviarle el remate lo
## deja expuesto. Con barrancos, nadie da un paso al vacío por su cuenta, pero si lo empujan cae y muere.
## Ejecutar: Godot --headless --path game res://tests/mountain_enemies_test.tscn

var _player: Player
var _level: Node
var _failures: int = 0


func _ready() -> void:
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	add_child(_level)
	_player = get_tree().get_first_node_in_group("player") as Player
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
		(node as Enemy).global_position += Vector3(0.0, 0.0, -90.0)
		(node as Enemy).reset_physics_interpolation()
	await _wait(0.3)
	await _trapper()
	await _shield()
	await _ledge()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _trapper() -> void:
	var trapper := _spawn("trapper")
	await _face(trapper, 1.8)
	trapper.state_machine.transition_to(&"Attack", {"pattern": &"trapper_snare"})
	await _wait(0.9)
	var snares: Array[Node] = get_tree().get_nodes_in_group("snares")
	_check("Al retirarse deja un cepo", snares.size() == 1)
	if snares.is_empty():
		return
	var at: float = (snares[0] as Node3D).global_position.z
	_check("…entre él y Kael (Kael %.1f, cepo %.1f, él %.1f)" % [_player.global_position.z, at, trapper.global_position.z],
			at < _player.global_position.z - 0.8 and trapper.global_position.z < at - 1.0)
	await _wait(0.3)
	_check("…y ya está montado", (snares[0] as Snare).is_armed())
	trapper.global_position = (snares[0] as Node3D).global_position
	trapper.velocity = Vector3.ZERO
	trapper.reset_physics_interpolation()
	await _wait(0.2)
	_check("No cae en el suyo", (snares[0] as Snare).is_armed())
	trapper.receive_hit(_hit(20.0, 5.0, false, Vector3.BACK * 0.0))
	trapper.push = Vector3(0.0, 0.0, -3.0)
	await _wait(0.15)
	_check("…si no lo empujan encima", trapper.state_name() == &"Dazed")
	for i in 4:
		trapper.global_position = Vector3(3.0 * i - 4.0, 0.0, -9.0)
		trapper.drop_snare()
	await _wait(0.1)
	_check("Nunca más de dos a la vez", get_tree().get_nodes_in_group("snares").size() == 2)
	trapper.queue_free()
	Camps.reset_world()
	await _wait(0.2)


func _shield() -> void:
	var guard := _spawn("shield_guard")
	await _face(guard, 1.6)
	var life: float = guard.health.current
	for i in 2:
		_check("De frente para el tajo", guard.receive_hit(_hit(15.0, 20.0)) == HitData.Result.BLOCKED)
	_check("…y casi no le sube la postura (%.0f)" % guard.posture.current, guard.posture.current <= 2 * 20.0 * Enemy.SHIELD_POSTURE + 0.1 and guard.health.current == life)
	guard.state_machine.transition_to(&"Attack", {"pattern": &"shield_cut"})
	await _wait(0.1)
	_check("Mientras ataca también se cubre, y sigue atacando", guard.receive_hit(_hit(15.0, 20.0)) == HitData.Result.BLOCKED and guard.state_name() == &"Attack")
	await _face(guard, 1.6)
	guard.receive_hit(_hit(4.0, 30.0, true))
	_check("La patada lo abre", guard.state_name() == &"Recoil")
	await _wait(0.9)
	_check("…un buen rato", guard.state_name() == &"Recoil" and guard.receive_hit(_hit(15.0, 20.0)) == HitData.Result.HIT and guard.health.current < life)
	await _face(guard, 1.6)
	guard.model.rotation.y = 0.0
	_check("Por la espalda no hay escudo", guard.receive_hit(_hit(15.0, 20.0)) == HitData.Result.HIT)
	# Desviarle el remate (el último golpe) lo deja expuesto.
	await _face(guard, 1.6)
	guard.state_machine.transition_to(&"Attack", {"pattern": &"shield_combo", "delay": 0.0})
	Input.action_press("block")
	var opened: bool = false
	for i in 200:
		_player.deflect_timer = 1.0
		await get_tree().physics_frame
		if guard.state_name() == &"Recoil":
			opened = true
			break
	Input.action_release("block")
	_check("Desviarle el remate lo abre", opened)
	guard.queue_free()
	_player.state_machine.transition_to(&"Ground")
	await _wait(0.2)


func _ledge() -> void:
	# Un islote alto, con un barranco alrededor.
	var island := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(8.0, 10.0, 8.0)
	shape.shape = box
	island.add_child(shape)
	_level.add_child(island)
	island.global_position = Vector3(0.0, 25.0, -200.0)
	var zone := FallZone.new()
	zone.size = Vector3(60.0, 4.0, 60.0)
	_level.add_child(zone)
	zone.global_position = Vector3(0.0, 18.0, -200.0)
	var bandit := _spawn("bandit")
	bandit.global_position = Vector3(0.0, 30.1, -200.0)
	bandit.reset_physics_interpolation()
	await _wait(0.4)
	bandit.state_machine.transition_to(&"Scripted")
	(bandit.state_machine.current as EnemyScripted).walk_velocity = Vector3(3.0, 0.0, 0.0)
	await _wait(2.0)
	_check("Nadie da un paso al vacío (x = %.1f)" % bandit.global_position.x, bandit.global_position.y > 29.0 and bandit.global_position.x > 2.5)
	bandit.push = Vector3(9.0, 0.0, 0.0)
	await _wait(1.6)
	_check("…pero si lo empujan, cae y muere", bandit.is_dead())
	zone.queue_free()
	await _wait(0.1)
	_check("Sin barrancos no se mira el suelo", not Squad.ledges)


func _hit(damage: float, posture: float, kick: bool = false, _from: Vector3 = Vector3.ZERO) -> HitData:
	var hit := HitData.create(_player, damage, posture)
	hit.guard_break = kick
	return hit


func _spawn(type: String) -> Enemy:
	var enemy := (load("res://scenes/enemies/%s.tscn" % type) as PackedScene).instantiate() as Enemy
	enemy.position = Vector3(0.0, 0.0, -4.0)
	enemy.idle_wait = Vector2(90.0, 90.0)
	enemy.evade_chance = 0.0
	_level.add_child(enemy)
	enemy.mind.predictable = true
	return enemy


## Kael en el origen mirando al norte y el enemigo delante, mirándolo, sano y quieto.
func _face(enemy: Enemy, distance: float) -> void:
	_player.global_position = Vector3.ZERO
	_player.velocity = Vector3.ZERO
	_player.model.rotation.y = 0.0
	_player.health.heal(1000.0)
	_player.posture.reset()
	_player.reset_physics_interpolation()
	enemy.global_position = Vector3(0.0, 0.0, -distance)
	enemy.velocity = Vector3.ZERO
	enemy.model.rotation.y = PI
	enemy.health.heal(1000.0)
	enemy.posture.reset()
	enemy.blocks_in_a_row = 0
	enemy.reset_physics_interpolation()
	enemy.state_machine.transition_to(&"Idle", {"wait": 90.0})
	await _wait(0.3)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
