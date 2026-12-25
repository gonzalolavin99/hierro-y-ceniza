class_name BranchMesh
extends RefCounted
## La falda de ramas de un pino: un cono con el borde en puntas caídas, más clara en las puntas y oscura por dentro y por
## debajo. Antes eran conos lisos y parecían de juguete.

const TIPS: int = 9

static var _made: Dictionary[Vector2, ArrayMesh] = {}


## Falda de radio `wide` y alto `high`, centrada en su altura (como un CylinderMesh). La comparten todas las iguales.
static func skirt(wide: float, high: float) -> ArrayMesh:
	var key := Vector2(snappedf(wide, 0.01), snappedf(high, 0.01))
	if _made.has(key):
		return _made[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = int(wide * 971.0 + high * 313.0)
	var top := Vector3(0.0, high * 0.5, 0.0)
	var edge := PackedVector3Array()
	var middle := PackedVector3Array()
	for i in TIPS * 2:
		var angle: float = (i + rng.randf_range(-0.22, 0.22)) * TAU / (TIPS * 2)
		var way := Vector3(cos(angle), 0.0, sin(angle))
		var tip: bool = i % 2 == 0
		var reach: float = wide * (rng.randf_range(0.93, 1.08) if tip else rng.randf_range(0.68, 0.76))
		edge.append(way * reach + Vector3.UP * high * (rng.randf_range(-0.62, -0.52) if tip else rng.randf_range(-0.4, -0.34)))
		middle.append(way * wide * (0.46 if tip else 0.38) + Vector3.UP * high * (0.02 if tip else -0.04))
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var under := Vector3(0.0, high * -0.12, 0.0)
	for i in TIPS * 2:
		var j: int = (i + 1) % (TIPS * 2)
		var bright: float = 1.0
		_face(tool, [top, middle[j], middle[i]], [0.72, 0.86, 0.86])
		_face(tool, [middle[i], middle[j], edge[j]], [0.86, 0.86, bright])
		_face(tool, [middle[i], edge[j], edge[i]], [0.86, bright, bright])
		_face(tool, [under, edge[i], edge[j]], [0.35, 0.6, 0.6])
	tool.index()
	_made[key] = tool.commit()
	return _made[key]


static func _face(tool: SurfaceTool, points: Array, shades: Array) -> void:
	var normal: Vector3 = ((points[2] - points[0]) as Vector3).cross(points[1] - points[0]).normalized()
	for i in 3:
		tool.set_normal(normal)
		tool.set_color(Color(shades[i], shades[i], shades[i]))
		tool.add_vertex(points[i])
