class_name RiverDressing
extends RefCounted
## Viste la Ciudad del Río (Acto III), como PassDressing y MountainDressing visten los otros dos: solo lo que se ve. No
## choca casi nada (casas, pilas, bancos y macetas, siempre contra un muro), así que no cambia el camino ni los combates. Es una ciudad cuidada: piedra bien cortada, tejados de
## pizarra, vigas a la vista, contraventanas pintadas, y el agua por todas partes. Todo se funde con el nivel (BlockBatch).

const PLASTER := Color("a39a86")  ## El revoque de las casas.
const TILES := Color("474e55")    ## Pizarra de los tejados.
const TRIM := Color("8f8979")     ## Piedra labrada: cornisas, arcos, brocales.
const STREET := Color("877f70")   ## Las losas de la calle mayor.
const FOOT := Color("47463f")     ## El pie de los muros, siempre húmedo.
const BEAM := Color("4b3725")     ## Vigas viejas.
const IVY := Color("46523a")
## Contraventanas: cada casa, su color (ninguno es de los que avisan de algo; verdes no: Surface los toma por musgo).
const PAINTS: Array[Color] = [Color("4a6568"), Color("7a6338"), Color("66525e"), Color("4d5d6b")]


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


## La ciudad que hay detrás de las murallas: casas subidas a la ladera, cada una sobre su basamento de piedra, mirando al
## río. No se llega a ellas.
static func skyline(l: LevelLayout, t: Terrain) -> void:
	# [z0, z1, borde oeste, borde este]. Al oeste, primero pasa el acueducto.
	const BLOCKS: Array = [[0.0, 46.0, -21.0, 13.5], [47.0, 90.0, -24.5, 23.5], [91.0, 136.0, -27.5, 36.0], [143.0, 159.0, -23.5, 35.5], [178.0, 187.0, -23.5, 35.5]]
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	for block: Array in BLOCKS:
		for side: float in [-1.0, 1.0]:
			var edge: float = block[2] if side < 0.0 else block[3]
			for row in 4:
				var z: float = block[0] + 4.2 + rng.randf_range(0.0, 3.0)
				while z < block[1] - 3.0:
					var size := Vector3(rng.randf_range(6.0, 8.5), rng.randf_range(4.6, 7.2), rng.randf_range(6.5, 8.5))
					var x: float = edge + side * (6.0 + row * 11.5 + rng.randf_range(0.0, 2.5))
					if rng.randf() < 0.92 - row * 0.17 and t.outside(x, z) > 4.8:
						var tone: Color = PLASTER.darkened(rng.randf_range(0.0, 0.22)) if rng.randf() < 0.7 else LevelLayout.HOUSE
						var yaw: float = rng.randf_range(-0.16, 0.16) + (PI * 0.5 if rng.randf() < 0.45 else 0.0)
						var low: float = INF
						var high: float = -INF
						for corner: Vector2 in [Vector2(-3.6, -3.6), Vector2(3.6, -3.6), Vector2(-3.6, 3.6), Vector2(3.6, 3.6)]:
							var ground: float = t.height(x + corner.x, z + corner.y) - l.relief.lift(x, z)
							low = minf(low, ground)
							high = maxf(high, ground)
						var foot: float = lerpf(low, high, 0.6)
						l._box(Vector3(x, (low + foot) * 0.5 - 0.6, z), Vector3(size.x + 0.9, foot - low + 1.4, size.z + 0.9), LevelLayout.FORT.darkened(0.12), false, Basis(Vector3.UP, yaw))
						far_house(l, Vector3(x, foot, z), yaw, size, tone)
					z += size.z + rng.randf_range(2.0, 5.5)


# --- A. El Acueducto ------------------------------------------------------------------------

## Los arcos que traen el agua de la montaña: corren por fuera de la muralla del oeste y la reparten a los dos canales.
static func aqueduct(l: LevelLayout, x: float, z0: float, z1: float, top: float) -> void:
	const BAY: float = 8.0
	var turn := Basis(Vector3.UP, PI * 0.5)
	for i in int((z1 - z0) / BAY):
		var z: float = z0 + (i + 0.5) * BAY
		l._batch.add(arch(6.2, 6.4, 1.6, 4.7, 2.0), Transform3D(turn, Vector3(x, top - 6.4, z)), LevelLayout.FORT.lightened(0.06))
		_voussoirs(l, Vector3(x, top - 6.4, z), turn, 6.2, 1.6, 4.7, 2.14)
		var pier := Vector3(x, 0.0, z + BAY * 0.5)
		l._box(pier + Vector3.UP * top * 0.5, Vector3(2.0, top, 1.84), LevelLayout.FORT.lightened(0.02), false)
		l._box(pier + Vector3.UP * (top - 4.8), Vector3(2.4, 0.3, 2.2), TRIM, false)
	var middle := Vector3(x, top, (z0 + z1) * 0.5)
	l._box(middle + Vector3.UP * 0.1, Vector3(2.7, 0.28, z1 - z0), TRIM, false)
	for side: float in [-1.0, 1.0]:
		l._box(middle + Vector3(side * 1.0, 0.6, 0.0), Vector3(0.36, 0.8, z1 - z0), LevelLayout.FORT, false)


## Boca de piedra por la que el acueducto cae en un canal, por encima de la muralla (en x = `x`).
static func spout(l: LevelLayout, x: float, y: float, z: float, tall: float, canal: Canal) -> void:
	l._box(Vector3(x - 2.6, y - 0.15, z), Vector3(6.4, 0.3, 2.3), TRIM, false)
	for side: float in [-1.0, 1.0]:
		l._box(Vector3(x - 2.6, y + 0.25, z + side * 1.0), Vector3(6.4, 0.6, 0.3), LevelLayout.FORT, false)
		l._box(Vector3(x - 0.1, y - 0.75, z + side * 0.8), Vector3(0.9, 1.0, 0.36), TRIM.darkened(0.12), false)
	var water := WaterSheet.new().fall(Vector3(x + 0.64, y + 0.22, z), 1.7, tall, Vector3.RIGHT)
	water.canal = canal
	l._put(water)


## Los bordes de un canal que cruza la calle (a lo largo de X, de x0 a x1): sillares claros arriba, verdín y limo abajo.
static func canal_edges(l: LevelLayout, at: Vector3, turn: Basis, ends: Vector2, wide: float, deep: float, gap: float) -> void:
	var rng := MountainDressing._rng(at, Vector3(ends.x, ends.y, wide))
	for side: float in [-1.0, 1.0]:
		var z: float = side * wide * 0.5
		var x: float = ends.x
		while x < ends.y - 0.1:
			var long: float = minf(rng.randf_range(1.1, 1.9), ends.y - x)
			if x + long < -gap or x > gap:
				l._box(at + turn * Vector3(x + long * 0.5, 0.0, z + side * 0.24), Vector3(long - 0.05, 0.1, 0.62), TRIM.darkened(rng.randf_range(0.0, 0.18)), false, turn)
				l._box(at + turn * Vector3(x + long * 0.5, -deep + 0.35 + rng.randf_range(0.0, 0.3), z - side * 0.02), Vector3(long, 0.75, 0.1), IVY.darkened(rng.randf_range(0.25, 0.5)), false, turn)
			x += long
	for i in int((ends.y - ends.x) * 0.9):  # Limo y cantos en el fondo.
		var spot := Vector3(rng.randf_range(ends.x + 0.6, ends.y - 0.6), -deep, rng.randf_range(-0.34, 0.34) * wide)
		if absf(spot.x) > gap + 0.4:
			clump(l, at + turn * spot, Vector3(rng.randf_range(0.3, 1.3), 0.12, rng.randf_range(0.2, 0.7)), (StylePalette.SLATE if rng.randf() < 0.5 else StylePalette.EARTH).darkened(rng.randf_range(0.05, 0.3)), turn)


## Fuente de pared: el caño, su pila y dos cubos. `turn`: el +Z mira a quien bebe. Choca: es de piedra.
static func fountain(l: LevelLayout, at: Vector3, turn: Basis) -> void:
	l._box(at + turn * Vector3(0.0, 1.2, 0.12), Vector3(1.9, 2.4, 0.34), TRIM.darkened(0.1), false, turn)
	l._box(at + turn * Vector3(0.0, 2.5, 0.16), Vector3(2.3, 0.24, 0.6), TRIM, false, turn)
	l._box(at + turn * Vector3(0.0, 0.32, 0.75), Vector3(2.2, 0.64, 1.1), LevelLayout.FORT, true, turn)
	l._box(at + turn * Vector3(0.0, 0.66, 0.75), Vector3(2.34, 0.1, 1.24), TRIM, false, turn)
	l._box(at + turn * Vector3(0.0, 1.45, 0.45), Vector3(0.2, 0.16, 0.5), StylePalette.SLATE_DARK, false, turn)
	var pool := WaterSheet.new().setup(Vector2(1.9, 0.86), 0.25)
	pool.transform = Transform3D(turn, at + turn * Vector3(0.0, 0.72, 0.75))
	l._put(pool)
	l._put(WaterSheet.new().fall(at + turn * Vector3(0.0, 1.42, 0.7), 0.13, 0.72, turn.z))
	bucket(l, at + turn * Vector3(1.45, 0.0, 0.6))


