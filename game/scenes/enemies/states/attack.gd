class_name EnemyAttackState
extends EnemyState
## Ataque del enemigo: una secuencia de tajos. Antes de cada uno brilla el filo (aviso).
## Si el jugador desvía el ÚLTIMO tajo, el enemigo retrocede expuesto (Recoil).
## Los tajos con "danger" son ataques peligrosos: aviso ROJO y no se pueden bloquear ni desviar.

## Los datos de cada ataque (tiempos, animación, daño…) están en game/data/attacks/, uno por archivo: ver
## AttackPattern y AttackSwing. Aquí solo está cómo se ejecutan.

## Daño y postura de un tajo que no dice los suyos.
const DAMAGE: float = 20.0
const POSTURE_DAMAGE: float = 22.0
## Postura que sufre este enemigo cuando le desvían un tajo.
const DEFLECT_POSTURE: float = 24.0
## Daño de los ataques peligrosos (más que un tajo normal: castigan no leer el aviso).
const DANGER_DAMAGE: Dictionary = {HitData.Kind.SWEEP: 28.0, HitData.Kind.THRUST: 30.0, HitData.Kind.GRAB: 38.0}
## Postura que sufre al pisarle la estocada.
const COUNTER_POSTURE: float = 45.0

## Golpe fallado contra el suelo: cuánto tarda en notarse que el arma se ha quedado clavada.
const STUCK_AT: float = 0.12
## Barrido de cadena: segundos que hiere al pasar.
const SWEEP_TOUCH: float = 0.07
## Grillete: a qué distancia deja a Kael tras arrastrarlo.
const PULL_STOP: float = 2.2

## Flechas de un jefe: separación en abanico y altura de las rasantes.
const ARROW_SPREAD: float = deg_to_rad(9.0)
const LOW_ARROW: float = 0.35

## Segundos que tarda en frenar lo que venía andando al empezar un ataque, y cuánto como mucho.
const CARRY: float = 0.18
const CARRY_MAX: float = 2.6

## La hoja llega a Kael este poco después de empezar a herir (un par de fotogramas: el choque se ve y se oye a la vez).
const ARRIVE: float = 0.045

enum Phase { WINDUP, ACTIVE, AFTER }

## Embestida: desde qué fracción de la preparación se lanza, dónde se para y velocidad máxima.
## Clips de Mixamo con varios tajos seguidos: dónde empieza cada tajo siguiente. Tras el ÚLTIMO golpe de un
## patrón, el enemigo baja el arma antes de llegar al siguiente tajo del clip (si no, parece que va a dar
## un golpe más que nunca llega; aviso del jugador, 2026-11-08).
const CLIP_STRIKES: Dictionary = {&"slash_b": [1.35], &"combo_one_hand": [1.7, 2.7], &"combo_two_hand": [0.95, 1.8]}
## Margen antes del tajo siguiente y lo que tarda en volver a la postura de guardia.
const SETTLE_LEAD: float = 0.12
const SETTLE_FADE: float = 0.45
const LUNGE_FROM: float = 0.45
const LUNGE_STOP: float = 1.4
const LUNGE_MAX_SPEED: float = 11.0

## Golpe retrasado: la espada se queda ARRIBA (en lo alto de la preparación, cuando la punta deja de subir)
## casi quieta, y luego cae. Si la punta no llega a bajar antes, aguanta como tarde HOLD_LEAD s antes del impacto.
## Es la pose que el jugador aprende a leer (revisión del estudio, animación).
const HOLD_LEAD: float = 0.22
## La punta tiene que haber subido al menos esto antes de considerar que "deja de subir".
const HOLD_RISE: float = 0.08
## No aguanta antes de esta parte de la preparación.
const HOLD_EARLIEST: float = 0.3
## Mientras aguanta, la animación sigue avanzando muy despacio: congelarla del todo queda robótico.
const HOLD_CREEP: float = 0.005

