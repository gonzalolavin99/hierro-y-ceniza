class_name HighMountainLayout
extends LevelLayout
## La Montaña Alta (Acto II) "en bloques", sin arte: el mapa entero con cajas y rampas para probar el camino, las
## distancias y los combates (docs/18_PLAN_MONTANA_ALTA.md). Sube de sur a norte (norte = −Z):
## A. el Puerto (fogata 1, primeros cepos) → B. el Mirador → puente 1 → C. Alto Refugio, el pueblo (fogata 2, Dov) →
## D. el Colladito (el muchacho) → puente 2 → E. el rellano, con el atajo que baja al pueblo → F. la Atalaya (Ilse).
## Los barrancos son de verdad: caerse mata (FallZone).
## Todo se construye en código: cambiar una medida es cambiar un número aquí.

const START: Vector3 = Vector3(0.0, 0.0, 96.0)
const START_FACING: float = 0.0
## Alturas: el Puerto está a 0; el Mirador y el pueblo, a REFUGE_Y; el Colladito, el rellano y la Atalaya, a HIGH_Y.
const REFUGE_Y: float = 5.0
const HIGH_Y: float = 11.0
## Hondo de los barrancos, y a qué altura (en el mundo) se da por perdido a Kael.
const DEEP: float = -28.0
const FALL_Y: float = -3.6
## Fogata 2, junto a la que espera Dov.
const REFUGE_FIRE: Vector3 = Vector3(-8.0, REFUGE_Y, -37.0)
## Centro de la Atalaya, el sitio de Ilse, y medio lado.
const CRAG_AT: Vector3 = Vector3(0.0, HIGH_Y, -152.0)
const CRAG_HALF: float = 20.0
## Medio ancho del paso que hay detrás de ella.
const GATE_HALF: float = 1.6
## Portón del atajo (en el lado este del rellano).
const SHORTCUT_AT: Vector3 = Vector3(17.8, HIGH_Y, -122.0)
const BRIDGE_WIDTH: float = 3.2
const BRIDGE_2_X: float = 6.0

const LANTERNS: PackedVector3Array = [
	Vector3(-3.4, 0, 62), Vector3(3.4, 0, 62),  # Al pie de la primera rampa.
	Vector3(-2.6, REFUGE_Y, 23.2), Vector3(2.6, REFUGE_Y, 23.2),  # Puente 1.
	Vector3(-2.6, REFUGE_Y, 0.8), Vector3(2.6, REFUGE_Y, 0.8),
	Vector3(-3.4, REFUGE_Y, -42), Vector3(3.4, REFUGE_Y, -42),  # Salida del pueblo.
	Vector3(BRIDGE_2_X - 2.6, HIGH_Y, -90.8), Vector3(BRIDGE_2_X + 2.6, HIGH_Y, -90.8),  # Puente 2.
	Vector3(BRIDGE_2_X - 2.6, HIGH_Y, -113.2), Vector3(BRIDGE_2_X + 2.6, HIGH_Y, -113.2),
	Vector3(-3.4, HIGH_Y, -130), Vector3(3.4, HIGH_Y, -130),  # La entrada de la Atalaya.
]
## Las casas de Alto Refugio: sitio y giro. La puerta mira a la calle.
const HOUSES: Array = [
	[Vector3(-15.0, REFUGE_Y, -8.0), 0.12], [Vector3(14.0, REFUGE_Y, -9.0), -0.1],
	[Vector3(-16.0, REFUGE_Y, -24.0), -0.08], [Vector3(15.0, REFUGE_Y, -26.0), 0.14],
]

var _paths := PackedVector3Array()