static func bucket(l: LevelLayout, at: Vector3) -> void:
	l._ring(at + Vector3.UP * 0.16, 0.17, 0.32, StylePalette.WOOD)
	l._ring(at + Vector3.UP * 0.24, 0.18, 0.03, StylePalette.SLATE_DARK)
	l._ring(at + Vector3.UP * 0.322, 0.14, 0.01, StylePalette.SLATE)


## Banco de piedra contra un muro.
static func bench(l: LevelLayout, at: Vector3, turn: Basis) -> void:
	l._box(at + turn * Vector3(0.0, 0.46, 0.34), Vector3(2.0, 0.12, 0.56), TRIM, true, turn)
	for x: float in [-0.75, 0.75]:
		l._box(at + turn * Vector3(x, 0.2, 0.34), Vector3(0.26, 0.4, 0.46), LevelLayout.FORT, false, turn)


## Maceta de piedra con una mata.
static func planter(l: LevelLayout, at: Vector3, size: float = 1.0) -> void:
	l._box(at + Vector3.UP * 0.26 * size, Vector3(0.8, 0.52, 0.8) * size, LevelLayout.FORT, true)
	l._box(at + Vector3.UP * 0.54 * size, Vector3(0.92, 0.1, 0.92) * size, TRIM, false)
	for i in 5:
		clump(l, at + Vector3(cos(i * 2.4) * 0.2, 0.78 + 0.13 * (i % 3), sin(i * 2.4) * 0.2) * size, Vector3(0.55, 0.5, 0.55) * size, IVY.lightened(0.05 * (i % 3)))


# --- Casas ---------------------------------------------------------------------------------

## Casa de la ciudad: bajo de piedra, alto de revoque con vigas, contraventanas pintadas, tejado de pizarra y chimenea.
## Mira a `face` (1: a +X; −1: a −X). Con `door`, puerta y ventanas también abajo.
static func house(l: LevelLayout, at: Vector3, turn: Basis, size: Vector3, face: float, paint: Color, door: bool = true) -> void:
	const LOW: float = 2.75
	var w: float = size.x * 0.5
	var d: float = size.z * 0.5
	l._box(at + Vector3.UP * size.y * 0.5, size, PLASTER, true, turn)
	l._box(at + Vector3.UP * LOW * 0.5, Vector3(size.x + 0.16, LOW, size.z + 0.16), LevelLayout.HOUSE, false, turn)
	l._box(at + Vector3.UP * 0.2, Vector3(size.x + 0.34, 0.4, size.z + 0.34), FOOT, false, turn)
	for y: float in [LOW + 0.1, size.y - 0.1]:
		l._box(at + Vector3.UP * y, Vector3(size.x + 0.3, 0.22, size.z + 0.3), BEAM, false, turn)
	var tall: float = size.y - LOW - 0.3
	var mid: float = LOW + 0.2 + tall * 0.5
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			l._box(at + turn * Vector3(sx * w, mid, sz * d), Vector3(0.3, tall, 0.3), BEAM, false, turn)
			# Las tornapuntas de las esquinas, en las cuatro caras.
			l._box(at + turn * Vector3(sx * (w + 0.03), mid, sz * (d - 0.62)), Vector3(0.1, tall * 1.08, 0.16), BEAM, false, turn * Basis(Vector3.RIGHT, sz * 0.42))
			l._box(at + turn * Vector3(sx * (w - 0.62), mid, sz * (d + 0.03)), Vector3(0.16, tall * 1.08, 0.1), BEAM, false, turn * Basis(Vector3.BACK, sx * 0.42))
		for z: float in [-size.z * 0.17, size.z * 0.17]:
			l._box(at + turn * Vector3(sx * (w + 0.03), mid, z), Vector3(0.1, tall, 0.18), BEAM, false, turn)
			l._box(at + turn * Vector3(size.x / size.z * z, mid, sx * (d + 0.03)), Vector3(0.18, tall, 0.1), BEAM, false, turn)
	roof(l, at + Vector3.UP * size.y, turn, size.x, size.z, size.x * 0.4)
	var front := turn * Basis(Vector3.UP, face * PI * 0.5)
	for z: float in [-0.31, 0.0, 0.31]:
		window(l, at + turn * Vector3(face * (w + 0.02), mid, z * size.z), front, 0.7, minf(tall - 0.7, 1.15), paint, z != 0.0)
	for side: float in [-1.0, 1.0]:
		window(l, at + turn * Vector3(0.0, mid, side * (d + 0.02)), turn * Basis(Vector3.UP, 0.0 if side > 0.0 else PI), 0.7, minf(tall - 0.7, 1.15), paint, false)
	if door:
		var sill: Vector3 = at + turn * Vector3(face * (w + 0.1), 0.0, 0.0)
		l._box(sill + Vector3.UP * 1.18, Vector3(1.6, 2.36, 0.16), TRIM, false, front)
		l._box(sill + Vector3.UP * 1.08, Vector3(1.2, 2.16, 0.22), paint.darkened(0.12), false, front)
		for i in 3:
			l._box(sill + front * Vector3((i - 1) * 0.4, 1.08, 0.115), Vector3(0.03, 2.1, 0.02), BEAM, false, front)
		l._box(sill + front * Vector3(0.42, 1.05, 0.15), Vector3(0.07, 0.16, 0.07), StylePalette.SLATE_DARK, false, front)
		l._box(sill + front * Vector3(0.0, 0.07, 0.4), Vector3(1.7, 0.14, 0.7), TRIM, false, front)
		for z: float in [-0.31, 0.31]:
			window(l, at + turn * Vector3(face * (w + 0.1), 1.5, z * size.z), front, 0.75, 1.0, paint, false)
	var stack: Vector3 = chimney_of(at, turn, size, face) - Vector3.UP * 1.0
	l._box(stack, Vector3(0.9, 2.4, 0.9), LevelLayout.HOUSE.darkened(0.1), false, turn)
	l._box(stack + Vector3.UP * 1.15, Vector3(1.1, 0.2, 1.1), TRIM.darkened(0.1), false, turn)


## Boca de la chimenea de una casa: de ahí sale el humo.
static func chimney_of(at: Vector3, turn: Basis, size: Vector3, face: float) -> Vector3:
	return at + turn * Vector3(-face * size.x * 0.2, size.y + size.x * 0.4 + 0.6, size.z * 0.22)


## Ventana con marco, cruceta, alféizar y contraventanas. El +Z de `front` mira a la calle.
static func window(l: LevelLayout, at: Vector3, front: Basis, wide: float, tall: float, paint: Color, flowers: bool) -> void:
	l._box(at, Vector3(wide + 0.2, tall + 0.2, 0.14), BEAM, false, front)
	l._box(at, Vector3(wide, tall, 0.17), StylePalette.SLATE_DARK, false, front)
	l._box(at, Vector3(0.05, tall, 0.2), BEAM, false, front)
	l._box(at, Vector3(wide, 0.05, 0.2), BEAM, false, front)
	l._box(at + front * Vector3(0.0, -tall * 0.5 - 0.12, 0.08), Vector3(wide + 0.36, 0.09, 0.3), TRIM, false, front)
	for side: float in [-1.0, 1.0]:
		var leaf := front * Basis(Vector3.UP, side * 0.16)
		var spot: Vector3 = at + front * Vector3(side * (wide * 0.75 + 0.12), 0.0, 0.14)
		l._box(spot, Vector3(wide * 0.5, tall + 0.1, 0.06), paint, false, leaf)
		for y: float in [-0.3, 0.3]:
			l._box(spot + leaf * Vector3(0.0, y * tall, 0.035), Vector3(wide * 0.46, 0.07, 0.03), paint.darkened(0.25), false, leaf)
	if flowers:
		l._box(at + front * Vector3(0.0, -tall * 0.5 - 0.02, 0.22), Vector3(wide + 0.1, 0.18, 0.22), StylePalette.WOOD, false, front)
		for i in 4:
			clump(l, at + front * Vector3((i - 1.5) * 0.2, -tall * 0.5 + 0.12, 0.24), Vector3(0.26, 0.24, 0.24), IVY.lightened(0.07 * (i % 2)), front)


# --- B. Los Molinos ----------------------------------------------------------------------------

