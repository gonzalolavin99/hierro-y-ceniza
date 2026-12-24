class_name EnemyCrossbowShoot
extends EnemyShootState
## Ballestero: se echa la ballesta a la cara, apunta (destello) y suelta un virote pesado. Después recarga agachado, y tarda
## mucho: es su momento débil (is_reloading), haga lo que haga Kael para llegar.

const RAISE_TIME: float = 0.55
const HOLD_TIME: float = 0.85
const RELOAD_TIME: float = 3.4

var _reloading: bool = false
var _cranks: int = 0


func enter(_msg: Dictionary) -> void:
	_reloading = false
	enemy.body.set_blocking(false)
	enemy.body.play_action(&"bow_aim", 0.2, 1.0, 0.2)
	_set_phase(Phase.DRAW)


func exit() -> void:
	super()
	_reloading = false
	enemy.body.set_crouching(false)


func is_reloading() -> bool:
	return machine.current == self and _reloading


func physics_update(delta: float) -> void:
	_timer += delta
	enemy.move_horizontal(Vector3.ZERO, 0.0, delta, 10.0)
	if _reloading:
		_reload()
		return
	enemy.face_target(delta, 1.0)
	match _phase:
		Phase.DRAW:
			if not enemy.has_target():
				machine.transition_to(&"Idle")
			elif _timer >= RAISE_TIME:
				enemy.body.play_action(&"bow_aim", 0.4, 1.0, 0.12)
				enemy.body.glint()
				Sfx.play(&"glint", enemy.lock_point())
				_set_phase(Phase.AIM)
		Phase.AIM:
			if _timer >= HOLD_TIME:
				_release()
				Squad.end_turn(enemy)
				_set_phase(Phase.RECOVER)
		Phase.RECOVER:
			if _timer >= 0.4:
				_reloading = true
				_cranks = 0
				_timer = 0.0
				enemy.body.stop_action(0.25)
				enemy.body.set_crouching(true)


## Tensa la cuerda con el gancho: se oye, a golpes, y así se sabe cuánto falta.
func _reload() -> void:
	if _timer >= 0.5 + _cranks * 0.62 and _cranks < 4:
		_cranks += 1
		Sfx.play(&"snare_set", enemy.lock_point(), -8.0)
	if _timer >= RELOAD_TIME:
		machine.transition_to(&"Idle", {"wait": randf_range(enemy.idle_wait.x, enemy.idle_wait.y)})


func _release() -> void:
	enemy.body.play_action(&"bow_shoot", 0.0, 1.0, 0.06)
	Sfx.play(&"crossbow", enemy.lock_point(), 1.0)
	CombatFX.shake(0.1)
	var from: Vector3 = enemy.global_position + Vector3.UP * 1.5 + enemy.get_facing() * 1.15  # Por encima del escudo.
	Quarrel.spawn_heavy(enemy.get_parent(), from, enemy.target.global_position + Vector3.UP * 1.2, enemy)
