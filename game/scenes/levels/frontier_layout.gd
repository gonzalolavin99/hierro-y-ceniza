class_name FrontierLayout
extends LevelLayout
## La Frontera (Acto IV, docs/20_PLAN_LA_FRONTERA.md), de norte a sur (sur = +Z): A. el Camino de los Carros
## (fogata 1) → B. el Primer Alto → C. el Pinar, con el carro volcado apartado → la última fogata (2), a la vista del fuerte →
## D. la Puerta del Fuerte → E. el Abrigo, donde nadie pelea, con el atajo que vuelve a la fogata → F. el Patio de Aren.
## Aquí todo se da sobre un plano llano (y = 0): las alturas del puerto las pone `make_relief` (docs/22 §4).

const START: Vector3 = Vector3(0.0, 0.0, 4.0)
const START_FACING: float = 180.0
const LAST_FIRE: Vector3 = Vector3(-9.0, 0.0, 160.0)
const REGISTER_AT: Vector3 = Vector3(-44.0, 0.0, 126.0)
const SHELTER_AT: Vector3 = Vector3(0.0, 0.0, 216.0)
const SHORTCUT_AT: Vector3 = Vector3(22.2, 0.0, 206.0)
const YARD_AT: Vector3 = Vector3(0.0, 0.0, 255.0)
const YARD_HALF: float = 18.0
const FENCE: float = 4.6
const ROCK_HIGH: float = 8.0
const TIMBER := StylePalette.WOOD
const LANTERNS: PackedVector3Array = [
	Vector3(-3.0, 0.0, 20.0), Vector3(3.0, 0.0, 37.0), Vector3(-3.2, 0.0, 56.0), Vector3(3.2, 0.0, 72.0), Vector3(-3.2, 0.0, 88.0),
	Vector3(3.2, 0.0, 104.0), Vector3(-3.2, 0.0, 120.0), Vector3(3.2, 0.0, 136.0), Vector3(-3.2, 0.0, 150.0), Vector3(3.2, 0.0, 174.0),
	Vector3(-3.6, 0.0, 194.0), Vector3(3.6, 0.0, 194.0), Vector3(3.4, 0.0, 233.0), Vector3(-3.4, 0.0, 233.0),
]
## Los pinos del Pinar: el camino (x = 0) y el claro del carro quedan libres.
const PINES: PackedVector2Array = [
	Vector2(-8, 96), Vector2(7, 98), Vector2(-15, 101), Vector2(15, 103), Vector2(22, 97), Vector2(-21, 96), Vector2(9, 109), Vector2(-9, 110),
	Vector2(-19, 112), Vector2(19, 113), Vector2(-14, 119), Vector2(12, 120), Vector2(23, 122), Vector2(7, 128), Vector2(-8, 130), Vector2(17, 131),
	Vector2(-17, 134), Vector2(-22, 140), Vector2(9, 139), Vector2(-10, 142), Vector2(21, 141), Vector2(-30, 119), Vector2(-33, 133), Vector2(-39, 118),
]


func _ready() -> void:
	relief = make_relief()
	_start_world()
	_build_road()
	_build_halt()
	_build_pinewood()
	_build_field()
	_build_shelter()
	_build_yard()
	add_child(Truce.new())
	for at in LANTERNS:
		_lantern(at)
	_path_talk(&"carts", Vector3(0.0, 0.0, 58.0))
	_path_talk(&"cook", Vector3(0.0, 0.0, 226.0), 6.0)
	_path_talk(&"weight", Vector3(0.0, 0.0, 102.0), 6.0)
	_build_terrain()
	_finish_world()
	_build_air()


func _dress_cliff(from: Vector3, to: Vector3, height: float) -> void:
	CliffDressing.dress(self, from, to, height, false)


# --- El terreno (docs/22 §4) ------------------------------------------------------------

