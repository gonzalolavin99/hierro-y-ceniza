class_name PrologueStage
extends StagedScene
## Los decorados y el reparto del prólogo, y la luz de cada sitio. El guion, plano a plano, está en PrologueScene.

## Dónde se detiene Kael ante el estrado (z dentro de la sala).
const KAEL_STOP_Z: float = -2.2
## El recuerdo: el mercado (Lira de niña) y la habitación de la cama vacía.
const MEMORY_AT: Vector3 = Vector3(400.0, 0.0, 0.0)
const BED_AT: Vector3 = Vector3(400.0, 0.0, 40.0)
## La calle de la capital y la salida a las montañas.
const ELDER_SEAT: Vector3 = Vector3(0.85, 0.0, 1.0)
const CHILD_SEAT: Vector3 = Vector3(-0.66, 0.0, 0.98)
const CITY_AT: Vector3 = Vector3(700.0, 0.0, 0.0)
const ROAD_AT: Vector3 = Vector3(0.0, 0.0, 1500.0)
## La puerta del cuarto de Lira, y dónde se queda Kael al otro lado.
const DOOR_AT: Vector3 = BED_AT + Vector3(2.0, 0.0, 1.0)
## Dónde se para el Regente al bajar (delante de Kael) y la mesa del mapa (a un lado).
const REGENT_STOP_Z: float = KAEL_STOP_Z - 1.35
const TABLE_AT: Vector3 = Vector3(2.1, 0.0, -2.9)
## Las cinco fichas sobre el mapa (x, z en la mesa) y sus nombres. Están sobre los pozos y pasos de agua (pista).
const TOKENS: Array = [["Bram", Vector2(-0.48, -0.12), &"prologue_bram"], ["Varga", Vector2(-0.22, 0.2), &"prologue_varga"],
	["Ilse", Vector2(0.02, -0.3), &"prologue_ilse"], ["Orme", Vector2(0.3, 0.12), &"prologue_orme"],
	["Aren", Vector2(0.56, -0.22), &"prologue_aren"]]
## Dónde hace Kael la guardia (respecto a la capital), dónde se han parado los que bajan y las cinco siluetas del mapa.
const WATCH_AT: Vector3 = Vector3(-1.7, 0.0, -15.0)
const CARTER_AT: Vector3 = Vector3(1.9, 0.0, -17.5)
const VISION_AT: Vector3 = Vector3(-400.0, 0.0, 0.0)
const VISION_LIGHTS: Array[Color] = [Color(0.62, 0.7, 0.8), Color(1.0, 0.5, 0.2), Color(0.75, 0.86, 1.0), Color(1.0, 0.78, 0.5), Color(0.8, 0.78, 0.74)]
## El aire de detrás de cada silueta: es lo que las recorta.
const VISION_AIR: Array[Color] = [Color(0.36, 0.41, 0.46), Color(0.4, 0.17, 0.07), Color(0.4, 0.46, 0.53), Color(0.36, 0.28, 0.17), Color(0.2, 0.2, 0.205)]

var _kael: Mannequin
var _regent: Mannequin
var _tint: ColorRect
var _door_light: MeshInstance3D
var _door_lamp: OmniLight3D
var _sun: DirectionalLight3D
var _kael_grief: Mannequin
var _young_kael: Mannequin
var _lira: Mannequin
var _city_kael: Mannequin
var _kael_at_door: Mannequin
var _road_kael: Mannequin
var _dov: Mannequin
var _bread_woman: Villager
var _fire_cast := SceneCast.new()
var _road_cast := SceneCast.new()
var _door_cast := SceneCast.new()
## La espada, en las manos del Regente.
var _gift: Node3D
## Quién habla con quién, en el recuerdo (en el salón, _cast).
var _memory_cast := SceneCast.new()
var _tokens: Array[MeshInstance3D] = []
## Los que pasean por la capital: [cuerpo, a dónde, a cuánto].
var _passers: Array = []
var _token_labels: Array[Label3D] = []
var _sting: AudioStreamPlayer
var _watch_kael: Mannequin
var _watch_regent: Mannequin
var _watch_cast := SceneCast.new()
var _carter: Villager
var _carter_wife: Villager
var _crowd: Array[Node3D] = []
var _night_things: Array[Node3D] = []
## La ventana del Regente, encendida en la noche.
var _window: MeshInstance3D
## La ventana del cuarto de Lira y el día que entra por ella.
var _bed_window: MeshInstance3D
var _bed_day: OmniLight3D
## La vela de Lira: [cera, llama, luz].
var _candle: Array[Node3D] = []


