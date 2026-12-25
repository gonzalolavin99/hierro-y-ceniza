class_name PassDressing
extends RefCounted
## Viste el Paso de Hierro (docs/15 §G, 7f): lo que se ve pero no cambia el camino ni los combates. Todo va pegado a
## casas y muros, fuera de las zonas de pelea, y se funde con el nivel (BlockBatch), así que casi no cuesta.
## Una función por zona. Lo grande tiene colisión; lo pequeño, no.

const LAYOUT_DARK := Color("241d18")  ## Huecos: ventanas, puertas, el fondo de un barril.


# --- Aldea ----------------------------------------------------------------------

static func village(l: IronPassLayout) -> void:
	dirt(l, Rect2(-32.0, 22.0, 64.0, 54.0), 5.5)
	# La casa del arquero: zócalo y vigas, como las demás.
	l._box(Vector3(25.0, 0.22, 44.0), Vector3(7.2, 0.44, 7.2), StylePalette.SLATE, false)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			l._box(Vector3(25.0 + x * 3.45, 1.75, 44.0 + z * 3.45), Vector3(0.24, 3.5, 0.24), StylePalette.WOOD, false)
	for z: float in [-1.7, 1.7]:
		l._box(Vector3(21.48, 1.9, 44.0 + z), Vector3(0.06, 0.9, 0.7), LAYOUT_DARK, false)
	# Contra las casas: leña, barriles y cajones. Nada en la calle ni donde pelean los dos grupos.
	_firewood(l, Vector3(-24.0, 0.0, 60.4), 0.0)
	_firewood(l, Vector3(13.0, 0.0, 69.6), 0.15)
	_firewood(l, Vector3(27.0, 0.0, 30.6), 0.1)
	for at: Vector3 in [Vector3(-21.6, 0, 60.5), Vector3(-14.6, 0, 40.4), Vector3(16.6, 0, 64.6), Vector3(16.6, 0, 65.7),
			Vector3(28.6, 0, 58.6), Vector3(16.5, 0, 33.4), Vector3(-27.6, 0, 31.0)]:
		barrel(l, at)
	for at: Vector3 in [Vector3(-14.7, 0, 42.0), Vector3(28.7, 0, 57.2), Vector3(-28.6, 0, 50.6)]:
		crate(l, at, at.x)
	cart(l, Vector3(-15.0, 0.0, 66.5), 0.5)
	# El pozo: dos postes, travesaño, tejadillo y el cubo.
	var well := Vector3(-17.0, 0.0, 30.0)
	for side: float in [-1.0, 1.0]:
		l._box(well + Vector3(side * 1.0, 1.25, 0.0), Vector3(0.14, 2.5, 0.14), StylePalette.WOOD, false)
		l._box(well + Vector3(side * 0.62, 2.62, 0.0), Vector3(1.45, 0.08, 1.5), StylePalette.LEATHER, false, Basis(Vector3.FORWARD, side * 0.5))
	l._box(well + Vector3(0.0, 2.1, 0.0), Vector3(2.0, 0.12, 0.12), StylePalette.WOOD, false)
	l._box(well + Vector3(0.0, 0.91, 0.0), Vector3(1.5, 0.02, 1.5), LAYOUT_DARK, false)
	l._box(well + Vector3(0.25, 1.65, 0.0), Vector3(0.03, 0.9, 0.03), StylePalette.LEATHER, false)
	l._box(well + Vector3(0.25, 1.1, 0.0), Vector3(0.26, 0.28, 0.26), StylePalette.WOOD, false)
	# Tendederos con ropa gris: la de los enfermos, antes de quemarla.
	_drying_line(l, Vector3(-28.5, 0.0, 42.0), 0.0)
	_drying_line(l, Vector3(19.5, 0.0, 71.5), PI * 0.5)
	# Huertos secos con su cerca, a los lados.
	_garden(l, Vector3(-31.0, 0.0, 70.5))
	_garden(l, Vector3(31.0, 0.0, 66.5))
	fields(l)
	# Montones de ropa junto a la hoguera, esperando turno.
	var fire: Vector3 = IronPassLayout.CLOTH_FIRE_AT
	for i in 5:
		var at: Vector3 = fire + Vector3(2.3 + 0.35 * (i % 2), 0.14 + 0.18 * (i / 3), -0.7 + 0.5 * (i % 3))
		l._box(at, Vector3(0.6, 0.26, 0.45), StylePalette.GREY_CLOTH.darkened(0.06 * i), false, Basis(Vector3.UP, i * 0.7))
	for i in 6:  # Los leños que asoman del fuego.
		var turn := Basis(Vector3.UP, i * TAU / 6.0)
		l._box(fire + turn * Vector3(1.35, 0.55, 0.0), Vector3(1.2, 0.16, 0.16), StylePalette.LEATHER, false, turn * Basis(Vector3.FORWARD, 0.5))


