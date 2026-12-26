class_name BodyActing
extends SkeletonModifier3D
## Posturas calculadas por código, sobre las animaciones descargadas: estar de pie con los brazos caídos, hablar con las
## manos y los golpes de Bram. Las animaciones que hay son de esgrima: fuera de la pelea, todos parecían empuñar algo
## (aviso del jugador). Aquí cada postura dice hacia dónde va cada hueso, así que vale para cualquier esqueleto.
##
## Una postura son 15 vectores (ver P). BLADE es hacia dónde apunta la espada (+X = su izquierda); a cero, la lleva la mano. Los brazos y las piernas se dan como direcciones (hacia fuera del cuerpo, hacia
## arriba, hacia delante), iguales para los dos lados. El cuerpo mira a +Z y su izquierda es +X.
## Va antes que el apoyo de pies y que BodyLife, que siguen funcionando encima.

enum P { ARM_L, FORE_L, ARM_R, FORE_R, THIGH_L, SHIN_L, THIGH_R, SHIN_R, SPINE, HEAD, HIPS, HIPS_TURN, TWIST, SHOULDER, BLADE }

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
## Lo que dobla la muñeca para apuntar la espada (radianes).
const WRIST: float = 0.7
const RAISED: float = 0.75
const GESTURE_FADE: float = 0.55

## Cómo está cuando no hace nada más: vacío (mandan las animaciones), &"calm", &"behind" (manos a la espalda), &"proud"
## (una mano en el cinto) o &"heavy" (Bram: encorvado, los brazos colgando).
var manner: StringName = &""
## Peso de la acción de las animaciones (golpe, arrodillarse…): mientras dura, la postura se aparta.
var action: float = 0.0
## Se mueve (en el espacio de mezcla): sin postura, las piernas son de la animación de caminar.
var moving: float = 0.0
## A cuánto anda de verdad, en m/s (negativo: hacia atrás). Con postura, anda con el paso de aquí (ver «Andar»).
var pace: float = 0.0
## Gira sobre el sitio (rad/s): da pasitos.
var turning: float = 0.0
## Hacia dónde va a volverse (radianes respecto al cuerpo): la cabeza llega antes, y el pecho a medias.
var lead: float = 0.0
var _lead: float = 0.0
## Pisadas que lleva dadas (cada una, justo cuando el talón toca el suelo): para el sonido.
var footfalls: int = 0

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
var _gentle: bool = false  # Lo que hace no es un golpe: las manos, abiertas.
var _show_fade: float = 0.12
var _showing: PackedVector3Array = _pose
var _show_from: PackedVector3Array = _pose
## La cara (malla con los gestos de BodyMesh.SHAPES) y lo que muestra ahora.
var face: MeshInstance3D
var _face: Dictionary[StringName, float] = {}
var _hands: float = 0.0
## Hacia dónde apunta la hoja en la mano derecha con el esqueleto en reposo (lo pone Mannequin); cero = no lleva espada.
var blade: Vector3 = Vector3.ZERO
## Hacia dónde tiene que apuntar ahora (en el esqueleto) y cuánto: lo que la muñeca no alcanza a doblar lo pone el agarre.
var blade_way: Vector3 = Vector3.ZERO
var blade_weight: float = 0.0
## Levanta la hoja con la muñeca, sobre la animación: el golpe que se aguanta se tiene que leer con la espada en alto.
var raised: bool = false
var _raise: float = 0.0
var _blink_in: float = 2.0
var _blink: float = 0.0
var _bones: Dictionary[StringName, int] = {}
var _rest: Dictionary[StringName, Transform3D] = {}
var _unit: float = 1.0
# Andar: dónde va del ciclo (0 = talón izquierdo al suelo; 0,5 = el derecho), cuánto pesa y la zancada de ahora.
var _cycle: float = 0.3
var _gait: float = 0.0
var _stride: float = 0.0
var _foot_pitch := Vector2.ZERO
var _toe_pitch := Vector2.ZERO
var _hip_at: Vector3
var _toes := PackedInt32Array([-1, -1])


