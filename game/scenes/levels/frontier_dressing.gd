class_name FrontierDressing
extends RefCounted
## El decorado de la Frontera (Acto IV, docs/22 §4): los carros del Regente, la empalizada tronco a tronco, el Abrigo y el
## patio. Fuera de la muralla, roca fría, barro y lona vieja; dentro, hueso, paja y lana. La tela gris viaja en los carros del
## Regente y dentro del fuerte no hay ni un trozo: es la pista más grande del acto. Solo de vista, salvo lo que se dice.

const TIMBER := Color("4d3c2c")
const IRON := StylePalette.SLATE_DARK
const TARP := Color("6f6a5f")  ## La lona vieja de los carros.
const MARKS: int = 43  ## Los que han entrado malos en el Abrigo…
const LEFT: int = 9    ## …y los que aún no andan solos.


# --- Piezas ------------------------------------------------------------------------------

static func pole(l: LevelLayout, from: Vector3, to: Vector3, radius: float, color: Color, sides: int = 7, tip: float = 0.9) -> void:
	var run: Vector3 = to - from
	var up: Vector3 = run.normalized()
	var side: Vector3 = (Vector3.RIGHT if absf(up.x) < 0.8 else Vector3.FORWARD).cross(up).normalized()
	var stick := CylinderMesh.new()
	stick.top_radius = radius * tip
	stick.bottom_radius = radius
	stick.height = run.length()
	stick.radial_segments = sides
	stick.rings = 1
	l._batch.add(stick, Transform3D(Basis(side, up, side.cross(up)), (from + to) * 0.5), color)