## El último puerto: se sube por la ladera con la caída al este, se cruza el cordón, se baja a la hondonada del Pinar y el
## fuerte queda siempre por encima, en tres terrazas. El Patio de Aren, lo más alto, es llano.
static func make_relief() -> Relief:
	var r := Relief.new(9)
	r.climbs = [[236.6, 15.0], [232.6, 13.8], [223.0, 13.8], [219.6, 12.9], [213.2, 12.9], [210.4, 12.0], [194.0, 12.0], [184.0, 9.9], [180.0, 9.7], [168.0, 7.2],
		[152.0, 7.0], [142.0, 5.9], [134.0, 7.1], [118.0, 7.1], [110.0, 6.4], [92.0, 9.0], [55.0, 9.0], [36.0, 5.6], [30.0, 5.2], [12.0, 0.9], [4.0, 0.0]]
	r.bends = [[150.0, 0.0], [130.0, 4.0], [110.0, -4.0], [93.0, 0.0], [54.0, 0.0], [40.0, 3.0], [24.0, -3.5], [10.0, 1.5], [3.0, 0.0]]
	r.rough = [[194.0, 0.0], [182.0, 0.3], [150.0, 0.4], [140.0, 0.9], [96.0, 0.9], [88.0, 0.25], [56.0, 0.25], [44.0, 0.5], [12.0, 0.5], [2.0, 0.0]]
	r.tilts = [[142.0, 0.0], [134.0, -0.08], [118.0, -0.08], [110.0, 0.0]]  # El claro del carro, más hondo que el camino.
	r.tilt_span = Vector2(-52.0, -24.0)
	r.pads = [[-7.0, 10.0, 3.0], [LAST_FIRE.x, LAST_FIRE.z, 3.5], [REGISTER_AT.x, REGISTER_AT.z, 4.0]]
	return r


func _build_terrain() -> void:
	var t := Terrain.new(52)
	terrain = t
	t.relief = relief
	t.rooms = [Rect2(-14.0, -1.0, 28.0, 41.5), Rect2(-4.2, 39.0, 8.4, 15.0), Rect2(-20.0, 53.0, 40.0, 39.5), Rect2(-26.0, 92.0, 52.0, 59.0), Rect2(-52.0, 114.0, 27.0, 24.0),
		Rect2(-26.0, 150.0, 58.0, 46.5), Rect2(-22.0, 196.0, 44.0, 42.0), Rect2(22.0, 195.0, 10.0, 16.5), Rect2(-YARD_HALF, 237.0, YARD_HALF * 2.0, 36.5),
		Rect2(-3.6, 272.0, 7.2, 32.0)]  # El camino al otro lado de la puerta: solo se ve si se abre.
	t.area = Rect2(-84.0, -30.0, 148.0, 336.0)
	t.side = _side_at
	t.paint = _paint
	t.wall = 7.0
	t.climb = 1.0
	t.snow_line = 46.0
	t.colors = {"ground": Color("574b40"), "path": Color("6a5a4a"), "grass": Color("454b39"), "rock": Color("474b50"), "snow": Color("8d9296")}
	t.build(self, world)
	_plant(t)


## Monte, menos por donde se ve de lejos: al este del camino, todo lo recorrido; al este y al sur del patio, el otro país.
static func _side_at(x: float, z: float) -> float:
	var valley: float = smoothstep(14.5, 18.0, x) * smoothstep(47.0, 40.0, z)
	valley = maxf(valley, smoothstep(18.5, 22.0, x) * smoothstep(233.0, 242.0, z))
	return 1.0 - 2.0 * maxf(valley, smoothstep(274.0, 279.0, z))