func _ready() -> void:
	var skeleton: Skeleton3D = get_skeleton()
	for bone: StringName in Bones.NAMES:
		var index: int = skeleton.find_bone(Bones.name(bone))
		_bones[bone] = index
		if index >= 0:
			_rest[bone] = skeleton.get_bone_global_rest(index)
	for side: int in 2:
		_toes[side] = skeleton.find_bone(Bones.name(StringName(("Left" if side == 0 else "Right") + "ToeBase")))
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
	_gentle = false
	_show_from = _showing if _show > 0.05 else _pose
	_moves = moves
	_moves_time = 0.0
	_moves_speed = 1.0
	_show_goal = 1.0
	_show_fade = fade


## Toma una postura con calma y se queda en ella hasta stop_moves(): arrodillarse, por ejemplo.
func settle(name: StringName, seconds: float) -> void:
	perform([[maxf(seconds, 0.01), pose(name)]], maxf(seconds * 0.6, 0.01))
	_gentle = true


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
		Vector3(0.015, 0.0, 0.0), Vector3(0.02, 0.0, 0.0), Vector3.ZERO, Vector3.ZERO, Vector3(0.15, 0.15, 0.0), Vector3.ZERO, Vector3.ZERO]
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
		&"kneel":  # Rodilla en tierra, la mano en la otra rodilla y la cabeza baja.
			p[P.THIGH_L] = Vector3(0.14, 0.07, 1.0); p[P.SHIN_L] = Vector3(0.03, -1.0, -0.08)
			p[P.THIGH_R] = Vector3(0.1, -1.0, 0.06); p[P.SHIN_R] = Vector3(0.02, 0.16, -1.0)
			p[P.ARM_L] = Vector3(0.16, -0.85, 0.5); p[P.FORE_L] = Vector3(-0.12, -0.28, 1.0)
			p[P.ARM_R] = Vector3(0.2, -1.0, 0.04); p[P.FORE_R] = Vector3(0.02, -1.0, 0.3)
			p[P.SPINE] = Vector3(0.16, 0.0, 0.0); p[P.HEAD] = Vector3(0.42, 0.0, 0.0); p[P.TWIST] = Vector3(0.1, 0.2, 0.0)
		&"grieve":  # De rodillas, junto a la cama: las manos sobre la manta.
			p = pose(&"kneel")
			p[P.ARM_L] = Vector3(0.1, -0.8, 0.62); p[P.FORE_L] = Vector3(-0.14, -0.05, 1.0)
			p[P.ARM_R] = Vector3(0.1, -0.8, 0.62); p[P.FORE_R] = Vector3(-0.14, -0.05, 1.0)
			p[P.SPINE] = Vector3(0.3, 0.0, 0.0); p[P.HEAD] = Vector3(0.45, 0.0, 0.0)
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
	blade_weight = 0.0
	_show = move_toward(_show, _show_goal, delta / maxf(_show_fade, 0.01))
	var wanted: float = 0.0 if manner == &"" else 1.0 - action
	_weight = move_toward(_weight, wanted, delta * 5.0)
	var strolls: bool = not manner in SETTLED and absf(pace) < STROLL_TOP
	_legs = move_toward(_legs, 1.0 if moving < 0.05 or strolls else 0.0, delta * 4.0)
	_advance_gait(delta, strolls)
	_raise = move_toward(_raise, 1.0 if raised else 0.0, delta * 10.0)
	if _raise > 0.001 and _show <= 0.001:
		_raise_blade(get_skeleton())
	if _weight <= 0.001 and _show <= 0.001:
		return
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton == null or _bones.values().has(-1):
		return
	if _weight > 0.001:
		_update_gestures(delta)
		var base: PackedVector3Array = _alive(_pose)
		_swing_arms(skeleton, base)
		if _gait > 0.001:
			_walk_pose(base)
		_put(skeleton, base, smoothstep(0.0, 1.0, _weight), smoothstep(0.0, 1.0, _weight * _legs), smoothstep(0.0, 1.0, _gait))
	if _show > 0.001:
		_moves_time += delta * _moves_speed
		_showing = _move_at(_moves_time)
		var w: float = smoothstep(0.0, 1.0, _show)
		_put(skeleton, _showing, w, w * (1.0 - smoothstep(0.0, 1.0, _gait)))  # Si anda mientras tanto (empuja una puerta), las piernas andan.