## Empalizada: troncos de distinto alto, aguzados, atados con dos largueros por dentro.
static func palisade(l: LevelLayout, from: Vector3, to: Vector3, height: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(from) ^ hash(to)
	var run: Vector3 = to - from
	var along: Vector3 = run.normalized()
	var across := Vector3(-along.z, 0.0, along.x)
	var count: int = maxi(roundi(run.length() / 0.5), 1)
	for i in count:
		var foot: Vector3 = from + run * ((i + 0.5) / count) + across * rng.randf_range(-0.05, 0.05)
		var tall: float = height + rng.randf_range(-0.35, 0.25)
		var lean: Vector3 = along * rng.randf_range(-0.06, 0.06)
		var tone: Color = TIMBER.lerp(StylePalette.ASH, rng.randf_range(0.0, 0.22)).darkened(rng.randf_range(0.0, 0.2))
		pole(l, foot + Vector3.DOWN * 0.4, foot + lean + Vector3.UP * tall, 0.265, tone, 7, 0.88)
		pole(l, foot + lean + Vector3.UP * tall, foot + lean * 1.1 + Vector3.UP * (tall + 0.42), 0.234, tone.lightened(0.09), 7, 0.12)
	var pieces: int = maxi(ceili(run.length() / 3.0), 1)
	for y: float in [1.2, height - 1.1]:
		for i in pieces:
			var a: Vector3 = from + run * (float(i) / pieces)
			var b: Vector3 = from + run * (float(i + 1) / pieces)
			for side: float in [-1.0, 1.0]:
				pole(l, a + across * side * 0.3 + Vector3.UP * y, b + across * side * 0.3 + Vector3.UP * y, 0.085, TIMBER.darkened(0.3), 5, 1.0)


## Los dos postes y el dintel de una puerta de la empalizada, con las hojas abiertas hacia dentro (+Z).
static func gate(l: LevelLayout, z: float, gap: float, height: float) -> void:
	for side: float in [-1.0, 1.0]:
		var foot := Vector3(side * gap, 0.0, z)
		pole(l, foot + Vector3.DOWN * 0.4, foot + Vector3.UP * (height + 1.5), 0.4, TIMBER.darkened(0.25), 8, 0.9)
		for y: float in [0.6, 2.0, height + 0.3]:
			l._ring(foot + Vector3.UP * y, 0.42, 0.14, IRON)
		var turn := Basis(Vector3.UP, side * 0.16)
		var hinge: Vector3 = foot + Vector3(side * 0.1, 0.0, 0.3)
		for i in 5:
			var at: Vector3 = hinge + turn * Vector3(0.0, 0.0, 0.3 + i * 0.44)
			l._box(at + Vector3.UP * (height * 0.46), Vector3(0.15, height * 0.86 + 0.12 * sin(i * 2.4), 0.41), TIMBER.lightened(0.04 * (i % 3)), false, turn)
		for y: float in [0.7, height * 0.7]:
			l._box(hinge + turn * Vector3(side * -0.1, y, 1.2), Vector3(0.07, 0.17, 2.2), IRON, false, turn)
	pole(l, Vector3(-gap - 1.0, height + 0.95, z), Vector3(gap + 1.0, height + 0.95, z), 0.27, TIMBER.darkened(0.2), 8, 0.95)
	pole(l, Vector3(-gap - 0.6, height + 1.45, z), Vector3(gap + 0.6, height + 1.45, z), 0.17, TIMBER.darkened(0.3), 7, 0.95)
	for i in 5:  # Cuerdas del atado.
		l._box(Vector3((i - 2) * gap * 0.45, height + 1.2, z), Vector3(0.08, 0.5, 0.42), StylePalette.STRAW.darkened(0.35), false)


## Torre de vigía: cuatro troncos algo abiertos, aspas, la plataforma con su pretil y un tejado de tablas.
static func tower(l: LevelLayout, at: Vector3) -> void:
	const HIGH: float = 6.4
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			pole(l, at + Vector3(sx * 1.95, -0.4, sz * 1.65), at + Vector3(sx * 1.55, HIGH + 2.5, sz * 1.3), 0.23, TIMBER.darkened(0.12), 7, 0.85)
	for y: float in [1.4, 3.6]:
		for sz: float in [-1.0, 1.0]:
			pole(l, at + Vector3(-1.8, y - 1.0, sz * 1.55), at + Vector3(1.7, y + 1.0, sz * 1.5), 0.1, TIMBER.darkened(0.3), 5, 1.0)
			pole(l, at + Vector3(1.8, y - 1.0, sz * 1.6), at + Vector3(-1.7, y + 1.0, sz * 1.55), 0.1, TIMBER.darkened(0.25), 5, 1.0)
		for sx: float in [-1.0, 1.0]:
			pole(l, at + Vector3(sx * 1.85, y - 1.0, -1.5), at + Vector3(sx * 1.72, y + 1.0, 1.4), 0.1, TIMBER.darkened(0.3), 5, 1.0)
	for i in 9:  # El entablado de abajo, macizo hasta la cintura: por ahí no se pasa.
		l._box(at + Vector3(-1.72 + i * 0.43, 1.35, -1.62), Vector3(0.4, 2.7 + 0.12 * sin(i * 1.9), 0.09), TIMBER.lightened(0.04 * (i % 3)), false)
	for i in 8:
		l._box(at + Vector3(-1.95 + i * 0.56, HIGH, 0.0), Vector3(0.52, 0.12, 4.1), TIMBER.lightened(0.05 * (i % 2)), false)
	for i in 9:
		for sz: float in [-1.0, 1.0]:
			l._box(at + Vector3(-1.95 + i * 0.49, HIGH + 0.55, sz * 1.95), Vector3(0.44, 1.05 + 0.1 * sin(i * 2.7 + sz), 0.08), TIMBER.darkened(0.06 * (i % 3)), false)
	for i in 8:
		for sx: float in [-1.0, 1.0]:
			l._box(at + Vector3(sx * 2.15, HIGH + 0.55, -1.7 + i * 0.49), Vector3(0.08, 1.05, 0.44), TIMBER.darkened(0.06 * (i % 3)), false)
	for sx: float in [-1.0, 1.0]:
		for i in 7:
			l._box(at + Vector3(sx * 1.05, HIGH + 2.95, -2.1 + i * 0.7), Vector3(2.5, 0.09, 0.66), StylePalette.LEATHER.darkened(0.08 * (i % 3)), false, Basis(Vector3.BACK, -sx * 0.42))


## Parapeto de troncos tumbados entre estacas, con un escudo apoyado por dentro.
static func barricade(l: LevelLayout, at: Vector3) -> void:
	for i in 3:
		pole(l, at + Vector3(-2.1 + 0.08 * i, 0.24 + i * 0.4, 0.04 * (i % 2)), at + Vector3(2.0 - 0.1 * i, 0.26 + i * 0.4, 0.0), 0.23, TIMBER.lightened(0.03 * i), 7, 0.92)
	for x: float in [-1.6, 0.1, 1.6]:
		for side: float in [-1.0, 1.0]:
			pole(l, at + Vector3(x, -0.3, side * 0.32), at + Vector3(x + 0.05, 1.55, side * 0.24), 0.075, TIMBER.darkened(0.3), 5, 0.6)
	for i in 4:  # Estacas aguzadas hacia fuera.
		var x: float = -1.35 + i * 0.9
		pole(l, at + Vector3(x, 0.1, -0.2), at + Vector3(x + 0.12, 1.25, -1.05), 0.06, TIMBER.lightened(0.1), 5, 0.15)


## Antorcha en un palo: la llama y su luz.
static func torch(l: LevelLayout, at: Vector3, high: float = 2.3) -> void:
	pole(l, at + Vector3.DOWN * 0.2, at + Vector3.UP * high, 0.06, TIMBER.darkened(0.2), 6, 0.9)
	l._ring(at + Vector3.UP * (high + 0.05), 0.12, 0.24, IRON)
	var holder := Node3D.new()
	holder.position = at + Vector3.UP * (high + 0.12)
	l._put(holder)
	Campfire.flames(holder, Vector3.ZERO, 0.55)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.62, 0.3)
	light.light_energy = 1.7
	light.omni_range = 8.0
	light.shadow_enabled = false
	light.position.y = 0.4
	holder.add_child(light)


