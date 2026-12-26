extends Node
## Prueba automática de lo que NO se dibuja (rendimiento): los muros grandes tapan, lo pequeño y el suelo no; el nivel
## crea su malla de oclusión dentro de los muros; y de lejos no se pintan los detalles pequeños, pero sí lo que guía.
## Ejecutar: Godot --headless --path game res://tests/occluders_test.tscn

var _failures: int = 0


func _ready() -> void:
	var some := Occluders.new()
	some.add(Vector3.ZERO, Vector3(8.0, 4.0, 0.6))
	_check("Un muro tapa", some.boxes == 1)
	some.add(Vector3.ZERO, Vector3(60.0, 0.4, 60.0))
	some.add(Vector3.ZERO, Vector3(0.3, 4.0, 0.3))
	some.add(Vector3.ZERO, Vector3(1.0, 1.0, 1.0))
	_check("El suelo, un poste y una caja no", some.boxes == 1)
	_check("La oclusión está encendida en el proyecto", ProjectSettings.get_setting("rendering/occlusion_culling/use_occlusion_culling", false))

	var level: Node = load("res://scenes/levels/iron_pass.tscn").instantiate()
	add_child(level)
	await get_tree().create_timer(0.5).timeout
	var node := level.find_child("Occluders", true, false) as OccluderInstance3D
	var points: PackedVector3Array = (node.occluder as ArrayOccluder3D).get_vertices() if node else PackedVector3Array()
	_check("El Paso tiene %d muros que tapan" % (points.size() / 8), points.size() >= 8 * 20)

	# Cada caja, dentro de algo sólido: su centro choca con el nivel.
	var space: PhysicsDirectSpaceState3D = (level as Node3D).get_world_3d().direct_space_state
	var inside: int = 0
	for i in range(0, points.size(), 8):
		var center := Vector3.ZERO
		for k in 8:
			center += points[i + k] / 8.0
		var query := PhysicsPointQueryParameters3D.new()
		query.position = center
		if not space.intersect_point(query, 1).is_empty():
			inside += 1
	_check("…y todos están dentro de muros de verdad (%d)" % inside, inside == points.size() / 8)

	var clothes: Array[Node] = get_tree().get_nodes_in_group("outfit")
	_check("La ropa pequeña no se pinta de lejos (%d piezas)" % clothes.size(), clothes.all(func(n: Node) -> bool: return (n as GeometryInstance3D).visibility_range_end > 30.0))
	var bodies: int = 0  # Los que van de una pieza se aligeran de lejos (FarMesh).
	var lighter: int = 0
	for one: Node in get_tree().get_nodes_in_group("enemies"):
		for part: MeshInstance3D in one.find_children("*", "MeshInstance3D", true, false):
			if part.mesh is ArrayMesh and part.skin != null and part.visible and part.mesh.get_surface_count() > 0:
				bodies += 1
				lighter += 1 if (part.mesh.get("_surfaces")[0] as Dictionary).get("lods", []).size() > 0 else 0
	_check("Los cuerpos de una pieza se aligeran de lejos (%d de %d)" % [lighter, bodies], bodies > 10 and lighter >= bodies * 0.9)
	var guides: Array[Node] = get_tree().get_nodes_in_group("lanterns")
	for fire in get_tree().get_nodes_in_group("campfires") + get_tree().get_nodes_in_group("braziers"):
		guides.append_array(fire.find_children("*", "MeshInstance3D", true, false))
	_check("Lo que guía (faroles, fogatas, braseros) se ve al menos a 80 m", guides.all(func(n: Node) -> bool: return (n as GeometryInstance3D).visibility_range_end == 0.0 or (n as GeometryInstance3D).visibility_range_end >= 80.0))
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