## Detalles de cada casa: zócalo de piedra, vigas en las esquinas, ventanas con contraventanas y chimenea.
static func house(l: LevelLayout, at: Vector3, basis: Basis, face: float, quarantine: bool) -> void:
	l._box(at + Vector3.UP * 0.22, Vector3(6.2, 0.44, 6.2), StylePalette.SLATE, false, basis)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			l._box(at + basis * Vector3(x * 2.95, 1.75, z * 2.95), Vector3(0.24, 3.5, 0.24), StylePalette.WOOD, false, basis)
	for side: float in [-1.0, 1.0]:
		l._box(at + basis * Vector3(0.0, 3.4, side * 3.0), Vector3(6.1, 0.2, 0.16), StylePalette.WOOD, false, basis)
		# El hastial: el triángulo que cierra el hueco bajo el tejado.
		var gable := PrismMesh.new()
		gable.size = Vector3(5.2, 1.78, 0.12)
		l._batch.add(gable, Transform3D(basis, at + basis * Vector3(0.0, 4.39, side * 2.9)), StylePalette.WOOD.darkened(0.12))
	var wall := Vector3(face * 3.03, 1.8, 0.0)
	for z: float in [-1.9, 1.9]:
		var hole: Vector3 = at + basis * (wall + Vector3(0.0, 0.0, z))
		l._box(hole, Vector3(0.05, 0.9, 0.7), LAYOUT_DARK, false, basis)
		if quarantine:  # Tapiadas con dos tablas.
			for tilt: float in [0.35, -0.3]:
				l._box(hole + basis * Vector3(face * 0.05, 0.0, 0.0), Vector3(0.05, 0.16, 1.1), StylePalette.WOOD, false, basis * Basis(Vector3.RIGHT, tilt))
		else:
			for side: float in [-1.0, 1.0]:
				l._box(hole + basis * Vector3(face * 0.04, 0.0, side * 0.52), Vector3(0.06, 0.95, 0.34), StylePalette.WOOD, false, basis)
	l._box(at + basis * Vector3(-face * 1.2, 5.0, 1.6), Vector3(0.7, 2.2, 0.7), StylePalette.SLATE, false, basis)


static func road(l: IronPassLayout) -> void:
	# Restos de quien huyó por aquí (las rodadas las pinta el terreno).
	cart(l, Vector3(3.6, 0.0, 133.0), -0.5)
	l._box(Vector3(2.0, 0.14, 131.5), Vector3(0.7, 0.28, 0.5), StylePalette.BONE.darkened(0.2), false, Basis(Vector3.UP, 0.6))
	barrel(l, Vector3(-13.0, 0.0, 95.2))
	crate(l, Vector3(-13.0, 0.0, 106.6), 0.3)


## Los bordes del camino, comidos por el suelo de alrededor (`color`): que no parezca una alfombra recta.
static func verge(l: LevelLayout, a: Vector3, b: Vector3, width: float, color: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(a) ^ hash(b)
	var run: Vector3 = b - a
	var basis := Basis(Vector3.UP, atan2(run.x, run.z))
	var at: float = 0.4
	while at < run.length():
		for side: float in [-1.0, 1.0]:
			var size := Vector3(rng.randf_range(0.4, 1.3), 0.012, rng.randf_range(0.8, 2.4))
			l._box(a + run.normalized() * at + basis * Vector3(side * width * 0.5, 0.024, 0.0), size, color, false, basis * Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)))
		at += rng.randf_range(0.8, 1.6)


