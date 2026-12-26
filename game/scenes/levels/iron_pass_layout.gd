class_name IronPassLayout
extends LevelLayout
## El Paso de Hierro "en bloques" (greybox, Hito 9 paso 3): el mapa entero con cajas, rampas y muros
## sencillos, sin arte, para probar el camino, las distancias y los combates (docs/12).
## Sube de sur a norte (norte = −Z): camino del Paso (tutorial, red de Frank) → aldea en cuarentena
## (campamento 1) → bosque (obligatorio, sigilo) → fortaleza (rampa, torres, lazareto, atajo) → patio de
## Varga (su campamento está a la entrada). El atajo es un portón en el muro este de la fortaleza: Frank lo
## abre y un sendero baja por el este hasta la aldea.
## Este nodo va el primero en la escena (antes que Kael), así todo existe cuando Kael aparece.
## Todo se construye en código: cambiar una medida es cambiar un número aquí.


## Dónde empieza Kael (tras la escena del prólogo) y hacia dónde mira (0° = hacia el norte, por donde sigue el camino).
const START: Vector3 = Vector3(0.0, 0.0, 140.0)
const START_FACING: float = 0.0
## Los cajones grandes del patio de armas.
const YARD_BOXES: Array[Vector3] = [Vector3(-12, 0, -95), Vector3(10, 0, -100), Vector3(-4, 0, -112)]
## Altura de la meseta de la fortaleza.
const FORT_Y: float = 4.0
## Centro del patio de Varga (su entrada está al oeste).
const ARENA_AT: Vector3 = Vector3(84.0, FORT_Y, -125.0)
## El patio de la guardia, entre la fortaleza y el de Varga: aquí está la última fogata (aviso del jugador: perder
## contra ella obligaba a rehacer medio Paso). Centro y medio lado en X y en Z.
const GUARD_YARD_AT: Vector3 = Vector3(44.0, FORT_Y, -125.0)
const GUARD_YARD_HALF: Vector2 = Vector2(13.0, 11.0)
const FORT_FIRE_AT: Vector3 = Vector3(43.0, FORT_Y, -118.5)
## La puerta del norte del patio de Varga: por ella se sube a la Montaña Alta (Acto II), ya vencida Varga.
const MOUNTAIN_DOOR_AT: Vector3 = ARENA_AT + Vector3(6.3, 0.0, -14.7)
## El portón del atajo (muro este de la fortaleza).
const SHORTCUT_AT: Vector3 = Vector3(31.8, FORT_Y, -85.0)
const TREE_SEED: int = 7
## El sendero de tierra que cruza el bosque (de la aldea a la rampa): sin árboles encima y con farolillos.
const FOREST_PATH: PackedVector3Array = [Vector3(0, 0, 20), Vector3(-5, 0, 8), Vector3(-3, 0, -6),
	Vector3(5, 0, -18), Vector3(4, 0, -30), Vector3(0, 0, -40), Vector3(0, 0, -51)]
## Farolillos que marcan el camino principal (luz cálida = por aquí se sigue; aviso del jugador: sin pistas
## no se sabía hacia dónde ir).
const LANTERNS: PackedVector3Array = [
	Vector3(-3.2, 0, 76), Vector3(3.2, 0, 76),  # El arco.
	Vector3(3.5, 0, 60), Vector3(-3.5, 0, 44), Vector3(3.5, 0, 30),  # La calle de la aldea.
	Vector3(-4.5, 0, 21.5), Vector3(4.5, 0, 21.5),  # Salida al bosque.
	Vector3(-3.2, 0, 8), Vector3(-1.2, 0, -6), Vector3(6.8, 0, -18), Vector3(5.8, 0, -30),  # El sendero del bosque.
	Vector3(-4.5, 0, -49), Vector3(4.5, 0, -49),  # Pie de la rampa.
	Vector3(-3.5, FORT_Y, -71), Vector3(3.5, FORT_Y, -71),  # El portón de la fortaleza.
	Vector3(24, FORT_Y, -121.5), Vector3(24, FORT_Y, -128.5),  # Hacia el patio de la guardia.
	Vector3(54.5, FORT_Y, -120.8), Vector3(54.5, FORT_Y, -129.2),  # …y de ahí al de Varga.
]
## La puerta atrancada del atajo en la aldea: se abre desde el sendero (Kael quita la tranca).
const VILLAGE_DOOR_AT: Vector3 = Vector3(34.2, 0.0, 39.0)
## El pie de la cascada, en la pared del fondo del bosque.
const FALLS_AT: Vector3 = Vector3(-39.6, 0.0, -30.0)
## La hoguera de la ropa de la aldea (humo visible desde el arco; crepita en el canal Ambiente, #33).
const CLOTH_FIRE_AT: Vector3 = Vector3(5.0, 0.0, 50.0)
const CLOTH_FIRE_DB: float = -12.0
const CLOTH_FIRE_RANGE: float = 18.0