func _paint(x: float, z: float) -> Color:
	if terrain.outside(x, z) > 1.5:
		return Color(0.0, 0.45 + 0.35 * sin(x * 0.09 + z * 0.06), 0.0, 0.0)
	var p := Vector2(x, z)
	var way: float = absf(x - 0.7 * sin(z * 0.23)) - 1.5
	way = minf(way, Geometry2D.get_closest_point_to_segment(p, Vector2(-3.0, 125.0), Vector2(-41.0, 126.0)).distance_to(p) + 0.1)
	way = minf(way, Geometry2D.get_closest_point_to_segment(p, Vector2(0.0, 161.0), Vector2(-7.0, 160.0)).distance_to(p) - 0.2)
	way = minf(way, Geometry2D.get_closest_point_to_segment(p, Vector2(1.0, 162.0), Vector2(29.0, 163.0)).distance_to(p) + 0.4)
	way = minf(way, Geometry2D.get_closest_point_to_segment(p, Vector2(29.0, 163.0), Vector2(29.0, 206.0)).distance_to(p) + 0.3)
	way = minf(way, Geometry2D.get_closest_point_to_segment(p, Vector2(0.0, 206.0), Vector2(29.0, 206.0)).distance_to(p) + 0.1)
	var trail: float = 1.0 - smoothstep(0.0, 1.9, way)
	var green: float = 0.4
	var wet: float = 0.0
	if z > 92.0 and z < 151.0:
		green = 1.0
	elif z > 196.0:  # Donde se vive, la hierba no aguanta.
		green = 0.28 + 0.2 * sin(x * 0.7) * sin(z * 0.5)
		trail = maxf(trail, 0.55 * smoothstep(9.0, 5.0, absf(x)))
	if z > 237.0:
		trail = maxf(trail, 0.75 - 0.5 * smoothstep(11.0, 17.0, maxf(absf(x), absf(z - YARD_AT.z))))
	if z < 92.0:  # Las rodadas de los carros: barro.
		wet = 0.75 * smoothstep(0.7, 0.2, absf(absf(x - 0.7 * sin(z * 0.23)) - 0.85))
	return Color(trail, green * smoothstep(0.2, 2.2, way), 0.0, wet)


## Hierba, helechos en el Pinar, y abetos por las laderas.
func _plant(t: Terrain) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	var clumps := FastNoiseLite.new()
	clumps.seed = 12
	clumps.frequency = 0.07
	for i in 11000:
		var x: float = rng.randf_range(-52.0, 32.0)
		var z: float = rng.randf_range(-1.0, 272.0)
		if t.outside(x, z) > 0.8 or z > 197.0 and rng.randf() < 0.7:
			continue
		var here: Color = _paint(x, z)
		if here.r > 0.3 or rng.randf() > here.g:
			continue
		var at := Vector3(x, 0.0, z)
		var patch: float = clumps.get_noise_2d(x, z)
		var yaw: float = rng.randf() * TAU
		var woods: bool = z > 92.0 and z < 150.0
		if woods and patch > 0.08 and rng.randf() < 0.3:
			_plant_one(PlantMesh.Kind.FERN, at, rng.randf_range(0.9, 1.5), StylePalette.MOSS.lerp(Color("5f6b45"), rng.randf()), yaw)
		elif not woods and patch > 0.18 and rng.randf() < 0.22:
			_plant_one(PlantMesh.Kind.HEATHER, at, rng.randf_range(0.8, 1.3), Color("6a5560").lerp(StylePalette.MOSS, rng.randf_range(0.0, 0.5)), yaw)
		else:
			_plant_one(PlantMesh.Kind.TURF, at, rng.randf_range(0.8, 1.35), StylePalette.MOSS.lerp(StylePalette.STRAW, rng.randf_range(0.0, 0.3) if woods else rng.randf_range(0.3, 0.8)), yaw, rng.randf_range(0.7, 1.2))
	var firs: Array = []
	for i in 5200:
		var x: float = rng.randf_range(-150.0, 140.0)
		var z: float = rng.randf_range(-90.0, 340.0)
		var d: float = t.outside(x, z)
		if d < 2.8 or d > 72.0 or rng.randf() < d / 92.0 or _side_at(x, z) < 0.6:
			continue
		if absf(t.height(x + 1.5, z) - t.height(x - 1.5, z)) + absf(t.height(x, z + 1.5) - t.height(x, z - 1.5)) > 4.8:
			continue
		var s: float = rng.randf_range(0.75, 1.4)
		firs.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.95, 1.3), s)), t.spot(x, z)), StylePalette.MOSS.darkened(rng.randf_range(0.1, 0.42))])
	Greenery.pines(self, firs, false)


## Ladera de roca (el borde del mapa) a lo largo de Z o de X.
func _rock_x(x: float, z0: float, z1: float) -> void:
	_cliff_x(x, z0, z1, ROCK_HIGH)


func _rock_z(z: float, x0: float, x1: float) -> void:
	_cliff_z(z, x0, x1, ROCK_HIGH)


## Empalizada de troncos: lo que choca es recto y va a trozos, para seguir la cuesta.
func _fence_x(x: float, z0: float, z1: float, height: float = FENCE) -> void:
	_palisade(Vector3(x, 0.0, z0), Vector3(x, 0.0, z1), height)


