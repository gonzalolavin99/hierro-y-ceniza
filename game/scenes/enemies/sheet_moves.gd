class_name SheetMoves
extends RefCounted
## Los golpes propios de Aren, Varga e Ilse, sacados de sus láminas de posturas (docs/estilo/referencias/*_poses.jpg): cada
## fila de la lámina es un golpe, y sus tres dibujos son prepararse, golpear y recogerse. Los datos del ataque (tiempos, daño,
## zona que hiere) son los de siempre: aquí solo cambia cómo se ve. Las series rápidas siguen con las animaciones descargadas.
## El arma llega justo cuando empieza a herir (sheet_moves_test lo comprueba).

const P := BodyActing.P

## Quién (Mannequin.outfit) → ataque → el golpe de la lámina de cada tajo (&"" = su animación de siempre).
const WHO: Dictionary[StringName, Dictionary] = {
	&"aren": {&"shield_bash": [&"push"], &"shield_combo": [&"push", &"over"], &"shield_cut": [&"over"], &"thrust": [&"stab"], &"aren_bram": [&"two_hand"], &"aren_late": [&"two_hand"], &"sweep": [&"scythe"]},
	&"varga": {&"thrust": [&"fleche"], &"lunge": [&"fall"], &"sweep": [&"scythe"], &"varga_leap": [&"dive"]},
	&"shield_guard": {&"shield_bash": [&"push"], &"shield_combo": [&"push", &"over"], &"shield_cut": [&"over"], &"thrust": [&"stab"], &"lunge": [&"over"]},
	&"spearman": {&"sweep": [&"reap"]},  # Las estocadas de la lanza las hace attack.gd (_update_spear_thrust).
	&"ilse": {&"ilse_knife": [&"", &"fleche"], &"ilse_double": [&"crouch", &"crouch_again"], &"ilse_low": [&"crouch"], &"ilse_trap_hop": [&"plate", &""]},
}

## Los de cualquiera que lleve espada y no tenga los suyos: la estocada pincha de verdad, el barrido va por las canillas y el
## agarre se ve venir con la mano abierta.
const COMMON: Dictionary[StringName, Array] = {&"thrust": [&"pierce"], &"slash_thrust": [&"", &"pierce"], &"sweep": [&"scythe"], &"grab": [&"seize"]}


## Golpes que dan un paso al frente al final de la preparación, y a qué distancia de Kael se paran (m).
const STEP: Dictionary[StringName, float] = {&"push": 1.2, &"over": 1.6, &"stab": 1.7, &"two_hand": 1.5, &"fleche": 1.9, &"scythe": 1.6, &"reap": 1.15, &"pierce": 1.6, &"seize": 0.95}
## Lo más rápido que avanza ese paso: llega lo que llega, no persigue.
const STEP_SPEED: float = 3.2


static func pick(who: StringName, pattern: StringName, index: int, shield: bool = false, sword: bool = false) -> StringName:
	var list: Array = WHO.get(who, {}).get(pattern, COMMON.get(pattern, []) if sword else [])
	var id: StringName = list[index] if index < list.size() else &""
	return &"over" if id == &"two_hand" and shield else id  # Con el escudo puesto no puede empuñar a dos manos.


