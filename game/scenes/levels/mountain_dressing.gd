class_name MountainDressing
extends RefCounted
## Viste la Montaña Alta (Acto II) igual que PassDressing viste el Paso: solo lo que se ve. Nada de aquí choca, así que
## no cambia el camino, los combates ni las distancias. Una función por zona; todo se funde con el nivel (BlockBatch).

const SNOW_CAP := Color("a4a9ac")  ## Nieve limpia, encima de rocas y tejados: un punto más clara que la del suelo.
const SNOW_SHADE := Color("7b8186")  ## Nieve en hondo, venteada.


# --- El Puerto y el Mirador ------------------------------------------------------

static func port(l: LevelLayout) -> void:
	# El refugio de los arrieros, junto a la fogata: leña, un trineo a medio cargar y dos bultos.
	_woodpile(l, Vector3(-13.0, 0.0, 94.0), PI * 0.5)
	sled(l, Vector3(-11.4, 0.0, 86.6), 0.5, true)
	PassDressing.barrel(l, Vector3(-13.1, 0.0, 97.4))
	# Marcas del camino: mojones de piedras y varas altas, para no perderlo cuando nieva.
	for at: Vector3 in [Vector3(3.4, 0, 88.0), Vector3(-3.6, 0, 73.6), Vector3(3.8, 0, 63.6)]:
		cairn(l, at)
	for z: float in [94.0, 83.0, 70.0]:
		_snow_pole(l, Vector3(-2.6, 0.0, z))
	# Lo que dejó el trampero: pieles puestas a secar y cepos rotos.
	_hide_rack(l, Vector3(11.8, 0.0, 68.0), 0.2)
	for at: Vector3 in [Vector3(-12.2, 0, 65.0), Vector3(12.0, 0, 88.0), Vector3(-10.6, 0, 70.6)]:
		pine(l, at, 0.8 + 0.1 * absf(sin(at.x)))


static func lookout(l: LevelLayout, y: float) -> void:
	# El puesto de los guardias: un paravientos de tablas, un banco y sus lanzas.
	for i in 6:
		l._box(Vector3(-11.6, y + 0.85, 30.4 - i * 0.62), Vector3(0.07, 1.7 + 0.12 * sin(i * 2.3), 0.56), StylePalette.WOOD.darkened(0.06 * (i % 3)), false, Basis(Vector3.RIGHT, 0.03 * sin(i * 1.9)))
	l._box(Vector3(-11.2, y + 0.42, 28.8), Vector3(0.36, 0.08, 1.8), StylePalette.WOOD, false)
	for z: float in [28.1, 29.5]:
		l._box(Vector3(-11.2, y + 0.2, z), Vector3(0.3, 0.4, 0.1), StylePalette.WOOD, false)
	PassDressing.barrel(l, Vector3(-11.3, y, 32.0))
	for i in 3:
		l._box(Vector3(11.7, y + 1.1, 30.0 + i * 0.4), Vector3(0.05, 2.3, 0.05), StylePalette.WOOD, false, Basis(Vector3.BACK, -0.14))
		l._box(Vector3(11.87, y + 2.33, 30.0 + i * 0.4), Vector3(0.03, 0.28, 0.09), StylePalette.STEEL.darkened(0.3), false, Basis(Vector3.BACK, -0.14))
	cairn(l, Vector3(3.6, y, 40.4))
	pine(l, Vector3(-10.6, y, 41.6), 0.85)


## Lo que le falta a un puente colgante: los cables de abajo, los tirantes y tablas de distinto tono, con nieve.
static func bridge(l: LevelLayout, from: Vector3, length: float, width: float) -> void:
	var rng := _rng(from, Vector3(length, width, 0.0))
	for i in int(length / 0.8):
		var z: float = -0.4 - i * 0.8 - 0.4
		if z < -length:
			break
		l._box(from + Vector3(0.0, 0.004, z), Vector3(width + rng.randf_range(-0.1, 0.16), 0.02, 0.7), StylePalette.WOOD.darkened(rng.randf_range(0.0, 0.25)), false)
		if rng.randf() < 0.45:
			var side: float = 1.0 if rng.randf() < 0.5 else -1.0
			l._box(from + Vector3(side * width * 0.42, 0.024, z), Vector3(rng.randf_range(0.2, 0.6), 0.02, 0.62), LevelLayout.SNOW, false)
	for side: float in [-1.0, 1.0]:
		var x: float = side * (width * 0.5 + 0.05)
		for i in int(length / 1.6) + 1:
			l._box(from + Vector3(x, 0.5, -i * 1.6), Vector3(0.03, 1.1, 0.03), StylePalette.LEATHER, false)
		l._box(from + Vector3(x, -0.34, -length * 0.5), Vector3(0.09, 0.09, length + 0.6), StylePalette.LEATHER, false)
		for z: float in [0.6, -length - 0.6]:
			l._box(from + Vector3(x, 1.64, z), Vector3(0.32, 0.08, 0.32), SNOW_CAP, false)
			for k in 3:  # La cuerda enrollada en el poste.
				l._ring(from + Vector3(x, 0.98 + 0.07 * k, z), 0.17, 0.06, StylePalette.LEATHER)


# --- Alto Refugio ---------------------------------------------------------------

