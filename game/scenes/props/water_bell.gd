class_name WaterBell
extends Node3D
## La campana del agua (docs/19 §5 C): mientras Orme vive, alguien la toca de vez en cuando. Después, nadie.

const EVERY: float = 75.0
const STROKES: int = 3
const APART: float = 1.7
const HEARD: float = 60.0

## Toques desde que se cargó el nivel.
var rung: int = 0
var _left: float = 14.0


func _process(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	_left = EVERY
	ring()


func ring() -> void:
	for i in STROKES:
		var player := get_tree().get_first_node_in_group("player") as Player
		if Story.heard(StoryMarks.BOSS_ORME) or player == null or player.global_position.distance_to(global_position) > HEARD:
			return
		rung += 1
		Sfx.play(&"bell", global_position, 0.0, 0.0)
		await get_tree().create_timer(APART, false).timeout