## Molino: casa grande con la rueda en la cara del canal (`way`: 1, a +Z), su canalón de madera y la pila donde cae el agua.
static func mill(l: LevelLayout, at: Vector3, way: float, id: int) -> void:
	house(l, at, Basis(), Vector3(8.0, 5.6, 8.0), 1.0 if at.x < 0.0 else -1.0, PAINTS[id % PAINTS.size()])
	var hub: Vector3 = at + Vector3(0.0, 2.75, way * 4.75)
	l._box(at + Vector3(0.0, 0.3, way * 4.85), Vector3(5.4, 0.6, 1.3), LevelLayout.FORT)
	l._box(at + Vector3(0.0, 0.62, way * 4.85), Vector3(5.6, 0.1, 1.44), TRIM, false)
	var pool := WaterSheet.new().setup(Vector2(5.0, 0.94), 1.2)
	pool.position = at + Vector3(0.0, 0.69, way * 4.85)
	l._put(pool)
	var out: float = signf(at.x)
	var wheel := MillWheel.new()
	wheel.position = hub
	wheel.way = out
	l._put(wheel)
	l._box(hub + Vector3(0.0, 0.0, way * 0.72), Vector3(0.5, 0.5, 0.22), BEAM, false)
	for side: float in [-1.0, 1.0]:  # El caballete del eje.
		l._box(hub + Vector3(side * 0.62, -1.25, way * 0.72), Vector3(0.2, 2.9, 0.2), BEAM, false, Basis(Vector3.BACK, side * 0.46))
	# El canalón: viene de la muralla y suelta el agua sobre la rueda.
	var from: float = out * 7.0
	var y: float = 5.12
	var middle := Vector3((from + out * 0.4) * 0.5, y, way * 4.75)
	var long: float = absf(from - out * 0.4)
	l._box(at + middle, Vector3(long, 0.1, 0.86), StylePalette.WOOD, false)
	for side: float in [-1.0, 1.0]:
		l._box(at + middle + Vector3(0.0, 0.2, side * 0.42), Vector3(long, 0.42, 0.08), StylePalette.WOOD.darkened(0.15), false)
	for x: float in [out * 3.6, out * 6.4]:
		l._box(at + Vector3(x, y * 0.5, way * 4.75), Vector3(0.18, y, 0.18), BEAM, false)
		l._box(at + Vector3(x, y - 0.12, way * 4.75), Vector3(0.18, 0.16, 1.2), BEAM, false)
	var stream := WaterSheet.new().setup(Vector2(long, 0.74), 2.4)
	stream.transform = Transform3D(Basis(Vector3.UP, PI if out > 0.0 else 0.0), at + middle + Vector3.UP * 0.28)
	l._put(stream)
	l._put(WaterSheet.new().fall(at + Vector3(out * 0.4, y + 0.28, way * 4.75), 0.7, 0.75, Vector3(-out, 0.0, 0.0)))
	for i in 2:  # Lo que resbala por las palas del lado que baja.
		l._put(WaterSheet.new().fall(at + Vector3(-out * (1.35 + i * 0.85), y - 0.65 - i * 1.0, way * 4.75), 0.62, 3.6 - i * 1.0, Vector3(-out, 0.0, 0.0)))


static func sacks(l: LevelLayout, at: Vector3, count: int) -> void:
	for i in count:
		var spot := at + Vector3((i % 3) * 0.55 - 0.5, 0.26 + 0.4 * int(i / 3), 0.12 * sin(i * 2.0) + 0.2 * int(i / 3))
		var turn := Basis(Vector3.UP, i * 0.7) * Basis(Vector3.RIGHT, 0.12 * sin(i * 3.0))
		clump(l, spot, Vector3(0.62, 0.62, 0.5), StylePalette.STRAW.darkened(0.1 + 0.05 * (i % 3)), turn)
		l._ring(spot + Vector3.UP * 0.32, 0.07, 0.12, StylePalette.BONE.darkened(0.2))


## Muela vieja apoyada en un muro. El +Z de `turn` mira hacia fuera.
static func millstone(l: LevelLayout, at: Vector3, turn: Basis) -> void:
	var lean := turn * Basis(Vector3.RIGHT, PI * 0.5 - 0.2)
	l._ring(at + turn * Vector3(0.0, 0.72, 0.3), 0.75, 0.24, TRIM, lean)
	l._ring(at + turn * Vector3(0.0, 0.74, 0.31), 0.15, 0.26, StylePalette.SLATE_DARK, lean)


static func mills(l: LevelLayout, y: float) -> void:
	var west := Basis(Vector3.UP, PI * 0.5)
	var east := Basis(Vector3.UP, -PI * 0.5)
	millstone(l, Vector3(-10.8, y, 50.0), west)
	millstone(l, Vector3(10.8, y, 78.0), east)
	sacks(l, Vector3(10.0, y, 51.6), 6)
	sacks(l, Vector3(-10.0, y, 80.6), 5)
	sacks(l, Vector3(20.6, y, 87.4), 7)
	PassDressing.cart(l, Vector3(8.4, y, 88.0), 1.3)
	PassDressing.barrel(l, Vector3(-20.8, y, 74.6))
	PassDressing.barrel(l, Vector3(20.9, y, 73.2))
	fountain(l, Vector3(-7.4, y, 47.0), Basis())
	bench(l, Vector3(7.0, y, 47.0), Basis())
	for x: float in [-5.4, 5.4]:
		planter(l, Vector3(x, y, 89.2))
		planter(l, Vector3(x, y, 47.8))


static func aqueduct_yard(l: LevelLayout, y: float) -> void:
	fountain(l, Vector3(12.0, y, 9.0), Basis(Vector3.UP, -PI * 0.5))
	bench(l, Vector3(12.0, y, 14.0), Basis(Vector3.UP, -PI * 0.5))
	bench(l, Vector3(-12.0, y, 15.2), Basis(Vector3.UP, PI * 0.5))
	PassDressing.crate(l, Vector3(-10.9, y, 5.6), 0.2, 0.9)
	PassDressing.crate(l, Vector3(-11.1, y, 4.4), -0.15, 0.7)
	PassDressing.barrel(l, Vector3(-11.2, y, 6.9))
	for x: float in [-5.4, 5.4]:
		planter(l, Vector3(x, y, 35.2))
		planter(l, Vector3(x, y, 0.8))


# --- C. La Plaza de los Pozos ---------------------------------------------------------------------

## Una casa de la plaza mide esto; se vive dentro: humo en la chimenea y luz en las dos ventanas de la puerta.
const TOWN_HOUSE := Vector3(8.0, 5.6, 7.0)


static func town_house(l: LevelLayout, at: Vector3, yaw: float, id: int) -> void:
	house(l, at, Basis(Vector3.UP, yaw), TOWN_HOUSE, 1.0 if at.x < 0.0 else -1.0, PAINTS[id % PAINTS.size()])


static func town_life(l: LevelLayout, at: Vector3, yaw: float, ambience: Ambience) -> void:
	var turn := Basis(Vector3.UP, yaw)
	var face: float = 1.0 if at.x < 0.0 else -1.0
	var smoke := SmokeColumn.new().setup(8.0, 18)
	smoke.position = chimney_of(at, turn, TOWN_HOUSE, face)
	l._put(smoke)
	for z: float in [-0.31, 0.31]:
		var glow := LitWindow.new().setup(Vector3(0.03, 0.96, 0.7), ambience)
		glow.transform = Transform3D(turn, at + turn * Vector3(face * (TOWN_HOUSE.x * 0.5 + 0.178), 1.5, z * TOWN_HOUSE.z))
		l._put(glow)


## Lo que rodea a un pozo: el brocal de sillares, su grada, cubos y, si está abierto, el tejadillo.
static func well(l: LevelLayout, at: Vector3, shut: bool) -> void:
	l._ring(at + Vector3.UP * 0.04, 1.75, 0.08, TRIM.darkened(0.2))
	for i in 12:
		var turn := Basis(Vector3.UP, TAU * i / 12.0)
		l._box(at + turn * Vector3(0.0, 0.86, 1.0), Vector3(0.52, 0.18, 0.36), TRIM.darkened(0.08 * (i % 2)), false, turn)
		l._box(at + turn * Vector3(0.0, 0.32 + 0.2 * (i % 2), 1.05), Vector3(0.4, 0.26, 0.18), LevelLayout.HOUSE.darkened(0.12 * (i % 3)), false, turn)
	bucket(l, at + Vector3(1.35, 0.08, 0.9))
	if shut:
		clump(l, at + Vector3(-1.1, 0.1, 0.7), Vector3(0.6, 0.3, 0.4), IVY)
		return
	bucket(l, at + Vector3(1.6, 0.08, 0.4))
	for side: float in [-1.0, 1.0]:
		var slope := Basis(Vector3.RIGHT, side * 0.6)
		for i in 2:
			l._box(at + Vector3(0.0, 2.72, 0.0) + slope * Vector3(0.0, 0.0, side * (0.4 + i * 0.62)), Vector3(3.0, 0.09, 0.7), TILES.darkened(0.08 * i), false, slope * Basis(Vector3.RIGHT, side * -0.05))
		l._box(at + Vector3(side * 1.15, 2.42, 0.0), Vector3(0.12, 0.12, 1.7), BEAM, false)
	l._box(at + Vector3.UP * 2.8, Vector3(3.1, 0.14, 0.24), TILES.darkened(0.25), false)


