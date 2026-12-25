class_name SceneSet
extends LevelLayout
## Un decorado de una cinemática, hecho con las mismas piezas que los niveles (casas, tejados, puestos, montañas) y fundido
## como ellos en pocas mallas. Se construye en torno a su origen y se pone donde haga falta dentro del mundo de la escena.
## Los del prólogo: el salón, la calle de la capital, el mercado, la puerta de Lira y la salida a las montañas (docs/21 §D).

const PLASTER := RiverDressing.PLASTER
const BEAM := RiverDressing.BEAM
const TRIM := RiverDressing.TRIM
const DARK := StylePalette.SLATE_DARK
## El rojo de los estandartes de palacio, y el de la alfombra.
const BANNER := Color("6e2420")
## Cuánto hay de una silueta del mapa a la siguiente (la niebla tapa a las demás).
const VISION_GAP: float = 90.0


## Construye con `make` (una de las funciones de abajo) y devuelve el decorado, listo para poner en su sitio.
static func built(make: Callable) -> SceneSet:
	var made := SceneSet.new()
	made.world = StaticBody3D.new()
	made.add_child(made.world)
	make.call(made)
	made._batch.build(made)
	return made


func _exit_tree() -> void:
	pass  # Lo del nivel de verdad no se toca: sigue ahí, en pausa.


# --- La fogata ---------------------------------------------------------------------------------------

## Un claro en el monte, de noche: el cerco de piedras, los leños, hierba, un zurrón, pinos alrededor y las cumbres detrás.
static func camp(l: SceneSet) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	l._box(Vector3(0.0, -0.05, 0.0), Vector3(90.0, 0.1, 90.0), StylePalette.EARTH.darkened(0.15), false)
	for i in 11:
		var turn := Basis(Vector3.UP, TAU * i / 11.0) * Basis(Vector3.RIGHT, rng.randf_range(-0.2, 0.2))
		RiverDressing.leaves(l, turn * Vector3(0.0, 0.05, 0.5), Vector3(0.24, rng.randf_range(0.17, 0.25), 0.2), StylePalette.SLATE.darkened(rng.randf_range(0.0, 0.25)), turn)
	l._ring(Vector3(0.0, 0.015, 0.0), 0.42, 0.03, StylePalette.SLATE_DARK.darkened(0.3))
	for i in 5:  # Los leños, en punta hacia el centro.
		var turn := Basis(Vector3.UP, TAU * i / 5.0 + 0.3)
		var lean := turn * Basis(Vector3.RIGHT, 1.12)
		l._batch.add(MountainDressing._cone(0.035, 0.05, 0.56), Transform3D(lean, turn * Vector3(0.0, 0.13, -0.2)), StylePalette.WOOD.darkened(0.3 + 0.06 * (i % 3)))
	for i in 7:  # Leña de reserva.
		l._batch.add(MountainDressing._cone(0.05, 0.055, 0.75), Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(2.5, 0.06 + 0.1 * int(i > 3), -0.5) + Basis(Vector3.UP, 0.5) * Vector3((i % 4) * 0.115 + 0.055 * int(i > 3), 0.0, 0.0)), StylePalette.WOOD.darkened(0.08 * (i % 3)))
	RiverDressing.clump(l, Vector3(1.85, 0.17, 1.0), Vector3(0.42, 0.38, 0.34), StylePalette.LEATHER)
	var tufts: Array = []
	var trees: Array = []
	for i in 560:
		var spot: Vector3 = Basis(Vector3.UP, rng.randf() * TAU) * Vector3(0.0, 0.0, rng.randf_range(1.9, 15.0))
		tufts.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.4, 1.0)), spot), FOREST.darkened(rng.randf_range(0.0, 0.25))])
	for i in 90:
		var far: float = rng.randf_range(8.5, 34.0)
		trees.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.35)), Basis(Vector3.UP, rng.randf_range(0.75, TAU - 0.75)) * Vector3(0.0, -0.1, far)), FOREST.darkened(rng.randf_range(0.2, 0.45))])
	Greenery.grass(l, tufts)
	Greenery.pines(l, trees, false)


# --- El salón del Regente ----------------------------------------------------------------------------

