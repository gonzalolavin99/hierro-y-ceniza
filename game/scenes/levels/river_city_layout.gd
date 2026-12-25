class_name RiverCityLayout
extends LevelLayout
## La Ciudad del Río (Acto III, docs/19_PLAN_CIUDAD_DEL_RIO.md); lo que solo se ve está en RiverDressing. Baja con el río, de norte a sur
## (sur = +Z): A. el Acueducto (fogata 1) → B. los Molinos → C. la Plaza de los Pozos (fogata 2) → D. los Talleres, con la
## oficina de Orme apartada → E. la Coronación de la presa, con el atajo que baja a la plaza → F. el Patio de la Máquina.
## Los canales (Canal) tienen una rampa a cada lado: vacíos se cruzan por el fondo; los mueven sus ruedas. El río de fuera mata (FallZone).

const START: Vector3 = Vector3(0.0, 6.0, 4.0)
const START_FACING: float = 180.0
## Alturas de cada zona.
const AQUEDUCT_Y: float = 6.0
const MILLS_Y: float = 3.0
const TOWN_Y: float = 0.0
const DAM_Y: float = 4.0
## Hondura de un canal, y lo que mide de orilla a orilla (la rampa, el fondo y la otra rampa).
const CANAL_DEEP: float = 2.4
const CANAL_WIDE: float = 11.0
const CANAL_SLOPE: float = 4.0
## Dónde empieza cada canal que cruza el camino (z), y el de la oficina (x).
const CANAL_1_Z: float = 20.0
const CANAL_2_Z: float = 60.0
const CANAL_3_X: float = -33.0
const DEEP: float = -20.0
const RIVER_Y: float = -8.0
const PLAZA_FIRE: Vector3 = Vector3(-8.0, TOWN_Y, 108.0)
const OFFICE_AT: Vector3 = Vector3(-39.0, TOWN_Y, 168.0)
## La carta, en el borde de la mesa (respecto a la oficina).
const LETTER_AT: Vector3 = Vector3(-2.3, 0.9, 0.0)
const SHORTCUT_AT: Vector3 = Vector3(5.2, DAM_Y, 202.5)
const YARD_AT: Vector3 = Vector3(0.0, DAM_Y, 256.0)
const YARD_HALF: float = 20.0
const WALL: float = 5.0

const PAVING := Color("625e55")
const CANAL_BED := StylePalette.SLATE
## El color de cada canal: el mismo en sus postes y en sus ruedas.
const MARK_1 := Color("c29a4e")
const MARK_2 := Color("7d9160")
const MARK_3 := StylePalette.BONE
const LANTERNS: PackedVector3Array = [
	Vector3(-3.0, AQUEDUCT_Y, 18.5), Vector3(3.0, AQUEDUCT_Y, 18.5), Vector3(-3.4, AQUEDUCT_Y, 32.6), Vector3(3.4, AQUEDUCT_Y, 32.6),
	Vector3(-3.0, MILLS_Y, 58.5), Vector3(3.0, MILLS_Y, 58.5), Vector3(-3.4, MILLS_Y, 86.0), Vector3(3.4, MILLS_Y, 86.0),
	Vector3(-3.4, TOWN_Y, 134.5), Vector3(3.4, TOWN_Y, 134.5), Vector3(-3.4, TOWN_Y, 184.5), Vector3(3.4, TOWN_Y, 184.5),
	Vector3(-3.0, DAM_Y, 234.0), Vector3(3.0, DAM_Y, 234.0), OFFICE_AT + Vector3(-3.0, 0.0, 2.6),
]
const HOUSES: Array = [[Vector3(-19.0, TOWN_Y, 106.0), 0.05], [Vector3(19.0, TOWN_Y, 107.0), -0.06], [Vector3(-19.0, TOWN_Y, 126.0), -0.04], [Vector3(18.0, TOWN_Y, 121.0), 0.08]]
## Los pozos de la plaza: sitio y si está tapiado.
const WELLS: Array = [[Vector3(4.5, TOWN_Y, 112.0), false], [Vector3(-5.5, TOWN_Y, 121.0), true], [Vector3(7.0, TOWN_Y, 126.0), true]]