## La luz y el aire de cada sitio.
func _look_like(place: StringName) -> void:
	# [sol: color, fuerza, giro] · [fondo] · [niebla] · densidad · ambiente: color, fuerza
	const NONE: Array = [Color.WHITE, 0.0, Vector3.ZERO]
	var looks: Dictionary = {
		&"night": [NONE, Color(0.02, 0.025, 0.045), Color(0.05, 0.05, 0.07), 0.03, Color(0.3, 0.28, 0.3), 0.45],
		&"hall": [NONE, Color(0.015, 0.012, 0.012), Color(0.1, 0.075, 0.05), 0.022, Color(0.5, 0.45, 0.4), 1.0],
		&"dawn": [[Color(1.0, 0.8, 0.56), 1.5, Vector3(-26.0, 62.0, 0.0)], Color(0.78, 0.7, 0.6), Color(0.76, 0.67, 0.56), 0.0065, Color(0.7, 0.7, 0.76), 0.85],
		&"noon": [[Color(1.0, 0.88, 0.7), 1.0, Vector3(-48.0, 34.0, 0.0)], Color(0.74, 0.68, 0.56), Color(0.74, 0.66, 0.54), 0.01, Color(0.66, 0.64, 0.62), 0.5],
		&"home": [NONE, Color(0.012, 0.014, 0.022), Color(0.03, 0.035, 0.05), 0.02, Color(0.34, 0.37, 0.48), 0.34],
		&"watch": [[Color(0.62, 0.72, 0.95), 0.55, Vector3(-52.0, -38.0, 0.0)], Color(0.035, 0.045, 0.075), Color(0.09, 0.11, 0.16), 0.02, Color(0.36, 0.42, 0.58), 0.5],
		&"vision": [NONE, Color(0.2, 0.2, 0.2), Color(0.2, 0.2, 0.2), 0.075, Color(0.4, 0.4, 0.44), 0.35],
		&"road": [[Color(1.0, 0.76, 0.54), 1.25, Vector3(-25.0, 48.0, 0.0)], Color(0.68, 0.65, 0.65), Color(0.62, 0.6, 0.63), 0.006, Color(0.62, 0.66, 0.78), 0.62],
	}
	var look: Array = looks[place]
	_sun.visible = look[0][1] > 0.0
	_sun.light_color = look[0][0]
	_sun.light_energy = look[0][1]
	_sun.rotation_degrees = look[0][2]
	_env.background_color = look[1]
	_env.fog_light_color = look[2]
	_env.fog_density = look[3]
	_env.ambient_light_color = look[4]
	_env.ambient_light_energy = look[5]
	ground = &"earth" if place in [&"road", &"vision"] else (&"wood" if place == &"home" else &"stone")


## El anciano y el niño que escucha (de espaldas, sin cara).
func _seat_at_fire() -> void:
	# Vestidos como en los finales (quien vuelva los reconocerá), pero sentados de espaldas a quien mira.
	_fire_cast.still = true
	var elder := _person(FIRE_AT + ELDER_SEAT, FIRE_AT, StylePalette.STONE, 1.0, false, Mannequin.Weapon.NONE, false, &"old_kael")
	elder.name = "Elder"
	_fire_cast.add(&"narrator", elder, &"sit")
	var child := _person(FIRE_AT + CHILD_SEAT, FIRE_AT, StylePalette.STONE, EndingScene.CHILD_SIZE, false, Mannequin.Weapon.NONE, false, &"child")
	child.name = "Child"
	_fire_cast.add(&"child", child, &"sit")
	_stump(FIRE_AT + ELDER_SEAT * 1.13, 0.42)
	_stump(FIRE_AT + CHILD_SEAT * 1.1, 0.26)
	_lamp(FIRE_AT + Vector3(-7.0, 5.0, 6.0), 0.5, 14.0, Color(0.5, 0.6, 0.85))  # La luna, apenas.