## La serie de posturas de un golpe: [[segundo, postura, ritmo]…].
static func attack(id: StringName, windup: float, active: float, after: float) -> Array:
	var hit: float = windup
	var end: float = windup + active + after
	match id:
		&"push":
			return [[windup * 0.6, _push(-0.25)], [windup * 0.85, _push(-0.35)], [hit, _push(1.0), 2.4], [hit + 0.16, _push(1.05)], [hit + minf(after, 0.55), _push(0.0)], [end, _push(0.0)]]
		&"over":
			return [[windup * 0.6, _over_top(1.0)], [windup * 0.88, _over_top(1.12)], [hit, _over_hit(), 2.4], [hit + 0.13, _over_past(), 0.7], [hit + 0.42, _over_past()], [end, _push(0.0)]]
		&"stab":
			return [[windup * 0.6, _stab(-0.1)], [windup * 0.88, _stab(-0.25)], [hit, _stab(1.0), 2.6], [hit + 0.2, _stab(1.0)], [end, _stab(0.0)]]
		&"two_hand":
			return [[windup * 0.55, _two_top(1.0)], [windup * 0.88, _two_top(1.12)], [hit, _two_hit(), 2.6], [hit + 0.12, _two_past(), 0.7], [hit + 0.5, _two_past()], [end, _two_guard()]]
		&"pierce":
			return [[windup * 0.55, _pierce(-0.1)], [windup * 0.88, _pierce(-0.3)], [hit, _pierce(1.0), 2.6], [hit + 0.18, _pierce(1.0)], [end, _pierce(0.0)]]
		&"seize":
			return [[windup * 0.55, _seize(-0.4)], [windup * 0.85, _seize(-0.7)], [hit, _seize(1.0), 2.4], [hit + 0.25, _seize(0.85)], [end, _seize(0.0)]]
		&"fleche":
			return [[windup * 0.55, _fleche(-0.1)], [windup * 0.88, _fleche(-0.28)], [hit, _fleche(1.0), 2.8], [hit + 0.2, _fleche(1.0)], [end, _fleche(0.0)]]
		&"fall":
			return [[windup * 0.6, _fall_top()], [windup * 0.85, _fall_top()], [hit, _fall_hit(), 2.4], [hit + 0.14, _fall_hit()], [hit + 0.45, _fall_rise()], [end, _fleche(0.0)]]
		&"scythe":
			return [[windup * 0.55, _scythe_back(0.9)], [windup * 0.88, _scythe_back(1.05)], [hit, _scythe_hit(), 2.2], [hit + 0.16, _scythe_past(), 0.7], [hit + 0.35, _scythe_past()], [end, _fleche(0.0)]]
		&"reap":  # El mismo barrido con la lanza: más larga, así que va casi tumbada.
			var keys: Array = attack(&"scythe", windup, active, after)
			for key: Array in keys:
				var blade: Vector3 = key[1][P.BLADE]
				key[1][P.BLADE] = Vector3(blade.x, blade.y * 0.35, blade.z)
			return keys
		&"dive":  # Ya sale volando al empezar: se recoge en el aire y cae con la punta.
			return [[windup * 0.18, _dive_load()], [windup * 0.5, _dive_air()], [windup * 0.8, _dive_air()], [hit, _dive_land(), 1.8], [hit + 0.3, _dive_land()], [end, _fleche(0.0)]]
		&"crouch":
			return [[windup * 0.3, _bow(0.0, true)], [windup * 0.65, _bow(1.0, true)], [windup, _bow(1.05, true)], [windup + 0.06, _bow(1.3, true), 0.6], [end, _bow(0.0, true)]]
		&"crouch_again":
			return [[windup * 0.25, _bow(0.1, true)], [windup * 0.75, _bow(1.0, true)], [windup, _bow(1.05, true)], [windup + 0.06, _bow(1.3, true), 0.6], [windup + active + 0.3, _bow(0.6, true)], [end, _bow(0.0, false)]]
		&"plate":
			return [[windup * 0.45, _plate(), 0.7], [end, _bow(0.0, false)]]
	return []


## Ilse esquiva echando el cuerpo atrás, con los brazos abiertos (tercera fila de su lámina).
static func lean(seconds: float) -> Array:
	var p: PackedVector3Array = BodyActing.pose(&"")
	p[P.SPINE] = Vector3(-0.68, -0.25, 0.0); p[P.HEAD] = Vector3(-0.1, 0.1, 0.0)
	p[P.ARM_L] = Vector3(0.35, 0.35, 0.85); p[P.FORE_L] = Vector3(0.3, 0.7, 0.7)
	p[P.ARM_R] = Vector3(0.55, -0.75, -0.45); p[P.FORE_R] = Vector3(0.45, -0.7, -0.5)
	BramMoves._stance(p, Vector2(0.18, 0.42), Vector2(0.24, -0.3), 0.12, Vector2(0.0, -0.18))
	return [[seconds * 0.35, p, 0.6], [seconds * 0.7, p], [seconds, _bow(0.0, false)]]


