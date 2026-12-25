class_name RiverDressing
extends RefCounted
## Viste la Ciudad del Río (Acto III), como PassDressing y MountainDressing visten los otros dos: solo lo que se ve. Nada
## de aquí choca, así que no cambia el camino ni los combates. Es una ciudad cuidada: piedra bien cortada, tejados de
## pizarra, vigas a la vista, contraventanas pintadas, y el agua por todas partes. Todo se funde con el nivel (BlockBatch).

const PLASTER := Color("a39a86")  ## El revoque de las casas.
const TILES := Color("474e55")    ## Pizarra de los tejados.
const TRIM := Color("8f8979")     ## Piedra labrada: cornisas, arcos, brocales.
const STREET := Color("877f70")   ## Las losas de la calle mayor.
const FOOT := Color("47463f")     ## El pie de los muros, siempre húmedo.
const BEAM := Color("4b3725")     ## Vigas viejas.
const IVY := Color("46523a")
## Contraventanas: cada casa, su color (ninguno es de los que avisan de algo).
const PAINTS: Array[Color] = [Color("52665f"), Color("5d6a4a"), Color("6a5a3c"), Color("4d5d6b")]


# --- Murallas y puertas -------------------------------------------------------------

## Una muralla de `size` apoyada en `at`: zócalo, pilastras, cornisa con albardilla, sillares que asoman y hiedra.
## `foot`: a qué altura (desde `at`) está el suelo que se pisa.
static func wall(l: LevelLayout, at: Vector3, size: Vector3, foot: float) -> void:
	var rng := MountainDressing._rng(at, size)
	var flat: bool = size.x > size.z
	var run: float = maxf(size.x, size.z)
	var turn := Basis() if flat else Basis(Vector3.UP, PI * 0.5)
	var tall: float = size.y
	var put := func(u: float, v: float, wide: float, high: float, deep: float, color: Color) -> void:
		l._box(at + turn * Vector3(u, v, 0.0), Vector3(wide, high, deep), color, false, turn)
	put.call(0.0, foot + 0.35, run, 0.7, 1.26, FOOT)
	put.call(0.0, tall - 1.05, run + 0.02, 0.16, 1.16, TRIM)
	put.call(0.0, tall + 0.08, run + 0.1, 0.22, 1.42, TRIM.darkened(0.08))
	var cap := PrismMesh.new()
	cap.size = Vector3(1.5, 0.36, run + 0.1)
	l._batch.add(cap, Transform3D(turn * Basis(Vector3.UP, PI * 0.5), at + Vector3.UP * (tall + 0.37)), TILES)
	var pillars: int = int(run / 6.0)
	for i in pillars:
		var u: float = -run * 0.5 + run * (i + 0.5) / pillars
		put.call(u, (foot + tall - 1.0) * 0.5, 0.85, tall - 1.0 - foot, 1.34, LevelLayout.FORT.darkened(0.06))
		put.call(u, tall - 1.12, 1.05, 0.3, 1.5, TRIM)
	for i in int(run * (tall - foot) * 0.09):  # Sillares sueltos, de otro tono.
		var wide: float = rng.randf_range(0.6, 1.3)
		if run < wide + 0.4:
			continue
		put.call(rng.randf_range(-0.5, 0.5) * (run - wide), foot + 0.9 + 0.46 * rng.randi_range(0, int((tall - foot - 2.2) / 0.46)), wide, 0.44, 1.05,
			LevelLayout.FORT.darkened(rng.randf_range(-0.1, 0.16)))
	for side: float in [-1.0, 1.0]:  # Musgo al pie, donde salpica.
		var u: float = -run * 0.5 + rng.randf_range(0.5, 4.0)
		while u < run * 0.5 - 0.6:
			clump(l, at + turn * Vector3(u, foot + 0.02, side * 0.62), Vector3(rng.randf_range(0.5, 1.4), rng.randf_range(0.16, 0.5), 0.24), IVY.darkened(rng.randf_range(0.0, 0.25)), turn)
			u += rng.randf_range(2.0, 6.0)
	if run > 7.0:
		for i in int(run / 13.0) + 1:
			var side: float = 1.0 if rng.randf() < 0.5 else -1.0
			ivy(l, at + turn * Vector3(rng.randf_range(-0.44, 0.44) * run, tall, side * 0.62), turn, rng.randf_range(1.6, 3.6), rng)