## El pueblo sano: aquí la ropa tendida tiene color, hay comida en la mesa y un muñeco de nieve a medio hacer. Todo lo
## contrario que la aldea del Paso (docs/11). Nada en la calle ni en el camino de quienes huyen.
static func refuge(l: LevelLayout, y: float, houses: Array) -> void:
	for i in houses.size():
		var at: Vector3 = houses[i][0]
		var basis := Basis(Vector3.UP, houses[i][1])
		var face: float = -1.0 if at.x > 0.0 else 1.0
		PassDressing.house(l, at, basis, face, false)
		_snowy_roof(l, at, basis, face)
		for z: float in [-1.0, 1.0]:  # La leña del invierno, contra la pared.
			_woodpile(l, at + basis * Vector3(z * 1.2, 0.0, 3.5 if i % 2 == 0 else -3.5), houses[i][1])
		# El umbral barrido y una pala apoyada.
		l._box(at + basis * Vector3(face * 3.8, 0.02, 0.0), Vector3(1.5, 0.03, 1.7), LevelLayout.SNOW_PATH, false, basis)
		var shovel := basis * Basis(Vector3.BACK, face * 0.2)
		l._box(at + basis * Vector3(face * 3.2, 0.75, 1.05), Vector3(0.05, 1.5, 0.05), StylePalette.WOOD, false, shovel)
		l._box(at + basis * Vector3(face * 3.36, 0.18, 1.05), Vector3(0.04, 0.36, 0.3), StylePalette.WOOD.darkened(0.3), false, shovel)
	# El pozo: postes, tejadillo nevado y cuerda.
	var well := Vector3(3.6, y, -17.0)
	for side: float in [-1.0, 1.0]:
		l._box(well + Vector3(side * 1.0, 1.25, 0.0), Vector3(0.14, 2.5, 0.14), StylePalette.WOOD, false)
		var slope := Basis(Vector3.FORWARD, side * 0.5)
		l._box(well + Vector3(side * 0.62, 2.62, 0.0), Vector3(1.45, 0.08, 1.5), StylePalette.LEATHER, false, slope)
		l._box(well + Vector3(side * 0.62, 2.7, 0.0), Vector3(1.36, 0.12, 1.42), SNOW_CAP, false, slope)
	l._box(well + Vector3(0.0, 2.1, 0.0), Vector3(2.0, 0.12, 0.12), StylePalette.WOOD, false)
	l._box(well + Vector3(0.2, 1.5, 0.0), Vector3(0.03, 1.2, 0.03), StylePalette.LEATHER, false)
	# La ropa tendida: de colores apagados, pero de colores.
	_washing(l, Vector3(-9.6, y, -15.8), 0.25)
	_washing(l, Vector3(21.5, y, -17.5), -0.5)
	# La mesa de fuera, con la comida a medias.
	var table := Vector3(9.4, y, -18.4)
	var turn := Basis(Vector3.UP, 0.2)
	l._box(table + Vector3.UP * 0.78, Vector3(1.9, 0.07, 0.85), StylePalette.WOOD, false, turn)
	for side: float in [-1.0, 1.0]:
		l._box(table + turn * Vector3(side * 0.75, 0.38, 0.0), Vector3(0.1, 0.76, 0.7), StylePalette.WOOD, false, turn)
		l._box(table + turn * Vector3(0.0, 0.42, side * 0.8), Vector3(1.7, 0.06, 0.28), StylePalette.WOOD.darkened(0.15), false, turn)
		l._box(table + turn * Vector3(side * 0.6, 0.2, side * 0.8), Vector3(0.1, 0.4, 0.24), StylePalette.WOOD, false, turn)
	for bowl: Vector2 in [Vector2(-0.6, 0.2), Vector2(0.0, -0.22), Vector2(0.55, 0.2)]:
		l._ring(table + turn * Vector3(bowl.x, 0.85, bowl.y), 0.11, 0.07, StylePalette.EARTH)
		l._ring(table + turn * Vector3(bowl.x, 0.887, bowl.y), 0.09, 0.006, StylePalette.BONE)
	l._box(table + turn * Vector3(0.25, 0.86, -0.1), Vector3(0.34, 0.1, 0.17), Color("a07a4a"), false, turn)  # Una hogaza.
	_snowman(l, Vector3(8.6, y, -22.4))
	sled(l, Vector3(10.2, y, -22.9), 1.1, false)
	# El tajo: un tocón con el hacha y las astillas.
	var block := Vector3(20.5, y, -11.0)
	l._ring(block + Vector3.UP * 0.25, 0.32, 0.5, StylePalette.WOOD.darkened(0.2))
	l._box(block + Vector3(0.12, 0.82, 0.0), Vector3(0.05, 0.75, 0.05), StylePalette.WOOD, false, Basis(Vector3.BACK, -0.45))
	l._box(block + Vector3(-0.03, 0.55, 0.0), Vector3(0.2, 0.13, 0.04), StylePalette.SLATE, false, Basis(Vector3.BACK, -0.45))
	for i in 7:
		l._box(block + Vector3(0.75 * cos(i * 2.1), 0.05, 0.75 * sin(i * 2.1)), Vector3(0.3, 0.09, 0.1), StylePalette.WOOD, false, Basis(Vector3.UP, i * 1.3))
	for at: Vector3 in [Vector3(-11.2, y, -28.4), Vector3(10.2, y, -5.2), Vector3(18.7, y, -22.8)]:
		PassDressing.barrel(l, at)
		l._ring(at + Vector3.UP * 1.05, 0.36, 0.09, SNOW_CAP)
	# Pinos en los rincones.
	for at: Vector3 in [Vector3(-24.6, y, -3.0), Vector3(-24.4, y, -30.0), Vector3(-22.0, y, -41.8), Vector3(32.4, y, -4.0), Vector3(32.0, y, -24.0), Vector3(24.0, y, -33.5), Vector3(19.0, y, -42.4)]:
		pine(l, at, 0.9 + 0.25 * absf(sin(at.x + at.z)))