## Tilo dentro de un banco redondo de piedra. Choca.
static func tree(l: LevelLayout, at: Vector3, size: float = 1.0) -> void:
	var rng := MountainDressing._rng(at, Vector3.ONE * size)
	l._cylinder(at + Vector3.UP * 0.22, 1.25, 0.44, LevelLayout.FORT)
	l._ring(at + Vector3.UP * 0.46, 1.36, 0.08, TRIM)
	l._ring(at + Vector3.UP * 0.48, 0.95, 0.08, StylePalette.EARTH.darkened(0.2))
	var bark := StylePalette.WOOD.darkened(0.35)
	l._batch.add(MountainDressing._cone(0.15 * size, 0.27 * size, 2.6 * size), Transform3D(Basis(), at + Vector3.UP * 1.6 * size), bark)
	for i in 4:
		var limb := Basis(Vector3.UP, i * 1.7) * Basis(Vector3.RIGHT, 0.75)
		l._batch.add(MountainDressing._cone(0.05 * size, 0.11 * size, 1.7 * size), Transform3D(limb, at + Vector3.UP * 2.7 * size + limb * Vector3(0.0, 0.7 * size, 0.0)), bark)
	for i in 11:
		var angle: float = i * 2.4
		var out: float = 0.0 if i == 0 else rng.randf_range(0.8, 1.35)
		var spot := Vector3(cos(angle) * out, 4.7 if i == 0 else rng.randf_range(3.2, 4.4), sin(angle) * out) * size
		leaves(l, at + spot, Vector3(1.9, 1.35, 1.9) * size * rng.randf_range(0.75, 1.05), StylePalette.MOSS.lightened(rng.randf_range(0.0, 0.14)).darkened(0.12 if spot.y < 3.6 * size else 0.0), Basis(Vector3.UP, angle))


## Copa de un árbol: una bola facetada con más caras que `clump`.
static func leaves(l: LevelLayout, at: Vector3, size: Vector3, color: Color, turn: Basis) -> void:
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 8
	ball.rings = 4
	l._batch.add(ball, Transform3D(turn.scaled_local(size), at), color)


## Puesto del mercado: mostrador, toldo a rayas y género. El +Z de `turn` mira al comprador.
static func stall(l: LevelLayout, at: Vector3, yaw: float, paint: Color, goods: int) -> void:
	var turn := Basis(Vector3.UP, yaw)
	l._box(at + Vector3.UP * 0.46, Vector3(2.6, 0.92, 0.9), StylePalette.WOOD, true, turn)
	l._box(at + Vector3.UP * 0.95, Vector3(2.8, 0.07, 1.06), StylePalette.WOOD.lightened(0.08), false, turn)
	for i in 6:
		l._box(at + turn * Vector3(-1.1 + i * 0.44, 0.46, 0.455), Vector3(0.03, 0.86, 0.02), BEAM, false, turn)
	for x: float in [-1.35, 1.35]:
		for z: float in [-0.75, 0.75]:
			l._box(at + turn * Vector3(x, 1.2 if z > 0.0 else 1.35, z), Vector3(0.09, 2.4 if z > 0.0 else 2.7, 0.09), BEAM, false, turn)
	var slope := turn * Basis(Vector3.RIGHT, 0.19)
	for i in 6:
		var stripe: Color = paint if i % 2 == 0 else PLASTER
		l._box(at + turn * Vector3(-1.25 + i * 0.5, 2.58, 0.05), Vector3(0.5, 0.035, 2.0), stripe, false, slope)
		l._batch.cloth(at + turn * Vector3(-1.25 + i * 0.5, 2.4, 1.03), Vector2(0.5, 0.26), stripe, turn, 0.3)
	for i in goods:
		var spot: Vector3 = at + turn * Vector3(-0.95 + i * 0.63, 1.0, 0.05)
		l._box(spot + Vector3.UP * 0.07, Vector3(0.55, 0.16, 0.66), BEAM.lightened(0.12), false, turn)
		var tone: Color = [Color("8c6d3a"), Color("5d6f3a"), Color("8a7a5c"), Color("6d5a6e")][i % 4]
		for k in 7:
			clump(l, spot + turn * Vector3(-0.16 + 0.16 * (k % 3), 0.18 + 0.06 * int(k == 4), -0.2 + 0.2 * int(k / 3)), Vector3.ONE * 0.19, tone.lightened(0.05 * (k % 3)), turn)


static func plaza(l: LevelLayout, y: float) -> void:
	tree(l, Vector3(-9.5, y, 130.6), 1.15)
	tree(l, Vector3(14.6, y, 131.8), 1.0)
	tree(l, Vector3(12.0, y, 114.2), 0.95)
	stall(l, Vector3(10.6, y, 102.2), 0.12, PAINTS[1], 4)
	stall(l, Vector3(-13.0, y, 101.8), -0.08, PAINTS[3], 4)
	sacks(l, Vector3(13.6, y, 101.4), 4)
	PassDressing.crate(l, Vector3(8.0, y, 101.4), 0.3, 0.7)
	MountainDressing._washing(l, Vector3(-21.0, y, 116.6), 0.1)
	MountainDressing._washing(l, Vector3(21.8, y, 114.2), -0.12)
	fountain(l, Vector3(26.0, y, 114.0), Basis(Vector3.UP, -PI * 0.5))
	bench(l, Vector3(-26.0, y, 112.4), Basis(Vector3.UP, PI * 0.5))
	bench(l, Vector3(-10.0, y, 136.0), Basis(Vector3.UP, PI))
	bench(l, Vector3(10.0, y, 136.0), Basis(Vector3.UP, PI))
	for at: Vector3 in [Vector3(-14.4, y, 109.0), Vector3(-14.4, y, 103.0), Vector3(14.3, y, 110.2), Vector3(-14.4, y, 129.2), Vector3(13.4, y, 118.2), Vector3(5.6, y, 135.2), Vector3(-5.6, y, 135.2)]:
		planter(l, at, 0.85)
	for at: Vector3 in [Vector3(-25.4, y, 121.6), Vector3(-24.6, y, 121.2), Vector3(24.6, y, 125.0)]:
		PassDressing.barrel(l, at)
	PassDressing.cart(l, Vector3(22.4, y, 131.0), 0.9)


# --- D. Los Talleres --------------------------------------------------------------------------------

## Taller: nave de piedra y vigas con portón doble (cerrado: no se entra), tragaluz y tejado de pizarra.
static func workshop(l: LevelLayout, at: Vector3, size: Vector3, id: int) -> void:
	var face: float = 1.0 if at.x < 0.0 else -1.0
	var paint: Color = PAINTS[id % PAINTS.size()]
	house(l, at, Basis(), size, face, paint, false)
	var front := Basis(Vector3.UP, face * PI * 0.5)
	var sill: Vector3 = at + Vector3(face * (size.x * 0.5 + 0.12), 0.0, 0.0)
	l._box(sill + Vector3.UP * 1.36, Vector3(4.0, 2.72, 0.14), BEAM, false, front)
	for side: float in [-1.0, 1.0]:
		var leaf: Vector3 = sill + front * Vector3(side * 0.93, 0.0, 0.06)
		for i in 5:
			l._box(leaf + front * Vector3((i - 2) * 0.36, 1.28, 0.03), Vector3(0.34, 2.5, 0.12), StylePalette.WOOD.darkened(0.12 * ((i + id) % 3)), false, front)
		for y: float in [0.5, 2.05]:
			l._box(leaf + front * Vector3(0.0, y, 0.11), Vector3(1.78, 0.17, 0.07), StylePalette.SLATE_DARK, false, front)
		l._box(leaf + front * Vector3(0.0, 1.28, 0.1), Vector3(0.15, 2.2, 0.06), BEAM, false, front * Basis(Vector3.BACK, side * 0.85))
	l._box(sill + front * Vector3(0.0, 1.28, 0.2), Vector3(1.1, 0.12, 0.08), StylePalette.SLATE_DARK, false, front)
	# La viga con su polea, encima del portón.
	l._box(sill + front * Vector3(0.0, size.y + 0.5, 0.8), Vector3(0.22, 0.24, 2.4), BEAM, false, front)
	l._box(sill + front * Vector3(0.0, size.y - 0.4, 1.7), Vector3(0.04, 1.8, 0.04), StylePalette.STRAW.darkened(0.3), false, front)
	l._box(sill + front * Vector3(0.0, size.y - 1.35, 1.7), Vector3(0.16, 0.2, 0.08), StylePalette.SLATE_DARK, false, front)