func _ready() -> void:
	relief = make_relief()
	_start_world()
	var fall := FallZone.new()
	fall.size = Vector3(420.0, 4.0, 420.0)
	fall.position = Vector3(0.0, FALL_Y, -30.0)
	add_child(fall)
	_build_port()
	_build_lookout()
	_build_bridge(Vector3(0.0, REFUGE_Y, 22.0), 20.0)
	_build_refuge()
	_build_pass()
	_build_bridge(Vector3(BRIDGE_2_X, HIGH_Y, -92.0), 20.0)
	_build_landing()
	_build_shortcut()
	_build_crag()
	for at in LANTERNS:
		_lantern(at)
	_path_talk(&"snow", Vector3(0.0, 0.0, 66.0))
	_path_talk(&"scarf", Vector3(0.0, REFUGE_Y, -58.0), 6.0)
	_path_talk(&"icefall", Vector3(0.0, REFUGE_Y, 34.0))
	_path_talk(&"bridge", Vector3(BRIDGE_2_X, HIGH_Y, -88.0))
	_path_talk(&"high", Vector3(0.0, HIGH_Y, -128.0))
	MountainDressing.port(self)
	MountainDressing.lookout(self, REFUGE_Y)
	MountainDressing.refuge(self, REFUGE_Y, HOUSES)
	MountainDressing.high_pass(self, HIGH_Y)
	MountainDressing.landing(self, HIGH_Y)
	MountainDressing.crag(self, HIGH_Y)
	_build_terrain()
	_finish_world()
	_build_air()


## Camino pisado en la nieve: lo pinta el terreno, y nada de adorno cae encima.
func _trail(a: Vector3, b: Vector3, _width: float) -> void:
	_paths.append_array([a, b])


## Pared de roca apoyada en `y` (las de LevelLayout salen del suelo 0).
func _rock_x(x: float, z0: float, z1: float, y: float, height: float = 7.0) -> void:
	_cliff(Vector3(x, y, minf(z0, z1)), Vector3(x, y, maxf(z0, z1)), height)


func _rock_z(z: float, x0: float, x1: float, y: float, height: float = 7.0) -> void:
	_cliff(Vector3(minf(x0, x1), y, z), Vector3(maxf(x0, x1), y, z), height)


## Cascadas heladas de los barrancos: [borde, hacia dónde mira, ancho, alto].
const ICEFALLS: Array = [
	[Vector3(-9.0, REFUGE_Y - 0.3, 2.3), Vector3.BACK, 8.0, 15.0], [Vector3(12.0, REFUGE_Y - 0.3, 2.3), Vector3.BACK, 6.0, 12.0],
	[Vector3(-9.5, HIGH_Y - 0.3, -112.0), Vector3.BACK, 7.0, 16.0], [Vector3(10.0, HIGH_Y - 0.3, -112.0), Vector3.BACK, 5.0, 12.0],
]


func _dress_cliff(from: Vector3, to: Vector3, height: float) -> void:
	CliffDressing.dress(self, from, to, height, true)


# --- El terreno (docs/21) ------------------------------------------------------------

## Se sube de verdad: el Puerto en cuesta y en curva, el Mirador colgado, los puentes con su comba, el pueblo en bancales y
## la Atalaya en la cumbre. El patio de Ilse es llano.
static func make_relief() -> Relief:
	var r := Relief.new(5)
	r.climbs = [[96.0, 0.0], [80.0, 1.4], [66.0, 3.2], [58.0, 3.6], [44.0, 6.0], [22.8, 7.4], [12.0, 6.7], [1.6, 7.9], [-14.0, 8.7], [-30.0, 11.0], [-42.0, 11.4],
		[-62.0, 13.4], [-74.0, 14.2], [-91.6, 16.4], [-102.0, 15.7], [-112.6, 17.0], [-129.0, 19.6]]
	r.bends = [[95.0, 0.0], [79.0, 3.5], [62.0, -3.0], [45.0, 0.0], [-43.0, 0.0], [-58.0, 4.0], [-76.0, -3.0], [-91.0, 0.0], [-112.5, 0.0], [-121.5, 1.6], [-130.0, 0.0]]
	r.rough = [[94.0, 0.0], [84.0, 0.7], [62.0, 0.5], [40.0, 0.6], [24.0, 0.0], [0.0, 0.0], [-8.0, 0.5], [-40.0, 0.5], [-62.0, 0.4], [-70.0, 1.5], [-86.0, 1.2], [-91.5, 0.0], [-112.5, 0.0], [-120.0, 0.6], [-129.0, 0.0]]
	r.tilts = [[92.0, 0.0], [76.0, 0.06], [62.0, 0.0], [0.0, 0.0], [-12.0, 0.055], [-36.0, 0.055], [-44.0, 0.0], [-64.0, 0.0], [-76.0, 0.06], [-90.0, 0.0]]
	r.tilt_span = Vector2(-26.0, 26.0)
	r.pads = [[-8.0, 91.0, 3.0], [-4.4, -5.0, 3.5], [3.6, -17.0, 2.5], [-8.0, -37.0, 3.5], [18.0, -122.0, 2.5], [-13.0, 95.0, 2.0], [9.4, -18.4, 1.8]]
	for house: Array in HOUSES:
		r.pads.append([house[0].x, house[0].z, 5.0])
	return r