# --- Aren: el muro ------------------------------------------------------------------------------------

## El escudo delante. `go`: 0 = en guardia, 1 = brazo estirado y zancada, negativo = se encoge para coger impulso.
static func _push(go: float) -> PackedVector3Array:
	var p: PackedVector3Array = BodyActing.pose(&"")
	var out: float = clampf(go, 0.0, 1.1)
	var load_: float = maxf(-go, 0.0)
	p[P.ARM_L] = Vector3(0.24, -0.8, 0.45 - load_).lerp(Vector3(0.05, -0.02, 1.0), out); p[P.FORE_L] = Vector3(-0.25, 0.3, 0.9).lerp(Vector3(0.0, 0.1, 1.0), out)
	p[P.ARM_R] = Vector3(0.45, -0.95, -0.2 - out * 0.25); p[P.FORE_R] = Vector3(0.2, -0.8, 0.45 - out * 0.5)
	p[P.BLADE] = Vector3(-0.15, -0.35 - out * 0.2, 0.9 - out * 0.4)
	p[P.SPINE] = Vector3(0.24 + load_ * 0.4 + out * 0.12, 0.1 - out * 0.5 + load_, 0.0); p[P.HEAD] = Vector3(-0.02, out * 0.1, 0.0)
	BramMoves._stance(p, Vector2(0.2, 0.32 + out * 0.3), Vector2(0.24, -0.3 - out * 0.32), 0.15 + load_ * 0.15 + out * 0.06, Vector2(0.0, out * 0.2 - load_ * 0.2))
	return p


## La guardia baja del escudo mientras la derecha trabaja.
static func _behind_shield(p: PackedVector3Array) -> void:
	p[P.ARM_L] = Vector3(0.2, -0.85, 0.35); p[P.FORE_L] = Vector3(-0.15, 0.05, 1.0)


static func _over_top(amount: float) -> PackedVector3Array:
	var p: PackedVector3Array = BodyActing.pose(&"")
	_behind_shield(p)
	p[P.ARM_R] = Vector3(0.75, 0.65 * amount, -0.25); p[P.FORE_R] = Vector3(0.05, 1.0, 0.1)
	p[P.BLADE] = Vector3(0.1, 0.3, 1.0 - (amount - 1.0) * 3.0)
	p[P.SHOULDER] = Vector3(0.0, 0.3, 0.0); p[P.SPINE] = Vector3(-0.08 * amount, -0.35 * amount, 0.0); p[P.HEAD] = Vector3(0.05, 0.15, 0.0)
	BramMoves._stance(p, Vector2(0.2, 0.4), Vector2(0.24, -0.4), 0.14, Vector2(0.0, -0.08))
	return p


static func _over_hit() -> PackedVector3Array:
	var p: PackedVector3Array = _over_top(1.0)
	p[P.ARM_R] = Vector3(0.0, 0.05, 1.0); p[P.FORE_R] = Vector3(-0.08, 0.0, 1.0); p[P.BLADE] = Vector3(0.05, 0.1, 1.0)
	p[P.SHOULDER] = Vector3(0.0, 0.1, 0.0); p[P.SPINE] = Vector3(0.22, 0.4, 0.0); p[P.HEAD] = Vector3(0.05, -0.05, 0.0)
	BramMoves._stance(p, Vector2(0.2, 0.55), Vector2(0.24, -0.5), 0.19, Vector2(0.0, 0.14))
	return p


static func _over_past() -> PackedVector3Array:
	var p: PackedVector3Array = _over_hit()
	p[P.ARM_R] = Vector3(-0.05, -0.75, 0.65); p[P.FORE_R] = Vector3(-0.2, -0.6, 0.75); p[P.BLADE] = Vector3(0.1, -0.55, 0.85)
	p[P.SPINE] = Vector3(0.34, 0.45, 0.0)
	return p


