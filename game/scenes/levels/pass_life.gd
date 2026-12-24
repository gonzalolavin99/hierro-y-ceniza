class_name PassLife
extends RefCounted
## Segunda capa de arte del Paso de Hierro (docs/16): lo que cuenta que aquí vive y pasa gente. El patio de armas de los
## soldados de Varga, la rampa, las rodadas de la calle y la maleza del bosque. Todo se junta en las mallas del nivel
## (BlockBatch): no añade llamadas de dibujo. Lo que choca queda lejos de los pasos y de los enemigos.

const Y: float = IronPassLayout.FORT_Y
const STRAW := StylePalette.STRAW


static func dress(l: IronPassLayout) -> void:
	courtyard(l)
	ramp(l)
	street(l)
	undergrowth(l)


# --- El patio de armas -----------------------------------------------------------------

static func courtyard(l: IronPassLayout) -> void:
	# Donde duermen, al este: tres tiendas alrededor de un fuego apagado.
	_tent(l, Vector3(21.0, Y, -91.0), -PI * 0.5 + 0.2)
	_tent(l, Vector3(22.5, Y, -97.0), -PI * 0.5 - 0.1)
	_tent(l, Vector3(20.5, Y, -103.0), -PI * 0.5 - 0.35)
	_cold_fire(l, Vector3(15.6, Y, -96.6))
	# Donde comen: una mesa larga, bancos y los cuencos puestos.
	_table(l, Vector3(22.6, Y, -109.6), 0.12)  # Fuera del camino al atajo y al patio de Varga.
	# Donde entrenan, al oeste: muñecos de paja llenos de tajos.
	for i in 3:
		_dummy(l, Vector3(-24.5 + i * 3.0, Y, -84.0 + (i % 2) * 1.6), i * 0.4)
	PassDressing._weapon_rack(l, Vector3(-28.9, Y, -87.0), PI * 0.5)
	# Lo que ya no entra ni sale, al fondo: carros parados, paja y leña.
	PassDressing.cart(l, Vector3(3.0, Y, -143.5), 1.2)
	PassDressing.cart(l, Vector3(8.5, Y, -145.0), 0.7)
	for at: Array in [[Vector3(-5.0, 0.0, -147.6), 0.1], [Vector3(-3.3, 0.0, -147.9), -0.15], [Vector3(-4.2, 0.75, -147.7), 0.3], [Vector3(-7.4, 0.0, -147.3), 0.7]]:
		_hay(l, at[0] + Vector3.UP * Y, at[1])
	PassDressing._firewood(l, Vector3(-28.6, Y, -108.0), PI * 0.5)
	PassDressing.barrel(l, Vector3(12.0, Y, -85.4))
	PassDressing.barrel(l, Vector3(-28.8, Y, -80.4))
	# Los cajones grandes del centro: flejes, tapa y una lona atada.
	for at: Vector3 in IronPassLayout.YARD_BOXES:
		var base: Vector3 = at + Vector3.UP * Y
		for y: float in [0.1, 1.1]:
			l._box(base + Vector3.UP * y, Vector3(1.27, 0.14, 1.27), StylePalette.WOOD.darkened(0.3), false)
		for side: float in [-1.0, 1.0]:
			l._box(base + Vector3(side * 0.55, 0.6, 0.0), Vector3(0.12, 1.0, 1.25), StylePalette.WOOD.darkened(0.3), false)
			l._box(base + Vector3(side * 0.32, 0.6, 0.0), Vector3(0.05, 1.22, 1.29), StylePalette.LEATHER, false)
	# Barro de las botas: del portón al lazareto y al pasillo de la capitana.
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	for way: Array in [[Vector3(0, Y, -71), Vector3(-19, Y, -119)], [Vector3(0, Y, -71), Vector3(28, Y, -125)], [Vector3(0, Y, -80), Vector3(28, Y, -85)]]:
		var run: Vector3 = way[1] - way[0]
		for i in int(run.length() / 1.7):
			var at: Vector3 = way[0] + run.normalized() * i * 1.7 + Vector3(rng.randf_range(-1.3, 1.3), 0.026 + 0.002 * (i % 4), rng.randf_range(-1.0, 1.0))
			var mud: Color = StylePalette.EARTH.lerp(IronPassLayout.FORT, 0.5).darkened(rng.randf_range(0.22, 0.34))
			for k in 4:
				var size: float = rng.randf_range(0.25, 0.8)
				l._box(at + Vector3(rng.randf_range(-0.6, 0.6), 0.002 * k, rng.randf_range(-0.6, 0.6)), Vector3(size, 0.01, size * rng.randf_range(0.5, 1.3)), mud, false, Basis(Vector3.UP, rng.randf() * TAU))