func _ready() -> void:
	Footsteps.refine = func(at: Vector3) -> StringName: return _ground_at(Relief.to_plan(at))
	relief = make_relief()
	_start_world()
	_build_terrain()
	_build_road()
	_build_village()
	_build_forest()
	_build_fortress()
	_build_shortcut()
	_build_arena()
	PassDressing.road(self)
	PassDressing.village(self)
	PassDressing.forest(self)
	PassDressing.fortress(self)
	PassLife.dress(self)
	PassDressing.falls(self)
	_path_talk(&"falls", FALLS_AT, 15.0)
	_path_talk(&"pine", Vector3(-3.0, 0.0, -2.0), 6.0)
	_path_talk(&"fort", Vector3(35.0, FORT_Y, -125.0), 6.0)
	_path_talk(&"climb", Vector3(0.0, 4.0, -62.0))
	# La cuerda de la red: según quién lo soltó.
	_path_talk(&"rope", Vector3(4.0, 0.0, -30.0), 7.0, func() -> bool: return Story.heard(StoryMarks.FRANK_FREED))
	_path_talk(&"rope_alone", Vector3(4.0, 0.0, -30.0), 7.0, func() -> bool: return not Story.heard(StoryMarks.FRANK_FREED))
	for at in LANTERNS:
		_lantern(at)
	_finish_world()
	# Ambiente: viento, el arroyo junto al sendero del atajo y pájaros lejanos.
	var ambience := Ambience.new()
	ambience.name = "Ambience"
	var mood := ZoneMood.new()
	mood.name = "ZoneMood"
	add_child(mood)
	mood.mountains = MountainRing.new()
	mood.mountains.position = Vector3(15.0, 0.0, 0.0)
	add_child(mood.mountains)
	var air := ZoneAir.new()
	air.name = "ZoneAir"
	air.mood = mood
	add_child(air)
	ambience.river_points = PackedVector3Array([Relief.to_world(Vector3(43.0, 0.5, 30.0)), Relief.to_world(Vector3(43.0, 0.5, -5.0)), Relief.to_world(Vector3(43.0, 0.5, -40.0)), Relief.to_world(FALLS_AT + Vector3(0.0, 1.5, 0.0))])
	# Casas habitadas: se oye hablar bajo dentro (paso 4).
	ambience.murmur_points = PackedVector3Array([Relief.to_world(Vector3(-11.0, 1.4, 42.0)), Relief.to_world(Vector3(13.0, 1.4, 66.0)), Relief.to_world(Vector3(13.0, 1.4, 33.0))])
	add_child(ambience)
	# …y tienen una vela encendida: dos ventanas en la cara de la puerta (el mismo sitio que PassDressing.house).
	for home: Array in [[Vector3(-11.0, 0.0, 42.0), -0.1], [Vector3(13.0, 0.0, 66.0), 0.15], [Vector3(13.0, 0.0, 33.0), -0.2]]:
		var turn := Basis(Vector3.UP, home[1])
		for z: float in [-1.9, 1.9]:
			var window := LitWindow.new().setup(Vector3(0.03, 0.84, 0.64), ambience)
			window.transform = Transform3D(turn, home[0] + turn * Vector3((-1.0 if home[0].x > 0.0 else 1.0) * 3.055, 1.8, z))
			_put(window)


# --- El terreno (docs/21) ------------------------------------------------------------

## Se entra por una garganta que serpentea y sube, la aldea va en bancales, el bosque en ladera y la fortaleza en lo alto.
static func make_relief() -> Relief:
	var r := Relief.new(11)
	r.climbs = [[136.0, 0.0], [128.0, 0.5], [116.0, 1.7], [104.0, 3.4], [94.0, 3.9], [80.0, 5.6], [64.0, 6.0], [36.0, 9.4], [22.0, 9.8], [-10.0, 13.4], [-26.0, 13.8], [-46.0, 16.5]]
	r.bends = [[137.0, 0.0], [121.0, 5.0], [101.0, -4.0], [84.0, 0.0], [16.0, 0.0], [-10.0, -4.0], [-34.0, 2.5], [-50.0, 0.0]]
	r.rough = [[134.0, 0.0], [120.0, 0.35], [84.0, 0.3], [60.0, 0.5], [18.0, 0.6], [4.0, 1.7], [-36.0, 1.7], [-48.0, 0.0]]
	r.tilts = [[18.0, 0.0], [2.0, 0.075], [-34.0, 0.075], [-48.0, 0.0]]
	r.pads = [[-4.0, 71.0, 3.0], [-24.0, 64.0, 5.0], [-25.0, 50.0, 5.0], [-11.0, 42.0, 5.0], [13.0, 66.0, 5.0], [25.0, 58.0, 5.0], [13.0, 33.0, 5.0], [27.0, 27.0, 5.0],
		[-24.0, 30.0, 5.0], [-17.0, 30.0, 2.0], [25.0, 42.0, 8.0], [5.0, 50.0, 3.0], [7.2, 41.3, 1.5], [-26.5, -15.0, 3.0], [-33.0, -12.0, 3.0], [34.2, 39.0, 2.0], [10.0, 99.0, 3.0]]
	return r


func _build_terrain() -> void:
	var t := Terrain.new(21)
	terrain = t
	t.relief = relief
	t.rooms = [Rect2(-5.0, 80.0, 10.0, 66.0), Rect2(-13.5, 94.5, 9.0, 13.0), Rect2(4.0, 82.5, 9.5, 21.0), Rect2(-35.5, 20.5, 71.0, 57.0), Rect2(-5.5, 77.0, 11.0, 4.0),
		Rect2(-41.5, -51.5, 72.0, 71.0), Rect2(-5.5, 19.0, 11.0, 3.0), Rect2(32.0, -90.5, 11.5, 134.0), Rect2(-31.0, -151.0, 62.0, 100.0), Rect2(30.0, -142.0, 72.0, 34.0)]
	t.area = Rect2(-66.0, -170.0, 192.0, 336.0)
	t.base = func(x: float, z: float) -> float:
		var up: float = clampf((-50.0 - z) / 18.0, 0.0, 1.0) if x < 31.0 else clampf((-57.0 - z) / 24.0, 0.0, 1.0)
		return up * FORT_Y - 0.35 * smoothstep(-69.0 if x < 31.0 else -82.0, -70.0 if x < 31.0 else -84.0, z)  # Bajo las losas, hundido.
	# Al este del sendero, el valle: por ahí se ve de dónde se viene y cuánto se ha subido.
	t.side = func(x: float, z: float) -> float:
		var open: float = smoothstep(43.0, 46.0, x) * smoothstep(60.0, 40.0, z) * smoothstep(-96.0, -82.0, z)
		return lerpf(1.0, -1.0, open)
	t.paint = _paint
	t.climb = 1.05
	t.wall = 7.5
	t.colors = {"ground": DIRT, "path": PATH, "grass": FOREST, "rock": Color("4a4d4f"), "snow": Color("8d9296")}
	t.build(self, world)
	_plant_slopes(t)