## Lo que viste el salón: suelo de losas, basas y capiteles, costillas en el techo, el asiento, candelabros y colgaduras.
static func hall(l: SceneSet) -> void:
	for x in 8:
		for z in 20:
			var tone: Color = StylePalette.STONE.darkened(0.28 + 0.09 * ((x + z) % 2) + 0.03 * ((x * 7 + z * 3) % 4))
			l._box(Vector3(-4.4 + x * 1.257, 0.004, 9.9 - z * 1.257), Vector3(1.22, 0.012, 1.22), tone, false)
	for side: float in [-1.0, 1.0]:
		l._box(Vector3(side * 0.84, 0.024, 0.0), Vector3(0.07, 0.012, 14.0), StylePalette.STRAW.darkened(0.2), false)  # Orla de la alfombra.
		for z: float in [-6.0, -2.0, 2.0, 6.0]:
			l._box(Vector3(side * 3.6, 0.28, z), Vector3(1.1, 0.56, 1.1), TRIM.darkened(0.25), false)
			l._box(Vector3(side * 3.6, 0.66, z), Vector3(0.9, 0.2, 0.9), TRIM.darkened(0.1), false)
			l._box(Vector3(side * 3.6, 5.5, z), Vector3(0.96, 0.24, 0.96), TRIM, false)
			l._box(Vector3(side * 3.6, 5.8, z), Vector3(1.2, 0.36, 1.2), TRIM.darkened(0.12), false)
			for i in 4:  # Las costillas que cierran el techo.
				var a: float = i * 0.36
				l._box(Vector3(side * (3.6 - sin(a) * 2.6 - i * 0.28), 6.1 + (1.0 - cos(a)) * 0.4 + i * 0.36, z), Vector3(1.25, 0.34, 0.4), BEAM, false, Basis(Vector3.BACK, side * -(0.65 - i * 0.16)))
			# Candelabro de pie delante de cada pilar.
			if absf(z) < 5.0:
				var foot := Vector3(side * 2.7, 0.0, z)
				l._box(foot + Vector3.UP * 0.03, Vector3(0.34, 0.06, 0.34), DARK, false)
				l._box(foot + Vector3.UP * 0.75, Vector3(0.05, 1.5, 0.05), DARK, false)
				l._box(foot + Vector3.UP * 1.5, Vector3(0.05, 0.05, 0.5), DARK, false)
				for k: float in [-0.22, 0.0, 0.22]:
					l._box(foot + Vector3(0.0, 1.6, k), Vector3(0.05, 0.16, 0.05), StylePalette.BONE, false)
					Campfire.candle_flame(l, foot + Vector3(0.0, 1.68, k))
		# Zócalo y colgaduras entre pilares.
		l._box(Vector3(side * 4.74, 0.55, -2.0), Vector3(0.14, 1.1, 25.8), BEAM.darkened(0.1), false)
		l._box(Vector3(side * 4.7, 1.14, -2.0), Vector3(0.2, 0.1, 25.8), BEAM.lightened(0.08), false)
	for z: float in [-4.0, 0.0, 4.0]:
		l._batch.cloth(Vector3(-4.72, 5.6, z), Vector2(1.5, 3.6), BANNER.darkened(0.12), Basis(Vector3.UP, PI * 0.5), 0.05)
	l._box(Vector3(0.0, 7.35, -2.0), Vector3(10.0, 0.2, 26.0), BEAM.darkened(0.35), false)
	# El muro de la entrada, con su puerta de dos hojas.
	for side: float in [-1.0, 1.0]:
		l._box(Vector3(side * 3.35, 3.5, 11.0), Vector3(3.6, 7.0, 0.4), StylePalette.STONE.darkened(0.25), false)
		l._box(Vector3(side * 0.78, 1.75, 11.0), Vector3(1.5, 3.5, 0.16), BEAM.lightened(0.06), false)
		l._box(Vector3(side * 1.58, 1.85, 10.9), Vector3(0.22, 3.7, 0.4), TRIM.darkened(0.1), false)
		for y: float in [0.8, 2.7]:
			l._box(Vector3(side * 0.8, y, 10.9), Vector3(1.4, 0.12, 0.05), DARK, false)
	l._box(Vector3(0.0, 5.3, 11.0), Vector3(3.2, 3.4, 0.4), StylePalette.STONE.darkened(0.25), false)
	l._box(Vector3(0.0, 3.7, 10.9), Vector3(3.6, 0.26, 0.4), TRIM.darkened(0.1), false)
	# Dos escalones y el asiento: alto, sencillo, vacío casi siempre.
	l._box(Vector3(0.0, 0.12, -4.25), Vector3(5.6, 0.24, 0.9), TRIM.darkened(0.3), false)
	l._box(Vector3(0.0, 0.52, -6.0), Vector3(2.0, 0.04, 2.9), BANNER, false)
	var seat := Vector3(0.0, 0.5, -7.6)
	l._box(seat + Vector3(0.0, 0.25, 0.0), Vector3(1.1, 0.5, 0.9), BEAM, false)
	l._box(seat + Vector3(0.0, 0.54, 0.02), Vector3(0.92, 0.09, 0.8), BANNER.darkened(0.1), false)
	l._box(seat + Vector3(0.0, 1.35, -0.42), Vector3(1.1, 2.1, 0.12), BEAM, false)
	for side: float in [-1.0, 1.0]:
		l._box(seat + Vector3(side * 0.5, 0.85, 0.05), Vector3(0.12, 0.1, 0.8), BEAM.lightened(0.06), false)
		l._box(seat + Vector3(side * 0.5, 0.7, 0.42), Vector3(0.1, 0.4, 0.1), BEAM, false)
		l._box(seat + Vector3(side * 0.55, 1.4, -0.42), Vector3(0.14, 2.5, 0.16), BEAM.darkened(0.15), false)


## Lo que hay por la mesa del mapa: velas, tintero, cartas y un taburete.
static func desk(l: SceneSet) -> void:
	for spot: Vector2 in [Vector2(-0.72, -0.44), Vector2(0.74, 0.42)]:
		l._ring(Vector3(spot.x, 0.9, spot.y), 0.07, 0.02, DARK)
	l._ring(Vector3(0.72, 0.93, -0.4), 0.035, 0.07, DARK)
	l._box(Vector3(0.745, 1.02, -0.4), Vector3(0.008, 0.2, 0.02), StylePalette.BONE, false, Basis(Vector3.BACK, -0.3))
	for i in 4:
		l._box(Vector3(-0.68, 0.9 + i * 0.006, 0.36), Vector3(0.2, 0.004, 0.28), StylePalette.BONE.darkened(0.05 * i), false, Basis(Vector3.UP, 0.2 * i))
	l._ring(Vector3(0.2, 0.46, -0.95), 0.2, 0.06, BEAM.lightened(0.05))
	for i in 3:
		l._box(Vector3(0.2, 0.22, -0.95) + Basis(Vector3.UP, i * 2.1) * Vector3(0.12, 0.0, 0.0), Vector3(0.05, 0.44, 0.05), BEAM, false)


