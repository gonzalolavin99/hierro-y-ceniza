class_name PlayerSnared
extends PlayerState
## Con el pie en un cepo: Kael no puede moverse hasta soltarse. Un golpe mientras tanto lo saca de aquí
## (Hitstun), así un cepo nunca encadena más de un castigo.

const HOLD: float = 1.1

var _elapsed: float


func enter(_msg: Dictionary) -> void:
	_elapsed = 0.0
	player.velocity.x = 0.0
	player.velocity.z = 0.0
	player.push = Vector3.ZERO
	player.body.set_blocking(false)
	player.body.play_action(&"hit_light", 0.05, 0.8, 0.05)
	player.body.wobble(HOLD)
	Voice.say(&"kael", &"hurt", player.global_position + Vector3.UP * 1.6)


func physics_update(delta: float) -> void:
	_elapsed += delta
	player.move_horizontal(Vector3.ZERO, 0.0, player.ground_deceleration, delta)
	player.apply_gravity(delta)
	if _elapsed >= HOLD:
		machine.transition_to(&"Ground" if player.is_on_floor() else &"Air")