## Qué hay en cada punto del suelo: camino, hierba, nieve de las cumbres y barro.
func _paint(x: float, z: float) -> Color:
	var p := Vector2(x, z)
	var way: float = INF
	if z > 78.0:
		way = absf(x - 0.8 * sin(z * 0.21)) - 1.4
	elif z > 19.0 and x < 36.0:
		way = absf(x - 0.9 * sin(z * 0.17)) - 1.5
		way = minf(way, Geometry2D.get_closest_point_to_segment(p, Vector2(1.0, 39.0), Vector2(35.0, 39.0)).distance_to(p) - 0.3)
		way = minf(way, Geometry2D.get_closest_point_to_segment(p, Vector2(0.0, 31.0), Vector2(-17.0, 32.0)).distance_to(p) - 0.2)
		way = minf(way, Geometry2D.get_closest_point_to_segment(p, Vector2(0.0, 58.0), Vector2(-20.0, 60.0)).distance_to(p) - 0.2)
	elif x < 31.0:
		way = _distance_to_path(Vector3(x, 0.0, z)) - 0.7
		if z < -50.0:
			way = absf(x + 0.5 * sin(z * 0.4)) - 2.6
		way = minf(way, Geometry2D.get_closest_point_to_segment(p, Vector2(-3.0, -8.0), Vector2(-27.0, -13.0)).distance_to(p) + 0.1)
	if x >= 31.5 and z < 46.0:
		way = absf(x - 38.0 - 0.8 * sin(z * 0.13)) - 1.1
	var trail: float = 1.0 - smoothstep(0.0, 1.9, way)
	if z < -52.0 and (z < -150.0 or absf(x) > 60.0 and x < 30.0) or z > 150.0:
		trail = 0.0  # Fuera del paso no hay camino.
	var forest: bool = z < 21.0 and z > -53.0 and x < 32.0 and x > -43.0
	var green: float = 0.95 if forest else (0.62 if x > 31.0 and z < 46.0 else 0.4)
	green *= smoothstep(0.2, 2.4, way)
	var tall: float = 0.0
	if x < -60.0 or x > 60.0 or z > 160.0 or z < -165.0:  # Las cumbres de lejos, con nieve.
		tall = smoothstep(55.0, 85.0, maxf(maxf(-x - 20.0, x - 45.0), maxf(z - 110.0, -120.0 - z)))
	var wet: float = smoothstep(2.2, 0.6, absf(x - 42.9)) * 0.7 if x > 31.5 and z < 44.0 and z > -56.0 else 0.0
	return Color(trail, green, tall, wet)


## Hierba en lo llano y pinos y arbustos por las laderas.
func _plant_slopes(t: Terrain) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = TREE_SEED + 5
	var tufts: Array = []
	var patches: Array = []
	for i in 42000:
		var x: float = rng.randf_range(-42.0, 43.0)
		var z: float = rng.randf_range(-52.0, 146.0)
		if t.outside(x, z) > 1.0:
			continue
		var here: Color = _paint(x, z)
		if rng.randf() > (here.g - 0.2) * 1.6 or here.r > 0.35:
			continue
		var woods: bool = z < 20.0 and x < 32.0
		var tone: Color = StylePalette.MOSS.lerp(StylePalette.STRAW, rng.randf_range(0.0, 0.25) if woods else rng.randf_range(0.2, 0.7)).lightened(rng.randf_range(0.0, 0.1))
		var s: float = rng.randf_range(0.8, 1.35)
		if i % 9 == 0:
			tufts.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.7, 1.1), s)), t.spot(x, z)), tone.darkened(0.1)])
		else:
			patches.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.7, 1.3), s)), t.spot(x, z)), tone])
	Greenery.grass(self, tufts)
	Greenery.sow(self, PlantMesh.Kind.TURF, patches)
	_plant_wild(rng, t)
	var firs: Array = []
	for i in 5200:
		var x: float = rng.randf_range(-150.0, 180.0)
		var z: float = rng.randf_range(-240.0, 230.0)
		var d: float = t.outside(x, z)
		if d < 3.0 or d > 78.0 or rng.randf() < d / 95.0:
			continue
		var foot: Vector3 = t.spot(x, z)
		if absf(t.height(x + 1.5, z) - t.height(x - 1.5, z)) + absf(t.height(x, z + 1.5) - t.height(x, z - 1.5)) > 4.6:
			continue  # En la pared no agarran.
		var s: float = rng.randf_range(0.7, 1.35)
		firs.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.9, 1.25), s)), foot), StylePalette.MOSS.darkened(rng.randf_range(0.05, 0.4))])
	Greenery.pines(self, firs, false)


## Helechos, brezo, flores y matorral, en corros: cada cosa donde se cría.
func _plant_wild(rng: RandomNumberGenerator, t: Terrain) -> void:
	var clumps := FastNoiseLite.new()
	clumps.seed = 8
	clumps.frequency = 0.07
	for i in 5200:
		var x: float = rng.randf_range(-42.0, 43.0)
		var z: float = rng.randf_range(-52.0, 146.0)
		var d: float = t.outside(x, z)
		if d > 1.0:
			continue
		var here: Color = _paint(x, z)
		if here.r > 0.12 or here.g < 0.12:
			continue
		var at := Vector3(x, 0.0, z)
		var woods: bool = z < 19.0 and x < 31.0
		var patch: float = clumps.get_noise_2d(x, z)
		var yaw: float = rng.randf() * TAU
		if z < -50.0 and x < 31.0:
			continue
		if woods:
			if patch > 0.12 and rng.randf() < 0.75:
				_plant_one(PlantMesh.Kind.FERN, at, rng.randf_range(0.9, 1.5), StylePalette.MOSS.lerp(Color("6f7a45"), rng.randf()).lightened(0.08), yaw)
			elif patch < -0.3 and rng.randf() < 0.5:
				_plant_one(PlantMesh.Kind.FLOWERS, at, rng.randf_range(0.9, 1.3), StylePalette.BONE if patch < -0.4 else StylePalette.STEEL.lightened(0.15), yaw)
		elif patch > 0.2 and rng.randf() < 0.45:
			_plant_one(PlantMesh.Kind.HEATHER, at, rng.randf_range(0.8, 1.3), Color("6a5560").lerp(StylePalette.MOSS, rng.randf_range(0.0, 0.5)), yaw)
		elif patch < -0.25 and rng.randf() < 0.3:
			_plant_one(PlantMesh.Kind.FLOWERS, at, rng.randf_range(0.9, 1.3), StylePalette.STRAW.lightened(0.25), yaw)


# --- A. Camino del Paso (tutorial) -------------------------------------------

