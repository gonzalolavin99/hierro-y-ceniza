extends EnemyState
## Muerto: cae y (solo en el escenario de pruebas) reaparece después de unos segundos.

var _elapsed: float


func enter(_msg: Dictionary) -> void:
	_elapsed = 0.0
	enemy.set_vulnerable(false)
	enemy.died.emit()
	var player := enemy.get_tree().get_first_node_in_group("player") as Player
	if player:
		player.gain_xp(enemy.xp_reward)
	enemy.body.set_blocking(false)
	enemy.body.play_action(&"death", 0.0, 1.1, 0.06)
	Voice.say(enemy.voice, enemy.death_line, enemy.lock_point())


func physics_update(delta: float) -> void:
	_elapsed += delta
	enemy.move_horizontal(Vector3.ZERO, 0.0, delta)
	if enemy.respawn_delay > 0.0 and _elapsed >= enemy.respawn_delay:
		enemy.respawn()
		machine.transition_to(&"Patrol" if enemy.starts_unaware else &"Idle")
