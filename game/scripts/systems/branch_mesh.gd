class_name BranchMesh
extends RefCounted
## La falda de ramas de un pino: un cono con el borde en puntas caídas, más clara en las puntas y oscura por dentro y por
## debajo. Antes eran conos lisos y parecían de juguete.

const BOUGHS: int = 12

static var _made: Dictionary[Vector2, ArrayMesh] = {}


## Falda de radio `wide` y alto `high`, centrada en su altura (como un CylinderMesh): ramas sueltas que caen, cada una con su
## borde de sierra, sobre un corazón oscuro. La comparten todas las iguales.
static func skirt(wide: float, high: float) -> ArrayMesh:
	var key := Vector2(snappedf(wide, 0.01), snappedf(high, 0.01))
	if _made.has(key):
		return _made[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = int(wide * 971.0 + high * 313.0)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := Vector3(0.0, high * 0.5, 0.0)
	for i in 8:  # El corazón: tapa el hueco entre ramas.
		var a: Vector3 = Vector3(cos(TAU * i / 8.0), 0.0, sin(TAU * i / 8.0)) * wide * 0.5 + Vector3.DOWN * high * 0.2
		var b: Vector3 = Vector3(cos(TAU * (i + 1) / 8.0), 0.0, sin(TAU * (i + 1) / 8.0)) * wide * 0.5 + Vector3.DOWN * high * 0.2
		_face(tool, [top, b, a], [0.6, 0.45, 0.45])
	for i in BOUGHS:
		var angle: float = (i + rng.randf_range(-0.3, 0.3)) * TAU / BOUGHS
		var way := Vector3(cos(angle), 0.0, sin(angle))
		var side := Vector3(-way.z, 0.0, way.x)
		var long: float = wide * rng.randf_range(0.86, 1.12)
		var fall: float = high * rng.randf_range(0.9, 1.12)
		var spine: Array[Vector3] = []
		for t: float in [0.12, 0.42, 0.72, 1.0]:  # Baja y al final se endereza un poco.
			spine.append(way * long * t + Vector3.UP * (high * 0.42 - fall * (1.25 * t - 0.3 * t * t)))
		# Una hoja larga: estrecha en el tronco, ancha en medio, con dientes, y en punta.
		var edges: Array[Vector3] = []
		for k in 4:
			edges.append(Vector3.DOWN * high * [0.03, 0.12, 0.11, 0.0][k] + way * long * [0.0, 0.05, 0.1, 0.0][k] + side * wide * [0.07, 0.21, 0.17, 0.0][k] * rng.randf_range(0.85, 1.15))
		for k in 3:
			var shade: float = [0.62, 0.8, 0.98][k]
			var a: Vector3 = spine[k]
			var b: Vector3 = spine[k + 1]
			for hand: float in [1.0, -1.0]:
				var p: Vector3 = edges[k]
				var q: Vector3 = edges[k + 1]
				p += side * (p.dot(side) * (hand - 1.0))
				q += side * (q.dot(side) * (hand - 1.0))
				var tooth: Vector3 = (a + p + b + q) * 0.5 - side * hand * wide * 0.035
				var tris: Array = [[a, a + p, b], [a + p, tooth, b], [tooth, b + q, b]]
				for tri: Array in tris:
					if hand < 0.0:
						tri = [tri[0], tri[2], tri[1]]
					_face(tool, tri, [shade, shade * 1.06, shade * 1.1])
					_face(tool, [tri[0], tri[2], tri[1]], [0.4, 0.36, 0.42])
	tool.index()
	_made[key] = tool.commit()
	return _made[key]


static func _face(tool: SurfaceTool, points: Array, shades: Array) -> void:
	var normal: Vector3 = ((points[2] - points[0]) as Vector3).cross(points[1] - points[0]).normalized()
	for i in 3:
		tool.set_normal(normal)
		tool.set_color(Color(shades[i], shades[i], shades[i]))
		tool.add_vertex(points[i])