## Dobla la muñeca derecha hasta que la hoja apunte hacia arriba (RAISED = lo empinada que tiene que quedar), sin pasarse.
func _raise_blade(skeleton: Skeleton3D) -> void:
	if skeleton == null or blade == Vector3.ZERO or _bones.get(&"RightHand", -1) < 0:
		return
	var bone: int = _bones[&"RightHand"]
	var now: Basis = skeleton.get_bone_global_pose(bone).basis.orthonormalized()
	var way: Vector3 = now * (_rest[&"RightHand"].basis.orthonormalized().inverse() * blade)
	var missing: float = way.angle_to(Vector3.UP) - acos(RAISED)
	var axis: Vector3 = way.cross(Vector3.UP)
	if missing <= 0.0 or axis.length() < 0.01:
		return
	var under: Basis = skeleton.get_bone_global_pose(skeleton.get_bone_parent(bone)).basis.orthonormalized()
	var wanted: Basis = Basis(axis.normalized(), minf(missing, 0.85) * smoothstep(0.0, 1.0, _raise)) * now
	skeleton.set_bone_pose_rotation(bone, (under.inverse() * wanted).get_rotation_quaternion())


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
	p[P.HEAD] += Vector3(0.0, clampf(_lead * 0.6, -0.75, 0.75), 0.0)
	p[P.SPINE] += Vector3(0.0, clampf(_lead * 0.22, -0.3, 0.3), 0.0)
	p[P.HEAD] += Vector3(sin(_clock * 0.7) * 0.015, sin(_clock * 0.37 + 2.0) * 0.05, sway * 0.025)
	if manner in PLANTED:
		_stand(p, sway)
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


# --- El peso ----------------------------------------------------------------------------------------------
# Nadie espera de pie como un poste: el peso va a una pierna, esa cadera sube, los hombros lo compensan al revés y la
# otra rodilla afloja, con el pie algo adelantado. Los pies se quedan clavados aunque el cuerpo se balancee.

const PLANTED: Array[StringName] = [&"calm", &"plain", &"behind", &"proud", &"guard", &"table", &"table_far", &"tie", &"offer"]
## Cómo se planta cada uno. weight: a qué pierna (1 izquierda, −1 derecha) y cuánto; wide: lo que abre los pies (m);
## arms: lo que separa los brazos del cuerpo; bend: los codos; turn: hacia dónde encara los hombros.
const BEARINGS: Dictionary[StringName, Dictionary] = {
	&"kael": {"weight": -0.85, "wide": 0.015, "bend": 0.08, "turn": 0.07},
	&"regent": {"weight": 0.3, "wide": -0.02, "bend": 0.12},
	&"aren": {"weight": -0.45, "wide": 0.045, "arms": 0.08, "bend": 0.1, "turn": -0.05},
	&"varga": {"weight": 0.9, "wide": 0.05, "arms": 0.07, "turn": -0.1},
	&"bram": {"weight": 0.5, "wide": 0.07, "arms": 0.16, "bend": 0.12},
	&"ilse": {"weight": 1.0, "wide": 0.0, "bend": 0.1, "turn": 0.12},
	&"orme": {"weight": -0.5, "wide": 0.03, "arms": 0.08, "bend": 0.16},
	&"dov": {"weight": 0.7, "wide": 0.04, "arms": 0.07, "bend": 0.06, "turn": 0.06},
	&"lira": {"weight": -0.7, "wide": -0.025, "bend": 0.14, "turn": -0.06},
	&"old_kael": {"weight": 0.6, "wide": 0.0, "bend": 0.16, "turn": 0.05},
}
var bearing: Dictionary = {"weight": 0.6}