static func _snowy_roof(l: LevelLayout, at: Vector3, basis: Basis, face: float) -> void:
	for side: float in [-1.0, 1.0]:
		var slope := basis * Basis(Vector3.FORWARD, side * 0.6)
		l._box(at + basis * Vector3(side * 1.52, 4.4, 0.0) + slope * Vector3(0.0, 0.2, 0.0), Vector3(3.5, 0.2, 6.3), SNOW_CAP, false, slope)
		for i in 4:  # El borde, que cuelga desigual.
			l._box(at + basis * Vector3(side * 1.52, 4.4, 0.0) + slope * Vector3(side * 1.78, 0.14, -2.4 + i * 1.6), Vector3(0.3, 0.26, 1.2 + 0.3 * sin(i * 2.0 + at.x)), SNOW_CAP, false, slope)
	l._box(at + basis * Vector3(0.0, 5.53, 0.0), Vector3(0.7, 0.2, 6.3), SNOW_CAP, false, basis)
	l._box(at + basis * Vector3(-face * 1.2, 6.13, 1.6), Vector3(0.76, 0.1, 0.76), SNOW_CAP, false, basis)


## Boca de la chimenea de una casa de PassDressing.house: de ahí sale el humo.
static func chimney_of(at: Vector3, yaw: float) -> Vector3:
	var face: float = -1.0 if at.x > 0.0 else 1.0
	return at + Basis(Vector3.UP, yaw) * Vector3(-face * 1.2, 6.2, 1.6)


