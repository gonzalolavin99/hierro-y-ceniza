extends Node
## Prueba automática de la Ciudad del Río en bloques (Acto III, docs/19): el nivel carga con sus piezas; los enemigos
## están sobre suelo firme; se llega a pie a cada zona cruzando los canales vacíos; el atajo está cerrado hasta que Kael
## lo abre y acorta la vuelta; caer al río mata.
## Ejecutar: Godot --headless --path game res://tests/river_test.tscn

const TEST_PATH: String = "user://save_river_test.json"
const MIN: Vector2 = Vector2(-50.0, -4.0)
const MAX: Vector2 = Vector2(38.0, 282.0)

var _failures: int = 0
var _grid: WalkGrid


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	add_child(load("res://scenes/levels/river_city.tscn").instantiate())
	var spawned: Dictionary = {}
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		enemy.aggro_range = 0.0
		enemy.state_machine.transition_to(&"Idle", {"wait": 1000.0})
		spawned[enemy] = enemy.global_position
	Squad.sleep_distance = 0.0
	Squad.update_sleep()
	await get_tree().create_timer(1.5).timeout
	_grid = WalkGrid.new(get_viewport().world_3d.direct_space_state, MIN, MAX)
	var player := get_tree().get_first_node_in_group("player") as Player
	_check("Kael empieza en el Acueducto, de pie y mirando al sur", player.is_on_floor() and Relief.to_plan(player.global_position).distance_to(RiverCityLayout.START) < 1.0 and player.get_facing().z > 0.9)
	_check("Dos fogatas, un atajo y dos escondites", get_tree().get_nodes_in_group("campfires").size() == 2
			and get_tree().get_nodes_in_group("latched_gates").size() == 1 and get_tree().get_nodes_in_group("hidden_caches").size() == 2)
	var back := get_tree().root.find_child("ToHighMountain", true, false) as TravelPoint
	_check("Se puede volver a la montaña", back.is_unlocked() and back.to_level == &"high_mountain")
	var road := get_tree().root.find_child("ToFrontier", true, false) as TravelPoint
	_check("El camino de la frontera está atrancado hasta vencer a Orme", not road.is_unlocked() and road.to_level == &"frontier" and GameInfo.LEVELS.has(road.to_level))
	for zone: StringName in [RiverCityLayout.mood_at(RiverCityLayout.START), RiverCityLayout.mood_at(RiverCityLayout.YARD_AT)]:
		_check("Tiene su aire: %s" % zone, StylePalette.ZONES.has(zone))

	var misplaced: Array[String] = []
	for enemy: Enemy in spawned:
		if enemy is Orme:  # Va subido en su máquina.
			continue
		if not enemy.is_on_floor() or enemy.global_position.distance_to(spawned[enemy]) > 0.6:
			misplaced.append("%s %s→%s" % [enemy.display_name, spawned[enemy], enemy.global_position.snappedf(0.1)])
	_check("Todos los enemigos (%d) sobre suelo firme %s" % [spawned.size(), misplaced], misplaced.is_empty() and spawned.size() >= 9)

	var top: float = RiverCityLayout.AQUEDUCT_Y
	var mills: float = RiverCityLayout.MILLS_Y
	var town: float = RiverCityLayout.TOWN_Y
	var dam: float = RiverCityLayout.DAM_Y
	var deep: float = RiverCityLayout.CANAL_DEEP
	var reach: Dictionary = _grid.walk(RiverCityLayout.START)
	var goals: Dictionary = {
		"la fogata del Acueducto": Vector3(-5, top, 10), "el fondo del canal 1": Vector3(6, top - deep, 25), "la otra orilla": Vector3(0, top, 33),
		"los Molinos": Vector3(0, mills, 52), "el fondo del canal 2": Vector3(-10, mills - deep, 65), "el final de los Molinos": Vector3(0, mills, 86),
		"el escondite de los Molinos": Vector3(-19, mills, 86), "la fogata de la plaza": Vector3(-6, town, 108), "el escondite de la plaza": Vector3(23, town, 102),
		"los Talleres": Vector3(0, town, 164), "el canal de la oficina": Vector3(-28, town - deep, 164), "la mesa de Orme": Vector3(-40, town, 168),
		"la Coronación": Vector3(0, dam, 225), "el Patio de la Máquina": Vector3(0, dam, 256), "el fondo del patio": Vector3(16, dam, 272),
		"el pie del atajo": Vector3(30, town, 132),
	}
	for label: String in goals:
		_check("Se llega a pie a %s" % label, WalkGrid.reached(reach, goals[label]))
	_check("No se sale del mapa por el norte", not WalkGrid.reached(reach, Vector3(0, top, -3)))
	var door_from: Vector3 = RiverCityLayout.SHORTCUT_AT + Vector3(-3.0, 1.0, 0.0)
	var door_to: Vector3 = RiverCityLayout.SHORTCUT_AT + Vector3(3.0, 1.0, 0.0)
	_check("El atajo empieza cerrado", _grid.blocked(door_from, door_to))
	var fire: Vector3 = RiverCityLayout.PLAZA_FIRE + Vector3(2, 0, 0)
	var yard := Vector3(0, dam, 234)
	_grid.walk(fire)
	var by_road: int = _grid.steps_to(yard)
	var gate := get_tree().get_first_node_in_group("latched_gates") as LatchedGate
	Story.mark_heard(gate.story_flag())
	Story.changed.emit()
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check("…y abierto se pasa", not _grid.blocked(door_from, door_to))
	var seen: Dictionary = _grid.walk(RiverCityLayout.SHORTCUT_AT + Vector3(2.0, 0.0, 0.0))
	var by_gate: int = _grid.steps_to(fire)
	_check("Por el atajo se baja a la plaza (%d m)" % by_gate, WalkGrid.reached(seen, fire))
	var seconds: float = by_road / player.sprint_speed
	_check("Volver a Orme tras morir, por el camino: %.0f s corriendo (≤ 40 s)" % seconds, by_road > 0 and seconds <= 40.0)

	var lit: int = 0
	for node in get_tree().get_nodes_in_group("lanterns"):
		var spot: Vector3 = Relief.to_plan((node as Node3D).global_position) - Vector3.UP * 2.35
		if [Vector3.ZERO, Vector3(1.5, 0, 0), Vector3(-1.5, 0, 0)].any(func(d: Vector3) -> bool: return WalkGrid.reached(reach, spot + d)):
			lit += 1
	_check("Los farolillos (%d) están junto al camino" % lit, lit == RiverCityLayout.LANTERNS.size())

	_art()

	player.global_position = Vector3(0.0, dam + 0.1, 215.5)
	player.reset_physics_interpolation()
	await get_tree().create_timer(0.4).timeout
	_check("La presa aguanta a Kael", player.is_on_floor())
	_sounds(player)
	player.push = Vector3(16.0, 0.0, 0.0)
	await get_tree().create_timer(2.5).timeout
	_check("Caer al río mata", player.is_dead())
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _art() -> void:
	var wheels: Array[Node] = get_tree().get_nodes_in_group("mill_wheels")
	_check("Cuatro ruedas de molino", wheels.size() == 4)
	var homes: int = RiverCityLayout.HOUSES.size()
	_check("En cada casa de la plaza vive alguien: humo y dos velas", find_children("*", "SmokeColumn", true, false).size() >= homes and get_tree().get_nodes_in_group("lit_windows").size() == homes * 2)