func _ready() -> void:
	_start_world()
	_box(Vector3(0.0, RIVER_Y - 0.5, 138.0), Vector3(420.0, 1.0, 460.0), StylePalette.SLATE)
	var fall := FallZone.new()
	fall.size = Vector3(420.0, 3.0, 460.0)
	fall.position = Vector3(0.0, RIVER_Y + 1.5, 138.0)
	add_child(fall)
	_build_aqueduct()
	_build_mills()
	_build_plaza()
	_build_workshops()
	_build_dam()
	_build_yard()
	RiverDressing.skyline(self)
	_build_streets()
	for at in LANTERNS:
		_lantern(at)
	_finish_world()
	_build_air()


## La calle mayor cruza la ciudad de punta a punta; los canales la cortan.
func _build_streets() -> void:
	for part: Array in [
		[Vector3(0.0, AQUEDUCT_Y, 1.0), Vector3(0.0, AQUEDUCT_Y, CANAL_1_Z)], [Vector3(0.0, AQUEDUCT_Y, CANAL_1_Z + CANAL_WIDE), Vector3(0.0, AQUEDUCT_Y, 36.0)],
		[Vector3(0.0, AQUEDUCT_Y, 36.0), Vector3(0.0, MILLS_Y, 47.0)], [Vector3(0.0, MILLS_Y, 47.0), Vector3(0.0, MILLS_Y, CANAL_2_Z)],
		[Vector3(0.0, MILLS_Y, CANAL_2_Z + CANAL_WIDE), Vector3(0.0, MILLS_Y, 90.0)], [Vector3(0.0, MILLS_Y, 90.0), Vector3(0.0, TOWN_Y, 100.0)],
		[Vector3(0.0, TOWN_Y, 100.0), Vector3(0.0, TOWN_Y, 187.0)], [Vector3(0.0, TOWN_Y, 187.0), Vector3(0.0, DAM_Y, 199.0)],
		[Vector3(0.0, DAM_Y, 199.0), Vector3(0.0, DAM_Y, YARD_AT.z - YARD_HALF)],
	]:
		RiverDressing.street(self, part[0], part[1], 3.4)
	for area: Array in [
		[Rect2(-12.0, 0.0, 24.0, 20.0), AQUEDUCT_Y], [Rect2(-12.0, 31.0, 24.0, 5.0), AQUEDUCT_Y], [Rect2(-22.0, 47.0, 44.0, 13.0), MILLS_Y],
		[Rect2(-22.0, 71.0, 44.0, 19.0), MILLS_Y], [Rect2(-26.0, 100.0, 52.0, 36.0), TOWN_Y], [Rect2(-22.0, 143.0, 46.0, 44.0), TOWN_Y], [Rect2(-46.0, 160.0, 13.0, 16.0), TOWN_Y],
	]:
		RiverDressing.paving(self, area[0], area[1])


## Terreno macizo, desde el fondo del río hasta `top`.
func _land(x0: float, x1: float, z0: float, z1: float, top: float, color: Color = PAVING) -> void:
	_box(Vector3((x0 + x1) * 0.5, (top + DEEP) * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, top - DEEP, z1 - z0), color)


func _wall_x(x: float, z0: float, z1: float, y: float, height: float = WALL) -> void:
	_wall(Vector3(x, y, (z0 + z1) * 0.5), Vector3(1.0, height, z1 - z0))


func _wall_z(z: float, x0: float, x1: float, y: float, height: float = WALL) -> void:
	_wall(Vector3((x0 + x1) * 0.5, y, z), Vector3(x1 - x0, height, 1.0))


## Toda muralla va vestida. Las que bajan al fondo de un canal tienen el suelo CANAL_DEEP más arriba.
func _wall(at: Vector3, size: Vector3) -> void:
	super(at, size)
	RiverDressing.wall(self, at, size, CANAL_DEEP if is_equal_approx(size.y, WALL + CANAL_DEEP) else 0.0)


## Pared de lado a lado con un hueco de 8 m en medio.
func _wall_gap(z: float, half: float, y: float, gap: float = 4.0) -> void:
	_wall_z(z, -half, -gap, y)
	_wall_z(z, gap, half, y)
	RiverDressing.gate(self, Vector3(0.0, y, z), gap * 2.0)