## Vigas apiladas (choca como un bloque de 4 × 1 × 1,4).
static func beams(l: LevelLayout, at: Vector3) -> void:
	var rng := MountainDressing._rng(at, Vector3.ONE)
	l._box(at + Vector3.UP * 0.48, Vector3(3.7, 0.94, 1.3), BEAM)
	for row in 3:
		for i in 4:
			l._box(at + Vector3(rng.randf_range(-0.15, 0.15), 0.18 + row * 0.33, -0.54 + i * 0.36), Vector3(rng.randf_range(3.9, 4.3), 0.31, 0.33), StylePalette.WOOD.lightened(rng.randf_range(0.0, 0.16)).darkened(rng.randf_range(0.0, 0.12)), false)
	for x: float in [-1.3, 1.3]:
		l._box(at + Vector3(x, 0.52, 0.0), Vector3(0.07, 1.06, 1.52), StylePalette.STRAW.darkened(0.35), false)


## Banco de trabajo contra una pared (el +Z mira hacia fuera), con sus herramientas colgadas y planos.
static func workbench(l: LevelLayout, at: Vector3, turn: Basis) -> void:
	l._box(at + Vector3.UP * 0.84, Vector3(3.0, 0.12, 0.8), StylePalette.WOOD, true, turn)
	for x: float in [-1.3, 1.3]:
		l._box(at + turn * Vector3(x, 0.4, 0.0), Vector3(0.14, 0.8, 0.7), BEAM, true, turn)
	l._box(at + Vector3.UP * 0.25, Vector3(2.6, 0.06, 0.6), StylePalette.WOOD.darkened(0.2), false, turn)
	l._box(at + turn * Vector3(0.0, 1.75, -0.36), Vector3(2.6, 0.9, 0.06), BEAM, false, turn)
	for i in 6:  # Sierras, mazos y escuadras.
		var x: float = -1.05 + i * 0.42
		l._box(at + turn * Vector3(x, 1.72, -0.3), Vector3(0.05, 0.6, 0.05), StylePalette.WOOD, false, turn)
		l._box(at + turn * Vector3(x, 1.48 if i % 2 == 0 else 1.98, -0.29), Vector3(0.24 if i % 3 else 0.12, 0.14, 0.07), StylePalette.SLATE if i % 2 == 0 else StylePalette.WOOD.lightened(0.1), false, turn)
	scroll(l, at + turn * Vector3(-0.6, 0.91, 0.05), turn * Basis(Vector3.UP, 0.15), 0.8)
	for i in 3:
		l._box(at + turn * Vector3(0.7 + i * 0.2, 0.94, 0.1), Vector3(0.1, 0.08, 0.5 - i * 0.1), StylePalette.WOOD.lightened(0.1), false, turn * Basis(Vector3.UP, 0.3 * i))
	bucket(l, at + turn * Vector3(0.4, 0.28, 0.0))


## Un plano desenrollado: la hoja, su borde enrollado y unas líneas de tinta.
static func scroll(l: LevelLayout, at: Vector3, turn: Basis, wide: float) -> void:
	l._box(at, Vector3(wide, 0.012, wide * 0.68), StylePalette.BONE, false, turn)
	l._box(at + turn * Vector3(wide * 0.5, 0.02, 0.0), Vector3(0.05, 0.05, wide * 0.7), StylePalette.BONE.darkened(0.12), false, turn)
	for i in 3:
		l._box(at + turn * Vector3(-wide * 0.05, 0.009, (i - 1) * wide * 0.18), Vector3(wide * (0.7 - 0.15 * i), 0.004, 0.012), StylePalette.SLATE_DARK, false, turn)
	l._box(at + turn * Vector3(-wide * 0.2, 0.009, 0.0), Vector3(0.012, 0.004, wide * 0.5), StylePalette.SLATE_DARK, false, turn)
	l._box(at + turn * Vector3(wide * 0.12, 0.009, 0.0), Vector3(0.012, 0.004, wide * 0.5), StylePalette.SLATE_DARK, false, turn * Basis(Vector3.UP, 0.7))


## Astillero con saetas de asedio: astas largas, punta de hierro y plumas de madera.
static func bolt_rack(l: LevelLayout, at: Vector3, turn: Basis, count: int) -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-0.4, 0.4]:
			l._box(at + turn * Vector3(x, 0.65, z), Vector3(0.12, 1.3, 0.12), BEAM, false, turn)
		for y: float in [0.35, 0.85]:
			l._box(at + turn * Vector3(x, y, 0.0), Vector3(0.1, 0.1, 0.9), BEAM, false, turn)
	l._box(at + turn * Vector3(0.0, 0.6, 0.0), Vector3(2.2, 1.1, 0.7), StylePalette.WOOD.darkened(0.3), true, turn)
	for i in count:
		var spot: Vector3 = at + turn * Vector3(0.03 * sin(i * 2.0), 0.45 + 0.5 * int(i / 4) + 0.06, -0.3 + 0.2 * (i % 4))
		if i / 4 > 0:
			spot += Vector3.UP * 0.22
		l._box(spot, Vector3(3.0, 0.08, 0.08), StylePalette.WOOD.lightened(0.12), false, turn)
		l._box(spot + turn * Vector3(1.6, 0.0, 0.0), Vector3(0.3, 0.13, 0.13), StylePalette.SLATE_DARK, false, turn * Basis(Vector3.RIGHT, PI * 0.25))
		l._box(spot + turn * Vector3(-1.3, 0.0, 0.0), Vector3(0.45, 0.26, 0.02), StylePalette.LEATHER.lightened(0.15), false, turn)


## Grúa de madera: mástil, brazo, tirante y una piedra colgada. Solo choca el pie.
static func crane(l: LevelLayout, at: Vector3, yaw: float, high: float = 7.0) -> void:
	var turn := Basis(Vector3.UP, yaw)
	l._box(at + Vector3.UP * 0.2, Vector3(2.2, 0.4, 2.2), BEAM, true, turn)
	l._box(at + Vector3.UP * high * 0.5, Vector3(0.42, high, 0.42), StylePalette.WOOD, true, turn)
	for i in 4:
		var side := turn * Basis(Vector3.UP, i * PI * 0.5)
		l._box(at + side * Vector3(0.0, 1.15, 0.55), Vector3(0.16, 2.0, 0.16), BEAM, false, side * Basis(Vector3.RIGHT, -0.5))
	l._box(at + turn * Vector3(0.0, high - 0.2, 1.7), Vector3(0.32, 0.34, 6.0), StylePalette.WOOD, false, turn)
	l._box(at + turn * Vector3(0.0, high - 1.15, 1.0), Vector3(0.2, 2.6, 0.2), BEAM, false, turn * Basis(Vector3.RIGHT, 0.85))
	l._box(at + turn * Vector3(0.0, high + 0.35, 0.0), Vector3(0.36, 0.9, 0.36), BEAM, false, turn)
	l._ring(at + turn * Vector3(0.0, high - 0.2, 4.5), 0.34, 0.3, StylePalette.SLATE_DARK, turn * Basis(Vector3.BACK, PI * 0.5))
	l._ring(at + turn * Vector3(0.0, 1.5, 0.36), 0.32, 0.9, StylePalette.STRAW.darkened(0.3), turn * Basis(Vector3.BACK, PI * 0.5))
	l._box(at + turn * Vector3(0.0, (high + 2.6) * 0.5 - 0.2, 4.5), Vector3(0.05, high - 2.6, 0.05), StylePalette.STRAW.darkened(0.3), false, turn)
	l._box(at + turn * Vector3(0.0, 2.05, 4.5), Vector3(1.2, 0.8, 0.8), TRIM, false, turn * Basis(Vector3.UP, 0.25))
	for x: float in [-0.35, 0.35]:
		l._box(at + turn * Vector3(x, 2.05, 4.5), Vector3(0.06, 0.86, 0.86), StylePalette.STRAW.darkened(0.35), false, turn * Basis(Vector3.UP, 0.25))


