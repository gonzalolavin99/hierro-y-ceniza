class_name BramMoves
extends RefCounted
## Los golpes de Bram, postura a postura (BodyActing): las animaciones descargadas son de espada y una patada, y en él
## no se entendía qué atacaba (aviso del jugador). Cada golpe: se carga hacia el lado contrario, cae con todo el cuerpo,
## pasa de largo por el peso y se recoge. El puño o la maza llegan justo cuando
## el golpe empieza a herir (strike_audit lo mide).

const P := BodyActing.P

## Golpes que dan un paso al frente mientras caen: a cuánto de Kael se paran, en largos de su propio brazo (Bram es enorme).
const STEP: Dictionary[StringName, float] = {&"swing": 1.4, &"backhand": 0.95, &"hammer": 1.4}
## Lo más rápido que avanza ese paso (m/s, por el tamaño del cuerpo).
const STEP_SPEED: float = 2.1
## Solo da el paso si con uno corto llega (m, por el tamaño del cuerpo): a quien ya se ha apartado no lo persigue.
const STEP_REACH: float = 0.96


## La serie de posturas de un golpe: [[segundo, postura, ritmo]…].
static func attack(id: StringName, windup: float, active: float, after: float) -> Array:
	var hit: float = windup + 0.02
	var end: float = windup + active + after
	match id:
		&"swing":  # Revés con el brazo derecho, de su derecha a su izquierda.
			return [[windup * 0.55, _swing_back(0.8)], [windup * 0.85, _swing_back(1.0)], [hit, _swing_hit(), 2.4],
				[hit + 0.2, _swing_past(), 0.6], [hit + 0.5, _swing_past()], [end, _rest()]]
		&"backhand":  # Manotazo corto con el izquierdo.
			return [[windup * 0.7, _back_load()], [hit, _back_hit(), 2.2], [hit + 0.18, _back_past(), 0.6], [end, _rest()]]
		&"hammer":  # Los dos puños por encima de la cabeza, y al suelo.
			return [[windup * 0.3, _hammer_gather()], [windup * 0.72, _hammer_top(1.0)], [windup * 0.9, _hammer_top(1.15)],
				[hit, _hammer_hit(), 2.8], [hit + 0.45, _hammer_hit()], [end, _rest()]]
		&"chain":  # Gira la cadena en alto, se enrosca y la suelta a ras de suelo.
			var keys: Array = [[windup * 0.2, _whirl(0.0)]]
			var time: float = windup * 0.2
			while time < windup * 0.68:
				time += 0.08
				keys.append([time, _whirl(time * TAU * EnemyChain.WHIRL_TURNS)])
			keys.append_array([[windup * 0.92, _sweep_load()], [windup + active * 0.34, _sweep_front(), 1.6], [windup + active * 0.62, _sweep_past(), 0.8],
				[windup + active, _sweep_over()], [end, _rest()]])
			return keys
		&"shackle":  # Lo voltea a un lado, apuntando con la izquierda, y lo lanza por encima del hombro.
			var keys: Array = [[windup * 0.25, _lasso(0.0)]]
			var time: float = windup * 0.25
			while time < windup * 0.68:
				time += 0.08
				keys.append([time, _lasso(time * TAU * EnemyChain.WHIRL_TURNS)])
			keys.append_array([[windup * 0.88, _throw_load()], [windup + active * 0.35, _throw_hit(), 2.0], [windup + active + 0.25, _throw_hit()],
				[windup + active + 0.5, _pull(1.0)], [windup + active + 0.75, _pull(-1.0)], [end, _rest()]])
			return keys
		&"point":  # Orme apunta la ballesta del antebrazo izquierdo y dispara.
			return [[windup * 0.45, _aim_arm(0.0)], [windup * 0.95, _aim_arm(0.0)], [hit + 0.05, _aim_arm(1.0), 2.6], [hit + 0.3, _aim_arm(0.2)], [end, _rest()]]
	return []