## Canal que cruza el camino: la zanja de x0 a x1 desde `z`, con una rampa en cada orilla (en x = 0).
func _canal(z: float, x0: float, x1: float, y: float) -> void:
	_land(x0, x1, z, z + CANAL_WIDE, y - CANAL_DEEP, CANAL_BED)
	var bed: float = y - CANAL_DEEP
	_ramp(Vector3(0.0, bed, z + CANAL_SLOPE), Vector3(0.0, y, z), 3.4, RiverDressing.STREET.darkened(0.2))
	_ramp(Vector3(0.0, bed, z + CANAL_WIDE - CANAL_SLOPE), Vector3(0.0, y, z + CANAL_WIDE), 3.4, RiverDressing.STREET.darkened(0.2))


## El agua de un canal y sus dos ruedas, una en cada orilla. `at`: el centro del cruce, a la altura de la orilla.
func _water(id: StringName, at: Vector3, yaw: float, ends: Vector2, full: bool, mark: Color) -> void:
	var canal := Canal.new()
	canal.name = "Canal_%s" % id
	canal.canal_id = id
	canal.starts_full = full
	canal.wide = CANAL_WIDE
	canal.deep = CANAL_DEEP
	canal.ends = ends
	canal.mark = mark
	canal.position = at
	canal.rotation.y = yaw
	add_child(canal)
	for side: float in [-1.0, 1.0]:
		var wheel := SluiceWheel.new()
		wheel.setup(canal)
		wheel.position = Vector3(5.2, 0.0, side * (CANAL_WIDE * 0.5 + 1.7))
		wheel.rotation.y = 0.0 if side < 0.0 else PI  # Se gira desde fuera, mirando al agua.
		canal.add_child(wheel)


# --- A. El Acueducto ---------------------------------------------------------------

func _build_aqueduct() -> void:
	var y: float = AQUEDUCT_Y
	_land(-12.0, 12.0, 0.0, CANAL_1_Z, y)
	_canal(CANAL_1_Z, -12.0, 12.0, y)
	_water(&"aqueduct", Vector3(0.0, y, CANAL_1_Z + CANAL_WIDE * 0.5), 0.0, Vector2(-12.0, 12.0), true, MARK_1)
	_land(-12.0, 12.0, CANAL_1_Z + CANAL_WIDE, 36.0, y)
	_wall_x(-12.5, -1.0, 36.0, y - CANAL_DEEP, WALL + CANAL_DEEP)
	_wall_x(12.5, -1.0, 36.0, y - CANAL_DEEP, WALL + CANAL_DEEP)
	_wall_z(-0.5, -13.0, 13.0, y)
	_wall_gap(36.5, 13.0, y)
	_campfire(Vector3(-7.0, y, 10.0), "El Acueducto")
	var back := TravelPoint.new()
	back.name = "ToHighMountain"
	back.action_text = "Volver a la Montaña Alta"
	back.to_level = &"high_mountain"
	back.arrival = HighMountainLayout.CRAG_AT + Vector3(0.0, 0.0, 3.0 - HighMountainLayout.CRAG_HALF)
	back.arrival_facing = 180.0
	back.position = Vector3(0.0, y, 0.4)
	add_child(back)
	_zone(&"story_river", Vector3(0.0, y, 9.0), Vector3(24.0, 4.0, 4.0), 3)
	_enemy(SOLDIER, Vector3(2.0, y, 34.0), 0.0)
	_ramp(Vector3(0.0, MILLS_Y, 47.0), Vector3(0.0, y, 36.0), 8.0, RiverDressing.STREET.darkened(0.2))
	_wall_x(-4.5, 36.0, 47.0, MILLS_Y, WALL + 3.0)
	_wall_x(4.5, 36.0, 47.0, MILLS_Y, WALL + 3.0)


# --- B. Los Molinos ------------------------------------------------------------------