func _stand(p: PackedVector3Array, sway: float) -> void:
	var weight: float = float(bearing.get("weight", 0.6)) + sway * 0.12
	var wide: float = bearing.get("wide", 0.0)
	var hangs := Vector2(clampf(-p[P.FORE_L].normalized().y, 0.0, 1.0), clampf(-p[P.FORE_R].normalized().y, 0.0, 1.0))
	p[P.HIPS] = Vector3(0.036 * weight, 0.0, 0.0)
	p[P.HIPS_TURN] += Vector3(0.0, 0.05 * weight, 0.055 * weight)
	p[P.SPINE] += Vector3(0.0, float(bearing.get("turn", 0.0)), -0.09 * weight)
	p[P.HEAD] += Vector3(0.0, 0.0, 0.03 * weight)
	for side: int in 2:
		var out: float = 1.0 if side == 0 else -1.0
		var free: float = hangs[side]
		p[P.ARM_L + side * 2] += Vector3(float(bearing.get("arms", 0.0)) + 0.03 * weight * out, 0.0, 0.03 * weight * out - 0.02) * free
		p[P.FORE_L + side * 2] += Vector3(0.0, 0.0, float(bearing.get("bend", 0.06)) - 0.05 * weight * out) * free
	var turn := Basis.from_euler(p[P.HIPS_TURN])
	var center: Vector3 = _rest[&"Hips"].origin + Vector3(p[P.HIPS].x, 0.0, 0.0) * _unit
	var feet: Array[Vector3] = []
	var hips: Array[Vector3] = []
	center.y -= 0.004 * _unit
	for side: int in 2:
		var name: String = "Left" if side == 0 else "Right"
		var out: float = 1.0 if side == 0 else -1.0
		var idle: float = maxf(-weight * out, 0.0)  # Cuánto descansa esta pierna.
		var at: Vector3 = _rest[StringName(name + "Foot")].origin
		feet.append(at + Vector3(out * (wide + 0.03 * idle), 0.0, 0.075 * idle - 0.02) * _unit)
		hips.append(turn * (_rest[StringName(name + "UpLeg")].origin - _rest[&"Hips"].origin))
		var flat := Vector2(feet[side].x - center.x - hips[side].x, feet[side].z - center.z - hips[side].z).length()
		center.y = minf(center.y, at.y + sqrt(maxf(pow(_leg_length() * 0.9985, 2.0) - flat * flat, 0.01)) - hips[side].y)
	for side: int in 2:
		var bones: PackedVector3Array = _solve_leg(side, center + hips[side], feet[side], 0.16)
		var out := Vector3(1.0 if side == 0 else -1.0, 1.0, 1.0)
		p[P.THIGH_L + side * 2] = bones[0] * out
		p[P.SHIN_L + side * 2] = bones[1] * out


## Hacia dónde van el muslo y la espinilla para que el tobillo llegue a `foot`, con la rodilla delante (y `open` hacia fuera).
func _solve_leg(side: int, hip: Vector3, foot: Vector3, open: float) -> PackedVector3Array:
	var name: String = "Left" if side == 0 else "Right"
	var thigh: float = _rest[StringName(name + "UpLeg")].origin.distance_to(_rest[StringName(name + "Leg")].origin)
	var shin: float = _rest[StringName(name + "Leg")].origin.distance_to(_rest[StringName(name + "Foot")].origin)
	var way: Vector3 = foot - hip
	var far: float = clampf(way.length(), absf(thigh - shin) + 0.01, (thigh + shin) * 0.999)
	way = way.normalized()
	var bend: float = acos(clampf((thigh * thigh + far * far - shin * shin) / (2.0 * thigh * far), -1.0, 1.0))
	var ahead := Vector3(open * (1.0 if side == 0 else -1.0), 0.0, 1.0)
	ahead = (ahead - way * ahead.dot(way)).normalized()
	var upper: Vector3 = way * cos(bend) + ahead * sin(bend)
	return [upper, (way * far - upper * thigh).normalized()]


