class_name FrankFur
extends RefCounted
## El cuerpo peludo de Frank. Cada parte son unas cuantas bolas fundidas en una sola forma lisa (melt), con capas de pelo
## rizado encima (frank_fur.gdshader), y los rulos de la cabeza son tirabuzones de verdad (ringlets). Todo se calcula una vez.
## Una bola: [centro, radios, color, largo del pelo (m; 0 = piel)].

const LAYERS: int = 5
## Cuánto se funden las bolas entre sí (m).
const BLEND: float = 0.013

static var _material: ShaderMaterial
static var _made: Dictionary[String, ArrayMesh] = {}


static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = load("res://scenes/companions/frank_fur.gdshader")
		_material.set_shader_parameter("face", load("res://assets/faces/frank_cara.png"))
	return _material


## `name` identifica la parte (se hace una vez). `center`: un punto de dentro desde el que se ve toda la forma.
static func melt(name: String, balls: Array, center: Vector3, rings: int = 18, sides: int = 24, blend: float = BLEND, drawn: bool = false) -> ArrayMesh:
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
	_made[name] = _grow(points, normals, colors, lengths, faces, drawn)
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
static func _grow(points: PackedVector3Array, normals: PackedVector3Array, colors: PackedColorArray, lengths: PackedFloat32Array, faces: PackedInt32Array, drawn: bool = false) -> ArrayMesh:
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
			more.append(Vector2(points[i].z, 2.0 if drawn else (1.0 if lengths[i] > 0.0012 else 0.0)))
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


## Los rulos: cada uno es un mechón ancho y algo plano que sale de la cabeza, da una vuelta y pico y acaba en punta. El
## dibujo de los pelos y el brillo los pone el shader (UV = [a lo ancho, a lo largo], UV2.y = 3). `spots`: [dónde nace,
## hacia dónde, largo, color].
static func ringlets(name: String, spots: Array) -> ArrayMesh:
	if _made.has(name):
		return _made[name]
	const STEPS: int = 15
	const SIDES: int = 5
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for spot: Array in spots:
		var root: Vector3 = spot[0]
		var way: Vector3 = spot[1]
		var long: float = spot[2]
		# Gira tumbado sobre la cabeza, no de punta: así se ven los aros, como en su lámina.
		var side: Vector3 = way.cross(Vector3(rng.randf_range(-1, 1), 0.3, rng.randf_range(-1, 1))).normalized()
		var other: Vector3 = way.cross(side)
		var roll: Vector3 = (other + way * rng.randf_range(0.5, 1.1)).normalized()
		var spin: float = 1.0 if rng.randf() < 0.5 else -1.0
		var start: float = rng.randf() * TAU
		var turns: float = rng.randf_range(1.15, 1.6)
		var loop: float = rng.randf_range(0.0085, 0.0125)
		var wide: float = rng.randf_range(0.0046, 0.0062)
		var line := PackedVector3Array()
		for i in STEPS + 1:
			var t: float = float(i) / STEPS
			var angle: float = start + t * TAU * turns * spin
			var open: float = loop * sin(minf(t * 2.0, 1.0) * PI * 0.5) * (1.0 - 0.45 * t)
			line.append(root + way * long * 0.62 * t + Vector3.DOWN * long * 0.34 * t * t + (side * cos(angle) + roll * sin(angle)) * open)
		var middle: Vector3 = root + way * long * 0.3
		var rows: Array = []
		for i in STEPS + 1:
			var t: float = float(i) / STEPS
			var along: Vector3 = (line[mini(i + 1, STEPS)] - line[maxi(i - 1, 0)]).normalized()
			# Lo plano del mechón mira hacia fuera del rulo.
			var a: Vector3 = (line[i] - middle)
			a = (a - along * a.dot(along)).normalized()
			var b: Vector3 = along.cross(a)
			var thick: float = wide * (0.55 + 0.45 * sin(minf(t * 3.0, 1.0) * PI * 0.5)) * (1.0 - pow(t, 3.5) * 0.93)
			var ring: Array = []
			for k in SIDES + 1:
				var turn: float = TAU * k / SIDES
				ring.append([line[i] + (a * cos(turn) * 0.6 + b * sin(turn)) * thick, (a * cos(turn) + b * sin(turn) * 0.6).normalized(), Vector2(float(k) / SIDES, t)])
			rows.append(ring)
		var own: float = rng.randf()
		for i in STEPS:
			for k in SIDES:
				for corner: Vector2i in [Vector2i(i, k), Vector2i(i + 1, k), Vector2i(i + 1, k + 1), Vector2i(i, k), Vector2i(i + 1, k + 1), Vector2i(i, k + 1)]:
					var point: Array = rows[corner.x][corner.y]
					var tone: Color = (spot[3] as Color).darkened(0.62 * pow(1.0 - float(corner.x) / STEPS, 1.6))
					tool.set_normal(point[1])
					tool.set_color(Color(tone, 0.0))  # Alfa 0: sin capas de pelo.
					tool.set_uv(point[2])
					tool.set_uv2(Vector2(own, 3.0))
					tool.add_vertex(point[0])
	tool.index()
	var mesh: ArrayMesh = tool.commit()
	mesh.surface_set_material(0, material())
	_made[name] = mesh
	return mesh


