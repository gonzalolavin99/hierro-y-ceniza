class_name ArenScene
extends AskScene
## La conversación con Aren (Acto IV, docs/20 §7). Él habla sentado, con la espada en el suelo. Con cuatro gestos de los seis,
## el jugador decide si la levanta o la baja; con menos, Kael la levanta y no hay pregunta. El juego no lo explica.
## Lo que Kael ha hecho en la Frontera, él lo sabe: si se sentó a comer y si ha tocado a alguno de los suyos.
## `lowering`: Kael vuelve a intentarlo y esta vez baja la espada; empieza por ahí.
## Planos: wide, aren, kael, wall, choice, answer, kneel, up, hands.

signal answered(lowered: bool)

const ANSWERS: Array[String] = ["Levantar la espada", "Bajar la espada"]
## Dónde se pone Kael: delante de él, a dos pasos.
const GUEST: Vector3 = Vector3(0.0, 0.0, -2.9)

var lowering: bool = false
var lowered: bool = false
var _yard: ArenYard
var _aren: Aren


func setup(yard: ArenYard, player: Player) -> void:
	_yard = yard
	_aren = yard.aren
	_player = player


func _begin() -> void:
	super()
	_player.raise_sword()
	_cast.add(&"kael_scene", _player.body)
	_cast.add(&"aren", _aren.body, &"calm" if lowering else &"sit")
	if _yard.dov.is_here():
		_cast.add(&"dov", _yard.dov.body, &"sit")
	_player.global_position = _yard.to_global(ArenYard.SEAT_AT + GUEST)
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	_player.snap_facing(_aren.global_position - _player.global_position)


func _run() -> void:
	if lowering:
		await _lower()
		return
	var kael: Vector3 = _player.global_position
	var aren: Vector3 = _aren.global_position
	# 1. El patio vacío y él, sentado.
	shot = &"wide"
	_place(kael + Vector3(1.6, 1.5, -3.6), aren + Vector3.UP * 0.7)
	_push(kael + Vector3(1.2, 1.4, -2.4), 9.0)
	if not await _he(&"intro_1"):
		return
	if Story.heard(StoryMarks.SHELTER_SOUP) and not await _he(&"soup", true):
		return
	if not await _kael(&"aren_1") or not await _he(&"intro_2", true) or not await _he(&"intro_3"):
		return
	if not await _he(&"fought" if Story.heard(StoryMarks.CORDON_FOUGHT) else &"clean", true):
		return
	if not await _kael(&"aren_2") or not await _he(&"intro_4", true):
		return
	if not await _kael(&"aren_knows" if Story.heard(StoryMarks.CAPITAL_REGISTER) else &"aren_silent"):
		return
	if _yard.dov.is_here():
		if not _rush:
			_close_up(_yard.dov.body, _yard.dov_height(), 1.5)
		if not await _line(&"dov", &"aren_side", 0.6, _yard.dov.global_position + Vector3.UP * 1.6):
			return
	# 2. El Abrigo, por la puerta abierta: nada más que gente despierta.
	shot = &"wall"
	if not _rush:
		_place(_yard.to_global(Vector3(1.0, 2.3, -13.0)), _yard.to_global(Vector3(0.0, 1.2, -36.0)))
		_push(_yard.to_global(Vector3(0.6, 2.2, -20.0)), 11.0)
	if not await _line(&"aren", &"intro_5", 1.8, _aren.lock_point()):
		return
	if not await _he(&"intro_6", true):
		return
	lowered = false
	if Endings.can_lower_sword():
		_behind_kael()
		var answer: int = await _ask(ANSWERS, "")
		if answer < 0:
			return
		lowered = answer == 1
	if lowered:
		await _lower()
		return
	# 3. La levanta.
	if not await _kael(&"aren_raise"):
		return
	_aren.stand()
	if _yard.dov.is_here():
		if not _rush:
			_close_up(_yard.dov.body, _yard.dov_height(), 1.5)
		_yard.dov.body.at_ease(&"calm")
		Potato.take(_yard.dov.body)
		if not await _line(&"dov", &"aren_leave", 0.4, _yard.dov.global_position + Vector3.UP * 1.6):
			return
		_yard.dov.away = true
	if not _rush:
		shot = &"up"
		_place(aren + Vector3(2.4, 1.2, -2.6), aren + Vector3.UP * 1.2)
		_push(aren + Vector3(2.0, 1.2, -2.2), 5.0)
	if not await _wait(0.6) or not await _line(&"aren", &"raise", 0.7, _aren.lock_point()):
		return
	_finish()


## Kael la baja: se arrodilla, y Aren lo levanta.
func _lower() -> void:
	lowered = true
	var kael: Vector3 = _player.global_position
	var aren: Vector3 = _aren.global_position
	shot = &"answer"  # Desde aquí, mantener A salta al final.
	_close_up(_player.body, 1.6, 1.4)
	if not await _line(&"kael_scene", &"aren_lower", 0.8):
		return
	_place(kael + Vector3(3.4, 1.0, 0.4), (kael + aren) * 0.5 + Vector3.UP * 0.8)
	_push(kael + Vector3(2.9, 0.9, 0.6), 9.0)
	_player.body.acting.settle(&"kneel", 1.4)
	Sfx.play(&"block", kael, -14.0)
	if not await _wait(1.8):
		return
	_aren.stand()
	if not await _wait(1.0) or not await _line(&"aren", &"lower", 0.8, _aren.lock_point()):
		return
	_player.body.acting.stop_moves(1.1)
	if not await _wait(1.1):
		return
	_close_up(_player.body, 1.6, 1.4)
	if not await _line(&"kael_scene", &"aren_proof" if Endings.has_proof() else &"aren_word", 1.4):
		return
	_finish()


func _behind_kael() -> void:
	var to: Vector3 = (_aren.global_position - _player.global_position).normalized()
	_place(_player.global_position - to * 1.5 + to.cross(Vector3.UP) * 0.95 + Vector3.UP * 1.75, _aren.global_position + Vector3.UP * 0.95)
	_push(_player.global_position - to * 1.2 + to.cross(Vector3.UP) * 0.85 + Vector3.UP * 1.7, 9.0)


func _he(event: StringName, close: bool = false) -> bool:
	if not _rush and (close or shot != &"wide"):
		shot = &"aren"
		_close_up(_aren.body, Aren.SEAT_HEIGHT, 1.35 if close else 2.1)
	return await _line(&"aren", event, 0.6, _aren.lock_point())


func _kael(event: StringName) -> bool:
	if not _rush:
		shot = &"kael"
		_close_up(_player.body, 1.6, 1.4)
	return await _line(&"kael_scene", event, 0.6)


func _end() -> void:
	super()
	_player.body.acting.stop_moves(0.2)
	_yard.dov.away = not lowered
	_yard.dov.settle()
	answered.emit(lowered)
