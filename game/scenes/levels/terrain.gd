class_name Terrain
extends RefCounted
## El suelo y las montañas de un nivel (docs/21): dentro de las «salas» (por donde se anda), la tierra ondulada del Relieve;
## fuera, paredes de roca con repisas que suben hasta las cumbres, o el vacío donde el nivel lo diga. Lo de cerca es fino y
## choca; lo lejano, tosco y solo de vista. El nivel rellena los datos y llama a `build`.

const CELL: float = 2.0
const CHUNK: int = 16
const NEAR: float = 15.0  ## Metros fuera de las salas que llega la malla fina.
const SOLID: float = 5.0  ## …y los que chocan.
const FAR_CELL: float = 6.0

var relief: Relief
## Por donde se anda, sobre el plano.
var rooms: Array[Rect2] = []
## Lo que abarca la malla fina, y cuánto más allá llegan las montañas.
var area := Rect2()
var reach: float = 170.0
## Alto de la pared de roca al borde del camino, y lo empinado que sigue el monte.
var wall: float = 7.0
var climb: float = 0.9
## (x, z) → altura del plano ahí (0 si no se dice).
var base: Callable = Callable()
## (x, z) → 1 monte, −1 barranco; lo de en medio, laderas suaves.
var side: Callable = Callable()
## (x, z) → Color(camino, hierba, nieve, humedad).
var paint: Callable = Callable()
var colors: Dictionary = {}
## A qué suena al pisarlo.
var surface: StringName = &"earth"
## Hondo de los barrancos, y lo a pico que caen.
## Desde qué altura (en el mundo) hay nieve en las laderas.
var snow_line: float = 66.0
var abyss: float = 40.0
var plunge: float = 1.0

var _crags := FastNoiseLite.new()
var _broad := FastNoiseLite.new()
var _ridges := FastNoiseLite.new()
var _nx: int
var _nz: int
var _heights := PackedFloat32Array()
var _far := PackedVector3Array()
var _far_from := Vector2.ZERO
var _far_nx: int = 0
var _outs := PackedFloat32Array()


func _init(noise_seed: int = 3) -> void:
	_crags.seed = noise_seed
	_crags.frequency = 1.0 / 13.0
	_crags.fractal_octaves = 3
	_broad.seed = noise_seed + 1
	_broad.frequency = 1.0 / 62.0
	_broad.fractal_octaves = 3
	_ridges.seed = noise_seed + 2
	_ridges.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_ridges.frequency = 1.0 / 46.0
	_ridges.fractal_type = FastNoiseLite.FRACTAL_FBM
	_ridges.fractal_octaves = 2


## Metros hasta la sala más cercana (0 dentro).
func outside(x: float, z: float) -> float:
	var best: float = INF
	for room in rooms:
		var dx: float = maxf(maxf(room.position.x - x, x - room.end.x), 0.0)
		var dz: float = maxf(maxf(room.position.y - z, z - room.end.y), 0.0)
		if dx == 0.0 and dz == 0.0:
			return 0.0
		best = minf(best, dx * dx + dz * dz)
	return sqrt(best)


## Altura del suelo en el mundo, sobre el punto (x, z) del plano.
func height(x: float, z: float, out: float = -1.0, fine: float = 1.0) -> float:
	var h: float = relief.lift(x, z) + (base.call(x, z) if base.is_valid() else 0.0)
	var d: float = out if out >= 0.0 else outside(x, z)
	if d <= 0.0:
		return h
	var way: float = side.call(x, z) if side.is_valid() else 1.0
	var crag: float = _crags.get_noise_2d(x, z) * fine
	var broad: float = _broad.get_noise_2d(x, z)
	if way < 0.0:
		var drop: float = (smoothstep(0.0, 6.0, d) * 9.0 + maxf(d - 3.0, 0.0) * 0.9) * plunge + crag * minf(d, 6.0)
		h -= minf(drop, abyss) * -way
		h += minf(maxf(d - 62.0, 0.0), 90.0) * 0.55 * (1.0 + broad) + absf(broad) * minf(maxf(d - 55.0, 0.0), 30.0) + crag * minf(maxf(d - 55.0, 0.0) * 0.4, 14.0)  # Al otro lado del valle, otra vez monte.
		return h
	var up: float = smoothstep(0.0, 2.8, d + crag * 1.2) * wall * (1.0 + 0.45 * crag)
	# El monte de cerca sube a pico y luego se tiende: por encima asoman las cumbres lejanas (MountainRing).
	var slope: float = minf(maxf(d - 2.0, 0.0), 38.0) * climb * (1.0 + 0.9 * broad) - minf(maxf(d - 46.0, 0.0), 110.0) * 0.5
	# Lomos y barrancas que bajan por la ladera.
	var ridge: float = 1.0 - absf(_ridges.get_noise_2d(x, z)) * 2.0
	up += slope * lerpf(1.0, 0.62 + 0.75 * ridge * ridge, smoothstep(6.0, 34.0, d) * smoothstep(95.0, 55.0, d))
	up += absf(broad) * minf(d * 0.9, 40.0) * smoothstep(120.0, 60.0, d) + crag * minf(d * 0.4, 9.0)
	# Repisas: la roca sube a escalones.
	var step: float = 3.4
	var k: float = up / step + broad * 1.5
	var ledge: float = (floorf(k) + smoothstep(0.25, 0.95, k - floorf(k)) - broad * 1.5) * step
	up = lerpf(up, ledge, 0.7 * fine * smoothstep(1.5, 5.0, up))
	return h + maxf(up, 0.0) * way