## Altura del plano: tres alturas y las cuestas que las unen; por el este baja el atajo.
static func level_at(x: float, z: float) -> float:
	if x > 25.0 and z < -44.0 and z > -118.0:
		return lerpf(REFUGE_Y, HIGH_Y, clampf((-59.0 - z) / 57.6, 0.0, 1.0))
	if z > 20.0:
		return REFUGE_Y * clampf((61.0 - z) / 17.6, 0.0, 1.0)
	return lerpf(REFUGE_Y, HIGH_Y, clampf((-43.0 - z) / 19.6, 0.0, 1.0))


func _build_terrain() -> void:
	var t := Terrain.new(33)
	terrain = t
	t.relief = relief
	t.rooms = [Rect2(-14.0, 60.0, 28.0, 40.0), Rect2(-4.0, 43.0, 8.0, 18.0), Rect2(-12.0, 22.0, 24.0, 22.0), Rect2(-26.0, -44.0, 60.0, 46.0), Rect2(-4.0, -63.0, 8.0, 20.0),
		Rect2(-20.0, -92.0, 40.0, 30.0), Rect2(-14.0, -132.0, 30.0, 20.0), Rect2(16.0, -128.0, 17.0, 12.0), Rect2(27.0, -128.0, 6.0, 85.0), Rect2(-20.0, -172.0, 40.0, 40.0), Rect2(-1.6, -188.0, 3.2, 17.0)]
	t.area = Rect2(-60.0, -206.0, 128.0, 326.0)
	t.base = level_at
	t.side = _side_at
	t.paint = _paint
	t.surface = &"snow"
	t.wall = 7.5
	t.climb = 1.15
	t.abyss = -DEEP + 14.0
	t.plunge = 2.6
	t.colors = {"ground": Color("5a4f45"), "path": SNOW_PATH, "grass": Color("5f5f48"), "rock": Color("474c52"), "snow": Color("9aa0a5")}
	t.build(self, world)
	_plant(t)


## Monte a los lados; barranco bajo los puentes, al oeste del Mirador y a los dos lados de la Atalaya.
static func _side_at(x: float, z: float) -> float:
	var gorge: float = maxf(smoothstep(24.5, 21.0, z) * smoothstep(-0.5, 3.0, z), smoothstep(-90.5, -93.5, z) * smoothstep(-113.5, -110.5, z) * smoothstep(27.0, 23.0, x))
	gorge = maxf(gorge, smoothstep(-11.5, -14.5, x) * smoothstep(47.0, 42.0, z) * smoothstep(0.0, 4.0, z))
	gorge = maxf(gorge, smoothstep(19.5, 22.0, absf(x)) * smoothstep(-132.0, -137.0, z) * smoothstep(-176.0, -171.0, z))
	return 1.0 - 2.0 * gorge


func _paint(x: float, z: float) -> Color:
	var way: float = INF
	var p := Vector2(x, z)
	for i in range(0, _paths.size(), 2):
		way = minf(way, Geometry2D.get_closest_point_to_segment(p, Vector2(_paths[i].x, _paths[i].z), Vector2(_paths[i + 1].x, _paths[i + 1].z)).distance_to(p))
	way += 0.5 * sin(z * 0.37 + x * 0.2)
	var trail: float = 1.0 - smoothstep(0.7, 2.6, way)
	# En el pueblo, donde se vive, la nieve está más comida.
	var lived: float = smoothstep(-46.0, -40.0, z) * smoothstep(3.0, -4.0, z) if x > -27.0 and x < 35.0 else 0.0
	return Color(trail, 0.5 * lived, 1.0 - 0.42 * lived - 0.25 * trail, 0.0)


