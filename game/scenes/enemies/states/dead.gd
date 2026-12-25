extends EnemyState
## Muerto: cae y (solo en el escenario de pruebas) reaparece después de unos segundos.

## Lo que tarda el cuerpo en dar en el suelo (s).
const FALL: float = 0.75

var _elapsed: float


func enter(_msg: Dictionary) -> void:
	_elapsed = 0.0
	enemy.set_vulnerable(false)
	enemy.died.emit()
	var player := enemy.get_tree().get_first_node_in_group("player") as Player
	if player:
		player.gain_xp(enemy.xp_reward)
	enemy.body.set_blocking(false)
	Voice.say(enemy.voice, enemy.death_line, enemy.lock_point())
	if enemy.yields:
		enemy.give_up()
		return
	enemy.body.play_action(&"death", 0.0, 1.1, 0.06)
	enemy.call_out_fallen()


func physics_update(delta: float) -> void:
	if enemy.yields:
		enemy.walk_off(delta)
		return
	if _elapsed < FALL and _elapsed + delta >= FALL:
		Sfx.play(&"body_fall", enemy.global_position)
	_elapsed += delta
	enemy.move_horizontal(Vector3.ZERO, 0.0, delta)
	if enemy.respawn_delay > 0.0 and _elapsed >= enemy.respawn_delay:
		enemy.respawn()
		machine.transition_to(&"Patrol" if enemy.starts_unaware else &"Idle")