## El suelo que se ve en (x, z): lejos, el de la malla tosca (que nada flote ni se entierre). Tras `build`.
func seat(x: float, z: float) -> float:
	var d: float = outside(x, z)
	if d < NEAR - 1.0 or _far.is_empty():
		return height(x, z, d)
	var u: float = (x - _far_from.x) / FAR_CELL
	var v: float = (z - _far_from.y) / FAR_CELL
	var i: int = clampi(int(u), 0, _far_nx - 2)
	var j: int = clampi(int(v), 0, _far.size() / _far_nx - 2)
	u = clampf(u - i, 0.0, 1.0)
	v = clampf(v - j, 0.0, 1.0)
	var k: int = j * _far_nx + i
	# Los dos triángulos de la casilla, como en la malla.
	if u > v:
		return _far[k].y + (_far[k + 1].y - _far[k].y) * u + (_far[k + _far_nx + 1].y - _far[k + 1].y) * v
	return _far[k].y + (_far[k + _far_nx].y - _far[k].y) * v + (_far[k + _far_nx + 1].y - _far[k + _far_nx].y) * u


func spot(x: float, z: float) -> Vector3:
	return Vector3(x + relief.bend(z), seat(x, z), z)


func build(parent: Node3D, body: StaticBody3D) -> void:
	var material := ShaderMaterial.new()
	material.shader = load("res://scenes/levels/terrain.gdshader")
	material.set_shader_parameter("world", load("res://assets/textures/surface_world.png"))
	material.set_shader_parameter("snow_line", snow_line)
	for key: String in colors:
		material.set_shader_parameter(key, colors[key])
	_nx = int(area.size.x / CELL) + 1
	_nz = int(area.size.y / CELL) + 1
	_heights.resize(_nx * _nz)
	_outs.resize(_nx * _nz)
	for j in _nz:
		var z: float = area.position.y + j * CELL
		for i in _nx:
			var x: float = area.position.x + i * CELL
			var d: float = outside(x, z)
			_outs[j * _nx + i] = d
			_heights[j * _nx + i] = height(x, z, d) if d < NEAR + CELL * 3.0 else 0.0
	for cz in ceili(float(_nz - 1) / CHUNK):
		for cx in ceili(float(_nx - 1) / CHUNK):
			_chunk(parent, body, cx, cz, material)
	_mountains(parent, material)


func _point(i: int, j: int) -> Vector3:
	i = clampi(i, 0, _nx - 1)
	j = clampi(j, 0, _nz - 1)
	var z: float = area.position.y + j * CELL
	return Vector3(area.position.x + i * CELL + relief.bend(z), _heights[j * _nx + i], z)