## Matas secas en la nieve, piedras que asoman y abetos por las laderas.
func _plant(t: Terrain) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var tufts: Array = []
	for i in 2600:
		var x: float = rng.randf_range(-26.0, 34.0)
		var z: float = rng.randf_range(-131.0, 100.0)
		if t.outside(x, z) > 0.8:
			continue
		var here: Color = _paint(x, z)
		if here.r > 0.15 or rng.randf() > 0.35 + here.g:
			continue
		if rng.randf() < 0.16:
			var size: float = rng.randf_range(0.3, 0.8)
			var foot := Vector3(x, level_at(x, z) - size * 0.3, z)
			var turn := Basis(Vector3.UP, rng.randf() * TAU)
			_rock_mesh(foot, Vector3(size * 1.5, size, size * 1.1), ROCK, turn)
			_snow_on(foot, Vector3(size * 1.5, size, size * 1.1), turn)
			continue
		var s: float = rng.randf_range(0.6, 1.2)
		tufts.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), t.spot(x, z)), StylePalette.STRAW.lerp(StylePalette.EARTH, rng.randf_range(0.1, 0.6))])
	Greenery.grass(self, tufts)
	# Matorral escarchado y hierba seca que asoma, en corros y al abrigo de las paredes.
	var clumps := FastNoiseLite.new()
	clumps.seed = 4
	clumps.frequency = 0.08
	for i in 5200:
		var x: float = rng.randf_range(-26.0, 34.0)
		var z: float = rng.randf_range(-131.0, 100.0)
		var d: float = t.outside(x, z)
		if d > 0.6 or _paint(x, z).r > 0.12 or level_at(x, z) > HIGH_Y - 0.1 and z < -132.0:
			continue
		if clumps.get_noise_2d(x, z) + smoothstep(-3.0, 0.0, d) * 0.25 < 0.24:
			continue
		var at := Vector3(x, level_at(x, z), z)
		if rng.randf() < 0.2:
			_plant_one(PlantMesh.Kind.TWIGS, at, rng.randf_range(0.8, 1.45), Color.WHITE.darkened(rng.randf_range(0.0, 0.18)), rng.randf() * TAU)
		else:
			_plant_one(PlantMesh.Kind.TURF, at, rng.randf_range(0.8, 1.4), StylePalette.STRAW.lerp(StylePalette.BONE, rng.randf_range(0.0, 0.5)), rng.randf() * TAU, 1.3)
	for fall: Array in ICEFALLS:
		Icefall.hang(self, fall[0], fall[1], fall[2], fall[3])
	var firs: Array = []
	for i in 5000:
		var x: float = rng.randf_range(-140.0, 150.0)
		var z: float = rng.randf_range(-280.0, 190.0)
		var d: float = t.outside(x, z)
		if d < 2.6 or d > 70.0 or rng.randf() < d / 85.0 or _side_at(x, z) < 0.6:
			continue
		if absf(t.height(x + 1.5, z) - t.height(x - 1.5, z)) + absf(t.height(x, z + 1.5) - t.height(x, z - 1.5)) > 5.0:
			continue
		var s: float = rng.randf_range(0.6, 1.25)
		firs.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.9, 1.25), s)), t.spot(x, z)), Color(0.62, 0.66, 0.68).darkened(rng.randf_range(0.0, 0.25))])
	Greenery.pines(self, firs, true)


## Peñasco suelto: sirve para cubrirse de las flechas.
func _boulder(at: Vector3, size: Vector3, yaw: float) -> void:
	_crag(at, size, yaw, true)
	MountainDressing.drift(self, at, Vector3(size.x + 1.6, 0.4, size.z + 1.8), yaw)


## Cepos a la vista, apoyados en el suelo.
func _snares(places: PackedVector3Array) -> void:
	for at in places:
		var snare := Snare.new()
		snare.position = at
		snare.rotation.y = at.x * 1.7
		_put(snare)


# --- A. El Puerto ----------------------------------------------------------------

