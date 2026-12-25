class_name BramIntro
extends LevelCutscene
## Escena antes de pelear con Bram (solo la primera vez): él, delante de su puerta, habla bajo para no despertar a los de
## dentro. Kael oye a un carcelero. Mantener A 1 s la salta. Planos: door, bram, kael, window, ready.

var _yard: BramYard
var _bram: Enemy


func setup(yard: BramYard, player: Player) -> void:
	_yard = yard
	_player = player
	_bram = yard.bram


func _begin() -> void:
	_bram.state_machine.transition_to(&"Scripted")
	_player.velocity = Vector3.ZERO
	_player.snap_facing(_bram.global_position - _player.global_position)
	var to: Vector3 = _player.global_position - _bram.global_position
	_bram.model.global_rotation.y = atan2(-to.x, -to.z)
	_cast.add(&"kael_scene", _player.body)
	_cast.add(&"bram", _bram.body, &"heavy")


func _run() -> void:
	var kael: Vector3 = _player.global_position
	var bram: Vector3 = _bram.global_position
	var across: Vector3 = ((bram - kael) * Vector3(1.0, 0.0, 1.0)).normalized()
	var side: Vector3 = across.cross(Vector3.UP)
	# 1. Desde detrás de Kael: el portón, y él, que lo tapa casi entero.
	shot = &"door"
	_place(kael - across * 2.4 + side * 0.9 + Vector3.UP * 1.7, bram + Vector3.UP * 1.7)
	_push(kael - across * 1.3 + side * 0.8 + Vector3.UP * 1.6, 8.0)
	if not await _line(&"narrator", &"story_bram_before", 0.6) or not await _he(&"intro_1") or not await _kael(&"bram_1"):
		return
	if not await _he(&"intro_2") or not await _kael(&"bram_2"):
		return
	# 2. El ventanuco, con luz. Dentro hay alguien despierto.
	shot = &"window"
	var hatch: Vector3 = _yard.to_global(LazaretDoor.HATCH_AT)
	_place(_yard.to_global(LazaretDoor.HATCH_AT + Vector3(-1.5, 0.15, -2.6)), hatch)
	_push(_yard.to_global(LazaretDoor.HATCH_AT + Vector3(-0.9, 0.1, -1.7)), 8.0)
	if not await _line(&"bram", &"intro_3", 1.0, _bram.lock_point()) or not await _kael(&"bram_3"):
		return
	# 3. Se endereza, despacio.
	shot = &"ready"
	_cast.dismiss()
	_bram.body.at_ease(&"heavy")
	_place(bram - across * 3.2 + side * 1.1 + Vector3.UP * 1.0, bram + Vector3.UP * (_eyes() - 0.2))
	_push(bram - across * 2.6 + side * 0.9 + Vector3.UP * 1.1, 5.0)
	if not await _line(&"bram", &"intro_4", 0.4, _bram.lock_point()):
		return
	_finish()


## A qué altura tiene la cara: es muy alto.
func _eyes() -> float:
	return _bram.body.bone_attachment(Bones.name(&"Head")).global_position.y - _bram.global_position.y + 0.12


func _he(event: StringName) -> bool:
	shot = &"bram"
	_close_up(_bram.body, _eyes(), 1.9)
	return await _line(&"bram", event, 0.7, _bram.lock_point())


func _kael(event: StringName) -> bool:
	shot = &"kael"
	_close_up(_player.body, 1.6, 1.4)
	return await _line(&"kael_scene", event, 0.6)


func _end() -> void:
	Story.mark_heard(&"story_bram_before")
	_bram.body.at_ease(&"heavy")