func _build_mills() -> void:
	var y: float = MILLS_Y
	_land(-22.0, 22.0, 46.0, CANAL_2_Z, y)
	_canal(CANAL_2_Z, -22.0, 22.0, y)
	# Empieza vacío, con un lancero en el fondo: llenarlo se lo lleva; vaciarlo otra vez abre el camino.
	_water(&"mills", Vector3(0.0, y, CANAL_2_Z + CANAL_WIDE * 0.5), 0.0, Vector2(-22.0, 22.0), false, MARK_2)
	_land(-22.0, 22.0, CANAL_2_Z + CANAL_WIDE, 90.0, y)
	_wall_x(-22.5, 46.0, 91.0, y - CANAL_DEEP, WALL + CANAL_DEEP)
	_wall_x(22.5, 46.0, 91.0, y - CANAL_DEEP, WALL + CANAL_DEEP)
	_wall_gap(46.5, 23.0, y)
	_wall_gap(90.5, 23.0, y)
	for at: Vector3 in [Vector3(-15.0, y, 53.0), Vector3(15.0, y, 53.0), Vector3(-15.0, y, 79.0), Vector3(15.0, y, 80.0)]:
		_mill(at)
	_zone(&"story_river_work", Vector3(0.0, y, 50.0), Vector3(10.0, 4.0, 3.0))
	_enemy(SPEARMAN, Vector3(0.0, y - CANAL_DEEP, 66.4), 0.0)
	_enemy(CROSSBOWMAN, Vector3(-6.0, y, 74.0), 0.0)
	_enemy(CROSSBOWMAN, Vector3(7.0, y, 84.0), 0.0)
	_cache(&"river_mills", Vector3(-20.0, y, 87.6), 200)
	_ramp(Vector3(0.0, TOWN_Y, 100.0), Vector3(0.0, y, 90.0), 8.0, RiverDressing.STREET.darkened(0.2))
	_wall_x(-4.5, 90.0, 100.0, TOWN_Y, WALL + 3.0)
	_wall_x(4.5, 90.0, 100.0, TOWN_Y, WALL + 3.0)


## Molino: el cuerpo de piedra, el tejado y la rueda del lado del canal.
func _mill(at: Vector3) -> void:
	_box(at + Vector3.UP * 2.5, Vector3(8.0, 5.0, 8.0), HOUSE)
	for side: float in [-1.0, 1.0]:
		_box(at + Vector3(side * 2.1, 6.0, 0.0), Vector3(5.0, 0.3, 8.8), ROOF, false, Basis(Vector3.FORWARD, side * 0.55))
	var way: float = 1.0 if at.z < CANAL_2_Z else -1.0
	_ring(at + Vector3(0.0, 1.2, way * 4.4), 2.4, 0.5, WOOD, Basis(Vector3.RIGHT, PI * 0.5))


# --- C. La Plaza de los Pozos -------------------------------------------------------------

func _build_plaza() -> void:
	var y: float = TOWN_Y
	_land(-26.0, 26.0, 99.0, 136.0, y)
	_land(26.0, 34.0, 126.0, 144.0, y)  # Por aquí se baja del atajo.
	_wall_x(-26.5, 98.0, 137.0, y)
	_wall_x(26.5, 98.0, 126.0, y)
	_wall_x(34.5, 125.0, 144.0, y)
	_wall_z(125.5, 26.0, 35.0, y)
	_wall_gap(99.5, 27.0, y)
	_wall_z(136.5, -27.0, -4.0, y)
	_wall_z(136.5, 4.0, 27.0, y)
	for house: Array in HOUSES:
		_house(house[0], house[1])
	for well: Array in WELLS:
		_well(well[0], well[1])
	_campfire(PLAZA_FIRE, "Plaza de los Pozos")
	_noon_bell(Vector3(7.4, y, 114.6))
	var folk := PlazaFolk.new()
	folk.name = "PlazaFolk"
	add_child(folk)
	_letter(&"letter_orme", StoryMarks.BOSS_ORME, PLAZA_FIRE + Vector3(2.6, 0.0, -2.4))
	var notaries := RiverNotaries.new()
	notaries.name = "RiverNotaries"
	add_child(notaries)
	_zone(&"story_river_wells", Vector3(0.0, y, 104.0), Vector3(12.0, 4.0, 3.0))
	_cache(&"river_plaza", Vector3(24.0, y, 101.4), 200)


