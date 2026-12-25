class_name FrankFur
extends RefCounted
## El cuerpo peludo de Frank. Cada parte son unas cuantas bolas fundidas en una sola forma lisa (melt), con capas de pelo
## rizado encima (frank_fur.gdshader), y los rulos de la cabeza son tirabuzones de verdad (ringlets). Todo se calcula una vez.
## Una bola: [centro, radios, color, largo del pelo (m; 0 = piel)].

const LAYERS: int = 8
## Cuánto se funden las bolas entre sí (m).
const BLEND: float = 0.013

static var _material: ShaderMaterial
static var _made: Dictionary[String, ArrayMesh] = {}


static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = load("res://scenes/companions/frank_fur.gdshader")
	return _material


## `name` identifica la parte (se hace una vez). `center`: un punto de dentro desde el que se ve toda la forma.
static func melt(name: String, balls: Array, center: Vector3, rings: int = 18, sides: int = 24, blend: float = BLEND) -> ArrayMesh:
	if _made.has(name):
		return _made[name]
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var lengths := PackedFloat32Array()
	for ring in rings + 1:
		for side in sides:
			var tilt: float = PI * ring / rings
			var angle: float = TAU * side / sides
			var way := Vector3(sin(tilt) * cos(angle), cos(tilt), sin(tilt) * sin(angle))
			var near: float = 0.0
			var far: float = 0.3
			for step in 60:  # Desde fuera hacia dentro, hasta tocar la forma.
				var gap: float = _distance(center + way * far, balls, blend)
				if gap < 0.0004:
					break
				far = maxf(far - maxf(gap * 0.7, 0.0004), near)
			var at: Vector3 = center + way * far
			points.append(at)
			const E: float = 0.0015
			var slope := Vector3(
				_distance(at + Vector3(E, 0, 0), balls, blend) - _distance(at - Vector3(E, 0, 0), balls, blend),
				_distance(at + Vector3(0, E, 0), balls, blend) - _distance(at - Vector3(0, E, 0), balls, blend),
				_distance(at + Vector3(0, 0, E), balls, blend) - _distance(at - Vector3(0, 0, E), balls, blend))
			normals.append(slope.normalized() if slope.length_squared() > 1e-12 else way)
			var color := Vector3.ZERO
			var fur: float = 0.0
			var total: float = 0.0
			for ball: Array in balls:
				var weight: float = exp(-maxf(_ellipsoid(at, ball), 0.0) * 420.0) + 1e-6
				color += Vector3(ball[2].r, ball[2].g, ball[2].b) * weight
				fur += ball[3] * weight
				total += weight
			color /= total
			colors.append(Color(color.x, color.y, color.z))
			lengths.append(fur / total)
	var faces := PackedInt32Array()
	for ring in rings:
		for side in sides:
			var a: int = ring * sides + side
			var b: int = ring * sides + (side + 1) % sides
			faces.append_array([a, b, a + sides, b, b + sides, a + sides])
	_made[name] = _grow(points, normals, colors, lengths, faces)
	return _made[name]


## Tubo peludo que pasa por `path` (la cola, un tramo): radio y color por punto.
static func tube(name: String, path: PackedVector3Array, radii: PackedFloat32Array, tones: PackedColorArray, fur: float) -> ArrayMesh:
	if _made.has(name):
		return _made[name]
	const SIDES: int = 9
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var lengths := PackedFloat32Array()
	var faces := PackedInt32Array()
	for i in path.size():
		for side in SIDES:
			var way := Vector3(cos(TAU * side / SIDES), 0.0, sin(TAU * side / SIDES))
			points.append(path[i] + way * radii[i])
			normals.append(way)
			colors.append(tones[i])
			lengths.append(fur)
			if i > 0:
				var a: int = (i - 1) * SIDES + side
				var b: int = (i - 1) * SIDES + (side + 1) % SIDES
				faces.append_array([a, b, a + SIDES, b, b + SIDES, a + SIDES])
	_made[name] = _grow(points, normals, colors, lengths, faces)
	return _made[name]