## Estocada con el escudo bajo. `go`: 0 = el codo atrás, 1 = brazo y espada en línea.
static func _stab(go: float) -> PackedVector3Array:
	var p: PackedVector3Array = BodyActing.pose(&"")
	var out: float = maxf(go, 0.0)
	var load_: float = maxf(-go, 0.0)
	p[P.ARM_L] = Vector3(0.25, -0.95, 0.2); p[P.FORE_L] = Vector3(-0.1, -0.35, 0.9)
	p[P.ARM_R] = Vector3(0.3, -0.85, -0.5 - load_).lerp(Vector3(0.0, 0.0, 1.0), out); p[P.FORE_R] = Vector3(-0.05, 0.0, 1.0)
	p[P.BLADE] = Vector3(0.0, 0.02, 1.0)
	p[P.SPINE] = Vector3(0.16 + out * 0.14, -0.4 - load_ * 0.6 + out * 0.95, 0.0); p[P.HEAD] = Vector3(0.0, 0.1 - out * 0.15, 0.0)
	BramMoves._stance(p, Vector2(0.2, 0.4 + out * 0.25), Vector2(0.24, -0.36 - out * 0.3), 0.15 + load_ * 0.1 + out * 0.08, Vector2(0.0, out * 0.2 - load_ * 0.3))
	return p


# --- Aren: a dos manos (ya sin escudo) ------------------------------------------------------------------

## Las dos manos en el mango: el brazo y el antebrazo de cada lado, hacia el mismo punto delante del pecho.
static func _both(p: PackedVector3Array, arm: Vector3, fore: Vector3) -> void:
	p[P.ARM_L] = arm; p[P.ARM_R] = arm
	p[P.FORE_L] = fore; p[P.FORE_R] = fore


static func _two_top(amount: float) -> PackedVector3Array:
	var p: PackedVector3Array = BodyActing.pose(&"")
	_both(p, Vector3(0.2, 0.9, 0.35 - (amount - 1.0)), Vector3(-0.42, 0.75, -0.35))
	p[P.BLADE] = Vector3(-0.1, -0.35, -1.0); p[P.SHOULDER] = Vector3(0.3, 0.3, 0.0)
	p[P.SPINE] = Vector3(-0.16 * amount, -0.12, 0.0); p[P.HEAD] = Vector3(0.1, 0.05, 0.0)
	BramMoves._stance(p, Vector2(0.2, 0.32), Vector2(0.24, -0.32), 0.09, Vector2(0.0, -0.08))
	return p


static func _two_hit() -> PackedVector3Array:
	var p: PackedVector3Array = BodyActing.pose(&"")
	_both(p, Vector3(-0.22, -0.3, 1.0), Vector3(-0.42, -0.08, 1.0))
	p[P.BLADE] = Vector3(0.0, 0.08, 1.0)
	p[P.SPINE] = Vector3(0.26, 0.05, 0.0); p[P.HEAD] = Vector3(0.05, 0.0, 0.0)
	BramMoves._stance(p, Vector2(0.2, 0.55), Vector2(0.24, -0.5), 0.2, Vector2(0.0, 0.14))
	return p


static func _two_past() -> PackedVector3Array:
	var p: PackedVector3Array = _two_hit()
	_both(p, Vector3(-0.12, -0.85, 0.5), Vector3(-0.42, -0.7, 0.55))
	p[P.BLADE] = Vector3(0.0, -0.55, 0.85); p[P.SPINE] = Vector3(0.44, 0.05, 0.0)
	return p


static func _two_guard() -> PackedVector3Array:
	var p: PackedVector3Array = _two_hit()
	_both(p, Vector3(0.1, -0.85, 0.4), Vector3(-0.5, 0.0, 0.85))
	p[P.BLADE] = Vector3(0.0, 0.6, 0.8); p[P.SPINE] = Vector3(0.14, 0.0, 0.0)
	BramMoves._stance(p, Vector2(0.2, 0.34), Vector2(0.24, -0.32), 0.12)
	return p


# --- Cualquiera con espada ------------------------------------------------------------------------------

