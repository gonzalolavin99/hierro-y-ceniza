extends Node
## Prueba automática de la Frontera en bloques (Acto IV, docs/20): el nivel carga con sus piezas; los enemigos están
## sobre suelo firme; se llega a pie a todas partes; el atajo está cerrado hasta que Kael lo abre y deja la última
## fogata a un paso de Aren; no se sale del mapa.
## Ejecutar: Godot --headless --path game res://tests/frontier_test.tscn

const TEST_PATH: String = "user://save_frontier_test.json"
const MIN: Vector2 = Vector2(-56.0, -4.0)
const MAX: Vector2 = Vector2(36.0, 280.0)

var _failures: int = 0
var _grid: WalkGrid


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	add_child(load("res://scenes/levels/frontier.tscn").instantiate())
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
	_check("Kael empieza en el camino, de pie y mirando al sur", player.is_on_floor() and player.global_position.distance_to(FrontierLayout.START) < 1.0 and player.get_facing().z > 0.9)
	_check("Dos fogatas, un atajo y dos escondites", get_tree().get_nodes_in_group("campfires").size() == 2
			and get_tree().get_nodes_in_group("latched_gates").size() == 1 and get_tree().get_nodes_in_group("hidden_caches").size() == 2)
	var back := get_tree().root.find_child("ToRiverCity", true, false) as TravelPoint
	_check("Se puede volver a la Ciudad del Río", back.is_unlocked() and back.to_level == &"river_city" and GameInfo.LEVELS.has(&"frontier"))
	for zone: StringName in [FrontierLayout.mood_at(FrontierLayout.START), FrontierLayout.mood_at(FrontierLayout.YARD_AT)]:
		_check("Tiene su aire: %s" % zone, StylePalette.ZONES.has(zone) and ZoneAir.KINDS.has(zone))

	var misplaced: Array[String] = []
	for enemy: Enemy in spawned:
		if not enemy.is_on_floor() or enemy.global_position.distance_to(spawned[enemy]) > 0.6:
			misplaced.append("%s %s→%s" % [enemy.display_name, spawned[enemy], enemy.global_position.snappedf(0.1)])
	_check("Todos los enemigos (%d) sobre suelo firme %s" % [spawned.size(), misplaced], misplaced.is_empty() and spawned.size() >= 11)
	var indoors: Array = spawned.keys().filter(func(e: Enemy) -> bool: return e.global_position.z > 197.0 and not e.boss)
	_check("En el Abrigo no hay soldados", indoors.is_empty())

	var road: float = FrontierLayout.ROAD_Y
	var reach: Dictionary = _grid.walk(FrontierLayout.START)
	var goals: Dictionary = {
		"la fogata de los carros": Vector3(-5, road, 10), "el escondite del camino": Vector3(-11, road, 35), "el Primer Alto": Vector3(0, 0, 60),
		"detrás de la empalizada": Vector3(0, 0, 80), "el Pinar": Vector3(0, 0, 110), "el carro volcado": FrontierLayout.REGISTER_AT + Vector3(3, 0, 0),
		"el escondite del Pinar": Vector3(23, 0, 133), "la última fogata": FrontierLayout.LAST_FIRE + Vector3(2, 0, 0), "la Puerta del Fuerte": Vector3(0, 0, 192),
		"el Abrigo": FrontierLayout.SHELTER_AT, "el Patio de Aren": FrontierLayout.YARD_AT, "el callejón del atajo": Vector3(28, 0, 200),
	}
	for label: String in goals:
		_check("Se llega a pie a %s" % label, WalkGrid.reached(reach, goals[label]))
	_check("Se puede entrar en las tiendas", WalkGrid.reached(reach, Vector3(-13, 0, 216)) and WalkGrid.reached(reach, Vector3(14, 0, 217)))
	for out: Vector3 in [Vector3(0, road, -3), Vector3(-24, 0, 80), Vector3(34, 0, 180), Vector3(0, 0, 276), Vector3(-26, 0, 215), Vector3(24, 0, 230)]:
		_check("No se sale del mapa por %s" % out, not WalkGrid.reached(reach, out))

	var gate_at: Vector3 = FrontierLayout.SHORTCUT_AT
	_check("El atajo empieza cerrado", _grid.blocked(gate_at + Vector3(-2.5, 1.0, 0.0), gate_at + Vector3(2.5, 1.0, 0.0)))
	var gate := get_tree().get_first_node_in_group("latched_gates") as LatchedGate
	Story.mark_heard(gate.story_flag())
	Story.changed.emit()
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check("…y abierto se pasa", not _grid.blocked(gate_at + Vector3(-2.5, 1.0, 0.0), gate_at + Vector3(2.5, 1.0, 0.0)))
	_grid.walk(FrontierLayout.LAST_FIRE + Vector3(2.0, 0.0, 0.0))
	var outside: int = _grid.steps_to(gate_at + Vector3(3.0, 0.0, 0.0))
	_grid.walk(gate_at + Vector3(-2.0, 0.0, 0.0))
	var inside: int = _grid.steps_to(FrontierLayout.YARD_AT + Vector3(0.0, 0.0, 3.0 - FrontierLayout.YARD_HALF))
	var seconds: float = (outside + inside + 5) / player.sprint_speed
	_check("Volver a Aren tras morir, por el atajo: %.0f s corriendo (≤ 30 s)" % seconds, outside > 0 and inside > 0 and seconds <= 30.0)

	var lit: int = 0
	for node in get_tree().get_nodes_in_group("lanterns"):
		var spot: Vector3 = (node as Node3D).global_position - Vector3.UP * 2.35
		if [Vector3.ZERO, Vector3(1.5, 0, 0), Vector3(-1.5, 0, 0)].any(func(d: Vector3) -> bool: return WalkGrid.reached(reach, spot + d)):
			lit += 1
	_check("Los farolillos (%d) están junto al camino" % lit, lit == FrontierLayout.LANTERNS.size())
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
