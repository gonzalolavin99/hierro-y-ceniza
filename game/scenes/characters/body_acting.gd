class_name BodyActing
extends SkeletonModifier3D
## Posturas calculadas por código, sobre las animaciones descargadas: estar de pie con los brazos caídos, hablar con las
## manos y los golpes de Bram. Las animaciones que hay son de esgrima: fuera de la pelea, todos parecían empuñar algo
## (aviso del jugador). Aquí cada postura dice hacia dónde va cada hueso, así que vale para cualquier esqueleto.
##
## Una postura son 14 vectores (ver P). Los brazos y las piernas se dan como direcciones (hacia fuera del cuerpo, hacia
## arriba, hacia delante), iguales para los dos lados. El cuerpo mira a +Z y su izquierda es +X.
## Va antes que el apoyo de pies y que BodyLife, que siguen funcionando encima.

enum P { ARM_L, FORE_L, ARM_R, FORE_R, THIGH_L, SHIN_L, THIGH_R, SHIN_R, SPINE, HEAD, HIPS, HIPS_TURN, TWIST, SHOULDER }

## Gestos al hablar, según el ánimo. Se encadenan sin repetir el anterior.
const TALK: Dictionary[StringName, Array] = {
	&"calm": [&"open_r", &"rest", &"both", &"chest", &"rest", &"open_l"],
	&"warm": [&"both", &"chest", &"open_r", &"rest"],
	&"sad": [&"rest", &"chest", &"rest", &"open_l"],
	&"angry": [&"point", &"both", &"rest", &"fist"],
	&"still": [&"rest"],  # Habla sin mover las manos: las tiene ocupadas.
	&"table": [&"table", &"table_far", &"table", &"open_l"],
}
## Cara de cada ánimo: cuánto de cada gesto (BodyMesh.SHAPES).
const FACES: Dictionary[StringName, Dictionary] = {
	&"calm": {},
	&"warm": {&"smile": 0.6, &"brows_up": 0.35},
	&"sad": {&"brows_sad": 0.9, &"smile": -0.4},
	&"angry": {&"brows_down": 1.0, &"smile": -0.5},
	&"still": {&"smile": 0.35, &"brows_sad": 0.3},
	&"table": {&"brows_sad": 0.4, &"smile": -0.15},
}
## Largo de la pierna en la unidad de las posturas (HIPS).
const LEG: float = 0.86
const GESTURE_FADE: float = 0.55

## Cómo está cuando no hace nada más: vacío (mandan las animaciones), &"calm", &"behind" (manos a la espalda), &"proud"
## (una mano en el cinto) o &"heavy" (Bram: encorvado, los brazos colgando).
var manner: StringName = &""
## Peso de la acción de las animaciones (golpe, arrodillarse…): mientras dura, la postura se aparta.
var action: float = 0.0
## Se mueve (m/s): las piernas son de la animación de caminar.
var moving: float = 0.0

var _weight: float = 0.0
var _legs: float = 0.0
var _pose: PackedVector3Array = pose(&"calm")
var _from: PackedVector3Array = _pose
var _goal: StringName = &"rest"
var _goal_time: float = 1.0
var _talk_left: float = 0.0
var _mood: StringName = &"calm"
var _next: int = 0
var _hold: float = 0.0
var _clock: float = randf() * 20.0
var _nod: float = 0.0
var _nod_in: float = 2.0
## Movimiento en curso (perform): [[segundo, postura, ritmo]…].
var _moves: Array = []
var _moves_time: float = 0.0
var _moves_speed: float = 1.0
var _show: float = 0.0
var _show_goal: float = 0.0
var _show_fade: float = 0.12
var _showing: PackedVector3Array = _pose
var _show_from: PackedVector3Array = _pose
## La cara (malla con los gestos de BodyMesh.SHAPES) y lo que muestra ahora.
var face: MeshInstance3D
var _face: Dictionary[StringName, float] = {}
var _hands: float = 0.0
var _blink_in: float = 2.0
var _blink: float = 0.0
var _bones: Dictionary[StringName, int] = {}
var _rest: Dictionary[StringName, Transform3D] = {}
var _unit: float = 1.0