## Carro cubierto del Regente: caja honda, arcos y una lona vieja, bien atada, por la que asoma tela gris.
static func wagon(l: LevelLayout, at: Vector3, yaw: float, loose: bool = false) -> void:
	var turn := Basis(Vector3.UP, yaw)
	l._solid(Transform3D(turn, at + Vector3.UP * 1.3), Vector3(1.9, 2.6, 3.6), &"wood")
	for i in 5:
		l._box(at + turn * Vector3(-0.68 + i * 0.34, 0.86, 0.0), Vector3(0.32, 0.09, 3.5), TIMBER.lightened(0.04 * (i % 2)), false, turn)
	for side: float in [-1.0, 1.0]:
		for k in 2:
			l._box(at + turn * Vector3(side * 0.86, 1.06 + k * 0.3, 0.0), Vector3(0.07, 0.27, 3.5), TIMBER.darkened(0.08 * k), false, turn)
		for z: float in [-1.15, 1.15]:
			RiverDressing.cartwheel(l, at + turn * Vector3(side * 1.05, 0.68, z), turn * Basis(Vector3.UP, PI * 0.5))
		pole(l, at + turn * Vector3(side * 0.42, 0.75, 1.7), at + turn * Vector3(side * 0.34, 0.12, 3.9), 0.055, TIMBER, 6, 0.8)
	const RIBS: int = 9
	for i in RIBS:  # La lona, en gajos, con algo de panza entre arco y arco.
		var a: float = PI * i / RIBS
		var b: float = PI * (i + 1) / RIBS
		var from := Vector3(cos(a) * 0.92, 1.42 + sin(a) * 0.86, 0.0)
		var to := Vector3(cos(b) * 0.92, 1.42 + sin(b) * 0.86, 0.0)
		var run: Vector3 = to - from
		l._box(at + turn * ((from + to) * 0.5), Vector3(run.length() + 0.03, 0.05, 3.55), TARP.darkened(0.05 * (i % 3)), false, turn * Basis(Vector3.BACK, atan2(run.y, run.x)))
	for z: float in [-1.55, -0.5, 0.55, 1.55]:  # Las cuerdas.
		for i in RIBS:
			var a: float = PI * (i + 0.5) / RIBS
			l._box(at + turn * Vector3(cos(a) * 0.955, 1.42 + sin(a) * 0.895, z), Vector3(0.34, 0.03, 0.05), StylePalette.STRAW.darkened(0.4), false, turn * Basis(Vector3.BACK, a + PI * 0.5))
	for z: float in [-1.72, 1.72]:
		for i in 5:
			var x: float = -0.7 + i * 0.35
			var tall: float = sqrt(maxf(0.8 - x * x, 0.05)) * 0.92
			l._box(at + turn * Vector3(x, 1.4 + tall * 0.5, z), Vector3(0.36, tall, 0.05), TARP.darkened(0.16 + 0.05 * (i % 2)), false, turn)
	# La punta de tela gris que no se han molestado en meter.
	l._batch.cloth(at + turn * Vector3(0.9 if loose else -0.55, 1.5 if loose else 1.3, -1.6 if not loose else 0.3), Vector2(0.55, 0.75), StylePalette.GREY_CLOTH.darkened(0.3), turn * (Basis(Vector3.UP, PI * 0.5) if loose else Basis()), 0.5)


# --- A. El Camino de los Carros --------------------------------------------------------------