## Falló: los puños (o el grillete) quedan lejos y tira de ellos durante `seconds`.
static func stuck(id: StringName, seconds: float) -> Array:
	var keys: Array = []
	if id == &"shackle":
		var time: float = 0.3
		var side: float = 1.0
		while time < seconds - 0.3:
			keys.append([time, _pull(side)])
			side = -side
			time += 0.26
	else:
		keys = [[0.3, _hammer_hit()], [0.5, _hammer_tug()], [0.62, _hammer_hit()], [maxf(seconds - 0.35, 0.8), _hammer_tug()]]
	keys.append([seconds, _rest()])
	return keys


## Le han desviado el golpe: sale despedido hacia atrás.
static func reel(seconds: float) -> Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(-0.32, 0.3, 0.1); p[P.HEAD] = Vector3(-0.25, 0.1, 0.0)
	p[P.ARM_L] = Vector3(0.9, -0.3, -0.2); p[P.FORE_L] = Vector3(0.7, 0.2, 0.7)
	p[P.ARM_R] = Vector3(1.0, 0.1, -0.35); p[P.FORE_R] = Vector3(0.8, 0.6, 0.2)
	_stance(p, Vector2(0.3, 0.3), Vector2(0.32, -0.32), 0.13, Vector2(0.0, -0.12))
	return [[0.12, p, 0.5], [seconds * 0.6, p], [seconds, _rest()]]


# --- Las posturas ------------------------------------------------------------------------------------

static func _rest() -> PackedVector3Array:
	return BodyActing.pose(&"heavy")


## Pies en el suelo (hacia fuera, hacia delante) y la cadera más baja (`crouch`) o echada (`hips`: a su izquierda, delante).
## En largos de pierna. Así, entre postura y postura los pies no patinan.
static func _stance(p: PackedVector3Array, left: Vector2, right: Vector2, crouch: float, hips := Vector2.ZERO) -> void:
	const THIGH: float = 0.49
	const SHIN: float = 0.51
	const HIP: float = 0.11
	for side: int in 2:
		var foot: Vector2 = left if side == 0 else right
		var to := Vector3(foot.x - HIP - hips.x * (1.0 if side == 0 else -1.0), -(1.0 - crouch), foot.y - hips.y)
		var far: float = clampf(to.length(), 0.3, 0.995)
		var way: Vector3 = to.normalized()
		var along: float = (THIGH * THIGH - SHIN * SHIN + far * far) / (2.0 * far)
		var pole := Vector3(0.4, 0.0, 1.0)
		pole = (pole - way * pole.dot(way)).normalized()
		var knee: Vector3 = way * along + pole * sqrt(maxf(THIGH * THIGH - along * along, 0.0))
		p[P.THIGH_L + side * 2] = knee.normalized()
		p[P.SHIN_L + side * 2] = (way * far - knee).normalized()
	p[P.HIPS] = Vector3(hips.x, 0.0, hips.y) * BodyActing.LEG


static func _swing_back(amount: float) -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.12, -0.85 * amount, 0.08); p[P.HIPS_TURN] = Vector3(0, -0.35 * amount, 0); p[P.HEAD] = Vector3(0.05, 0.3 * amount, 0)
	p[P.ARM_R] = Vector3(1.0, 0.1, -0.3); p[P.FORE_R] = Vector3(0.9, 0.55, -0.35)
	p[P.ARM_L] = Vector3(0.1, -0.35, 0.9); p[P.FORE_L] = Vector3(-0.7, 0.1, 0.8)
	p[P.SHOULDER] = Vector3(0.05, 0.25, 0)
	_stance(p, Vector2(0.32, 0.3), Vector2(0.34, -0.22), 0.14, Vector2(-0.12, -0.08))
	return p


static func _swing_hit() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.32, 0.25, 0.0); p[P.HIPS_TURN] = Vector3(0, 0.1, 0)
	p[P.ARM_R] = Vector3(0.45, -0.12, 1.0); p[P.FORE_R] = Vector3(0.2, -0.08, 1.0)
	p[P.ARM_L] = Vector3(0.9, -0.5, 0.1); p[P.FORE_L] = Vector3(0.8, -0.1, 0.6)
	_stance(p, Vector2(0.32, 0.3), Vector2(0.34, -0.22), 0.17, Vector2(0.04, 0.12))
	return p