## El ataque que está haciendo (su nombre de archivo).
var pattern: StringName = &""
var _data: AttackPattern
var _swings: Array[AttackSwing]
var _index: int
## Golpe de su lámina de posturas para este tajo (SheetMoves), si tiene.
var _sheet: StringName = &""
var _phase: Phase
var _timer: float
var _deflected_last: bool
## Este tajo ha tocado a Kael (herido, bloqueado o desviado).
var _connected: bool
## Retraso y amago del tajo actual: se deciden al empezar su preparación y ya no cambian.
var _delay: float
var _feint: bool
var _holding: bool
var _held: bool
## Ya ha bajado el arma tras el último golpe.
var _settled: bool
var _hold_left: float
## Momento de la preparación en que empezó a aguantar, y altura de la punta (para ver cuándo deja de subir).
var _hold_started_at: float
var _tip_low: float
var _tip_last: float
var _forced_delay: float = -1.0
var _forced_feint: bool = false
## Este ataque usa su versión retrasada (AttackPattern.hold_swing) y, en ella, si el tajo aguantado es un amago.
var _use_hold: bool = false
var _hold_feint: bool = false
## En el aire por un salto (leap/hop): la velocidad la manda el salto, no la animación.
var _airborne: bool = false
## Barrido de cadena: el golpe que espera a que pase por Kael, y lo que queda de contacto.
var _sweep_hit: HitData
var _sweep_left: float = -1.0
var _air_time: float = 0.0
## Este ataque ya es la continuación de otro.
var _linked: bool = false
## Lo que venía andando: planta el pie poco a poco en vez de pararse en seco.
var _carry: Vector3 = Vector3.ZERO
var _carry_left: float = 0.0


func enter(msg: Dictionary) -> void:
	# "delay"/"feint" solo los usan las pruebas para forzar un golpe retrasado o un amago.
	_forced_delay = msg.get("delay", -1.0)
	_forced_feint = msg.get("feint", false)
	pattern = msg.get("pattern", &"single")
	_data = AttackPattern.find(pattern)
	_swings = _data.swings
	enemy.mind.begin_attack()
	# Todo se decide aquí, al empezar el ataque, y ya no cambia (la IA no lee los botones).
	# "hold"/"hold_feint" solo los usan las pruebas, para forzar la versión retrasada de un ataque.
	_use_hold = _forced_delay < 0.0 and _data.can_hold() and (msg.get("hold", false) or enemy.mind.wants_delay())
	_hold_feint = _use_hold and (msg.get("hold_feint", false) or enemy.mind.choose_feint())
	_airborne = false
	_linked = msg.get("linked", false)
	_carry = Vector3(enemy.velocity.x, 0.0, enemy.velocity.z).limit_length(CARRY_MAX)
	_carry_left = CARRY
	Squad.take_turn(enemy)
	_index = 0
	_settled = false
	_set_phase(Phase.WINDUP)


func exit() -> void:
	enemy.body.set_spear_thrust(0.0, Vector3.ZERO)
	Squad.end_turn(enemy)
	if enemy.chain:
		enemy.chain.rest()
	enemy.hitbox.deactivate()
	enemy.body.set_trail(false)
	enemy.body.acting.stop_moves(0.3)
	enemy.body.acting.raised = false


