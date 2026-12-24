class_name EnemyRide
extends EnemyState
## Orme, en lo alto de su máquina: quien pelea es ella (OrmeMachine). Él solo mira, manda y se agarra.


func enter(_msg: Dictionary) -> void:
	enemy.hitbox.deactivate()
	enemy.body.set_trail(false)
	enemy.body.stop_action(0.2)