func _fence_z(z: float, x0: float, x1: float, height: float = FENCE) -> void:
	_palisade(Vector3(x0, 0.0, z), Vector3(x1, 0.0, z), height)


func _palisade(from: Vector3, to: Vector3, height: float) -> void:
	var run: Vector3 = to - from
	var turn := Basis(Vector3.UP, atan2(-run.z, run.x))
	var parts: int = maxi(ceili(run.length() / PIECE), 1)
	for i in parts:
		var at: Vector3 = from + run * ((i + 0.5) / parts) + Vector3.UP * height * 0.5
		var size := Vector3(run.length() / parts, height, 0.6)
		_occluders.add(at + Vector3.DOWN * 0.3, size - Vector3(0.0, 0.6, 0.2), turn)
		_solid(Transform3D(turn, at), size, &"wood")
	FrontierDressing.palisade(self, from, to, height)


## Empalizada de lado a lado, con una puerta de `gap` metros a cada lado del camino y su dintel.
func _fence_gate(z: float, half: float, gap: float, height: float = FENCE) -> void:
	_fence_z(z, -half, -gap, height)
	_fence_z(z, gap, half, height)
	for side: float in [-1.0, 1.0]:
		_solid(Transform3D(Basis(), Vector3(side * gap, height * 0.5 + 0.5, z)), Vector3(0.7, height + 1.0, 0.8), &"wood")
	FrontierDressing.gate(self, z, gap, height)


# --- A. El Camino de los Carros ------------------------------------------------------

func _build_road() -> void:
	_rock_x(-14.6, -1.0, 40.0)
	_parapet(Vector3(14.6, 0.0, -1.0), Vector3(14.6, 0.0, 41.0))
	_rock_z(-1.4, -15.0, 15.0)
	for side: float in [-1.0, 1.0]:  # La garganta por la que se entra al alto.
		_rock_z(40.6, side * 4.4, side * 15.0)
		_rock_x(side * 4.6, 40.0, 53.0)
	FrontierDressing.road(self)
	_campfire(Vector3(-7.0, 0.0, 10.0), "El Camino de los Carros", &"story_camp_carts")
	var dov := StandingDov.new()
	dov.name = "RoadDov"
	dov.event = &"front_orders"
	dov.gone_if = StoryMarks.DOV_TRUTH
	dov.position = Vector3(4.6, 0.0, 22.0)
	dov.rotation.y = PI * 0.25
	_put(dov)
	var road := FrontierRoad.new()
	road.name = "FrontierRoad"
	add_child(road)
	_zone(&"story_frontier", Vector3(0.0, 0.0, 14.0), Vector3(27.0, 4.0, 4.0), 4)
	_cache(&"frontier_road", Vector3(-12.0, 0.0, 36.0), 250)
	var back := TravelPoint.new()
	back.name = "ToRiverCity"
	back.action_text = "Volver a la Ciudad del Río"
	back.to_level = &"river_city"
	back.arrival = Relief.arrival(&"river_city", RiverCityLayout.YARD_AT + Vector3(0.0, 0.0, RiverCityLayout.YARD_HALF - 3.0))
	back.arrival_facing = 0.0
	back.position = Vector3(0.0, 0.0, 0.4)
	_put(back)


## Los hombres de Aren: dan el alto y dejan pasar a quien baja la espada (Truce).
func _cordon(enemy: Enemy) -> void:
	enemy.cordon = true
	enemy.warns_first = true
	enemy.voice = &"guard"
	enemy.died.connect(func() -> void: Story.mark_heard(StoryMarks.CORDON_FOUGHT))  # Aren lo sabrá.
	if enemy.post_leash <= 0.0:
		enemy.post_leash = 15.0


# --- B. El Primer Alto ------------------------------------------------------------------

