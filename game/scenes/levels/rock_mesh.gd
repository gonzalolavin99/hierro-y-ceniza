class_name RockMesh
extends RefCounted
## Rocas talladas: una bola cortada por planos al azar, con las aristas vivas y más oscura por abajo. Caben en una caja de
## 1 × 1 × 1 y hay unas pocas, que se giran y se estiran; así ninguna pared parece hecha de cajas.

enum Kind { BOULDER, SLAB, SPIRE }

const VARIANTS: int = 5
static var _made: Dictionary[int, ArrayMesh] = {}


static func pick(kind: Kind, id: int) -> ArrayMesh:
	var key: int = int(kind) * 100 + posmod(id, VARIANTS)
	if not _made.has(key):
		_made[key] = _carve(kind, key * 7 + 5)
	return _made[key]


static func _carve(kind: Kind, rock_seed: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = rock_seed
	var cuts: Array[Plane] = []
	for i in 13 if kind == Kind.BOULDER else 11:
		var way := Vector3(rng.randfn(), rng.randfn(), rng.randfn())
		match kind:
			Kind.SLAB:  # Caras casi verticales y la cima en pendiente.
				way.y *= 0.28
			Kind.SPIRE:
				way.y = absf(way.y) * 0.35 + 0.18
		cuts.append(Plane(way.normalized(), rng.randf_range(0.62, 0.95)))
	cuts.append(Plane(Vector3(rng.randf_range(-0.3, 0.3), 1.0, rng.randf_range(-0.3, 0.3)).normalized(), 0.9))
	const AROUND: int = 9
	const DOWN: int = 6
	var spots: Array[Vector3] = []
	for j in DOWN + 1:
		for i in AROUND:
			var polar: float = PI * j / DOWN
			var turn: float = TAU * (i + 0.5 * (j % 2)) / AROUND
			var way := Vector3(sin(polar) * cos(turn), cos(polar), sin(polar) * sin(turn))
			if kind != Kind.BOULDER:  # Más caja que bola.
				way /= maxf(absf(way.x), maxf(absf(way.y), absf(way.z))) * 0.55 + 0.45
			var far: float = 1.6
			for cut in cuts:
				var toward: float = cut.normal.dot(way)
				if toward > 0.05:
					far = minf(far, cut.d / toward)
			if j == 0 or j == DOWN:
				way = Vector3(0.0, way.y, 0.0)
			spots.append(way * far)
	var low := Vector3.INF
	var high := -Vector3.INF
	for p in spots:
		low = low.min(p)
		high = high.max(p)
	for i in spots.size():
		spots[i] = (spots[i] - low) / (high - low) - Vector3.ONE * 0.5
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var shades := PackedColorArray()
	var indices := PackedInt32Array()
	for j in DOWN:
		for i in AROUND:
			var a: int = j * AROUND + i
			var b: int = j * AROUND + (i + 1) % AROUND
			var c: int = a + AROUND
			var d: int = b + AROUND
			var tris: Array = [[a, b, c], [b, d, c]] if j % 2 == 0 else [[a, b, d], [a, d, c]]
			for tri: Array in tris:
				var p: Vector3 = spots[tri[0]]
				var q: Vector3 = spots[tri[1]]
				var r: Vector3 = spots[tri[2]]
				var out: Vector3 = (r - p).cross(q - p)
				if out.length() < 0.0004:
					continue
				out = out.normalized()
				if out.dot((p + q + r) / 3.0) < 0.0:
					out = -out
					var swap: Vector3 = q
					q = r
					r = swap
				var tint: float = rng.randf_range(0.86, 1.0)
				for corner: Vector3 in [p, q, r]:
					indices.append(points.size())
					points.append(corner)
					normals.append(out)
					var shade: float = tint * lerpf(0.55, 1.0, smoothstep(-0.5, 0.15, corner.y))
					shades.append(Color(shade, shade, shade))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = shades
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