func _ready() -> void:
	var skeleton: Skeleton3D = get_skeleton()
	for bone: StringName in Bones.NAMES:
		var index: int = skeleton.find_bone(Bones.name(bone))
		_bones[bone] = index
		if index >= 0:
			_rest[bone] = skeleton.get_bone_global_rest(index)
	_unit = (_rest[&"Head"].origin.y - _rest[&"Hips"].origin.y) / BodyMesh.TORSO


# --- Qué hacer ------------------------------------------------------------------------------------

## Habla durante `seconds`: mueve las manos, la cabeza y la boca.
func talk(seconds: float, mood: StringName = &"calm") -> void:
	_talk_left = seconds
	_mood = mood
	var list: Array = TALK[mood]
	_next = randi() % list.size() if mood != &"table" else -1
	if list[(_next + 1) % list.size()] == &"rest":  # Empieza siempre con un gesto.
		_next += 1
	_hold = 0.15


## Escucha: deja las manos y pone cara de `mood`.
func listen(mood: StringName = &"calm") -> void:
	_talk_left = 0.0
	_mood = mood
	_go(&"rest")


func is_talking() -> bool:
	return _talk_left > 0.0


## Hace una serie de posturas con su tiempo ([[segundo, postura, ritmo]…]; ritmo 1 = parejo, 2 o más = arranca lento y
## acaba de golpe, menos de 1 = al revés). Tapa cualquier animación hasta stop_moves(). `speed` lo acelera.
func perform(moves: Array, fade: float = 0.12) -> void:
	_show_from = _showing if _show > 0.05 else _pose
	_moves = moves
	_moves_time = 0.0
	_moves_speed = 1.0
	_show_goal = 1.0
	_show_fade = fade


func stop_moves(fade: float = 0.35) -> void:
	_show_goal = 0.0
	_show_fade = fade


func set_moves_speed(speed: float) -> void:
	_moves_speed = speed


func is_performing() -> bool:
	return _show_goal > 0.0


# --- Posturas --------------------------------------------------------------------------------------

