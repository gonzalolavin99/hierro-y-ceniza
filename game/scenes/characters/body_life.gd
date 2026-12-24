class_name BodyLife
extends SkeletonModifier3D
## Vida encima de las animaciones, la misma para todos: respira, gira la cabeza (y un poco el pecho) hacia quien le
## importa, y el tronco acompaña al arrancar, frenar y girar. Durante un golpe se aparta: solo queda un resto de la
## mirada, así que ni la espada ni los tiempos cambian. Solo es dibujo.

## La cabeza gira hasta aquí (rad); lo que pide por detrás de LOOK_LIMIT ya no lo mira.
const YAW_MAX: float = 1.0
const PITCH_MAX: float = 0.45
const LOOK_LIMIT: float = 2.0
const LOOK_SPEED: float = 7.0
## Parte del giro que hace el pecho; el resto, la cabeza.
const CHEST_SHARE: float = 0.25
const BREATH: float = 0.022
const BREATH_PERIOD: float = 3.6
## Inclinación por cada m/s² y tope (rad).
const LEAN: float = 0.012
const LEAN_MAX: float = 0.16
## Lo que queda de todo ello durante una acción.
const IN_ACTION: float = 0.3

## A dónde mira (en el mundo). Sin `looking`, vuelve al frente.
var look_point: Vector3
var looking: bool = false
## 0 = nada de vida (muerto); lo pone el maniquí.
var amount: float = 1.0
## Peso de la acción en curso (0 a 1).
var action: float = 0.0
var tired: float = 0.0  ## 0 a 1: respira más hondo y deprisa.

var _yaw: float = 0.0
var _pitch: float = 0.0
var _breath: float = randf() * TAU
var _lean: Vector2 = Vector2.ZERO  # x = hacia la izquierda del cuerpo, y = hacia delante.
var _velocity: Vector3 = Vector3.ZERO
var _last_at: Vector3 = Vector3.INF
var _bones: Dictionary[StringName, int] = {}


func _ready() -> void:
	for bone: StringName in [&"Spine", &"Spine1", &"Spine2", &"Neck", &"Head"]:
		_bones[bone] = get_skeleton().find_bone(Bones.name(bone))


func head_yaw() -> float:
	return _yaw


func _process_modification_with_delta(delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton == null or delta <= 0.0 or amount <= 0.0 or _bones.values().has(-1):
		return
	var world: Transform3D = skeleton.global_transform.orthonormalized()
	_follow_motion(world, delta)
	_follow_look(skeleton, world, delta)
	_breath = wrapf(_breath + delta * TAU / lerpf(BREATH_PERIOD, 1.5, tired), 0.0, TAU)
	var share: float = lerpf(1.0, IN_ACTION, action) * amount
	var air: float = sin(_breath) * BREATH * lerpf(1.0, 2.6, tired) * share
	# El cuerpo mira a +Z del esqueleto: girar sobre +X lo inclina hacia delante, y sobre −Z, hacia su izquierda (+X).
	_turn(skeleton, &"Spine", Basis.from_euler(Vector3(_lean.y * share, 0.0, -_lean.x * share)))
	_turn(skeleton, &"Spine2", Basis.from_euler(Vector3(-air, _yaw * CHEST_SHARE * share, 0.0)))
	_turn(skeleton, &"Neck", Basis.from_euler(Vector3(air * 0.7 + _pitch * 0.4 * share, _yaw * 0.3 * share, 0.0)))
	_turn(skeleton, &"Head", Basis.from_euler(Vector3((_pitch * 0.6 - _lean.y * 0.6) * share, _yaw * 0.45 * share, _lean.x * 0.7 * share)))


## Gira un hueso (y lo que cuelga de él) en los ejes del cuerpo.
func _turn(skeleton: Skeleton3D, bone: StringName, turn: Basis) -> void:
	var pose: Transform3D = skeleton.get_bone_global_pose(_bones[bone])
	pose.basis = turn * pose.basis
	skeleton.set_bone_global_pose(_bones[bone], pose)


func _follow_motion(world: Transform3D, delta: float) -> void:
	var moved: Vector3 = world.origin - _last_at if _last_at.is_finite() else Vector3.ZERO
	_last_at = world.origin
	if moved.length() > 1.0:  # Apareció en otro sitio.
		_velocity = Vector3.ZERO
		return
	moved.y = 0.0
	var before: Vector3 = _velocity
	_velocity = _velocity.lerp(moved / delta, 1.0 - exp(-9.0 * delta))
	var pull: Vector3 = world.basis.inverse() * ((_velocity - before) / delta)
	var goal := Vector2(pull.x, pull.z) * LEAN
	_lean = _lean.lerp(goal.limit_length(LEAN_MAX), 1.0 - exp(-8.0 * delta))


func _follow_look(skeleton: Skeleton3D, world: Transform3D, delta: float) -> void:
	var yaw: float = 0.0
	var pitch: float = 0.0
	if looking:
		var head: Vector3 = skeleton.get_bone_global_pose(_bones[&"Head"]).origin * skeleton.global_basis.get_scale() + Vector3.UP * 0.1
		var to: Vector3 = world.affine_inverse() * look_point - head
		var flat: float = Vector2(to.x, to.z).length()
		var angle: float = atan2(to.x, to.z)
		if flat > 0.2 and absf(angle) < LOOK_LIMIT:
			yaw = clampf(angle, -YAW_MAX, YAW_MAX)
			pitch = clampf(-atan2(to.y, flat), -PITCH_MAX, PITCH_MAX)
	var speed: float = 1.0 - exp(-LOOK_SPEED * delta)
	_yaw = lerpf(_yaw, yaw, speed)
	_pitch = lerpf(_pitch, pitch, speed)
