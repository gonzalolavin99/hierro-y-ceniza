class_name DovScene
extends LevelCutscene
## Dov junto al fuego de Alto Refugio (Acto II, docs/18 §6): trae la orden siguiente, y una pregunta. Lo que Kael
## contesta queda apuntado (dov_truth / dov_orders) y no se comenta. Una sola vez.
## Mantener A salta hasta la pregunta, nunca la pregunta: es una decisión del jugador. Después, salta el final.

const ANSWERS: Array[String] = ["«No. No lo he visto.»", "«Cumplimos órdenes.»"]

var box: ChoiceBox
var _dov: Dov
var _rush: bool = false


func setup(dov: Dov, player: Player) -> void:
	_dov = dov
	_player = player


func _begin() -> void:
	box = ChoiceBox.new()
	add_child(box)
	_cast.add(&"kael_scene", _player.body)
	_cast.add(&"dov", _dov.body, &"sit")
	# Uno a cada lado del fuego.
	_player.global_position = _dov.guest_spot()
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	_player.snap_facing(_dov.global_position - _player.global_position)
	_player.body.look_at_point(_dov.global_position + Vector3.UP * _dov.head_height())


func _run() -> void:
	var kael: Vector3 = _player.global_position
	var dov: Vector3 = _dov.global_position
	var mid: Vector3 = (kael + dov) * 0.5
	var side: Vector3 = (dov - kael).normalized().cross(Vector3.UP)
	shot = &"fire"
	_place(mid - side * 4.6 + Vector3.UP * 1.7, mid + Vector3.UP * 0.8)
	_push(mid - side * 3.9 + Vector3.UP * 1.6, 8.0)
	if not await _dov_says(&"scene_1"):
		return
	if not await _kael_says(&"dov_1"):
		return
	if not await _dov_says(&"scene_2", true):
		return
	if not await _dov_says(&"scene_3"):
		return
	if not await _kael_says(&"dov_2"):
		return
	if not await _dov_says(&"scene_4", true):
		return
	if not await _dov_says(&"scene_5"):
		return
	shot = &"choice"
	_rush = false
	_hold = 0.0
	_close_up(_player.body, 1.6, 1.4)
	_hold_question()
	var answer: int = await box.ask(ANSWERS)
	if _done or answer < 0:
		return
	Story.mark_heard(StoryMarks.DOV_TRUTH if answer == 0 else StoryMarks.DOV_ORDERS)
	shot = &"answer"
	if not await _kael_says(&"dov_truth" if answer == 0 else &"dov_orders"):
		return
	if not await _wait(1.4):  # Dov calla un momento.
		return
	if not await _dov_says(&"truth" if answer == 0 else &"orders", true):
		return
	_finish()


## La pregunta se queda escrita mientras se elige (también si se saltó lo anterior).
func _hold_question() -> void:
	var line: Dictionary = VoiceLines.LINES[&"dov"][&"scene_5"]["lines"][0]
	if _sub_tween:
		_sub_tween.kill()
	_subtitle.text = "Dov:  %s" % line["es"]
	Settings.style_subtitle(_subtitle, 28)
	_subtitle.modulate.a = 1.0


func _dov_says(event: StringName, close: bool = false) -> bool:
	if close and not _rush:
		_close_up(_dov.body, _dov.head_height(), 1.4)
	return await _line(&"dov", event, 0.5, _dov.global_position + Vector3.UP * _dov.head_height())


func _kael_says(event: StringName) -> bool:
	if not _rush:
		_close_up(_player.body, 1.6, 1.4)
	return await _line(&"kael_scene", event)


func _line(speaker: StringName, event: StringName, pause: float = 0.5, at: Vector3 = Vector3.ZERO) -> bool:
	return await super(speaker, event, pause, at) if not _rush else not _done


func _wait(seconds: float) -> bool:
	var left: float = seconds
	while left > 0.0 and not _rush and not _done:
		await get_tree().process_frame
		left -= get_process_delta_time()
	return not _done


func _skip() -> void:
	if shot == &"answer":
		_finish()
	elif shot != &"choice":
		_rush = true
		Voice.reset()


func _end() -> void:
	box.choose(-1)
	_dov.body.at_ease(&"sit")
	Story.mark_heard(StoryMarks.SCENE_DOV)
	SaveGame.save(_player)