## Una máquina a medio hacer: el bastidor, dos ruedas puestas, dos en el suelo y las palas del arco sin cuerda.
static func half_machine(l: LevelLayout, at: Vector3, yaw: float) -> void:
	var turn := Basis(Vector3.UP, yaw)
	for x: float in [-0.9, 0.9]:
		l._box(at + turn * Vector3(x, 0.85, 0.0), Vector3(0.28, 0.3, 4.6), StylePalette.WOOD, true, turn)
		for z: float in [-1.6, 1.6]:
			l._box(at + turn * Vector3(x, 0.35, z), Vector3(0.5, 0.7, 0.4), BEAM, false, turn)
	for z: float in [-1.9, 0.0, 1.9]:
		l._box(at + turn * Vector3(0.0, 0.85, z), Vector3(2.0, 0.24, 0.24), BEAM, false, turn)
	for side: float in [-1.0, 1.0]:
		l._box(at + turn * Vector3(side * 0.7, 1.7, 1.5), Vector3(0.2, 1.6, 0.24), StylePalette.WOOD, false, turn)
		l._box(at + turn * Vector3(side * 1.35, 2.35, 1.5), Vector3(1.6, 0.18, 0.2), StylePalette.WOOD.lightened(0.1), false, turn * Basis(Vector3.UP, side * 0.35))
	l._box(at + turn * Vector3(0.0, 2.35, 1.5), Vector3(1.6, 0.26, 0.3), BEAM, false, turn)
	cartwheel(l, at + turn * Vector3(1.2, 0.72, -1.6), turn * Basis(Vector3.UP, PI * 0.5))
	cartwheel(l, at + turn * Vector3(-1.2, 0.72, -1.6), turn * Basis(Vector3.UP, PI * 0.5))
	cartwheel(l, at + turn * Vector3(-2.6, 0.14, 1.0), turn * Basis(Vector3.RIGHT, PI * 0.5))
	cartwheel(l, at + turn * Vector3(-2.4, 0.3, 1.3), turn * Basis(Vector3.RIGHT, PI * 0.5 - 0.15))


## Rueda de carro de 0,7 m; el eje va a lo largo del Z de `turn`.
static func cartwheel(l: LevelLayout, at: Vector3, turn: Basis) -> void:
	for i in 10:
		var spin := turn * Basis(Vector3.BACK, TAU * i / 10.0)
		l._box(at + spin * Vector3(0.0, 0.64, 0.0), Vector3(0.43, 0.13, 0.14), BEAM, false, spin)
		if i % 2 == 0:
			l._box(at + spin * Vector3(0.0, 0.32, 0.0), Vector3(0.07, 0.6, 0.07), StylePalette.WOOD, false, spin)
	l._box(at, Vector3(0.22, 0.22, 0.3), StylePalette.SLATE_DARK, false, turn)


## Fragua contra una pared: hogar de piedra con brasas, campana y yunque.
static func forge(l: LevelLayout, at: Vector3, turn: Basis) -> void:
	l._box(at + Vector3.UP * 0.45, Vector3(1.9, 0.9, 1.1), LevelLayout.FORT, true, turn)
	l._box(at + Vector3.UP * 0.92, Vector3(2.04, 0.1, 1.22), TRIM, false, turn)
	for x: float in [-0.85, 0.85]:
		l._box(at + turn * Vector3(x, 1.5, -0.3), Vector3(0.22, 1.1, 0.4), LevelLayout.FORT, false, turn)
	l._box(at + turn * Vector3(0.0, 2.15, -0.15), Vector3(2.1, 0.36, 1.0), LevelLayout.FORT.darkened(0.1), false, turn)
	l._box(at + turn * Vector3(0.0, 3.1, -0.3), Vector3(0.9, 1.7, 0.6), LevelLayout.FORT.darkened(0.1), false, turn)
	var coals := LitWindow.new().setup(Vector3(1.2, 0.08, 0.6), null)
	coals.transform = Transform3D(turn, at + Vector3.UP * 0.99)
	l._put(coals)
	var stump: Vector3 = at + turn * Vector3(1.9, 0.0, 0.5)
	l._ring(stump + Vector3.UP * 0.28, 0.27, 0.56, BEAM)
	l._box(stump + Vector3.UP * 0.66, Vector3(0.3, 0.2, 0.2), StylePalette.SLATE_DARK, false, turn)
	l._box(stump + Vector3.UP * 0.79, Vector3(0.62, 0.12, 0.24), StylePalette.SLATE, false, turn)


static func shavings(l: LevelLayout, at: Vector3, count: int, spread: float) -> void:
	for i in count:
		var out: float = spread * sqrt(float(i + 1) / count)
		l._box(at + Vector3(cos(i * 2.4) * out, 0.012, sin(i * 2.4) * out), Vector3(0.24, 0.016, 0.06), StylePalette.STRAW.lightened(0.05 * (i % 3)), false, Basis(Vector3.UP, i * 1.9))


static func workshops(l: LevelLayout, y: float) -> void:
	var from_west := Basis(Vector3.UP, PI * 0.5)
	var from_east := Basis(Vector3.UP, -PI * 0.5)
	workbench(l, Vector3(8.45, y, 179.6), from_east)
	workbench(l, Vector3(-21.4, y, 151.0), from_west)
	forge(l, Vector3(8.3, y, 149.8), from_east)
	bolt_rack(l, Vector3(13.6, y, 143.7), Basis(), 8)
	bolt_rack(l, Vector3(-11.0, y, 186.4), Basis(), 7)
	crane(l, Vector3(20.6, y, 164.0), -PI * 0.5)
	half_machine(l, Vector3(-18.0, y, 182.0), 0.2)
	# Un tronco a medio aserrar sobre sus caballetes.
	var saw := Vector3(-16.6, y, 158.2)
	l._batch.add(MountainDressing._cone(0.3, 0.34, 4.4), Transform3D(Basis(Vector3.BACK, PI * 0.5), saw + Vector3.UP * 1.05), BEAM.lightened(0.08))
	for x: float in [-1.4, 1.4]:
		for z: float in [-0.35, 0.35]:
			l._box(saw + Vector3(x, 0.42, z), Vector3(0.12, 0.95, 0.12), StylePalette.WOOD, false, Basis(Vector3.RIGHT, -z * 0.8))
	l._box(saw + Vector3.UP * 0.75, Vector3(3.0, 0.1, 0.12), StylePalette.WOOD, false)
	l._box(saw + Vector3(0.3, 1.45, 0.0), Vector3(0.03, 0.2, 1.5), StylePalette.SLATE, false, Basis(Vector3.RIGHT, 0.12))
	shavings(l, saw + Vector3(0.3, 0.0, 0.0), 22, 1.4)
	shavings(l, Vector3(6.4, y, 179.4), 16, 1.1)
	shavings(l, Vector3(-16.0, y, 180.0), 18, 2.2)
	cartwheel(l, Vector3(8.72, y + 0.7, 156.6), from_east * Basis(Vector3.RIGHT, -0.18))
	cartwheel(l, Vector3(8.62, y + 0.7, 172.2), from_east * Basis(Vector3.RIGHT, -0.18))
	for at: Vector3 in [Vector3(-8.2, y, 147.2), Vector3(-8.4, y, 148.0), Vector3(23.6, y, 159.6), Vector3(23.4, y, 169.0)]:
		PassDressing.barrel(l, at)
	PassDressing.crate(l, Vector3(22.8, y, 185.6), 0.2, 1.0)
	PassDressing.crate(l, Vector3(21.4, y, 185.9), -0.1, 0.8)
	PassDressing.crate(l, Vector3(22.6, y + 1.0, 185.6), 0.5, 0.7)