## Mechones sueltos: tiras finas y algo onduladas que rompen el contorno (el pelaje del cuerpo y los abanicos de las orejas).
## `spots`: [dónde nace, hacia dónde, largo, color, medio ancho, cuánto cae, (cuánto ondula, hacia dónde le da la luz)].
static func locks(name: String, spots: Array) -> ArrayMesh:
	if _made.has(name):
		return _made[name]
	const STEPS: int = 5
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for spot: Array in spots:
		var way: Vector3 = (spot[1] as Vector3).normalized()
		var wide: Vector3 = way.cross(Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.4, 0.4), rng.randf_range(-1, 1))).normalized()
		var up: Vector3 = wide.cross(way).normalized()
		if spot.size() > 7 and up.dot(spot[7]) < 0.0:  # El haz del mechón, hacia fuera del cuerpo.
			wide = -wide
			up = -up
		var light: Vector3 = spot[7] if spot.size() > 7 else up
		var wave: float = rng.randf() * TAU
		var before: Array[Vector3] = []
		for i in STEPS + 1:
			var t: float = float(i) / STEPS
			var at: Vector3 = spot[0] + way * spot[2] * t + Vector3.DOWN * spot[2] * spot[5] * t * t + wide * sin(wave + t * (5.0 if spot.size() < 7 else 7.5)) * spot[2] * (0.09 if spot.size() < 7 else float(spot[6]))
			var half: float = spot[4] * (1.0 - pow(t, 1.8))
			var row: Array[Vector3] = [at - wide * half, at + up * half * 0.7, at + wide * half]
			if i > 0:
				var tone: Color = (spot[3] as Color).darkened((0.4 if spot.size() < 7 else 0.16) * (1.0 - t))
				for k in 2:
					for corner: Vector3 in [before[k], row[k], row[k + 1], before[k], row[k + 1], before[k + 1]]:
						tool.set_normal((light + wide * (0.7 if corner == row[2] or corner == before[2] else -0.3)).normalized())
						tool.set_color(Color(tone, 0.0))
						tool.add_vertex(corner)
					for corner: Vector3 in [before[k], row[k + 1], row[k], before[k], before[k + 1], row[k + 1]]:  # Por detrás.
						tool.set_normal(light)
						tool.set_color(Color(tone.darkened(0.12), 0.0))
						tool.add_vertex(corner)
			before = row
	tool.index()
	var mesh: ArrayMesh = tool.commit()
	mesh.surface_set_material(0, material())
	_made[name] = mesh
	return mesh


