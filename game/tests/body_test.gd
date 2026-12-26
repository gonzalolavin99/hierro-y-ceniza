extends Node
## Prueba automática de los cuerpos (BodyMesh): cada personaje tiene el suyo, en una malla y dentro del límite de la
## guía de estilo, la malla del modelo original no se ve, y al moverse no se estira ni se rompe.
## Ejecutar: Godot --headless --path game res://tests/body_test.tscn

## Lo que puede crecer una arista (en m) antes de que se note un pellizco raro.
const MAX_GROWTH: float = 0.16
const MOVES: Array[StringName] = [&"slash_a", &"spin", &"leap", &"kneel", &"kick", &"bow_draw", &"block_hold"]

var _failures: int = 0


func _ready() -> void:
	for kind: StringName in BodyMesh.LOOKS:
		var who := (load("res://scenes/characters/mannequin.tscn") as PackedScene).instantiate() as Mannequin
		who.outfit = kind
		add_child(who)
		var skeleton := who.get_node("YBot/Skeleton3D") as Skeleton3D
		var made: Array[Node] = skeleton.get_children().filter(func(n: Node) -> bool: return n.is_in_group("bodies"))
		var others: Array[Node] = skeleton.get_children().filter(func(n: Node) -> bool: return n is MeshInstance3D and not n.is_in_group("bodies"))
		var body := made[0] as MeshInstance3D
		var points: PackedVector3Array = body.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var corners: Variant = body.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
		var triangles: int = ((corners as PackedInt32Array).size() if corners else points.size()) / 3
		if body.mesh.get_surface_count() > 1:  # La cabeza hecha con la lámina (docs/23) es otra superficie.
			triangles += (body.mesh.surface_get_arrays(1)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		var limit: int = 8000  # Con la cara esculpida (docs/21 §B).
		if kind in [&"varga", &"ilse", &"aren", &"bram", &"orme"]:
			limit = 9000  # Los jefes, uno solo en pantalla, pueden llevar más (hasta 15.000).
		if SculptedBody.has(kind):
			limit = 15500  # Esculpido con sus tres vistas: como un jefe, porque también es uno solo en pantalla.
		if HairRig.has(kind):
			limit = 16500  # La segunda fase (docs/24): cuello de una pieza, uñas y botas enteras.
		_check("%s: un cuerpo de %d triángulos, y el maniquí no se ve" % [kind, triangles],
				made.size() == (2 if HairRig.has(kind) else 1) and body.mesh.get_surface_count() == (2 if PortraitHead.has(kind) else 1) and triangles <= limit and others.all(func(n: MeshInstance3D) -> bool: return not n.visible))
		var weights: PackedFloat32Array = body.mesh.surface_get_arrays(0)[Mesh.ARRAY_WEIGHTS]
		var bad: int = 0
		for i in points.size():
			if absf(weights[i * 4] + weights[i * 4 + 1] + weights[i * 4 + 2] + weights[i * 4 + 3] - 1.0) > 0.01:
				bad += 1
		_check("…cada punto cuelga de sus huesos (%d mal)" % bad, bad == 0)
		var box: AABB = body.mesh.get_aabb()
		_check("…pisa el suelo y mide %.2f m" % box.size.y, absf(box.position.y) < 0.04 and box.size.y > 1.6 and box.size.y < 2.1)
		if kind in [&"kael", &"ilse"]:
			var worst: float = 0.0
			for move in MOVES:
				who.play_action(move, 0.0, 1.0, 0.0)
				for step in 6:
					await get_tree().create_timer(0.12).timeout
					worst = maxf(worst, _growth(skeleton, body))
			_check("…al moverse no se deforma (lo que más crece una arista: %.3f m)" % worst, worst < MAX_GROWTH)
		who.queue_free()
	await _life()
	await _far()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Vida (BodyLife): mira a los lados, no a su espalda, y durante un golpe el brazo apenas se mueve de su sitio.
func _life() -> void:
	var who := (load("res://scenes/characters/mannequin.tscn") as PackedScene).instantiate() as Mannequin
	who.outfit = &"kael"
	add_child(who)
	var skeleton := who.get_node("YBot/Skeleton3D") as Skeleton3D
	var head: int = skeleton.find_bone(Bones.name(&"Head"))
	var hold: BoneAttachment3D = who.bone_attachment(Bones.name(&"Head"))  # Ya con BodyLife aplicado.
	var turned: Array[float] = []
	for x: float in [-3.0, 3.0]:
		who.look_at_point(Vector3(x, 1.6, -3.0))  # El cuerpo mira a −Z.
		await get_tree().create_timer(0.8).timeout
		var turn: Basis = hold.global_basis * (skeleton.global_transform * skeleton.get_bone_global_rest(head)).basis.inverse()
		turned.append((turn * Vector3.FORWARD).x)
	_check("Gira la cabeza hacia lo que mira (%.2f y %.2f)" % turned, turned[0] < -0.3 and turned[1] > 0.3)
	who.look_at_point(Vector3(0.2, 1.6, 4.0))
	await get_tree().create_timer(0.8).timeout
	_check("…pero no hacia atrás", absf(who.life.head_yaw()) < 0.05)
	who.life.amount = 1.0
	who.look_at_point(Vector3(3.0, 1.6, -1.0))
	var tip: Array[Vector3] = []
	for alive: float in [0.0, 1.0]:
		who.life.amount = alive
		who.play_action(&"slash_a", 0.4, 0.0, 0.0)
		await get_tree().create_timer(0.6).timeout
		tip.append(who.weapon_tip())
	_check("Durante un golpe la punta de la espada se aparta poco (%.2f m)" % tip[0].distance_to(tip[1]), tip[0].distance_to(tip[1]) < 0.2)
	who.queue_free()


## Coloca los puntos como lo hace la gráfica y mide cuánto crece la arista que más crece.
func _growth(skeleton: Skeleton3D, body: MeshInstance3D) -> float:
	var arrays: Array = body.mesh.surface_get_arrays(0)
	var rest: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var turn: Array[Transform3D] = []
	for i in skeleton.get_bone_count():
		turn.append(skeleton.get_bone_global_pose(i) * body.skin.get_bind_pose(i))
	var posed := PackedVector3Array()
	for i in rest.size():
		var at := Vector3.ZERO
		for slot in 4:
			if weights[i * 4 + slot] > 0.0:
				at += turn[bones[i * 4 + slot]] * rest[i] * weights[i * 4 + slot]
		posed.append(at)
	var worst: float = 0.0
	var order: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] else PackedInt32Array(range(rest.size()))
	for i in range(0, order.size(), 3):
		for pair: Vector2i in [Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 0)]:
			var a: int = order[i + pair.x]
			var b: int = order[i + pair.y]
			worst = maxf(worst, posed[a].distance_to(posed[b]) - rest[a].distance_to(rest[b]))
	return worst