## La campana de mediodía: dos postes, un travesaño y la campana.
func _noon_bell(at: Vector3) -> void:
	for side: float in [-0.7, 0.7]:
		_box(at + Vector3(side, 1.3, 0.0), Vector3(0.14, 2.6, 0.14), WOOD)
	_box(at + Vector3.UP * 2.55, Vector3(1.8, 0.14, 0.18), WOOD, false)
	_cylinder(at + Vector3.UP * 2.15, 0.24, 0.42, StylePalette.SLATE_DARK)
	_box(at + Vector3.UP * 1.6, Vector3(0.03, 0.8, 0.03), StylePalette.STRAW, false)
	var bell := WaterBell.new()
	bell.name = "WaterBell"
	bell.position = at + Vector3.UP * 2.15
	add_child(bell)


## Cartel de un pozo, para quien llega del norte (y, por detrás, para quien vuelve).
func _well_sign(at: Vector3, words: String) -> void:
	_box(at + Vector3(0.0, 0.9, 0.06), Vector3(0.1, 1.8, 0.1), WOOD)
	_box(at + Vector3(0.0, 1.5, 0.0), Vector3(1.3, 0.6, 0.05), StylePalette.BONE, false)
	var text := Label3D.new()
	text.text = words
	text.font_size = 64
	text.pixel_size = 0.0028
	text.modulate = StylePalette.SLATE_DARK
	text.outline_size = 0
	text.shaded = true
	text.position = at + Vector3(0.0, 1.5, -0.035)
	text.rotation.y = PI
	add_child(text)


func _house(at: Vector3, yaw: float) -> void:
	var turn := Basis(Vector3.UP, yaw)
	_box(at + Vector3.UP * 2.0, Vector3(8.0, 4.0, 7.0), HOUSE, true, turn)
	for side: float in [-1.0, 1.0]:
		_box(at + turn * Vector3(side * 2.1, 4.9, 0.0), Vector3(5.0, 0.28, 7.8), ROOF, false, turn * Basis(Vector3.FORWARD, side * 0.55))
	var way: float = 1.0 if at.x < 0.0 else -1.0
	_box(at + turn * Vector3(way * 4.02, 1.1, 0.0), Vector3(0.06, 2.2, 1.2), StylePalette.LEATHER, false, turn)


func _well(at: Vector3, shut: bool) -> void:
	_cylinder(at + Vector3.UP * 0.45, 1.1, 0.9, StylePalette.STONE)
	_ring(at + Vector3.UP * 0.92, 0.85, 0.03, StylePalette.SLATE_DARK)
	if shut:
		for i in 4:
			_box(at + Vector3((i - 1.5) * 0.5, 1.0, 0.0), Vector3(0.46, 0.08, 2.1), WOOD, false)
		_well_sign(at + Vector3(0.0, 0.0, -1.57), "POZO CERRADO")
	else:
		_well_sign(at + Vector3(-1.9, 0.0, -0.4), "AGUA LIMPIA\nNO TOCAR")
		for side: float in [-1.0, 1.0]:  # El torno, con su cuerda.
			_box(at + Vector3(side * 1.15, 1.1, 0.0), Vector3(0.14, 2.2, 0.14), WOOD, false)
		_box(at + Vector3.UP * 1.95, Vector3(2.5, 0.16, 0.16), WOOD, false)
		_box(at + Vector3.UP * 1.4, Vector3(0.03, 1.1, 0.03), StylePalette.STRAW, false)


# --- D. Los Talleres ------------------------------------------------------------------------