func physics_update(delta: float) -> void:
	var swing: AttackSwing = _swings[_index]
	_timer += delta

	_update_spear_thrust(swing)
	if _airborne:
		_air_time += delta
		if _air_time > 0.15 and enemy.is_on_floor():
			_airborne = false
			enemy.velocity.x = 0.0
			enemy.velocity.z = 0.0
	match _phase:
		Phase.WINDUP:
			# Sigue al jugador mientras se prepara; se lanza al final de la preparación.
			# Los gigantes dejan de girar antes ("track").
			if _timer < swing.windup * swing.track:
				enemy.face_target(delta, 1.5)
			if _airborne:
				pass  # En pleno salto: sigue la trayectoria.
			elif swing.lunge and _timer >= swing.windup * LUNGE_FROM:
				_lunge(swing.windup + _delay - _timer + swing.active * 0.5)
			elif _stop_at(swing) > 0.0 and _timer >= (swing.windup + _delay) * LUNGE_FROM and not _holding:
				_step_in(swing, swing.windup + _delay - _timer)
			else:
				enemy.apply_root_motion()
				if _carry_left > 0.0 and _index == 0 and not enemy.rooted:
					_carry_left -= delta
					enemy.velocity += _carry * maxf(_carry_left, 0.0) / CARRY
			_update_hold(swing, delta)
			if _feint and _held:
				_cancel_feint()
			elif _timer >= swing.windup + _delay:
				_set_phase(Phase.ACTIVE)
		Phase.ACTIVE:
			if _airborne:
				pass
			elif swing.lunge:
				_lunge(swing.active * 0.5 - _timer)
			else:
				enemy.apply_root_motion()
			if swing.chain == 1:
				_sweep_chain(swing, delta)
			if _timer >= swing.active:
				_set_phase(Phase.AFTER)
		Phase.AFTER:
			enemy.apply_root_motion()
			var last: bool = _index == _swings.size() - 1
			if last and not _settled and reaches_next_strike(swing):
				_settled = true
				enemy.body.stop_action(SETTLE_FADE)
			if last and _deflected_last:
				machine.transition_to(&"Recoil")
			elif last and swing.stuck > 0.0 and not _connected and _timer >= STUCK_AT:
				machine.transition_to(&"Recoil", {"stuck": swing.stuck, "moves": swing.moves})
			elif _timer >= swing.after:
				if last:
					_finish()
				else:
					_index += 1
					_set_phase(Phase.WINDUP)


## Acabó el ataque: vuelve a la guardia o, a veces, enlaza con el siguiente (AttackPattern.follow).
func _finish() -> void:
	if _data.follow != &"" and not _linked and not enemy.mind.predictable and enemy.has_target() \
			and enemy.mind.rng.randf() < _data.follow_chance:
		machine.transition_to(&"Attack", {"pattern": _data.follow, "linked": true})
	else:
		machine.transition_to(&"Idle")


## ¿El clip de este golpe está llegando ya al tajo siguiente (que este patrón no da)?
func reaches_next_strike(swing: AttackSwing) -> bool:
	if _sheet != &"":
		return false
	var strikes: Array = CLIP_STRIKES.get(swing.anim, [])
	var now: float = enemy.body.action_time()
	for at in strikes:
		if at > swing.impact and now >= at - SETTLE_LEAD:
			return true
	return false


## ¿Ha bajado ya el arma tras el último golpe?
func is_settled() -> bool:
	return _settled


## Lo llama Enemy cuando el jugador pisa la hoja de la estocada: mucha postura y queda expuesto.
func on_countered() -> void:
	enemy.hitbox.deactivate()
	enemy.body.set_trail(false)
	enemy.posture.add(COUNTER_POSTURE)
	if state_is_active() and not enemy.posture.is_broken:
		machine.transition_to(&"Recoil", {"long": true})


## ¿Está haciendo ahora un barrido? (para que el pisotón lo interrumpa)
func is_sweeping() -> bool:
	return state_is_active() and _swings[_index].danger == HitData.Kind.SWEEP


## Lo llama Enemy cuando este tajo alcanza a Kael, aunque lo bloquee o lo desvíe.
func on_connected(result: int) -> void:
	_connected = true
	if result == HitData.Result.HIT and _swings[_index].pull:
		_pull_target()