func _build_road() -> void:
	# Paredes de roca a los lados, con dos ensanches (soldado de práctica y bandido).
	_cliff_x(-5.5, 80.0, 94.0)
	_cliff_x(-5.5, 108.0, 146.0)
	_cliff_x(5.5, 80.0, 82.0)
	_cliff_x(5.5, 104.0, 146.0)
	_cliff_z(146.0, -6.0, 6.0)
	# Ensanche del soldado de práctica (oeste, z 94–108) y del bandido (este, z 82–94).
	_cliff_x(-14.0, 94.0, 108.0)
	_cliff_z(94.0, -14.0, -5.5)
	_cliff_z(108.0, -14.0, -5.5)
	_cliff_x(14.0, 82.0, 94.0)
	_cliff_z(82.0, 5.5, 14.0)
	_cliff_z(94.0, 5.5, 14.0)
	# Rincón de la red de Frank (x 5,5–14, z 94–104), abierto al camino. Más grande que antes (aviso del jugador:
	# en la escena de Frank la roca tapaba la cámara).
	_cliff_x(14.0, 94.0, 104.0)
	_cliff_z(104.0, 5.5, 14.0)

	_tip(Vector3(-2.8, 2.2, 134.0), "MOVERSE  {move}\nCÁMARA  {camera}")
	# Un tronco caído: hay que saltarlo.
	_box(Vector3(0.0, 0.3, 127.0), Vector3(9.0, 0.6, 0.7), WOOD)
	_tip(Vector3(2.8, 2.0, 129.5), "SALTAR  {jump}")
	_tip(Vector3(-2.8, 2.2, 120.0), "ESQUIVAR  {dodge} (tocar)\nCORRER  {dodge} (mantener)")
	# Un desnivel: subir por los bloques y bajar del otro lado.
	_crag(Vector3(-2.5, 0.0, 114.0), Vector3(4.0, 1.0, 2.0), 0.0)
	_crag(Vector3(2.5, 0.0, 114.0), Vector3(4.0, 1.8, 2.0), 0.0)
	_tip(Vector3(2.8, 2.4, 109.0), "ATACAR  {attack}      FIJAR  {lock_on}\nCUBRIRSE  {block} (mantener)\nDESVIAR  {block} justo antes del golpe")
	# Tutorial (revisión del estudio): una idea por tramo y un enemigo por idea. El soldado de práctica solo
	# da golpes normales y a ritmo fijo (para aprender a desviar); el siguiente solo hace el barrido rojo.
	# Curarse se explica la primera vez que Kael está herido y agacharse a la entrada del bosque (TutorialHints).
	var practice := _enemy(SOLDIER, Vector3(-9.5, 0.0, 101.0), -90.0, func(e: Enemy) -> void:
		e.danger_ratio = 0.0)
	practice.display_name = "Soldado de práctica"
	practice.aggro_range = 6.0
	practice.mind.predictable = true
	_tip(Vector3(-9.5, 2.6, 106.5), "Rompe su POSTURA desviando sus golpes\ny remata con {attack}")
	# La red de Frank, en el hueco del este.
	var snare := FrankSnare.new()
	snare.name = "FrankSnare"
	snare.position = Vector3(10.0, 0.0, 99.0)
	snare.rotation.y = PI * 0.5
	_put(snare)
	var sweeper := _enemy(SOLDIER, Vector3(9.5, 0.0, 88.0), 90.0, func(e: Enemy) -> void:
		e.moveset = [&"single"]
		e.danger_moveset = [&"sweep"]
		e.danger_ratio = 1.0)
	sweeper.display_name = "Soldado del barrido"
	sweeper.aggro_range = 7.0
	sweeper.mind.predictable = true
	sweeper.set_meta("teaches", &"sweep")
	_tip(Vector3(-2.8, 2.4, 90.0), "¡ROJO! No se para ni se desvía.\nBarrido bajo → SALTA  {jump}")
	_zone(&"story_prologue", Vector3(0.0, 0.0, 140.0), Vector3(10.0, 4.0, 10.0), 1)
	# El arco de piedra: la primera vista de la aldea.
	_box(Vector3(-4.6, 2.75, 79.0), Vector3(1.6, 5.5, 1.6), ROCK)
	_box(Vector3(4.6, 2.75, 79.0), Vector3(1.6, 5.5, 1.6), ROCK)
	_box(Vector3(0.0, 6.0, 79.0), Vector3(10.8, 1.2, 1.6), ROCK)


# --- B. Aldea en cuarentena ---------------------------------------------------