static func road(l: LevelLayout) -> void:
	for i in 5:
		wagon(l, Vector3(8.4 + 0.5 * sin(i * 2.1), 0.0, 8.0 + i * 6.3), 0.1 * (i % 3 - 1), i == 2)
		PassDressing.crate(l, Vector3(5.9, 0.0, 10.9 + i * 6.3), 0.4 * i, 0.6)
	for at: Array in [[Vector3(-11.4, 0.0, 14.0), 0.3], [Vector3(-11.8, 0.0, 28.6), -0.2]]:
		wagon(l, at[0], at[1])
	for z: float in [6.0, 21.0, 33.0]:  # Mojones del camino viejo.
		l._rock_mesh(Vector3(-3.6, -0.25, z), Vector3(0.5, 1.25, 0.4), StylePalette.STONE.darkened(0.1), Basis(Vector3.BACK, 0.07 * sin(z)), RockMesh.Kind.SLAB)
	PassDressing.barrel(l, Vector3(-9.6, 0.0, 16.4))
	PassDressing.barrel(l, Vector3(-9.0, 0.0, 17.1))
	# El fuego de los carreteros: tres piedras, un caldero y dos troncos.
	for i in 2:
		pole(l, Vector3(-9.4 + i * 4.8, 0.2, 8.4), Vector3(-9.4 + i * 4.8, 0.2, 10.6), 0.2, TIMBER, 8, 0.95)


# --- E. El Abrigo ------------------------------------------------------------------------------

static func shelter(l: LevelLayout) -> void:
	# La mesa larga, los bancos y la olla: el centro del fuerte.
	var table := Vector3(6.0, 0.0, 209.0)
	l._solid(Transform3D(Basis(), table + Vector3.UP * 0.4), Vector3(2.8, 0.8, 1.2), &"wood")
	for i in 3:
		l._box(table + Vector3(0.0, 0.78, -0.38 + i * 0.38), Vector3(3.4, 0.08, 0.36), TIMBER.lightened(0.12 + 0.03 * i), false)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			pole(l, table + Vector3(sx * 1.45, 0.0, sz * 0.42), table + Vector3(sx * 1.3, 0.78, sz * 0.3), 0.05, TIMBER, 6, 1.0)
	for i in 6:  # Cuencos.
		l._ring(table + Vector3(-1.4 + i * 0.56, 0.86, -0.36 + 0.12 * (i % 2)), 0.1, 0.07, StylePalette.WOOD.lightened(0.1))
	l._ring(table + Vector3(0.9, 0.9, 0.3), 0.15, 0.13, StylePalette.STRAW.darkened(0.1))  # El pan.
	_pot(l, Vector3(9.0, 0.0, 206.8))
	_steps(l, 210.6, 213.0, 0.9)
	_steps(l, 220.0, 222.8, 0.9)
	_steps(l, 233.0, 236.2, 1.2)
	_bandages(l)
	_tally(l, Vector3(-21.7, 0.0, 221.2))
	_letters(l, Vector3(3.9, 0.0, 231.4))
	# Botas limpias en fila, de todos los tamaños.
	for i in 11:
		var size: float = [0.26, 0.24, 0.17, 0.28, 0.25, 0.14, 0.27, 0.22, 0.26, 0.16, 0.25][i]
		for foot: float in [-1.0, 1.0]:
			var at := Vector3(5.2 + i * 0.42 + foot * 0.075, 0.0, 198.3)
			l._box(at + Vector3(0.0, size * 0.18, -size * 0.15), Vector3(0.1, size * 0.36, size), StylePalette.LEATHER.darkened(0.06 * (i % 4)), false)
			l._box(at + Vector3(0.0, size * 0.65, size * 0.2), Vector3(0.095, size * 0.9, size * 0.42), StylePalette.LEATHER.darkened(0.05 + 0.06 * (i % 3)), false)
	RiverDressing.bucket(l, Vector3(10.6, 0.0, 206.0))
	PassDressing.barrel(l, Vector3(11.6, 0.0, 208.2))
	RiverDressing.sacks(l, Vector3(17.6, 0.0, 212.4), 5)
	_woodpile(l, Vector3(19.6, 0.0, 200.0), PI * 0.5)
	for at: Vector3 in [Vector3(-17.8, 0.0, 200.0), Vector3(17.6, 0.0, 222.0)]:
		PassDressing.crate(l, at, at.x * 0.1, 0.8)


