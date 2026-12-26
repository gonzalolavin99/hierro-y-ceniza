extends Node
## Herramienta: repasa TODOS los golpes de un enemigo contra un Kael quieto. Por cada tajo dice si hiere, a cuánto está de Kael lo que
## golpea (arma, mano, escudo o pie) cuando hiere, y cuánto antes (−) o después (+) llega lo más cerca. Con OUT, además, una tira de fotos.
## WHO=shield_guard [OUT=<carpeta>] Godot [--headless --fixed-fps 60] --path game res://tests/strike_audit.tscn

const KAEL: float = 0.35
const FRAMES: int = 9
const SIZE := Vector2i(300, 340)

var _player: Player
var _enemy: Enemy
var _camera := Camera3D.new()
var _out: String = OS.get_environment("OUT")


func _ready() -> void:
	DebugOverlay.hide()
	SaveGame.path = "user://save_strike_audit.json"
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	_player = get_tree().get_first_node_in_group("player")
	for other: Node in get_tree().get_nodes_in_group("enemies"):
		other.queue_free()
	add_child(_camera)
	if _out != "":
		get_window().size = Vector2i(SIZE.x * 2, SIZE.y * 2)
	for who: String in OS.get_environment("WHO").split(","):
		_enemy = (load("res://scenes/enemies/%s.tscn" % who) as PackedScene).instantiate()
		_player.get_parent().add_child(_enemy)
		_enemy.global_position = Vector3(0, 0, 17)
		_enemy.mind.predictable = true
		await _wait(0.3)
		if _enemy is Aren:
			(_enemy as Aren).take_arms()
		var all: Array[StringName] = []
		for list: Array in [_enemy.moveset, _enemy.danger_moveset, _enemy.evade_counters, _enemy.ranged_patterns, [_enemy.counter_pattern, _enemy.answer_pattern]]:
			for pattern: StringName in list:
				if pattern != &"" and not all.has(pattern):
					all.append(pattern)
		for pattern: StringName in all:
			await _try(who, pattern)
		_enemy.queue_free()
		await _wait(0.1)
	print("TODO OK")
	get_tree().quit()


func _try(who: String, pattern: StringName) -> void:
	var data := AttackPattern.find(pattern)
	var first: AttackSwing = data.swings[0]
	var from: float = 1.9 * maxf(_enemy.body.scale.x, 1.0) if not _enemy.ranged_patterns.has(pattern) else 6.0
	from = maxf(from, _enemy.strike_distance)
	if first.leap:
		from = 5.5
	_enemy.state_machine.transition_to(&"Idle", {"wait": 99.0})
	_enemy.global_position = Vector3(0, 0, 17)
	_enemy.velocity = Vector3.ZERO
	_enemy.model.rotation.y = 0.0
	_enemy.target = _player
	_player.global_position = Vector3(0, 0, 17 - from)
	_player.velocity = Vector3.ZERO
	_player.model.rotation.y = PI
	_player.state_machine.transition_to(&"Ground")
	_player.reset_physics_interpolation()
	_enemy.reset_physics_interpolation()
	_player.health.current = _player.health.max_health
	_player.posture.reset()
	await _wait(0.5)
	var total: float = 0.0
	for swing: AttackSwing in data.swings:
		total += swing.windup + swing.active + swing.after
	_enemy.state_machine.transition_to(&"Attack", {"pattern": pattern, "delay": 0.0})
	var attack: EnemyAttackState = _enemy.state_machine.current
	var gaps: Array[float] = []
	var starts: Array[int] = []
	var hits: Array[int] = []
	var health: float = _player.health.current
	var phase: int = -1
	var strip := Image.create(SIZE.x * FRAMES, SIZE.y, false, Image.FORMAT_RGB8)
	var shot: int = 0
	var low: float = 1.0
	for i in 420:
		await get_tree().physics_frame
		gaps.append(_gap())
		if _enemy.state_name() != &"Attack":
			break
		if attack._phase != phase:
			phase = attack._phase
			if phase == EnemyAttackState.Phase.ACTIVE:
				starts.append(i)
		if _player.health.current < health - 0.01:
			hits.append(i)
			health = _player.health.current
		if _enemy.is_on_floor():
			for foot: StringName in [&"LeftToeBase", &"RightToeBase"]:
				low = minf(low, _enemy.body.bone_attachment(Bones.name(foot)).global_position.y - _enemy.global_position.y)
		if _out != "" and shot < FRAMES and i / 60.0 >= total * (shot + 0.5) / FRAMES:
			var middle: Vector3 = (_enemy.global_position + _player.global_position) * 0.5
			var wide: float = maxf(2.6 * _enemy.body.scale.x, 2.6)
			_camera.look_at_from_position(middle + Vector3(wide * 1.5, 1.6, -wide * 0.45), middle + Vector3.UP * 1.0 * _enemy.body.scale.x)
			_camera.fov = 50.0
			_camera.make_current()
			await RenderingServer.frame_post_draw
			var photo: Image = get_viewport().get_texture().get_image()
			photo.resize(SIZE.x, SIZE.y)
			photo.convert(Image.FORMAT_RGB8)
			strip.blit_rect(photo, Rect2i(Vector2i.ZERO, SIZE), Vector2i(shot * SIZE.x, 0))
			shot += 1
	var line: String = "%-12s %-18s" % [who, pattern]
	for n in starts.size():
		var swing: AttackSwing = data.swings[mini(n, data.swings.size() - 1)]
		var best: int = starts[n]
		for i in range(maxi(starts[n] - 20, 0), mini(starts[n] + 25, gaps.size())):
			if gaps[i] < gaps[best] - 0.005:
				best = i
		var hit: Array = hits.filter(func(h: int) -> bool: return h >= starts[n] - 1 and (n == starts.size() - 1 or h < starts[n + 1]))
		var kind: String = "lanza" if swing.throw > 0 or swing.arrows > 0 else ("sin golpe" if swing.no_hit else "")
		line += "  [%s %s dist %.2f, llega %+.2f s%s]" % [swing.anim if attack._sheet == &"" else attack._sheet, "HIERE" if not hit.is_empty() else "FALLA", gaps[hit[0]] if not hit.is_empty() else gaps[best], (best - starts[n]) / 60.0, " " + kind if kind != "" else ""]
	print(line + "  pies %.2f" % low)
	if _out != "":
		strip.save_jpg(_out.path_join("%s_%s.jpg" % [who, pattern]), 0.88)
	await _wait(0.8)


## Metros de lo que golpea al cuerpo de Kael: de la mano a la punta del arma, la otra mano, el escudo y los pies.
func _gap() -> float:
	var hand: Vector3 = _enemy.body.bone_attachment(Bones.name(&"RightHand")).global_position
	var points: Array[Vector3] = [_enemy.body.bone_attachment(Bones.name(&"LeftHand")).global_position]
	for i in 11:
		points.append(hand.lerp(_enemy.body.weapon_tip(), i / 10.0))
	for foot: StringName in [&"LeftToeBase", &"RightToeBase"]:
		points.append(_enemy.body.bone_attachment(Bones.name(foot)).global_position)
	for holder: Node in _enemy.body.find_children("*", "ShieldHolder", true, false):
		points.append((holder as Node3D).global_position)
	var best: float = INF
	for at: Vector3 in points:
		var axis: Vector3 = _player.global_position
		axis.y = clampf(at.y, axis.y, axis.y + 1.8)
		best = minf(best, at.distance_to(axis) - KAEL)
	return maxf(best, 0.0)


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, true).timeout