func _build_halt() -> void:
	_rock_x(-20.6, 52.0, 92.0)
	_rock_x(20.6, 52.0, 92.0)
	_rock_z(52.4, -21.0, -4.0)
	_rock_z(52.4, 4.0, 21.0)
	_fence_gate(74.0, 20.0, 3.0)
	for at: Vector3 in [Vector3(-9.0, 0.0, 62.0), Vector3(10.0, 0.0, 66.0), Vector3(-12.0, 0.0, 82.0), Vector3(12.0, 0.0, 84.0)]:  # Parapetos.
		_barricade(at)
	FrontierDressing.cook_fire(self, Vector3(-9.5, 0.0, 87.0))
	var first := _enemy(VETERAN, Vector3(0.0, 0.0, 68.0), 0.0, _cordon)
	var allowed_a := _enemy(VETERAN, Vector3(3.0, 0.0, 81.0), 0.0, _cordon)
	var allowed_b := _enemy(SPEARMAN, Vector3(-3.0, 0.0, 82.0), 0.0, _cordon)
	_chat(&"allowed", allowed_a, allowed_b)
	allowed_b.body.wear_ribbon()  # Una cinta azul, como la de Kael. No dice nada.
	_path_talk(&"ribbon", Vector3(-3.0, 0.0, 83.0), 5.0)
	var archer := _enemy(ARCHER, Vector3(9.0, 0.0, 88.0), 0.0, _cordon)
	var halt: Array[Enemy] = [first, allowed_a, allowed_b, archer]
	for guard in halt:  # El último en caer pide una cosa.
		guard.died.connect(func() -> void:
			if halt.all(func(e: Enemy) -> bool: return e.is_dead()):
				guard.death_line = &"last_down")
	_zone(&"story_frontier_halt", Vector3(0.0, 0.0, 77.0), Vector3(12.0, 4.0, 2.0))


# --- C. El Pinar ----------------------------------------------------------------------------

func _build_pinewood() -> void:
	_rock_z(92.0, -27.0, -20.0)
	_rock_z(92.0, 20.0, 27.0)
	_rock_x(26.6, 92.0, 150.0)
	_rock_x(-26.6, 92.0, 114.0)
	_rock_x(-26.6, 138.0, 197.0)
	_rock_x(-52.6, 113.0, 139.0)
	_rock_z(113.4, -53.0, -26.0)
	_rock_z(138.6, -53.0, -26.0)
	_plant_pines()
	var kitchen_a := _enemy(BANDIT, Vector3(1.6, 0.0, 121.0), 0.0, _looter)
	var kitchen_b := _enemy(BANDIT, Vector3(-1.4, 0.0, 122.5), 0.0, _looter)
	_chat(&"kitchen", kitchen_a, kitchen_b)
	_enemy(BANDIT, Vector3(-36.0, 0.0, 127.0), 90.0, _looter)
	var register := CapitalRegister.new()
	register.name = "CapitalRegister"
	register.position = REGISTER_AT
	_put(register)
	PassDressing.crate(self, REGISTER_AT + Vector3(3.2, 0.0, 2.2), 0.5, 0.7)
	PassDressing.crate(self, REGISTER_AT + Vector3(1.8, 0.0, -2.8), 1.1, 0.6)
	_cache(&"frontier_pines", Vector3(24.0, 0.0, 134.0), 250)


func _looter(enemy: Enemy) -> void:
	enemy.display_name = "Saqueador"
	enemy.starts_unaware = true


## Los pinos entre los que se anda: los del plano y otros por los bordes. El tronco choca; la copa empieza por encima de Kael.
func _plant_pines() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 71
	var spots: Array[Vector2] = []
	spots.assign(PINES)
	for i in 700:
		var at := Vector2(rng.randf_range(-51.0, 25.0), rng.randf_range(94.0, 148.0))
		if absf(at.x) < 11.0 or absf(at.y - 125.7) < 4.0 or terrain_room(at) or at.distance_to(Vector2(24.0, 134.0)) < 4.0 or at.distance_to(Vector2(REGISTER_AT.x, REGISTER_AT.z)) < 7.0:
			continue
		if spots.all(func(other: Vector2) -> bool: return other.distance_to(at) > 4.6):
			spots.append(at)
	var crowns: Array = []
	for spot in spots:
		var s: float = rng.randf_range(1.35, 1.9)
		var at := Vector3(spot.x, 0.0, spot.y)
		_cylinder(at + Vector3.UP * 3.0, 0.32, 6.4, WOOD.darkened(0.4))
		crowns.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(1.0, 1.25), s)), relief.place(at) + Vector3.UP * 1.9), StylePalette.MOSS.darkened(rng.randf_range(0.12, 0.4))])
	Greenery.pines(self, crowns, false)


