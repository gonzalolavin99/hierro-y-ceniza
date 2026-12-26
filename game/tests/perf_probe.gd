extends Node
## Herramienta: mide los FPS con ventana, en la GPU real.
## Godot --path game res://tests/perf_probe.tscn                → el escenario de pruebas
## Godot --path game res://tests/perf_probe.tscn -- iron_pass   → ese nivel, zona por zona (o high_mountain, river_city, frontier)
## Con FIGHT=1, peleando: los cuatro enemigos más cercanos atacan a Kael, que no muere, y él da tajos.
## Mide sin vsync (lo que da de sí la tarjeta): FPS medio, peor fotograma, llamadas de dibujo y memoria de vídeo.

## Por nivel: [nombre, dónde se pone Kael (se baja al suelo de verdad), hacia dónde mira (grados)].
const ZONES: Dictionary[String, Array] = {
	"iron_pass": [
		["Camino (tutorial)", Vector3(0, 0.4, 130), 180.0],
		["Arco → aldea", Vector3(0, 5.6, 82), 180.0],
		["Aldea (centro)", Vector3(0, 7.5, 50), 180.0],
		["Bosque", Vector3(-3, 14, -6), 180.0],
		["Pie de la rampa", Vector3(0, 16.5, -44), 180.0],
		["Fortaleza (patio)", Vector3(0, 20.5, -88), 180.0],
		["Patio de Varga", Vector3(72, 20.5, -125), 90.0],
	],
	"high_mountain": [
		["Llegada", Vector3(0, 0, 90), 180.0],
		["Primera subida", Vector3(0, 12, 40), 180.0],
		["Segundo campamento", Vector3(-6, 17, -33), 180.0],
		["Puesto de arriba", Vector3(0, 25, -72), 180.0],
		["Jefe del final", Vector3(0, 31, -148), 180.0],
	],
	"river_city": [
		["Llegada", Vector3(0, 22.4, 4), 0.0],
		["Calles", Vector3(-4, 11, 60), 0.0],
		["Segundo campamento", Vector3(-7, 7, 106), 0.0],
		["Junto al río", Vector3(0, 2, 146), 0.0],
		["Patio de abajo", Vector3(0, 4, 208), 0.0],
		["Jefe del final", Vector3(0, 6, 252), 0.0],
	],
	"frontier": [
		["Llegada", Vector3(0, 0, 4), 0.0],
		["Primer puesto", Vector3(0, 9, 62), 0.0],
		["Campamento del medio", Vector3(0, 5, 115), 0.0],
		["Puerta", Vector3(0, 10, 180), 0.0],
		["Jefe del final", Vector3(0, 15, 248), 0.0],
	],
}
const SECONDS: float = 3.0


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var level: String = args[0] if not args.is_empty() and ZONES.has(args[0]) else "test_level"
	SaveGame.path = "user://save_perf_probe.json"
	add_child(load("res://scenes/levels/%s.tscn" % level).instantiate())
	get_window().size = Vector2i(1920, 1080)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
	await get_tree().create_timer(2.0).timeout
	print("GPU: %s" % RenderingServer.get_video_adapter_name())
	if not ZONES.has(level):
		_print_line("Escenario de pruebas", await _measure())
		get_tree().quit()
		return
	var player := get_tree().get_first_node_in_group("player") as Player
	var lows: Array[float] = []
	for zone: Array in ZONES[level]:
		player.set_spawn(floor_near(self, zone[1]), zone[2])
		player.respawn()
		if OS.get_environment("FIGHT") != "":
			_fight(player)
			await get_tree().create_timer(1.5).timeout
		await get_tree().create_timer(1.0).timeout
		if absf(player.global_position.y - (zone[1] as Vector3).y) > 4.0:
			print("OJO: en «%s» Kael no está en el suelo (%s)" % [zone[0], player.global_position])
		var result: Dictionary = await _measure()
		_print_line(zone[0], result)
		lows.append(result["fps"])
	print("PEOR ZONA: %.0f FPS medio" % lows.min())
	get_tree().quit()


## El suelo más cercano a la altura apuntada.
static func floor_near(from: Node, at: Vector3) -> Vector3:
	var ray := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 3.0, at + Vector3.DOWN * 8.0, 1)
	var hit: Dictionary = from.get_viewport().world_3d.direct_space_state.intersect_ray(ray)
	return (hit["position"] as Vector3) + Vector3.UP * 0.05 if not hit.is_empty() else at


func _measure() -> Dictionary:
	var frames: int = 0
	var start: int = Time.get_ticks_usec()
	var worst: float = 0.0
	var last: int = start
	var draws: float = 0.0
	while Time.get_ticks_usec() - start < int(SECONDS * 1_000_000):
		await get_tree().process_frame
		var now: int = Time.get_ticks_usec()
		worst = maxf(worst, (now - last) / 1000.0)
		last = now
		frames += 1
		draws = maxf(draws, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var seconds: float = (Time.get_ticks_usec() - start) / 1_000_000.0
	return {"fps": frames / seconds, "worst": worst, "draws": draws,
			"vram": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
			"enemies": get_tree().get_nodes_in_group("enemies").size()}


func _print_line(label: String, r: Dictionary) -> void:
	print("%-22s FPS medio=%.0f  peor fotograma=%.1f ms  llamadas de dibujo=%d  VRAM=%.0f MB  enemigos=%d" % [
		label, r["fps"], r["worst"], r["draws"], r["vram"], r["enemies"]])


## Trae a los cuatro más cercanos junto a Kael y los pone a pelear.
func _fight(player: Player) -> void:
	var near: Array = get_tree().get_nodes_in_group("enemies").filter(func(e: Enemy) -> bool: return not e.is_dead())
	near.sort_custom(func(a: Enemy, b: Enemy) -> bool:
		return a.global_position.distance_squared_to(player.global_position) < b.global_position.distance_squared_to(player.global_position))
	for i in mini(4, near.size()):
		var enemy := near[i] as Enemy
		enemy.global_position = floor_near(self, player.global_position + Vector3(2.4, 0.0, 0.0).rotated(Vector3.UP, TAU * i / 4.0 + 0.6))
		enemy.reset_physics_interpolation()
		enemy.aggro_range = 12.0
	if not has_meta("fighting"):
		set_meta("fighting", true)
		var beat := Timer.new()
		beat.wait_time = 0.45
		beat.timeout.connect(func() -> void:
			player.health.heal(9999.0)
			Input.action_press("attack")
			get_tree().create_timer(0.1).timeout.connect(func() -> void: Input.action_release("attack")))
		add_child(beat)
		beat.start()