## Estocada a dos manos desde la cadera. `go`: negativo = la empuñadura atrás y la punta ya hacia Kael; 1 = brazos estirados.
static func _pierce(go: float) -> PackedVector3Array:
	var p: PackedVector3Array = BodyActing.pose(&"")
	var out: float = maxf(go, 0.0)
	var load_: float = maxf(-go, 0.0)
	p[P.ARM_R] = Vector3(0.3, -0.9, -0.15 - load_ * 1.4).lerp(Vector3(-0.2, -0.05, 1.0), out); p[P.FORE_R] = Vector3(-0.05, -0.1, 1.0).lerp(Vector3(-0.2, 0.0, 1.0), out)
	p[P.ARM_L] = Vector3(-0.1, -0.85, 0.35 - load_ * 0.4).lerp(Vector3(-0.3, -0.15, 1.0), out); p[P.FORE_L] = Vector3(-0.85, -0.1, 0.45).lerp(Vector3(-0.45, -0.05, 1.0), out)
	p[P.BLADE] = Vector3(0.0, 0.06, 1.0)
	p[P.SPINE] = Vector3(0.2 + out * 0.16, -0.35 - load_ * 0.8 + out * 0.6, 0.0); p[P.HEAD] = Vector3(0.0, 0.15 - out * 0.1, 0.0)
	BramMoves._stance(p, Vector2(0.18, 0.38 + out * 0.28), Vector2(0.24, -0.36 - out * 0.3), 0.18 + load_ * 0.12 + out * 0.06, Vector2(0.0, out * 0.2 - load_ * 0.3))
	return p


## Agarre: la espada atrás y la mano izquierda abierta que se lanza al pecho.
static func _seize(go: float) -> PackedVector3Array:
	var p: PackedVector3Array = BodyActing.pose(&"")
	var out: float = maxf(go, 0.0)
	var load_: float = maxf(-go, 0.0)
	p[P.ARM_L] = Vector3(0.7, -0.3, 0.5 - load_ * 0.9).lerp(Vector3(-0.05, 0.12, 1.0), out); p[P.FORE_L] = Vector3(0.25, 0.55, 0.8).lerp(Vector3(-0.1, 0.1, 1.0), out)
	p[P.ARM_R] = Vector3(0.55, -0.85, -0.35 - out * 0.3); p[P.FORE_R] = Vector3(0.35, -0.8, -0.2); p[P.BLADE] = Vector3(0.25, -0.35, -0.9)
	p[P.SPINE] = Vector3(0.3 + out * 0.12, 0.25 + load_ * 0.7 - out * 0.7, 0.0); p[P.HEAD] = Vector3(-0.08, -0.05, 0.0)
	BramMoves._stance(p, Vector2(0.24, 0.34 + out * 0.28), Vector2(0.26, -0.32 - out * 0.3), 0.2 + load_ * 0.12, Vector2(0.0, out * 0.2 - load_ * 0.15))
	return p


# --- Varga: esgrima larga --------------------------------------------------------------------------------

## A fondo. `go`: 0 = en guardia, la hoja al frente; 1 = la pierna de atrás estirada y el brazo en línea con la espada.
static func _fleche(go: float) -> PackedVector3Array:
	var p: PackedVector3Array = BodyActing.pose(&"")
	var out: float = maxf(go, 0.0)
	var load_: float = maxf(-go, 0.0)
	p[P.ARM_R] = Vector3(0.2, -0.85, 0.1 - load_ * 1.6).lerp(Vector3(0.1, 0.06, 1.0), out); p[P.FORE_R] = Vector3(-0.1, 0.1, 1.0).lerp(Vector3(0.0, 0.04, 1.0), out)
	p[P.BLADE] = Vector3(0.0, 0.1 - out * 0.08, 1.0)
	p[P.ARM_L] = Vector3(0.35, -0.45, 0.75).lerp(Vector3(0.75, 0.0, -0.75), out); p[P.FORE_L] = Vector3(0.1, 0.3, 0.9).lerp(Vector3(0.7, 0.2, -0.7), out)
	p[P.SPINE] = Vector3(0.18 + out * 0.2, -0.3 - load_ + out * 0.95, 0.0); p[P.HEAD] = Vector3(0.0, 0.15 - out * 0.15, 0.0)
	BramMoves._stance(p, Vector2(0.18, 0.42 + out * 0.3), Vector2(0.2, -0.38 - out * 0.42), 0.17 + load_ * 0.15 + out * 0.12, Vector2(0.0, out * 0.22 - load_ * 0.35))
	return p


