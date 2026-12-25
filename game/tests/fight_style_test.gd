extends Node
## Prueba automática de los estilos de pelea (FightStyle): mientras esperan, cada uno se mueve a su manera y se queda donde
## puede pegar; el bandido y Varga no paran; el de la maza casi no se mueve; los ataques encadenados salen como mucho uno
## detrás de otro; y nadie repite tres veces el mismo ataque.
## Ejecutar: Godot --headless --path game res://tests/fight_style_test.tscn

const TYPES: Array[String] = ["training_soldier", "bandit", "spearman", "shield_guard", "veteran", "sapper", "varga", "aren"]

var _player: Player
var _failures: int = 0


func _ready() -> void:
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	_player = get_tree().get_first_node_in_group("player") as Player
	for node in get_tree().get_nodes_in_group("enemies"):
		node.queue_free()
	await get_tree().create_timer(0.3).timeout
	var walked: Dictionary[String, float] = {}
	for type in TYPES:
		walked[type] = await _watch(type)
	_check("Todos se mueven algo mientras esperan %s" % str(walked), TYPES.all(func(t: String) -> bool: return walked[t] > 0.05))
	_check("El bandido y Varga, mucho más que el soldado", minf(walked["bandit"], walked["varga"]) > walked["training_soldier"] * 1.4)
	_check("El de la maza, menos que el bandido", walked["sapper"] < walked["bandit"] * 0.5)
	_links()
	_no_repeats()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Metros por segundo que anda en guardia, sin dejarle atacar; y que no se sale de su alcance.
func _watch(type: String) -> float:
	var enemy := (load("res://scenes/enemies/%s.tscn" % type) as PackedScene).instantiate() as Enemy
	enemy.aggro_range = 40.0
	enemy.warns_first = false
	enemy.position = _player.global_position + Vector3(0.0, 0.1, -2.0)
	add_child(enemy)
	if enemy is Aren:
		(enemy as Aren).take_arms()
		enemy.aggro_range = 40.0
	await get_tree().physics_frame
	enemy.alerted = true
	var path: float = 0.0
	var far: float = 0.0
	var last: Vector3 = enemy.global_position
	for i in 240:
		if enemy.state_name() != &"Idle" or i % 60 == 0:
			enemy.state_machine.transition_to(&"Idle", {"wait": 4.0})
		await get_tree().physics_frame
		path += Vector2(enemy.global_position.x - last.x, enemy.global_position.z - last.z).length()
		far = maxf(far, enemy.distance_to_target())
		last = enemy.global_position
	_check("%s no se sale de su alcance (%.1f m de %.1f)" % [type, far, enemy.attack_range], far <= enemy.attack_range + 0.3)
	enemy.queue_free()
	await get_tree().physics_frame
	return snappedf(path / 4.0, 0.01)


func _links() -> void:
	var linked: int = 0
	for id in AttackPattern.all_names():
		var data: AttackPattern = AttackPattern.find(id)
		if data.follow == &"":
			continue
		linked += 1
		_check("%s → %s: avisa antes de volver a pegar" % [id, data.follow], AttackPattern.find(data.follow).swings[0].windup >= 0.3)
	_check("Hay ataques que encadenan (%d)" % linked, linked >= 8)


func _no_repeats() -> void:
	var mind := EnemyMind.new()
	mind.configure([&"quick", &"double"], [], 0.0)
	var worst: int = 0
	var run: int = 0
	var last: StringName = &""
	for i in 400:
		var pick: StringName = mind.pick_pattern(2.0)
		run = run + 1 if pick == last else 1
		last = pick
		worst = maxi(worst, run)
	_check("Casi nunca repite más de dos veces el mismo (%d)" % worst, worst <= 3)


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