## La olla en sus tres palos, sobre el fuego.
static func _pot(l: LevelLayout, pot: Vector3) -> void:
	for i in 3:
		var leg := Basis(Vector3.UP, TAU * i / 3.0)
		pole(l, pot + leg * Vector3(0.85, 0.0, 0.0), pot + Vector3.UP * 1.9, 0.045, TIMBER.darkened(0.3), 6, 1.0)
	pole(l, pot + Vector3.UP * 1.85, pot + Vector3.UP * 1.0, 0.014, IRON, 5, 1.0)
	l._ring(pot + Vector3.UP * 0.74, 0.42, 0.5, IRON)
	l._ring(pot + Vector3.UP * 0.985, 0.36, 0.03, StylePalette.STRAW.darkened(0.25))
	for i in 7:
		l._rock_mesh(pot + Basis(Vector3.UP, TAU * i / 7.0) * Vector3(0.62, -0.05, 0.0), Vector3(0.28, 0.24, 0.24), StylePalette.STONE.darkened(0.2), Basis(Vector3.UP, i))
	var fire := Node3D.new()
	fire.position = pot + Vector3.UP * 0.05
	l._put(fire)
	Campfire.flames(fire, Vector3.ZERO, 0.7)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.64, 0.32)
	glow.light_energy = 1.9
	glow.omni_range = 8.5
	glow.shadow_enabled = false
	glow.position.y = 1.0
	fire.add_child(glow)


## El fuego de los del cordón: olla y humo. Es lo primero que se ve de ellos.
static func cook_fire(l: LevelLayout, at: Vector3) -> void:
	_pot(l, at)
	var smoke := SmokeColumn.new().setup(24.0, 40)
	smoke.position = at + Vector3.UP * 1.4
	l._put(smoke)
	for i in 2:
		pole(l, at + Vector3(-1.0 + i * 2.9, 0.2, 1.9), at + Vector3(0.4 + i * 2.6, 0.2, 2.5), 0.2, TIMBER, 8, 0.95)


## Escalones de troncos en una cuesta entre terrazas, y piedras a los lados.
static func _steps(l: LevelLayout, z0: float, z1: float, rise: float) -> void:
	var count: int = roundi(rise / 0.17)
	for i in count:
		var z: float = lerpf(z0, z1, (i + 0.5) / count)
		pole(l, Vector3(-2.3, 0.0, z), Vector3(2.3, 0.0, z), 0.09, TIMBER.lightened(0.04 * (i % 2)), 6, 0.95)
	var x: float = 3.2
	while x < 21.0:
		for side: float in [-1.0, 1.0]:
			if side > 0.0 and x > 18.0:
				continue
			var way: float = x * side + z0
			var size := Vector3(1.0 + 0.4 * absf(sin(way)), 0.75 + 0.35 * absf(sin(way * 1.7)), 0.7)
			l._rock_mesh(Vector3(side * x, -0.45, lerpf(z0, z1, 0.5) + 0.25 * sin(way * 2.0)), size, StylePalette.STONE.darkened(0.18 + 0.1 * absf(sin(way))), Basis(Vector3.UP, 0.4 * sin(way)))
		x += 1.05


## Vendas recién hervidas en dos cuerdas. Las tiras azul lavado son el estandarte de Aren.
static func _bandages(l: LevelLayout) -> void:
	for row in 2:
		var z: float = 230.4 + row * 1.5
		for i in 4:
			pole(l, Vector3(-4.2 - i * 2.4, 0.0, z), Vector3(-4.2 - i * 2.4, 2.1, z), 0.05, TIMBER, 6, 0.9)
		pole(l, Vector3(-4.2, 2.02, z), Vector3(-11.4, 2.02, z), 0.012, StylePalette.STRAW, 4, 1.0)
		for i in 15:
			var washed: bool = (i * 5 + row * 3) % 4 == 0
			var tone: Color = Color("4c5866") if washed else StylePalette.BONE.darkened(0.1 + 0.06 * (i % 3))
			l._batch.cloth(Vector3(-4.5 - i * 0.46, 2.01, z), Vector2(0.16 + 0.05 * (i % 3), 0.95 + 0.35 * absf(sin(i * 1.7 + row))), tone, Basis(), 0.5)


## Cuarenta y tres marcas de tiza en una tabla. Las tachadas, los que ya andan solos.
static func _tally(l: LevelLayout, at: Vector3) -> void:
	for i in 4:
		l._box(at + Vector3(0.0, 0.95 + i * 0.36, 0.0), Vector3(0.07, 0.34, 3.6), TIMBER.darkened(0.25 + 0.04 * (i % 2)), false)
	for i in MARKS:
		var spot: Vector3 = at + Vector3(0.045, 2.08 - (i / 15) * 0.42, 1.55 - (i % 15) * 0.22)
		l._box(spot, Vector3(0.008, 0.24, 0.026), StylePalette.BONE, false, Basis(Vector3.RIGHT, 0.09 * sin(i * 2.3)))
		if i < MARKS - LEFT:
			l._box(spot + Vector3(0.004, 0.0, 0.0), Vector3(0.008, 0.03, 0.17), StylePalette.BONE.darkened(0.08), false, Basis(Vector3.RIGHT, 0.5))