static func _swing_past() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.38, 0.85, -0.1); p[P.HIPS_TURN] = Vector3(0, 0.35, 0); p[P.HEAD] = Vector3(0.05, 0.1, 0)
	p[P.ARM_R] = Vector3(-0.35, -0.3, 0.9); p[P.FORE_R] = Vector3(-0.75, -0.1, 0.65)
	p[P.ARM_L] = Vector3(0.9, -0.6, -0.4); p[P.FORE_L] = Vector3(0.7, -0.5, 0.3)
	_stance(p, Vector2(0.32, 0.3), Vector2(0.34, -0.22), 0.16, Vector2(0.12, 0.12))
	return p


static func _aim_arm(kick: float) -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.05 - kick * 0.12, -0.35, 0.0); p[P.HEAD] = Vector3(0.05, 0.3, 0.0)
	p[P.ARM_L] = Vector3(0.12, 0.08 + kick * 0.2, 1.0); p[P.FORE_L] = Vector3(-0.05, 0.1 + kick * 0.35, 1.0)
	_stance(p, Vector2(0.24, 0.26), Vector2(0.3, -0.2), 0.08)
	return p


static func _back_load() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.22, -0.6, 0.0); p[P.HIPS_TURN] = Vector3(0, -0.2, 0); p[P.HEAD] = Vector3(0, 0.2, 0)
	p[P.ARM_L] = Vector3(-0.35, -0.05, 0.9); p[P.FORE_L] = Vector3(-0.95, 0.35, 0.1)
	_stance(p, Vector2(0.3, 0.2), Vector2(0.3, -0.16), 0.13, Vector2(-0.06, -0.02))
	return p


static func _back_hit() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.5, 0.2, 0.0); p[P.HIPS_TURN] = Vector3(0, 0.12, 0); p[P.HEAD] = Vector3(-0.25, 0, 0)
	p[P.ARM_L] = Vector3(0.12, 0.0, 1.0); p[P.FORE_L] = Vector3(-0.1, 0.08, 1.0)  # A la altura de Kael, no de la suya.
	_stance(p, Vector2(0.3, 0.32), Vector2(0.3, -0.2), 0.2, Vector2(0.04, 0.12))
	return p


static func _back_past() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.2, 0.75, 0.0); p[P.HIPS_TURN] = Vector3(0, 0.25, 0)
	p[P.ARM_L] = Vector3(1.0, 0.1, -0.1); p[P.FORE_L] = Vector3(0.95, 0.25, -0.2)
	_stance(p, Vector2(0.3, 0.2), Vector2(0.3, -0.16), 0.13, Vector2(0.08, 0.04))
	return p


static func _hammer_gather() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.5, 0.0, 0.0)
	p[P.ARM_L] = Vector3(0.25, -0.9, 0.5); p[P.FORE_L] = Vector3(-0.5, -0.3, 0.9)
	p[P.ARM_R] = Vector3(0.25, -0.9, 0.5); p[P.FORE_R] = Vector3(-0.5, -0.3, 0.9)
	_stance(p, Vector2(0.3, 0.12), Vector2(0.3, -0.12), 0.2)
	return p


static func _hammer_top(amount: float) -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(-0.26 * amount, 0.0, 0.0); p[P.HEAD] = Vector3(0.1, 0.0, 0.0); p[P.SHOULDER] = Vector3(0.45, 0.45, 0)
	p[P.ARM_L] = Vector3(0.38, 1.0, 0.05); p[P.FORE_L] = Vector3(-0.42, 0.75, -0.45 * amount)
	p[P.ARM_R] = Vector3(0.38, 1.0, 0.05); p[P.FORE_R] = Vector3(-0.42, 0.75, -0.45 * amount)
	_stance(p, Vector2(0.3, 0.3), Vector2(0.3, -0.12), 0.035, Vector2(0.0, -0.05))
	return p