static func _fall_top() -> PackedVector3Array:
	var p: PackedVector3Array = _fleche(0.0)
	p[P.ARM_R] = Vector3(0.6, 0.8, -0.1); p[P.FORE_R] = Vector3(-0.15, 1.0, -0.1); p[P.BLADE] = Vector3(0.0, 0.3, 1.0)
	p[P.ARM_L] = Vector3(0.3, -0.25, 0.95); p[P.FORE_L] = Vector3(0.15, 0.15, 1.0)
	p[P.SHOULDER] = Vector3(0.0, 0.3, 0.0); p[P.SPINE] = Vector3(-0.1, -0.35, 0.0)
	return p


static func _fall_hit() -> PackedVector3Array:
	var p: PackedVector3Array = _fleche(0.4)
	p[P.ARM_R] = Vector3(0.05, -0.55, 0.85); p[P.FORE_R] = Vector3(-0.05, -0.45, 0.9); p[P.BLADE] = Vector3(0.0, -0.4, 0.9)
	p[P.ARM_L] = Vector3(0.6, -0.4, 0.5); p[P.FORE_L] = Vector3(0.4, 0.1, 0.8); p[P.SPINE] = Vector3(0.36, 0.35, 0.0)
	return p


static func _fall_rise() -> PackedVector3Array:
	var p: PackedVector3Array = _fleche(0.3)
	p[P.ARM_R] = Vector3(0.15, -0.35, 0.95); p[P.FORE_R] = Vector3(0.0, 0.35, 0.95); p[P.BLADE] = Vector3(0.0, 0.85, 0.8)
	p[P.ARM_L] = Vector3(0.8, -0.35, -0.4); p[P.FORE_L] = Vector3(0.7, 0.05, -0.4); p[P.SPINE] = Vector3(0.12, 0.3, 0.0)
	return p


static func _scythe_back(amount: float) -> PackedVector3Array:
	var p: PackedVector3Array = _fleche(0.0)
	p[P.ARM_R] = Vector3(0.95, -0.4, -0.35); p[P.FORE_R] = Vector3(0.9, -0.25, -0.4); p[P.BLADE] = Vector3(-0.55, -0.15, -0.8)
	p[P.ARM_L] = Vector3(0.1, -0.35, 0.95); p[P.FORE_L] = Vector3(-0.25, 0.1, 0.95)
	p[P.SPINE] = Vector3(0.2, -0.75 * amount, 0.0); p[P.HEAD] = Vector3(0.0, 0.25, 0.0)
	BramMoves._stance(p, Vector2(0.24, 0.36), Vector2(0.26, -0.34), 0.24, Vector2(-0.05, -0.12))
	return p


## Casi sentada en el talón de atrás, la otra pierna estirada: la hoja pasa a la altura de las canillas.
static func _scythe_hit() -> PackedVector3Array:
	var p: PackedVector3Array = _fleche(0.0)
	p[P.ARM_R] = Vector3(0.1, -0.5, 0.95); p[P.FORE_R] = Vector3(0.0, -0.35, 1.0); p[P.BLADE] = Vector3(0.0, -0.34, 1.0)
	p[P.ARM_L] = Vector3(0.8, 0.1, -0.6); p[P.FORE_L] = Vector3(0.7, 0.35, -0.6)
	p[P.SPINE] = Vector3(0.5, 0.3, 0.0); p[P.HEAD] = Vector3(-0.1, 0.0, 0.0)
	BramMoves._stance(p, Vector2(0.24, 0.62), Vector2(0.3, -0.26), 0.52, Vector2(-0.04, -0.12))
	return p


static func _scythe_past() -> PackedVector3Array:
	var p: PackedVector3Array = _scythe_hit()
	p[P.ARM_R] = Vector3(-0.45, -0.5, 0.8); p[P.FORE_R] = Vector3(-0.75, -0.2, 0.6); p[P.BLADE] = Vector3(0.95, -0.3, 0.3)
	p[P.SPINE] = Vector3(0.42, 0.65, 0.0)
	return p