## La música y los sonidos propios (sintéticos: tools/gen_music.py y gen_sounds.py), y las voces de los nuevos.
func _sounds(player: Player) -> void:
	for sound: String in ["creak", "bell"]:
		_check("Suena: %s" % sound, ResourceLoader.exists("res://assets/audio/sfx/%s_1.wav" % sound) and Sfx.VOLUMES.has(StringName(sound)))
	var base: float = (load("res://assets/audio/music/pass_explore.wav") as AudioStream).get_length()
	_check("La música de la ciudad dura como la del Paso (encaja la tensión)", absf(base - (load("res://assets/audio/music/river_explore.wav") as AudioStream).get_length()) < 0.01)
	_check("Las dos fases de Orme duran lo mismo", absf((load(OrmeYard.MUSIC[0]) as AudioStream).get_length() - (load(OrmeYard.MUSIC[1]) as AudioStream).get_length()) < 0.01)
	var workers: Array = get_tree().get_nodes_in_group("enemies").filter(func(e: Enemy) -> bool: return e.display_name in ["Ballestero", "Zapador"])
	_check("Ballesteros y zapadores hablan como gente del taller (%d)" % workers.size(), not workers.is_empty() and workers.all(func(e: Enemy) -> bool: return e.voice == &"worker"))
	var bell := get_tree().root.find_child("WaterBell", true, false) as WaterBell
	var at: Vector3 = player.global_position
	player.global_position = Relief.to_world(RiverCityLayout.PLAZA_FIRE)
	bell.ring()
	_check("La campana del agua suena", bell.rung == 1)
	Story.mark_heard(StoryMarks.BOSS_ORME)
	bell.ring()
	_check("Sin Orme, nadie la toca", bell.rung == 1)
	player.global_position = at



func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
