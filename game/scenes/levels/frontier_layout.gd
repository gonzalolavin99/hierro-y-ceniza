class_name FrontierLayout
extends LevelLayout
## La Frontera (Acto IV, docs/20_PLAN_LA_FRONTERA.md), en bloques. De norte a sur (sur = +Z): A. el Camino de los Carros
## (fogata 1) → B. el Primer Alto → C. el Pinar, con el carro volcado apartado → la última fogata (2), a la vista del fuerte →
## D. la Puerta del Fuerte → E. el Abrigo, donde nadie pelea, con el atajo que vuelve a la fogata → F. el Patio de Aren.

const ROAD_Y: float = 4.0
const START: Vector3 = Vector3(0.0, ROAD_Y, 4.0)
const START_FACING: float = 180.0
const LAST_FIRE: Vector3 = Vector3(-9.0, 0.0, 160.0)
const REGISTER_AT: Vector3 = Vector3(-44.0, 0.0, 126.0)
const SHELTER_AT: Vector3 = Vector3(0.0, 0.0, 216.0)
const SHORTCUT_AT: Vector3 = Vector3(22.2, 0.0, 206.0)
const YARD_AT: Vector3 = Vector3(0.0, 0.0, 255.0)
const YARD_HALF: float = 18.0
const DEEP: float = -3.0
const FENCE: float = 4.6
const ROCK_HIGH: float = 8.0
const TIMBER := StylePalette.WOOD
const TENT := StylePalette.BONE
const LANTERNS: PackedVector3Array = [
	Vector3(-3.0, ROAD_Y, 20.0), Vector3(3.0, ROAD_Y, 37.0), Vector3(-3.2, 0.0, 56.0), Vector3(3.2, 0.0, 72.0), Vector3(-3.2, 0.0, 88.0),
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
	_start_world()
	_build_road()
	_build_halt()
	_build_pinewood()
	_build_field()
	_build_shelter()
	_build_yard()
	add_child(Truce.new())
	for part: Array in [
		[Vector3(0.0, ROAD_Y, 1.0), Vector3(0.0, ROAD_Y, 40.0)], [Vector3(0.0, 0.0, 53.0), Vector3(0.0, 0.0, 236.0)],
	]:
		_strip(part[0], part[1], 3.4, PATH)
	for at in LANTERNS:
		_lantern(at)
	_path_talk(&"carts", Vector3(0.0, 0.0, 58.0))
	_finish_world()
	_build_air()


## Terreno macizo hasta `top`.
func _land(x0: float, x1: float, z0: float, z1: float, top: float, color: Color = DIRT) -> void:
	_box(Vector3((x0 + x1) * 0.5, (top + DEEP) * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, top - DEEP, z1 - z0), color)


## Ladera de roca (el borde del mapa) a lo largo de Z o de X.
func _rock_x(x: float, z0: float, z1: float, y: float = 0.0) -> void:
	_box(Vector3(x, y + ROCK_HIGH * 0.5, (z0 + z1) * 0.5), Vector3(1.6, ROCK_HIGH, z1 - z0), CLIFF)


func _rock_z(z: float, x0: float, x1: float, y: float = 0.0) -> void:
	_box(Vector3((x0 + x1) * 0.5, y + ROCK_HIGH * 0.5, z), Vector3(x1 - x0, ROCK_HIGH, 1.6), CLIFF)


## Empalizada de troncos.
func _fence_x(x: float, z0: float, z1: float, height: float = FENCE) -> void:
	_box(Vector3(x, height * 0.5, (z0 + z1) * 0.5), Vector3(0.6, height, z1 - z0), TIMBER)


func _fence_z(z: float, x0: float, x1: float, height: float = FENCE) -> void:
	_box(Vector3((x0 + x1) * 0.5, height * 0.5, z), Vector3(x1 - x0, height, 0.6), TIMBER)


## Empalizada de lado a lado, con una puerta de `gap` metros a cada lado del camino y su dintel.
func _fence_gate(z: float, half: float, gap: float, height: float = FENCE) -> void:
	_fence_z(z, -half, -gap, height)
	_fence_z(z, gap, half, height)
	for side: float in [-1.0, 1.0]:
		_box(Vector3(side * gap, height * 0.5 + 0.5, z), Vector3(0.7, height + 1.0, 0.8), TIMBER.darkened(0.2))
	_box(Vector3(0.0, height + 0.8, z), Vector3(gap * 2.0 + 1.0, 0.5, 0.7), TIMBER.darkened(0.2), false)


# --- A. El Camino de los Carros ------------------------------------------------------

func _build_road() -> void:
	var y: float = ROAD_Y
	_land(-14.0, 14.0, -1.0, 40.0, y)
	_rock_x(-14.6, -1.0, 53.0, y - 2.0)
	_rock_x(14.6, -1.0, 53.0, y - 2.0)
	_rock_z(-1.2, -15.0, 15.0, y)
	_land(-14.0, -4.0, 40.0, 53.0, y)
	_land(4.0, 14.0, 40.0, 53.0, y)
	for side: float in [-1.0, 1.0]:  # Que nadie se tire de la cuesta.
		_box(Vector3(side * 9.5, y + 1.6, 40.6), Vector3(11.0, 3.2, 1.2), CLIFF)
	_land(-4.0, 4.0, 40.0, 53.0, DEEP + 0.5)
	_ramp(Vector3(0.0, 0.0, 53.0), Vector3(0.0, y, 40.0), 8.0, PATH.darkened(0.15))
	# Los carros del Regente, en fila: esperan a que alguien abra.
	for i in 5:
		PassDressing.cart(self, Vector3(8.2, y, 9.0 + i * 5.6), 0.08 * (i % 3 - 1))
		PassDressing.crate(self, Vector3(5.9, y, 10.4 + i * 5.6), 0.4 * i, 0.7)
	_campfire(Vector3(-7.0, y, 10.0), "El Camino de los Carros", &"story_camp_carts")
	var dov := StandingDov.new()
	dov.name = "RoadDov"
	dov.event = &"front_orders"
	dov.gone_if = StoryMarks.DOV_TRUTH
	dov.position = Vector3(4.6, y, 22.0)
	dov.rotation.y = PI * 0.25
	add_child(dov)
	_zone(&"story_frontier", Vector3(0.0, y, 14.0), Vector3(27.0, 4.0, 4.0), 4)
	_cache(&"frontier_road", Vector3(-12.0, y, 36.0), 250)
	var back := TravelPoint.new()
	back.name = "ToRiverCity"
	back.action_text = "Volver a la Ciudad del Río"
	back.to_level = &"river_city"
	back.arrival = Relief.arrival(&"river_city", RiverCityLayout.YARD_AT + Vector3(0.0, 0.0, RiverCityLayout.YARD_HALF - 3.0))
	back.arrival_facing = 0.0
	back.position = Vector3(0.0, y, 0.4)
	add_child(back)


## Los hombres de Aren: dan el alto y dejan pasar a quien baja la espada (Truce).
func _cordon(enemy: Enemy) -> void:
	enemy.cordon = true
	enemy.warns_first = true
	enemy.voice = &"guard"
	if enemy.post_leash <= 0.0:
		enemy.post_leash = 15.0


# --- B. El Primer Alto ------------------------------------------------------------------

func _build_halt() -> void:
	_land(-20.0, 20.0, 53.0, 92.0, 0.0)
	_rock_x(-20.6, 52.0, 92.0)
	_rock_x(20.6, 52.0, 92.0)
	_rock_z(52.4, -21.0, -4.0)
	_rock_z(52.4, 4.0, 21.0)
	_fence_gate(74.0, 20.0, 3.0)
	for at: Vector3 in [Vector3(-9.0, 0.0, 62.0), Vector3(10.0, 0.0, 66.0), Vector3(-12.0, 0.0, 82.0), Vector3(12.0, 0.0, 84.0)]:  # Parapetos.
		_box(at + Vector3.UP * 0.6, Vector3(4.0, 1.2, 0.8), TIMBER)
	_enemy(VETERAN, Vector3(0.0, 0.0, 68.0), 0.0, _cordon)
	var allowed_a := _enemy(VETERAN, Vector3(3.0, 0.0, 81.0), 0.0, _cordon)
	var allowed_b := _enemy(SPEARMAN, Vector3(-3.0, 0.0, 82.0), 0.0, _cordon)
	_chat(&"allowed", allowed_a, allowed_b)
	_enemy(ARCHER, Vector3(9.0, 0.0, 88.0), 0.0, _cordon)
	_zone(&"story_frontier_halt", Vector3(0.0, 0.0, 77.0), Vector3(12.0, 4.0, 2.0))


# --- C. El Pinar ----------------------------------------------------------------------------

func _build_pinewood() -> void:
	_land(-26.0, 26.0, 92.0, 150.0, 0.0, FOREST)
	_rock_z(92.0, -27.0, -20.0)
	_rock_z(92.0, 20.0, 27.0)
	_rock_x(26.6, 92.0, 150.0)
	_rock_x(-26.6, 92.0, 114.0)
	_rock_x(-26.6, 138.0, 197.0)
	_land(-52.0, -26.0, 114.0, 138.0, 0.0, FOREST)  # El claro del carro volcado.
	_rock_x(-52.6, 113.0, 139.0)
	_rock_z(113.4, -53.0, -26.0)
	_rock_z(138.6, -53.0, -26.0)
	for at in PINES:
		_pine(Vector3(at.x, 0.0, at.y))
	_enemy(BANDIT, Vector3(2.0, 0.0, 108.0), 0.0, _looter)
	_enemy(BANDIT, Vector3(-4.0, 0.0, 126.0), 0.0, _looter)
	_enemy(BANDIT, Vector3(-36.0, 0.0, 127.0), 90.0, _looter)
	_strip(Vector3(-3.0, 0.0, 125.0), Vector3(REGISTER_AT.x + 4.0, 0.0, 126.0), 1.6, DIRT.darkened(0.1))
	var register := CapitalRegister.new()
	register.name = "CapitalRegister"
	register.position = REGISTER_AT
	add_child(register)
	PassDressing.crate(self, REGISTER_AT + Vector3(3.2, 0.0, 2.2), 0.5, 0.7)
	PassDressing.crate(self, REGISTER_AT + Vector3(1.8, 0.0, -2.8), 1.1, 0.6)
	_cache(&"frontier_pines", Vector3(24.0, 0.0, 134.0), 250)


func _looter(enemy: Enemy) -> void:
	enemy.display_name = "Saqueador"


func _pine(at: Vector3) -> void:
	_cylinder(at + Vector3.UP * 3.0, 0.32, 6.0, WOOD.darkened(0.15))
	_ring(at + Vector3.UP * 6.4, 1.7, 2.6, FOREST.darkened(0.15))
	_ring(at + Vector3.UP * 8.4, 1.0, 2.2, FOREST.darkened(0.05))


# --- La última fogata, y D. la Puerta del Fuerte ---------------------------------------------------

func _build_field() -> void:
	_land(-26.0, 32.0, 150.0, 196.0, 0.0)
	_campfire(LAST_FIRE, "La última fogata", &"story_camp_last")
	_zone(&"story_aren_before", Vector3(0.0, 0.0, 239.0), Vector3(10.0, 4.0, 2.0))
	_fence_gate(196.0, 27.0, 3.4, FENCE + 1.4)
	for side: float in [-1.0, 1.0]:  # Las dos torres de la puerta.
		_box(Vector3(side * 6.4, 4.2, 197.4), Vector3(4.0, 8.4, 3.4), TIMBER.darkened(0.12))
	for at: Vector3 in [Vector3(-12.0, 0.0, 180.0), Vector3(11.0, 0.0, 178.0), Vector3(-7.0, 0.0, 186.0)]:
		_box(at + Vector3.UP * 0.6, Vector3(4.0, 1.2, 0.8), TIMBER)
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
	_land(22.0, 32.0, 196.0, 212.0, 0.0)
	_rock_z(211.6, 22.0, 33.0)


# --- E. El Abrigo ------------------------------------------------------------------------------------

func _build_shelter() -> void:
	_land(-22.0, 22.0, 196.0, 237.0, 0.0)
	_fence_x(-22.3, 196.0, 237.0)
	_fence_x(22.2, 196.0, SHORTCUT_AT.z - 1.8)
	_fence_x(22.2, SHORTCUT_AT.z + 1.8, 237.0)
	_box(SHORTCUT_AT + Vector3.UP * 3.9, Vector3(0.6, 1.6, 3.6), TIMBER)
	for at: Array in [
		[Vector3(-13.0, 0.0, 206.0), PI * 0.5], [Vector3(-13.0, 0.0, 216.0), PI * 0.5], [Vector3(-13.0, 0.0, 226.0), PI * 0.5],
		[Vector3(14.0, 0.0, 217.0), -PI * 0.5], [Vector3(14.0, 0.0, 227.0), -PI * 0.5],
	]:
		_tent(at[0], at[1])
	_box(Vector3(6.0, 0.4, 209.0), Vector3(2.8, 0.8, 1.2), TIMBER)  # La mesa del caldo.
	_cylinder(Vector3(6.0, 1.05, 209.0), 0.4, 0.5, StylePalette.SLATE_DARK)
	var folk := ShelterFolk.new()
	folk.name = "ShelterFolk"
	add_child(folk)
	for i in 4:  # Las mantas lavadas, al sol.
		_box(Vector3(-4.2 - i * 2.0, 1.0, 231.6), Vector3(0.1, 2.0, 0.1), TIMBER, false)
		if i < 3:
			_batch.cloth(Vector3(-5.2 - i * 2.0, 1.95, 231.6), Vector2(1.6, 1.3), [StylePalette.BONE, StylePalette.STRAW, StylePalette.STEEL][i], Basis(), 0.1)
	_box(Vector3(-7.2, 1.95, 231.6), Vector3(6.2, 0.04, 0.04), StylePalette.STRAW, false)
	_zone(&"story_frontier_shelter", Vector3(0.0, 0.0, 204.0), Vector3(12.0, 4.0, 3.0))
	var gate := LatchedGate.new()
	gate.name = "ShortcutGate"
	gate.gate_id = &"frontier_shortcut"
	gate.passage = true
	gate.needs_frank = false
	gate.position = SHORTCUT_AT
	gate.rotation.y = PI * 0.5  # Se abre desde dentro (oeste).
	add_child(gate)


## Tienda larga, abierta por delante (hacia −Z girada `yaw`): se puede entrar.
func _tent(at: Vector3, yaw: float) -> void:
	var turn := Basis(Vector3.UP, yaw)
	for side: float in [-1.0, 1.0]:
		var slope := turn * Basis(Vector3.BACK, side * 0.72)
		_box(at + turn * Vector3(side * 1.55, 1.55, 0.0), Vector3(0.12, 4.1, 6.4), TENT, true, slope)
	_box(at + turn * Vector3(0.0, 1.0, 3.1), Vector3(4.4, 2.0, 0.12), TENT, true, turn)
	_box(at + turn * Vector3(0.0, 3.0, 0.0), Vector3(0.16, 0.16, 6.6), TIMBER, false, turn)


# --- F. El Patio de Aren -------------------------------------------------------------------------------

func _build_yard() -> void:
	var north: float = YARD_AT.z - YARD_HALF
	var south: float = YARD_AT.z + YARD_HALF
	_land(-YARD_HALF, YARD_HALF, north, south, 0.0, PATH)
	_fence_gate(north, 22.5, 2.6, FENCE + 1.0)
	_fence_x(-YARD_HALF - 0.3, north, south, FENCE + 1.0)
	_fence_x(YARD_HALF + 0.3, north, south, FENCE + 1.0)
	_fence_z(south + 0.3, -YARD_HALF - 0.6, YARD_HALF + 0.6, FENCE + 1.0)
	var yard := ArenYard.new()
	yard.name = "ArenYard"
	yard.position = YARD_AT
	add_child(yard)
	# Detrás de Aren, la puerta de la frontera: es lo que guarda. Está cerrada.
	_box(YARD_AT + Vector3(0.0, 2.2, YARD_HALF - 0.1), Vector3(5.0, 4.4, 0.4), TIMBER.darkened(0.3))
	_box(YARD_AT + Vector3(0.0, 2.2, YARD_HALF - 0.4), Vector3(5.6, 0.4, 0.3), StylePalette.SLATE_DARK, false)


# --- Aire ---------------------------------------------------------------------------------------------

func _build_air() -> void:
	var mood := ZoneMood.new()
	mood.name = "ZoneMood"
	mood.finder = mood_at
	add_child(mood)
	mood.mountains = MountainRing.new()
	mood.mountains.position = Vector3(0.0, -8.0, 136.0)
	mood.mountains.tall = 0.45  # La frontera es llanura: las montañas quedan atrás.
	add_child(mood.mountains)
	var air := ZoneAir.new()
	air.name = "ZoneAir"
	air.zones = [&"frontera", &"abrigo"]
	air.mood = mood
	add_child(air)
	var ambience := Ambience.new()
	ambience.name = "Ambience"
	ambience.fortress_above = false
	ambience.explore_track = "frontier_explore.wav"
	ambience.murmur_points = PackedVector3Array([Vector3(-13.0, 1.4, 206.0), Vector3(-13.0, 1.4, 226.0), Vector3(14.0, 1.4, 217.0)])
	add_child(ambience)


static func mood_at(at: Vector3) -> StringName:
	return &"abrigo" if at.z > 197.0 else &"frontera"
