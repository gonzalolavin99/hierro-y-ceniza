class_name EnemyHorn
extends EnemyState
## El corneta: se aparta de Kael un momento, toma aire con el cuerno en los labios (la ocasión de interrumpirlo) y toca.

const STEP_BACK: float = 1.1
const BREATH: float = 1.7
const NOTE: float = 1.6

var _elapsed: float
var _blown: bool


func enter(_msg: Dictionary) -> void:
	_elapsed = 0.0
	_blown = false
	Squad.end_turn(enemy)
	enemy.can_block = false
	enemy.body.set_blocking(false)
	enemy.body.stop_action(0.2)


func exit() -> void:
	enemy.can_block = true
	(enemy as Corneta).horn.visible = false
	enemy.body.acting.stop_moves(0.2)
	if not _blown:
		(enemy as Corneta).interrupted()


func physics_update(delta: float) -> void:
	var before: float = _elapsed
	_elapsed += delta
	if enemy.target:
		enemy.face_target(delta)
	if _elapsed < STEP_BACK:
		enemy.move_horizontal(-enemy.direction_to_target() if enemy.distance_to_target() < 9.0 else Vector3.ZERO, enemy.walk_speed, delta)
		return
	enemy.move_horizontal(Vector3.ZERO, 0.0, delta)
	if before < STEP_BACK:
		(enemy as Corneta).horn.visible = true
		enemy.body.acting.perform([[0.4, BodyActing.pose(&"horn")], [BREATH + NOTE, BodyActing.pose(&"horn")]], 0.3)
		enemy.body.glint()
	if not _blown and _elapsed >= STEP_BACK + BREATH:
		_blown = true
		(enemy as Corneta).blow()
	if _elapsed >= STEP_BACK + BREATH + NOTE:
		machine.transition_to(&"Idle", {"wait": 0.8})