func _build_port() -> void:
	_rock_x(-14.5, 60.0, 101.0, 0.0)
	_rock_x(14.5, 60.0, 101.0, 0.0)
	_rock_z(100.5, -14.0, 14.0, 0.0)
	_rock_z(59.5, -14.0, -4.0, 0.0, 12.0)
	_rock_z(59.5, 4.0, 14.0, 0.0, 12.0)
	_trail(Vector3(0.0, 0.0, 99.0), Vector3(0.0, 0.0, 61.0), 3.0)
	_campfire(Vector3(-8.0, 0.0, 91.0), "Refugio del Puerto", &"story_camp_peaks")
	_letter(&"letter_varga", StoryMarks.BOSS_VARGA, Vector3(-4.0, 0.0, 91.8))
	var back := TravelPoint.new()
	back.name = "ToIronPass"
	back.action_text = "Volver al Paso de Hierro"
	back.to_level = &"iron_pass"
	back.arrival = Relief.arrival(&"iron_pass", IronPassLayout.MOUNTAIN_DOOR_AT + Vector3(0.0, 0.0, 3.0))
	back.arrival_facing = 180.0
	back.position = Vector3(0.0, 0.0, 99.6)
	back.rotation.y = PI
	_put(back)
	_zone(&"story_mountain_start", Vector3(0.0, 0.0, 84.0), Vector3(28.0, 4.0, 4.0), 2)
	# Un estrechamiento: aquí se ven los primeros cepos.
	_boulder(Vector3(-9.0, 0.0, 78.0), Vector3(10.0, 3.2, 3.0), 0.05)
	_boulder(Vector3(9.5, 0.0, 78.0), Vector3(9.0, 3.6, 3.0), -0.06)
	_snares([Vector3(-1.6, 0.0, 78.4), Vector3(0.4, 0.0, 77.4), Vector3(2.6, 0.0, 78.2),
		Vector3(-0.8, 0.0, 70.0), Vector3(1.8, 0.0, 67.0)])
	_enemy(TRAPPER, Vector3(1.0, 0.0, 65.0), 180.0)
	# La cuesta al Mirador (la hace el terreno).
	MountainDressing.slope(self, Vector3(0.0, 0.0, 61.0), Vector3(0.0, REFUGE_Y, 43.4), 8.0)
	_rock_x(-4.5, 44.0, 60.0, 0.0, 13.0)
	_rock_x(4.5, 44.0, 60.0, 0.0, 13.0)


# --- B. El Mirador ----------------------------------------------------------------

func _build_lookout() -> void:
	_parapet(Vector3(-12.5, REFUGE_Y, 22.0), Vector3(-12.5, REFUGE_Y, 45.0), true)  # De ahí el nombre: se ve todo lo subido.
	_rock_x(12.5, 21.0, 45.0, REFUGE_Y)
	_rock_z(44.5, -12.0, -4.0, REFUGE_Y)
	_rock_z(44.5, 4.0, 12.0, REFUGE_Y)
	_trail(Vector3(0.0, REFUGE_Y, 43.0), Vector3(0.0, REFUGE_Y, 23.0), 3.0)
	_boulder(Vector3(-5.0, REFUGE_Y, 27.0), Vector3(3.4, 1.8, 1.6), 0.2)
	_boulder(Vector3(5.5, REFUGE_Y, 26.0), Vector3(3.0, 2.2, 1.6), -0.3)
	var monkey_a := _enemy(SHIELD, Vector3(0.0, REFUGE_Y, 34.0), 180.0)
	var monkey_b := _enemy(ARCHER, Vector3(-9.0, REFUGE_Y, 26.0), 180.0)
	_chat(&"monkey", monkey_a, monkey_b)
	_cache(&"mountain_lookout", Vector3(10.4, REFUGE_Y, 42.6), 120, &"pass_tablet")
	_zone(&"story_mountain_bridge", Vector3(0.0, REFUGE_Y, 24.5), Vector3(8.0, 4.0, 3.0))


# --- Los puentes --------------------------------------------------------------------