static func _dive_load() -> PackedVector3Array:
	var p: PackedVector3Array = _fall_top()
	p[P.BLADE] = Vector3(-0.1, 0.5, 0.9)
	BramMoves._stance(p, Vector2(0.18, 0.3), Vector2(0.2, -0.3), 0.3)
	return p


static func _dive_air() -> PackedVector3Array:
	var p: PackedVector3Array = _fall_top()
	p[P.ARM_R] = Vector3(0.35, 0.9, 0.25); p[P.FORE_R] = Vector3(-0.1, 0.85, 0.5); p[P.BLADE] = Vector3(0.0, -0.4, 0.9)
	p[P.SPINE] = Vector3(0.2, -0.15, 0.0)
	p[P.THIGH_L] = Vector3(0.1, -0.35, 0.95); p[P.SHIN_L] = Vector3(0.03, -0.9, -0.35)
	p[P.THIGH_R] = Vector3(0.12, -0.75, 0.6); p[P.SHIN_R] = Vector3(0.03, -0.65, -0.75)
	p[P.HIPS] = Vector3(0.0, 0.2, 0.0)  # Encoge las piernas: el cuerpo no baja con ellas.
	return p


static func _dive_land() -> PackedVector3Array:
	var p: PackedVector3Array = _fall_hit()
	p[P.ARM_L] = Vector3(0.85, 0.05, -0.5); p[P.FORE_L] = Vector3(0.8, 0.15, -0.5); p[P.BLADE] = Vector3(0.0, -0.7, 0.75)
	p[P.SPINE] = Vector3(0.5, 0.3, 0.0); p[P.HEAD] = Vector3(-0.1, 0.0, 0.0)
	BramMoves._stance(p, Vector2(0.2, 0.42), Vector2(0.22, -0.55), 0.32, Vector2(0.0, 0.1))
	return p


# --- Ilse: el arco ----------------------------------------------------------------------------------------

## `draw`: 0 = pone la flecha, 1 = la cuerda en la mejilla, más de 1 = acaba de soltar. `low` = en cuclillas.
static func _bow(draw: float, low: bool) -> PackedVector3Array:
	var p: PackedVector3Array = BodyActing.pose(&"")
	var full: float = minf(draw, 1.0)
	var free: float = maxf(draw - 1.05, 0.0) * 4.0
	p[P.ARM_L] = Vector3(0.3, -0.7, 0.6).lerp(Vector3(0.75, 0.0, 0.66), full); p[P.FORE_L] = Vector3(-0.05, 0.0, 1.0).lerp(Vector3(0.75, 0.02, 0.66), full)
	p[P.ARM_R] = Vector3(0.2, -0.8, 0.45).lerp(Vector3(0.95, 0.05 - free * 0.2, -0.2 - free * 0.4), full); p[P.FORE_R] = Vector3(-0.6, 0.1, 0.8).lerp(Vector3(-0.92, 0.22 + free * 0.8, 0.45 - free * 0.5), full)
	p[P.SPINE] = Vector3(0.12, -0.35 - full * 0.5, 0.0); p[P.HEAD] = Vector3(0.0, 0.1, 0.0)
	if low:
		BramMoves._stance(p, Vector2(0.18, 0.3), Vector2(0.24, -0.24), 0.46, Vector2(0.0, -0.06))
	else:
		BramMoves._stance(p, Vector2(0.17, 0.2), Vector2(0.2, -0.2), 0.05)
	return p


## Rodilla en tierra y las dos manos en el suelo: deja el cepo.
static func _plate() -> PackedVector3Array:
	var p: PackedVector3Array = BodyActing.pose(&"kneel")
	p[P.ARM_L] = Vector3(0.1, -0.95, 0.35); p[P.FORE_L] = Vector3(-0.1, -0.9, 0.45)
	p[P.ARM_R] = Vector3(0.1, -0.95, 0.35); p[P.FORE_R] = Vector3(-0.1, -0.9, 0.45)
	p[P.SPINE] = Vector3(0.95, 0.0, 0.0); p[P.HEAD] = Vector3(0.55, 0.0, 0.0)
	return p
