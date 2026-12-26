extends Node
## Prueba automática del aire de cada zona (ZoneAir) y de los braseros de la fortaleza.
## Ejecutar: Godot --headless --path game res://tests/zone_air_test.tscn

var _failures: int = 0


func _ready() -> void:
	SaveGame.path = "user://save_zone_air_test.json"
	add_child(load("res://scenes/levels/iron_pass.tscn").instantiate())
	for node in get_tree().get_nodes_in_group("enemies"):
		(node as Enemy).aggro_range = 0.0
	await _wait(0.4)
	var player := get_tree().get_first_node_in_group("player") as Player
	var air := find_children("*", "ZoneAir", true, false)[0] as ZoneAir
	for place: Array in [[&"aldea", Vector3(0, 6.3, 60)], [&"bosque", Vector3(-3, 15, -6)], [&"fortaleza", Vector3(0, 20.6, -92)]]:
		player.global_position = place[1]
		await _wait(0.4)
		var on: Array = air.clouds.keys().filter(func(z: StringName) -> bool: return air.clouds[z].emitting)
		_check("En %s solo flota lo suyo %s" % [place[0], on], on == [place[0]])
	_check("Va con la cámara", air.global_position.distance_to(get_viewport().get_camera_3d().global_position) < 0.5)
	var total: int = 0
	for zone in air.clouds:
		total += air.clouds[zone].amount
	_check("Son pocas (%d entre las tres zonas)" % total, total <= 120)
	var braziers: Array[Node] = get_tree().get_nodes_in_group("braziers")
	_check("Hay braseros en la fortaleza (%d)" % braziers.size(), braziers.size() >= 4 and braziers.all(func(b: Node) -> bool: return (b as Node3D).global_position.y > 3.9))
	var brazier := braziers[0] as Brazier
	var first: float = brazier.light.light_energy
	await _wait(0.15)
	_check("Su luz tiembla, sin apagarse", brazier.light.light_energy != first and brazier.light.light_energy > Brazier.ENERGY * 0.6)
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