func _build_workshops() -> void:
	var y: float = TOWN_Y
	_land(-4.0, 4.0, 136.0, 142.0, y)
	_wall_x(-4.5, 137.0, 142.0, y)
	_wall_x(4.5, 137.0, 142.0, y)
	_land(-22.0, 24.0, 142.0, 188.0, y)
	_wall_z(142.5, -23.0, -4.0, y)
	_wall_z(142.5, 4.0, 25.0, y)
	_wall_z(187.5, -23.0, -4.0, y)
	_wall_z(187.5, 4.0, 25.0, y)
	_wall_x(24.5, 142.0, 188.0, y)
	_wall_x(-22.5, 142.0, 160.0, y)
	_wall_x(-22.5, 176.0, 188.0, y)
	for at: Array in [[Vector3(-14.0, y, 151.0), Vector3(10.0, 4.5, 9.0)], [Vector3(15.0, y, 153.0), Vector3(12.0, 5.0, 10.0)], [Vector3(15.0, y, 176.0), Vector3(12.0, 4.5, 12.0)]]:
		var size: Vector3 = at[1]
		_box((at[0] as Vector3) + Vector3.UP * size.y * 0.5, size, HOUSE)
		_box((at[0] as Vector3) + Vector3.UP * (size.y + 0.2), size * Vector3(1.0, 0.0, 1.0) + Vector3(0.8, 0.4, 0.8), ROOF, false)
	for at: Vector3 in [Vector3(-7.0, y, 160.0), Vector3(6.0, y, 166.0), Vector3(-10.0, y, 180.0)]:  # Vigas apiladas.
		_box(at + Vector3.UP * 0.5, Vector3(4.0, 1.0, 1.4), WOOD)
	_enemy(SAPPER, Vector3(3.0, y, 152.0), 0.0)
	_enemy(SAPPER, Vector3(-3.0, y, 172.0), 0.0)
	_enemy(SHIELD, Vector3(2.0, y, 182.0), 0.0)
	_build_office()
	_ramp(Vector3(0.0, y, 187.0), Vector3(0.0, DAM_Y, 199.0), 8.0, RiverDressing.STREET.darkened(0.2))
	_wall_x(-4.5, 188.0, 198.0, y, WALL + 4.0)
	_wall_x(4.5, 188.0, 198.0, y, WALL + 4.0)


## La oficina de Orme, al otro lado de un canal que no hace falta cruzar.
func _build_office() -> void:
	var y: float = TOWN_Y
	var bed: float = y - CANAL_DEEP
	var x: float = CANAL_3_X
	_land(x, x + CANAL_WIDE, 160.0, 176.0, bed, CANAL_BED)
	_ramp(Vector3(x + CANAL_SLOPE, bed, 168.0), Vector3(x, y, 168.0), 3.4, RiverDressing.STREET.darkened(0.2))
	_ramp(Vector3(x + CANAL_WIDE - CANAL_SLOPE, bed, 168.0), Vector3(x + CANAL_WIDE, y, 168.0), 3.4, RiverDressing.STREET.darkened(0.2))
	_water(&"office", Vector3(x + CANAL_WIDE * 0.5, y, 168.0), PI * 0.5, Vector2(-8.0, 8.0), true, MARK_3)
	_land(-46.0, x, 160.0, 176.0, y)
	_wall_z(159.5, -47.0, -22.0, bed, WALL + CANAL_DEEP)
	_wall_z(176.5, -47.0, -22.0, bed, WALL + CANAL_DEEP)
	_wall_x(-46.5, 159.0, 177.0, y)
	# El cuarto: tres paredes, la puerta al este, la mesa y un estante.
	_box(OFFICE_AT + Vector3(0.0, 1.6, -4.0), Vector3(8.0, 3.2, 0.3), HOUSE)
	_box(OFFICE_AT + Vector3(0.0, 1.6, 4.0), Vector3(8.0, 3.2, 0.3), HOUSE)
	_box(OFFICE_AT + Vector3(-4.0, 1.6, 0.0), Vector3(0.3, 3.2, 8.0), HOUSE)
	for side: float in [-1.0, 1.0]:
		_box(OFFICE_AT + Vector3(4.0, 1.6, side * 2.5), Vector3(0.3, 3.2, 3.0), HOUSE)
	_box(OFFICE_AT + Vector3(0.0, 3.35, 0.0), Vector3(8.8, 0.3, 8.8), ROOF)
	_box(OFFICE_AT + Vector3(-2.6, 0.45, 0.0), Vector3(1.2, 0.9, 2.4), WOOD)
	_box(OFFICE_AT + Vector3(-1.0, 1.0, -3.5), Vector3(3.0, 2.0, 0.5), WOOD)
	var letter := OrmeLetter.new()
	letter.name = "OrmeLetter"
	letter.position = OFFICE_AT + LETTER_AT
	add_child(letter)


# --- E. La Coronación de la presa, y el atajo ----------------------------------------------------

