class_name OrmeLetterScene
extends AskScene
## Kael lee la carta del Regente a Orme, le da la vuelta y decide qué hacer con ella (docs/19 §7).

const ANSWERS: Array[String] = ["Guardarla", "Dejarla donde estaba"]

var _letter: OrmeLetter


func setup(letter: OrmeLetter, player: Player) -> void:
	_letter = letter
	_player = player


func _begin() -> void:
	super()
	_cast.add(&"kael_scene", _player.body)
	var spot: Vector3 = _letter.to_global(OrmeLetter.READER_AT)
	_player.global_position = Vector3(spot.x, _player.global_position.y, spot.z)
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	_player.snap_facing(_letter.global_position - _player.global_position)
	_player.body.look_at_point(_letter.global_position)


func _run() -> void:
	var at: Vector3 = _letter.global_position
	shot = &"front"
	_place(at + Vector3(0.42, 0.62, 0.0), at)
	_push(at + Vector3(0.36, 0.54, 0.0), 8.0)
	if not await _wait(0.8) or not await _line(&"regent", &"orme_offer", 0.6):
		return
	shot = &"back"
	_letter.turn_over(true)
	if not await _wait(1.0) or not await _line(&"orme", &"letter_back", 0.9):
		return
	_close_up(_player.body, 1.6, 1.4)
	var answer: int = await _ask(ANSWERS, "")
	if answer < 0:
		return
	if answer == 0:
		_letter.keep()
	else:
		_letter.leave()
		_letter.turn_over(false)
	if await _wait(0.8):
		_finish()


func _end() -> void:
	super()
	SaveGame.save(_player)