## Hiedra que cuelga desde lo alto de un muro.
static func ivy(l: LevelLayout, top: Vector3, turn: Basis, long: float, rng: RandomNumberGenerator) -> void:
	for strand in 4:
		var x: float = (strand - 1.5) * 0.55 + rng.randf_range(-0.2, 0.2)
		var reach: float = long * rng.randf_range(0.4, 1.0)
		var down: float = -0.1
		while down < reach:
			var big: float = lerpf(0.42, 0.17, down / long)
			clump(l, top + turn * Vector3(x + rng.randf_range(-0.12, 0.12), -down, 0.0), Vector3(big * 1.5, big * 1.3, 0.26), IVY.lightened(rng.randf_range(0.0, 0.1)).darkened(rng.randf_range(0.0, 0.18)), turn)
			down += big * 0.85


## Una mata: bola de pocas caras, aplastada a `size`.
static func clump(l: LevelLayout, at: Vector3, size: Vector3, color: Color, turn: Basis = Basis()) -> void:
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 5
	ball.rings = 1
	l._batch.add(ball, Transform3D(turn.scaled_local(size), at), color)


## Puerta en arco sobre un hueco de `span` metros en una muralla. Mira a lo largo de Z.
static func gate(l: LevelLayout, at: Vector3, span: float, turn: Basis = Basis(), high: float = 6.6) -> void:
	l._batch.add(arch(span, high, 2.9, high - 1.0, 1.2), Transform3D(turn, at), LevelLayout.FORT)
	_voussoirs(l, at, turn, span, 2.9, high - 1.0, 1.44)
	for side: float in [-1.0, 1.0]:
		var x: float = side * (span * 0.5 + 0.45)
		l._box(at + turn * Vector3(x, high * 0.5, 0.0), Vector3(1.1, high, 1.5), LevelLayout.FORT.darkened(0.06), false, turn)
		l._box(at + turn * Vector3(x, 0.4, 0.0), Vector3(1.3, 0.8, 1.7), FOOT, false, turn)
		l._box(at + turn * Vector3(x, 2.85, 0.0), Vector3(1.3, 0.26, 1.66), TRIM, false, turn)
	l._box(at + turn * Vector3(0.0, high + 0.12, 0.0), Vector3(span + 2.4, 0.26, 1.7), TRIM.darkened(0.08), false, turn)
	var cap := PrismMesh.new()
	cap.size = Vector3(1.9, 0.6, span + 2.4)
	l._batch.add(cap, Transform3D(turn * Basis(Vector3.UP, PI * 0.5), at + Vector3.UP * (high + 0.55)), TILES)


## Las dovelas de un arco y su clave.
static func _voussoirs(l: LevelLayout, at: Vector3, turn: Basis, span: float, spring: float, crown: float, deep: float) -> void:
	const COUNT: int = 13
	for i in COUNT:
		var angle: float = PI * (i + 0.5) / COUNT
		var spot := Vector3(-cos(angle) * span * 0.5, spring + sin(angle) * (crown - spring), 0.0)
		var out := Vector2(-cos(angle) / (span * 0.5), sin(angle) / (crown - spring)).normalized()
		var key: bool = i == COUNT / 2
		var size := Vector3(span * 0.115, 0.62 if key else 0.46, deep + (0.12 if key else 0.0))
		l._box(at + turn * (spot + Vector3(out.x, out.y, 0.0) * 0.2), size, TRIM.darkened(0.07 * (i % 2)), false, turn * Basis(Vector3.BACK, atan2(-out.x, out.y)))