## El poste con las cartas de los otros cuatro: cada una dice cuántos quedan sanos en su sitio.
static func _letters(l: LevelLayout, at: Vector3) -> void:
	l._solid(Transform3D(Basis(), at + Vector3.UP * 1.2), Vector3(0.4, 2.4, 0.4), &"wood")
	pole(l, at + Vector3.DOWN * 0.3, at + Vector3.UP * 2.5, 0.17, TIMBER.lightened(0.05), 8, 0.92)
	for i in 4:
		var turn := Basis(Vector3.UP, PI + 0.22 * (i % 2 * 2 - 1))
		l._box(at + Vector3(0.09 * (i % 2 * 2 - 1), 1.95 - i * 0.29, -0.175), Vector3(0.2, 0.26, 0.012), StylePalette.BONE.darkened(0.04 * i), false, turn * Basis(Vector3.BACK, 0.08 * sin(i * 3.0)))
		l._box(at + Vector3(0.09 * (i % 2 * 2 - 1), 2.05 - i * 0.29, -0.188), Vector3(0.025, 0.025, 0.02), IRON, false, turn)


static func _woodpile(l: LevelLayout, at: Vector3, yaw: float) -> void:
	var turn := Basis(Vector3.UP, yaw)
	for row in 4:
		for i in 9 - row:
			var foot: Vector3 = at + turn * Vector3((i - (8 - row) * 0.5) * 0.31, 0.16 + row * 0.26, 0.0)
			pole(l, foot - turn.z * 0.55, foot + turn.z * (0.5 + 0.06 * sin(i * 3.0 + row)), 0.15, TIMBER.lightened(0.04 * ((i + row) % 3)), 7, 0.97)


# --- F. El Patio de Aren ------------------------------------------------------------------------