func _build_dam() -> void:
	var y: float = DAM_Y
	_land(-5.0, 5.0, 198.0, 236.0, y)
	# Pretil a los dos lados, con huecos: por ahí sí se cae uno.
	for side: float in [-1.0, 1.0]:
		for z: float in [211.0, 220.0, 229.0]:
			_box(Vector3(side * 4.7, y + 0.5, z), Vector3(0.6, 1.0, 5.0), FORT)
	_box(Vector3(-4.7, y + 0.5, 202.0), Vector3(0.6, 1.0, 7.0), FORT)
	_enemy(SAPPER, Vector3(0.0, y, 214.0), 0.0)
	_enemy(CROSSBOWMAN, Vector3(0.0, y, 230.0), 0.0)
	var gate := LatchedGate.new()
	gate.name = "ShortcutGate"
	gate.gate_id = &"river_shortcut"
	gate.passage = true
	gate.needs_frank = false
	gate.position = SHORTCUT_AT
	gate.rotation.y = PI * 0.5  # Se abre desde la presa (oeste).
	add_child(gate)
	_land(5.0, 34.0, 199.0, 206.0, y)
	_wall_x(5.2, 199.0, SHORTCUT_AT.z - 1.8, y)
	_wall_x(5.2, SHORTCUT_AT.z + 1.8, 206.0, y)
	_box(SHORTCUT_AT + Vector3.UP * 4.0, Vector3(1.0, 2.0, 3.6), FORT)
	_wall_z(206.5, 5.0, 35.0, y)
	_wall_z(198.5, 5.0, 27.0, y)
	_ramp(Vector3(30.5, TOWN_Y, 143.0), Vector3(30.5, y, 199.5), 7.0, RiverDressing.STREET.darkened(0.2))
	_wall_x(26.5, 137.0, 199.0, TOWN_Y, WALL + 4.0)
	_wall_x(34.5, 144.0, 207.0, TOWN_Y, WALL + 4.0)


# --- F. El Patio de la Máquina ----------------------------------------------------------------------

func _build_yard() -> void:
	var y: float = DAM_Y
	var north: float = YARD_AT.z - YARD_HALF
	var south: float = YARD_AT.z + YARD_HALF
	_land(-YARD_HALF, YARD_HALF, north, south, y)
	_wall_x(-YARD_HALF - 0.5, north, south, y, 8.0)
	_wall_x(YARD_HALF + 0.5, north, south, y, 8.0)
	_wall(Vector3(-(YARD_HALF + 2.5) * 0.5, y, north), Vector3(YARD_HALF - 2.5, 8.0, 1.0))
	_wall((Vector3((YARD_HALF + 2.5) * 0.5, y, north)), Vector3(YARD_HALF - 2.5, 8.0, 1.0))
	_wall_z(south + 0.5, -YARD_HALF, YARD_HALF, y, 8.0)
	_zone(&"story_orme_before", Vector3(0.0, y, 232.0), Vector3(9.0, 4.0, 3.0))
	var arena := OrmeYard.new()
	arena.name = "OrmeYard"
	arena.position = YARD_AT
	add_child(arena)
	var road := TravelPoint.new()
	road.name = "ToFrontier"
	road.needs = StoryMarks.BOSS_ORME
	road.locked_text = "Atrancado. Es el camino de la frontera"
	road.coming_text = "El camino sigue hasta la frontera. Continuará en el Acto IV"
	road.position = Vector3(0.0, y, south - 0.4)
	road.rotation.y = PI
	add_child(road)


# --- Aire ---------------------------------------------------------------------------------------------

func _build_air() -> void:
	var mood := ZoneMood.new()
	mood.name = "ZoneMood"
	mood.finder = mood_at
	add_child(mood)
	mood.mountains = MountainRing.new()
	mood.mountains.position = Vector3(0.0, -14.0, 138.0)
	mood.mountains.scale.y = 0.55  # Río abajo ya no hay cumbres: cerros.
	add_child(mood.mountains)
	var ambience := Ambience.new()
	ambience.name = "Ambience"
	ambience.fortress_above = false
	ambience.explore_track = "river_explore.wav"
	ambience.river_points = PackedVector3Array([Vector3(-24.0, RIVER_Y, 200.0), Vector3(24.0, RIVER_Y, 200.0)])
	for house: Array in HOUSES:
		ambience.murmur_points.append((house[0] as Vector3) + Vector3.UP * 1.4)
	add_child(ambience)


static func mood_at(at: Vector3) -> StringName:
	return &"presa" if at.z > 192.0 else &"ciudad"