static func _washing(l: LevelLayout, at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	for side: float in [-1.0, 1.0]:
		l._box(at + basis * Vector3(side * 2.2, 1.0, 0.0), Vector3(0.12, 2.0, 0.12), StylePalette.WOOD, false, basis)
	l._box(at + Vector3.UP * 1.9, Vector3(4.4, 0.03, 0.03), StylePalette.LEATHER, false, basis)
	var colors: Array[Color] = [StylePalette.MOSS.lightened(0.15), StylePalette.WOOD.lightened(0.12), StylePalette.STONE, StylePalette.MOSS]
	for i in 4:
		l._batch.cloth(at + basis * Vector3(-1.55 + i * 1.02, 1.9, 0.0), Vector2([0.8, 0.45, 0.7, 0.42][i], [1.1, 0.6, 1.2, 0.6][i]), colors[i], basis)


## El muñeco de nieve que alguien no terminó: dos bolas, una bufanda y la cabeza todavía en el suelo.
static func _snowman(l: LevelLayout, at: Vector3) -> void:
	for ball: Array in [[Vector3(0.0, 0.38, 0.0), 0.46], [Vector3(0.0, 0.98, 0.0), 0.33], [Vector3(0.95, 0.2, 0.35), 0.23]]:
		var mesh := SphereMesh.new()
		mesh.radius = ball[1]
		mesh.height = float(ball[1]) * 1.9
		mesh.radial_segments = 10
		mesh.rings = 5
		l._batch.add(mesh, Transform3D(Basis(), at + ball[0]), SNOW_CAP)
	l._ring(at + Vector3.UP * 1.24, 0.2, 0.09, StylePalette.MOSS.lightened(0.1))
	for side: float in [-1.0, 1.0]:
		l._box(at + Vector3(side * 0.5, 1.1, 0.0), Vector3(0.6, 0.03, 0.03), StylePalette.WOOD.darkened(0.3), false, Basis(Vector3.BACK, side * 0.4))


# --- El Colladito, el rellano y el atajo ------------------------------------------

static func high_pass(l: LevelLayout, y: float) -> void:
	# El control de los guardias: caballetes a los lados del camino y un cajón.
	for spot: Array in [[Vector3(-4.6, y, -66.0), 0.3], [Vector3(5.0, y, -67.4), -0.25]]:
		_barrier(l, spot[0], spot[1])
	# El rincón del muchacho, tras su peñasco: una manta, un hatillo y un fuego que no se atrevió a encender.
	var nook := Vector3(-16.6, y, -84.6)
	l._box(nook + Vector3.UP * 0.05, Vector3(0.9, 0.07, 1.9), StylePalette.MOSS.darkened(0.1), false, Basis(Vector3.UP, 0.3))
	l._box(nook + Vector3(0.1, 0.16, -0.85), Vector3(0.5, 0.2, 0.32), StylePalette.BONE.darkened(0.15), false, Basis(Vector3.UP, 0.5))
	for i in 5:
		l._box(nook + Vector3(1.5, 0.08 + 0.03 * i, -0.4), Vector3(0.6, 0.07, 0.07), StylePalette.WOOD.darkened(0.2), false, Basis(Vector3.UP, i * 1.25))
	cairn(l, Vector3(3.0, y, -88.6))
	for at: Vector3 in [Vector3(-18.0, y, -65.0), Vector3(-18.2, y, -76.0), Vector3(18.2, y, -78.0), Vector3(17.0, y, -89.0)]:
		pine(l, at, 0.75 + 0.2 * absf(sin(at.z)))


static func landing(l: LevelLayout, y: float) -> void:
	# Aquí trabaja el trampero: su banco, cepos sin montar colgados y pieles.
	var bench := Vector3(-12.6, y, -125.0)
	l._box(bench + Vector3.UP * 0.8, Vector3(0.8, 0.09, 2.4), StylePalette.WOOD, false)
	for z: float in [-1.0, 1.0]:
		l._box(bench + Vector3(0.0, 0.4, z), Vector3(0.6, 0.8, 0.12), StylePalette.WOOD.darkened(0.15), false)
	for i in 3:
		_iron_ring(l, bench + Vector3(0.05 * i, 0.88, -0.7 + i * 0.7), Basis())
	for side: float in [-1.0, 1.0]:
		l._box(Vector3(-13.4, y + 1.1, -120.6 + side * 1.1), Vector3(0.1, 2.2, 0.1), StylePalette.WOOD, false)
	l._box(Vector3(-13.4, y + 2.0, -120.6), Vector3(0.09, 0.09, 2.4), StylePalette.WOOD, false)
	for i in 3:
		l._box(Vector3(-13.35, y + 1.78, -121.3 + i * 0.7), Vector3(0.03, 0.4, 0.03), StylePalette.LEATHER, false)
		_iron_ring(l, Vector3(-13.3, y + 1.32, -121.3 + i * 0.7), Basis(Vector3.BACK, PI * 0.5))
	_hide_rack(l, Vector3(-11.6, y, -130.2), 0.35)
	cairn(l, Vector3(3.4, y, -128.4))
	for at: Vector3 in [Vector3(-12.4, y, -114.6), Vector3(14.6, y, -130.4), Vector3(32.0, y, -126.6)]:
		pine(l, at, 0.8)


# --- La Atalaya ---------------------------------------------------------------------

## El sitio de Ilse. Todo contra las paredes, fuera del duelo: su cobertizo, lo que caza y el banco desde el que vigila.
static func crag(l: LevelLayout, y: float) -> void:
	# El cobertizo, en el rincón noroeste: techo inclinado de ramas, con nieve, y el camastro.
	var home := Vector3(-16.6, y, -168.8)
	for x: float in [-1.7, 1.7]:
		l._box(home + Vector3(x, 1.15, 1.5), Vector3(0.13, 2.3, 0.13), StylePalette.WOOD, false)
		l._box(home + Vector3(x, 0.65, -1.2), Vector3(0.13, 1.3, 0.13), StylePalette.WOOD, false)
	var slope := Basis(Vector3.RIGHT, -0.36)
	for i in 9:
		l._box(home + Vector3(-1.9 + i * 0.475, 1.84, 0.15), Vector3(0.4, 0.09, 3.5), StylePalette.WOOD.darkened(0.08 * (i % 3)), false, slope)
	l._box(home + Vector3(0.0, 1.97, 0.05), Vector3(4.1, 0.16, 3.2), SNOW_CAP, false, slope)
	l._box(home + Vector3(-0.8, 0.2, -0.2), Vector3(1.0, 0.4, 2.0), StylePalette.WOOD.darkened(0.2), false)
	l._box(home + Vector3(-0.8, 0.44, -0.1), Vector3(0.94, 0.1, 1.8), StylePalette.LEATHER.lightened(0.15), false)
	# Fuera, el haz de flechas y el fuego apagado: no quiere que la vean.
	for i in 7:
		var lean := Basis(Vector3.BACK, 0.12 * (i - 3)) * Basis(Vector3.RIGHT, 0.08 * sin(i * 2.0))
		l._box(home + Vector3(1.0 + 0.05 * i, 0.5, 1.0), Vector3(0.025, 0.95, 0.025), StylePalette.WOOD, false, lean)
		l._box(home + Vector3(1.0 + 0.05 * i, 0.5, 1.0) + lean * Vector3(0.0, 0.42, 0.0), Vector3(0.07, 0.14, 0.02), StylePalette.BONE, false, lean)
	for i in 7:
		var turn := Basis(Vector3.UP, i * TAU / 7.0)
		l._box(home + Vector3(2.9, 0.09, 0.6) + turn * Vector3(0.5, 0.0, 0.0), Vector3(0.24, 0.2, 0.28), LevelLayout.ROCK, false, turn)
	l._ring(home + Vector3(2.9, 0.03, 0.6), 0.42, 0.05, StylePalette.SLATE_DARK.darkened(0.3))
	# La caza, y los blancos donde practica.
	_hide_rack(l, Vector3(-18.4, y, -163.4), PI * 0.5)
	for at: Vector3 in [Vector3(18.6, y, -160.0), Vector3(18.6, y, -157.4)]:
		_target(l, at)
	# El banco de la entrada.
	var seat := Vector3(16.8, y, -134.0)
	l._box(seat + Vector3.UP * 0.45, Vector3(2.2, 0.12, 0.45), StylePalette.WOOD, false)
	for side: float in [-1.0, 1.0]:
		l._box(seat + Vector3(side * 0.85, 0.2, 0.0), Vector3(0.3, 0.42, 0.4), LevelLayout.ROCK, false)
	for at: Vector3 in [Vector3(18.2, y, -169.8), Vector3(-18.0, y, -134.4), Vector3(-18.4, y, -150.0)]:
		pine(l, at, 0.95)


## Peñasco de siete caras (los del duelo): se le ponen lascas y nieve sin salirse casi de su tamaño.
static func crag_rock(radius: float, tall: float, id: int) -> ArrayMesh:
	var rng := _rng(Vector3(id, tall, radius), Vector3.ZERO)
	var parts: Array = [[_cone(radius * 0.6, radius * 0.98, tall), Transform3D(), LevelLayout.ROCK]]
	for i in 7:
		var turn := Basis(Vector3.UP, i * TAU / 7.0 + rng.randf_range(-0.2, 0.2))
		var high: float = tall * rng.randf_range(0.5, 1.02)
		var lean := turn * Basis(Vector3.BACK, 0.16)
		parts.append([_slab(Vector3(radius * 0.7, high, radius * rng.randf_range(0.8, 1.05))), Transform3D(lean, turn * Vector3(radius * 0.56, (high - tall) * 0.5, 0.0)), LevelLayout.ROCK.darkened(rng.randf_range(0.0, 0.2))])
		parts.append([_slab(Vector3(radius * 0.62, 0.14, radius * 0.8)), Transform3D(lean, turn * Vector3(radius * 0.56, high - tall * 0.5, 0.0) - lean.x * high * 0.07), SNOW_CAP])
	parts.append([_cone(radius * 0.4, radius * 0.62, 0.3), Transform3D(Basis(), Vector3.UP * tall * 0.52), SNOW_CAP])
	parts.append([_cone(radius * 0.9, radius * 1.3, 0.3), Transform3D(Basis(), Vector3.DOWN * (tall * 0.5 - 0.08)), LevelLayout.SNOW])
	return BlockBatch.merge(parts)


# --- Roca y nieve ---------------------------------------------------------------

## Peñascos a lo largo de una pared, con nieve en lo alto y amontonada al pie. Sobresalen menos de medio metro.
static func cliff(l: LevelLayout, from: Vector3, to: Vector3, height: float) -> void:
	var rng := _rng(from, to)
	var run: Vector3 = to - from
	var along: Vector3 = run.normalized()
	var yaw: float = atan2(-along.z, along.x)
	l._box((from + to) * 0.5 + Vector3.UP * (height + 0.1), Vector3(run.length(), 0.24, 1.3), SNOW_CAP, false, Basis(Vector3.UP, yaw))
	var at: float = rng.randf_range(0.4, 1.4)
	while at < run.length() - 0.4:
		var wide: float = rng.randf_range(2.0, 3.8)
		var tall: float = height * (rng.randf_range(1.05, 1.3) if rng.randf() < 0.3 else rng.randf_range(0.3, 0.95))
		var deep: float = rng.randf_range(1.2, 1.7)
		var turn := Basis(Vector3.UP, yaw + rng.randf_range(-0.12, 0.12)) * Basis(Vector3.BACK, rng.randf_range(-0.15, 0.15))
		var foot: Vector3 = from + along * at
		l._box(foot + Vector3.UP * (tall * 0.5 - 0.1), Vector3(wide, tall, deep), LevelLayout.CLIFF.lightened(rng.randf_range(0.0, 0.12)), false, turn)
		l._box(foot + turn * Vector3(0.0, tall - 0.06, 0.0), Vector3(wide * 0.94, 0.2, deep * 0.96), SNOW_CAP, false, turn)
		# El ventisquero del pie: un montón redondeado, que la pared no corte la nieve en línea recta.
		drift(l, foot, Vector3(wide * rng.randf_range(1.2, 1.9), rng.randf_range(0.3, 0.75), deep + rng.randf_range(1.0, 2.2)), yaw + rng.randf_range(-0.15, 0.15))
		at += wide * rng.randf_range(0.75, 1.3)
	# Pinos asomados en lo alto: rompen la línea del borde contra el cielo.
	at = rng.randf_range(1.5, 6.0)
	while at < run.length() - 1.0:
		pine(l, from + along * at + Vector3.UP * (height - 0.1), rng.randf_range(0.8, 1.45))
		at += rng.randf_range(1.6, 2.6) if rng.randf() < 0.4 else rng.randf_range(5.0, 11.0)


## Montón de nieve a medio enterrar, de `size` a la vista. Solo de adorno: pegado a paredes y rocas, sin pasar del tobillo donde se pisa.
static func drift(l: LevelLayout, at: Vector3, size: Vector3, yaw: float) -> void:
	var dome := SphereMesh.new()
	dome.radius = 0.5
	dome.height = 1.0
	dome.radial_segments = 10
	dome.rings = 5
	l._batch.add(dome, Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(size.x, size.y * 2.0, size.z)), at), LevelLayout.SNOW)