# --- La capital --------------------------------------------------------------------------------------

## Una calle que sube al palacio (hacia −Z), con el reparto del pan a la derecha.
static func capital(l: SceneSet) -> void:
	l._box(Vector3(0.0, -0.1, 0.0), Vector3(90.0, 0.2, 110.0), RiverDressing.STREET.darkened(0.3), false)
	RiverDressing.street(l, Vector3(0.0, 0.0, 34.0), Vector3(0.0, 0.0, -17.0), 5.2)
	RiverDressing.paving(l, Rect2(-9.0, -18.0, 18.0, 50.0), 0.0)
	var i: int = 0
	for z: float in [27.0, 17.0, 7.0]:
		for side: float in [-1.0, 1.0]:
			var tall: float = 5.4 + 0.7 * ((i * 5) % 3)
			RiverDressing.house(l, Vector3(side * 8.6, 0.0, z + side * 1.4), Basis(), Vector3(7.6, tall, 8.0), -side, RiverDressing.PAINTS[i % 4])
			RiverDressing.far_house(l, Vector3(side * 20.0, 1.0, z - 3.0), side * 0.2, Vector3(8.0, 7.5 + (i % 3), 8.0), PLASTER.darkened(0.12))
			i += 1
	for side: float in [-1.0, 1.0]:  # La plaza de palacio.
		RiverDressing.far_house(l, Vector3(side * 18.0, 0.0, -8.0), PI * 0.5, Vector3(9.0, 7.5, 8.0), PLASTER.darkened(0.06))
		RiverDressing.tree(l, Vector3(side * 8.6, 0.0, -7.0), 1.0)
		RiverDressing.planter(l, Vector3(side * 3.5, 0.0, -16.0), 1.0)
	palace(l, Vector3(0.0, 0.0, -20.0))
	for row in 2:  # La ciudad sigue por detrás de quien mira.
		for x in 9:
			RiverDressing.far_house(l, Vector3(-40.0 + x * 10.0, 0.0, 40.0 + row * 12.0 + (x % 2) * 2.0), PI * 0.5 * (x % 2), Vector3(8.0, 7.0 + 1.4 * ((x * 3 + row) % 3), 8.5), PLASTER.darkened(0.05 * (x % 4)))
	for side: float in [-1.0, 1.0]:
		for k in 4:
			RiverDressing.far_house(l, Vector3(side * 32.0, 0.0, -4.0 + k * 11.0), 0.1 * k, Vector3(8.0, 8.5 + (k % 2), 8.0), PLASTER.darkened(0.1))
	RiverDressing.well(l, Vector3(-4.6, 0.0, -4.5), false)  # El pozo viejo.
	# El pan.
	var table := Vector3(4.3, 0.0, 1.5)
	RiverDressing.stall(l, table, -PI * 0.5, StylePalette.STRAW, 0)
	for k in 12:
		RiverDressing.clump(l, table + Vector3(-0.2 + 0.3 * (k % 2), 1.06 + 0.12 * int(k > 8), -1.05 + 0.2 * k * (1.0 if k <= 8 else 0.55)), Vector3(0.24, 0.17, 0.36), Color("8c6a3c").lightened(0.06 * (k % 3)))
	for k in 3:
		RiverDressing.sacks(l, table + Vector3(1.0, 0.0, -1.6 + k * 1.5), 2)
	PassDressing.cart(l, Vector3(7.6, 0.0, -1.8), 0.4)
	for spot: Vector3 in [Vector3(-4.1, 0.0, 12.6), Vector3(-4.3, 0.0, 22.6), Vector3(4.2, 0.0, 12.0)]:
		PassDressing.barrel(l, spot)
	# La puerta con la tela gris: nadie se para en ella.
	var door := Vector3(-4.58, 0.0, 5.6)
	l._batch.cloth(door + Vector3(0.0, 2.0, 0.0), Vector2(0.24, 1.0), CLOTH, Basis(Vector3.UP, PI * 0.5), 0.5)
	l._box(door + Vector3(0.0, 2.02, 0.0), Vector3(0.1, 0.09, 0.34), CLOTH.darkened(0.15), false)


