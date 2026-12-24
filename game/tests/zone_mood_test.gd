extends Node
## Prueba automática de la niebla y la luz por zona (docs/16 §5): cada zona del Paso tiene las suyas y cambian poco a
## poco. Ejecutar: Godot --headless --path game res://tests/zone_mood_test.tscn

var _failures: int = 0


func _ready() -> void:
	SaveGame.path = "user://save_zone_mood_test.json"
	add_child(load("res://scenes/levels/iron_pass.tscn").instantiate())
	await _wait(0.5)
	var player := get_tree().get_first_node_in_group("player") as Player
	var mood := find_child("ZoneMood", true, false) as ZoneMood
	var world := find_child("WorldEnvironment", true, false) as WorldEnvironment
	_check("Se empieza con la niebla de la aldea", mood.zone == &"aldea" and _is(world, &"aldea"))
	player.process_mode = Node.PROCESS_MODE_DISABLED
	player.global_position = Vector3(-3, 0, -6)
	await _wait(0.3)
	_check("Al entrar en el bosque no cambia de golpe", mood.zone == &"bosque" and not _is(world, &"bosque"))
	Engine.time_scale = 5.0
	await _wait(8.0)
	_check("…pero acaba en la del bosque, la más densa", _is(world, &"bosque") and world.environment.fog_density > 0.015)
	player.global_position = Vector3(0, 4, -90)
	await _wait(8.0)
	_check("La fortaleza, fría", _is(world, &"fortaleza") and world.environment.fog_light_color.b > world.environment.fog_light_color.r)
	var far: Color = mood.mountains._materials[0].albedo_color
	_check("Las montañas del fondo toman su color, algo más oscuras", far.b > far.r and far.v < world.environment.fog_light_color.v)
	_check("El sendero del atajo no pasa por el bosque", ZoneMood.zone_at(Vector3(38, 0, 0)) == &"aldea")
	Engine.time_scale = 1.0
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _is(world: WorldEnvironment, zone: StringName) -> bool:
	var fog: Color = world.environment.fog_light_color
	var wanted: Color = StylePalette.ZONES[zone][0]
	return Vector3(fog.r - wanted.r, fog.g - wanted.g, fog.b - wanted.b).length() < 0.02


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
