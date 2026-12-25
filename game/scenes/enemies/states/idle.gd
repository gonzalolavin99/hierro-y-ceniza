extends EnemyState
## En guardia: mira al jugador y espera un momento antes de atacar.


var _wait: float
## Sin tiro limpio (Kael tras un peñasco): se mueve de lado este rato para encontrarlo (solo quien tiene varios tiros).
var _sidestep: float = 0.0
var _side: float = 1.0
## Sus pies mientras espera (FightStyle).
var _feet := FightStyle.new()


func enter(msg: Dictionary) -> void:
	_wait = msg.get("wait", randf_range(enemy.idle_wait.x, enemy.idle_wait.y))
	_sidestep = 0.0
	enemy.body.set_blocking(true)
	enemy.body.stop_action(0.2)


func physics_update(delta: float) -> void:
	# Quieto, salvo el que ataca a distancia cuando te acercas (retrocede): un solo movimiento por
	# fotograma, para que "frenar" y "retroceder" no se anulen.
	var retreating: bool = enemy.has_target() and enemy.ranged and enemy.too_close() \
		and enemy.distance_to_target() > enemy.MELEE_RANGE
	if retreating:
		enemy.move_horizontal(enemy.retreat_direction(), enemy.walk_speed * 0.8, delta)
	elif _sidestep > 0.0 and enemy.has_target():
		_sidestep -= delta
		enemy.move_horizontal((enemy.direction_to_target() * 0.4 + enemy.direction_to_target().cross(Vector3.UP) * _side).normalized(), enemy.walk_speed, delta)
	elif _keeps_moving():
		var move: Vector3 = _feet.step(enemy.fight_style, -enemy.direction_to_target(), enemy.distance_to_target(), enemy.attack_range, delta)
		enemy.move_horizontal(move.normalized(), move.length(), delta, FightStyle.EASE)
	else:
		enemy.move_horizontal(Vector3.ZERO, 0.0, delta)
	if not enemy.alerted:
		machine.transition_to(&"Patrol")
		return
	if not enemy.has_target():
		if enemy.chatting_with:
			enemy.face_direction(enemy.post_facing(), delta, 0.4)
		return
	enemy.face_target(delta)
	if enemy.distance_to_target() > enemy.attack_range:
		machine.transition_to(&"Chase")
		return
	# Armas largas o a distancia: si te pegas a él, recupera distancia.
	if enemy.too_close() and not enemy.ranged:
		if Squad.clock() - enemy.last_keep_away > enemy.KEEP_AWAY_COOLDOWN:
			enemy.last_keep_away = Squad.clock()
			machine.transition_to(&"Evade", {"back": true, "counter": &"spear_thrust", "counter_chance": 0.6})
			return
	_wait -= delta
	if _wait <= 0.0:
		# A distancia y con tiro limpio, dispara cuando le toca el turno (en grupo, nunca a la vez que
		# un tajo de otro: una amenaza cada vez).
		if enemy.ranged and enemy.distance_to_target() > enemy.MELEE_RANGE:
			var clear: bool = enemy.has_clear_shot()
			if clear and Squad.request_turn(enemy):
				if enemy.ranged_patterns.is_empty():
					machine.transition_to(&"Shoot")
				else:
					machine.transition_to(&"Attack", {"pattern": enemy.ranged_patterns.pick_random()})
			else:
				_wait = 0.2
				if not clear and not enemy.ranged_patterns.is_empty() and _sidestep <= 0.0:
					_sidestep = 1.2
					_side = 1.0 if randf() < 0.5 else -1.0
			return
		# En grupo, ataca solo quien tiene el turno; los demás esperan rodeando.
		if not Squad.request_turn(enemy):
			machine.transition_to(&"Circle")
			return
		# La mente elige el ataque según lo que ha leído del jugador.
		machine.transition_to(&"Attack", {"pattern": enemy.mind.pick_pattern(enemy.distance_to_target())})


## Con Kael delante no se queda clavado (salvo en las pruebas de ritmo fijo o si está tras su escudo de pie).
func _keeps_moving() -> bool:
	return enemy.fight_style != &"" and enemy.alerted and enemy.has_target() and _wait < FightStyle.LONGEST \
		and not enemy.mind.predictable and not enemy.plants_pavise and enemy.is_on_floor()