## La fachada de palacio: muralla clara, puerta en arco, dos torres y los estandartes lisos.
static func palace(l: SceneSet, at: Vector3) -> void:
	for side: float in [-1.0, 1.0]:
		l._box(at + Vector3(side * 13.6, 4.6, 0.0), Vector3(21.0, 9.2, 2.0), FORT.lightened(0.1), false)
		l._box(at + Vector3(side * 13.6, 0.5, 0.2), Vector3(21.2, 1.0, 2.0), FORT.darkened(0.15), false)
		l._box(at + Vector3(side * 13.6, 9.3, 0.0), Vector3(21.2, 0.3, 2.5), TRIM, false)
		for i in 12:
			l._box(at + Vector3(side * (3.9 + i * 1.75), 9.85, 0.8), Vector3(0.95, 0.9, 0.5), FORT.lightened(0.06), false)
		RiverDressing.tower(l, at + Vector3(side * 8.4, 0.0, -1.2), 0.0, 14.5)
		l._batch.cloth(at + Vector3(side * 4.5, 8.0, 1.16), Vector2(1.5, 5.0), BANNER, Basis(), 0.18)
	RiverDressing.gate(l, at, 6.2, Basis(), 8.6)
	for i in 4:
		l._box(at + Vector3(0.0, 0.08 + i * 0.16, 3.2 - i * 0.5), Vector3(8.4 - i * 0.4, 0.16, 0.6), TRIM.darkened(0.06 * (i % 2)), false)
	l._box(at + Vector3(0.0, 0.6, -2.0), Vector3(7.0, 0.1, 7.0), TRIM.darkened(0.2), false)
	# El cuerpo del palacio, detrás.
	RiverDressing.far_house(l, at + Vector3(0.0, 4.0, -17.0), PI * 0.5, Vector3(15.0, 13.0, 24.0), PLASTER)
	RiverDressing.tower(l, at + Vector3(-13.0, 6.0, -22.0), 0.0, 23.0)


# --- Los recuerdos -----------------------------------------------------------------------------------

## El mercado, de día: puestos llenos, casas con flores y un tilo.
static func market(l: SceneSet) -> void:
	l._box(Vector3(0.0, -0.1, 0.0), Vector3(60.0, 0.2, 60.0), RiverDressing.STREET.darkened(0.1), false)
	RiverDressing.paving(l, Rect2(-10.0, -6.0, 20.0, 14.0), 0.0)
	for i in 4:
		RiverDressing.stall(l, Vector3(-5.6 + i * 3.7, 0.0, -4.6 - 0.35 * (i % 2)), 0.06 * (i - 1.5), [StylePalette.STRAW, StylePalette.STEEL, StylePalette.LEATHER, StylePalette.STRAW.darkened(0.1)][i], 4)
	for i in 4:
		RiverDressing.house(l, Vector3(-14.0 + i * 9.2, 0.0, -11.6), Basis(Vector3.UP, -PI * 0.5), Vector3(7.4, 5.6 + 0.6 * (i % 2), 8.4), 1.0, RiverDressing.PAINTS[i])
	RiverDressing.tree(l, Vector3(-4.8, 0.0, -1.2), 0.9)
	RiverDressing.bucket(l, Vector3(2.9, 0.0, -2.7))
	RiverDressing.sacks(l, Vector3(4.2, 0.0, -2.9), 3)


## La casa de Lira: su cuarto (x < 2) y, al otro lado de la pared, el pasillo donde se queda Kael (x > 2). La puerta, en z = 1.
static func home(l: SceneSet) -> void:
	var boards := BEAM.lightened(0.04)
	for i in 24:
		l._box(Vector3(1.4, -0.04, -5.8 + i * 0.5), Vector3(9.6, 0.08, 0.48), boards.darkened(0.05 * ((i * 3) % 4)), false)
	l._box(Vector3(-0.75, 1.5, -2.0), Vector3(5.4, 3.0, 0.2), PLASTER.darkened(0.3), false)
	l._box(Vector3(-3.4, 1.5, 0.6), Vector3(0.2, 3.0, 5.4), PLASTER.darkened(0.32), false)
	for z: float in [-0.9, 1.1]:  # Los pies derechos de la pared.
		l._box(Vector3(-3.27, 1.5, z), Vector3(0.1, 3.0, 0.16), BEAM, false)
	l._box(Vector3(-3.27, 2.86, 0.6), Vector3(0.12, 0.2, 5.4), BEAM, false)
	l._box(Vector3(4.5, 1.5, -3.4), Vector3(5.0, 3.0, 0.2), PLASTER.darkened(0.35), false)
	for part: Array in [[-2.4, 5.6], [3.8, 4.4]]:  # La pared del cuarto, con el hueco de la puerta.
		l._box(Vector3(2.0, 1.5, part[0]), Vector3(0.2, 3.0, part[1]), PLASTER.darkened(0.3), false)
	l._box(Vector3(2.0, 2.65, 1.0), Vector3(0.2, 0.7, 1.2), PLASTER.darkened(0.3), false)
	for z: float in [0.38, 1.62]:
		l._box(Vector3(2.0, 1.15, z), Vector3(0.3, 2.3, 0.12), BEAM, false)
	l._box(Vector3(2.0, 2.32, 1.0), Vector3(0.3, 0.13, 1.4), BEAM, false)
	for i in 5:  # Las tablas de la puerta: por debajo pasa la luz.
		l._box(Vector3(2.0, 1.2, 0.56 + i * 0.22), Vector3(0.08, 2.14, 0.21), boards.darkened(0.12 + 0.05 * (i % 2)), false)
	for y: float in [0.55, 1.85]:
		l._box(Vector3(2.055, y, 1.0), Vector3(0.05, 0.12, 1.08), BEAM, false)
	l._box(Vector3(2.1, 1.1, 1.42), Vector3(0.08, 0.05, 0.14), DARK, false)
	for side: float in [-1.0, 1.0]:  # La tela gris, por los dos lados.
		l._batch.cloth(Vector3(2.0 + side * 0.13, 1.62, 1.44), Vector2(0.16, 0.6), CLOTH, Basis(Vector3.UP, PI * 0.5), 0.12)
	# El cuarto: la cama hecha, la mesilla con un cuenco, el arcón y la ventana.
	l._box(Vector3(0.0, 0.24, -0.9), Vector3(1.06, 0.18, 1.94), BEAM, false)
	for x: float in [-0.5, 0.5]:
		for z: float in [-1.84, 0.04]:
			l._box(Vector3(x, 0.4 if z < -1.0 else 0.28, z), Vector3(0.09, 0.8 if z < -1.0 else 0.56, 0.09), BEAM.darkened(0.15), false)
	l._box(Vector3(0.0, 0.6, -1.84), Vector3(1.0, 0.3, 0.06), BEAM, false)
	l._box(Vector3(0.0, 0.39, -0.9), Vector3(0.96, 0.14, 1.84), StylePalette.BONE.darkened(0.1), false)
	l._box(Vector3(0.0, 0.47, -0.55), Vector3(1.02, 0.07, 1.15), StylePalette.STEEL.darkened(0.1), false)
	l._box(Vector3(0.0, 0.5, -1.14), Vector3(1.02, 0.04, 0.2), StylePalette.BONE, false)
	RiverDressing.clump(l, Vector3(0.0, 0.52, -1.55), Vector3(0.62, 0.2, 0.36), StylePalette.BONE)
	l._box(Vector3(-0.95, 0.28, -1.6), Vector3(0.45, 0.56, 0.45), BEAM.lightened(0.05), false)
	l._ring(Vector3(-0.95, 0.6, -1.6), 0.1, 0.07, StylePalette.STONE)
	l._box(Vector3(1.4, 0.26, -1.5), Vector3(0.8, 0.52, 0.5), BEAM, false)
	l._box(Vector3(1.4, 0.55, -1.5), Vector3(0.86, 0.07, 0.56), BEAM.lightened(0.07), false)
	for x: float in [-0.42, 0.42]:
		l._box(Vector3(-1.3 + x, 1.7, -1.88), Vector3(0.08, 1.0, 0.06), BEAM, false)
	for y: float in [1.2, 1.7, 2.2]:
		l._box(Vector3(-1.3, y, -1.88), Vector3(0.92, 0.07, 0.06), BEAM, false)
	# El pasillo: un banco y el petate de quien tiene que irse.
	l._box(Vector3(3.6, 0.4, -3.0), Vector3(1.4, 0.08, 0.4), BEAM.lightened(0.05), false)
	for x: float in [3.05, 4.15]:
		l._box(Vector3(x, 0.19, -3.0), Vector3(0.08, 0.38, 0.36), BEAM, false)
	RiverDressing.clump(l, Vector3(2.37, 0.2, -1.3), Vector3(0.46, 0.44, 0.62), StylePalette.LEATHER)
	l._box(Vector3(2.37, 0.42, -1.3), Vector3(0.12, 0.1, 0.62), StylePalette.WOOD, false)