## El Regente en el estrado, sus guardias, Kael y el mapa.
func _fill_hall() -> void:
	# El Regente en el estrado, dos guardias con lanza y Kael arrodillado ante él.
	_regent = _person(HALL_AT + Vector3(0.0, 0.5, -6.0), HALL_AT + Vector3(0.0, 0.5, 2.0), Color(0.16, 0.12, 0.2), 1.0, false,
		Mannequin.Weapon.NONE, false, &"regent")
	_regent.name = "Regent"
	for x in [-2.0, 2.0]:
		var guard := _person(HALL_AT + Vector3(x, 0.5, -6.6), HALL_AT + Vector3(x, 0.5, 2.0), Color(0.3, 0.1, 0.1), 1.0, false, Mannequin.Weapon.SPEAR, false, &"spearman")
		guard.name = "Guard"
		guard.at_ease(&"guard")
	_kael = _person(HALL_AT + Vector3(0.0, 0.0, 7.0), HALL_AT + Vector3(0.0, 0.0, -6.0), KAEL_COLOR, 1.0, false, Mannequin.Weapon.SWORD, true, Outfit.KAEL)
	_kael.name = "Kael"
	_cast.add(&"kael_scene", _kael)
	_cast.add(&"regent", _regent, &"behind")
	_kael.unarm()  # La espada se la dan aquí.
	_build_map_table()
	for z: float in [-4.0, 0.0, 4.0]:
		_motes(HALL_AT + Vector3(2.2, 2.4, z), Vector3(1.8, 1.8, 0.7), 40)


## Los cinco, tal como los cuenta el Regente: cinco siluetas a contraluz, cada una con lo que dice de ella. Ninguna cara.
func _build_visions() -> void:
	_place_set(SceneSet.visions, VISION_AT)
	for i in TOKENS.size():
		var at: Vector3 = VISION_AT + Vector3(i * SceneSet.VISION_GAP, 0.0, 0.0)
		_lamp(at + Vector3(-1.5, 3.2, -4.5), 3.0, 12.0, VISION_LIGHTS[i])
		var who: Mannequin
		match i:
			0:  # Bram, delante de una puerta.
				who = _person(at + Vector3(0.0, 0.0, -1.0), at + Vector3(0.0, 0.0, 9.0), StylePalette.EARTH, 1.12, false, Mannequin.Weapon.NONE, false, &"bram")
				who.at_ease(&"heavy")
			1:  # Varga y un fuego muy grande.
				who = _person(at + Vector3(-0.7, 0.0, 0.0), at + Vector3(0.8, 0.0, -6.0), StylePalette.SLATE, 1.0, false, Mannequin.Weapon.SWORD, false, &"varga")
				who.at_ease(&"proud")
				Campfire.flames(_world, at + Vector3(1.3, 0.1, -2.8), 2.7)
			2:  # Ilse en su peña, con la nieve de lado.
				who = _person(at + Vector3(0.0, 1.5, -1.0), at + Vector3(6.0, 1.5, 3.0), StylePalette.ASH, 1.0, false, Mannequin.Weapon.BOW, false, &"ilse")
				who.at_ease(&"calm")
				_flakes(at + Vector3(0.0, 3.0, 0.0), Vector3(5.0, 2.5, 3.0), 160, Vector3(1.6, 0.0, 0.0))
			3:  # Orme y su máquina.
				who = _person(at + Vector3(-1.9, 0.0, 0.6), at + Vector3(0.2, 0.0, -1.0), StylePalette.LEATHER, 1.0, false, Mannequin.Weapon.NONE, false, &"orme")
				who.at_ease(&"table")
			4:  # Aren, sentado, de espaldas. A ese no se le ve.
				who = _person(at + Vector3(0.0, 0.0, 0.0), at + Vector3(0.0, 0.0, -9.0), StylePalette.STONE, 1.0, false, Mannequin.Weapon.NONE, false, &"aren")
				who.at_ease(&"sit")
				_stump(at + Vector3(0.0, 0.0, 0.15), 0.42)
		who.name = "Vision" + String(TOKENS[i][0])