func _build_village() -> void:
	# Muros del valle: abierto al sur (el arco), al norte (el bosque) y al este (el sendero del atajo).
	_cliff_z(78.0, -36.0, -5.5)
	_cliff_z(78.0, 5.5, 36.0)
	_cliff_x(-36.0, 20.0, 78.0)
	_cliff_x(36.0, 40.8, 78.0)
	_cliff_x(36.0, 20.0, 37.2)
	var door := LatchedGate.new()
	door.name = "VillageShortcutDoor"
	door.gate_id = &"village_shortcut"
	door.passage = true
	door.needs_frank = false
	door.position = VILLAGE_DOOR_AT
	door.rotation.y = -PI * 0.5  # Su lado de abrir (−Z) da al sendero (este).
	_put(door)
	_cliff_z(20.0, -42.0, -6.0)
	_cliff_z(20.0, 6.0, 36.0)

	var camp := _campfire(Vector3(-4.0, 0.0, 71.0), "Campamento de la aldea")
	camp.rotation.y = PI * 0.5
	_zone(&"story_pass_village", Vector3(0.0, 0.0, 64.0), Vector3(16.0, 4.0, 6.0))
	# Casas (las de tela gris están en cuarentena).
	_house(Vector3(-24.0, 0.0, 64.0), 0.0, true)
	_house(Vector3(-25.0, 0.0, 50.0), 0.2, false)
	_house(Vector3(-11.0, 0.0, 42.0), -0.1, true)
	_house(Vector3(13.0, 0.0, 66.0), 0.15, false)
	_house(Vector3(25.0, 0.0, 58.0), 0.0, true)
	_house(Vector3(13.0, 0.0, 33.0), -0.2, false)
	_house(Vector3(27.0, 0.0, 27.0), 0.1, true)
	var cloths := SpreadCloths.new()
	cloths.name = "SpreadCloths"
	add_child(cloths)
	# La casa del pozo (oeste), con su pozo delante.
	_house(Vector3(-24.0, 0.0, 30.0), 0.0, true)
	_cylinder(Vector3(-17.0, 0.45, 30.0), 1.1, 0.9, ROCK)
	_sign(Vector3(-24.0, 4.6, 30.0), "Casa del pozo")
	# La lista de raciones (paso 4.4), en un morral junto al pozo. Sin cuerpo (D21).
	_cache(&"well_house", Vector3(-17.0, 0.0, 31.7), 100, &"ration_list")
	# La casa del arquero: azotea plana con rampa por detrás.
	_box(Vector3(25.0, 1.75, 44.0), Vector3(7.0, 3.5, 7.0), HOUSE)
	for side in [-1.0, 1.0]:
		_box(Vector3(25.0 + side * 3.3, 3.85, 44.0), Vector3(0.4, 0.7, 7.0), HOUSE)
	_box(Vector3(25.0, 3.85, 47.3), Vector3(7.0, 0.7, 0.4), HOUSE)
	_ramp(Vector3(25.0, 0.0, 33.0), Vector3(25.0, 3.5, 40.5), 2.5, WOOD)
	# La hoguera de la ropa (humo que se ve desde el arco).
	_cylinder(CLOTH_FIRE_AT + Vector3(0.0, 0.4, 0.0), 1.6, 0.8, Color(0.15, 0.13, 0.12))
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.55, 0.25)
	glow.light_energy = 2.0
	glow.omni_range = 9.0
	glow.position = CLOTH_FIRE_AT + Vector3(0.0, 1.6, 0.0)
	_put(glow)
	var smoke := SmokeColumn.new().setup(18.0, 34)
	smoke.position = CLOTH_FIRE_AT + Vector3(0.0, 1.3, 0.0)
	_put(smoke)
	for i in 3:  # Las llamas, bajas: es tela, arde mal.
		var at := CLOTH_FIRE_AT + Vector3(cos(i * 2.1) * 0.6, 0.72, sin(i * 2.1) * 0.6)
		var holder := Node3D.new()
		holder.position = at
		_put(holder)
		Campfire.flames(holder, Vector3.ZERO, 1.2 - 0.15 * i)
	_fire_sound(CLOTH_FIRE_AT + Vector3(0.0, 0.6, 0.0))  # Crepita (#33); baja cuando alguien habla.
	# Aldeanos (paso 4.2): no pelean; cada uno dice su frase una vez al pasar Kael. Fuera del camino (|x| >= 5;
	# la calle va de x -4 a 4) y lejos de los dos grupos de soldados.
	_villager(Vector3(-7.0, 0.0, 58.0), 0.0, &"road_man", StylePalette.SLATE, 1.0, &"", &"gaze")  # Mira al sur, el camino de la capital.
	_villager(Vector3(-7.0, 0.0, 50.0), 90.0, &"child", StylePalette.EARTH, 0.7, &"drawing")
	_villager(Vector3(-7.0, 0.0, 43.0), 90.0, &"sweeper", StylePalette.LEATHER, 1.0, &"broom").asks = &"river_ask_pass"  # Ante la casa de tela gris (-11, 42).
	_villager(Vector3(5.0, 0.0, 45.5), 0.0, &"old_man", StylePalette.STONE, 1.0, &"", &"sit")  # Sentado en un tronco ante la hoguera de ropa (5, 50).
	_box(Vector3(5.0, 0.2, 45.4), Vector3(1.5, 0.4, 0.4), WOOD)
	var mother := _villager(Vector3(7.0, 0.0, 41.5), -90.0, &"mother", StylePalette.MOSS)
	var daughter := _villager(Vector3(7.45, 0.0, 41.05), -90.0, &"", StylePalette.EARTH, 0.62)  # Su hija (no habla), a ~0,64 m de la madre.
	mother.cover_eyes_of(daughter)  # Le tapa los ojos cuando Kael se acerca (#29).
	# El desertor (paso 4.3): soldado de Varga apartado entre las casas del oeste, lejos de la calle y de los
	# dos grupos. Se rinde si Kael se acerca; si lo deja ir, tras descansar lleva agua al pozo (Deserter).
	var deserter := Deserter.new()
	deserter.name = "Deserter"
	deserter.position = Vector3(-17.0, 0.0, 50.0)
	deserter.rotation.y = -PI * 0.5  # Mira a la calle (+X).
	_put(deserter)
	_tip(Vector3(2.8, 2.4, 62.0), "PATADA  {kick}: rompe la guardia\nde quien se cubre mucho")
	# Grupo 1 (junto a la hoguera), grupo 2 con el lancero (salida norte) y el arquero en la azotea.
	# Los de a pie son de Varga y guardan la cuarentena: avisan antes de atacar (Paso 4). El arquero, todavía no.
	var warns := func(e: Enemy) -> void: e.warns_first = true
	var village_a := _enemy(SOLDIER, Vector3(9.0, 0.0, 55.0), 180.0, warns)
	var village_b := _enemy(SOLDIER, Vector3(12.0, 0.0, 53.0), 180.0, warns)
	_chat(&"village", village_a, village_b)
	var cape_a := _enemy(SOLDIER, Vector3(-5.0, 0.0, 30.0), 180.0, warns)
	var cape_b := _enemy(SOLDIER, Vector3(-1.0, 0.0, 32.0), 180.0, warns)
	_chat(&"cape", cape_a, cape_b)
	_enemy(SPEARMAN, Vector3(2.0, 0.0, 25.0), 180.0, warns)
	var archer := _enemy(ARCHER, Vector3(25.0, FORT_Y - 0.5, 44.5), 180.0)
	archer.aggro_range = 20.0


# --- C. Bosque (sigilo, obligatorio) ------------------------------------------