## Tienda de soldado: la entrada mira a +Z.
static func _tent(l: IronPassLayout, at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	var canvas: Color = StylePalette.ASH.lerp(StylePalette.EARTH, 0.35)
	for side: float in [-1.0, 1.0]:
		l._box(at + basis * Vector3(side * 0.82, 1.05, 0.0), Vector3(0.07, 2.65, 3.6), canvas.darkened(0.06 if side > 0.0 else 0.0), false, basis * Basis(Vector3.BACK, side * 0.66))
		for z: float in [-1.7, 1.7]:  # Las cuerdas y sus estacas.
			l._box(at + basis * Vector3(side * 2.05, 0.3, z), Vector3(1.0, 0.03, 0.03), StylePalette.LEATHER, false, basis * Basis(Vector3.BACK, -side * 0.65))
			l._box(at + basis * Vector3(side * 2.45, 0.1, z), Vector3(0.07, 0.24, 0.07), StylePalette.WOOD, false, basis)
	l._box(at + basis * Vector3(0.0, 2.1, 0.0), Vector3(0.1, 0.1, 3.9), StylePalette.WOOD, false, basis)
	l._box(at + basis * Vector3(0.0, 1.05, 1.75), Vector3(0.1, 2.1, 0.1), StylePalette.WOOD, false, basis)
	var back := PrismMesh.new()
	back.size = Vector3(3.0, 2.05, 0.06)
	l._batch.add(back, Transform3D(basis, at + basis * Vector3(0.0, 1.03, -1.6)), canvas.darkened(0.14))
	l._box(at + basis * Vector3(0.35, 0.1, -0.2), Vector3(0.75, 0.16, 1.9), StylePalette.GREY_CLOTH.lerp(StylePalette.EARTH, 0.5), false, basis)  # El jergón.
	_solid(l, at + basis * Vector3(0.0, 0.9, 0.0), Vector3(2.3, 1.8, 3.4), basis)


static func _cold_fire(l: IronPassLayout, at: Vector3) -> void:
	l._ring(at + Vector3.UP * 0.04, 0.62, 0.05, StylePalette.SLATE_DARK)
	for i in 9:
		var turn := Basis(Vector3.UP, i * TAU / 9.0)
		l._box(at + turn * Vector3(0.75, 0.1, 0.0), Vector3(0.28, 0.22, 0.34), StylePalette.SLATE, false, turn * Basis(Vector3.BACK, 0.2))
	for i in 4:
		var turn := Basis(Vector3.UP, i * 1.7)
		l._box(at + turn * Vector3(0.2, 0.13, 0.0), Vector3(0.75, 0.11, 0.11), StylePalette.LEATHER.darkened(0.35), false, turn * Basis(Vector3.BACK, 0.18))


static func _table(l: IronPassLayout, at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	l._box(at + Vector3.UP * 0.82, Vector3(3.4, 0.09, 0.95), StylePalette.WOOD, false, basis)
	for x: float in [-1.35, 1.35]:
		l._box(at + basis * Vector3(x, 0.4, 0.0), Vector3(0.12, 0.8, 0.75), StylePalette.WOOD.darkened(0.2), false, basis)
	for z: float in [-0.95, 0.95]:
		l._box(at + basis * Vector3(0.0, 0.45, z), Vector3(3.0, 0.08, 0.3), StylePalette.WOOD.darkened(0.1), false, basis)
		for x: float in [-1.2, 1.2]:
			l._box(at + basis * Vector3(x, 0.21, z), Vector3(0.1, 0.42, 0.26), StylePalette.WOOD.darkened(0.25), false, basis)
	for i in 5:
		l._ring(at + basis * Vector3(-1.3 + i * 0.62, 0.9, -0.24 if i % 2 == 0 else 0.26), 0.1, 0.08, StylePalette.LEATHER)
	_solid(l, at + Vector3.UP * 0.45, Vector3(3.4, 0.9, 2.2), basis)


static func _dummy(l: IronPassLayout, at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	var straw: Color = STRAW
	l._box(at + Vector3.UP * 0.95, Vector3(0.14, 1.9, 0.14), StylePalette.WOOD, false, basis)
	l._box(at + Vector3.UP * 1.4, Vector3(1.3, 0.1, 0.1), StylePalette.WOOD, false, basis * Basis(Vector3.BACK, 0.06))
	l._ring(at + Vector3.UP * 1.18, 0.27, 0.75, straw)
	l._ring(at + Vector3.UP * 1.78, 0.16, 0.3, straw.darkened(0.08))
	l._ring(at + Vector3.UP * 1.0, 0.285, 0.05, StylePalette.LEATHER)
	for i in 3:  # Los tajos.
		l._box(at + basis * Vector3(0.02, 1.05 + i * 0.16, 0.262), Vector3(0.34, 0.025, 0.03), StylePalette.LEATHER, false, basis * Basis(Vector3.BACK, 0.5 - i * 0.45))
	l._ring(at + Vector3.UP * 0.034, 0.8, 0.02, straw.darkened(0.25), basis.scaled_local(Vector3(1.0, 1.0, 0.7)))
	_solid(l, at + Vector3.UP * 0.95, Vector3(0.5, 1.9, 0.5), basis)


static func _hay(l: IronPassLayout, at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	l._box(at + Vector3.UP * 0.37, Vector3(1.5, 0.74, 0.9), STRAW, true, basis)
	for x: float in [-0.4, 0.4]:
		l._box(at + basis * Vector3(x, 0.37, 0.0), Vector3(0.05, 0.77, 0.93), StylePalette.LEATHER, false, basis)


## Colisión sin malla, para lo que tiene forma rara.
static func _solid(l: LevelLayout, at: Vector3, size: Vector3, basis: Basis) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.transform = Transform3D(basis, at)
	shape.set_meta(Footsteps.SURFACE, &"wood")
	l.world.add_child(shape)


# --- La rampa de la fortaleza -------------------------------------------------------------

static func ramp(l: IronPassLayout) -> void:
	var from := Vector3(0.0, 0.0, -50.0)
	var run := Vector3(0.0, Y, -18.0)
	var slope := Basis(Vector3.RIGHT, atan2(Y, 18.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for i in 15:  # Rodadas a trozos, y las piedras que saltan.
		var at: Vector3 = from + run * ((i + 0.5) / 15.0)
		for x: float in [-0.95, 0.95]:
			if rng.randf() < 0.7:
				l._box(at + slope * Vector3(x + rng.randf_range(-0.16, 0.16), 0.03, 0.0), Vector3(rng.randf_range(0.2, 0.36), 0.02, rng.randf_range(0.8, 1.7)), LevelLayout.PATH.darkened(0.16), false, slope * Basis(Vector3.UP, rng.randf_range(-0.09, 0.09)))
		for k in 3:
			var x: float = rng.randf_range(1.6, 4.6) * (1.0 if rng.randf() > 0.5 else -1.0)
			var size: float = rng.randf_range(0.1, 0.26)
			l._box(at + slope * Vector3(x, size * 0.25, 0.0), Vector3(size * 1.4, size * 0.8, size), LevelLayout.ROCK, false, slope * Basis(Vector3.UP, rng.randf() * TAU))
		for side: float in [-1.0, 1.0]:  # La tierra se come los bordes.
			l._box(at + slope * Vector3(side * 4.75, 0.03, 0.0), Vector3(rng.randf_range(0.6, 1.7), 0.02, 1.5), LevelLayout.DIRT, false, slope * Basis(Vector3.UP, rng.randf_range(-0.4, 0.4)))


# --- La calle de la aldea ---------------------------------------------------------------------

static func street(l: IronPassLayout) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var z: float = 76.0
	while z > 22.0:
		var bend: float = 0.5 * sin(z * 0.13)
		for x: float in [-0.95, 0.95]:
			if rng.randf() < 0.85:
				l._box(Vector3(bend + x, 0.024, z), Vector3(0.27, 0.014, rng.randf_range(1.5, 2.4)), StylePalette.EARTH, false, Basis(Vector3.UP, 0.065 * cos(z * 0.13)))
		# Huellas, y algún charco seco.
		var step := Vector3(rng.randf_range(-3.4, 3.4), 0.023, z + rng.randf_range(-0.9, 0.9))
		for k in 3:
			l._box(step + Vector3(0.13 * (1.0 if k % 2 == 0 else -1.0), 0.0, -0.55 * k), Vector3(0.11, 0.012, 0.27), StylePalette.EARTH.lightened(0.06), false)
		if rng.randf() < 0.3:
			l._ring(Vector3(rng.randf_range(-3.0, 3.0), 0.021, z), rng.randf_range(0.5, 1.1), 0.01, LevelLayout.PATH.darkened(0.14), Basis(Vector3.UP, rng.randf() * 3.0).scaled_local(Vector3(1.0, 1.0, 0.6)))
		z -= 2.0


# --- La maleza del bosque -----------------------------------------------------------------------

## Nada pasa del tobillo: no esconde a Kael ni a los que vigilan.
static func undergrowth(l: IronPassLayout) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 53
	for i in 620:
		var at := Vector3(rng.randf_range(-40.0, 29.0), 0.0, rng.randf_range(-50.0, 18.0))
		if l._distance_to_path(at) < 1.8:
			continue
		var turn := Basis(Vector3.UP, rng.randf() * TAU)
		if i % 4 == 0:  # Pinaza y claros: rompen el verde liso.
			var tone: Color = StylePalette.EARTH.lerp(StylePalette.MOSS, 0.45) if i % 8 == 0 else StylePalette.MOSS.darkened(0.16)
			l._ring(at + Vector3.UP * (0.02 + 0.002 * (i % 9)), rng.randf_range(0.8, 2.3), 0.01, tone, turn.scaled_local(Vector3(1.0, 1.0, rng.randf_range(0.45, 0.8))))
			continue
		var blade: Color = StylePalette.MOSS.lightened(rng.randf_range(0.0, 0.12))
		for k in 5:
			var lean := turn * Basis(Vector3.UP, k * 1.3) * Basis(Vector3.BACK, rng.randf_range(0.15, 0.5))
			var tall: float = rng.randf_range(0.22, 0.42)
			l._box(at + lean * Vector3(0.05, tall * 0.5, 0.0), Vector3(0.05, tall, 0.015), blade, false, lean)
	# Troncos caídos: bajos, para rodearlos o saltarlos.
	for log_at: Array in [[Vector3(-15.8, 0.0, 6.0), 0.7], [Vector3(17.0, 0.0, -31.0), -0.5], [Vector3(-32.0, 0.0, -25.0), 1.9]]:
		if l._distance_to_path(log_at[0]) < 4.0:
			continue
		var basis := Basis(Vector3.UP, log_at[1])
		l._box(log_at[0] + Vector3.UP * 0.24, Vector3(3.6, 0.44, 0.44), StylePalette.WOOD.darkened(0.3), true, basis * Basis(Vector3.RIGHT, 0.5))
		l._box(log_at[0] + basis * Vector3(0.3, 0.47, 0.0), Vector3(1.7, 0.05, 0.3), StylePalette.MOSS, false, basis)