## La mesa con el mapa del reino y las cinco fichas (se encienden al nombrarlas).
func _build_map_table() -> void:
	var at: Vector3 = HALL_AT + TABLE_AT
	_place_set(SceneSet.desk, at)
	for spot: Vector2 in [Vector2(-0.72, -0.44), Vector2(0.74, 0.42)]:
		_glow(at + Vector3(spot.x, 0.96, spot.y), Vector3(0.05, 0.14, 0.05), Color(0.8, 0.7, 0.5), 0.25)
		Campfire.candle_flame(_world, at + Vector3(spot.x, 1.03, spot.y))
	_lamp(at + Vector3(0.0, 1.7, 0.0), 0.3, 3.4)
	var wood := Color(0.34, 0.22, 0.13)
	_box(at + Vector3(0.0, 0.85, 0.0), Vector3(1.7, 0.08, 1.1), wood)
	for x in [-0.75, 0.75]:
		for z in [-0.45, 0.45]:
			_box(at + Vector3(x, 0.42, z), Vector3(0.08, 0.84, 0.08), wood)
	# El pergamino, con el reino dibujado (tools/gen_map.py). Las fichas caen sobre el agua: la pista.
	var sheet := MeshInstance3D.new()
	var paper := PlaneMesh.new()
	paper.size = Vector2(1.5, 0.92)
	sheet.mesh = paper
	var drawn := StandardMaterial3D.new()
	drawn.albedo_texture = load("res://assets/textures/map_vaelmar.png")
	drawn.roughness = 1.0
	sheet.material_override = drawn
	sheet.position = at + Vector3(0.0, 0.897, 0.0)
	_world.add_child(sheet)
	for token in TOKENS:
		var spot: Vector2 = token[1]
		var piece := MeshInstance3D.new()
		piece.mesh = _pawn()
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.18, 0.16, 0.15)
		mat.metallic = 0.6
		mat.emission = Color(1.0, 0.55, 0.2)
		mat.emission_energy_multiplier = 0.9
		piece.material_override = mat
		piece.position = at + Vector3(spot.x, 0.935, spot.y)
		_world.add_child(piece)
		_tokens.append(piece)
		var label := Label3D.new()
		label.text = token[0]
		label.font_size = 36
		label.pixel_size = 0.0022
		label.outline_size = 10
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color(1.0, 0.92, 0.75)
		label.position = piece.position + Vector3(0.0, 0.09, 0.0)
		label.visible = false
		_world.add_child(label)
		_token_labels.append(label)