## Puente colgante de tablas, de `from` hacia el norte. Sin barandilla que sujete: las cuerdas solo se ven.
func _build_bridge(from: Vector3, length: float) -> void:
	_box(from + Vector3(0.0, -0.15, -length * 0.5), Vector3(BRIDGE_WIDTH, 0.3, length + 0.6), WOOD)
	for i in int(length / 0.8):  # Las juntas de las tablas.
		_box(from + Vector3(0.0, 0.005, -0.4 - i * 0.8), Vector3(BRIDGE_WIDTH, 0.01, 0.07), StylePalette.LEATHER, false)
	for side: float in [-1.0, 1.0]:
		var x: float = side * (BRIDGE_WIDTH * 0.5 + 0.05)
		for z: float in [0.6, -length - 0.6]:
			_box(from + Vector3(x, 0.8, z), Vector3(0.22, 1.6, 0.22), WOOD)
		_box(from + Vector3(x, 1.05, -length * 0.5), Vector3(0.05, 0.05, length + 1.2), StylePalette.LEATHER, false)
	MountainDressing.bridge(self, from, length, BRIDGE_WIDTH)


# --- C. Alto Refugio ------------------------------------------------------------------

func _build_refuge() -> void:
	var y: float = REFUGE_Y
	_rock_x(-26.5, -45.0, 3.0, y)
	_rock_x(34.5, -45.0, 3.0, y)
	_rock_z(-44.5, -26.0, -4.0, y)
	_rock_z(-44.5, 4.0, 26.5, y)
	_trail(Vector3(0.0, y, 1.0), Vector3(0.0, y, -43.0), 3.4)
	_trail(Vector3(0.0, y, -37.0), Vector3(30.0, y, -41.0), 2.6)
	for house: Array in HOUSES:
		_house(house[0], house[1])
	# El pozo, en medio del pueblo.
	_cylinder(Vector3(3.6, y + 0.45, -17.0), 1.0, 0.9, StylePalette.STONE)
	_ring(Vector3(3.6, y + 0.91, -17.0), 0.75, 0.02, StylePalette.SLATE_DARK)
	# El arquero que vigila el puente 1. Es el único: en el pueblo no pelea nadie.
	var watcher := _enemy(ARCHER, Vector3(4.5, y, -1.0), 180.0)
	watcher.aggro_range = 24.0
	_campfire(REFUGE_FIRE, "Alto Refugio", &"story_camp_refuge")
	_letter(&"letter_ilse", StoryMarks.BOSS_ILSE, REFUGE_FIRE + Vector3(3.8, 0.0, -2.6))
	# El cubo que se quedó en el suelo, junto al pozo.
	_cylinder(Vector3(5.0, y + 0.15, -15.4), 0.17, 0.3, StylePalette.WOOD)
	var wagons := RegentWagons.new()
	wagons.name = "RegentWagons"
	wagons.position = Vector3(-4.4, y, -5.0)
	_put(wagons)
	var folk := RefugeFolk.new()
	folk.name = "RefugeFolk"
	add_child(folk)
	var dov := Dov.new()
	dov.name = "Dov"
	dov.fire = relief.place(REFUGE_FIRE)
	dov.position = REFUGE_FIRE + Vector3(0.3, 0.0, 1.9)
	_put(dov)
	_zone(&"story_mountain", Vector3(0.0, y, -5.0), Vector3(14.0, 4.0, 4.0))
	_zone(&"story_mountain_healthy", Vector3(0.0, y, -30.0), Vector3(12.0, 4.0, 3.0))
	_cache(&"mountain_refuge", Vector3(-22.6, y, -16.0), 120, &"refuge_count")