## La piel y, encima, las capas de pelo.
static func _grow(points: PackedVector3Array, normals: PackedVector3Array, colors: PackedColorArray, lengths: PackedFloat32Array, faces: PackedInt32Array) -> ArrayMesh:
	var all: Array = []
	all.resize(Mesh.ARRAY_MAX)
	var at := PackedVector3Array()
	var ways := PackedVector3Array()
	var tones := PackedColorArray()
	var roots := PackedVector2Array()
	var more := PackedVector2Array()
	var index := PackedInt32Array()
	for layer in LAYERS + 1:
		var high: float = float(layer) / LAYERS
		for i in points.size():
			# El pelo cae un poco por su peso.
			var way: Vector3 = (normals[i] + Vector3.DOWN * 0.55 * high).normalized()
			at.append(points[i] + way * lengths[i] * high)
			ways.append(normals[i])
			tones.append(Color(colors[i], high))
			roots.append(Vector2(points[i].x, points[i].y))
			more.append(Vector2(points[i].z, 1.0 if lengths[i] > 0.0012 else 0.0))
		for f in range(0, faces.size(), 3):
			if layer > 0 and lengths[faces[f]] < 0.0012 and lengths[faces[f + 1]] < 0.0012 and lengths[faces[f + 2]] < 0.0012:
				continue
			for k: int in [0, 2, 1]:  # Godot dibuja las caras en el sentido del reloj.
				index.append(layer * points.size() + faces[f + k])
	all[Mesh.ARRAY_VERTEX] = at
	all[Mesh.ARRAY_NORMAL] = ways
	all[Mesh.ARRAY_COLOR] = tones
	all[Mesh.ARRAY_TEX_UV] = roots
	all[Mesh.ARRAY_TEX_UV2] = more
	all[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all)
	mesh.surface_set_material(0, material())
	return mesh


static func _ellipsoid(at: Vector3, ball: Array) -> float:
	var p: Vector3 = at - ball[0]
	var r: Vector3 = ball[1]
	var k0: float = (p / r).length()
	var k1: float = (p / (r * r)).length()
	return k0 * (k0 - 1.0) / k1 if k1 > 0.0001 else -minf(r.x, minf(r.y, r.z))


static func _distance(at: Vector3, balls: Array, blend: float) -> float:
	var gap: float = 1.0
	for ball: Array in balls:
		var d: float = _ellipsoid(at, ball)
		var h: float = maxf(blend - absf(gap - d), 0.0) / blend
		gap = minf(gap, d) - h * h * blend * 0.25
	return gap


## Los rulos: tirabuzones que salen de la cabeza, giran y caen. `spots`: [dónde nace, hacia dónde, largo, color].
static func ringlets(spots: Array) -> ArrayMesh:
	const STEPS: int = 14
	const SIDES: int = 5
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for spot: Array in spots:
		var root: Vector3 = spot[0]
		var way: Vector3 = spot[1]
		var long: float = spot[2]
		var side: Vector3 = way.cross(Vector3(rng.randf_range(-1, 1), 0.3, rng.randf_range(-1, 1))).normalized()
		var other: Vector3 = way.cross(side)
		var spin: float = 1.0 if rng.randf() < 0.5 else -1.0
		var start: float = rng.randf() * TAU
		var turns: float = rng.randf_range(1.4, 2.0)
		var loop: float = rng.randf_range(0.0085, 0.012)
		var line := PackedVector3Array()
		for i in STEPS + 1:
			var t: float = float(i) / STEPS
			var angle: float = start + t * TAU * turns * spin
			var open: float = loop * sin(minf(t * 2.2, 1.0) * PI * 0.5) * (1.0 - 0.35 * t)
			var drop: Vector3 = Vector3.DOWN * long * 0.55 * t * t
			line.append(root + way * long * t + drop + (side * cos(angle) + other * sin(angle)) * open)
		var before := PackedVector3Array()
		for i in STEPS + 1:
			var along: Vector3 = (line[mini(i + 1, STEPS)] - line[maxi(i - 1, 0)]).normalized()
			var a: Vector3 = along.cross(Vector3(0.31, 0.9, 0.27)).normalized()
			var b: Vector3 = along.cross(a)
			var thick: float = 0.0052 * (1.0 - 0.7 * pow(float(i) / STEPS, 2.5))
			var ring := PackedVector3Array()
			for k in SIDES:
				ring.append((a * cos(TAU * k / SIDES) + b * sin(TAU * k / SIDES)) * thick)
			if i > 0:
				var tone: Color = (spot[3] as Color).darkened(0.5 * (1.0 - float(i) / STEPS))
				for k in SIDES:
					var n: int = (k + 1) % SIDES
					for corner: Array in [[before[k], line[i - 1]], [ring[k], line[i]], [ring[n], line[i]], [before[k], line[i - 1]], [ring[n], line[i]], [before[n], line[i - 1]]]:
						tool.set_normal((corner[0] as Vector3).normalized())
						tool.set_color(Color(tone, 0.0))  # Alfa 0: sin capas de pelo.
						tool.add_vertex(corner[1] + corner[0])
			before = ring
	tool.index()
	var mesh: ArrayMesh = tool.commit()
	mesh.surface_set_material(0, material())
	return mesh