## ¿Cae fuera del Pinar y de su claro?
static func terrain_room(at: Vector2) -> bool:
	return at.x < -25.0 and (at.y < 116.0 or at.y > 136.0)


# --- La última fogata, y D. la Puerta del Fuerte ---------------------------------------------------

func _build_field() -> void:
	_campfire(LAST_FIRE, "La última fogata", &"story_camp_last")
	_zone(&"story_frontier_song", Vector3(-5.0, 0.0, 160.0), Vector3(14.0, 4.0, 10.0))
	_zone(&"story_aren_before", Vector3(0.0, 0.0, 239.0), Vector3(10.0, 4.0, 2.0))
	_fence_gate(196.0, 27.0, 3.4, FENCE + 1.4)
	for side: float in [-1.0, 1.0]:  # Las dos torres de la puerta.
		_solid(Transform3D(Basis(), Vector3(side * 6.4, 4.2, 197.4)), Vector3(4.0, 8.4, 3.4), &"wood")
		_occluders.add(Vector3(side * 6.4, 3.0, 197.4), Vector3(3.4, 6.0, 2.8), Basis())
		FrontierDressing.tower(self, Vector3(side * 6.4, 0.0, 197.4))
	for at: Vector3 in [Vector3(-12.0, 0.0, 180.0), Vector3(11.0, 0.0, 178.0), Vector3(-7.0, 0.0, 186.0)]:
		_barricade(at)
	var soup_a := _enemy(VETERAN, Vector3(-3.0, 0.0, 187.0), 0.0, _cordon)
	var soup_b := _enemy(VETERAN, Vector3(3.0, 0.0, 187.0), 0.0, _cordon)
	_chat(&"soup", soup_a, soup_b)
	_enemy(CORNETA, Vector3(-8.0, 0.0, 191.0), 0.0, _cordon)
	_enemy(ARCHER, Vector3(9.0, 0.0, 191.0), 0.0, _cordon)
	# El callejón del atajo, por fuera de la empalizada: sale junto al campo de la fogata.
	_rock_z(149.6, 26.0, 33.0)
	_rock_x(32.6, 150.0, 212.0)
	_fence_x(26.0, 150.0, 158.0)
	_fence_x(26.0, 166.0, 196.0)
	_rock_z(211.6, 22.0, 33.0)


# --- E. El Abrigo ------------------------------------------------------------------------------------

func _build_shelter() -> void:
	_fence_x(-22.3, 196.0, 237.0)
	_fence_x(22.2, 196.0, SHORTCUT_AT.z - 1.8)
	_fence_x(22.2, SHORTCUT_AT.z + 1.8, 237.0)
	_box(SHORTCUT_AT + Vector3.UP * 3.9, Vector3(0.6, 1.6, 3.6), TIMBER.darkened(0.3))
	for at: Array in [  # Abiertas hacia la mesa.
		[Vector3(-13.0, 0.0, 206.0), -PI * 0.5], [Vector3(-13.0, 0.0, 216.0), -PI * 0.5], [Vector3(-13.0, 0.0, 226.0), -PI * 0.5],
		[Vector3(14.0, 0.0, 217.0), PI * 0.5], [Vector3(14.0, 0.0, 227.0), PI * 0.5],
	]:
		_tent(at[0], at[1])
	var folk := ShelterFolk.new()
	folk.name = "ShelterFolk"
	add_child(folk)
	var seat := SoupSeat.new()
	seat.name = "SoupSeat"
	seat.position = Vector3(5.2, 0.0, 207.6)
	seat.girl = folk.people.filter(func(v: Villager) -> bool: return v.event == &"shelter_girl")[0]
	_put(seat)
	var lights := ShelterLights.new()
	lights.name = "ShelterLights"
	add_child(lights)
	var song := Lullaby.new()
	song.name = "Lullaby"
	song.position = Vector3(-13.0, 1.4, 206.0)
	_put(song)
	FrontierDressing.shelter(self)
	_zone(&"story_frontier_shelter", Vector3(0.0, 0.0, 204.0), Vector3(12.0, 4.0, 3.0))
	var gate := LatchedGate.new()
	gate.name = "ShortcutGate"
	gate.gate_id = &"frontier_shortcut"
	gate.passage = true
	gate.needs_frank = false
	gate.position = SHORTCUT_AT
	gate.rotation.y = PI * 0.5  # Se abre desde dentro (oeste).
	_put(gate)