## Todo pegado a los bordes: en medio se pelea. Donde esperarían un trofeo, hay leña y un saco de patatas.
static func yard(l: LevelLayout, at: Vector3, half: float) -> void:
	_woodpile(l, at + Vector3(-15.4, 0.0, 6.0), PI * 0.5)
	_woodpile(l, at + Vector3(-15.4, 0.0, 10.2), PI * 0.5)
	pole(l, at + Vector3(-13.0, 0.0, 12.6), at + Vector3(-13.0, 0.55, 12.6), 0.36, TIMBER.lightened(0.06), 10, 0.95)  # El tajo de cortar leña, y su hacha.
	pole(l, at + Vector3(-13.0, 0.6, 12.6), at + Vector3(-13.5, 1.25, 12.5), 0.028, StylePalette.WOOD, 6, 0.9)
	l._box(at + Vector3(-12.93, 0.6, 12.62), Vector3(0.24, 0.2, 0.04), StylePalette.STEEL.darkened(0.2), false, Basis(Vector3.BACK, 0.6))
	RiverDressing.sacks(l, at + Vector3(12.6, 0.0, 15.2), 6)
	PassDressing.barrel(l, at + Vector3(14.8, 0.0, 14.6))
	PassDressing.crate(l, at + Vector3(-9.0, 0.0, 16.2), 0.3, 0.9)
	# Un astillero de lanzas vacío: los suyos las han dejado en la puerta.
	for y: float in [0.5, 1.2]:
		l._box(at + Vector3(-16.6, y, -6.0), Vector3(0.12, 0.1, 3.4), TIMBER, false)
	for side: float in [-1.0, 1.0]:
		l._box(at + Vector3(-16.6, 0.65, -6.0 + side * 1.6), Vector3(0.3, 1.3, 0.12), TIMBER.darkened(0.15), false)
	for side: float in [-1.0, 1.0]:
		torch(l, at + Vector3(side * 5.0, 0.0, half - 1.6))
	torch(l, at + Vector3(-15.6, 0.0, -1.6))
	_paving(l, at, half)
	_lean_to(l, at + Vector3(-16.3, 0.0, -11.6))
	_patch(l, at + Vector3(12.2, 0.0, -14.6))
	# Un banco de cara al valle: por ahí amanece, y a él le gusta verlo.
	var bench: Vector3 = at + Vector3(15.9, 0.0, 3.0)
	l._solid(Transform3D(Basis(), bench + Vector3.UP * 0.25), Vector3(0.5, 0.5, 2.2), &"wood")
	pole(l, bench + Vector3(0.0, 0.42, -1.15), bench + Vector3(0.0, 0.42, 1.15), 0.17, TIMBER.lightened(0.05), 9, 0.95)
	for side: float in [-1.0, 1.0]:
		pole(l, bench + Vector3(-0.2, 0.14, side * 0.75), bench + Vector3(0.2, 0.14, side * 0.75), 0.15, TIMBER.darkened(0.15), 8, 1.0)
	l._box(bench + Vector3(0.0, 0.6, -0.65), Vector3(0.4, 0.09, 0.5), Color("4c5866"), false, Basis(Vector3.UP, 0.15))  # Su manta, doblada.
	l._ring(bench + Vector3(0.02, 0.64, 0.45), 0.05, 0.1, StylePalette.WOOD.lightened(0.1))
	# Mantas de lana a secar, a un lado de la entrada.
	for x: float in [-12.4, -8.4, -4.4]:
		pole(l, at + Vector3(x, -0.2, -half + 1.5), at + Vector3(x, 2.15, -half + 1.5), 0.05, TIMBER, 6, 0.9)
	pole(l, at + Vector3(-12.4, 2.06, -half + 1.5), at + Vector3(-4.4, 2.06, -half + 1.5), 0.012, StylePalette.STRAW, 4, 1.0)
	for i in 5:
		var wool: Color = [Color("a08a5e"), Color("45506b"), Color("6e4f35"), Color("8f7a4c"), StylePalette.MOSS][i]  # Ni una gris: dentro del fuerte no hay.
		l._batch.cloth(at + Vector3(-11.6 + i * 1.5 + (0.6 if i > 2 else 0.0), 2.05, -half + 1.5), Vector2(1.15, 1.25 + 0.2 * (i % 2)), wool, Basis(), 0.45)
	# La puerta de la frontera: es lo que guarda. Está cerrada.
	var door: Vector3 = at + Vector3(0.0, 0.0, half - 0.2)
	var leaves := FrontierDoor.new()
	leaves.name = "FrontierDoor"
	leaves.position = door
	l._put(leaves)
	for side: float in [-1.0, 1.0]:
		pole(l, door + Vector3(side * 2.9, -0.3, 0.0), door + Vector3(side * 2.9, 6.6, 0.0), 0.36, TIMBER.darkened(0.3), 8, 0.9)
	pole(l, door + Vector3(-3.5, 5.9, 0.0), door + Vector3(3.5, 5.9, 0.0), 0.24, TIMBER.darkened(0.2), 8, 0.95)