## Reparte `count` mechones por encima de unas bolas (las de `melt`), a favor de `flow` (hacia dónde se peina).
static func coat(name: String, balls: Array, count: int, long: float, flow: Vector3, blend: float = BLEND) -> ArrayMesh:
	if _made.has(name):
		return _made[name]
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var spots: Array = []
	for i in count * 4:
		if spots.size() >= count:
			break
		var ball: Array = balls[rng.randi() % balls.size()]
		if ball[3] < 0.008:
			continue
		var dir := Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized()
		var at: Vector3 = ball[0] + dir * ball[1]
		if _distance(at, balls, blend) < -0.0022:  # Queda dentro de otra bola.
			continue
		var out: Vector3 = (dir / (ball[1] as Vector3)).normalized()
		spots.append([at + out * float(ball[3]) * 0.55, out * 0.7 + flow,  # Nacen a medio pelaje: así se ven por encima.
			 long * rng.randf_range(0.7, 1.25), (ball[2] as Color).lightened(rng.randf_range(0.0, 0.16)).darkened(rng.randf_range(0.0, 0.24)), rng.randf_range(0.0024, 0.0038), 0.35, 0.15, out])
	return locks(name, spots)


## La bufandita: un aro de tela con pliegues, el nudo a un lado y dos puntas deshilachadas.
static func scarf() -> ArrayMesh:
	if _made.has("scarf"):
		return _made["scarf"]
	const AROUND: int = 28
	const SIDES: int = 9
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(0)
	var ring := func(i: int, k: int) -> Vector3:
		var a: float = TAU * i / AROUND
		var b: float = TAU * k / SIDES
		var thick: float = 0.0105 + 0.0016 * sin(a * 5.0 + b * 2.0) + 0.001 * sin(a * 11.0)
		var out := Vector3(sin(a), 0.0, -cos(a))
		return Vector3(sin(a) * 0.043, 0.004 * sin(a + 0.6) + 0.006 * cos(a) * -1.0, -cos(a) * 0.041) + out * cos(b) * thick * 0.85 + Vector3.UP * sin(b) * thick * 1.25
	for i in AROUND:
		for k in SIDES:
			for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0), Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				tool.set_uv(Vector2(float(i + q.x) / AROUND * 5.0, float(k + q.y) / SIDES * 1.4))
				tool.add_vertex(ring.call(i + q.x, k + q.y))
	# Nudo.
	var knot := Vector3(-0.026, -0.008, -0.047)
	for i in 8:
		for k in 5:
			for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var a: float = TAU * (i + q.x) / 8.0
				var b: float = PI * (k + q.y) / 5.0
				tool.set_uv(Vector2((i + q.x) / 8.0, (k + q.y) / 5.0))
				tool.add_vertex(knot + Vector3(cos(a) * sin(b) * 0.0125, cos(b) * 0.0135, sin(a) * sin(b) * 0.0105) * (1.0 + 0.1 * sin(a * 3.0 + b * 4.0)))
	# Puntas: tiras con el borde roto.
	for tail: Array in [[Vector3(-0.004, -1.0, -0.12), 0.046, 0.011], [Vector3(-0.42, -1.0, -0.16), 0.043, 0.0105]]:
		var way: Vector3 = (tail[0] as Vector3).normalized()
		var wide: Vector3 = way.cross(Vector3(0.1, 0.0, -1.0)).normalized()
		var front: Vector3 = wide.cross(way).normalized()
		var spot := func(row: int, col: int) -> Vector3:
			var t: float = row / 6.0
			var torn: float = [0.0, -0.006, 0.004, -0.004, 0.003][col] if row == 6 else 0.0
			var half: float = tail[2] * (0.55 + 0.45 * t)
			return knot + way * (0.006 + tail[1] * t + torn) + wide * half * (col / 2.0 - 1.0) + front * (0.003 * sin(col * 1.9 + row * 0.8) + 0.002)
		for row in 6:
			for col in 4:
				for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
					tool.set_uv(Vector2((col + q.y) / 4.0 * 0.6, (row + q.x) / 6.0))
					tool.add_vertex(spot.call(row + q.x, col + q.y))
	tool.index()
	tool.generate_normals()
	tool.generate_tangents()
	_made["scarf"] = tool.commit()
	return _made["scarf"]