## Tienda larga, abierta por delante (hacia −Z girada `yaw`): se puede entrar, y de noche brilla por dentro.
func _tent(at: Vector3, yaw: float) -> void:
	var turn := Basis(Vector3.UP, yaw)
	for side: float in [-1.0, 1.0]:
		_solid(Transform3D(turn * Basis(Vector3.BACK, side * 0.72), at + turn * Vector3(side * 1.55, 1.55, 0.0)), Vector3(0.12, 4.1, 6.4), &"wood")
	_solid(Transform3D(turn, at + turn * Vector3(0.0, 1.0, 3.1)), Vector3(4.4, 2.0, 0.12), &"wood")
	var tent := LitTent.new()
	tent.position = at
	tent.rotation.y = yaw
	_put(tent)


## Parapeto de troncos: sirve para cubrirse de las flechas.
func _barricade(at: Vector3) -> void:
	_solid(Transform3D(Basis(), at + Vector3.UP * 0.6), Vector3(4.0, 1.2, 0.8), &"wood")
	FrontierDressing.barricade(self, at)


# --- F. El Patio de Aren -------------------------------------------------------------------------------

func _build_yard() -> void:
	var north: float = YARD_AT.z - YARD_HALF
	var south: float = YARD_AT.z + YARD_HALF
	_fence_gate(north, 22.5, 2.6, FENCE + 1.0)
	_fence_x(-YARD_HALF - 0.3, north, south, FENCE + 1.0)
	_parapet(Vector3(YARD_HALF + 0.4, 0.0, north), Vector3(YARD_HALF + 0.4, 0.0, south))  # Por ahí amanece.
	_fence_z(south + 0.3, -YARD_HALF - 0.6, -2.7, FENCE + 1.0)
	_fence_z(south + 0.3, 2.7, YARD_HALF + 0.6, FENCE + 1.0)
	var yard := ArenYard.new()
	yard.name = "ArenYard"
	yard.position = YARD_AT
	_put(yard)
	# Detrás de Aren, la puerta de la frontera: es lo que guarda. Está cerrada.
	FrontierDressing.yard(self, YARD_AT, YARD_HALF)


# --- Aire ---------------------------------------------------------------------------------------------

func _build_air() -> void:
	var mood := ZoneMood.new()
	mood.name = "ZoneMood"
	mood.finder = _mood_now
	add_child(mood)
	mood.mountains = MountainRing.new()
	mood.mountains.position = Vector3(0.0, -22.0, 136.0)
	mood.mountains.tall = 0.6
	mood.mountains.shape_seed = 21
	add_child(mood.mountains)
	var air := ZoneAir.new()
	air.name = "ZoneAir"
	air.zones = [&"frontera", &"alto", &"pinar", &"vela", &"abrigo", &"patio"]
	air.mood = mood
	add_child(air)
	var ambience := Ambience.new()
	ambience.name = "Ambience"
	ambience.fortress_above = false
	ambience.explore_track = "frontier_explore.wav"
	for at: Vector3 in [Vector3(-13.0, 1.4, 206.0), Vector3(-13.0, 1.4, 226.0), Vector3(14.0, 1.4, 217.0)]:
		ambience.murmur_points.append(relief.place(at))
	add_child(ambience)


## Una sola noche (docs/22 §2): cada tramo tiene su hora, y la hora solo pasa al avanzar.
static func mood_at(at: Vector3) -> StringName:
	if at.z < 52.0:
		return &"frontera"
	if at.z < 92.0:
		return &"alto"
	if at.z < 149.0:
		return &"pinar"
	if at.z < 198.0:
		return &"vela"
	return &"abrigo" if at.z < 236.0 else &"patio"


## Y en el patio, cuando Aren suelta el escudo, sale el sol.
func _mood_now(at: Vector3) -> StringName:
	var zone: StringName = mood_at(at)
	if zone == &"patio":
		var yard := find_child("ArenYard", false, false) as ArenYard
		if yard and yard.is_dawn():
			return &"amanecer"
	return zone
