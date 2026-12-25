class_name Heartbeat
extends Node
## El corazón de Kael cuando le queda poca vida: se oye por dentro, y más deprisa cuanto peor está. Avisa sin mirar la barra.

## Parte de la vida por debajo de la que se oye, y segundos entre latidos (al empezar a oírse y al borde de caer).
const LOW: float = 0.3
const EVERY: Vector2 = Vector2(1.15, 0.72)

var beats: int = 0
var _player: Player
var _left: float = 0.0


func _ready() -> void:
	_player = get_parent() as Player


func _physics_process(delta: float) -> void:
	_left = maxf(_left - delta, 0.0)
	var life: float = _player.health.current / maxf(_player.health.max_health, 1.0)
	if life > LOW or life <= 0.0 or _left > 0.0:
		return
	var bad: float = 1.0 - life / LOW
	_left = lerpf(EVERY.x, EVERY.y, bad)
	beats += 1
	var camera: Camera3D = _player.get_viewport().get_camera_3d()
	Sfx.play(&"heartbeat", camera.global_position if camera else _player.global_position, lerpf(-5.0, 1.0, bad), 0.0)
