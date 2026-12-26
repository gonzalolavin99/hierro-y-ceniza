extends Node
## Prueba automática de los golpes sacados de las láminas (SheetMoves): cada uno hiere a quien se queda quieto, y lo hiere
## cuando la hoja (o el escudo) le llega, no antes ni desde lejos; los pies no se hunden y todo termina.
## Ejecutar: Godot --headless --path game res://tests/sheet_moves_test.tscn

## A qué distancia empieza cada ataque (las embestidas y el salto, de más lejos).
const FROM: Dictionary[StringName, float] = {&"thrust": 2.4, &"lunge": 3.6, &"varga_leap": 5.5, &"aren_late": 2.6, &"ilse_double": 7.0, &"ilse_low": 7.0, &"ilse_trap_hop": 4.0}
const NEAR: float = 1.8
## Lo que ocupa Kael alrededor de su eje, y lo que se admite que la hoja quede de él al herirlo.
const KAEL: float = 0.35
const TOUCH: float = 0.25

var _player: Player
var _failures: int = 0


func _ready() -> void:
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	_player = get_tree().get_first_node_in_group("player")
	for other: Node in get_tree().get_nodes_in_group("enemies"):
		other.queue_free()
	for who: StringName in SheetMoves.WHO:
		if who == &"spearman":
			continue  # La punta de la lanza llega mucho más lejos: lo mide strike_audit.
		var enemy: Enemy = (load("res://scenes/enemies/%s.tscn" % who) as PackedScene).instantiate()
		_player.get_parent().add_child(enemy)
		enemy.global_position = Vector3(0, 0, 17)
		enemy.mind.predictable = true
		await _wait(0.2)
		if enemy is Aren:
			(enemy as Aren).take_arms()
		for pattern: StringName in SheetMoves.WHO[who]:
			await _try(who, enemy, pattern)
		if enemy is Aren:
			(enemy as Aren).carry_shield(false)
			await _try(who, enemy, &"aren_bram")
		enemy.queue_free()
		await _wait(0.1)
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _try(who: StringName, enemy: Enemy, pattern: StringName) -> void:
	var far: float = FROM.get(pattern, NEAR)
	enemy.state_machine.transition_to(&"Idle", {"wait": 99.0})
	enemy.global_position = Vector3(0, 0, 17)
	enemy.velocity = Vector3.ZERO
	enemy.model.rotation.y = 0.0
	enemy.target = _player
	_player.global_position = Vector3(0, 0, 17 - far)
	_player.velocity = Vector3.ZERO
	_player.model.rotation.y = PI
	_player.reset_physics_interpolation()
	enemy.reset_physics_interpolation()
	_player.health.current = _player.health.max_health
	_player.posture.reset()
	_player.state_machine.transition_to(&"Ground")
	await _wait(0.5)
	enemy.state_machine.transition_to(&"Attack", {"pattern": pattern, "delay": 0.0})
	var attack: EnemyAttackState = enemy.state_machine.current
	var health: float = _player.health.current
	var gaps: Array[float] = []  # Lo cerca que está el arma cuando hiere.
	var low: float = 1.0
	var acted: bool = false
	var ended: bool = false  # Se apunta aquí: luego ya puede haber empezado otro ataque.
	for i in 300:
		await get_tree().physics_frame
		if _player.health.current < health - 0.01:
			gaps.append(_gap(enemy, attack._sheet))
			health = _player.health.current
		acted = acted or enemy.body.acting.is_performing()
		if enemy.is_on_floor():
			for foot: StringName in [&"LeftToeBase", &"RightToeBase"]:
				low = minf(low, enemy.body.bone_attachment(Bones.name(foot)).global_position.y - enemy.global_position.y)
		if enemy.state_name() != &"Attack":
			ended = true
			break
	await _wait(0.6)  # Las flechas llegan después de soltarlas.
	var name_: String = "%s · %s" % [who, pattern]
	_check("%s: usa su postura" % name_, acted)
	_check("%s: hiere a quien se queda quieto (%.0f)" % [name_, 100.0 - _player.health.current], _player.health.current < _player.health.max_health)
	if who != &"ilse":
		_check("%s: el arma está encima al herir %s" % [name_, gaps], not gaps.is_empty() and gaps.all(func(g: float) -> bool: return g <= TOUCH))
	_check("%s: los pies no se hunden (%.2f)" % [name_, low], low > -0.05)
	_check("%s: termina" % name_, ended)


## Metros del arma al cuerpo de Kael: de la hoja (de la mano a la punta) o del escudo.
func _gap(enemy: Enemy, sheet: StringName) -> float:
	var points: Array[Vector3] = []
	if sheet == &"push":
		points = [enemy.body.find_children("*", "ShieldHolder", true, false).front().global_position]
	else:
		var hand: Vector3 = enemy.body.bone_attachment(Bones.name(&"RightHand")).global_position
		for i in 11:
			points.append(hand.lerp(enemy.body.weapon_tip(), i / 10.0))
	var best: float = INF
	for at: Vector3 in points:
		var axis: Vector3 = _player.global_position
		axis.y = clampf(at.y, axis.y, axis.y + 1.8)
		best = minf(best, at.distance_to(axis) - KAEL)
	return snappedf(maxf(best, 0.0), 0.01)


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