## Una rampa entre paredes: la nieve se come los lados, con piedras, huellas y varas que marcan la subida.
static func slope(l: LevelLayout, from: Vector3, to: Vector3, width: float) -> void:
	var rng := _rng(from, to)
	var run: Vector3 = to - from
	var side: Vector3 = run.normalized().cross(Vector3.UP).normalized()
	var basis := Basis(side, side.cross(run.normalized()), -run.normalized())
	var at: float = 0.6
	while at < run.length() - 0.6:
		var spot: Vector3 = from + run.normalized() * at
		for s: float in [-1.0, 1.0]:
			var wide: float = rng.randf_range(1.0, 2.5)
			l._box(spot + side * s * (width * 0.5 - wide * 0.4) + basis.y * 0.02, Vector3(wide, 0.02, rng.randf_range(1.4, 2.6)), LevelLayout.SNOW, false, basis * Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)))
		if rng.randf() < 0.5:
			var size: float = rng.randf_range(0.15, 0.45)
			var stone: Vector3 = spot + side * (width * 0.5 - rng.randf_range(0.5, 1.2)) * (1.0 if rng.randf() < 0.5 else -1.0)
			l._box(stone + Vector3.UP * size * 0.2, Vector3(size * 1.5, size * 0.8, size), LevelLayout.ROCK, false, Basis(Vector3.UP, rng.randf() * TAU))
		l._box(spot + side * (0.17 * (1.0 if int(at * 10.0) % 2 == 0 else -1.0) + 0.6 * sin(at * 0.25)) + basis.y * 0.03, Vector3(0.12, 0.01, 0.3), LevelLayout.SNOW_PATH.darkened(0.22), false, basis)
		at += rng.randf_range(0.8, 1.4)
	for i in int(run.length() / 7.0):
		_snow_pole(l, from + run.normalized() * (3.0 + i * 7.0) + side * (width * 0.5 - 0.7) * (1.0 if i % 2 == 0 else -1.0))