## Una postura por su nombre. Las que no dicen algo lo toman de la de estar de pie.
static func pose(name: StringName) -> PackedVector3Array:
	var p: PackedVector3Array = [
		Vector3(0.2, -1.0, 0.0), Vector3(0.05, -1.0, 0.24), Vector3(0.2, -1.0, 0.0), Vector3(0.05, -1.0, 0.24),
		Vector3(0.07, -1.0, 0.05), Vector3(0.05, -1.0, -0.06), Vector3(0.06, -1.0, 0.0), Vector3(0.05, -1.0, -0.05),
		Vector3(0.015, 0.0, 0.0), Vector3(0.02, 0.0, 0.0), Vector3.ZERO, Vector3.ZERO, Vector3(0.15, 0.15, 0.0), Vector3.ZERO]
	match name:
		&"behind":
			p[P.ARM_L] = Vector3(0.26, -1.0, -0.34); p[P.FORE_L] = Vector3(-0.62, -0.62, -0.22)
			p[P.ARM_R] = Vector3(0.26, -1.0, -0.3); p[P.FORE_R] = Vector3(-0.62, -0.7, -0.26)
			p[P.SPINE] = Vector3(-0.03, 0.0, 0.0)
		&"proud":
			p[P.ARM_L] = Vector3(0.5, -1.0, -0.16); p[P.FORE_L] = Vector3(-0.42, -0.6, 0.5)
			p[P.SPINE] = Vector3(-0.03, 0.06, 0.02)
			p[P.THIGH_L] = Vector3(0.16, -1.0, 0.1)
		&"open_r":
			p[P.ARM_R] = Vector3(0.24, -1.0, 0.22); p[P.FORE_R] = Vector3(0.3, 0.05, 1.0)
			p[P.TWIST] = Vector3(0.15, 1.15, 0.0); p[P.SPINE] = Vector3(0.03, 0.08, 0.0)
		&"open_l":
			p[P.ARM_L] = Vector3(0.24, -1.0, 0.22); p[P.FORE_L] = Vector3(0.3, 0.05, 1.0)
			p[P.TWIST] = Vector3(1.15, 0.15, 0.0); p[P.SPINE] = Vector3(0.03, -0.08, 0.0)
		&"both":
			p[P.ARM_L] = Vector3(0.3, -1.0, 0.12); p[P.FORE_L] = Vector3(0.45, -0.1, 1.0)
			p[P.ARM_R] = Vector3(0.3, -1.0, 0.16); p[P.FORE_R] = Vector3(0.4, 0.0, 1.0)
			p[P.TWIST] = Vector3(1.0, 1.0, 0.0); p[P.SHOULDER] = Vector3(0.08, 0.08, 0.0)
		&"chest":
			p[P.ARM_R] = Vector3(0.36, -1.0, 0.34); p[P.FORE_R] = Vector3(-0.78, 0.62, 0.42)
			p[P.SPINE] = Vector3(0.05, 0.04, 0.0); p[P.HEAD] = Vector3(0.1, 0.0, 0.04)
		&"point":
			p[P.ARM_R] = Vector3(0.12, -0.75, 0.75); p[P.FORE_R] = Vector3(0.02, 0.12, 1.0)
			p[P.SPINE] = Vector3(0.06, 0.12, 0.0); p[P.TWIST] = Vector3(0.15, -0.5, 0.0)
		&"fist":
			p[P.ARM_R] = Vector3(0.26, -1.0, 0.18); p[P.FORE_R] = Vector3(0.02, 0.7, 0.8)
			p[P.SPINE] = Vector3(0.05, 0.05, 0.0)
		&"table":
			p[P.ARM_R] = Vector3(0.1, -0.75, 0.7); p[P.FORE_R] = Vector3(0.0, -0.45, 1.0)
			p[P.SPINE] = Vector3(0.2, 0.05, 0.0); p[P.HEAD] = Vector3(0.22, 0.0, 0.0); p[P.TWIST] = Vector3(0.1, -0.9, 0.0)
		&"table_far":
			p[P.ARM_R] = Vector3(0.05, -0.55, 0.9); p[P.FORE_R] = Vector3(-0.12, -0.35, 1.0)
			p[P.SPINE] = Vector3(0.28, 0.14, 0.0); p[P.HEAD] = Vector3(0.18, 0.0, 0.0); p[P.TWIST] = Vector3(0.1, -0.9, 0.0)
		&"tie":  # Lira ata la cinta: las dos manos juntas delante.
			p[P.ARM_L] = Vector3(0.12, -0.8, 0.55); p[P.FORE_L] = Vector3(-0.28, 0.12, 1.0)
			p[P.ARM_R] = Vector3(0.12, -0.8, 0.55); p[P.FORE_R] = Vector3(-0.28, 0.12, 1.0)
			p[P.SPINE] = Vector3(0.12, 0.0, 0.0); p[P.HEAD] = Vector3(0.2, 0.0, 0.0)
		&"offer":  # …y el joven Kael le tiende la muñeca izquierda.
			p[P.ARM_L] = Vector3(0.08, -0.85, 0.5); p[P.FORE_L] = Vector3(-0.1, -0.18, 1.0)
			p[P.SPINE] = Vector3(0.14, 0.0, 0.0); p[P.HEAD] = Vector3(0.3, 0.0, 0.0)
		&"sit":  # En un tocón, los codos en las rodillas.
			p[P.THIGH_L] = Vector3(0.24, -0.04, 1.0); p[P.SHIN_L] = Vector3(0.06, -1.0, 0.06)
			p[P.THIGH_R] = Vector3(0.3, -0.04, 1.0); p[P.SHIN_R] = Vector3(0.04, -1.0, -0.1)
			p[P.ARM_L] = Vector3(0.2, -0.75, 0.62); p[P.FORE_L] = Vector3(-0.42, -0.2, 1.0)
			p[P.ARM_R] = Vector3(0.2, -0.75, 0.62); p[P.FORE_R] = Vector3(-0.42, -0.2, 1.0)
			p[P.SPINE] = Vector3(0.34, 0.0, 0.0); p[P.HEAD] = Vector3(0.05, 0.0, 0.0); p[P.TWIST] = Vector3(0.4, 0.4, 0.0)
		&"bowl":  # Sentado, con un cuenco entre las manos.
			p = pose(&"sit")
			p[P.ARM_L] = Vector3(0.16, -0.85, 0.42); p[P.FORE_L] = Vector3(-0.4, 0.22, 1.0)
			p[P.ARM_R] = Vector3(0.16, -0.85, 0.42); p[P.FORE_R] = Vector3(-0.4, 0.22, 1.0)
			p[P.SPINE] = Vector3(0.2, 0.0, 0.0); p[P.HEAD] = Vector3(0.26, 0.0, 0.0); p[P.TWIST] = Vector3(0.7, 0.7, 0.0)
		&"sip":  # …y se lo lleva a la boca.
			p = pose(&"bowl")
			p[P.ARM_L] = Vector3(0.3, -0.62, 0.62); p[P.FORE_L] = Vector3(-0.6, 0.72, 0.5)
			p[P.ARM_R] = Vector3(0.3, -0.62, 0.62); p[P.FORE_R] = Vector3(-0.6, 0.72, 0.5)
			p[P.HEAD] = Vector3(0.02, 0.0, 0.0)
		&"peel":  # Pela una patata: las dos manos juntas sobre las rodillas, mirándolas.
			p = pose(&"sit")
			p[P.ARM_L] = Vector3(0.18, -0.85, 0.4); p[P.FORE_L] = Vector3(-0.42, -0.05, 1.0)
			p[P.ARM_R] = Vector3(0.18, -0.85, 0.4); p[P.FORE_R] = Vector3(-0.42, -0.02, 1.0)
			p[P.SPINE] = Vector3(0.3, 0.0, 0.0); p[P.HEAD] = Vector3(0.34, 0.0, 0.0); p[P.TWIST] = Vector3(0.9, 0.6, 0.0)
		&"peel_out":
			p = pose(&"peel")
			p[P.FORE_R] = Vector3(-0.3, 0.04, 1.0); p[P.TWIST] = Vector3(0.9, 0.25, 0.0)
		&"push":  # Empuja algo que pesa: el cuerpo echado y una pierna atrás.
			p[P.ARM_L] = Vector3(0.12, -0.05, 1.0); p[P.FORE_L] = Vector3(0.0, 0.25, 1.0)
			p[P.ARM_R] = Vector3(0.12, -0.05, 1.0); p[P.FORE_R] = Vector3(0.0, 0.25, 1.0)
			p[P.THIGH_L] = Vector3(0.08, -1.0, 0.5); p[P.SHIN_L] = Vector3(0.04, -1.0, -0.15)
			p[P.THIGH_R] = Vector3(0.1, -1.0, -0.35); p[P.SHIN_R] = Vector3(0.05, -1.0, -0.55)
			p[P.SPINE] = Vector3(0.42, 0.0, 0.0); p[P.HEAD] = Vector3(-0.1, 0.0, 0.0); p[P.HIPS] = Vector3(0.0, -0.08, 0.0)
		&"horn":  # El corneta: el cuerno en los labios y el pecho lleno.
			p[P.ARM_R] = Vector3(0.34, -0.5, 0.7); p[P.FORE_R] = Vector3(-0.62, 0.72, 0.22)
			p[P.SPINE] = Vector3(-0.1, 0.0, 0.0); p[P.HEAD] = Vector3(-0.16, 0.0, 0.0)
		&"guard":  # De plantón, con la lanza de pie en la derecha.
			p[P.ARM_R] = Vector3(0.3, -1.0, 0.1); p[P.FORE_R] = Vector3(0.12, 0.05, 1.0)
		&"heavy":
			p[P.ARM_L] = Vector3(0.46, -1.0, 0.16); p[P.FORE_L] = Vector3(0.06, -1.0, 0.5)
			p[P.ARM_R] = Vector3(0.46, -1.0, 0.16); p[P.FORE_R] = Vector3(0.06, -1.0, 0.45)
			p[P.THIGH_L] = Vector3(0.24, -1.0, 0.26); p[P.SHIN_L] = Vector3(0.12, -1.0, -0.2)
			p[P.THIGH_R] = Vector3(0.24, -1.0, 0.1); p[P.SHIN_R] = Vector3(0.12, -1.0, -0.24)
			p[P.SPINE] = Vector3(0.3, 0.0, 0.0); p[P.HEAD] = Vector3(-0.16, 0.0, 0.0); p[P.SHOULDER] = Vector3(0.14, 0.14, 0.0)
	return p