## El grillete tira de Kael: sale arrastrado hacia el enemigo y se para a PULL_STOP metros.
func _pull_target() -> void:
	if enemy.target == null or enemy.target.is_dead():
		return
	if enemy.chain:
		enemy.chain.hook(enemy.target)
	var brake: float = PlayerHitstun.BRAKE[PlayerHitstun.Strength.HEAVY]
	var gap: float = maxf(enemy.distance_to_target() - PULL_STOP, 0.0)
	var drag: Vector3 = -enemy.direction_to_target() * sqrt(2.0 * brake * gap)
	enemy.target.velocity.x = drag.x
	enemy.target.velocity.z = drag.z
	Sfx.play(&"chain", enemy.target.global_position)


## La cadena acompaña al golpe: gira en alto durante el aviso y sale al llegar el impacto.
func _move_chain(swing: AttackSwing) -> void:
	if enemy.chain == null or swing.chain == 0:
		return
	var sweeping: bool = swing.chain == 1
	if _phase == Phase.WINDUP:
		enemy.chain.play(EnemyChain.Move.WHIRL if sweeping else EnemyChain.Move.AIM, swing.windup, swing.hit_size.x * 0.5)
	elif sweeping:
		enemy.chain.play(EnemyChain.Move.SWEEP, swing.active, swing.hit_size.x * 0.5)
	else:
		enemy.chain.play(EnemyChain.Move.THROW, swing.active, swing.hit_size.z)
	Sfx.play(&"chain", enemy.lock_point())


## La cadena barre alrededor: solo hiere en el momento en que pasa por donde está Kael (lo que se ve es lo que da).
func _sweep_chain(swing: AttackSwing, delta: float) -> void:
	if _sweep_left > 0.0:
		_sweep_left -= delta
		if _sweep_left <= 0.0:
			enemy.hitbox.deactivate()
			_sweep_hit = null
		return
	if _sweep_hit == null or enemy.target == null:
		return
	var angle: float = enemy.get_facing().signed_angle_to(enemy.direction_to_target(), Vector3.UP)
	var before: float = EnemyChain.sweep_angle((_timer - delta) / swing.active)
	var now: float = EnemyChain.sweep_angle(_timer / swing.active)
	while angle < EnemyChain.SWEEP_FROM:
		angle += TAU
	if angle <= now and angle >= before - 0.01:
		enemy.hitbox.activate(_sweep_hit)
		_sweep_left = SWEEP_TOUCH


## El golpe da en el suelo: polvo y temblor bajo la zona que hiere.
func _slam_ground() -> void:
	var at: Vector3 = enemy.hitbox_center()
	at.y = enemy.global_position.y + 0.1
	CombatFX.dust(at)
	CombatFX.shake(0.45 * clampf(1.0 - enemy.distance_to_target() / 14.0, 0.0, 1.0))
	Sfx.play(&"slam", at)


## Lo llama Enemy cuando el jugador desvía este tajo.
func on_deflected() -> void:
	enemy.posture.add(DEFLECT_POSTURE)
	enemy.hitbox.deactivate()
	if state_is_active():
		if _swings[_index].moves != &"":
			enemy.body.acting.perform(BramMoves.reel(0.7), 0.05)
		else:
			enemy.body.acting.stop_moves(0.08)
			enemy.body.play_action(&"block_impact", 0.0, 1.6, 0.04)
		enemy.push = -enemy.get_facing() * 2.2 * enemy.knockback_scale  # Choque de espadas: retrocede
		_deflected_last = _index == _swings.size() - 1


## Lancero: las estocadas usan una animación de espada, así que la lanza se apunta al frente durante la
## preparación y se estira de golpe en el instante del impacto (la punta llega a donde hace daño).
func _update_spear_thrust(swing: AttackSwing) -> void:
	if enemy.body.weapon != Mannequin.Weapon.SPEAR or swing.anim != &"slash_d":
		enemy.body.set_spear_thrust(0.0, Vector3.ZERO)
		return
	var amount: float = 0.0
	match _phase:
		Phase.WINDUP:
			amount = smoothstep(0.3, 1.0, _timer / maxf(swing.windup + _delay, 0.01)) * 0.6
		Phase.ACTIVE:
			amount = 1.0
		Phase.AFTER:
			amount = 1.0 - clampf(_timer / 0.35, 0.0, 1.0)
	enemy.body.set_spear_thrust(amount, enemy.get_facing())


