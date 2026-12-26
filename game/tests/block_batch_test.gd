extends Node
## Prueba automática de las piezas del nivel fundidas (BlockBatch): pocas mallas, con todas las piezas dentro, en su
## sitio, con las normales hacia fuera y su color.
## Ejecutar: Godot --headless --path game res://tests/block_batch_test.tscn

var _failures: int = 0


func _ready() -> void:
	var batch := BlockBatch.new()
	var box := BoxMesh.new()
	box.size = Vector3(2.0, 2.0, 2.0)
	batch.add(box, Transform3D(Basis(Vector3.UP, 0.4), Vector3(5.0, 1.0, 5.0)), Color.RED)
	batch.add(box, Transform3D(Basis().scaled(Vector3(1.0, 2.0, 1.0)), Vector3(12.0, 2.0, 5.0)), Color.BLUE)
	batch.add(box, Transform3D(Basis(), Vector3(100.0, 1.0, 5.0)), Color.GREEN)
	var holder := Node3D.new()
	add_child(holder)
	_check("Tres piezas en dos trozos de mapa: dos mallas", batch.pieces == 3 and batch.build(holder) == 2 and holder.get_child_count() == 2)
	var mesh := (holder.get_child(0) as MeshInstance3D).mesh as ArrayMesh
	var data: Array = mesh.surface_get_arrays(0)
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var colors: PackedColorArray = data[Mesh.ARRAY_COLOR]
	_check("Con todos sus vértices (%d)" % points.size(), points.size() == 48)
	var outward := true
	for i in points.size():
		var center: Vector3 = Vector3(5.0, 1.0, 5.0) if i < 24 else Vector3(12.0, 2.0, 5.0)
		outward = outward and normals[i].dot(points[i] - center) > 0.5 and is_equal_approx(snappedf(normals[i].length(), 0.01), 1.0)
	_check("Las normales miran hacia fuera (también la estirada)", outward)
	_check("Cada pieza con su color", Color(colors[0], 1.0).is_equal_approx(Color.RED) and Color(colors[47], 1.0).is_equal_approx(Color.BLUE))

	var cloth := BlockBatch.new()
	cloth.cloth(Vector3(3.0, 2.0, 3.0), Vector2(1.0, 1.5), Color.GRAY)
	var line := Node3D.new()
	add_child(line)
	cloth.build(line)
	var bounds: AABB = (line.get_child(0) as MeshInstance3D).mesh.get_aabb()
	_check("Una tela cuelga hacia abajo desde su borde", is_equal_approx(bounds.end.y, 2.0) and is_equal_approx(bounds.position.y, 0.5))

	var level: Node = load("res://scenes/levels/iron_pass.tscn").instantiate()
	add_child(level)
	await get_tree().create_timer(0.3).timeout
	var blocks: int = get_tree().get_nodes_in_group("level_blocks").size()
	# Cada puerta que se abre lleva las suyas (la hoja y el marco).
	_check("El Paso entero cabe en pocas mallas (%d)" % blocks, blocks > 5 and blocks < 80)
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