## Pared con un arco abierto: de ancho `span`, alta `high`; el arco nace a `spring` y llega a `crown`.
static func arch(span: float, high: float, spring: float, crown: float, deep: float) -> ArrayMesh:
	const STEPS: int = 14
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, out: Vector3) -> void:
		var first: int = points.size()
		points.append_array([a, b, c, d])
		for i in 4:
			normals.append(out)
		var back: bool = (b - a).cross(c - a).dot(out) > 0.0
		indices.append_array([first, first + 2, first + 1, first, first + 3, first + 2] if back else [first, first + 1, first + 2, first, first + 2, first + 3])
	for i in STEPS:
		var a0: float = PI * i / STEPS
		var a1: float = PI * (i + 1) / STEPS
		var p0 := Vector2(-cos(a0) * span * 0.5, spring + sin(a0) * (crown - spring))
		var p1 := Vector2(-cos(a1) * span * 0.5, spring + sin(a1) * (crown - spring))
		for side: float in [-1.0, 1.0]:
			var z: float = side * deep * 0.5
			quad.call(Vector3(p0.x, p0.y, z), Vector3(p1.x, p1.y, z), Vector3(p1.x, high, z), Vector3(p0.x, high, z), Vector3(0.0, 0.0, side))
		var under := Vector3(p1.y - p0.y, p0.x - p1.x, 0.0).normalized()
		quad.call(Vector3(p0.x, p0.y, -deep * 0.5), Vector3(p1.x, p1.y, -deep * 0.5), Vector3(p1.x, p1.y, deep * 0.5), Vector3(p0.x, p0.y, deep * 0.5), under)
	quad.call(Vector3(-span * 0.5, high, -deep * 0.5), Vector3(span * 0.5, high, -deep * 0.5), Vector3(span * 0.5, high, deep * 0.5), Vector3(-span * 0.5, high, deep * 0.5), Vector3.UP)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


# --- La calle -----------------------------------------------------------------------------

## La calle mayor, de `a` a `b` (llana o en rampa): hileras de losas gastadas, claras y cálidas, entre dos bordillos.
static func street(l: LevelLayout, a: Vector3, b: Vector3, wide: float) -> void:
	var rng := MountainDressing._rng(a, b)
	var run: Vector3 = b - a
	var long: float = run.length()
	var ahead: Vector3 = run / long
	var side: Vector3 = Vector3.UP.cross(ahead).normalized()
	var turn := Basis(side, ahead.cross(side), ahead)
	var at: float = 0.0
	while at < long - 0.2:
		var deep: float = minf(rng.randf_range(0.8, 1.25), long - at)
		var cut: float = rng.randf_range(-0.22, 0.22) * wide
		for part: Vector2 in [Vector2(-wide * 0.5, cut), Vector2(cut, wide * 0.5)]:
			l._box(a + ahead * (at + deep * 0.5) + side * (part.x + part.y) * 0.5 + turn.y * 0.012, Vector3(part.y - part.x - 0.05, 0.03, deep - 0.05),
				STREET.darkened(rng.randf_range(-0.06, 0.16)), false, turn)
		at += deep
	for edge: float in [-1.0, 1.0]:
		l._box((a + b) * 0.5 + side * edge * (wide * 0.5 + 0.13), Vector3(0.24, 0.1, long), TRIM.darkened(0.22), false, turn)


## Losas sueltas de otro tono y hierba en las juntas, repartidas por una zona llana.
static func paving(l: LevelLayout, area: Rect2, y: float) -> void:
	var rng := MountainDressing._rng(Vector3(area.position.x, y, area.position.y), Vector3(area.size.x, 0.0, area.size.y))
	for i in int(area.get_area() * 0.07):
		var at := Vector3(rng.randf_range(area.position.x + 0.8, area.end.x - 0.8), y, rng.randf_range(area.position.y + 0.8, area.end.y - 0.8))
		var turn := Basis(Vector3.UP, rng.randf_range(-0.03, 0.03))
		if rng.randf() < 0.75:
			l._box(at + Vector3.UP * 0.004, Vector3(rng.randf_range(0.7, 1.5), 0.016, rng.randf_range(0.5, 0.9)), STREET.darkened(rng.randf_range(0.08, 0.38)), false, turn)
		else:
			clump(l, at, Vector3(rng.randf_range(0.2, 0.45), 0.09, rng.randf_range(0.1, 0.2)), IVY, turn)


# --- Tejados y casas de lejos ------------------------------------------------------------