## El borde de un barranco visto desde fuera: rocas que bajan y una cornisa de nieve. `out` mira hacia el vacío.
static func brink(l: LevelLayout, from: Vector3, to: Vector3, out: Vector3) -> void:
	var rng := _rng(from, to)
	var run: Vector3 = to - from
	var along: Vector3 = run.normalized()
	var yaw: float = atan2(-along.z, along.x)
	var at: float = 0.0
	while at < run.length():
		var wide: float = rng.randf_range(2.2, 4.4)
		var tall: float = rng.randf_range(5.0, 17.0)
		var turn := Basis(Vector3.UP, yaw + rng.randf_range(-0.2, 0.2))
		var drop: float = rng.randf_range(0.4, 3.0)
		l._box(from + along * at + out * 0.2 + Vector3.DOWN * (drop + tall * 0.5), Vector3(wide, tall, rng.randf_range(1.0, 2.2)), LevelLayout.CLIFF.lightened(rng.randf_range(0.0, 0.1)), false, turn)
		l._box(from + along * at + out * 0.2 + Vector3.DOWN * (drop - 0.06), Vector3(wide * 0.95, 0.2, 1.6), SNOW_CAP, false, turn)
		at += wide * rng.randf_range(0.7, 1.1)


## Un peñasco suelto: la caja que choca se queda dentro; por fuera, lascas torcidas y una capa de nieve.
static func boulder(l: LevelLayout, at: Vector3, size: Vector3, yaw: float) -> void:
	var rng := _rng(at, size)
	var basis := Basis(Vector3.UP, yaw)
	for i in 5:
		var part := Vector3(size.x * rng.randf_range(0.35, 0.6), size.y * rng.randf_range(0.55, 0.96), size.z * rng.randf_range(0.8, 1.04))
		var x: float = lerpf(-0.5, 0.5, (i + 0.5) / 5.0) * (size.x - part.x * 0.7)
		var turn := basis * Basis(Vector3.UP, rng.randf_range(-0.16, 0.16)) * Basis(Vector3.BACK, rng.randf_range(-0.1, 0.1))
		l._box(at + basis * Vector3(x, part.y * 0.5 - 0.05, 0.0), part, LevelLayout.ROCK.darkened(rng.randf_range(0.0, 0.2)), false, turn)
	for i in 3:
		var cap := Vector3(size.x * rng.randf_range(0.4, 0.55), 0.2, size.z * rng.randf_range(0.8, 0.98))
		l._box(at + basis * Vector3((i - 1) * size.x * 0.28, size.y + 0.04 + 0.02 * i, 0.0), cap, SNOW_CAP, false, basis * Basis(Vector3.UP, rng.randf_range(-0.15, 0.15)))
	l._box(at + Vector3.UP * 0.02, Vector3(size.x + 0.7, 0.34, size.z + 0.7), LevelLayout.SNOW, false, basis * Basis(Vector3.UP, 0.1))


