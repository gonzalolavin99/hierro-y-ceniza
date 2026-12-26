class_name IlseIntro
extends LevelCutscene
## Escena antes del duelo con Ilse (solo la primera vez), en su propio rellano: ella habla de lejos, con el arco bajo;
## no se acerca nunca. Termina con el arco tensado. Mantener A 1 s la salta.
## Planos: village, wide, ilse, kael, side, aim.

var _ilse: Ilse


func setup(player: Player, ilse: Ilse) -> void:
	_player = player
	_ilse = ilse


func _begin() -> void:
	_ilse.state_machine.transition_to(&"Scripted")
	_cast.add(&"kael_scene", _player.body)
	_cast.add(&"ilse", _ilse.body)
	var to: Vector3 = _ilse.global_position - _player.global_position
	_player.snap_facing(to)
	_ilse.model.global_rotation.y = atan2(to.x, to.z)
	_player.body.look_at_point(_ilse.global_position + Vector3.UP * 1.6)
	_ilse.body.look_at_point(_player.global_position + Vector3.UP * 1.6)


func _run() -> void:
	var kael: Vector3 = _player.global_position
	var ilse: Vector3 = _ilse.global_position
	var across: Vector3 = (ilse - kael).normalized()
	var side: Vector3 = across.cross(Vector3.UP)
	# 0. Desde la espalda de ella: lo que guarda, y el que sube.
	shot = &"village"
	_place(ilse + across * 2.2 + Vector3.UP * 2.3 + side * 1.0, kael + Vector3.UP * 0.6)
	_push(ilse + across * 1.5 + Vector3.UP * 2.0 + side * 0.9, 5.0)
	if not await _wait(3.2):
		return
	# 1. Desde detrás de Kael: ella, pequeña, al fondo.
	shot = &"wide"
	_place(kael - across * 2.6 + Vector3.UP * 1.9 + side * 0.9, ilse + Vector3.UP * 1.2)
	_push(kael - across * 1.8 + Vector3.UP * 1.8 + side * 0.8, 7.0)
	if not await _line(&"narrator", &"story_ilse_before", 0.3):
		return
	if not await _she(&"intro_1") or not await _he(&"ilse_1"):
		return
	if not await _she(&"intro_2") or not await _he(&"ilse_2"):
		return
	# 2. De lado: la distancia que hay entre los dos.
	shot = &"side"
	var mid: Vector3 = (kael + ilse) * 0.5
	var far: float = clampf(kael.distance_to(ilse) * 0.75, 9.0, 16.0)
	_place(mid + side * far + Vector3.UP * 6.5, mid + Vector3.UP)
	_push(mid + side * (far - 1.0) + Vector3.UP * 5.8, 7.0)
	if not await _line(&"ilse", &"intro_3", 0.5, _ilse.lock_point()):
		return
	if not await _she(&"intro_3b") or not await _he(&"ilse_3c") or not await _she(&"intro_3d") or not await _he(&"ilse_3b") or not await _she(&"intro_3c") or not await _wait(0.8):
		return
	if not await _he(&"ilse_3"):
		return
	# 3. Tensa el arco.
	shot = &"aim"
	_cast.dismiss()
	_ilse.body.play_timed(&"bow_draw", 0.0, 1.0, 1.4, 0.2)
	_close_up(_ilse.body, 1.5, 2.2)
	if not await _line(&"ilse", &"intro_4", 0.3, _ilse.lock_point()):
		return
	_finish()


func _she(event: StringName) -> bool:
	shot = &"ilse"
	_close_up(_ilse.body, 1.6, 1.5)
	return await _line(&"ilse", event, 0.5, _ilse.lock_point())


func _he(event: StringName) -> bool:
	shot = &"kael"
	_close_up(_player.body, 1.6, 1.4)
	return await _line(&"kael_scene", event)


func _end() -> void:
	_ilse.body.stop_action(0.2)
	_ilse.state_machine.transition_to(&"Idle", {"wait": 0.6})
