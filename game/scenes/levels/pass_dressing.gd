class_name PassDressing
extends RefCounted
## Viste el Paso de Hierro (docs/15 §G, 7f): lo que se ve pero no cambia el camino ni los combates. Todo va pegado a
## casas y muros, fuera de las zonas de pelea, y se funde con el nivel (BlockBatch), así que casi no cuesta.
## Una función por zona. Lo grande tiene colisión; lo pequeño, no.

const LAYOUT_DARK := Color("241d18")  ## Huecos: ventanas, puertas, el fondo de un barril.


# --- Aldea ----------------------------------------------------------------------

static func village(l: IronPassLayout) -> void:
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
	_cart(l, Vector3(-15.0, 0.0, 66.5), 0.5)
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
	# Montones de ropa junto a la hoguera, esperando turno.
	var fire: Vector3 = IronPassLayout.CLOTH_FIRE_AT
	for i in 5:
		var at: Vector3 = fire + Vector3(2.3 + 0.35 * (i % 2), 0.14 + 0.18 * (i / 3), -0.7 + 0.5 * (i % 3))
		l._box(at, Vector3(0.6, 0.26, 0.45), StylePalette.BONE.darkened(0.06 * i), false, Basis(Vector3.UP, i * 0.7))
	for i in 6:  # Los leños que asoman del fuego.
		var turn := Basis(Vector3.UP, i * TAU / 6.0)
		l._box(fire + turn * Vector3(1.35, 0.55, 0.0), Vector3(1.2, 0.16, 0.16), StylePalette.LEATHER, false, turn * Basis(Vector3.FORWARD, 0.5))


## Detalles de cada casa: zócalo de piedra, vigas en las esquinas, ventanas con contraventanas y chimenea.
static func house(l: IronPassLayout, at: Vector3, basis: Basis, face: float, quarantine: bool) -> void:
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


# --- Piezas ---------------------------------------------------------------------

static func barrel(l: IronPassLayout, at: Vector3) -> void:
	l._cylinder(at + Vector3.UP * 0.5, 0.38, 1.0, StylePalette.WOOD)
	for y: float in [0.22, 0.78]:
		l._ring(at + Vector3.UP * y, 0.4, 0.07, StylePalette.SLATE_DARK)
	l._ring(at + Vector3.UP * 1.0, 0.31, 0.02, StylePalette.LEATHER)


static func crate(l: IronPassLayout, at: Vector3, yaw: float, size: float = 0.9) -> void:
	var basis := Basis(Vector3.UP, yaw)
	l._box(at + Vector3.UP * size * 0.5, Vector3.ONE * size, StylePalette.WOOD, true, basis)
	for y: float in [0.08, 0.92]:
		l._box(at + Vector3.UP * size * y, Vector3(size + 0.05, size * 0.12, size + 0.05), StylePalette.WOOD.darkened(0.3), false, basis)


static func _firewood(l: IronPassLayout, at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	for row in 3:
		for i in 7 - row:
			var log_at := Vector3((i - (6 - row) * 0.5) * 0.3, 0.14 + row * 0.25, 0.0)
			l._box(at + basis * log_at, Vector3(0.24, 0.24, 0.7), StylePalette.WOOD.darkened(0.08 * ((i + row) % 3)), false, basis * Basis(Vector3.BACK, i * 0.6))


static func _cart(l: IronPassLayout, at: Vector3, yaw: float) -> void:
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
		l._box(at + basis * Vector3(-1.55 + i * 1.02, 1.9 - height * 0.5, 0.0), Vector3(0.8, height, 0.03), StylePalette.BONE.darkened(0.05 * i), false, basis)


static func _garden(l: IronPassLayout, at: Vector3) -> void:
	for i in 4:
		l._box(at + Vector3(-1.8 + i * 1.2, 0.08, 0.0), Vector3(0.7, 0.16, 4.4), StylePalette.EARTH.darkened(0.2), false)
		for j in 4:  # Matas secas.
			l._box(at + Vector3(-1.8 + i * 1.2, 0.3, -1.6 + j * 1.05), Vector3(0.08, 0.35, 0.08), StylePalette.MOSS.darkened(0.15), false, Basis(Vector3.FORWARD, 0.4 * sin(i * 3.0 + j)))
	for z: float in [-2.8, 2.8]:
		fence(l, at + Vector3(-2.8, 0.0, z), at + Vector3(2.8, 0.0, z))


static func fence(l: IronPassLayout, from: Vector3, to: Vector3) -> void:
	var run: Vector3 = to - from
	var basis := Basis(Vector3.UP, atan2(-run.z, run.x))
	var posts: int = ceili(run.length() / 1.8)
	for i in posts + 1:
		l._box(from + run * (float(i) / posts) + Vector3.UP * 0.55, Vector3(0.12, 1.1, 0.12), StylePalette.WOOD, false, basis)
	for y: float in [0.45, 0.85]:
		l._box((from + to) * 0.5 + Vector3.UP * y, Vector3(run.length(), 0.1, 0.06), StylePalette.WOOD, false, basis)