## De lejos se mueve a menos pasos, pero está igual de bien puesto y entre paso y paso no salta.
func _far() -> void:
	var camera := Camera3D.new()
	add_child(camera)
	camera.make_current()
	camera.position = Vector3(0.0, 1.5, 6.0)
	var who := (load("res://scenes/characters/mannequin.tscn") as PackedScene).instantiate() as Mannequin
	who.outfit = &"lira"
	who.weapon = Mannequin.Weapon.NONE
	add_child(who)
	who.at_ease(&"calm")
	await get_tree().create_timer(1.8).timeout
	var skeleton := who.get_node("YBot/Skeleton3D") as Skeleton3D
	var hand: Node3D = who.bone_attachment(Bones.name(&"LeftHand"))
	await get_tree().create_timer(0.1).timeout
	var near: Vector3 = hand.global_position
	var free: bool = skeleton.modifier_callback_mode_process == Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_IDLE
	camera.position.z = 40.0
	var jump: float = 0.0
	var last: Vector3 = near
	var moved: float = 0.0
	var until: int = Time.get_ticks_msec() + 2000
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		jump = maxf(jump, hand.global_position.distance_to(last))
		last = hand.global_position
		moved = maxf(moved, last.distance_to(near))
	_check("de lejos se calcula menos (de cerca no), la mano sigue en su sitio (se mueve %.4f m) y no salta (%.4f m)" % [moved, jump],
			free and skeleton.modifier_callback_mode_process == Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_MANUAL and moved > 0.0005 and moved < 0.06 and jump < 0.03)
	who.at_ease(&"")
	await get_tree().process_frame
	await get_tree().process_frame
	_check("…y en cuanto vuelve a la guardia, se calcula entero", skeleton.modifier_callback_mode_process == Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_IDLE)
	who.queue_free()
	camera.queue_free()


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