## El suelo nevado: manchas de nieve más clara o más hundida, piedras que asoman y matas secas. `clear`: caminos (pares de
## puntos) donde no se pone nada.
static func ground(l: LevelLayout, area: Rect2, y: float, clear: PackedVector3Array) -> void:
	var rng := _rng(Vector3(area.position.x, y, area.position.y), Vector3.ONE)
	for i in int(area.get_area() / 16.0):
		var at := Vector3(rng.randf_range(area.position.x, area.end.x), y, rng.randf_range(area.position.y, area.end.y))
		var turn := Basis(Vector3.UP, rng.randf() * TAU)
		if _to_paths(at, clear) < 2.6:
			continue
		if i % 6 == 0:  # Una piedra a medio enterrar.
			var size: float = rng.randf_range(0.25, 0.6)
			l._box(at + Vector3.UP * size * 0.2, Vector3(size * 1.5, size * 0.8, size), LevelLayout.ROCK, false, turn * Basis(Vector3.BACK, 0.15))
			l._box(at + Vector3.UP * size * 0.62, Vector3(size * 1.2, 0.07, size * 0.8), SNOW_CAP, false, turn * Basis(Vector3.BACK, 0.15))
		elif i % 6 == 1:  # Hierba seca.
			for k in 5:
				l._box(at + Vector3(0.1 * (k - 2), 0.17, 0.06 * (k % 2)), Vector3(0.025, 0.42, 0.025), StylePalette.EARTH, false, turn * Basis(Vector3.BACK, 0.3 * (k - 2)))
		else:
			var wide: float = rng.randf_range(1.2, 3.4)
			var tone: Color = SNOW_CAP if i % 2 == 0 else SNOW_SHADE
			l._ring(at + Vector3.UP * 0.004, wide * 0.5, 0.012 + 0.002 * (i % 5), LevelLayout.SNOW.lerp(tone, 0.35), turn.scaled_local(Vector3(1.0, 1.0, rng.randf_range(0.45, 0.8))))


## La nieve se come los bordes del camino, y se ven las huellas de quien ha pasado.
static func trail(l: LevelLayout, a: Vector3, b: Vector3, width: float) -> void:
	var rng := _rng(a, b)
	var run: Vector3 = b - a
	var basis := Basis(Vector3.UP, atan2(run.x, run.z))
	var at: float = 1.4
	while at < run.length() - 1.4:
		var spot: Vector3 = a + run.normalized() * at
		for side: float in [-1.0, 1.0]:
			var size := Vector3(rng.randf_range(0.5, 1.3), 0.012, rng.randf_range(0.9, 2.2))
			l._box(spot + basis * Vector3(side * width * 0.5, 0.024, rng.randf_range(-0.5, 0.5)), size, LevelLayout.SNOW, false, basis * Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)))
		l._box(spot + basis * Vector3((0.16 if int(at * 10.0) % 2 == 0 else -0.16) + 0.5 * sin(at * 0.3), 0.029, 0.0), Vector3(0.12, 0.01, 0.3), LevelLayout.SNOW_PATH.darkened(0.22), false, basis)
		at += rng.randf_range(1.0, 1.7)


# --- Piezas ---------------------------------------------------------------------

## Mojón: piedras apiladas que marcan el camino.
static func cairn(l: LevelLayout, at: Vector3) -> void:
	var y: float = 0.0
	for i in 5:
		var size: float = 0.62 - i * 0.1
		l._box(at + Vector3.UP * (y + size * 0.2), Vector3(size, size * 0.42, size * 0.86), LevelLayout.ROCK.lightened(0.04 * (i % 3)), false, Basis(Vector3.UP, i * 1.1 + at.x))
		y += size * 0.4
	l._box(at + Vector3.UP * (y + 0.02), Vector3(0.2, 0.05, 0.18), SNOW_CAP, false)


static func _snow_pole(l: LevelLayout, at: Vector3) -> void:
	l._box(at + Vector3.UP * 1.2, Vector3(0.07, 2.4, 0.07), StylePalette.WOOD, false, Basis(Vector3.BACK, 0.05 * sin(at.z)))
	l._batch.cloth(at + Vector3(0.06, 2.3, 0.0), Vector2(0.16, 0.5), StylePalette.BONE, Basis(Vector3.UP, 0.5), 0.8)


static func sled(l: LevelLayout, at: Vector3, yaw: float, loaded: bool) -> void:
	var basis := Basis(Vector3.UP, yaw)
	for side: float in [-1.0, 1.0]:
		l._box(at + basis * Vector3(side * 0.4, 0.07, 0.0), Vector3(0.07, 0.1, 1.9), StylePalette.WOOD, false, basis)
		l._box(at + basis * Vector3(side * 0.4, 0.2, 1.05), Vector3(0.07, 0.1, 0.42), StylePalette.WOOD, false, basis * Basis(Vector3.RIGHT, -0.8))
	for i in 6:
		l._box(at + basis * Vector3(0.0, 0.26, -0.75 + i * 0.3), Vector3(0.95, 0.05, 0.22), StylePalette.WOOD.darkened(0.08 * (i % 2)), false, basis)
	if loaded:
		for i in 3:
			l._box(at + basis * Vector3(0.05 * (i - 1), 0.44, -0.5 + i * 0.5), Vector3(0.7, 0.34, 0.44), StylePalette.BONE.darkened(0.15 + 0.08 * i), false, basis * Basis(Vector3.UP, 0.15 * (i - 1)))
		l._box(at + basis * Vector3(0.0, 0.63, 0.0), Vector3(0.76, 0.03, 0.06), StylePalette.LEATHER, false, basis)