static func mix(a: PackedVector3Array, b: PackedVector3Array, t: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(a.size())
	for i in a.size():
		out[i] = a[i].lerp(b[i], t)
	return out


# --- Cada fotograma --------------------------------------------------------------------------------

func _process_modification_with_delta(delta: float) -> void:
	_clock += delta
	_update_face(delta)
	_show = move_toward(_show, _show_goal, delta / maxf(_show_fade, 0.01))
	var wanted: float = 0.0 if manner == &"" else 1.0 - action
	_weight = move_toward(_weight, wanted, delta * 5.0)
	_legs = move_toward(_legs, 1.0 if moving < 0.05 else 0.0, delta * 4.0)
	if _weight <= 0.001 and _show <= 0.001:
		return
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton == null or _bones.values().has(-1):
		return
	if _weight > 0.001:
		_update_gestures(delta)
		var base: PackedVector3Array = _alive(_pose)
		_swing_arms(skeleton, base)
		_put(skeleton, base, smoothstep(0.0, 1.0, _weight), smoothstep(0.0, 1.0, _weight * _legs))
	if _show > 0.001:
		_moves_time += delta * _moves_speed
		_showing = _move_at(_moves_time)
		var w: float = smoothstep(0.0, 1.0, _show)
		_put(skeleton, _showing, w, w)


func _go(goal: StringName) -> void:
	_from = _pose
	_goal = goal
	_goal_time = 0.0


func _update_gestures(delta: float) -> void:
	if _talk_left > 0.0:
		_talk_left -= delta
		_hold -= delta
		if _talk_left <= 0.35:
			if _goal != &"rest":
				_go(&"rest")
		elif _hold <= 0.0:
			var list: Array = TALK[_mood]
			_next = (_next + 1) % list.size()
			_go(list[_next])
			_hold = randf_range(1.3, 2.3) + (0.7 if list[_next] == &"rest" else 0.0)
	_goal_time += delta / GESTURE_FADE
	var goal: PackedVector3Array = pose(manner if _goal == &"rest" else _goal)
	if manner == &"sit" and _goal != &"rest":  # Gesticula sin levantarse.
		var seat: PackedVector3Array = pose(&"sit")
		for i: int in range(P.THIGH_L, P.SPINE + 1):
			goal[i] = seat[i]
	_pose = mix(_from, goal, smoothstep(0.0, 1.0, _goal_time))


## Nadie está quieto del todo: cambia el peso de pie, y al hablar cabecea y mueve un poco las manos.
func _alive(from: PackedVector3Array) -> PackedVector3Array:
	var p: PackedVector3Array = from.duplicate()
	var sway: float = sin(_clock * 0.55) * 0.6 + sin(_clock * 0.23 + 1.0) * 0.4
	p[P.HIPS] += Vector3(sway * 0.012, 0.0, 0.0)
	p[P.SPINE] += Vector3(sin(_clock * 0.4) * 0.008, sin(_clock * 0.31) * 0.03, -sway * 0.02)
	p[P.HEAD] += Vector3(sin(_clock * 0.7) * 0.015, sin(_clock * 0.37 + 2.0) * 0.05, sway * 0.025)
	if _talk_left > 0.0:
		var beat: float = sin(_clock * 5.2) * 0.5 + sin(_clock * 3.1 + 0.7) * 0.5
		p[P.HEAD] += Vector3(beat * 0.045, sin(_clock * 1.9) * 0.05, sin(_clock * 1.3) * 0.03)
		for i: int in [P.FORE_L, P.FORE_R]:
			p[i] += Vector3(sin(_clock * 2.3 + i) * 0.05, beat * 0.07 * maxf(p[i].z, 0.0), 0.0)
	return p


## Al caminar, cada brazo va con la pierna contraria (la de la animación).
func _swing_arms(skeleton: Skeleton3D, p: PackedVector3Array) -> void:
	if _legs > 0.99:
		return
	for side: int in 2:
		var other: StringName = &"Right" if side == 0 else &"Left"
		var hip: Vector3 = skeleton.get_bone_global_pose(_bones[StringName(other + "UpLeg")]).origin
		var knee: Vector3 = skeleton.get_bone_global_pose(_bones[StringName(other + "Leg")]).origin
		var step: float = clampf((knee - hip).normalized().z, -0.6, 0.6) * (1.0 - _legs)
		var free: float = clampf(-p[P.FORE_L + side * 2].normalized().y, 0.0, 1.0)  # Solo el que cuelga.
		p[P.ARM_L + side * 2] += Vector3(0.0, 0.0, (step - 0.1) * 0.7 * free)
		p[P.FORE_L + side * 2] += Vector3(0.0, 0.0, (maxf(step, 0.0) * 0.8 + 0.06) * free)


func _move_at(time: float) -> PackedVector3Array:
	var before: PackedVector3Array = _show_from
	var start: float = 0.0
	for key: Array in _moves:
		if time < key[0]:
			var t: float = clampf((time - start) / maxf(key[0] - start, 0.001), 0.0, 1.0)
			var ease_by: float = key[2] if key.size() > 2 else 1.0
			t = smoothstep(0.0, 1.0, t) if is_equal_approx(ease_by, 1.0) else pow(t, ease_by)
			return mix(before, key[1], t)
		before = key[1]
		start = key[0]
	return before


# --- Colocar los huesos ------------------------------------------------------------------------------

func _put(skeleton: Skeleton3D, p: PackedVector3Array, upper: float, legs: float) -> void:
	var turn := Basis.from_euler(p[P.HIPS_TURN])
	# La cadera queda a la altura justa para que el pie más bajo toque el suelo.
	if legs > 0.001:
		var low: float = INF
		var feet := Vector3.ZERO  # Los pies, respecto a la cadera: se quedan donde están aunque ella se mueva.
		for side: int in 2:
			var name: StringName = &"Left" if side == 0 else &"Right"
			var thigh: float = _rest[StringName(name + "UpLeg")].origin.distance_to(_rest[StringName(name + "Leg")].origin)
			var shin: float = _rest[StringName(name + "Leg")].origin.distance_to(_rest[StringName(name + "Foot")].origin)
			var hip: Vector3 = turn * (_rest[StringName(name + "UpLeg")].origin - _rest[&"Hips"].origin)
			var leg: Vector3 = p[P.THIGH_L + side * 2].normalized() * thigh + p[P.SHIN_L + side * 2].normalized() * shin
			low = minf(low, hip.y + leg.y)
			feet += Vector3(leg.x * (1.0 if side == 0 else -1.0), 0.0, leg.z) * 0.5
		var at: Vector3 = _rest[&"Hips"].origin
		if manner == &"heavy":
			at -= feet
		else:
			at += Vector3(p[P.HIPS].x, 0.0, p[P.HIPS].z) * _unit
		at.y = _rest[&"LeftFoot"].origin.y - low + p[P.HIPS].y * _unit
		_turn_to(skeleton, &"Hips", turn, legs)
		var hips: int = _bones[&"Hips"]
		var now: Transform3D = skeleton.get_bone_global_pose(hips)
		now.origin = now.origin.lerp(at, legs)
		skeleton.set_bone_global_pose(hips, now)
	var chest: Basis = turn * Basis.from_euler(p[P.SPINE])
	_turn_to(skeleton, &"Spine", turn * Basis.from_euler(p[P.SPINE] / 3.0), upper)
	_turn_to(skeleton, &"Spine1", turn * Basis.from_euler(p[P.SPINE] * 2.0 / 3.0), upper)
	_turn_to(skeleton, &"Spine2", chest, upper)
	var look: Basis = Basis.from_euler(p[P.HEAD])
	_turn_to(skeleton, &"Neck", chest.slerp(turn * look, 0.5).orthonormalized(), upper)
	_turn_to(skeleton, &"Head", turn * look, upper)
	for side: int in 2:
		var name: StringName = &"Left" if side == 0 else &"Right"
		var out := Vector3(1.0 if side == 0 else -1.0, 1.0, 1.0)
		var lift: float = p[P.SHOULDER][side] * out.x
		_turn_to(skeleton, StringName(name + "Shoulder"), chest * Basis(Vector3.BACK, lift), upper)
		var arm: Basis = _aim(StringName(name + "Arm"), StringName(name + "ForeArm"), chest, chest * (p[P.ARM_L + side * 2] * out))
		var fore: Basis = _aim(StringName(name + "ForeArm"), StringName(name + "Hand"), arm, chest * (p[P.FORE_L + side * 2] * out))
		var along: Vector3 = (chest * (p[P.FORE_L + side * 2] * out)).normalized()
		var twist: float = -p[P.TWIST][side] * out.x
		_turn_to(skeleton, StringName(name + "Arm"), arm, upper)
		_turn_to(skeleton, StringName(name + "ForeArm"), Basis(along, twist * 0.5) * fore, upper)
		_turn_to(skeleton, StringName(name + "Hand"), Basis(along, twist) * fore, upper)
		if legs > 0.001:
			var thigh: Basis = _aim(StringName(name + "UpLeg"), StringName(name + "Leg"), Basis(), p[P.THIGH_L + side * 2] * out)
			var shin: Basis = _aim(StringName(name + "Leg"), StringName(name + "Foot"), thigh, p[P.SHIN_L + side * 2] * out)
			_turn_to(skeleton, StringName(name + "UpLeg"), thigh, legs)
			_turn_to(skeleton, StringName(name + "Leg"), shin, legs)
			_turn_to(skeleton, StringName(name + "Foot"), Basis(Vector3.UP, 0.16 * out.x), legs)


## Giro (sobre el reposo) que lleva el hueso hacia `way`, partiendo del que ya trae su padre: así no se retuerce.
func _aim(bone: StringName, next: StringName, parent: Basis, way: Vector3) -> Basis:
	var now: Vector3 = parent * (_rest[next].origin - _rest[bone].origin).normalized()
	return Basis(Quaternion(now, way.normalized())) * parent


## Lleva un hueso a girar `turn` respecto a su reposo, en los ejes del cuerpo.
func _turn_to(skeleton: Skeleton3D, bone: StringName, turn: Basis, weight: float) -> void:
	var index: int = _bones[bone]
	var parent: int = skeleton.get_bone_parent(index)
	var under: Basis = skeleton.get_bone_global_pose(parent).basis.orthonormalized() if parent >= 0 else Basis()
	var wanted: Quaternion = (under.inverse() * (turn * _rest[bone].basis.orthonormalized())).get_rotation_quaternion()
	skeleton.set_bone_pose_rotation(index, skeleton.get_bone_pose_rotation(index).slerp(wanted, weight))


# --- La cara ------------------------------------------------------------------------------------------

func _update_face(delta: float) -> void:
	if face == null:
		return
	_blink_in -= delta
	if _blink_in <= 0.0:
		_blink_in = randf_range(2.0, 5.0)
		_blink = 1.0
	_blink = move_toward(_blink, 0.0, delta * 6.5)
	var want: Dictionary = FACES[_mood] if manner != &"" else {}
	if manner == &"heavy":  # Bram: ceño fruncido, y los dientes apretados al pegar.
		want = {&"brows_down": 0.5 + _show * 0.5, &"smile": -0.4}
	for shape: StringName in BodyMesh.SHAPES:
		var goal: float = want.get(shape, 0.0)
		match shape:
			&"relax":  # Las manos: abiertas si no empuñan nada.
				goal = _hands * (1.0 - _show)  # Al pegar, puños.
			&"blink":
				goal = sin(minf(_blink, 1.0) * PI)
			&"open":
				goal = absf(sin(_clock * 9.0) * 0.6 + sin(_clock * 14.3) * 0.4) * clampf(_talk_left * 4.0, 0.0, 1.0) * 0.9
			&"brows_up":
				goal += maxf(sin(_clock * 1.7), 0.0) * 0.5 if _talk_left > 0.0 else 0.0
		var quick: float = 30.0 if shape in [&"blink", &"open"] else 6.0
		_face[shape] = lerpf(_face.get(shape, 0.0), goal, 1.0 - exp(-quick * delta))
		face.set("blend_shapes/" + shape, _face[shape])


## Manos abiertas (1) o cerradas sobre lo que empuñan (0).
func relax_hands(amount: float) -> void:
	_hands = amount
	_face[&"relax"] = amount


func shape_value(shape: StringName) -> float:
	return _face.get(shape, 0.0)
