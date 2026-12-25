extends Node
## Prueba automática de la Montaña Alta en bloques (Hito 11): el nivel carga con todas sus piezas; los enemigos están
## sobre suelo firme; se llega a pie del inicio a cada zona, por los dos puentes; el atajo está cerrado hasta que Kael
## quita la tranca y acorta la vuelta; caerse a un barranco mata y el morral no se queda en el fondo.
## Ejecutar: Godot --headless --path game res://tests/mountain_test.tscn

const TEST_PATH: String = "user://save_mountain_test.json"
const MIN: Vector2 = Vector2(-30.0, -175.0)
const MAX: Vector2 = Vector2(38.0, 104.0)

var _failures: int = 0
var _grid: WalkGrid


func _ready() -> void:
	SaveGame.path = TEST_PATH
	SaveGame.force_active = true
	SaveGame.erase()
	add_child(load("res://scenes/levels/high_mountain.tscn").instantiate())
	var enemies: Array[Enemy] = []
	var spawned: Dictionary = {}
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		enemy.aggro_range = 0.0
		enemy.state_machine.transition_to(&"Idle", {"wait": 1000.0})
		enemies.append(enemy)
		spawned[enemy] = enemy.global_position
	Squad.sleep_distance = 0.0
	Squad.update_sleep()
	await get_tree().create_timer(1.5).timeout
	_grid = WalkGrid.new(get_viewport().world_3d.direct_space_state, MIN, MAX)
	var player := get_tree().get_first_node_in_group("player") as Player
	_check("Kael empieza en el Puerto, de pie y mirando al norte", player.is_on_floor() and player.global_position.distance_to(HighMountainLayout.START) < 1.0 and player.get_facing().z < -0.9)
	_sounds()
	_art()
	_check("Dos fogatas", get_tree().get_nodes_in_group("campfires").size() == 2)
	_check("Un atajo", get_tree().get_nodes_in_group("latched_gates").size() == 1)
	_check("Tres escondites", get_tree().get_nodes_in_group("hidden_caches").size() == 3)
	_check("Se puede volver al Paso", get_tree().root.find_child("ToIronPass", true, false) != null)
	var road := get_tree().root.find_child("ToRiver", true, false) as TravelPoint
	_check("El camino que guarda Ilse está atrancado", not road._is_open())
	Story.mark_heard(StoryMarks.BOSS_ILSE)
	_check("…y sin ella lleva a la Ciudad del Río", road.is_unlocked() and road.to_level == &"river_city" and GameInfo.LEVELS.has(road.to_level))
	Story.reset()

	var misplaced: Array[String] = []
	for enemy in enemies:
		if not enemy.is_on_floor() or enemy.global_position.distance_to(spawned[enemy]) > 0.6:
			misplaced.append("%s %s→%s" % [enemy.display_name, spawned[enemy], enemy.global_position.snappedf(0.1)])
	_check("Todos los enemigos (%d) sobre suelo firme %s" % [enemies.size(), misplaced], misplaced.is_empty())

	var refuge: float = HighMountainLayout.REFUGE_Y
	var high: float = HighMountainLayout.HIGH_Y
	var reach: Dictionary = _grid.walk(HighMountainLayout.START)
	var goals: Dictionary = {
		"la fogata del Puerto": Vector3(-6, 0, 91), "el Mirador": Vector3(0, refuge, 34), "el otro lado del puente 1": Vector3(0, refuge, 0),
		"el pozo del pueblo": Vector3(1, refuge, -17), "la fogata del pueblo": Vector3(-6, refuge, -37),
		"el escondite tras las casas": Vector3(-21, refuge, -16), "el Colladito": Vector3(0, high, -68),
		"el fondo del Colladito": Vector3(-14, high, -86), "el otro lado del puente 2": Vector3(6, high, -115),
		"el rellano": Vector3(0, high, -126), "la Atalaya": Vector3(0, high, -152), "el fondo de la Atalaya": Vector3(14, high, -168),
	}
	for label: String in goals:
		_check("Se llega a pie a %s" % label, WalkGrid.reached(reach, goals[label]))
	_check("No se sale del mapa por el sur", not WalkGrid.reached(reach, Vector3(0, 0, 103)))
	var door_from := Vector3(14.0, high + 1.0, -122.0)
	var door_to := Vector3(20.0, high + 1.0, -122.0)
	_check("El atajo empieza cerrado", _grid.blocked(door_from, door_to))
	var far: Vector3 = Vector3(0, high, -131)
	var fire: Vector3 = HighMountainLayout.REFUGE_FIRE + Vector3(2, 0, 0)
	_grid.walk(fire)
	var by_road: int = _grid.steps_to(far)
	var to_gate: int = _grid.steps_to(Vector3(19, high, -122))
	var gate := get_tree().get_first_node_in_group("latched_gates") as LatchedGate
	_check("El atajo lo abre Kael solo", not gate.needs_frank and gate.passage)
	Story.mark_heard(gate.story_flag())
	Story.changed.emit()
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check("…y abierto se pasa", not _grid.blocked(door_from, door_to))
	_grid.walk(Vector3(19, high, -122))
	var by_gate: int = to_gate + _grid.steps_to(far)
	_check("Con el atajo se llega a la Atalaya desde la fogata (%d m; por el camino %d)" % [by_gate, by_road], to_gate > 0 and by_gate > to_gate)
	var seconds: float = by_gate / player.sprint_speed
	_check("Volver a Ilse tras morir: %.0f s corriendo (≤ 40 s)" % seconds, seconds <= 40.0)

	# Las luces, junto al camino.
	var lit: int = 0
	for node in get_tree().get_nodes_in_group("lanterns"):
		var spot: Vector3 = Relief.to_plan((node as Node3D).global_position) - Vector3.UP * 2.35
		if WalkGrid.reached(reach, spot) or WalkGrid.reached(reach, spot + Vector3(1.5, 0, 0)) or WalkGrid.reached(reach, spot - Vector3(1.5, 0, 0)):
			lit += 1
	_check("Los farolillos (%d) están junto al camino" % lit, lit == get_tree().get_nodes_in_group("lanterns").size() and lit >= 12)

	await _fall(player)
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _fall(player: Player) -> void:
	player.xp = 50
	player.global_position = Relief.to_world(Vector3(0.0, HighMountainLayout.REFUGE_Y + 0.1, 12.0))
	player.reset_physics_interpolation()
	await get_tree().create_timer(0.4).timeout
	_check("El puente aguanta a Kael", player.is_on_floor())
	player.push = Vector3(11.0, 0.0, 0.0)  # Un empujón que lo saca del puente.
	await get_tree().create_timer(2.2).timeout
	_check("Caerse del puente mata", player.is_dead())
	var bag := get_tree().get_first_node_in_group("xp_satchels") as XpSatchel
	_check("…y el morral queda arriba, en el puente", bag != null and Relief.to_plan(bag.global_position).distance_to(Vector3(0.0, HighMountainLayout.REFUGE_Y, 12.0)) < 2.6)
	await get_tree().create_timer(2.5).timeout
	_check("…y Kael vuelve al Puerto", not player.is_dead() and player.global_position.distance_to(HighMountainLayout.START) < 1.5)