## El recuerdo: un mercado de día (Lira, de niña, y Kael, un chico) y la habitación de la cama vacía.
func _build_memory_sets() -> void:
	_place_set(SceneSet.market, MEMORY_AT)
	for who: Array in [[Vector3(-2.2, 0.0, -3.0), Vector3(-1.9, 0.0, -4.8), StylePalette.EARTH, StylePalette.STRAW], [Vector3(2.0, 0.0, -3.1), Vector3(2.2, 0.0, -5.0), StylePalette.SLATE, StylePalette.BONE],
			[Vector3(5.4, 0.0, -2.2), Vector3(4.6, 0.0, -5.0), StylePalette.MOSS, Color.TRANSPARENT], [Vector3(-6.4, 0.0, -2.6), Vector3(-5.6, 0.0, -4.8), StylePalette.STONE, StylePalette.LEATHER]]:
		_villager(MEMORY_AT + who[0], MEMORY_AT + who[1], who[2], who[3])
	_young_kael = _person(MEMORY_AT + Vector3(-0.4, 0.0, 0.0), MEMORY_AT + Vector3(0.4, 0.0, 0.0),
		Color(0.45, 0.4, 0.34), 0.8, false, Mannequin.Weapon.NONE, true, &"young_kael")
	_young_kael.name = "YoungKael"
	_lira = _person(MEMORY_AT + Vector3(0.35, 0.0, 0.0), MEMORY_AT + Vector3(-0.4, 0.0, 0.0),
		StylePalette.STEEL, 0.6, false, Mannequin.Weapon.NONE, false, &"lira")
	_lira.name = "Lira"
	_memory_cast.add(&"kael_scene", _young_kael)
	_memory_cast.add(&"lira", _lira)
	# La casa: el cuarto, la puerta y el pasillo.
	_place_set(SceneSet.home, BED_AT)
	_bed_window = _glow(BED_AT + Vector3(-1.3, 1.7, -1.89), Vector3(0.8, 0.96, 0.02), Color(0.62, 0.66, 0.72), 0.7)
	_door_light = _glow(DOOR_AT + Vector3(0.0, 0.055, 0.0), Vector3(0.05, 0.04, 1.04), Color(1.0, 0.56, 0.22), 1.2)
	_door_lamp = _lamp(DOOR_AT + Vector3(0.8, 0.12, -0.35), 0.7, 2.8)
	_lamp(BED_AT + Vector3(4.6, 1.9, 2.6), 0.55, 5.0, Color(0.6, 0.68, 0.9))
	_kael_at_door = _person(DOOR_AT + Vector3(0.62, 0.0, 0.1), DOOR_AT, KAEL_COLOR, 1.0, false, Mannequin.Weapon.NONE, true, Outfit.KAEL)
	_kael_at_door.name = "KaelAtDoor"
	_door_cast.add(&"kael_scene", _kael_at_door)
	_kael_at_door.look_at_point(DOOR_AT + Vector3(0.0, 1.3, 0.3))
	var window_light := OmniLight3D.new()
	window_light.light_color = Color(0.86, 0.88, 0.95)
	window_light.light_energy = 1.6
	window_light.omni_range = 6.0
	window_light.position = BED_AT + Vector3(-1.0, 2.2, -1.2)
	_bed_day = window_light
	_world.add_child(window_light)
	_kael_grief = _person(BED_AT + Vector3(-0.8, 0.0, -0.5), BED_AT + Vector3(0.0, 0.3, -0.9), KAEL_COLOR, 1.0, true,
		Mannequin.Weapon.NONE, true, Outfit.KAEL)
	_kael_grief.name = "KaelGrief"
	# La vela de ella, en la mesilla (se enciende la última noche).
	_candle.append(_glow(BED_AT + Vector3(-0.86, 0.64, -1.45), Vector3(0.04, 0.12, 0.04), StylePalette.BONE, 0.2))
	_candle.append(Campfire.candle_flame(_world, BED_AT + Vector3(-0.86, 0.7, -1.45), 0.085))
	_candle.append(_lamp(BED_AT + Vector3(-0.7, 0.95, -1.25), 1.7, 4.2, Color(1.0, 0.64, 0.34)))
	for part in _candle:
		part.visible = false


# --- La capital y la salida ----------------------------------------------------------------------------