static func _woodpile(l: LevelLayout, at: Vector3, yaw: float) -> void:
	PassDressing._firewood(l, at, yaw)
	l._box(at + Vector3.UP * 0.82, Vector3(1.6, 0.12, 0.76), SNOW_CAP, false, Basis(Vector3.UP, yaw))


## Bastidor con una piel estirada.
static func _hide_rack(l: LevelLayout, at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	for side: float in [-1.0, 1.0]:
		l._box(at + basis * Vector3(side * 0.75, 0.9, 0.0), Vector3(0.09, 1.8, 0.09), StylePalette.WOOD, false, basis)
	for y: float in [0.3, 1.7]:
		l._box(at + Vector3.UP * y, Vector3(1.6, 0.07, 0.07), StylePalette.WOOD, false, basis)
	l._box(at + Vector3.UP * 1.0, Vector3(1.05, 1.1, 0.03), StylePalette.LEATHER.lightened(0.18), false, basis * Basis(Vector3.BACK, 0.06))
	l._box(at + Vector3.UP * 1.0, Vector3(0.7, 1.3, 0.035), StylePalette.LEATHER.lightened(0.14), false, basis * Basis(Vector3.BACK, -0.05))


## Pino de altura: bajo, torcido por el viento y cargado de nieve. Va pegado a las paredes, donde no pasa nadie.
static func pine(l: LevelLayout, at: Vector3, size: float) -> void:
	var rng := _rng(at, Vector3.ONE * size)
	var lean := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(0.02, 0.08))
	l._batch.add(_cone(0.1, 0.17, 1.6), Transform3D(lean.scaled(Vector3.ONE * size), at + lean * Vector3(0.0, 0.7 * size, 0.0)), StylePalette.WOOD.darkened(0.25))
	for i in 4:
		var wide: float = 1.35 - i * 0.27
		var y: float = 1.35 + i * 0.85
		var turn := (lean * Basis(Vector3.UP, i * 0.5)).scaled(Vector3.ONE * size)
		l._batch.add(BranchMesh.skirt(wide, 1.2), Transform3D(turn, at + lean * Vector3(0.0, y * size, 0.0)), StylePalette.MOSS.darkened(0.22 + 0.04 * (i % 2)))
		l._batch.add(BranchMesh.skirt(wide * 0.8, 0.8), Transform3D(turn, at + lean * Vector3(0.0, (y + 0.28) * size, 0.0)), SNOW_CAP)


## Caballete de guardia: dos aspas y un travesaño.
static func _barrier(l: LevelLayout, at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	for side: float in [-1.0, 1.0]:
		for tilt: float in [-0.6, 0.6]:
			l._box(at + basis * Vector3(side * 1.0, 0.55, 0.0), Vector3(0.1, 1.35, 0.1), StylePalette.WOOD, false, basis * Basis(Vector3.RIGHT, tilt))
	l._box(at + Vector3.UP * 0.62, Vector3(2.7, 0.12, 0.12), StylePalette.WOOD.darkened(0.15), false, basis)
	l._box(at + Vector3.UP * 0.71, Vector3(2.5, 0.06, 0.14), SNOW_CAP, false, basis)


## Un cepo viejo, desmontado: solo el aro. Sobre un banco o colgado, nunca en el suelo: allí engañaría al jugador.
static func _iron_ring(l: LevelLayout, at: Vector3, basis: Basis) -> void:
	var ring := TorusMesh.new()
	ring.inner_radius = 0.17
	ring.outer_radius = 0.23
	ring.rings = 8
	ring.ring_segments = 4
	l._batch.add(ring, Transform3D(basis, at), StylePalette.SLATE_DARK)


## Blanco de paja con dos flechas clavadas.
static func _target(l: LevelLayout, at: Vector3) -> void:
	l._box(at + Vector3(0.2, 0.7, 0.0), Vector3(0.1, 1.5, 0.1), StylePalette.WOOD, false, Basis(Vector3.BACK, -0.2))
	var face := Basis(Vector3.BACK, PI * 0.5)
	l._ring(at + Vector3.UP * 1.2, 0.55, 0.2, Color("8a7a55"), face)
	l._ring(at + Vector3(-0.105, 1.2, 0.0), 0.2, 0.01, StylePalette.LEATHER, face)
	for i in 2:
		l._box(at + Vector3(-0.45, 1.16 + 0.12 * i, 0.08 - 0.2 * i), Vector3(0.7, 0.025, 0.025), StylePalette.WOOD, false)


static func _slab(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh


static func _cone(top: float, bottom: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 7
	mesh.rings = 1
	return mesh


static func _to_paths(at: Vector3, paths: PackedVector3Array) -> float:
	var best: float = INF
	for i in range(0, paths.size() - 1, 2):
		best = minf(best, Geometry3D.get_closest_point_to_segment(at, paths[i], paths[i + 1]).distance_to(at))
	return best


static func _rng(a: Vector3, b: Vector3) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(a) ^ hash(b)
	return rng