## Tejado a dos aguas de pizarra (la cumbrera va a lo largo de Z): el frontón macizo, hileras que se pisan y la cumbrera.
## `at`: el centro, a la altura de los aleros. `rows`: hileras por lado (pocas, de lejos).
static func roof(l: LevelLayout, at: Vector3, turn: Basis, wide: float, deep: float, rise: float, rows: int = 6, gable: Color = PLASTER) -> void:
	var fill := PrismMesh.new()
	fill.size = Vector3(wide, rise, deep)
	l._batch.add(fill, Transform3D(turn, at + Vector3.UP * rise * 0.5), gable)
	var half: float = wide * 0.5
	var slope: float = atan2(rise, half)
	var long: float = Vector2(half, rise).length() + 0.55
	var step: float = long / rows
	for side: float in [-1.0, 1.0]:
		var tilt := turn * Basis(Vector3.FORWARD, side * slope)
		for i in rows:
			var down: float = step * (i + 0.5)
			var spot := Vector3(side * cos(slope) * down, rise - sin(slope) * down, 0.0)
			l._box(at + turn * spot + tilt * Vector3(side * 0.03, 0.09, 0.0), Vector3(step + 0.09, 0.1, deep + 0.9),
				TILES.darkened(0.05 * ((i * 3) % 4)), false, tilt * Basis(Vector3.BACK, side * 0.035))
	l._box(at + Vector3.UP * (rise + 0.13), Vector3(0.36, 0.2, deep + 1.0), TILES.darkened(0.22), false, turn)


## Casa del fondo, tras las murallas: volumen, tejado, unas vigas, ventanas y la chimenea.
static func far_house(l: LevelLayout, at: Vector3, yaw: float, size: Vector3, tone: Color) -> void:
	var turn := Basis(Vector3.UP, yaw)
	l._box(at + Vector3.UP * size.y * 0.5, size, tone, false, turn)
	roof(l, at + Vector3.UP * size.y, turn, size.x, size.z, size.x * 0.42, 3, tone)
	l._box(at + Vector3.UP * (size.y - 0.1), Vector3(size.x + 0.12, 0.24, size.z + 0.12), BEAM, false, turn)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			l._box(at + turn * Vector3(x * size.x * 0.5, size.y - 1.4, z * size.z * 0.5), Vector3(0.22, 2.7, 0.22), BEAM, false, turn)
			l._box(at + turn * Vector3(x * size.x * 0.24, size.y - 1.35, z * size.z * 0.5), Vector3(0.8, 1.1, 0.08), StylePalette.SLATE_DARK, false, turn)
			l._box(at + turn * Vector3(x * size.x * 0.5, size.y - 1.35, z * size.z * 0.24), Vector3(0.08, 1.1, 0.8), StylePalette.SLATE_DARK, false, turn)
	l._box(at + turn * Vector3(size.x * 0.22, size.y + size.x * 0.42, size.z * 0.2), Vector3(0.8, 1.9, 0.8), TRIM.darkened(0.15), false, turn)


## La ciudad que hay detrás de las murallas, a los dos lados del camino: bancales con casas. No se llega a ella.
static func skyline(l: LevelLayout) -> void:
	# [z0, z1, borde oeste, borde este, altura del suelo]
	const BLOCKS: Array = [
		[0.0, 35.0, -13.5, 13.5, 6.0], [37.0, 46.0, -5.5, 5.5, 4.0], [47.0, 90.0, -23.5, 23.5, 3.0], [91.0, 99.0, -5.5, 5.5, 1.0],
		[100.0, 136.0, -27.5, 35.5, 0.0], [143.0, 159.0, -23.5, 35.5, 0.0], [178.0, 187.0, -23.5, 35.5, 0.0],
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	for block: Array in BLOCKS:
		for side: float in [-1.0, 1.0]:
			var edge: float = block[2] if side < 0.0 else block[3]
			var y: float = block[4]
			l._box(Vector3(edge + side * 21.0, y - 9.0, (block[0] + block[1]) * 0.5), Vector3(42.0, 17.6, block[1] - block[0] + 1.0), LevelLayout.FORT.darkened(0.2), false)
			for row in 3:
				var z: float = block[0] + 4.2 + rng.randf_range(0.0, 1.5)
				while z < block[1] - 3.0:
					var size := Vector3(rng.randf_range(6.0, 8.5), rng.randf_range(5.6, 8.4) + row * 0.9, rng.randf_range(6.5, 8.5))
					if row == 0 or rng.randf() < 0.8:
						var tone: Color = PLASTER.darkened(rng.randf_range(0.0, 0.22)) if rng.randf() < 0.7 else LevelLayout.HOUSE
						far_house(l, Vector3(edge + side * (5.6 + row * 11.5 + rng.randf_range(0.0, 1.2)), y - 0.2, z), rng.randf_range(-0.09, 0.09) + (PI * 0.5 if rng.randf() < 0.45 else 0.0), size, tone)
					z += size.z + rng.randf_range(1.2, 3.4)