static func _hammer_hit() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(1.1, 0.0, 0.0); p[P.HEAD] = Vector3(0.3, 0.0, 0.0); p[P.SHOULDER] = Vector3.ZERO
	p[P.ARM_L] = Vector3(0.12, -0.05, 1.0); p[P.FORE_L] = Vector3(-0.28, 0.0, 1.0)
	p[P.ARM_R] = Vector3(0.12, -0.05, 1.0); p[P.FORE_R] = Vector3(-0.28, 0.0, 1.0)
	_stance(p, Vector2(0.34, 0.4), Vector2(0.34, -0.2), 0.46, Vector2(0.0, 0.08))
	return p


static func _hammer_tug() -> PackedVector3Array:
	var p: PackedVector3Array = _hammer_hit()
	p[P.SPINE] = Vector3(0.95, 0.0, 0.0); p[P.HEAD] = Vector3(0.45, 0.0, 0.0); p[P.SHOULDER] = Vector3(0.25, 0.25, 0)
	p[P.ARM_L] = Vector3(0.4, -0.2, 0.9); p[P.ARM_R] = Vector3(0.4, -0.2, 0.9)
	_stance(p, Vector2(0.34, 0.4), Vector2(0.34, -0.2), 0.36, Vector2(0.0, -0.14))
	return p


static func _whirl(angle: float) -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.02 + cos(angle) * 0.05, -0.12, sin(angle) * 0.06); p[P.HEAD] = Vector3(0.05, 0.05, 0)
	p[P.SHOULDER] = Vector3(0.1, 0.45, 0)
	p[P.ARM_R] = Vector3(0.35, 1.0, 0.1); p[P.FORE_R] = Vector3(-sin(angle) * 0.5, 1.0, cos(angle) * 0.5)
	p[P.ARM_L] = Vector3(0.75, -0.6, 0.4); p[P.FORE_L] = Vector3(0.5, 0.05, 0.9)
	_stance(p, Vector2(0.33, 0.22), Vector2(0.33, -0.18), 0.09, Vector2(sin(angle) * 0.02, cos(angle) * 0.02))
	return p


static func _sweep_load() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.42, -1.0, 0.18); p[P.HIPS_TURN] = Vector3(0, -0.4, 0); p[P.HEAD] = Vector3(-0.05, 0.35, 0)
	p[P.ARM_R] = Vector3(0.95, -0.25, -0.4); p[P.FORE_R] = Vector3(0.9, -0.3, -0.4)
	p[P.ARM_L] = Vector3(0.1, -0.5, 0.9); p[P.FORE_L] = Vector3(-0.6, 0.0, 0.8)
	_stance(p, Vector2(0.38, 0.3), Vector2(0.38, -0.22), 0.26, Vector2(-0.12, -0.05))
	return p


static func _sweep_front() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.6, 0.1, 0.0); p[P.HIPS_TURN] = Vector3(0, 0.05, 0); p[P.HEAD] = Vector3(-0.1, 0, 0)
	p[P.ARM_R] = Vector3(0.4, -0.3, 1.0); p[P.FORE_R] = Vector3(0.2, -0.3, 1.0)
	p[P.ARM_L] = Vector3(0.9, -0.3, -0.3); p[P.FORE_L] = Vector3(0.9, 0.0, 0.0)
	_stance(p, Vector2(0.38, 0.3), Vector2(0.38, -0.22), 0.3, Vector2(0.0, 0.08))
	return p


static func _sweep_past() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.42, 1.0, -0.12); p[P.HIPS_TURN] = Vector3(0, 0.45, 0)
	p[P.ARM_R] = Vector3(-0.35, -0.1, 0.95); p[P.FORE_R] = Vector3(-0.85, 0.05, 0.5)
	p[P.ARM_L] = Vector3(0.95, -0.3, -0.4); p[P.FORE_L] = Vector3(0.9, -0.1, -0.2)
	_stance(p, Vector2(0.38, 0.3), Vector2(0.38, -0.22), 0.24, Vector2(0.12, 0.08))
	return p