## Casa maciza, con el tejado a dos aguas y la puerta hacia la calle.
func _house(at: Vector3, yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	_box(at + Vector3(0.0, 1.75, 0.0), Vector3(6.0, 3.5, 6.0), HOUSE, true, basis)
	for side: float in [-1.0, 1.0]:
		_box(at + basis * Vector3(side * 1.55, 4.4, 0.0), Vector3(3.8, 0.25, 6.6), ROOF, false, basis * Basis(Vector3.FORWARD, side * 0.6))
	_box(door_of(at, yaw) + Vector3.UP * 1.1, Vector3(0.05, 2.2, 1.2), StylePalette.LEATHER, false, basis)


## Delante de la puerta de una casa (en el suelo, pegado a la pared).
static func door_of(at: Vector3, yaw: float, out: float = 0.03) -> Vector3:
	var face: float = -1.0 if at.x > 0.0 else 1.0
	return at + Basis(Vector3.UP, yaw) * Vector3(face * (3.0 + out), 0.0, 0.0)


# --- D. El Colladito -------------------------------------------------------------------

func _build_pass() -> void:
	var y: float = HIGH_Y
	MountainDressing.slope(self, Vector3(0.0, REFUGE_Y, -43.0), Vector3(0.0, y, -62.6), 8.0)
	_zone(&"story_vow", Vector3(0.0, REFUGE_Y, -54.0), Vector3(8.0, 9.0, 6.0)).by_vow = true
	_rock_x(-4.5, -62.0, -44.0, REFUGE_Y, 14.0)
	_rock_x(4.5, -62.0, -44.0, REFUGE_Y, 14.0)
	_rock_x(-20.5, -93.0, -61.0, y)
	_rock_x(20.5, -93.0, -61.0, y)
	_rock_z(-61.5, -20.0, -4.0, y)
	_rock_z(-61.5, 4.0, 20.0, y)
	_trail(Vector3(0.0, y, -62.0), Vector3(0.0, y, -76.0), 3.0)
	_trail(Vector3(0.0, y, -76.0), Vector3(BRIDGE_2_X, y, -91.0), 3.0)
	_boulder(Vector3(-7.0, y, -70.0), Vector3(4.0, 3.0, 2.4), 0.3)
	_boulder(Vector3(9.0, y, -74.0), Vector3(3.6, 2.6, 2.2), -0.4)
	_boulder(Vector3(-8.5, y, -84.0), Vector3(1.8, 3.2, 6.0), 0.1)
	_snares([Vector3(-3.0, y, -78.0), Vector3(3.4, y, -84.0), Vector3(17.6, y, -66.4)])
	_enemy(SHIELD, Vector3(1.0, y, -74.0), 180.0)
	var eleven_a := _enemy(TRAPPER, Vector3(8.0, y, -82.0), 180.0)
	var eleven_b := _enemy(SPEARMAN, Vector3(5.0, y, -89.0), 180.0)
	_chat(&"eleven", eleven_a, eleven_b)
	# Apartado, tras su peñasco, y sin nadie cerca: a este se llega a solas.
	_enemy(preload("res://scenes/enemies/mountain_boy.tscn"), Vector3(-14.0, y, -83.0), 90.0)
	_cache(&"mountain_pass", Vector3(18.4, y, -64.0), 160)


# --- E. El rellano y el atajo -------------------------------------------------------------

func _build_landing() -> void:
	var y: float = HIGH_Y
	_rock_x(-14.5, -132.0, -111.0, y)
	_rock_x(16.5, -132.0, -123.8, y)
	_rock_x(16.5, -120.2, -111.0, y)
	_box(Vector3(16.5, y + 5.0, -122.0), Vector3(1.0, 4.0, 3.6), CLIFF)
	_trail(Vector3(BRIDGE_2_X, y, -113.0), Vector3(0.0, y, -131.0), 3.0)
	_snares([Vector3(5.2, y, -115.0), Vector3(7.0, y, -116.6), Vector3(3.6, y, -118.2)])
	_enemy(TRAPPER, Vector3(4.0, y, -122.0), 180.0)
	_boulder(Vector3(-7.0, y, -119.0), Vector3(3.4, 2.4, 2.0), 0.4)


func _build_shortcut() -> void:
	var gate := LatchedGate.new()
	gate.name = "ShortcutGate"
	gate.gate_id = &"mountain_shortcut"
	gate.passage = true
	gate.needs_frank = false
	gate.position = SHORTCUT_AT
	gate.rotation.y = PI * 0.5  # Se abre desde el rellano (oeste).
	_put(gate)
	# Una repisa por el este, y la bajada larga hasta el pueblo.
	_rock_z(-128.5, 16.0, 34.0, HIGH_Y)
	_rock_z(-115.5, 16.0, 26.5, HIGH_Y)
	MountainDressing.slope(self, Vector3(30.0, REFUGE_Y, -59.0), Vector3(30.0, HIGH_Y, -116.6), 6.0)
	_rock_x(26.5, -116.0, -44.0, REFUGE_Y, 13.0)
	_rock_x(33.5, -128.0, -44.0, REFUGE_Y, 13.0)


# --- F. La Atalaya ---------------------------------------------------------------------------

func _build_crag() -> void:
	var y: float = HIGH_Y
	var north: float = CRAG_AT.z - CRAG_HALF
	var south: float = CRAG_AT.z + CRAG_HALF
	for side: float in [-1.0, 1.0]:  # La cumbre: a los dos lados, el vacío.
		_parapet(Vector3(side * (CRAG_HALF + 0.5), y, north), Vector3(side * (CRAG_HALF + 0.5), y, south), true)
	_rock_z(north - 0.5, -CRAG_HALF, -GATE_HALF, y, 9.0)
	_rock_z(north - 0.5, GATE_HALF, CRAG_HALF, y, 9.0)
	# El camino que ella cerraba: un portón y la garganta que baja hacia el río (Acto III).
	_rock_x(-GATE_HALF - 0.5, north - 16.0, north - 1.0, y, 9.0)
	_rock_x(GATE_HALF + 0.5, north - 16.0, north - 1.0, y, 9.0)
	var gate := TravelPoint.new()
	gate.name = "ToRiver"
	gate.needs = StoryMarks.BOSS_ILSE
	gate.locked_text = "Atrancado. Ilse guarda este camino"
	gate.action_text = "Bajar a la Ciudad del Río"
	gate.to_level = &"river_city"
	gate.arrival = Relief.arrival(&"river_city", RiverCityLayout.START)
	gate.arrival_facing = RiverCityLayout.START_FACING
	gate.position = Vector3(0.0, y, north - 0.4)
	_put(gate)
	_rock_z(south + 0.5, -CRAG_HALF, -2.5, y, 9.0)
	_rock_z(south + 0.5, 2.5, CRAG_HALF, y, 9.0)
	var arena := IlseArena.new()
	arena.name = "IlseArena"
	arena.position = CRAG_AT
	_put(arena)


# --- Aire ---------------------------------------------------------------------------------------

func _build_air() -> void:
	var mood := ZoneMood.new()
	mood.name = "ZoneMood"
	mood.finder = mood_at
	add_child(mood)
	mood.mountains = MountainRing.new()
	mood.mountains.tall = 1.15
	mood.mountains.snow_line = 60.0
	mood.mountains.shape_seed = 33
	mood.mountains.position = Vector3(0.0, -10.0, -30.0)
	add_child(mood.mountains)
	var air := ZoneAir.new()
	air.name = "ZoneAir"
	air.zones = [&"montana", &"refugio", &"atalaya"]
	air.mood = mood
	add_child(air)
	var ambience := Ambience.new()
	ambience.name = "Ambience"
	ambience.fortress_above = false
	ambience.explore_track = "mountain_explore.wav"
	ambience.wind_track = "wind_high_loop.wav"
	for house: Array in HOUSES:
		ambience.murmur_points.append(relief.place((house[0] as Vector3) + Vector3.UP * 1.4))
	add_child(ambience)
	# Hay gente en todas las casas: humo en la chimenea y una vela en las dos ventanas de la puerta.
	for house: Array in HOUSES:
		var smoke := SmokeColumn.new().setup(7.0, 20)
		smoke.position = MountainDressing.chimney_of(house[0], house[1])
		_put(smoke)
		var turn := Basis(Vector3.UP, house[1])
		var at: Vector3 = house[0]
		for z: float in [-1.9, 1.9]:
			var window := LitWindow.new().setup(Vector3(0.03, 0.84, 0.64), ambience)
			window.transform = Transform3D(turn, at + turn * Vector3((-1.0 if at.x > 0.0 else 1.0) * 3.055, 1.8, z))
			_put(window)


static func mood_at(at: Vector3) -> StringName:
	if at.z < -111.0:
		return &"atalaya"
	return &"refugio" if at.z < 3.0 and at.z > -45.0 else &"montana"