# --- Andar ------------------------------------------------------------------------------------------------
# Las animaciones de caminar son de esgrima (y no van en el repositorio). Fuera de la pelea se anda con este paso,
# calculado: el talón entra primero, el pie se queda clavado en el suelo mientras el cuerpo pasa por encima, el talón
# despega con los dedos aún apoyados y la rodilla se dobla para pasar la pierna. La cadera sube, baja y gira con cada
# paso, el pecho gira al revés y los brazos van con la pierna contraria.

## Más deprisa que esto (m/s) ya se corre: manda la animación.
const STROLL_TOP: float = 2.3
## Parte del ciclo que cada pie pasa en el suelo (más de la mitad: hay un momento con los dos).
const STANCE: float = 0.62
## Con estas posturas no se anda con este paso: sin postura (la pelea), Bram o sentado.
const SETTLED: Array[StringName] = [&"", &"heavy", &"sit", &"bowl", &"sip", &"peel", &"peel_out"]


func _advance_gait(delta: float, strolls: bool) -> void:
	_lead = lerpf(_lead, lead, 1.0 - exp(-7.0 * delta))
	var steps: bool = strolls and (absf(pace) > 0.03 or absf(turning) > 0.25)
	if steps and _gait <= 0.0:
		_hip_at = Vector3.ZERO
		_cycle = 0.3 if randf() < 0.5 else 0.8  # Arranca con una pierna, la que toque.
	_gait = move_toward(_gait, 1.0 if steps else 0.0, delta * (4.5 if steps else 3.0))
	if _gait <= 0.0:
		return
	var leg: float = _leg_length()
	var speed: float = pace / maxf(get_skeleton().global_basis.get_scale().y, 0.001)
	var fast: float = absf(speed) / leg  # En piernas por segundo: a un niño le toca dar más pasos.
	_stride = leg * clampf(minf(0.6 + 0.65 * fast, 0.35 + 1.2 * fast), 0.0, 1.95)
	var before: float = _cycle
	if steps:
		var rate: float = speed / _stride if absf(pace) > 0.03 else 0.0
		if absf(turning) > 0.25:
			rate = signf(rate + 0.0001) * maxf(absf(rate), 0.95)
			if absf(pace) <= 0.03:
				_stride = 0.0
		_cycle += rate * delta
	if floori(before * 2.0) != floori(_cycle * 2.0):
		footfalls += 1
	_cycle = fposmod(_cycle, 1.0)


func _leg_length() -> float:
	return _rest[&"LeftUpLeg"].origin.distance_to(_rest[&"LeftLeg"].origin) + _rest[&"LeftLeg"].origin.distance_to(_rest[&"LeftFoot"].origin)


## Un pie, respecto a donde se apoya de pie: [adelante (+Z) y altura del tobillo, giro del pie, giro de los dedos].
func _foot_at(u: float, reach: float) -> Array:
	var ankle: float = _rest[&"LeftFoot"].origin.y
	var ball := Vector2(0.115 * _unit, -ankle)  # (adelante, arriba) desde el tobillo.
	var heel := Vector2(-0.05 * _unit, -ankle)
	var force: float = clampf(reach / (0.4 * _unit), 0.0, 1.0)
	if u < STANCE:
		var t: float = u / STANCE
		var flat := Vector2(lerpf(reach, -reach, t), 0.0)
		var land: float = -0.34 * force * (1.0 - smoothstep(0.0, 0.17, t))
		if land < 0.0:
			return [flat + heel - heel.rotated(-land), land, 0.0]
		var push: float = 0.85 * force * pow(smoothstep(0.5, 1.05, t), 1.4)
		return [flat + ball - ball.rotated(-push), push, -push * 0.9]
	var w: float = (u - STANCE) / (1.0 - STANCE)
	var off: Array = _foot_at(STANCE - 0.0001, reach)
	var on: Array = _foot_at(0.0, reach)
	var at: Vector2 = (off[0] as Vector2).lerp(on[0], smoothstep(-0.12, 1.0, w) * 1.0)
	at.y += (0.045 + 0.05 * force) * _unit * sin(PI * pow(w, 0.8))
	var pitch: float = lerpf(off[1], -0.12 * force, smoothstep(0.0, 0.55, w)) if w < 0.55 else lerpf(-0.12 * force, on[1], smoothstep(0.55, 1.0, w))
	return [at, pitch, float(off[2]) * (1.0 - smoothstep(0.0, 0.35, w))]