## Las cinco siluetas que Kael imagina mientras el Regente habla: una puerta, un fuego, una peña, una máquina y un llano.
static func visions(l: SceneSet) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in 5:
		var at := Vector3(i * VISION_GAP, 0.0, 0.0)
		l._box(at + Vector3(0.0, -0.1, 0.0), Vector3(60.0, 0.2, 60.0), StylePalette.SLATE_DARK.darkened(0.2), false)
		match i:
			0:  # Un portón enorme, con una cadena cruzada.
				for side: float in [-1.0, 1.0]:
					l._box(at + Vector3(side * 1.5, 2.6, -3.0), Vector3(2.9, 5.2, 0.3), BEAM.darkened(0.2), false)
					l._box(at + Vector3(side * 5.2, 3.6, -3.1), Vector3(4.4, 7.2, 1.0), FORT.darkened(0.25), false)
					for y: float in [0.9, 2.6, 4.3]:
						l._box(at + Vector3(side * 1.5, y, -2.82), Vector3(2.8, 0.18, 0.06), DARK, false)
				l._box(at + Vector3(0.0, 6.2, -3.1), Vector3(15.0, 2.0, 1.0), FORT.darkened(0.25), false)
				for k in 15:
					var x: float = -2.8 + k * 0.4
					l._ring(at + Vector3(x, 2.25 + 0.05 * x * x, -2.7), 0.17, 0.05, DARK.lightened(0.1), Basis(Vector3.RIGHT, PI * 0.5 if k % 2 else 0.35))
			1:  # Mantas y leña ardiendo; detrás, el tejado de una casa.
				RiverDressing.clump(l, at + Vector3(1.3, 0.2, -2.8), Vector3(2.2, 0.7, 1.6), CLOTH.darkened(0.35))
				for k in 7:
					l._batch.add(MountainDressing._cone(0.05, 0.07, 1.9), Transform3D(Basis(Vector3.UP, k * 0.9) * Basis(Vector3.RIGHT, 1.0), at + Vector3(1.3, 0.45, -2.8)), StylePalette.WOOD.darkened(0.4))
				_cabin(l, at + Vector3(-5.5, 0.0, -8.5), -1.1)
			2:  # La peña, y los pinos que asoman debajo.
				l._rock_mesh(at + Vector3(0.0, -0.4, -1.0), Vector3(3.4, 1.95, 2.8), StylePalette.SLATE)
				l._rock_mesh(at + Vector3(-3.6, -0.4, -4.0), Vector3(4.0, 4.6, 3.4), StylePalette.SLATE)
				l._rock_mesh(at + Vector3(4.4, -0.4, -6.0), Vector3(5.0, 6.4, 4.0), StylePalette.SLATE)
				var trees: Array = []
				for k in 12:
					trees.append([Transform3D(Basis(Vector3.UP, k).scaled(Vector3.ONE * rng.randf_range(0.7, 1.2)), at + Vector3(rng.randf_range(-9.0, 9.0), -0.3, rng.randf_range(-11.0, -6.0))), FOREST.darkened(0.4)])
				Greenery.pines(l, trees, false)
			3:
				RiverDressing.half_machine(l, at + Vector3(0.9, 0.0, -0.6), 0.7)
				RiverDressing.beams(l, at + Vector3(3.6, 0.0, -3.0))
			4:  # Nada. Un hombre sentado y, a su lado, algo clavado en el suelo.
				l._box(at + Vector3(0.75, 0.62, -0.1), Vector3(0.05, 1.05, 0.015), StylePalette.STEEL, false, Basis(Vector3.BACK, 0.12))
				l._box(at + Vector3(0.69, 1.14, -0.1), Vector3(0.26, 0.04, 0.05), DARK, false, Basis(Vector3.BACK, 0.12))
				l._box(at + Vector3(0.675, 1.26, -0.1), Vector3(0.035, 0.22, 0.035), StylePalette.LEATHER, false, Basis(Vector3.BACK, 0.12))