## La cadena sigue por detrás: la mano pasa por encima de la cabeza y se la trae.
static func _sweep_over() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.12, 0.35, 0.1); p[P.HIPS_TURN] = Vector3(0, 0.15, 0); p[P.SHOULDER] = Vector3(0.1, 0.4, 0)
	p[P.ARM_R] = Vector3(0.45, 0.9, 0.2); p[P.FORE_R] = Vector3(0.3, 0.7, -0.6)
	_stance(p, Vector2(0.36, 0.26), Vector2(0.36, -0.2), 0.12)
	return p


static func _lasso(angle: float) -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.05, -0.4, 0.05); p[P.HIPS_TURN] = Vector3(0, -0.2, 0); p[P.HEAD] = Vector3(0, 0.15, 0)
	p[P.ARM_R] = Vector3(0.95, -0.1, -0.1); p[P.FORE_R] = Vector3(0.6, cos(angle) * 0.6 + 0.2, sin(angle) * 0.6)
	p[P.ARM_L] = Vector3(0.45, 0.05, 1.0); p[P.FORE_L] = Vector3(0.35, 0.05, 1.0)  # Señala a Kael.
	_stance(p, Vector2(0.3, 0.32), Vector2(0.32, -0.24), 0.12, Vector2(-0.05, -0.08))
	return p


static func _throw_load() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(-0.18, -0.65, 0.05); p[P.HIPS_TURN] = Vector3(0, -0.3, 0); p[P.HEAD] = Vector3(0.05, 0.25, 0)
	p[P.SHOULDER] = Vector3(0.1, 0.35, 0)
	p[P.ARM_R] = Vector3(0.75, 0.6, -0.5); p[P.FORE_R] = Vector3(0.2, 0.8, -0.7)
	p[P.ARM_L] = Vector3(0.45, 0.2, 1.0); p[P.FORE_L] = Vector3(0.35, 0.15, 1.0)
	_stance(p, Vector2(0.3, 0.32), Vector2(0.32, -0.24), 0.14, Vector2(-0.04, -0.16))
	return p


static func _throw_hit() -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.6, 0.5, 0.0); p[P.HIPS_TURN] = Vector3(0, 0.25, 0); p[P.HEAD] = Vector3(-0.1, -0.1, 0)
	p[P.ARM_R] = Vector3(0.2, 0.2, 1.0); p[P.FORE_R] = Vector3(0.1, 0.3, 1.0)
	p[P.ARM_L] = Vector3(0.7, -0.6, -0.6); p[P.FORE_L] = Vector3(0.5, -0.6, 0.2)
	_stance(p, Vector2(0.3, 0.32), Vector2(0.32, -0.24), 0.2, Vector2(0.02, 0.18))
	return p


## Recoge la cadena mano sobre mano (`side`: qué mano tira).
static func _pull(side: float) -> PackedVector3Array:
	var p: PackedVector3Array = _rest()
	p[P.SPINE] = Vector3(0.12, 0.35 * side, 0.0); p[P.HEAD] = Vector3(0.05, -0.1 * side, 0)
	var near: Array[Vector3] = [Vector3(0.45, -0.9, -0.35), Vector3(-0.1, 0.0, 1.0)]
	var far: Array[Vector3] = [Vector3(0.15, -0.4, 1.0), Vector3(-0.1, -0.1, 1.0)]
	p[P.ARM_R] = near[0] if side < 0.0 else far[0]; p[P.FORE_R] = near[1] if side < 0.0 else far[1]
	p[P.ARM_L] = far[0] if side < 0.0 else near[0]; p[P.FORE_L] = far[1] if side < 0.0 else near[1]
	_stance(p, Vector2(0.3, 0.32), Vector2(0.32, -0.24), 0.17, Vector2(0.0, -0.12))
	return p