## Pone en `p` el momento del paso en que va.
func _walk_pose(p: PackedVector3Array) -> void:
	var g: float = smoothstep(0.0, 1.0, _gait)
	var reach: float = _stride * STANCE * 0.5
	var force: float = clampf(reach / (0.4 * _unit), 0.0, 1.15)
	var beat: float = cos(TAU * _cycle)  # 1 = la izquierda delante; -1 = la derecha.
	var over: float = sin(TAU * (_cycle + 0.02))  # 1 = el peso, en la izquierda.
	p[P.HIPS_TURN] = p[P.HIPS_TURN].lerp(Vector3(0.03 * force, -0.1 * beat * force, 0.045 * over), g)
	p[P.SPINE] += Vector3(0.025 * force, 0.19 * beat * force, -0.06 * over) * g
	p[P.HEAD] += Vector3(-0.03 * force, 0.1 * beat * force * 0.5, 0.0) * g
	var turn := Basis.from_euler(p[P.HIPS_TURN])
	var center: Vector3 = _rest[&"Hips"].origin + Vector3(0.022 * over * _unit, 0.0, 0.01 * _unit)
	# La cadera, a la altura que dejan las piernas apoyadas: sube al pasar por encima del pie y baja a medio paso.
	var feet: Array[Vector3] = []
	var high: float = _rest[&"Hips"].origin.y - 0.012 * _unit
	for side: int in 2:
		var name: String = "Left" if side == 0 else "Right"
		var foot: Array = _foot_at(fposmod(_cycle + side * 0.5, 1.0), reach)
		_foot_pitch[side] = foot[1]
		_toe_pitch[side] = foot[2]
		var at: Vector2 = foot[0]
		var ankle: Vector3 = _rest[StringName(name + "Foot")].origin
		feet.append(Vector3(ankle.x * lerpf(1.0, 0.72, force), ankle.y + at.y, _rest[StringName(name + "UpLeg")].origin.z + at.x))
		var hip: Vector3 = center + turn * (_rest[StringName(name + "UpLeg")].origin - _rest[&"Hips"].origin)
		var wide: float = Vector2(feet[side].x - hip.x, feet[side].z - hip.z).length()
		var long: float = _leg_length() * 0.988
		if fposmod(_cycle + side * 0.5, 1.0) < STANCE:
			high = minf(high, feet[side].y + sqrt(maxf(long * long - wide * wide, 0.01)) - (hip.y - center.y))
	center.y = high if _hip_at == Vector3.ZERO else lerpf(_hip_at.y, high, 0.5)
	_hip_at = center
	for side: int in 2:
		var name: String = "Left" if side == 0 else "Right"
		var out := Vector3(1.0 if side == 0 else -1.0, 1.0, 1.0)
		var hip: Vector3 = center + turn * (_rest[StringName(name + "UpLeg")].origin - _rest[&"Hips"].origin)
		var bones: PackedVector3Array = _solve_leg(side, hip, feet[side], 0.1)
		var upper: Vector3 = bones[0]
		var lower: Vector3 = bones[1]
		p[P.THIGH_L + side * 2] = p[P.THIGH_L + side * 2].normalized().lerp(upper * out, g)
		p[P.SHIN_L + side * 2] = p[P.SHIN_L + side * 2].normalized().lerp(lower * out, g)
		# El brazo: atrás cuando su pierna va delante. Solo el que cuelga.
		var free: float = clampf(-p[P.FORE_L + side * 2].normalized().y, 0.0, 1.0) * g
		var swing: float = -cos(TAU * (_cycle + side * 0.5) - 0.25) * force
		p[P.ARM_L + side * 2] += Vector3(0.02, 0.0, swing * 0.36 - 0.05) * free
		p[P.FORE_L + side * 2] += Vector3(-0.05 * maxf(swing, 0.0), 0.0, 0.1 + swing * 0.36 + maxf(swing, 0.0) * 0.22) * free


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