func _build_forest() -> void:
	_cliff_x(-42.0, -52.0, 20.0)
	_cliff_x(31.0, -52.0, 20.0)
	_cliff_z(-52.0, -42.0, -5.5)
	_cliff_z(-52.0, 5.5, 31.0)
	_zone(&"story_pass_forest", Vector3(0.0, 0.0, 14.0), Vector3(12.0, 4.0, 6.0))
	_tip(Vector3(-2.8, 2.4, 16.5), "AGACHARSE  {crouch}: casi no haces ruido\nPor la espalda, sin que te vean:\n{attack} = golpe mortal")
	# Rocas para esconderse.
	for at in [Vector3(-8, 0, 6), Vector3(6, 0, -2), Vector3(-18, 0, -8), Vector3(14, 0, -18),
			Vector3(-3, 0, -24), Vector3(-26, 0, -26), Vector3(20, 0, -36), Vector3(-12, 0, -40),
			Vector3(4, 0, -42), Vector3(24, 0, 4)]:
		_crag(at, Vector3(2.6, 1.3, 1.8), 0.0)
	_plant_trees()
	# El campamento de los cazadores (oeste): la despensa de la nota.
	var store := LatchedGate.new()
	store.name = "PoacherStore"
	store.gate_id = &"poacher_store"
	store.position = Vector3(-33.0, 0.0, -12.0)
	store.rotation.y = -PI * 0.5  # Puerta hacia el este.
	_put(store)
	_cache(&"poacher_note", Vector3(-33.6, 0.0, -11.4), 150, &"poacher_note")
	_cache(&"forest_back", Vector3(26.5, 0.0, -47.5), 200, &"grey_cloth")
	_box(Vector3(-28.5, 0.3, -9.0), Vector3(1.6, 0.6, 1.0), WOOD)  # Tronco donde se sentaban.
	_sign(Vector3(-29.0, 3.0, -12.0), "Campamento de los cazadores")
	# Fogata 2 (revisión del estudio): aquí, un poco fuera del sendero, parte en dos el tramo largo y premia
	# explorar. La del patio de Varga se quitó: desde la aldea, el atajo es la vuelta rápida a Varga.
	_campfire(Vector3(-26.5, 0.0, -15.0), "Campamento de los cazadores", &"story_camp_hunters")
	# El bandido (esquiva y embiste) ya no está en el tutorial: guarda el escondite del fondo (opcional).
	var bandit := _enemy(BANDIT, Vector3(22.0, 0.0, -44.0), 135.0)
	bandit.aggro_range = 9.0
	bandit.set_meta("optional", true)
	# Centinelas desprevenidos (golpe por la espalda) y una patrulla.
	_sentry(Vector3(-14.0, 0.0, 2.0), 0.0)
	_sentry(Vector3(9.0, 0.0, -12.0), 90.0)
	_sentry(Vector3(-22.0, 0.0, -34.0), -90.0)
	var patrol := _sentry(Vector3(-4.0, 0.0, -18.0), 90.0)
	patrol.patrol_points = PackedVector3Array([Relief.to_world(Vector3(-4, 0, -18)), Relief.to_world(Vector3(16, 0, -26)), Relief.to_world(Vector3(16, 0, -6)), Relief.to_world(Vector3(-4, 0, -6))])
	var archer := _enemy(ARCHER, Vector3(4.0, 1.4, -42.0), 180.0)  # Sobre la roca del fondo.
	archer.starts_unaware = true
	archer.display_name = "Centinela"
	# Grupo mixto al pie de la rampa de la fortaleza.
	var gate_a := _enemy(SOLDIER, Vector3(-3.0, 0.0, -46.0), 180.0)
	var gate_b := _enemy(SPEARMAN, Vector3(3.0, 0.0, -47.0), 180.0)
	_chat(&"gate", gate_a, gate_b)


func _plant_trees() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = TREE_SEED
	var spots: Array[Vector3] = []
	var tries: int = 0
	while spots.size() < 70 and tries < 2000:
		tries += 1
		var at := Vector3(rng.randf_range(-40.0, 29.0), 0.0, rng.randf_range(-50.0, 18.0))
		if absf(at.x) < 3.5 and at.z > 10.0:
			continue  # La entrada desde la aldea, despejada.
		if absf(at.x) < 4.5 and at.z < -38.0:
			continue  # La salida a la rampa.
		if at.distance_to(FALLS_AT) < 6.5:
			continue  # La poza de la cascada.
		if at.distance_to(Vector3(-31.0, 0.0, -11.0)) < 6.0:
			continue  # El campamento de los cazadores.
		if _distance_to_path(at) < 2.8:
			continue  # El sendero.
		var near := false
		for other in spots:
			if other.distance_to(at) < 4.5:
				near = true
				break
		if not near:
			spots.append(at)
	var trunks := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.3
	trunk_mesh.bottom_radius = 0.4
	trunk_mesh.height = 7.0
	trunk_mesh.radial_segments = 8
	trunk_mesh.material = Surface.painted(StylePalette.LEATHER, Surface.Kind.WOOD_UP)
	trunks.mesh = trunk_mesh
	trunks.instance_count = spots.size()
	var crowns := MultiMesh.new()
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	crowns.use_colors = true
	crowns.mesh = _pine_crown()
	crowns.instance_count = spots.size()
	for i in spots.size():
		var at: Vector3 = spots[i]
		trunks.set_instance_transform(i, Transform3D(Basis(), relief.place(at) + Vector3.UP * 3.5))
		var s: float = rng.randf_range(0.85, 1.25)
		var turn := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.05, 0.05))
		crowns.set_instance_transform(i, Transform3D(turn.scaled(Vector3(s, rng.randf_range(0.9, 1.35), s)), relief.place(at) + Vector3.UP * 3.4))
		crowns.set_instance_color(i, StylePalette.MOSS.darkened(rng.randf_range(0.0, 0.28)))
		var shape := CollisionShape3D.new()
		var cylinder := CylinderShape3D.new()
		cylinder.radius = 0.4
		cylinder.height = 7.0
		shape.shape = cylinder
		shape.position = relief.place(at) + Vector3.UP * 3.5
		world.add_child(shape)
	for mm in [trunks, crowns]:
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		add_child(node)


## Copa de un pino: cinco faldas de ramas, cada una más estrecha. Empieza a 3,4 m: por debajo se ve y pasa la cámara.
func _pine_crown() -> ArrayMesh:
	var tool := SurfaceTool.new()
	for i in 5:
		tool.append_from(BranchMesh.skirt(2.35 - i * 0.42, 2.1), 0, Transform3D(Basis(Vector3.UP, i * 1.1), Vector3(0.0, 0.95 + i * 1.1, 0.0)))
	tool.set_material(Surface.painted(Color.WHITE, Surface.Kind.MOSS))
	return tool.commit()


# --- D. Fortaleza (exterior) ---------------------------------------------------

