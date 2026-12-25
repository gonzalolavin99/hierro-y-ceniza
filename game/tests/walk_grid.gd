class_name WalkGrid
extends RefCounted
## Para las pruebas de los niveles: por dónde se puede ir a pie. Una rejilla de 1 m sobre la colisión del escenario:
## escalones de hasta 0,7 m, bajadas de hasta 1,5 m, sin muros en medio y con sitio para el cuerpo de Kael. Todo se da sobre
## el plano del nivel; el Relieve (si hay) lo lleva a su sitio en el mundo.

const CELL: float = 1.0
const STEP: float = 0.7

var _space: PhysicsDirectSpaceState3D
var _probe := SphereShape3D.new()
var _steps: Dictionary = {}
var _min: Vector2
var _max: Vector2


func _init(space: PhysicsDirectSpaceState3D, from: Vector2, to: Vector2) -> void:
	_space = space
	_min = from
	_max = to
	_probe.radius = 0.35


## Sitios a los que se llega a pie desde `from`. Clave: Vector3i(celda x, altura redondeada, celda z), así
## una rampa y el suelo de debajo son sitios distintos. Valor: la altura del suelo.
func walk(from: Vector3) -> Dictionary:
	var start := Vector3i(roundi(from.x / CELL), roundi(from.y), roundi(from.z / CELL))
	var seen: Dictionary = {start: from.y}
	_steps = {start: 0}
	var queue: Array[Vector3i] = [start]
	while not queue.is_empty():
		var cell: Vector3i = queue.pop_front()
		var h: float = seen[cell]
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var x: int = cell.x + d.x
			var z: int = cell.z + d.y
			if x * CELL < _min.x or x * CELL > _max.x or z * CELL < _min.y or z * CELL > _max.y:
				continue
			var floor_y: float = _floor_at(Vector3(x * CELL, h, z * CELL))
			if is_nan(floor_y):
				continue
			var next := Vector3i(x, roundi(floor_y), z)
			if seen.has(next):
				continue
			var at := Vector3(x * CELL, floor_y, z * CELL)
			if blocked(Vector3(cell.x * CELL, h + 1.0, cell.z * CELL), at + Vector3.UP * 1.0) or _crowded(at):
				continue
			seen[next] = floor_y
			_steps[next] = int(_steps[cell]) + 1
			queue.append(next)
	return seen


## Pasos de 1 m (por la rejilla) desde el origen de la última búsqueda hasta `at` (-1 si no se llega).
## La rejilla solo va en cruz: algo más largo que el camino real (la cuenta es prudente).
func steps_to(at: Vector3) -> int:
	var best: int = -1
	for key in _steps:
		var k: Vector3i = key
		if absi(k.x - roundi(at.x / CELL)) <= 1 and absi(k.z - roundi(at.z / CELL)) <= 1 and absf(float(k.y) - at.y) < 1.5:
			if best < 0 or int(_steps[key]) < best:
				best = int(_steps[key])
	return best


## Suelo bajo `at` entre un escalón por encima y una caída de 1,5 m (NAN si no hay).
func _floor_at(point: Vector3) -> float:
	# 1 cm fuera de la rejilla: un rayo justo en la arista de un bloque puede dar de canto y parecer una pared.
	var at: Vector3 = point + Vector3(0.011, 0.0, 0.013)
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * (STEP + 0.05), at + Vector3.DOWN * 1.5, 1)
	query.from = Relief.to_world(query.from)
	query.to = Relief.to_world(query.to)
	var hit: Dictionary = _space.intersect_ray(query)
	if hit.is_empty() or (hit["normal"] as Vector3).y < 0.7:
		return NAN
	return Relief.to_plan(hit["position"]).y


func blocked(a: Vector3, b: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(Relief.to_world(a), Relief.to_world(b), 1)
	return not _space.intersect_ray(query).is_empty()


## ¿Choca un cuerpo del tamaño de Kael (a la altura del pecho y de la cabeza)?
func _crowded(at: Vector3) -> bool:
	for y in [0.9, 1.6]:
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = _probe
		query.transform = Transform3D(Basis(), Relief.to_world(at) + Vector3.UP * y)
		query.collision_mask = 1
		if not _space.intersect_shape(query, 1).is_empty():
			return true
	return false


static func reached(reach: Dictionary, at: Vector3) -> bool:
	for key in reach:
		var k: Vector3i = key
		if absi(k.x - roundi(at.x / CELL)) <= 1 and absi(k.z - roundi(at.z / CELL)) <= 1 and absf(float(reach[key]) - at.y) < 1.0:
			return true
	return false