## Salto hacia el jugador: cae a distancia de golpe justo al llegar el impacto (`seconds`).
func _leap_at_target(seconds: float) -> void:
	var to: Vector3 = enemy.direction_to_target()
	var dist: float = enemy.distance_to_target()
	_jump(seconds, to * clampf((dist - 1.3) / maxf(seconds, 0.1), 0.0, 14.0))
	Sfx.play(&"swing", enemy.lock_point(), -4.0)


## Salto que dura `seconds` en el aire, con esa velocidad horizontal.
func _jump(seconds: float, horizontal: Vector3) -> void:
	enemy.velocity = Vector3(horizontal.x, enemy.gravity * seconds * 0.5, horizontal.z)
	_airborne = true
	_air_time = 0.0


## Lanza `count` cuchillos al pecho del jugador (si son varios, en abanico).
func _throw_knives(count: int) -> void:
	if enemy.target == null:
		return
	var from: Vector3 = enemy.global_position + Vector3.UP * 1.4 + enemy.get_facing() * 0.5
	var chest: Vector3 = enemy.target.global_position + Vector3.UP * 1.1
	var spread: float = deg_to_rad(9.0)
	for i in count:
		var angle: float = (i - (count - 1) * 0.5) * spread
		var aim: Vector3 = from + (chest - from).rotated(Vector3.UP, angle)
		ThrowingKnife.throw(enemy.get_parent(), from, aim, enemy)
	Sfx.play(&"swing", enemy.lock_point(), -1.0, 0.2)


## Suelta las flechas de este tramo, al pecho de Kael o, si es un tiro rasante (peligroso), a los tobillos.
func _shoot_arrows(swing: AttackSwing) -> void:
	if swing.moves == &"" and _sheet == &"":
		enemy.body.play_action(&"bow_shoot", 0.0, 1.0, 0.06)
	Sfx.play(&"bow", enemy.lock_point(), -3.0)
	if enemy.target == null:
		return
	var low: bool = swing.danger == HitData.Kind.SWEEP
	var from: Vector3 = enemy.global_position + Vector3.UP * (LOW_ARROW if low else (1.0 if _sheet != &"" else 1.45)) + enemy.get_facing() * 0.6
	var goal: Vector3 = enemy.target.global_position + Vector3.UP * (LOW_ARROW if low else 1.2)
	for i in swing.arrows:
		var angle: float = (i - (swing.arrows - 1) * 0.5) * ARROW_SPREAD
		var arrow: Arrow = Arrow.spawn(enemy.get_parent(), from, from + (goal - from).rotated(Vector3.UP, angle), enemy)
		arrow.kind = swing.danger
		arrow.damage = (swing.damage if swing.damage >= 0.0 else Arrow.DAMAGE) * enemy.damage_scale


## Embestida: avanza lo justo para llegar a distancia de golpe en `time_left` segundos.
func _lunge(time_left: float) -> void:
	var dist: float = enemy.distance_to_target()
	var dir: Vector3 = enemy.direction_to_target()
	var speed: float = 0.0
	if dist > LUNGE_STOP:
		speed = minf((dist - LUNGE_STOP) / maxf(time_left, 0.08), LUNGE_MAX_SPEED)
	enemy.velocity.x = dir.x * speed
	enemy.velocity.z = dir.z * speed