func _chunk(parent: Node3D, body: StaticBody3D, cx: int, cz: int, material: Material) -> void:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var shades := PackedColorArray()
	var indices := PackedInt32Array()
	var faces := PackedVector3Array()
	var known: Dictionary = {}
	for j in range(cz * CHUNK, mini((cz + 1) * CHUNK, _nz - 1)):
		for i in range(cx * CHUNK, mini((cx + 1) * CHUNK, _nx - 1)):
			var near: float = minf(minf(_outs[j * _nx + i], _outs[j * _nx + i + 1]), minf(_outs[(j + 1) * _nx + i], _outs[(j + 1) * _nx + i + 1]))
			if near > NEAR:
				continue
			var corners: Array[int] = []
			for c: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				var key: int = c.y * _nx + c.x
				if not known.has(key):
					known[key] = points.size()
					points.append(_point(c.x, c.y))
					normals.append((_point(c.x, c.y + 1) - _point(c.x, c.y - 1)).cross(_point(c.x + 1, c.y) - _point(c.x - 1, c.y)).normalized())
					shades.append(paint.call(area.position.x + c.x * CELL, area.position.y + c.y * CELL) if paint.is_valid() else Color(0, 0, 0, 0))
				corners.append(known[key])
			var order: Array[int] = [0, 1, 2, 0, 2, 3]
			if absf(points[corners[0]].y - points[corners[2]].y) > absf(points[corners[1]].y - points[corners[3]].y):
				order = [0, 1, 3, 1, 2, 3]  # La diagonal que menos corta la forma.
			for o in order:
				indices.append(corners[o])
				if near < SOLID:
					faces.append(points[corners[o]])
	if points.is_empty():
		return
	parent.add_child(_mesh_node(points, normals, shades, indices, material, "Ground_%d_%d" % [cx, cz]))
	if not faces.is_empty():
		var shape := CollisionShape3D.new()
		var ground := ConcavePolygonShape3D.new()
		ground.set_faces(faces)
		shape.shape = ground
		shape.set_meta(Footsteps.SURFACE, surface)
		body.add_child(shape)


## Las montañas de alrededor, a trazos gruesos y un poco por debajo de la malla fina donde se tocan.
func _mountains(parent: Node3D, material: Material) -> void:
	var from := area.position - Vector2.ONE * reach
	var nx: int = int((area.size.x + reach * 2.0) / FAR_CELL) + 1
	var nz: int = int((area.size.y + reach * 2.0) / FAR_CELL) + 1
	var all := PackedVector3Array()
	var outs := PackedFloat32Array()
	for j in nz:
		var z: float = from.y + j * FAR_CELL
		for i in nx:
			var x: float = from.x + i * FAR_CELL
			var d: float = outside(x, z)
			outs.append(d)
			all.append(Vector3(x + relief.bend(z), height(x, z, d, 0.35) - 4.0 * smoothstep(NEAR + 14.0, NEAR, d), z) if d > 1.0 else Vector3(x, -90.0, z))
	for turn in 2:  # Se liman las agujas: el ruido fino no cabe en una malla tan tosca.
		var before: PackedVector3Array = all.duplicate()
		for j in range(1, nz - 1):
			for i in range(1, nx - 1):
				var k: int = j * nx + i
				var soft: float = 0.75 * smoothstep(22.0, 55.0, outs[k])
				if soft > 0.0:
					var around: float = (before[k - 1].y + before[k + 1].y + before[k - nx].y + before[k + nx].y) * 0.25
					all[k].y = lerpf(before[k].y, around, soft)
	for j in nz:  # El borde del mapa baja por detrás: si no, el monte acababa cortado a pico y asomaba como una aguja.
		for i in nx:
			var left: float = minf(minf(i, nx - 1 - i), minf(j, nz - 1 - j)) * FAR_CELL
			all[j * nx + i].y -= 110.0 * smoothstep(54.0, 0.0, left)
	_far = all
	_far_from = from
	_far_nx = nx
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var shades := PackedColorArray()
	var indices := PackedInt32Array()
	var known: Dictionary = {}
	for j in nz - 1:
		for i in nx - 1:
			var a: int = j * nx + i
			if minf(minf(outs[a], outs[a + 1]), minf(outs[a + nx], outs[a + nx + 1])) < 5.0:
				continue
			if maxf(maxf(outs[a], outs[a + 1]), maxf(outs[a + nx], outs[a + nx + 1])) < NEAR - 1.0:
				continue
			for key: int in [a, a + 1, a + nx + 1, a, a + nx + 1, a + nx]:
				if not known.has(key):
					known[key] = points.size()
					points.append(all[key])
					var u: int = key % nx
					var v: int = key / nx
					normals.append((all[mini(v + 1, nz - 1) * nx + u] - all[maxi(v - 1, 0) * nx + u]).cross(all[v * nx + mini(u + 1, nx - 1)] - all[v * nx + maxi(u - 1, 0)]).normalized())
					shades.append(paint.call(from.x + u * FAR_CELL, from.y + v * FAR_CELL) if paint.is_valid() else Color(0, 0, 0, 0))
				indices.append(known[key])
	if not points.is_empty():
		parent.add_child(_mesh_node(points, normals, shades, indices, material, "Mountains"))


static func _mesh_node(points: PackedVector3Array, normals: PackedVector3Array, shades: PackedColorArray, indices: PackedInt32Array, material: Material, title: String) -> MeshInstance3D:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = shades
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # Un monte entero en sombra dejaría el camino a oscuras.
	node.add_to_group("terrain")
	return node
