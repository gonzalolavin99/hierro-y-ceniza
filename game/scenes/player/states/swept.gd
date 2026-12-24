class_name PlayerSwept
extends PlayerState
## Se lo lleva la corriente de un canal: no puede hacer nada hasta que sale por la escalera. No hace daño.

var _ride: WaterRide


func enter(msg: Dictionary) -> void:
	_ride = WaterRide.new(msg["path"])
	player.push = Vector3.ZERO
	player.body.set_blocking(false)
	player.body.play_action(&"hit_light", 0.05, 0.5, 0.05)
	player.body.wobble(1.4)
	CombatFX.shake(0.15)


func exit() -> void:
	player.body.stop_action(0.2)


func physics_update(delta: float) -> void:
	if _ride.step(player, delta):
		machine.transition_to(&"Ground")
