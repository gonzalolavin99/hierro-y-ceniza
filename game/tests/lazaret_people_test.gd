extends Node
## Prueba automática de los enfermos que salen del lazareto al caer Bram: salen los cuatro, bajan por la rampa sin
## atravesar muros ni cajas y sin flotar, y al final se van. Ejecutar: Godot --headless --path game res://tests/lazaret_people_test.tscn

var _failures: int = 0


func _ready() -> void:
	SaveGame.path = "user://save_lazaret_people_test.json"
	add_child(load("res://scenes/levels/iron_pass.tscn").instantiate())
	await get_tree().create_timer(0.5).timeout
	var yard := find_child("BramYard", true, false) as BramYard
	_check("Con Bram en pie no sale nadie", yard.people == null)
	yard._move_doors(BramYard.DOOR_OPEN, 0.0)
	var group := LazaretPeople.new()
	yard.add_child(group)
	Engine.time_scale = 6.0
	var probe := CapsuleShape3D.new()
	probe.radius = 0.25
	probe.height = 1.2
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = probe
	query.collision_mask = 1
	var space := get_viewport().world_3d.direct_space_state
	var most: int = 0
	var stuck: Array[Vector3] = []
	var floating: Array[Vector3] = []
	var lowest: float = 9.0
	var real: int = Time.get_ticks_msec()
	while is_instance_valid(group) and Time.get_ticks_msec() - real < 40000:
		var here: Array = group.people.filter(func(p: Variant) -> bool: return is_instance_valid(p))
		most = maxi(most, here.size())
		for p: Villager in here:
			var at: Vector3 = p.global_position
			lowest = minf(lowest, Relief.to_plan(at).y)
			query.transform.origin = at + Vector3.UP * 1.0
			if not space.intersect_shape(query, 1).is_empty():
				stuck.append(at.snappedf(0.1))
			var ray := PhysicsRayQueryParameters3D.create(at + Vector3.UP, at + Vector3.DOWN * 0.3, 1)
			if space.intersect_ray(ray).is_empty():
				floating.append(at.snappedf(0.1))
		await get_tree().physics_frame
	Engine.time_scale = 1.0
	_check("Salen los cuatro (%d)" % most, most == 4)
	_check("No atraviesan nada (%s)" % [stuck.slice(0, 3)], stuck.is_empty())
	_check("Pisan el suelo todo el camino (%s)" % [floating.slice(0, 3)], floating.is_empty())
	_check("Bajan la rampa hacia el valle (%.1f m)" % lowest, lowest < 0.2)
	_check("Y se van", not is_instance_valid(group))
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
