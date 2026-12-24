class_name AskScene
extends LevelCutscene
## Escena en la que el jugador decide algo (Dov, la carta de Orme). Mantener A salta hasta la pregunta, nunca la pregunta:
## la decisión es suya. Después de contestar, salta el final. Cada escena usa `_ask()` donde toque.

var box: ChoiceBox
var _rush: bool = false


func _begin() -> void:
	box = ChoiceBox.new()
	add_child(box)


## Pregunta y espera. `line`: la frase que se queda escrita mientras se elige. −1 si la escena se cierra antes.
func _ask(answers: Array, line: String) -> int:
	shot = &"choice"
	_rush = false
	_hold = 0.0
	if _sub_tween:
		_sub_tween.kill()
	_subtitle.text = line
	Settings.style_subtitle(_subtitle, 28)
	_subtitle.modulate.a = 1.0 if line != "" else 0.0
	var answer: int = await box.ask(answers)
	if _done:
		return -1
	shot = &"answer"
	return answer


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