func _build_fortress() -> void:
	# La cuesta entre paredes de roca, del bosque a la meseta (la hace el terreno).
	_cliff_x(-5.5, -68.0, -52.0, 8.0)
	_cliff_x(5.5, -68.0, -52.0, 8.0)
	# La meseta (un bloque macizo) y sus muros.
	# Empieza donde la rampa llega arriba (z -68), solapada 0,1 m: ni grieta ni bordillo.
	_box(Vector3(0.0, FORT_Y * 0.5, -108.95), Vector3(62.0, FORT_Y, 82.1), FORT.darkened(0.42))
	var top: float = FORT_Y
	_wall(Vector3(-17.5, top, -69.0), Vector3(25.0, 5.0, 1.0))
	_wall(Vector3(17.5, top, -69.0), Vector3(25.0, 5.0, 1.0))
	_wall(Vector3(-30.5, top, -109.0), Vector3(1.0, 5.0, 82.0))
	_wall(Vector3(0.0, top, -150.5), Vector3(62.0, 5.0, 1.0))
	# Muro este: con el hueco del atajo (z −86,8…−83,2) y el del pasillo de Varga (z −128…−122).
	_wall(Vector3(30.5, top, -76.0), Vector3(1.0, 5.0, 14.4))
	_wall(Vector3(30.5, top, -104.4), Vector3(1.0, 5.0, 35.2))
	_wall(Vector3(30.5, top, -139.5), Vector3(1.0, 5.0, 23.0))
	# Torres del portón, con arqueros arriba y una rampa por dentro.
	for side in [-1.0, 1.0]:
		var at := Vector3(side * 8.0, top, -73.0)
		_box(at + Vector3(0.0, 1.75, 0.0), Vector3(6.0, 3.5, 6.0), FORT)
		for x in [-1.0, 1.0]:
			_box(at + Vector3(x * 2.8, 4.0, 0.0), Vector3(0.4, 1.0, 6.0), FORT)
		_box(at + Vector3(0.0, 4.0, 2.8), Vector3(6.0, 1.0, 0.4), FORT)
		# La rampa entra 0,4 m en la torre: si acaba justo en el borde, queda una "grieta" (ver doc 09, lecciones).
		_ramp(at + Vector3(0.0, 0.0, -11.0), at + Vector3(0.0, 3.5, -2.6), 2.4, WOOD)
		var archer := _enemy(ARCHER, at + Vector3(0.0, 3.6, 0.5), 180.0)
		archer.aggro_range = 22.0
	_zone(&"story_pass_fortress", Vector3(0.0, top, -76.0), Vector3(10.0, 4.0, 6.0))
	# Patio de armas: un grupo y unos cajones.
	for at in YARD_BOXES:
		_box(at + Vector3(0.0, top + 0.6, 0.0), Vector3(1.2, 1.2, 1.2), WOOD)
	var singing_a := _enemy(SOLDIER, Vector3(-6.0, top, -98.0), 180.0)
	var singing_b := _enemy(SPEARMAN, Vector3(5.0, top, -104.0), 180.0)
	_chat(&"singing", singing_a, singing_b)
	# El lazareto (oeste) y su patio, con Bram en la puerta (Hito 9, paso 5: quieto hasta que Kael entra en el patio).
	_build_lazaret(Vector3(-20.0, top, -132.0))
	_box(Vector3(-20.0, top + 5.2, -132.0), Vector3(19.0, 0.4, 13.0), ROOF)
	_cloth(Vector3(-20.0, top + 4.1, -125.95), Vector3(2.4, 1.1, 0.05))  # Sobre las puertas (las pone BramYard).
	_sign(Vector3(-20.0, top + 6.5, -132.0), "Lazareto")
	var yard := BramYard.new()
	yard.name = "BramYard"
	yard.position = Vector3(-20.0, top, -122.0)
	yard.rotation.y = PI  # Mira al sur, hacia por donde llega Kael.
	_put(yard)


## Por dentro se puede entrar cuando Kael abre las puertas (aviso del jugador: antes era un bloque macizo). Las puertas
## y lo que las cierra son de BramYard; `at` es el centro de la casa, en el suelo.
func _build_lazaret(at: Vector3) -> void:
	var half := Vector2(9.0, 6.0)
	var thick: float = 0.4
	var door: float = BramYard.DOOR_WIDTH
	_box(at + Vector3(0.0, 2.5, -half.y + thick * 0.5), Vector3(half.x * 2.0, 5.0, thick), HOUSE)
	for side: float in [-1.0, 1.0]:
		_box(at + Vector3(side * (half.x - thick * 0.5), 2.5, 0.0), Vector3(thick, 5.0, half.y * 2.0 - thick * 2.0), HOUSE)
		_box(at + Vector3(side * (door + (half.x - door) * 0.5), 2.5, half.y - thick * 0.5), Vector3(half.x - door, 5.0, thick), HOUSE)
	_box(at + Vector3(0.0, BramYard.DOOR_HEIGHT + (5.0 - BramYard.DOOR_HEIGHT) * 0.5, half.y - thick * 0.5), Vector3(door * 2.0, 5.0 - BramYard.DOOR_HEIGHT, thick), HOUSE)
	PassDressing.lazaret_inside(self, at)
	_cache(&"lazaret", at + Vector3(7.4, 0.0, -4.4), 150)


# --- El atajo: portón este y sendero hasta la aldea -----------------------------

func _build_shortcut() -> void:
	var gate := LatchedGate.new()
	gate.name = "ShortcutGate"
	gate.gate_id = &"fortress_shortcut"
	gate.passage = true
	gate.position = SHORTCUT_AT
	gate.rotation.y = PI * 0.5  # Puerta hacia el oeste (el patio de la fortaleza).
	_put(gate)
	# Rellano al otro lado del portón, a la altura de la meseta, y la cuesta que baja hacia el sur (del terreno).
	_box(Vector3(37.0, FORT_Y * 0.5, -85.95), Vector3(12.0, FORT_Y, 10.1), FORT.darkened(0.25))
	_cliff_x(31.5, -81.0, 20.0, 9.0)
	_cliff_x(44.0, -91.0, -80.0, 9.0)
	_cliff_x(44.0, 38.0, 44.0, 9.0)
	# Hacia el este el sendero va colgado sobre el valle: un pretil de rocas bajas, y lo que choca detrás, sin verse.
	_parapet(Vector3(44.0, FORT_Y, -80.0), Vector3(44.0, 0.0, -57.0))
	_parapet(Vector3(44.0, 0.0, -57.0), Vector3(44.0, 0.0, 38.0))
	_cliff_z(-91.0, 31.0, 44.0, 9.0)
	_cliff_z(44.0, 36.0, 44.0)
	# El arroyo que baja junto al sendero (solo de vista; su rumor lo pone Ambience).
	_box(Vector3(42.9, 0.025, -6.0), Vector3(1.0, 0.02, 94.0), Color("46525a"), false)


# --- E. Patio de Varga ---------------------------------------------------------