# --- La salida --------------------------------------------------------------------------------------------

## La última puerta de la capital (z = 12) y el valle que sube a las montañas (hacia −Z).
static func road(l: SceneSet) -> void:
	var ground := Relief.new(5)
	ground.climbs = [[-26.0, 0.0], [-58.0, 5.0], [-96.0, 9.0]]
	ground.bends = [[-20.0, 0.0], [-46.0, 5.0], [-74.0, -5.0], [-100.0, 3.0]]
	var t := Terrain.new(8)
	t.relief = ground
	t.rooms = [Rect2(-15.0, -34.0, 30.0, 66.0), Rect2(-7.0, -104.0, 14.0, 74.0)]
	t.area = Rect2(-46.0, -122.0, 92.0, 160.0)
	t.reach = 230.0
	t.climb = 0.85
	t.wall = 4.0
	t.side = func(x: float, z: float) -> float:
		return lerpf(-1.0, 1.0, smoothstep(24.0, 12.0, x - 0.25 * z)) if z < 4.0 else 1.0
	t.paint = func(x: float, z: float) -> Color:
		var way: float = absf(x - 0.7 * sin(z * 0.17)) - 1.3
		var trail: float = 1.0 - smoothstep(0.0, 1.8, way)
		return Color(trail, 0.75 * smoothstep(0.2, 2.6, way), 0.8 * maxf(smoothstep(75.0, 140.0, -z), smoothstep(70.0, 120.0, absf(x))), 0.0)
	t.colors = {"ground": DIRT, "path": PATH, "grass": FOREST, "rock": Color("4a4d4f"), "snow": Color("6f757b")}
	t.build(l, l.world)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var tufts: Array = []
	var trees: Array = []
	for i in 420:
		var x: float = rng.randf_range(-14.0, 14.0)
		var z: float = rng.randf_range(-40.0, 10.0)
		if absf(x) > 2.4:
			tufts.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.4)), ground.place(Vector3(x, t.height(x, z) - ground.lift(x, z), z))), FOREST.lightened(rng.randf_range(0.0, 0.2))])
	for i in 420:
		var x: float = rng.randf_range(-44.0, 30.0)
		var z: float = rng.randf_range(-118.0, 8.0)
		if t.outside(x, z) > 2.5 and t.outside(x, z) < 13.0 and z < 2.0:
			trees.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.5)), Vector3(x + ground.bend(z), t.height(x, z) - 0.2, z)), FOREST.darkened(rng.randf_range(0.05, 0.3))])
	Greenery.grass(l, tufts)
	Greenery.pines(l, trees, false)
	# La puerta de la ciudad.
	for side: float in [-1.0, 1.0]:
		l._box(Vector3(side * 16.0, 3.4, 12.0), Vector3(26.0, 6.8, 1.8), FORT, false)
		l._box(Vector3(side * 16.0, 6.9, 12.0), Vector3(26.2, 0.3, 2.2), TRIM.darkened(0.1), false)
		for i in 11:
			l._box(Vector3(side * (4.4 + i * 1.9), 7.4, 11.3), Vector3(1.0, 0.8, 0.45), FORT, false)
		RiverDressing.tower(l, Vector3(side * 6.8, 0.0, 13.6), 0.0, 10.5)
		PassDressing.fence(l, Vector3(side * 3.2, 0.0, 6.0), Vector3(side * 4.2, 0.0, -8.0))
	RiverDressing.gate(l, Vector3(0.0, 0.0, 12.0), 4.6, Basis(), 6.6)
	RiverDressing.street(l, Vector3(0.0, 0.0, 31.0), Vector3(0.0, 0.0, 9.0), 4.6)
	for i in 4:  # Por el arco se ve la ciudad: la calle, con sus casas, y más tejados al fondo.
		var side: float = -1.0 if i % 2 == 0 else 1.0
		RiverDressing.house(l, Vector3(side * 6.9, 0.0, 19.5 + 8.6 * int(i / 2.0)), Basis(), Vector3(7.6, 5.4 + 0.7 * (i % 3), 8.0), -side, RiverDressing.PAINTS[i])
	for x in 5:
		RiverDressing.far_house(l, Vector3(-18.0 + x * 9.0, 0.0, 37.0 + 2.0 * (x % 2)), PI * 0.5 * (x % 2), Vector3(8.4, 7.5 + 1.3 * ((x * 3) % 4), 8.5), PLASTER.darkened(0.05 * (x % 4)))
	PassDressing.cart(l, PrologueStage.CARTER_AT + Vector3(1.9, 0.0, -1.2), 0.25)
	RiverDressing.sacks(l, PrologueStage.CARTER_AT + Vector3(0.7, 0.0, -1.5), 2)
	PassDressing.barrel(l, Vector3(3.4, 0.0, 9.8))
	PassDressing.crate(l, Vector3(4.3, 0.0, 9.6), 0.3)