## El cuarto de Orme, por fuera y por dentro: es ingeniero y tasador; todo está medido, doblado y en su sitio.
static func office(l: LevelLayout, at: Vector3) -> void:
	roof(l, at + Vector3.UP * 3.5, Basis(Vector3.UP, PI * 0.5), 9.0, 8.6, 2.4, 6)
	for side: float in [-1.0, 1.0]:
		l._box(at + Vector3(0.0, 0.25, side * 4.0), Vector3(8.4, 0.5, 0.46), FOOT, false)
		l._box(at + Vector3(0.0, 3.05, side * 4.0), Vector3(8.4, 0.24, 0.44), BEAM, false)
		for x: float in [-4.0, 4.0]:
			l._box(at + Vector3(x, 1.6, side * 4.0), Vector3(0.44, 3.2, 0.44), BEAM, false)
		# El marco de la puerta.
		l._box(at + Vector3(4.0, 1.3, side * 1.06), Vector3(0.44, 2.6, 0.2), BEAM, false)
	l._box(at + Vector3(4.0, 2.72, 0.0), Vector3(0.44, 0.26, 2.3), BEAM, false)
	l._box(at + Vector3(4.0, 3.02, 0.0), Vector3(0.3, 0.36, 2.0), LevelLayout.HOUSE, false)
	for z: float in [-2.5, 2.5]:
		window(l, at + Vector3(4.16, 1.7, z), Basis(Vector3.UP, PI * 0.5), 0.8, 1.1, PAINTS[3], z > 0.0)
	# Suelo de tablas y vigas del techo.
	for i in 16:
		l._box(at + Vector3(0.0, 0.012, -3.6 + i * 0.48), Vector3(7.7, 0.024, 0.45), StylePalette.WOOD.darkened(0.08 + 0.07 * ((i * 5) % 3)), false)
	for x: float in [-2.4, 0.0, 2.4]:
		l._box(at + Vector3(x, 3.08, 0.0), Vector3(0.24, 0.24, 7.7), BEAM, false)
	# La estantería: libros de cuentas, iguales y en fila, y rollos de planos.
	var shelf: Vector3 = at + Vector3(-1.0, 0.0, -3.22)
	for y: float in [0.1, 0.72, 1.34, 1.98]:
		l._box(shelf + Vector3(0.0, y, 0.12), Vector3(3.1, 0.06, 0.34), StylePalette.WOOD.lightened(0.05), false)
	for x: float in [-1.55, 1.55]:
		l._box(shelf + Vector3(x, 1.02, 0.12), Vector3(0.08, 2.04, 0.36), BEAM, false)
	for row in 3:
		for i in 17:
			if (i * 7 + row * 5) % 9 == 0:
				continue
			var tall: float = 0.36 + 0.05 * ((i * 3 + row) % 3)
			var spot: Vector3 = shelf + Vector3(-1.4 + i * 0.174, 0.14 + row * 0.62 + tall * 0.5, 0.14)
			if row == 2 and i > 9:
				l._box(spot + Vector3.UP * (0.02 - tall * 0.3), Vector3(0.1, 0.1, 0.32), StylePalette.BONE.darkened(0.06 * (i % 3)), false)
			else:
				l._box(spot, Vector3(0.13, tall, 0.26), [StylePalette.LEATHER, PAINTS[3], StylePalette.EARTH][(i / 4 + row) % 3], false)
	# La mesa: la hoja con sus pestañas, tintero, vela y un montón de cuentas. La carta queda despejada.
	var desk: Vector3 = at + Vector3(-2.6, 0.0, 0.0)
	l._box(desk + Vector3.UP * 0.88, Vector3(1.34, 0.05, 2.54), StylePalette.WOOD.lightened(0.08), false)
	for z: float in [-0.75, 0.75]:
		l._box(desk + Vector3(0.62, 0.45, z), Vector3(0.02, 0.6, 0.8), BEAM, false)
		l._box(desk + Vector3(0.64, 0.45, z), Vector3(0.03, 0.06, 0.16), StylePalette.SLATE_DARK, false)
	for i in 4:
		l._box(desk + Vector3(-0.2, 0.93 + i * 0.05, -0.85), Vector3(0.34, 0.045, 0.26), [StylePalette.LEATHER, PAINTS[3], StylePalette.EARTH, StylePalette.LEATHER][i], false, Basis(Vector3.UP, 0.1 * i))
	l._ring(desk + Vector3(0.2, 0.95, -0.42), 0.05, 0.08, StylePalette.SLATE_DARK)
	l._box(desk + Vector3(0.2, 1.08, -0.42), Vector3(0.015, 0.24, 0.03), StylePalette.BONE, false, Basis(Vector3.RIGHT, 0.4))
	l._box(desk + Vector3(-1.0, 0.45, 0.0), Vector3(0.45, 0.07, 0.5), StylePalette.WOOD, false)
	l._box(desk + Vector3(-1.2, 0.8, 0.0), Vector3(0.07, 0.8, 0.5), StylePalette.WOOD, false)
	# Los planos clavados en la pared del fondo: la presa, la máquina y el río.
	var wall := Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5)
	for i in 3:
		scroll(l, at + Vector3(-3.82, 1.95, -2.2 + i * 2.2), wall, 1.5 - 0.15 * (i % 2))
	# La maqueta de la máquina, sobre su mesa, al sur.
	var model: Vector3 = at + Vector3(0.6, 0.0, 3.2)
	l._box(model + Vector3.UP * 0.4, Vector3(1.8, 0.8, 0.9), StylePalette.WOOD.darkened(0.15), true)
	l._box(model + Vector3.UP * 0.83, Vector3(1.94, 0.06, 1.04), StylePalette.WOOD, false)
	l._box(model + Vector3.UP * 1.02, Vector3(0.7, 0.16, 0.34), StylePalette.WOOD.lightened(0.15), false)
	l._box(model + Vector3(0.3, 1.2, 0.0), Vector3(0.06, 0.06, 0.8), BEAM, false)
	l._box(model + Vector3(0.0, 1.2, 0.0), Vector3(0.9, 0.05, 0.08), StylePalette.WOOD, false)
	for x: float in [-0.25, 0.25]:
		for z: float in [-0.22, 0.22]:
			l._ring(model + Vector3(x, 0.96, z), 0.1, 0.05, BEAM, Basis(Vector3.RIGHT, PI * 0.5))
	# El catre, hecho.
	var cot: Vector3 = at + Vector3(2.5, 0.0, -3.1)
	l._box(cot + Vector3.UP * 0.25, Vector3(2.2, 0.5, 1.0), BEAM, true)
	l._box(cot + Vector3.UP * 0.55, Vector3(2.1, 0.14, 0.94), PLASTER, false)
	l._box(cot + Vector3(-0.25, 0.6, 0.0), Vector3(1.62, 0.12, 1.0), PAINTS[3], false)
	l._box(cot + Vector3(0.85, 0.67, 0.0), Vector3(0.36, 0.13, 0.6), StylePalette.BONE, false)
	# Fuera: un barril, leña de encofrar y una maceta.
	PassDressing.barrel(l, at + Vector3(4.8, 0.0, 4.6))
	planter(l, at + Vector3(4.9, 0.0, -4.2), 0.85)


# --- E. La Coronación de la presa ------------------------------------------------------------------------

## A poniente, el embalse, casi a ras del camino; a levante, el muro con sus contrafuertes, las compuertas que sueltan
## agua y el río muy abajo. `low`: el nivel del río.
static func dam(l: LevelLayout, y: float, low: float) -> void:
	const LAKE: float = -1.5
	var river := WaterSheet.new().setup(Vector2(420.0, 460.0), 1.1)
	river.position = Vector3(0.0, low + 0.03, 138.0)
	l.add_child(river)
	var lake := WaterSheet.new().setup(Vector2(120.0, 150.0), 0.14, Canal.CLEAN.lightened(0.06))
	lake.position = Vector3(-65.2, y + LAKE, 265.6)
	l.add_child(lake)
	# El dique que lo cierra por el norte, detrás de los tejados.
	var bank := Vector3(-65.0, 0.0, 190.0)
	l._box(bank + Vector3.UP * (y - 0.4 + low) * 0.5, Vector3(121.0, y - 0.4 - low, 2.4), LevelLayout.FORT, false)
	l._box(bank + Vector3.UP * (y - 0.3), Vector3(121.0, 0.3, 2.9), TRIM, false)
	for i in 12:
		l._box(bank + Vector3(-56.0 + i * 10.0, (y - 0.8 + low) * 0.5, -1.6), Vector3(1.6, y - 0.8 - low, 1.6), LevelLayout.FORT.darkened(0.08), false, Basis(Vector3.RIGHT, 0.09))
	for i in 9:  # Contrafuertes del muro, a levante.
		var z: float = 208.6 + i * 3.4
		if i % 3 == 1:
			_sluice(l, Vector3(5.0, y, z), low)
			continue
		l._box(Vector3(6.3, (y + low) * 0.5 - 0.7, z), Vector3(1.7, y - low - 1.0, 1.1), LevelLayout.FORT.darkened(0.06), false, Basis(Vector3.BACK, 0.13))
		l._box(Vector3(5.5, y - 0.5, z), Vector3(1.5, 0.26, 1.3), TRIM, false)
	for side: float in [-1.0, 1.0]:
		l._box(Vector3(side * 5.1, y - 0.2, 217.0), Vector3(0.6, 0.36, 38.0), TRIM.darkened(0.1), false)
		for z: float in [211.0, 220.0, 229.0]:
			_parapet(l, Vector3(side * 4.7, y, z), 5.0)
	_parapet(l, Vector3(-4.7, y, 202.0), 7.0)
	# La escala que mide el agua.
	for i in 8:
		l._box(Vector3(-5.5, y - 0.35 - i * 0.25, 216.0), Vector3(0.05, 0.25, 0.4), StylePalette.BONE if i % 2 == 0 else StylePalette.SLATE_DARK, false)