## Suelo de tierra: manchas de barro y ceniza, guijarros y matojos secos. No pone nada a menos de `free` m de la línea x = 0.
static func dirt(l: LevelLayout, area: Rect2, free: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(area)
	for i in int(area.get_area() / 15.0):
		var at := Vector3(rng.randf_range(area.position.x, area.end.x), 0.0, rng.randf_range(area.position.y, area.end.y))
		var turn := Basis(Vector3.UP, rng.randf() * TAU)
		if absf(at.x) < free:
			continue
		if i % 6 == 0:
			var size: float = rng.randf_range(0.16, 0.4)
			l._rock_mesh(at + Vector3.DOWN * size * 0.15, Vector3(size * 1.5, size * 0.8, size), LevelLayout.ROCK, turn)
		elif i % 6 == 1:
			for k in 4:
				l._box(at + Vector3(0.09 * (k - 1.5), 0.15, 0.05 * (k % 2)), Vector3(0.025, 0.36, 0.025), StylePalette.MOSS, false, turn * Basis(Vector3.BACK, 0.3 * (k - 1.5)))
		elif l.relief == null:  # Con relieve, las manchas las pinta el terreno.
			var tone: Color = StylePalette.EARTH.darkened(0.16) if i % 2 == 0 else StylePalette.EARTH.lerp(StylePalette.ASH, 0.22)
			l._ring(at + Vector3.UP * 0.005, rng.randf_range(0.7, 2.0), 0.01 + 0.002 * (i % 4), tone, turn.scaled_local(Vector3(1.0, 1.0, rng.randf_range(0.45, 0.85))))


## Bancales de piedra seca, almiares, frutales y setos: la aldea, antes de la fiebre, vivía de esto. Pegado a los bordes.
static func fields(l: IronPassLayout) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 71
	for run: Array in [[Vector3(-34.5, 0.0, 74.6), Vector3(-26.0, 0.0, 74.6)], [Vector3(-34.6, 0.0, 58.0), Vector3(-30.5, 0.0, 56.0)], [Vector3(-34.5, 0.0, 37.6), Vector3(-28.5, 0.0, 37.0)],
			[Vector3(24.0, 0.0, 74.8), Vector3(34.5, 0.0, 73.0)], [Vector3(31.0, 0.0, 51.5), Vector3(35.0, 0.0, 52.5)], [Vector3(-14.0, 0.0, 22.6), Vector3(-33.0, 0.0, 23.4)]]:
		dry_wall(l, run[0], run[1], 0.85)
	for at: Vector3 in [Vector3(-32.5, 0.0, 61.0), Vector3(-33.4, 0.0, 54.0), Vector3(33.0, 0.0, 70.0), Vector3(-30.5, 0.0, 25.5)]:
		haystack(l, at, rng.randf_range(0.9, 1.15))
	for at: Vector3 in [Vector3(-31.0, 0.0, 45.5), Vector3(-19.5, 0.0, 72.5), Vector3(-29.5, 0.0, 33.8), Vector3(20.5, 0.0, 61.5), Vector3(32.5, 0.0, 61.5), Vector3(19.0, 0.0, 24.6), Vector3(-9.6, 0.0, 74.6), Vector3(32.8, 0.0, 33.0)]:
		fruit_tree(l, at, rng)
	# Setos y ortigas al pie de las casas.
	for home: Array in [[Vector3(-24.0, 0.0, 64.0), 0.0], [Vector3(-25.0, 0.0, 50.0), 0.2], [Vector3(-11.0, 0.0, 42.0), -0.1], [Vector3(13.0, 0.0, 66.0), 0.15], [Vector3(25.0, 0.0, 58.0), 0.0], [Vector3(13.0, 0.0, 33.0), -0.2], [Vector3(27.0, 0.0, 27.0), 0.1], [Vector3(-24.0, 0.0, 30.0), 0.0]]:
		var turn := Basis(Vector3.UP, home[1])
		var behind: float = 1.0 if home[0].x > 0.0 else -1.0
		for i in 9:
			var at: Vector3 = home[0] + turn * Vector3(behind * rng.randf_range(3.35, 3.8), 0.0, rng.randf_range(-3.2, 3.2))
			if i > 5:
				at = home[0] + turn * Vector3(rng.randf_range(-2.8, 2.8), 0.0, 3.45 * (1.0 if i % 2 == 0 else -1.0))
			if rng.randf() < 0.6:
				l._plant_one(PlantMesh.Kind.BUSH, at, rng.randf_range(0.6, 1.1), StylePalette.MOSS.lerp(StylePalette.STRAW, rng.randf_range(0.0, 0.4)).lightened(0.04), rng.randf() * TAU)
			else:
				l._plant_one(PlantMesh.Kind.TURF, at, 1.3, StylePalette.MOSS.lightened(0.05), rng.randf() * TAU, 2.2)
	# Hiedra por los muros de atrás.
	for home: Array in [[Vector3(-24.0, 0.0, 64.0), 0.0], [Vector3(-11.0, 0.0, 42.0), -0.1], [Vector3(13.0, 0.0, 66.0), 0.15], [Vector3(13.0, 0.0, 33.0), -0.2]]:
		var turn := Basis(Vector3.UP, home[1])
		for z: float in [-2.0, -0.6]:
			l._plant_one(PlantMesh.Kind.IVY, home[0] + turn * Vector3(z, 2.9, 3.06), 1.35, StylePalette.MOSS.darkened(0.08), home[1], 1.4)


## Un murete de piedra seca: hiladas de cantos, sin argamasa, con su musgo.
static func dry_wall(l: LevelLayout, from: Vector3, to: Vector3, height: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(from)
	var run: Vector3 = to - from
	var yaw: float = atan2(-run.z, run.x)
	var basis := Basis(Vector3.UP, yaw)
	l._solid(Transform3D(basis, (from + to) * 0.5 + Vector3.UP * height * 0.5), Vector3(run.length(), height, 0.5), &"stone")
	for row in 3:
		var at: float = 0.18 * (row % 2)
		while at < run.length():
			var long: float = rng.randf_range(0.4, 0.75)
			var foot: Vector3 = from + run.normalized() * at + Vector3.UP * (row * height / 3.0 - 0.08)
			l._rock_mesh(foot, Vector3(long * 1.15, height / 3.0 + 0.12, 0.55 - 0.06 * row), LevelLayout.ROCK.lerp(StylePalette.STONE, rng.randf_range(0.2, 0.7)), basis * Basis(Vector3.UP, rng.randf_range(-0.12, 0.12)), RockMesh.Kind.SLAB)
			at += long
	for i in int(run.length() / 1.6):
		l._plant_one(PlantMesh.Kind.TURF, from + run * rng.randf() + basis.z * rng.randf_range(0.3, 0.5) * (1.0 if i % 2 == 0 else -1.0), 1.0, StylePalette.MOSS.lerp(StylePalette.STRAW, 0.3), rng.randf() * TAU, 1.6)


## Almiar: heno apilado alrededor de un palo.
static func haystack(l: LevelLayout, at: Vector3, size: float) -> void:
	for ring: Array in [[1.0, 0.0, 0.9], [1.08, 0.7, 0.7], [0.86, 1.25, 0.65], [0.5, 1.75, 0.6]]:
		var cone := CylinderMesh.new()
		cone.bottom_radius = ring[0] * size
		cone.top_radius = ring[0] * size * 0.78
		cone.height = ring[2] * size
		cone.radial_segments = 11
		cone.rings = 1
		l._batch.add(cone, Transform3D(Basis(Vector3.UP, ring[1] * 3.0), at + Vector3.UP * (ring[1] + ring[2] * 0.5 - 0.06) * size), StylePalette.STRAW.darkened(0.05 + 0.05 * ring[1]))
	l._box(at + Vector3.UP * 1.4 * size, Vector3(0.08, 2.8 * size, 0.08), StylePalette.WOOD, false)
	l._solid(Transform3D(Basis(), at + Vector3.UP * size), Vector3(1.6, 2.0, 1.6) * size, &"earth")
	for i in 7:
		var turn: float = i * TAU / 7.0
		l._plant_one(PlantMesh.Kind.TURF, at + Vector3(cos(turn), 0.0, sin(turn)) * size, 0.9, StylePalette.STRAW.lightened(0.05), turn)


static func fruit_tree(l: LevelLayout, at: Vector3, rng: RandomNumberGenerator) -> void:
	l._plant_one(PlantMesh.Kind.TREE, at, rng.randf_range(0.72, 0.95), StylePalette.MOSS.lerp(Color("8a7a3e"), rng.randf_range(0.1, 0.8)).lightened(0.08), rng.randf() * TAU)
	l._solid(Transform3D(Basis(), at + Vector3.UP), Vector3(0.36, 2.0, 0.36), &"wood")
	for i in 5:  # Hojas caídas.
		l._plant_one(PlantMesh.Kind.TURF, at + Vector3(rng.randf_range(-1.3, 1.3), 0.0, rng.randf_range(-1.3, 1.3)), 1.1, StylePalette.STRAW.lerp(StylePalette.MOSS, 0.4), rng.randf() * TAU, 0.7)


## El agua del deshielo: una cascada en el fondo del bosque, con su poza, y otra lejos, al otro lado del valle.
static func falls(l: IronPassLayout) -> void:
	var foot: Vector3 = IronPassLayout.FALLS_AT
	var near := Waterfall.new().setup(2.2, 8.6, 1.5)
	near.position = foot + Vector3(-1.3, 8.4, 0.0)
	near.rotation.y = PI * 0.5
	l._put(near)
	var pool := WaterSheet.new().setup(Vector2(5.0, 6.4), 0.5, Canal.CLEAN)
	pool.position = foot + Vector3(1.5, 0.07, 0.0)
	l._put(pool)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 17:  # La orilla: cantos con musgo y helechos.
		var turn: float = PI * (i / 16.0 - 0.5)
		var spot: Vector3 = foot + Vector3(1.0 + cos(turn) * 3.1, 0.0, sin(turn) * 3.4)
		var size: float = rng.randf_range(0.5, 0.95)
		var yaw := Basis(Vector3.UP, rng.randf() * TAU)
		l._rock_mesh(spot + Vector3.DOWN * 0.22, Vector3(size * 1.5, size * 0.8, size * 1.2), LevelLayout.ROCK, yaw)
		if i % 2 == 0:
			l._snow_on(spot + Vector3.DOWN * 0.22, Vector3(size * 1.5, size * 0.8, size * 1.2), yaw, RockMesh.Kind.BOULDER, StylePalette.MOSS)
		l._plant_one(PlantMesh.Kind.FERN, spot + Vector3(cos(turn), 0.0, sin(turn)) * 0.7, rng.randf_range(1.0, 1.5), StylePalette.MOSS.lightened(0.12), rng.randf() * TAU)


# --- Bosque ---------------------------------------------------------------------

static func forest(l: IronPassLayout) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = IronPassLayout.TREE_SEED + 1
	# Helechos y piedras hasta el tobillo (no esconden a nadie), tocones y troncos caídos.
	for i in 170:  # Los helechos los siembra IronPassLayout._plant_wild.
		var at := Vector3(rng.randf_range(-40.0, 29.0), 0.0, rng.randf_range(-50.0, 18.0))
		var turn := Basis(Vector3.UP, rng.randf() * TAU)
		if l._distance_to_path(at) < 1.9:
			continue
		if i % 5 == 0:
			var size: float = rng.randf_range(0.25, 0.5)
			l._rock_mesh(at + Vector3.DOWN * size * 0.15, Vector3(size * 1.7, size, size * 1.2), StylePalette.SLATE, turn)
			continue
	for at: Vector3 in [Vector3(-14, 0, 10), Vector3(11, 0, 6), Vector3(-34, 0, -22), Vector3(15, 0, -33), Vector3(-19, 0, -45)]:
		l._cylinder(at + Vector3.UP * 0.22, 0.42, 0.44, StylePalette.WOOD.darkened(0.25))
		l._ring(at + Vector3.UP * 0.445, 0.36, 0.02, StylePalette.WOOD)
	# El campamento de los cazadores: una lona baja y las pieles puestas a secar.
	var camp := Vector3(-36.5, 0.0, -18.5)
	for side: float in [-1.0, 1.0]:
		l._box(camp + Vector3(side * 0.75, 0.75, 0.0), Vector3(2.1, 0.06, 2.8), StylePalette.LEATHER, false, Basis(Vector3.FORWARD, side * 0.78))
	l._box(camp + Vector3(0.0, 1.46, 0.0), Vector3(0.08, 0.08, 3.2), StylePalette.WOOD, false)
	for i in 2:
		var rack := Vector3(-38.0, 0.0, -6.0 + i * 2.4)
		for side: float in [-1.0, 1.0]:
			l._box(rack + Vector3(0.0, 0.95, side * 0.8), Vector3(0.1, 1.9, 0.1), StylePalette.WOOD, false)
		l._box(rack + Vector3(0.0, 1.75, 0.0), Vector3(0.08, 0.08, 1.9), StylePalette.WOOD, false)
		l._box(rack + Vector3(0.0, 1.15, 0.0), Vector3(0.05, 1.05, 1.1), StylePalette.LEATHER.lightened(0.12), false)


# --- Fortaleza ------------------------------------------------------------------

static func fortress(l: IronPassLayout) -> void:
	var y: float = IronPassLayout.FORT_Y
	# Losas gastadas: tonos y tamaños distintos, con huecos donde asoma la tierra.
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for row in 27:
		var x: float = -29.0 + rng.randf_range(0.0, 1.5)
		while x < 28.0:
			var wide: float = rng.randf_range(1.8, 3.6)
			if rng.randf() > 0.18:
				var tone: Color = IronPassLayout.FORT.darkened(rng.randf_range(0.12, 0.3))
				l._box(Vector3(x + wide * 0.5, y + 0.008, -71.5 - row * 2.9), Vector3(wide - 0.12, 0.03, 2.75), tone, false)
			x += wide
	# Braseros: a los lados del portón, junto al muro oeste, ante el lazareto y camino del patio de Varga.
	for at: Vector3 in [Vector3(-4.2, y, -78.5), Vector3(4.2, y, -78.5), Vector3(-28.3, y, -101.5), Vector3(-9.6, y, -124.6), Vector3(28.6, y, -119.4), Vector3(28.6, y, -130.6)]:
		var brazier := Brazier.new()
		brazier.position = at
		l._put(brazier)
	# Almenas y un zócalo más oscuro en los muros.
	_battlements(l, Vector3(-29.5, y, -69.0), Vector3(-5.5, y, -69.0))
	_battlements(l, Vector3(5.5, y, -69.0), Vector3(29.5, y, -69.0))
	_battlements(l, Vector3(-30.5, y, -70.0), Vector3(-30.5, y, -149.5))
	_battlements(l, Vector3(-29.5, y, -150.5), Vector3(29.5, y, -150.5))
	_battlements(l, Vector3(30.5, y, -70.0), Vector3(30.5, y, -82.6))
	_battlements(l, Vector3(30.5, y, -87.4), Vector3(30.5, y, -121.6))
	_battlements(l, Vector3(30.5, y, -128.6), Vector3(30.5, y, -150.0))
	# Contrafuertes por dentro del muro oeste y del fondo.
	for i in 5:
		l._box(Vector3(-29.8, y + 1.9, -78.0 - i * 9.5), Vector3(0.9, 3.8, 1.3), IronPassLayout.FORT, true)
	# Pendones de la capitana, a los lados del portón y del pasillo hacia su patio.
	for x: float in [-13.0, 13.0]:
		_banner(l, Vector3(x, y + 4.4, -69.62), PI)
	for z: float in [-120.4, -129.6]:
		_banner(l, Vector3(29.9, y + 4.4, z), -PI * 0.5)
	# Pertrechos contra los muros: armeros, sacos, barriles y cajones.
	for z: float in [-92.0, -96.5]:
		_weapon_rack(l, Vector3(29.4, y, z), -PI * 0.5)
	for at: Vector3 in [Vector3(29.2, y, -108.0), Vector3(28.4, y, -108.4), Vector3(29.2, y, -109.0), Vector3(-29.0, y, -71.0), Vector3(20.0, y, -149.4)]:
		barrel(l, at)
	for i in 3:
		crate(l, Vector3(16.0 + i * 1.3, y, -149.2), i * 0.4)
	crate(l, Vector3(16.6, y + 0.9, -149.2), 0.2, 0.7)
	for i in 6:
		l._box(Vector3(29.1 - 0.55 * (i / 3), y + 0.17, -112.0 - 0.75 * (i % 3)), Vector3(0.5, 0.34, 0.7), StylePalette.BONE.darkened(0.25), false, Basis(Vector3.UP, 0.2 * sin(i * 2.0)))
	# El lazareto: zócalo, vigas, ventanas tapiadas y camillas apoyadas en la pared de al lado.
	var house := Vector3(-20.0, y, -132.0)
	for side: float in [-1.0, 1.0]:
		l._box(house + Vector3(side * 9.0, 0.25, 0.0), Vector3(0.24, 0.5, 12.2), StylePalette.SLATE, false)
		l._box(house + Vector3(side * 5.2, 0.25, 6.0), Vector3(7.8, 0.5, 0.24), StylePalette.SLATE, false)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			l._box(house + Vector3(x * 8.95, 2.5, z * 5.95), Vector3(0.3, 5.0, 0.3), StylePalette.WOOD, false)
		for i in 2:
			var hole: Vector3 = house + Vector3(x * (4.2 + i * 2.9), 2.9, 6.03)
			l._box(hole, Vector3(0.9, 1.1, 0.05), LAYOUT_DARK, false)
			for tilt: float in [0.3, -0.25]:
				l._box(hole + Vector3(0.0, 0.0, 0.05), Vector3(1.3, 0.18, 0.05), StylePalette.WOOD, false, Basis(Vector3.BACK, tilt))
	for i in 3:
		l._box(house + Vector3(9.25, 1.0, 3.6 - i * 1.1), Vector3(0.08, 2.0, 0.75), StylePalette.BONE.darkened(0.12 + 0.05 * i), false, Basis(Vector3.BACK, 0.14))


## El lazareto por dentro: tablas, dos filas de camas pobres pero hechas, un brasero en medio, la mesa de las curas y
## telas colgadas que separan. Sin cuerpos ni sangre (D21): lo cuidaban.
static func lazaret_inside(l: IronPassLayout, at: Vector3) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for i in 20:
		l._box(at + Vector3(-8.15 + i * 0.86, 0.012, 0.0), Vector3(0.83, 0.03, 11.2), StylePalette.WOOD.darkened(rng.randf_range(0.1, 0.32)), false)
	for i in 4:  # Vigas y pies derechos.
		l._box(at + Vector3(0.0, 4.75, -4.2 + i * 2.8), Vector3(17.2, 0.26, 0.26), StylePalette.WOOD.darkened(0.2), false)
	for side: float in [-1.0, 1.0]:
		for z: float in [-4.2, 1.4]:
			l._box(at + Vector3(side * 3.4, 2.4, z), Vector3(0.28, 4.8, 0.28), StylePalette.WOOD.darkened(0.12))
		for i in 4:
			var bed: Vector3 = at + Vector3(side * 7.3, 0.0, 4.1 - i * 2.2)
			if side > 0.0 and i == 3:
				break  # Este rincón es el del arcón.
			l._box(bed + Vector3(0.0, 0.24, 0.0), Vector3(2.1, 0.48, 1.0), StylePalette.WOOD)
			l._box(bed + Vector3(-side * 0.1, 0.52, 0.0), Vector3(1.95, 0.13, 0.94), StylePalette.GREY_CLOTH.darkened(rng.randf_range(0.0, 0.2)), false)
			l._box(bed + Vector3(side * 0.78, 0.62, 0.0), Vector3(0.36, 0.13, 0.62), StylePalette.BONE.darkened(0.15), false)
			if i < 3:  # Entre cama y cama, una tela de una cuerda.
				l._box(bed + Vector3(-side * 0.2, 2.5, -1.1), Vector3(2.6, 0.04, 0.04), StylePalette.WOOD, false)
				l._batch.cloth(bed + Vector3(-side * 0.2, 2.5, -1.1), Vector2(2.1, 1.7), LevelLayout.CLOTH.darkened(rng.randf_range(0.0, 0.12)), Basis(), 0.05)
	# La mesa del fondo: cuencos, vendas dobladas y una jarra.
	var table: Vector3 = at + Vector3(-0.6, 0.0, -4.7)
	l._box(table + Vector3(0.0, 0.84, 0.0), Vector3(3.2, 0.1, 1.0), StylePalette.WOOD)
	for x: float in [-1.4, 1.4]:
		l._box(table + Vector3(x, 0.4, 0.0), Vector3(0.12, 0.8, 0.8), StylePalette.WOOD, false)
	for i in 4:
		l._ring(table + Vector3(-1.2 + i * 0.42, 0.93, 0.15 * sin(i * 2.0)), 0.13, 0.08, StylePalette.LEATHER)
	for i in 3:
		l._box(table + Vector3(0.75, 0.93 + i * 0.07, 0.0), Vector3(0.5 - i * 0.05, 0.07, 0.34), StylePalette.BONE.darkened(0.08 * i), false, Basis(Vector3.UP, i * 0.15))
	l._ring(table + Vector3(1.35, 1.04, -0.2), 0.11, 0.3, StylePalette.SLATE)
	barrel(l, at + Vector3(2.6, 0.0, -5.0))
	var brazier := Brazier.new()
	brazier.position = at + Vector3(0.0, 0.0, -1.4)
	l._put(brazier)


## El patio de la guardia: el cobertizo donde duermen, con sus jergones; armeros, leña y barriles.
static func guard_yard(l: IronPassLayout) -> void:
	var c: Vector3 = IronPassLayout.GUARD_YARD_AT
	var half: Vector2 = IronPassLayout.GUARD_YARD_HALF
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	for row in 7:
		var x: float = -half.x + rng.randf_range(0.6, 1.6)
		while x < half.x - 1.4:
			var wide: float = rng.randf_range(1.8, 3.4)
			if rng.randf() > 0.25 and x + wide < half.x - 0.4:
				l._box(c + Vector3(x + wide * 0.5, 0.008, -half.y + 1.6 + row * 3.1), Vector3(wide - 0.12, 0.03, 2.9),
						IronPassLayout.FORT.darkened(rng.randf_range(0.14, 0.32)), false)
			x += wide
	for side: float in [-1.0, 1.0]:
		var z: float = side * (half.y + 0.5)
		_battlements(l, c + Vector3(-half.x, 0.0, z), c + Vector3(half.x, 0.0, z))
		_battlements(l, c + Vector3(half.x, 0.0, side * 3.4), c + Vector3(half.x, 0.0, side * half.y))
		_banner(l, c + Vector3(half.x - 0.62, 4.4, side * 5.2), -PI * 0.5)
	# El cobertizo, contra el muro del norte: postes, tejado inclinado y cuatro jergones.
	var shed: Vector3 = c + Vector3(-1.0, 0.0, -half.y + 1.9)
	for i in 5:
		l._box(shed + Vector3(-8.0 + i * 4.0, 1.35, 1.7), Vector3(0.22, 2.7, 0.22), StylePalette.WOOD)
	l._box(shed + Vector3(0.0, 2.75, 1.7), Vector3(16.4, 0.18, 0.22), StylePalette.WOOD, false)
	l._box(shed + Vector3(0.0, 3.05, 0.1), Vector3(17.0, 0.16, 4.3), LevelLayout.ROOF, false, Basis(Vector3.RIGHT, 0.17))
	for i in 4:
		var bed: Vector3 = shed + Vector3(-6.0 + i * 4.0, 0.0, -0.2)
		l._box(bed + Vector3(0.0, 0.2, 0.0), Vector3(1.0, 0.4, 2.1), StylePalette.WOOD)
		l._box(bed + Vector3(0.0, 0.44, 0.1), Vector3(0.92, 0.12, 1.9), StylePalette.GREY_CLOTH.darkened(0.1 * (i % 3)), false)
		l._box(bed + Vector3(0.0, 0.53, -0.75), Vector3(0.6, 0.12, 0.34), StylePalette.BONE.darkened(0.2), false)
	# Junto al fuego, un tronco donde sentarse; y los pertrechos contra los muros.
	var fire: Vector3 = IronPassLayout.FORT_FIRE_AT
	l._box(fire + Vector3(2.5, 0.2, 0.7), Vector3(0.42, 0.4, 1.7), StylePalette.WOOD, true, Basis(Vector3.UP, -0.3))
	_firewood(l, c + Vector3(4.6, 0.0, half.y - 0.7), 0.0)
	_weapon_rack(l, c + Vector3(-5.5, 0.0, half.y - 0.5), PI)
	for at: Vector3 in [Vector3(8.6, 0.0, 10.2), Vector3(9.5, 0.0, 10.3), Vector3(9.0, 0.0, 9.4), Vector3(-11.6, 0.0, 10.0)]:
		barrel(l, c + at)
	for i in 3:
		crate(l, c + Vector3(10.9, 0.0, -9.9 + i * 1.2), i * 0.3)


static func _battlements(l: IronPassLayout, from: Vector3, to: Vector3) -> void:
	var run: Vector3 = to - from
	var count: int = maxi(roundi(run.length() / 1.9), 1)
	var basis := Basis(Vector3.UP, atan2(-run.z, run.x))
	for i in count:
		l._box(from + run * ((i + 0.5) / count) + Vector3.UP * 5.4, Vector3(1.05, 0.8, 1.0), IronPassLayout.FORT, false, basis)
	l._box((from + to) * 0.5 + Vector3.UP * 0.35, Vector3(run.length(), 0.7, 1.16), StylePalette.SLATE, false, basis)


static func _banner(l: IronPassLayout, top: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	l._box(top, Vector3(1.5, 0.08, 0.1), StylePalette.WOOD, false, basis)
	var out: Vector3 = basis.z * 0.22  # Separado del muro: que no lo atraviese al moverse.
	l._batch.cloth(top + out, Vector2(1.2, 2.3), StylePalette.RUST, basis, 0.5)
	l._box(top + out * 0.5, Vector3(0.08, 0.08, 0.3), StylePalette.WOOD, false, basis)


static func _weapon_rack(l: IronPassLayout, at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	for y: float in [0.5, 1.2]:
		l._box(at + Vector3.UP * y, Vector3(2.4, 0.1, 0.12), StylePalette.WOOD, false, basis)
	for side: float in [-1.0, 1.0]:
		l._box(at + basis * Vector3(side * 1.15, 0.65, 0.0), Vector3(0.12, 1.3, 0.3), StylePalette.WOOD, false, basis)
	for i in 6:
		var lean := basis * Basis(Vector3.RIGHT, -0.12)
		var x: float = -0.9 + i * 0.36
		l._box(at + basis * Vector3(x, 1.05, 0.1), Vector3(0.05, 2.1, 0.05), StylePalette.WOOD.darkened(0.2), false, lean)
		l._box(at + basis * Vector3(x, 2.2, -0.04), Vector3(0.09, 0.3, 0.03), StylePalette.STEEL.darkened(0.35), false, lean)


# --- Piezas ---------------------------------------------------------------------

static func barrel(l: LevelLayout, at: Vector3) -> void:
	l._cylinder(at + Vector3.UP * 0.5, 0.38, 1.0, StylePalette.WOOD)
	for y: float in [0.22, 0.78]:
		l._ring(at + Vector3.UP * y, 0.4, 0.07, StylePalette.SLATE_DARK)
	l._ring(at + Vector3.UP * 1.0, 0.31, 0.02, StylePalette.LEATHER)


static func crate(l: LevelLayout, at: Vector3, yaw: float, size: float = 0.9) -> void:
	var basis := Basis(Vector3.UP, yaw)
	l._box(at + Vector3.UP * size * 0.5, Vector3.ONE * size, StylePalette.WOOD, true, basis)
	for y: float in [0.08, 0.92]:
		l._box(at + Vector3.UP * size * y, Vector3(size + 0.05, size * 0.12, size + 0.05), StylePalette.WOOD.darkened(0.3), false, basis)


static func _firewood(l: LevelLayout, at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	for row in 3:
		for i in 7 - row:
			var log_at := Vector3((i - (6 - row) * 0.5) * 0.3, 0.14 + row * 0.25, 0.0)
			l._box(at + basis * log_at, Vector3(0.24, 0.24, 0.7), StylePalette.WOOD.darkened(0.08 * ((i + row) % 3)), false, basis * Basis(Vector3.BACK, i * 0.6))


static func cart(l: LevelLayout, at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	l._box(at + Vector3.UP * 0.75, Vector3(1.3, 0.12, 2.2), StylePalette.WOOD, true, basis)
	for side: float in [-1.0, 1.0]:
		l._box(at + basis * Vector3(side * 0.62, 1.0, 0.0), Vector3(0.06, 0.4, 2.2), StylePalette.WOOD, false, basis)
		l._box(at + basis * Vector3(side * 0.4, 0.62, 1.7), Vector3(0.07, 0.07, 1.5), StylePalette.WOOD, false, basis * Basis(Vector3.RIGHT, 0.25))
		l._ring(at + basis * Vector3(side * 0.78, 0.5, -0.2), 0.5, 0.1, StylePalette.LEATHER, basis * Basis(Vector3.BACK, PI * 0.5))
	l._box(at + basis * Vector3(0.1, 0.98, -0.4), Vector3(0.9, 0.34, 1.0), StylePalette.BONE.darkened(0.15), false, basis * Basis(Vector3.UP, 0.2))


static func _drying_line(l: IronPassLayout, at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	for side: float in [-1.0, 1.0]:
		l._box(at + basis * Vector3(side * 2.2, 1.0, 0.0), Vector3(0.12, 2.0, 0.12), StylePalette.WOOD, false, basis)
	l._box(at + Vector3.UP * 1.9, Vector3(4.4, 0.03, 0.03), StylePalette.LEATHER, false, basis)
	for i in 4:
		var height: float = [1.1, 0.8, 1.2, 0.7][i]
		l._batch.cloth(at + basis * Vector3(-1.55 + i * 1.02, 1.9, 0.0), Vector2(0.8, height), StylePalette.GREY_CLOTH.darkened(0.05 * i), basis)


static func _garden(l: IronPassLayout, at: Vector3) -> void:
	for i in 4:
		l._box(at + Vector3(-1.8 + i * 1.2, 0.08, 0.0), Vector3(0.7, 0.16, 4.4), StylePalette.EARTH.darkened(0.2), false)
		for j in 4:  # Matas secas.
			l._box(at + Vector3(-1.8 + i * 1.2, 0.3, -1.6 + j * 1.05), Vector3(0.08, 0.35, 0.08), StylePalette.MOSS.darkened(0.15), false, Basis(Vector3.FORWARD, 0.4 * sin(i * 3.0 + j)))
	for z: float in [-2.8, 2.8]:
		fence(l, at + Vector3(-2.8, 0.0, z), at + Vector3(2.8, 0.0, z))


static func fence(l: LevelLayout, from: Vector3, to: Vector3) -> void:
	var run: Vector3 = to - from
	var basis := Basis(Vector3.UP, atan2(-run.z, run.x))
	var posts: int = ceili(run.length() / 1.8)
	for i in posts + 1:
		l._box(from + run * (float(i) / posts) + Vector3.UP * 0.55, Vector3(0.12, 1.1, 0.12), StylePalette.WOOD, false, basis)
	for y: float in [0.45, 0.85]:
		l._box((from + to) * 0.5 + Vector3.UP * y, Vector3(run.length(), 0.1, 0.06), StylePalette.WOOD, false, basis)
