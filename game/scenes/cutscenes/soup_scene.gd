class_name SoupScene
extends LevelCutscene
## La sopa (Acto IV, docs/22 §3.6): Kael se sienta a la mesa del Abrigo y come. Es la única vez en todo el juego. No da nada:
## ni vida, ni experiencia, ni aviso; Aren lo sabrá. Planos: table, girl, kael, eat, wrist, spoon, all.

var _seat: SoupSeat
var _bowl: Node3D
var _frank_down: bool = false


func setup(seat: SoupSeat, player: Player) -> void:
	_seat = seat
	_player = player


func _begin() -> void:
	_player.global_position = _seat.global_position
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	_player.snap_facing(_seat.global_basis.z)
	_cast.add(&"kael_scene", _player.body, &"sit")
	_player.body.look_at_point(_girl())


func _run() -> void:
	var kael: Vector3 = _player.global_position
	# 1. La mesa, y sitio en ella.
	shot = &"table"
	_place(_seat.to_global(Vector3(-2.7, 1.55, 3.3)), _seat.to_global(Vector3(0.5, 0.85, 0.1)))
	_push(_seat.to_global(Vector3(-2.2, 1.45, 2.7)), 7.0)
	if not await _wait(1.6) or not await _line(&"villager", &"soup_sick", 0.6, _girl()):
		return
	if not await _kael(&"soup_1") or not await _she(&"soup_eat"):
		return
	# 2. Come. Frank mete la mano en el cuenco.
	shot = &"eat"
	_give_bowl()
	_player.body.look_ahead()
	_place(_seat.to_global(Vector3(-1.15, 1.35, 1.75)), kael + Vector3.UP * 1.0)
	_push(_seat.to_global(Vector3(-0.95, 1.3, 1.5)), 8.0)
	var sip: PackedVector3Array = BodyActing.pose(&"sip")
	var hold: PackedVector3Array = BodyActing.pose(&"bowl")
	_player.body.acting.perform([[0.6, hold], [1.6, hold], [2.3, sip], [3.5, sip], [4.2, hold], [5.4, hold], [6.0, sip], [7.0, sip], [7.6, hold], [60.0, hold]], 0.5)
	if not await _wait(1.6):
		return
	if _player.frank and _player.frank.mode == Frank.Mode.PERCHED:
		_frank_down = true
		_player.frank.hop_to_ground(_seat.to_global(SoupSeat.FRANK_AT), -_seat.global_basis.z, 0.5)
	if not await _wait(3.0):
		return
	if _frank_down:
		_player.frank.gesture(Frank.Pose.POINT, 1.6)
	if not await _wait(2.6):
		return
	# 3. La cinta.
	shot = &"wrist"
	var wrist := _player.body.find_child("Ribbon", true, false) as Node3D
	var tie: Vector3 = wrist.global_position if wrist else kael + Vector3.UP
	_place(tie + _seat.global_basis * Vector3(-0.35, 0.22, 0.62), tie)
	_push(tie + _seat.global_basis * Vector3(-0.3, 0.18, 0.52), 5.0)
	if not await _wait(0.5) or not await _line(&"villager", &"soup_who", 0.6, _girl()) or not await _kael(&"soup_2") or not await _she(&"soup_where"):
		return
	# Deja el cuenco en la mesa. No contesta.
	shot = &"spoon"
	_player.body.acting.stop_moves(0.8)
	_put_down()
	_place(_seat.to_global(Vector3(1.0, 1.35, 1.7)), kael + Vector3.UP * 1.1)
	_push(_seat.to_global(Vector3(0.8, 1.3, 1.45)), 7.0)
	if not await _wait(3.2) or not await _she(&"soup_mother", 1.4):
		return
	# 4. De lejos: una mesa con gente.
	shot = &"all"
	_place(_seat.to_global(Vector3(-4.6, 2.2, -4.6)), _seat.to_global(Vector3(0.6, 0.8, 1.2)))
	_push(_seat.to_global(Vector3(-5.6, 2.7, -5.8)), 7.0)
	if await _wait(4.0):
		_finish()


func _girl() -> Vector3:
	return _seat.girl_mouth()


func _she(event: StringName, pause: float = 0.7) -> bool:
	shot = &"girl"
	var at: Vector3 = _girl()
	_place(_seat.to_global(Vector3(0.35, 1.25, 0.75)), at)
	_push(at.lerp(_seat.to_global(Vector3(0.35, 1.25, 0.75)), 0.8), 5.0)
	return await _line(&"villager", event, pause, at)


func _kael(event: StringName) -> bool:
	shot = &"kael"
	_player.body.look_at_point(_girl())
	_place(_seat.to_global(Vector3(-0.95, 1.2, 1.2)), _player.global_position + Vector3.UP * 1.15)
	_push(_seat.to_global(Vector3(-0.8, 1.2, 1.05)), 5.0)
	return await _line(&"kael_scene", event, 0.7)


func _give_bowl() -> void:
	_seat.bowl.visible = false
	_bowl = SoupSeat.make_bowl()
	_player.body.bone_attachment(Bones.name(&"LeftHand")).add_child(_bowl)
	_bowl.position = Vector3(-0.07, 0.1, 0.05)
	_bowl.set_meta(&"level", true)


## El cuenco, siempre derecho (menos al beber).
func _process(delta: float) -> void:
	super(delta)
	if _bowl and is_instance_valid(_bowl):
		var hands: Vector3 = (_hand(&"LeftHand") + _hand(&"RightHand")) * 0.5
		var up: float = clampf((hands.y - _player.global_position.y - 1.0) / 0.25, 0.0, 1.0)
		_bowl.global_transform = Transform3D(_player.body.global_basis.orthonormalized() * Basis(Vector3.RIGHT, 0.75 * up), hands + Vector3.UP * 0.015)


func _hand(side: StringName) -> Vector3:
	return _player.body.bone_attachment(Bones.name(side)).to_global(Vector3(0.0, 0.08, 0.02))


func _put_down() -> void:
	if _bowl and is_instance_valid(_bowl):
		_bowl.queue_free()
	_bowl = null
	_seat.bowl.visible = true


func _end() -> void:
	_put_down()
	_player.body.acting.stop_moves(0.2)
	_player.body.at_ease(&"")
	_player.global_position = _seat.to_global(Vector3(-1.1, 0.05, -0.6))
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	if _frank_down and _player.frank:
		_player.frank.hop_to_shoulder()
	Story.mark_heard(StoryMarks.SHELTER_SOUP)
	SaveGame.save(_player)