## Una compuerta: su boca, el agua que cae al río y, arriba, el husillo con que se levanta.
static func _sluice(l: LevelLayout, at: Vector3, low: float) -> void:
	l._box(at + Vector3(0.35, -2.0, 0.0), Vector3(0.9, 3.0, 3.0), TRIM.darkened(0.08), false)
	l._box(at + Vector3(0.62, -2.2, 0.0), Vector3(0.5, 2.2, 2.1), StylePalette.SLATE_DARK, false)
	l._box(at + Vector3(0.75, -1.5, 0.0), Vector3(0.5, 1.2, 2.0), StylePalette.WOOD.darkened(0.2), false)
	l._put(WaterSheet.new().fall(at + Vector3(1.05, -2.3, 0.0), 1.9, at.y - 2.3 - low, Vector3.RIGHT))
	for i in 7:  # La espuma del pie.
		clump(l, Vector3(at.x + 1.3 + 0.4 * (i % 3), low + 0.1, at.z - 1.2 + i * 0.4), Vector3(0.9, 0.4, 0.8), Color("8b979a"), Basis(Vector3.UP, i * 1.1))
	for side: float in [-1.0, 1.0]:
		l._box(at + Vector3(0.75, 0.6, side * 0.95), Vector3(0.2, 3.2, 0.2), BEAM, false)
	l._box(at + Vector3(0.75, 2.2, 0.0), Vector3(0.26, 0.26, 2.4), BEAM, false)
	l._box(at + Vector3(0.75, 0.8, 0.0), Vector3(0.1, 3.6, 0.1), StylePalette.SLATE_DARK, false)
	l._ring(at + Vector3(0.75, 1.5, 0.0), 0.5, 0.07, StylePalette.SLATE_DARK)


## Remate de un trozo de pretil: albardilla de piezas, y los extremos rotos con piedras caídas.
static func _parapet(l: LevelLayout, at: Vector3, long: float) -> void:
	var rng := MountainDressing._rng(at, Vector3.ONE * long)
	var count: int = int(long / 1.1)
	for i in count:
		if (i == 0 or i == count - 1) and rng.randf() < 0.5:
			continue
		l._box(at + Vector3(0.0, 1.06, -long * 0.5 + long * (i + 0.5) / count), Vector3(0.78, 0.16, long / count - 0.05), TRIM.darkened(rng.randf_range(0.0, 0.14)), false)
	for end: float in [-1.0, 1.0]:
		for i in 3:
			var size := Vector3(0.34, 0.24, 0.42) * rng.randf_range(0.7, 1.25)
			l._box(at + Vector3(rng.randf_range(-0.22, 0.22), size.y * 0.45, end * (long * 0.5 + 0.2 + 0.32 * i)), size, LevelLayout.FORT.darkened(rng.randf_range(0.0, 0.2)), false, Basis(Vector3.UP, rng.randf() * 3.0))


# --- F. El Patio de la Máquina -----------------------------------------------------------------------------

## Torre de esquina, por fuera del patio, con tejado de pizarra.
static func tower(l: LevelLayout, at: Vector3, low: float, high: float) -> void:
	l._box(Vector3(at.x, (low + high) * 0.5, at.z), Vector3(5.4, high - low, 5.4), LevelLayout.FORT, false)
	for y: float in [at.y + 8.1, high]:
		l._box(Vector3(at.x, y, at.z), Vector3(6.0, 0.34, 6.0), TRIM, false)
	for i in 4:
		var side := Basis(Vector3.UP, i * PI * 0.5)
		var face: Vector3 = Vector3(at.x, high - 1.9, at.z) + side * Vector3(0.0, 0.0, 2.72)
		for x: float in [-1.2, 1.2]:
			l._box(face + side * Vector3(x, 0.0, 0.0), Vector3(0.6, 1.5, 0.1), StylePalette.SLATE_DARK, false, side)
			l._box(face + side * Vector3(x, 0.85, 0.02), Vector3(0.9, 0.2, 0.16), TRIM, false, side)
	var cap := CylinderMesh.new()
	cap.top_radius = 0.0
	cap.bottom_radius = 4.6
	cap.height = 4.2
	cap.radial_segments = 4
	cap.rings = 1
	l._batch.add(cap, Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3(at.x, high + 2.25, at.z)), TILES)
	l._box(Vector3(at.x, high + 4.7, at.z), Vector3(0.12, 1.2, 0.12), StylePalette.SLATE_DARK, false)


## El patio (`at`, el centro; `half`, media anchura): todo lo de Orme, contra los muros y sin estorbar el duelo.
static func yard(l: LevelLayout, at: Vector3, half: float, low: float) -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			tower(l, at + Vector3(x * (half + 2.5), 0.0, z * (half + 2.5)), low, at.y + 11.5)
	paving(l, Rect2(at.x - half, at.z - half, half * 2.0, half * 2.0), at.y)
	# Las marcas de tiro en el suelo: líneas cada cuatro metros desde la máquina, y los ángulos.
	for i in 5:
		l._box(at + Vector3(0.0, 0.012, 1.0 - i * 4.0), Vector3(2.0 + i * 1.6, 0.02, 0.12), StylePalette.BONE.darkened(0.2), false)
	for side: float in [-1.0, 1.0]:
		l._box(at + Vector3(side * 2.6, 0.01, -8.0), Vector3(0.1, 0.018, 18.0), StylePalette.BONE.darkened(0.3), false, Basis(Vector3.UP, side * -0.2))
	# La galería de madera, en alto, sobre los muros de poniente y levante.
	for side: float in [-1.0, 1.0]:
		var x: float = side * (half - 0.75)
		l._box(at + Vector3(x, 5.0, 0.0), Vector3(1.5, 0.14, half * 2.0), StylePalette.WOOD, false)
		l._box(at + Vector3(side * (half - 1.45), 5.95, 0.0), Vector3(0.1, 0.1, half * 2.0), BEAM, false)
		for i in 11:
			var z: float = -half + 0.4 + i * (half * 2.0 - 0.8) / 10.0
			l._box(at + Vector3(side * (half - 1.45), 5.5, z), Vector3(0.12, 1.0, 0.12), BEAM, false)
			l._box(at + Vector3(side * (half - 0.7), 4.45, z), Vector3(0.14, 1.7, 0.14), BEAM, false, Basis(Vector3.BACK, side * -0.85))
			l._box(at + Vector3(side * (half - 0.7), 4.86, z), Vector3(1.4, 0.16, 0.16), BEAM, false)
	# Contra los muros: saetas, tablones, ruedas, planos y barriles.
	for side: float in [-1.0, 1.0]:
		var inward := Basis(Vector3.UP, -side * PI * 0.5)
		var wall_x: float = side * (half - 0.35)
		for i in 9:
			l._box(at + Vector3(wall_x, 1.35 + 0.1 * sin(i * 2.0), 2.4 + i * 0.36), Vector3(0.1, 2.7 + 0.2 * sin(i * 3.0), 0.3), StylePalette.WOOD.darkened(0.08 * (i % 3)), false, Basis(Vector3.BACK, side * 0.13))
		cartwheel(l, at + Vector3(wall_x, 0.72, -9.4), inward * Basis(Vector3.RIGHT, -0.2))
		cartwheel(l, at + Vector3(wall_x, 0.72, -11.1), inward * Basis(Vector3.RIGHT, -0.2))
		for i in 6:
			l._box(at + Vector3(side * (half - 0.25), 1.0 + (i % 2) * 0.35, 7.0 + i * 0.32), Vector3(0.12, 2.0, 0.12), StylePalette.WOOD.lightened(0.1), false, Basis(Vector3.BACK, side * 0.08))
			l._box(at + Vector3(side * (half - 0.17), 2.15 + (i % 2) * 0.35, 7.0 + i * 0.32), Vector3(0.18, 0.34, 0.18), StylePalette.SLATE_DARK, false, Basis(Vector3.UP, PI * 0.25))
	for x: float in [-16.0, 9.5]:
		var board: Vector3 = at + Vector3(x, 2.0, half - 0.12)
		l._box(board, Vector3(3.4, 2.0, 0.1), BEAM, false)
		scroll(l, board + Vector3(-0.75, 0.1, -0.07), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, PI * 0.5), 1.5)
		scroll(l, board + Vector3(0.85, -0.1, -0.07), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, PI * 0.5), 1.25)
	for spot: Vector3 in [Vector3(-18.9, 0, -18.8), Vector3(-18.0, 0, -19.1), Vector3(18.9, 0, -18.9), Vector3(18.8, 0, 18.7), Vector3(-19.0, 0, 18.6)]:
		PassDressing.barrel(l, at + spot)
	for i in 10:  # Contrapesos de piedra, en montón, en la esquina.
		l._box(at + Vector3(17.2 + (i % 3) * 0.6 + 0.3 * int(i / 6), 0.25 + 0.46 * int(i / 6), 17.6 + 0.62 * (int(i / 3) % 2)), Vector3(0.52, 0.46, 0.52), TRIM.darkened(0.07 * (i % 3)), false, Basis(Vector3.UP, 0.1 * sin(i * 3.0)))