## Paso al frente de un golpe de lámina: hacia donde mira, no hacia Kael, para que un paso a un lado siga sirviendo.
func _step_in(swing: AttackSwing, time_left: float) -> void:
	var fastest: float = SheetMoves.STEP_SPEED if swing.moves == &"" else BramMoves.STEP_SPEED * enemy.body.scale.x
	var gap: float = enemy.distance_to_target() - _stop_at(swing)
	if swing.moves != &"" and gap > BramMoves.STEP_REACH * enemy.body.scale.x:
		gap = 0.0
	var ahead: Vector3 = enemy.get_facing() * clampf(gap / maxf(time_left, 0.05), 0.0, fastest)
	enemy.velocity.x = ahead.x
	enemy.velocity.z = ahead.z


## A qué distancia de Kael se planta para dar este golpe (0 = no da ese paso).
func _stop_at(swing: AttackSwing) -> float:
	if _sheet != &"":
		var near: float = SheetMoves.STEP.get(_sheet, 0.0)
		return maxf(near, enemy.strike_distance - 0.3) if near > 0.0 and enemy.body.weapon == Mannequin.Weapon.SPEAR and _sheet != &"reap" else near
	if swing.moves == &"" and _index > 0 and swing.damage != 0.0 and enemy.body.weapon == Mannequin.Weapon.SPEAR and swing.anim == &"combo_two_hand":
		return enemy.strike_distance - 0.7  # El primer golpe ya ha echado a Kael atrás: el segundo va tras él.
	return BramMoves.STEP.get(swing.moves, 0.0) * enemy.body.scale.x


## Retraso del tajo actual (segundos que aguanta arriba), decidido al empezar su preparación.
func current_delay() -> float:
	return _delay


## Golpe retrasado: poco antes del impacto congela la animación (espada en alto) y luego la reanuda
## para que llegue al impacto justo al terminar la espera.
func _update_hold(swing: AttackSwing, delta: float) -> void:
	if _delay <= 0.0 or _held:
		return
	if not _holding:
		# Altura de la punta respecto al cuerpo: aguanta cuando ha subido y empieza a bajar (lo alto).
		var tip_y: float = (enemy.body.global_transform.affine_inverse() * enemy.body.weapon_tip()).y
		if _timer <= delta * 1.5:
			_tip_low = tip_y
			_tip_last = tip_y
		_tip_low = minf(_tip_low, tip_y)
		var at_top: bool = _timer >= swing.windup * HOLD_EARLIEST and tip_y - _tip_low >= HOLD_RISE and tip_y < _tip_last + 0.003
		_tip_last = tip_y
		if at_top or _timer >= swing.windup - HOLD_LEAD:
			_holding = true
			_hold_left = _delay
			_hold_started_at = _timer
			enemy.body.set_action_speed(HOLD_CREEP)
			enemy.body.acting.set_moves_speed(HOLD_CREEP)
	else:
		_hold_left -= delta
		if _hold_left <= 0.0:
			_holding = false
			_held = true
			enemy.body.acting.raised = false
			if not _feint:
				# Reanuda para que el impacto llegue justo al terminar la preparación + el retraso.
				var remaining: float = swing.impact - enemy.body.action_time()
				var time_left: float = maxf(swing.windup - _hold_started_at, 0.05)
				if _sheet != &"":
					enemy.body.acting.set_moves_speed(1.0)
				else:
					enemy.body.set_action_speed(clampf(remaining / time_left, 0.3, 3.0))


## Amago: tras aguantar el golpe, no lo suelta y vuelve a la guardia (castiga desviar sin mirar).
func _cancel_feint() -> void:
	enemy.body.stop_action(0.25)
	enemy.push = -enemy.get_facing() * 1.0
	machine.transition_to(&"Idle", {"wait": 0.3})


func state_is_active() -> bool:
	return machine.current == self