## Losas viejas de la puerta del fuerte a la de la frontera, gastadas de tanto pasar, y alrededor de donde él se sienta. A ras.
static func _paving(l: LevelLayout, at: Vector3, half: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 93
	var z: float = -half + 0.8
	while z < half - 0.8:
		var deep: float = rng.randf_range(0.7, 1.05)
		var x: float = -1.7 + rng.randf_range(-0.3, 0.3)
		while x < 1.6:
			var wide: float = rng.randf_range(0.65, 1.15)
			if rng.randf() > 0.2 + 0.25 * absf(x) / 1.7:
				_slab(l, rng, at + Vector3(x + wide * 0.5, 0.0, z + deep * 0.5), Vector3(wide - 0.07, 0.0, deep - 0.07))
			x += wide
		z += deep
	for ring in 2:
		var radius: float = 2.7 + ring * 1.0
		var count: int = roundi(TAU * radius / 1.1)
		for i in count:
			var turn := Basis(Vector3.UP, TAU * (i + 0.5 * ring) / count)
			var spot: Vector3 = turn * Vector3(0.0, 0.0, radius)
			if absf(spot.x) < 1.9 or rng.randf() < 0.22 + 0.2 * ring:
				continue
			_slab(l, rng, at + Vector3(0.0, 0.0, 4.0) + spot, Vector3(1.0, 0.0, 0.88), turn)


static func _slab(l: LevelLayout, rng: RandomNumberGenerator, at: Vector3, size: Vector3, turn: Basis = Basis()) -> void:
	size.y = 0.05
	l._box(at + Vector3.UP * (0.0 + 0.006 * rng.randf()), size, StylePalette.STONE.lerp(StylePalette.EARTH, 0.3).darkened(rng.randf_range(0.05, 0.28)), false, turn * Basis(Vector3.UP, rng.randf_range(-0.05, 0.05)))


## Un cobertizo contra la empalizada: heno, aperos y un caballete. Es donde se trabaja, no donde se guardan trofeos.
static func _lean_to(l: LevelLayout, at: Vector3) -> void:
	l._solid(Transform3D(Basis(), at + Vector3(-0.2, 1.2, 0.0)), Vector3(2.2, 2.4, 6.4), &"wood")
	for z: float in [-3.1, 0.0, 3.1]:
		pole(l, at + Vector3(1.05, -0.3, z), at + Vector3(1.0, 2.35, z), 0.1, TIMBER.darkened(0.15), 7, 0.9)
		pole(l, at + Vector3(1.4, 2.32, z), at + Vector3(-1.35, 3.25, z), 0.075, TIMBER.darkened(0.25), 6, 1.0)
	pole(l, at + Vector3(1.0, 2.4, -3.4), at + Vector3(1.0, 2.4, 3.4), 0.085, TIMBER.darkened(0.2), 7, 1.0)
	for i in 14:  # Tejado de tablas.
		l._box(at + Vector3(0.05, 2.87, -3.25 + i * 0.5), Vector3(3.2, 0.06, 0.47), TIMBER.lerp(StylePalette.ASH, 0.1 + 0.08 * (i % 3)).darkened(0.05 * (i % 2)), false, Basis(Vector3.BACK, -0.33 + 0.012 * sin(i * 2.0)))
	for i in 5:  # Pacas de heno.
		var bale := Vector3(-0.55 + 0.1 * (i % 2), 0.32 if i < 3 else 0.92, -2.3 + (i if i < 3 else i - 2.6) * 1.15)
		l._box(at + bale, Vector3(0.9, 0.58, 1.05), StylePalette.STRAW.darkened(0.12 * (i % 3)), false, Basis(Vector3.UP, 0.06 * sin(i * 3.0)))
		for k: float in [-0.25, 0.25]:
			l._box(at + bale + Vector3(0.0, 0.0, k), Vector3(0.93, 0.61, 0.03), StylePalette.LEATHER, false, Basis(Vector3.UP, 0.06 * sin(i * 3.0)))
	for i in 4:  # Azada, horca, pala y rastrillo, apoyados.
		var foot: Vector3 = at + Vector3(0.35, 0.02, 1.2 + i * 0.45)
		var top: Vector3 = foot + Vector3(-0.75, 1.75, 0.08 * sin(i * 2.0))
		pole(l, foot, top, 0.022, StylePalette.WOOD, 6, 1.0)
		l._box(top, Vector3(0.05, 0.2 + 0.05 * (i % 2), 0.22 - 0.05 * (i % 3)), IRON, false, Basis(Vector3.BACK, 0.4))


## El huerto: cuatro surcos de patatas con su valla de varas. Aren las cultiva; es lo que se come en el fuerte.
static func _patch(l: LevelLayout, at: Vector3) -> void:
	for row in 4:
		var x: float = -2.1 + row * 1.4
		for i in 5:
			var spot: Vector3 = at + Vector3(x + 0.05 * sin(i * 2.0 + row), 0.0, -1.7 + i * 0.85)
			l._rock_mesh(spot + Vector3.DOWN * 0.14, Vector3(0.75, 0.34, 1.0), StylePalette.EARTH.darkened(0.22), Basis(Vector3.UP, 0.3 * sin(i + row)), RockMesh.Kind.BOULDER)
			if (i * 3 + row) % 5 != 0:
				l._plant_one(PlantMesh.Kind.BUSH, spot + Vector3.UP * 0.1, 0.36 + 0.06 * (i % 3), StylePalette.MOSS.lerp(Color("6c7a48"), 0.4), i * 1.3 + row)
	var corners: Array[Vector3] = [Vector3(-3.1, 0.0, 2.6), Vector3(-3.1, 0.0, -2.6), Vector3(3.1, 0.0, -2.6), Vector3(3.1, 0.0, 2.6)]
	for k in 4:
		if k == 3:
			continue  # Por el sur se entra.
		var a: Vector3 = at + corners[k]
		var b: Vector3 = at + corners[(k + 1) % 4]
		for i in 6:
			pole(l, a.lerp(b, i / 5.0) + Vector3.DOWN * 0.1, a.lerp(b, i / 5.0) + Vector3(0.03 * sin(i * 2.0), 0.62, 0.0), 0.03, TIMBER, 5, 0.7)
		for y: float in [0.26, 0.5]:
			pole(l, a + Vector3.UP * y, b + Vector3.UP * (y + 0.03), 0.02, TIMBER.lightened(0.1), 5, 1.0)
	RiverDressing.bucket(l, at + Vector3(-2.4, 0.0, 3.0))
