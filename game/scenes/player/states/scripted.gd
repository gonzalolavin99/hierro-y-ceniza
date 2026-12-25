extends PlayerState
## En una escena: Kael no responde a los controles; se queda quieto (o lo mueve la escena, con `walk_velocity`).

var walk_velocity: Vector3 = Vector3.ZERO


func enter(_msg: Dictionary) -> void:
	walk_velocity = Vector3.ZERO
	player.body.set_blocking(false)
	player.body.stop_action(0.2)


func physics_update(delta: float) -> void:
	if walk_velocity.length_squared() > 0.001:
		player.move_horizontal(walk_velocity.normalized(), walk_velocity.length(), player.ground_acceleration, delta)
		player.face_direction(walk_velocity.normalized(), delta)
	else:
		player.move_horizontal(Vector3.ZERO, 0.0, player.ground_acceleration, delta)
	player.apply_gravity(delta)