func _set_phase(phase: Phase) -> void:
	var swing: AttackSwing = _swings[_index]
	_phase = phase
	_timer = 0.0
	match phase:
		Phase.WINDUP:
			_deflected_last = false
			_connected = false
			_holding = false
			_held = false
			# Los ataques peligrosos nunca se retrasan: su aviso rojo tiene que ser fiable. Los saltos y
			# lanzamientos tampoco (la trayectoria ya está calculada).
			if not swing.can_be_delayed():
				_delay = 0.0
			elif _forced_delay >= 0.0:
				_delay = _forced_delay
			elif _use_hold and _data.hold_swing == _index:
				_delay = _data.hold_seconds
			else:
				_delay = 0.0
			_feint = _forced_feint if _forced_delay >= 0.0 else (_delay > 0.0 and _hold_feint)
			enemy.body.acting.raised = _delay > 0.0
			enemy.body.set_blocking(false)
			_sheet = SheetMoves.pick(enemy.body.outfit, pattern, _index, enemy is Aren and (enemy as Aren).has_shield(),
				enemy.body.weapon == Mannequin.Weapon.SWORD)
			if _sheet != &"":
				enemy.body.stop_action(0.15)
				enemy.body.acting.perform(SheetMoves.attack(_sheet, swing.windup, swing.active, swing.after), minf(swing.windup * 0.4, 0.2))
			elif swing.moves != &"":
				enemy.body.stop_action(0.15)
				enemy.body.acting.perform(BramMoves.attack(swing.moves, swing.windup, swing.active, swing.after), 0.2)
			else:
				enemy.body.acting.stop_moves(0.15)
				enemy.body.play_shaped(swing.anim, swing.from, swing.impact, swing.windup + ARRIVE)
			if swing.leap:
				_leap_at_target(swing.windup + swing.active * 0.5)
			elif swing.hop:
				_jump(0.42, -enemy.get_facing() * 6.0)
			if swing.snare:
				enemy.drop_snare()
			_move_chain(swing)
			var kind: HitData.Kind = swing.danger
			if kind == HitData.Kind.NORMAL:
				enemy.body.glint()
				Sfx.play(&"glint", enemy.lock_point())
			else:
				enemy.body.danger_flash()
				Sfx.play(&"danger", enemy.lock_point())
				Voice.say(enemy.voice, &"danger", enemy.lock_point())
				enemy.danger_warned.emit(kind)
			if kind == HitData.Kind.NORMAL and _index == 0:
				Voice.say(enemy.voice, &"attack", enemy.lock_point())
		Phase.ACTIVE:
			if swing.no_hit:
				return
			if swing.throw > 0:
				_throw_knives(swing.throw)
				return
			if swing.arrows > 0:
				_shoot_arrows(swing)
				return
			var hit := HitData.create(enemy, _damage_of(swing), swing.posture if swing.posture >= 0.0 else POSTURE_DAMAGE, DEFLECT_POSTURE)
			hit.kind = swing.danger
			hit.damage *= enemy.damage_scale
			hit.heavy = swing.leap or swing.heavy
			enemy.shape_hitbox(swing.hit_size, swing.hit_offset, swing.hit_round)
			if swing.chain == 1:
				_sweep_hit = hit  # Hiere al pasar la cadena, no antes (ver _sweep_chain).
				_sweep_left = -1.0
			else:
				enemy.hitbox.activate(hit)
			enemy.body.set_trail(true)
			Sfx.play(&"swing", enemy.lock_point())
			if swing.slam:
				_slam_ground()
			_move_chain(swing)
		Phase.AFTER:
			enemy.body.acting.raised = _use_hold and _data.hold_swing == _index + 1  # El siguiente se aguanta: ya va subiendo la hoja.
			enemy.hitbox.deactivate()
			enemy.body.set_trail(false)
			if swing.wave > 0.0 and not _connected:
				var at: Vector3 = enemy.hitbox_center()
				at.y = enemy.global_position.y
				GroundWave.spread(enemy, at, swing.wave)


## Daño del tajo: el suyo o, si no lo dice, el de siempre (los peligrosos pegan más).
func _damage_of(swing: AttackSwing) -> float:
	if swing.damage >= 0.0:
		return swing.damage
	return DANGER_DAMAGE[swing.danger] if swing.is_danger() else DAMAGE