## Los sonidos y la música de la montaña existen (sintéticos: tools/gen_sounds.py y gen_music.py).
func _sounds() -> void:
	for sound: String in ["step_snow", "snare_snap", "snare_set", "bow"]:
		_check("Suena: %s" % sound, ResourceLoader.exists("res://assets/audio/sfx/%s_1.wav" % sound) and Sfx.VOLUMES.has(StringName(sound)))
	var base: float = (load("res://assets/audio/music/pass_explore.wav") as AudioStream).get_length()
	var own: float = (load("res://assets/audio/music/mountain_explore.wav") as AudioStream).get_length()
	_check("La música de la montaña dura como la del Paso (encaja la tensión)", absf(base - own) < 0.01)
	var one: float = (load(IlseArena.MUSIC[0]) as AudioStream).get_length()
	_check("Las dos fases de Ilse duran lo mismo", absf(one - (load(IlseArena.MUSIC[1]) as AudioStream).get_length()) < 0.01)
	var ambience := get_tree().get_first_node_in_group("ambience") as Ambience
	_check("Suena la suya, y hay murmullo en las casas", ambience.explore.stream != null and ambience.explore_track.begins_with("mountain") and ambience.murmurs.size() == HighMountainLayout.HOUSES.size())
	_check("La nieve suena a nieve", LevelLayout._surface_of(LevelLayout.SNOW) == &"snow")


## El arte no estorba: los adornos no chocan ni tapan un cepo, el pueblo se ve habitado y cada zona tiene su aire.
func _art() -> void:
	var houses: int = HighMountainLayout.HOUSES.size()
	_check("Humo en cada chimenea y dos velas por casa", find_children("*", "SmokeColumn", true, false).size() == houses and get_tree().get_nodes_in_group("lit_windows").size() == houses * 2)
	_check("El pueblo tiene su propia luz, y la Atalaya la suya", HighMountainLayout.mood_at(Vector3(0, 5, -20)) == &"refugio" and HighMountainLayout.mood_at(Vector3(0, 11, -150)) == &"atalaya" and HighMountainLayout.mood_at(HighMountainLayout.START) == &"montana")
	var air := find_children("*", "ZoneAir", true, false)[0] as ZoneAir
	_check("Nieva: %s" % [air.clouds.keys()], air.clouds.size() == 3 and air.clouds.keys().all(func(z: StringName) -> bool: return StylePalette.ZONES.has(z)))
	var covered: Array[Vector3] = []
	var points := PackedVector3Array()
	for blocks in get_tree().get_nodes_in_group("level_blocks"):
		points.append_array(((blocks as MeshInstance3D).mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	for snare: Node3D in get_tree().get_nodes_in_group("snares"):
		for point in points:
			var from: Vector3 = point - snare.global_position
			if from.y > 0.08 and from.y < 1.0 and Vector2(from.x, from.z).length() < 0.6:
				covered.append(snare.global_position)
				break
	_check("Ningún adorno tapa un cepo %s" % [covered], covered.is_empty())


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
