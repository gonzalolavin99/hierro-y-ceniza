extends EnemyState
## Se lo lleva la corriente de un canal: pierde el golpe y sale por la escalera, mareado (Dazed).

const DAZED: float = 1.8

var _ride: WaterRide


func enter(msg: Dictionary) -> void:
	_ride = WaterRide.new(msg["path"])
	enemy.push = Vector3.ZERO
	if enemy.pavise:
		enemy.pavise.fall()  # El agua se lleva también su escudo.
	enemy.hitbox.deactivate()
	enemy.body.set_trail(false)
	enemy.body.set_blocking(false)
	enemy.body.play_action(&"hit", 0.05, 0.45, 0.15)


func exit() -> void:
	enemy.body.stop_action(0.2)


func physics_update(delta: float) -> void:
	if _ride.step(enemy, delta):
		machine.transition_to(&"Dazed", {"seconds": DAZED})
