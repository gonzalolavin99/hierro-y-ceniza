class_name WaterRide
extends RefCounted
## El viaje de alguien a quien se lleva un canal (Canal.way_out): lo usan Kael y los enemigos en su estado Swept.

const SPEED: float = 7.0
const CLIMB: float = 3.4
## Si algo lo frena, al pasar este tiempo aparece en la orilla: nadie se queda atrapado en el agua.
const LONGEST: float = 6.0

var _path: PackedVector3Array
var _next: int = 0
var _elapsed: float = 0.0


func _init(path: PackedVector3Array) -> void:
	_path = path


## Mueve a `body` un paso. Devuelve true cuando ya está en la orilla.
func step(body: CharacterBody3D, delta: float) -> bool:
	_elapsed += delta
	if _elapsed > LONGEST:
		body.global_position = _path[_path.size() - 1]
		body.reset_physics_interpolation()
		body.velocity = Vector3.ZERO
		return true
	var gap: Vector3 = _path[_next] - body.global_position
	if gap.length() < 0.3:
		_next += 1
		if _next >= _path.size():
			body.velocity = Vector3.ZERO
			return true
		gap = _path[_next] - body.global_position
	var speed: float = SPEED if _next < 2 else CLIMB
	body.velocity = gap.normalized() * minf(speed, gap.length() / delta)
	return false
