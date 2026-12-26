class_name OrmeIntro
extends LevelCutscene
## Escena antes del duelo con Orme (solo la primera vez), en su patio: él habla desde lo alto de la máquina, sin bajar, y no
## se enfada nunca. Termina cuando pone la mano en la palanca. Mantener A 1 s la salta.
## Planos: machine, wide, orme, kael, wells.

var _orme: Orme


func setup(player: Player, orme: Orme) -> void:
	_player = player
	_orme = orme


func _begin() -> void:
	_orme.state_machine.transition_to(&"Scripted")
	_cast.add(&"kael_scene", _player.body)
	_cast.add(&"orme", _orme.body)
	var to: Vector3 = _orme.global_position - _player.global_position
	_player.velocity = Vector3.ZERO
	_player.snap_facing(to)
	_player.body.look_at_point(_orme.global_position + Vector3.UP * 1.6)
	_orme.body.look_at_point(_player.global_position + Vector3.UP * 1.6)


func _run() -> void:
	var kael: Vector3 = _player.global_position
	var orme: Vector3 = _orme.global_position
	var across: Vector3 = (orme - kael) * Vector3(1.0, 0.0, 1.0)
	across = across.normalized()
	var side: Vector3 = across.cross(Vector3.UP)
	# 0. Desde arriba, por encima de su hombro: la máquina y, pequeño, el que entra.
	shot = &"machine"
	_place(orme + across * 2.4 + Vector3.UP * 2.4 - side * 1.2, kael + Vector3.UP * 0.8)
	_push(orme + across * 1.7 + Vector3.UP * 2.1 - side * 1.0, 5.0)
	if not await _wait(3.2):
		return
	# 1. Desde detrás de Kael, bajo: la máquina, entera, y él arriba.
	shot = &"wide"
	_place(kael - across * 2.6 + Vector3.UP * 1.0 + side * 1.1, orme + Vector3.UP * 0.4)
	_push(kael - across * 1.7 + Vector3.UP * 1.1 + side * 1.0, 8.0)
	if not await _line(&"orme", &"intro_1", 0.5, _orme.lock_point()):
		return
	if not await _he(&"orme_1") or not await _engineer(&"intro_2"):
		return
	# 2. De lado y desde arriba: el patio, las compuertas y los dos.
	shot = &"wells"
	var mid: Vector3 = (kael + orme * Vector3(1.0, 0.0, 1.0) + Vector3.UP * kael.y) * 0.5
	mid.y = kael.y
	_place(mid + side * 13.0 + Vector3.UP * 8.0, mid + Vector3.UP)
	_push(mid + side * 12.0 + Vector3.UP * 7.0, 8.0)
	if not await _line(&"orme", &"intro_3", 0.6, _orme.lock_point()):
		return
	if not await _he(&"orme_2b") or not await _engineer(&"intro_3b"):
		return
	if not await _engineer(&"intro_3c") or not await _wait(0.6) or not await _he(&"orme_2c"):
		return
	if not await _he(&"orme_2") or not await _engineer(&"intro_4"):
		return
	_finish()


func _engineer(event: StringName) -> bool:
	shot = &"orme"
	_close_up(_orme.body, 1.6, 1.5)
	return await _line(&"orme", event, 0.6, _orme.lock_point())


func _he(event: StringName) -> bool:
	shot = &"kael"
	_close_up(_player.body, 1.6, 1.4)
	return await _line(&"kael_scene", event)


func _end() -> void:
	_orme.body.at_ease(&"heavy")
	_orme.state_machine.transition_to(&"Ride")