# --- Los finales -------------------------------------------------------------------------------------------

## Un llano entre laderas, con un camino a lo largo (z), hierba, pinos y las montañas detrás.
static func _valley(l: SceneSet, id: int, path: float, clear: Rect2) -> void:
	var t := Terrain.new(id)
	t.relief = Relief.new(id)
	t.rooms = [Rect2(-19.0, -58.0, 38.0, 116.0)]
	t.area = Rect2(-60.0, -100.0, 120.0, 200.0)
	t.reach = 230.0
	t.climb = 0.8
	t.wall = 3.0
	t.paint = func(x: float, z: float) -> Color:
		var way: float = absf(x - 0.5 * sin(z * 0.15)) - path
		var trail: float = 1.0 - smoothstep(0.0, 1.6, way)
		return Color(trail, 0.7 * smoothstep(0.2, 3.0, way), 0.8 * maxf(smoothstep(75.0, 140.0, absf(z)), smoothstep(65.0, 115.0, absf(x))), 0.0)
	t.colors = {"ground": DIRT, "path": PATH, "grass": FOREST, "rock": Color("4a4d4f"), "snow": Color("6f757b")}
	t.build(l, l.world)
	var rng := RandomNumberGenerator.new()
	rng.seed = id
	var tufts: Array = []
	var trees: Array = []
	for i in 420:
		var at := Vector2(rng.randf_range(-18.0, 18.0), rng.randf_range(-30.0, 30.0))
		if absf(at.x) > path + 0.8 and not clear.has_point(at):
			tufts.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.3)), Vector3(at.x, t.height(at.x, at.y), at.y)), FOREST.lightened(rng.randf_range(0.0, 0.2))])
	for i in 420:
		var x: float = rng.randf_range(-48.0, 48.0)
		var z: float = rng.randf_range(-88.0, 88.0)
		if t.outside(x, z) > 2.5 and t.outside(x, z) < 16.0:
			trees.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.5)), Vector3(x, t.height(x, z) - 0.2, z)), FOREST.darkened(rng.randf_range(0.05, 0.3))])
	Greenery.grass(l, tufts)
	Greenery.pines(l, trees, false)


## La puerta de la frontera, abierta: a este lado (z > 0) el camino; al otro, las tiendas del Abrigo.
static func frontier(l: SceneSet) -> void:
	_valley(l, 21, 1.6, Rect2())
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var timber := BEAM.lightened(0.06)
	for side: float in [-1.0, 1.0]:
		for i in 44:  # La empalizada, tronco a tronco.
			var tall: float = rng.randf_range(4.1, 4.7)
			var x: float = side * (3.0 + i * 0.47)
			l._cylinder(Vector3(x, tall * 0.5, rng.randf_range(-0.05, 0.05)), 0.24, tall, timber.darkened(rng.randf_range(0.0, 0.2)))
		for y: float in [1.1, 3.2]:
			l._box(Vector3(side * 13.2, y, -0.3), Vector3(20.4, 0.2, 0.14), timber.darkened(0.25), false)
		l._cylinder(Vector3(side * 2.5, 2.9, 0.0), 0.34, 5.8, timber.darkened(0.2))
		var turn := Basis(Vector3.UP, side * 0.2)
		for i in 5:  # La hoja, abierta hacia dentro.
			l._box(Vector3(side * 2.55, 2.0, 0.0) + turn * Vector3(0.0, 0.0, -0.4 - i * 0.46), Vector3(0.14, 3.9, 0.43), timber.darkened(0.06 * (i % 3)), false, turn)
		for y: float in [0.8, 3.1]:
			l._box(Vector3(side * 2.55, y, 0.0) + turn * Vector3(side * -0.1, 0.0, -1.35), Vector3(0.08, 0.18, 2.3), DARK, false, turn)
		for i in 3:
			_tent(l, Vector3(side * (8.0 + (i % 2)), 0.0, -9.0 - i * 8.5), side * PI * 0.5 + 0.15 * (i - 1))
		PassDressing.fence(l, Vector3(side * 3.4, 0.0, 3.0), Vector3(side * 4.4, 0.0, 17.0))
	l._box(Vector3(0.0, 5.2, 0.0), Vector3(6.4, 0.42, 0.5), timber.darkened(0.2), false)
	PassDressing.cart(l, Vector3(-5.2, 0.0, -5.0), 0.7)
	PassDressing.barrel(l, Vector3(4.9, 0.0, -2.0))
	PassDressing.crate(l, Vector3(5.7, 0.0, -2.3), 0.4)