## La cola del pan, un niño que mira al soldado, dos guardias en la puerta de palacio y Kael, que sube la calle.
func _build_city() -> void:
	_place_set(SceneSet.capital, CITY_AT)
	var table: Vector3 = CITY_AT + Vector3(4.3, 0.0, 1.5)
	_villager(table + Vector3(0.95, 0.0, 0.0), CITY_AT + Vector3(0.0, 0.0, 1.5), StylePalette.BONE.darkened(0.2), StylePalette.STRAW)
	var robes: Array[Color] = [StylePalette.EARTH, StylePalette.SLATE, StylePalette.MOSS, StylePalette.STONE, StylePalette.LEATHER]
	for i in 5:
		var spot: Vector3 = CITY_AT + Vector3(2.85 + 0.18 * (i % 2), 0.0, 1.3 + i * 1.02)
		var who := _villager(spot, CITY_AT + Vector3(2.9, 0.0, 0.2) if i else table, robes[i], StylePalette.BONE if i % 2 else StylePalette.STRAW)
		if i == 2:
			_bread_woman = who
	var small := Villager.new()
	small.robe = StylePalette.STEEL
	small.size = 0.62
	small.bold = true
	small.position = _bread_woman.position + Vector3(-0.55, 0.0, 0.35)
	small.rotation.y = -PI * 0.5
	_world.add_child(small)
	for x: float in [-3.7, 3.7]:
		var guard := _person(CITY_AT + Vector3(x, 0.0, -15.2), CITY_AT + Vector3(x, 0.0, 10.0), Color(0.3, 0.1, 0.1), 1.0, false, Mannequin.Weapon.SPEAR, false, &"spearman")
		guard.name = "GateGuard"
		guard.at_ease(&"guard")
	_city_kael = _person(CITY_AT + Vector3(-0.6, 0.0, 21.0), CITY_AT, KAEL_COLOR, 1.0, false, Mannequin.Weapon.NONE, true, Outfit.KAEL)
	_city_kael.name = "CityKael"
	_city_kael.at_ease(&"calm")
	_villager(CITY_AT + Vector3(-2.7, 0.0, -3.6), CITY_AT + Vector3(-4.6, 0.0, -4.5), StylePalette.MOSS, StylePalette.BONE, &"", &"", &"woman")
	_villager(CITY_AT + Vector3(-5.6, 0.0, -2.5), CITY_AT + Vector3(-4.6, 0.0, -4.5), StylePalette.EARTH, StylePalette.STRAW, &"", &"", &"man")
	_villager(CITY_AT + Vector3(-1.9, 0.0, -1.9), CITY_AT + Vector3(-2.4, 0.0, 6.0), StylePalette.SLATE, StylePalette.STRAW, &"", &"", &"woman")
	# Y los que van de paso: una mujer con prisa, un viejo, dos críos y un soldado que baja de guardia.
	for one: Array in [[&"washer", StylePalette.EARTH, 1.0, Vector3(-1.4, 0.0, 12.0), Vector3(-0.5, 0.0, -12.0), 1.2],
			[&"old_kael", StylePalette.STONE, 1.0, Vector3(-3.0, 0.0, 1.0), Vector3(-2.9, 0.0, 20.0), 0.8],
			[&"child", StylePalette.MOSS, 0.62, Vector3(-2.0, 0.0, 15.5), Vector3(-1.4, 0.0, 3.0), 1.25],
			[&"lira", StylePalette.STEEL, 0.6, Vector3(-2.5, 0.0, 16.0), Vector3(-1.9, 0.0, 3.4), 1.25],
			[&"soldier", Color(0.4, 0.42, 0.45), 1.0, Vector3(1.6, 0.0, -1.0), Vector3(1.2, 0.0, 26.0), 1.15]]:
		var body := _person(CITY_AT + one[3], CITY_AT + one[4], one[1], one[2], false, Mannequin.Weapon.SWORD if one[0] == &"soldier" else Mannequin.Weapon.NONE, false, one[0])
		body.name = "Passer" + String(one[0]).capitalize()
		body.at_ease(&"calm")
		_passers.append([body, one[4], one[5]])
		_crowd.append(body)
	_build_watch()


## Los mismos escalones, de noche y nevando: Kael de plantón y el Regente, que sale. Escondidos hasta su momento.
func _build_watch() -> void:
	for node in _world.get_children():
		if node is Villager and (node as Node3D).position.distance_to(CITY_AT) < 60.0:
			_crowd.append(node)
	_watch_kael = _person(CITY_AT + WATCH_AT, CITY_AT + WATCH_AT + Vector3(0.0, 0.0, 10.0), KAEL_COLOR, 1.0, false, Mannequin.Weapon.SPEAR, true, Outfit.KAEL)
	_watch_kael.name = "WatchKael"
	_watch_regent = _person(CITY_AT + Vector3(0.7, 0.68, -19.4), CITY_AT, Color(0.16, 0.12, 0.2), 1.0, false, Mannequin.Weapon.NONE, false, &"regent")
	_watch_regent.name = "WatchRegent"
	_watch_cast.add(&"kael_scene", _watch_kael, &"guard")
	_watch_cast.add(&"regent", _watch_regent, &"behind")
	_night_things.assign([_watch_kael, _watch_regent])
	for x: float in [-3.6, 3.6]:
		_night_things.append(_lamp(CITY_AT + Vector3(x, 3.1, -17.6), 1.8, 7.5))
	_night_things.append(_lamp(CITY_AT + Vector3(0.0, 2.6, -21.0), 2.2, 9.0))
	_window = _glow(CITY_AT + Vector3(5.9, 6.4, -18.97), Vector3(0.9, 1.5, 0.06), Color(1.0, 0.72, 0.38), 2.4)
	_night_things.append(_window)
	_night_things.append(_flakes(CITY_AT + Vector3(0.0, 5.0, -12.0), Vector3(9.0, 3.5, 8.0), 420))
	_night(false)