func _build_arena() -> void:
	# Bloque macizo bajo los dos patios y el pasillo (que no floten).
	_box(Vector3((30.0 + ARENA_AT.x + 17.0) * 0.5, FORT_Y * 0.5 - 0.01, ARENA_AT.z), Vector3(ARENA_AT.x - 13.0, FORT_Y, 34.0), FORT.darkened(0.3))
	_build_guard_yard()
	var arena := VargaArena.new()
	arena.name = "VargaArena"
	arena.position = ARENA_AT
	arena.with_campfire = false  # La suya está en el patio de la guardia.
	_put(arena)
	var door := TravelPoint.new()
	door.name = "ToHighMountain"
	door.needs = StoryMarks.BOSS_VARGA
	door.action_text = "Subir a la Montaña Alta"
	door.locked_text = "Atrancada. Varga tiene la llave"
	door.to_level = &"high_mountain"
	door.arrival = Relief.arrival(&"high_mountain", HighMountainLayout.START)
	door.arrival_facing = HighMountainLayout.START_FACING
	door.position = MOUNTAIN_DOOR_AT
	_put(door)


## El patio de la guardia: vacío (la guardia está fuera, con Kael ya dentro). Un sitio para respirar antes de Varga.
func _build_guard_yard() -> void:
	var c: Vector3 = GUARD_YARD_AT
	var half: Vector2 = GUARD_YARD_HALF
	for side: float in [-1.0, 1.0]:
		_wall(c + Vector3(0.0, 0.0, side * (half.y + 0.5)), Vector3(half.x * 2.0 + 1.0, 5.0, 1.0))
		# El muro del este, con el hueco del pasillo de Varga.
		_wall(c + Vector3(half.x, 0.0, side * (3.0 + (half.y - 3.0) * 0.5)), Vector3(1.0, 5.0, half.y - 3.0))
	var fire := _campfire(FORT_FIRE_AT, "Campamento de la fortaleza", &"story_camp_fort")
	fire.rotation.y = PI
	PassDressing.guard_yard(self)


# --- Piezas ---------------------------------------------------------------------

## El suelo del bosque es hierba menos en el sendero.
func _ground_at(at: Vector3) -> StringName:
	var forest: bool = at.x > -41.0 and at.x < 30.0 and at.z > -51.0 and at.z < 19.0
	return &"grass" if forest and _distance_to_path(at) > 1.4 else &"earth"


## Distancia (en el suelo) de `at` al sendero del bosque.
func _distance_to_path(at: Vector3) -> float:
	var best: float = INF
	var p := Vector2(at.x, at.z)
	for i in FOREST_PATH.size() - 1:
		var a := Vector2(FOREST_PATH[i].x, FOREST_PATH[i].z)
		var b := Vector2(FOREST_PATH[i + 1].x, FOREST_PATH[i + 1].z)
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)))
	return best


## Crepitar de un fuego sin fogata de descanso (la hoguera de la ropa), como el de Campfire pero en el canal
## Ambiente. Si falta el sonido, no hace nada.
func _fire_sound(at: Vector3) -> void:
	var path: String = "res://assets/audio/sfx/fire_1.wav"
	if not ResourceLoader.exists(path):
		return
	var stream := (load(path) as AudioStreamWAV).duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	var crackle := AudioStreamPlayer3D.new()
	crackle.name = "ClothFireSound"
	crackle.bus = AudioMix.AMBIENT
	crackle.stream = stream
	crackle.volume_db = CLOTH_FIRE_DB
	crackle.unit_size = 2.5
	crackle.max_distance = CLOTH_FIRE_RANGE
	crackle.position = at
	crackle.autoplay = true
	_put(crackle)


## Casa maciza de 6 × 3,5 × 6 m con tejado a dos aguas (de vista); la puerta mira al camino (+X o −X).
func _house(at: Vector3, yaw: float, quarantine: bool) -> void:
	var basis := Basis(Vector3.UP, yaw)
	_box(at + Vector3(0.0, 1.75, 0.0), Vector3(6.0, 3.5, 6.0), HOUSE, true, basis)
	for side in [-1.0, 1.0]:
		var tilt := basis * Basis(Vector3.FORWARD, side * 0.6)
		_box(at + basis * Vector3(side * 1.55, 4.4, 0.0), Vector3(3.8, 0.25, 6.6), ROOF, false, tilt)
	# La puerta (o la tela gris) en la cara que da al centro de la aldea.
	var face: float = -1.0 if at.x > 0.0 else 1.0
	var door_at: Vector3 = at + basis * Vector3(face * (3.09 if quarantine else 3.03), 1.1, 0.0)
	PassDressing.house(self, at, basis, face, quarantine)
	if quarantine:
		_cloth(door_at, Vector3(0.05, 2.2, 1.4), basis if face > 0.0 else basis * Basis(Vector3.UP, PI))  # La cara, hacia la calle.
	else:
		_plank_door(door_at, basis, face)


func _villager(at: Vector3, facing_degrees: float, event: StringName, robe: Color, size: float = 1.0, prop: StringName = &"", gesture: StringName = &"") -> Villager:
	var v := Villager.new()
	v.name = "Villager_%s" % (event if event != &"" else &"child_girl")
	v.event = event
	v.robe = robe
	v.size = size
	v.prop = prop
	v.gesture = gesture
	v.position = at
	v.rotation.y = deg_to_rad(facing_degrees)
	_put(v)
	return v


## Las rocas del Paso, vestidas.
func _dress_cliff(from: Vector3, to: Vector3, height: float) -> void:
	CliffDressing.dress(self, from, to, height, false)


## Puerta de casa: cuatro tablas, dos travesaños con su herraje y un tirador. Solo se ve; no se abre.
func _plank_door(at: Vector3, turn: Basis, face: float) -> void:
	var wood := Color(0.27, 0.19, 0.12)
	for i in 4:
		_box(at + turn * Vector3(0.004 * (i % 2) * face, -0.01 * (i % 3), -0.45 + i * 0.3), Vector3(0.05, 2.18, 0.285), wood.darkened(0.12 * (i * 2 % 3)), false, turn)
	for y: float in [-0.7, 0.62]:
		_box(at + turn * Vector3(face * 0.04, y, 0.0), Vector3(0.04, 0.13, 1.12), wood.darkened(0.3), false, turn)
		_box(at + turn * Vector3(face * 0.064, y, -0.36), Vector3(0.012, 0.045, 0.42), StylePalette.SLATE_DARK, false, turn)
	_box(at + turn * Vector3(face * 0.05, -0.05, 0.46), Vector3(0.05, 0.18, 0.04), StylePalette.SLATE_DARK, false, turn)