## Tienda larga, abierta por delante (hacia −Z girada `yaw`).
static func _tent(l: SceneSet, at: Vector3, yaw: float) -> void:
	var turn := Basis(Vector3.UP, yaw)
	var canvas := StylePalette.BONE.darkened(0.22)
	for side: float in [-1.0, 1.0]:
		l._box(at + turn * Vector3(side * 1.25, 1.5, 0.0), Vector3(0.08, 3.9, 5.6), canvas.darkened(0.05 if side > 0.0 else 0.0), false, turn * Basis(Vector3.BACK, side * 0.7))
		for z: float in [-2.4, 2.4]:
			l._box(at + turn * Vector3(side * 2.95, 0.3, z), Vector3(1.1, 0.03, 0.03), StylePalette.LEATHER, false, turn * Basis(Vector3.BACK, -side * 0.6))
	var back := PrismMesh.new()
	back.size = Vector3(5.0, 3.0, 0.06)
	l._batch.add(back, Transform3D(turn, at + turn * Vector3(0.0, 1.5, 2.6)), canvas.darkened(0.12))
	l._box(at + turn * Vector3(0.0, 3.0, 0.0), Vector3(0.12, 0.12, 6.0), BEAM, false, turn)


## Una casa de la montaña, como las del Paso: la puerta mira a +X girada `yaw`.
static func _cabin(l: SceneSet, at: Vector3, yaw: float) -> void:
	var turn := Basis(Vector3.UP, yaw)
	l._box(at + Vector3(0.0, 1.75, 0.0), Vector3(6.0, 3.5, 6.0), PLASTER.darkened(0.25), false, turn)
	for side: float in [-1.0, 1.0]:
		l._box(at + turn * Vector3(side * 1.55, 4.4, 0.0), Vector3(3.8, 0.25, 6.6), BEAM.darkened(0.1), false, turn * Basis(Vector3.FORWARD, side * 0.6))
	l._box(at + turn * Vector3(3.03, 1.1, 0.0), Vector3(0.05, 2.2, 1.2), Color(0.2, 0.15, 0.1), false, turn)
	PassDressing.house(l, at, turn, 1.0, false)


## Cuatro casas cerradas en un llano, cada una con su tela gris en la puerta. Nadie.
static func empty_houses(l: SceneSet) -> void:
	_valley(l, 35, 1.4, Rect2(-14.0, -16.0, 26.0, 12.0))
	for i in 4:
		var at := Vector3(-11.0 + i * 7.6, 0.0, -11.5 - 1.6 * (i % 2))
		_cabin(l, at, -PI * 0.5 + 0.08 * (i - 1.5))
		l._batch.cloth(at + Vector3(0.75, 2.3, 3.16), Vector2(0.3, 1.3), CLOTH, Basis(), 0.12)
	PassDressing.fence(l, Vector3(-9.0, 0.0, -4.0), Vector3(-9.0, 0.0, 6.0))
	PassDressing.cart(l, Vector3(-4.8, 0.0, -5.6), 1.1)
	PassDressing.barrel(l, Vector3(4.6, 0.0, -7.6))


## El patio del lazareto: las casas, el tendedero, el caldero en el fuego, leña y un banco.
static func lazaret(l: SceneSet) -> void:
	_valley(l, 33, 1.0, Rect2(-9.0, -9.0, 14.0, 13.0))
	for i in 3:
		_cabin(l, Vector3(-9.0 + i * 7.5, 0.0, -10.0 - (i % 2)), -PI * 0.5 + 0.06 * (i - 1))
	for i in 4:  # El tendedero.
		l._cylinder(Vector3(-4.5 + i * 2.6, 1.0, -2.2), 0.06, 2.0, BEAM)
	l._box(Vector3(-0.6, 1.95, -2.2), Vector3(7.8, 0.025, 0.025), StylePalette.STRAW, false)
	for i in 6:
		l._batch.cloth(Vector3(-3.85 + i * 1.28, 1.95, -2.2), Vector2(1.08, 1.0 + 0.2 * ((i * 2) % 3)), [StylePalette.BONE, StylePalette.STEEL, StylePalette.STRAW][i % 3].darkened(0.12), Basis())
	# El caldero de hervir las vendas, y la leña.
	l._ring(Vector3(-1.9, 0.72, 0.9), 0.36, 0.42, DARK)
	l._cylinder(Vector3(-1.9, 0.54, 0.9), 0.33, 0.1, DARK)
	for i in 3:
		var leg := Basis(Vector3.UP, TAU * i / 3.0)
		l._box(Vector3(-1.9, 0.32, 0.9) + leg * Vector3(0.3, 0.0, 0.0), Vector3(0.05, 0.64, 0.05), DARK, false)
	for i in 7:
		l._cylinder(Vector3(-4.9, 0.12 + 0.2 * (i / 3), 0.4 + 0.24 * (i % 3) + 0.1 * (i / 3)), 0.1, 0.2, BEAM.lightened(0.05 * (i % 2)))
	RiverDressing.bench(l, Vector3(-3.0, 0.0, -0.6), Basis(Vector3.UP, -PI * 0.5))
	RiverDressing.bucket(l, Vector3(0.95, 0.0, 0.2))
	PassDressing.barrel(l, Vector3(2.5, 0.0, -1.6))
	PassDressing.fence(l, Vector3(-8.0, 0.0, 5.0), Vector3(-8.0, 0.0, -6.0))