## De noche solo quedan los que guardan la puerta.
func _night(on: bool) -> void:
	for node in _night_things:
		node.visible = on
	for node in _crowd:
		node.visible = not on
	_city_kael.visible = not on


## La última puerta de la capital: Dov, apoyado en la mañana, y Kael ya con la espada.
func _build_way_out() -> void:
	_place_set(SceneSet.road, ROAD_AT)
	_road_kael = _person(ROAD_AT + Vector3(0.0, 0.0, 9.4), ROAD_AT, KAEL_COLOR, 1.0, false, Mannequin.Weapon.SWORD, true, Outfit.KAEL)
	_road_kael.name = "RoadKael"
	_dov = _person(ROAD_AT + Vector3(1.5, 0.0, 3.0), ROAD_AT + Vector3(0.0, 0.0, 9.0), Color(0.4, 0.38, 0.35), 1.0, false, Mannequin.Weapon.NONE, false, &"dov")
	_dov.name = "Dov"
	_road_cast.add(&"kael_scene", _road_kael)
	_road_cast.add(&"dov", _dov)
	# Más abajo del camino, los que ya vuelven: un carro parado, un hombre, su mujer y un crío.
	var stop: Vector3 = ROAD_AT + CARTER_AT
	_carter = _villager(stop, stop + Vector3(-1.4, 0.0, 3.0), StylePalette.EARTH, StylePalette.STRAW, &"", &"", &"man")
	_carter_wife = _villager(stop + Vector3(1.15, 0.0, 0.55), stop + Vector3(-1.4, 0.0, 3.0), StylePalette.SLATE, StylePalette.BONE, &"", &"", &"woman")
	_villager(stop + Vector3(1.75, 0.0, 1.2), stop + Vector3(-1.4, 0.0, 3.0), StylePalette.MOSS, Color.TRANSPARENT, &"", &"", &"boy", 0.62)


## Una ficha de madera torneada, como un peón.
func _pawn() -> ArrayMesh:
	var parts: Array = []
	for ring: Array in [[0.034, 0.038, 0.014, 0.0], [0.014, 0.027, 0.045, 0.029], [0.022, 0.018, 0.008, 0.055]]:
		var piece := MountainDressing._cone(ring[0], ring[1], ring[2])
		parts.append([piece, Transform3D(Basis(), Vector3.UP * (ring[3] - 0.028)), Color.WHITE])
	var ball := SphereMesh.new()
	ball.radius = 0.019
	ball.height = 0.038
	ball.radial_segments = 14
	ball.rings = 7
	parts.append([ball, Transform3D(Basis(), Vector3.UP * 0.046), Color.WHITE])
	return BlockBatch.merge(parts)


## La espada del padre del Regente, sobre las dos manos de quien la entrega.
func _build_gift() -> void:
	if _gift:
		return
	_gift = Node3D.new()
	_world.add_child(_gift)
	for mesh: ArrayMesh in [Mannequin.blade_mesh(), Mannequin.hilt_mesh(), Mannequin.guard_mesh()]:
		var piece := MeshInstance3D.new()
		piece.mesh = mesh
		piece.material_override = Surface.material(true)
		_gift.add_child(piece)