func _put(skeleton: Skeleton3D, p: PackedVector3Array, upper: float, legs: float, gait: float = 0.0) -> void:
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
			var knee: float = hip.y + p[P.THIGH_L + side * 2].normalized().y * thigh  # De rodillas, lo que toca es la rodilla.
			low = minf(low, knee + _rest[&"LeftFoot"].origin.y - 0.065 * _unit)
			feet += Vector3(leg.x * (1.0 if side == 0 else -1.0), 0.0, leg.z) * 0.5
		var at: Vector3 = _rest[&"Hips"].origin
		if manner == &"heavy":
			at -= feet
		else:
			at += Vector3(p[P.HIPS].x, 0.0, p[P.HIPS].z) * _unit
		at.y = _rest[&"LeftFoot"].origin.y - low + p[P.HIPS].y * _unit
		at = at.lerp(_hip_at, gait)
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
		var bend := Basis()
		var aims: float = clampf(p[P.BLADE].length() * 1.5, 0.0, 1.0) if side == 1 and blade != Vector3.ZERO else 0.0
		if aims > 0.0:
			blade_way = p[P.BLADE].normalized()
			blade_weight = aims * upper
			var now: Vector3 = fore * blade
			var flat: Vector3 = blade_way - along * blade_way.dot(along)
			if flat.length() > 0.12:  # Primero gira el antebrazo; lo que falte, la muñeca.
				twist = lerpf(twist, (now - along * now.dot(along)).signed_angle_to(flat, along), aims)
			now = Basis(along, twist) * now
			var axis: Vector3 = now.cross(blade_way)
			if axis.length() > 0.01:
				bend = Basis(axis.normalized(), minf(now.angle_to(blade_way), WRIST) * aims)
		_turn_to(skeleton, StringName(name + "ForeArm"), Basis(along, twist * 0.5) * fore, upper)
		_turn_to(skeleton, StringName(name + "Hand"), bend * Basis(along, twist) * fore, upper)
		if legs > 0.001:
			var thigh: Basis = _aim(StringName(name + "UpLeg"), StringName(name + "Leg"), Basis(), p[P.THIGH_L + side * 2] * out)
			var shin: Basis = _aim(StringName(name + "Leg"), StringName(name + "Foot"), thigh, p[P.SHIN_L + side * 2] * out)
			_turn_to(skeleton, StringName(name + "UpLeg"), thigh, legs)
			_turn_to(skeleton, StringName(name + "Leg"), shin, legs)
			# Con la espinilla en el suelo (de rodillas), el pie se apoya en los dedos.
			var tucked: float = 1.2 * smoothstep(0.9, 0.985, -p[P.SHIN_L + side * 2].normalized().z) * (1.0 - gait)
			_turn_to(skeleton, StringName(name + "Foot"), Basis(Vector3.UP, 0.16 * out.x) * Basis(Vector3.RIGHT, _foot_pitch[side] * gait + tucked), legs)
			if gait > 0.001 and _toes[side] >= 0:  # Al despegar el talón, los dedos siguen en el suelo.
				var toe: int = _toes[side]
				var bent := Quaternion(Vector3.RIGHT, _toe_pitch[side] * gait * legs)
				var still: Quaternion = skeleton.get_bone_rest(toe).basis.get_rotation_quaternion()
				var axis: Quaternion = (skeleton.get_bone_global_rest(skeleton.get_bone_parent(toe)).basis.orthonormalized()).get_rotation_quaternion()
				skeleton.set_bone_pose_rotation(toe, axis.inverse() * bent * axis * still)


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
				goal = _hands * (1.0 if _gentle else 1.0 - _show)  # Al pegar, puños.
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
