class_name EnemyHide
extends EnemyState
## Ilse se esconde: rompe un saquito de humo, desaparece en él y sale detrás de otro peñasco. Su arco brilla (así se la
## encuentra), se asoma, dispara SHOTS veces y vuelve a la pelea. Llegar hasta ella o darle la saca antes.
## Escondida no se la puede fijar ni la ven las bombas: sale del grupo "enemies" hasta que deja el estado.

enum Phase { SMOKE, RUN, WAIT, PEEK, DRAW, AIM, RELEASE }

const SMOKE_TIME: float = 0.35
## Lo que tarda en llegar al otro peñasco, tapada por el humo.
const RUN_TIME: float = 1.5
const WAIT_TIME: float = 1.5
const PEEK_MAX: float = 1.4
const DRAW_TIME: float = 0.8
const AIM_TIME: float = 0.55
const RELEASE_TIME: float = 0.45
const SHOTS: int = 2
## Si Kael llega a esta distancia, la ha encontrado.
const FOUND_AT: float = 4.0
const GLINT_EVERY: float = 0.7
## Del centro del peñasco a donde se agacha, y a donde se asoma.
const BEHIND: float = 2.3
const PEEK_OUT: float = 2.5

var _phase: Phase
var _timer: float
var _glint: float
var _shots: int
var _rock: Vector3
var _side: float = 1.0


func enter(_msg: Dictionary) -> void:
	_shots = 0
	_set_phase(Phase.SMOKE)
	Squad.end_turn(enemy)
	enemy.remove_from_group("enemies")
	enemy.body.set_blocking(false)
	enemy.body.play_action(&"kneel", 0.0, 1.6, 0.15)
	if enemy.target and enemy.target.lock_target == enemy:
		enemy.target.lock_target = null
	SmokeCloud.create(enemy.get_parent(), enemy.global_position)


func exit() -> void:
	enemy.model.visible = true
	enemy.set_vulnerable(true)
	enemy.add_to_group("enemies")
	enemy.body.stop_action(0.15)


## ¿Está en su peñasco? (no de camino, tapada por el humo)
func is_settled() -> bool:
	return _phase >= Phase.WAIT


func physics_update(delta: float) -> void:
	_timer += delta
	if _phase != Phase.PEEK:
		enemy.move_horizontal(Vector3.ZERO, 0.0, delta, 30.0)
	if not enemy.has_target():
		machine.transition_to(&"Idle")
		return
	if is_settled():
		enemy.face_target(delta, 1.2)
		if enemy.distance_to_target() <= FOUND_AT:
			machine.transition_to(&"Recoil")
			return
	match _phase:
		Phase.SMOKE:
			if _timer >= SMOKE_TIME:
				enemy.model.visible = false
				enemy.set_vulnerable(false)
				_set_phase(Phase.RUN)
		Phase.RUN:
			if _timer >= RUN_TIME:
				_arrive()
		Phase.WAIT:
			_glint -= delta
			if _glint <= 0.0:
				_glint = GLINT_EVERY
				enemy.body.glint()
				Sfx.play(&"glint", enemy.lock_point(), -4.0)
			if _timer >= WAIT_TIME:
				enemy.body.stop_action(0.2)
				_set_phase(Phase.PEEK)
		Phase.PEEK:
			var way: Vector3 = _peek_spot() - enemy.global_position
			way.y = 0.0
			enemy.move_horizontal(way.normalized(), enemy.walk_speed, delta)
			if way.length() < 0.3 or _timer >= PEEK_MAX:
				enemy.body.play_timed(&"bow_draw", 0.0, 1.0, DRAW_TIME, 0.15)
				_set_phase(Phase.DRAW)
		Phase.DRAW:
			if _timer >= DRAW_TIME:
				enemy.body.play_action(&"bow_aim", 0.4, 1.0, 0.12)
				enemy.body.glint()
				Sfx.play(&"glint", enemy.lock_point())
				_set_phase(Phase.AIM)
		Phase.AIM:
			if _timer >= AIM_TIME:
				_release()
				_set_phase(Phase.RELEASE)
		Phase.RELEASE:
			if _timer >= RELEASE_TIME:
				_shots += 1
				if _shots >= SHOTS:
					machine.transition_to(&"Idle", {"wait": 0.5})
				else:
					enemy.body.play_timed(&"bow_draw", 0.0, 1.0, DRAW_TIME, 0.15)
					_set_phase(Phase.DRAW)


## Sale detrás del peñasco: uno de los dos más lejanos a Kael.
func _arrive() -> void:
	var ilse := enemy as Ilse
	var kael: Vector3 = enemy.target.global_position
	var options: Array = Array(ilse.rocks)
	options.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_to(kael) > b.distance_to(kael))
	_rock = options[randi() % mini(2, options.size())]
	_side = 1.0 if randf() < 0.5 else -1.0
	enemy.global_position = _rock + _away() * BEHIND
	enemy.velocity = Vector3.ZERO
	enemy.reset_physics_interpolation()
	enemy.model.visible = true
	enemy.set_vulnerable(true)
	_glint = 0.25
	enemy.body.play_action(&"kneel", 0.0, 1.0, 0.0)
	Voice.say(enemy.voice, &"hide", enemy.lock_point())
	_set_phase(Phase.WAIT)


## De Kael al peñasco, en el suelo.
func _away() -> Vector3:
	var way: Vector3 = _rock - enemy.target.global_position
	way.y = 0.0
	return way.normalized()


## Al lado del peñasco, desde donde ve a Kael.
func _peek_spot() -> Vector3:
	var away: Vector3 = _away()
	return _rock + away * 0.6 + away.cross(Vector3.UP) * _side * PEEK_OUT


func _release() -> void:
	enemy.body.play_action(&"bow_shoot", 0.0, 1.0, 0.06)
	Sfx.play(&"crossbow", enemy.lock_point(), -3.0)
	var from: Vector3 = enemy.global_position + Vector3.UP * 1.45 + enemy.get_facing() * 0.6
	Arrow.spawn(enemy.get_parent(), from, enemy.target.global_position + Vector3.UP * 1.2, enemy)


func _set_phase(phase: Phase) -> void:
	_phase = phase
	_timer = 0.0
