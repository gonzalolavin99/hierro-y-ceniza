class_name Footsteps
extends Node
## Pisadas de quien camina (hijo de un CharacterBody3D): una cada zancada, más larga y fuerte cuanto más rápido va,
## y otra al caer al suelo. Suenan distinto en tierra, piedra o madera: lo dice la forma que pisa, en su dato
## SURFACE (tierra si no dice nada). Agachado apenas se oyen, como dice el sigilo.

const SURFACE: StringName = &"surface"
const SOUNDS: Dictionary[StringName, StringName] = {&"earth": &"step_earth", &"stone": &"step_stone", &"wood": &"step_wood", &"grass": &"step_grass", &"snow": &"step_snow", &"water": &"step_water"}
## Zancada (m) al andar despacio y al correr a tope, y esas velocidades (m/s).
const STRIDE: Vector2 = Vector2(0.65, 1.75)
const SPEEDS: Vector2 = Vector2(1.0, 8.0)
const MIN_SPEED: float = 0.6
## Por debajo de esta velocidad baja el volumen (dB que pierde al ir muy despacio).
const SLOW_DB: float = -9.0
const CROUCH_DB: float = -12.0
## Caída (m/s) desde la que suena el aterrizaje.
const LANDING: float = 3.0
## Velocidad (m/s) desde la que cada zancada levanta algo de polvo (solo Kael, a la carrera).
const DUST_SPEED: float = 6.5

## Lo que un nivel sabe de su suelo de tierra (el bosque: hierba fuera del sendero): recibe la posición y devuelve la
## superficie. Vacío = tierra.
static var refine: Callable = Callable()

## Volumen extra (dB) y a cuántos metros de la cámara deja de sonar (no gasta reproductores). 0 = siempre.
var volume: float = 0.0
var hearing: float = 0.0
## ¿Lleva hierro encima? Cada paso lo mueve: se oye venir a un soldado, y por eso un cazador no lo lleva.
var armored: bool = false
## Lleva cosas colgadas del cinto (Kael): al correr se oyen, un paso sí y otro no.
var loaded: bool = false
var count: int = 0
var scuffs: int = 0
var last_surface: StringName = &""

var _body: CharacterBody3D
var _walked: float = 0.0
var _fall: float = 0.0
var _was_on_floor: bool = true


func _ready() -> void:
	_body = get_parent() as CharacterBody3D


func _physics_process(delta: float) -> void:
	var grounded: bool = _body.is_on_floor()
	if grounded and not _was_on_floor and _fall > LANDING:
		_step(3.0)
		CombatFX.scuff(_body.global_position, last_surface, 7)
		scuffs += 1
		_walked = 0.0
	_was_on_floor = grounded
	_fall = 0.0 if grounded else maxf(-_body.velocity.y, _fall)
	var speed: float = Vector2(_body.velocity.x, _body.velocity.z).length()
	if not grounded or speed < MIN_SPEED:
		_walked = 0.0
		return
	var pace: float = clampf(inverse_lerp(SPEEDS.x, SPEEDS.y, speed), 0.0, 1.0)
	_walked += speed * delta
	if _walked >= lerpf(STRIDE.x, STRIDE.y, pace):
		_walked = 0.0
		_step(lerpf(SLOW_DB, 0.0, minf(pace * 2.0, 1.0)))
		if speed >= DUST_SPEED and _body is Player:
			CombatFX.scuff(_body.global_position, last_surface)
			scuffs += 1


func _step(db: float) -> void:
	var camera: Camera3D = _body.get_viewport().get_camera_3d()
	if hearing > 0.0 and camera and camera.global_position.distance_to(_body.global_position) > hearing:
		return
	if _body is Player and (_body as Player).crouching:
		db += CROUCH_DB
	last_surface = surface_under()
	count += 1
	Sfx.play(SOUNDS.get(last_surface, &"step_earth"), _body.global_position, db + volume)
	if armored:
		Sfx.play(&"armor", _body.global_position + Vector3.UP, db + volume, 0.12)
	if loaded and db > SLOW_DB * 0.4 and count % 2 == 0:
		Sfx.play(&"gear", _body.global_position + Vector3.UP, db + volume - 7.0, 0.12)


## Qué pisa ahora.
func surface_under() -> StringName:
	var at: Vector3 = _body.global_position
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.4, at + Vector3.DOWN * 0.6, 1, [_body.get_rid()])
	var hit: Dictionary = _body.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or not hit["collider"] is CollisionObject3D:
		return &"earth"
	var ground := hit["collider"] as CollisionObject3D
	var shape: Object = ground.shape_owner_get_owner(ground.shape_find_owner(hit["shape"]))
	var surface: StringName = shape.get_meta(SURFACE, &"earth") if shape else &"earth"
	if Canal.is_bed(at):
		return &"water"
	return refine.call(at) if surface == &"earth" and refine.is_valid() else surface
