extends Node
## Lo que se añade al Paso de Hierro en PassLife no estorba: nadie queda metido dentro y los caminos de la fortaleza
## siguen libres a la altura del cuerpo. Ejecutar: Godot --headless --path game res://tests/pass_life_test.tscn

const Y: float = IronPassLayout.FORT_Y
## Por aquí se tiene que poder andar en línea recta: del portón a Bram, al atajo y al patio de Varga.
const WAYS: Array = [
	[Vector3(0, Y, -70), Vector3(0, Y, -90)], [Vector3(0, Y, -90), Vector3(-18, Y, -120)],
	[Vector3(0, Y, -90), Vector3(28, Y, -86)], [Vector3(0, Y, -90), Vector3(28, Y, -125)],
	[Vector3(0, 0.1, 78), Vector3(0, 0.1, 24)],
]
var _failures: int = 0


func _ready() -> void:
	SaveGame.path = "user://test_pass_life.json"
	add_child(load("res://scenes/levels/iron_pass.tscn").instantiate())
	await get_tree().create_timer(1.0).timeout
	var space := get_viewport().world_3d.direct_space_state
	var body := CapsuleShape3D.new()
	body.radius = 0.38
	body.height = 1.4
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = body
	query.collision_mask = 1
	for enemy: Node3D in get_tree().get_nodes_in_group("enemies"):
		query.transform.origin = enemy.global_position + Vector3.UP * 1.15
		_check("%s no está dentro de nada" % enemy.name, space.intersect_shape(query, 1).is_empty())
	for way: Array in WAYS:
		var blocked: Array[String] = []
		for i in 80:
			query.transform.origin = Relief.to_world((way[0] as Vector3).lerp(way[1], i / 79.0)) + Vector3.UP * 1.15
			if not space.intersect_shape(query, 1).is_empty():
				blocked.append(str(query.transform.origin.round()))
		_check("Camino libre de %s a %s %s" % [way[0], way[1], blocked.slice(0, 3)], blocked.is_empty())
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _check(what: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", what])
	if not ok:
		_failures += 1
