class_name AfterScene
extends LevelCutscene
## Lo que queda después de un jefe (docs/11 §4): unos segundos de calma para mirar lo que Kael acaba de romper. Sin cuerpos.
## Sale una vez, unos segundos después de vencerlo, si Kael está de pie y nadie lo persigue; si no, el anciano dice su
## frase sin más, como siempre. Mantener A la salta. Planos: first, kael, last (y ribbon en la de Varga).

## Los que tienen escena, y la frase del anciano que ya decía cada uno.
const BOSSES: Array[StringName] = [StoryMarks.BOSS_VARGA, StoryMarks.BOSS_ILSE, StoryMarks.BOSS_ORME]

var _arena: BossArena
var _boss: StringName
var _after: StringName


static func can_play(tree: SceneTree, flag: StringName) -> bool:
	var player := tree.get_first_node_in_group("player") as Player
	if not flag in BOSSES or player == null or player.is_dead() or player.state_machine.current.name != &"Ground" or tree.get_node_count_in_group("cutscene") > 0:
		return false
	return tree.get_nodes_in_group("enemies").all(func(enemy: Enemy) -> bool: return enemy.is_dead() or not enemy.has_target())


func setup(arena: BossArena, player: Player, boss: StringName, after: StringName) -> void:
	_arena = arena
	_player = player
	_boss = boss
	_after = after


func _begin() -> void:
	_player.velocity = Vector3.ZERO
	if is_instance_valid(_arena.boss):
		_arena.boss.visible = false
	_cast.add(&"kael_scene", _player.body)
	if _player.frank and _player.frank.mode == Frank.Mode.PERCHED:
		_player.frank.pose = Frank.Pose.SAD


func _run() -> void:
	match _boss:
		StoryMarks.BOSS_VARGA:
			# La ropa sigue ardiendo. Ya no hay nadie que la cuide.
			_look_at(&"first", VargaArena.PYRE_AT + Vector3(-2.6, 0.8, 1.9), VargaArena.PYRE_AT + Vector3.UP * 0.8, VargaArena.PYRE_AT + Vector3(-3.6, 1.7, 2.6), 7.0)
			if not await _wait(3.0) or not await _quiet(&"frank", &"after_varga"):
				return
			shot = &"ribbon"
			var wrist := _player.body.find_child("Ribbon", true, false) as Node3D
			var front: Vector3 = -_player.body.global_basis.z
			_place(wrist.global_position + front * 0.55 - front.cross(Vector3.UP) * 0.55 + Vector3.UP * 0.12, wrist.global_position)
			if not await _line(&"narrator", &"story_varga_ribbon", 1.0):
				return
			_look_at(&"last", Vector3(-4.5, 2.0, 2.2), Vector3(-15.0, 2.4, 0.0), Vector3(-7.5, 1.8, 1.4), 9.0)
		StoryMarks.BOSS_ILSE:
			_look_at(&"first", Vector3(3.0, 2.2, -9.0), Vector3(-0.5, 1.0, 14.0), Vector3(2.0, 2.8, -11.5), 9.0)
			if not await _wait(2.6) or not await _line(&"narrator", &"story_ilse_count", 1.0):
				return
			if not await _quiet(&"frank", &"after_ilse") or not await _line(&"kael_scene", &"after_ilse", 0.8):
				return
			_look_at(&"last", Vector3(0.3, 2.6, 15.0), Vector3(0.0, 2.4, 60.0), Vector3(0.1, 3.6, 19.0), 9.0)
		StoryMarks.BOSS_ORME:
			var machine: Vector3 = _arena.to_local((_arena as OrmeYard).machine.global_position)  # Donde se haya quedado.
			_look_at(&"first", machine + Vector3(-5.0, 1.2, -5.5), machine + Vector3(0.0, 1.0, 0.0), machine + Vector3(-7.0, 2.4, -7.0), 9.0)
			if not await _wait(2.4) or not await _line(&"narrator", &"story_orme_cup", 1.2):
				return
			if not await _quiet(&"kael_scene", &"after_orme"):
				return
			if _after != &"":
				_look_at(&"last", Vector3(6.0, 6.5, -13.0), Vector3(0.0, 0.5, 4.0), Vector3(7.5, 8.0, -15.0), 9.0)
	if _after != &"" and not await _line(&"narrator", _after, 1.2):
		return
	_finish()


## Un plano del patio, en sus medidas.
func _look_at(name_: StringName, from: Vector3, look: Vector3, to: Vector3, seconds: float) -> void:
	shot = name_
	_place(_arena.to_global(from), _arena.to_global(look))
	# Se mueve sin perder de vista lo que mira.
	var end := Transform3D(Basis(), clear_view(_arena.to_global(to), _look)).looking_at(_look)
	_cam_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_tween.tween_property(_camera, "global_transform", end, seconds)


## La cara de Kael; al lado, Frank.
func _quiet(speaker: StringName, event: StringName) -> bool:
	shot = &"kael"
	_close_up(_player.body, 1.6, 1.5)
	if not await _wait(1.0):
		return false
	if speaker == &"frank" and (_player.frank == null or _player.frank.mode != Frank.Mode.PERCHED):
		return await _wait(1.0)
	return await _line(speaker, event, 1.0)


func _end() -> void:
	if is_instance_valid(_arena.boss):
		_arena.boss.visible = true
	if _after != &"":
		Story.mark_heard(_after)
	if _player.frank and _player.frank.mode == Frank.Mode.PERCHED:
		_player.frank.pose = Frank.Pose.IDLE
	SaveGame.save(_player)
