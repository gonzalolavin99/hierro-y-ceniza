extends Node
## Prueba automática de las siluetas (docs/16 §3, docs/15 §G 7d): cada tipo de enemigo lleva lo suyo, distinto de los
## demás y con colores de la paleta; la capa de Varga no se le mete en el cuerpo.
## Ejecutar: Godot --headless --path game res://tests/outfit_test.tscn

const SCENES: Dictionary = {&"soldier": "training_soldier", &"spearman": "spearman", &"archer": "archer",
	&"bandit": "bandit", &"varga": "varga", &"bram": "bram", &"trapper": "trapper", &"shield_guard": "shield_guard", &"ilse": "ilse", &"boy": "mountain_boy", &"crossbowman": "crossbowman", &"sapper": "sapper", &"orme": "orme", &"hornblower": "corneta", &"aren": "aren"}

var _failures: int = 0


func _ready() -> void:
	var seen: Array[String] = []
	var x: float = 0.0
	for kind in Outfit.KINDS:
		var enemy := (load("res://scenes/enemies/%s.tscn" % SCENES[kind]) as PackedScene).instantiate() as Enemy
		enemy.position.x = x
		x += 3.0
		add_child(enemy)
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
		enemy.body.process_mode = Node.PROCESS_MODE_ALWAYS
		var pieces: Array[Node] = enemy.body.find_children("*", "MeshInstance3D", true, false).filter(func(n: Node) -> bool: return n.is_in_group("outfit"))
		var look: String = str(pieces.map(func(n: Node) -> String: return "%s%s" % [(n as MeshInstance3D).mesh.get_class(), (n as MeshInstance3D).mesh.get_aabb().size]))
		_check("%s: %d piezas, distintas de los demás" % [kind, pieces.size()], enemy.body.outfit == kind and (PaintedBody.has(kind) or SculptedBody.has(kind) or (not pieces.is_empty() and look not in seen)))
		seen.append(look)
		_check("…con colores de la paleta", pieces.all(func(n: Node) -> bool: return _colors(n).all(func(c: Color) -> bool: return StylePalette.has(c))))
		if kind == &"varga":
			await get_tree().create_timer(1.0).timeout
			var cape := enemy.body.find_child("Cape", true, false) as RibbonTail
			var back: Vector3 = enemy.model.global_basis.z.normalized()  # El modelo mira a −Z.
			_check("La capa cuelga por la espalda y no llega al suelo (%.2f m)" % cape.points[-1].y,
					cape.points[-1].y > 0.05 and cape.points[-1].y < 0.8 and (cape.points[-1] - enemy.global_position).dot(back) > 0.1)
	# Kael: brazales y botas entre las articulaciones, no en el muslo ni en el hombro.
	var kael := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as Player
	kael.position.x = x
	add_child(kael)
	await get_tree().create_timer(0.3).timeout
	var worn: Array[Node] = kael.body.find_children("*", "MeshInstance3D", true, false).filter(func(n: Node) -> bool: return n.is_in_group("outfit"))
	var sewn: int = worn.reduce(func(sum: int, n: Node) -> int: return sum + _colors(n).size(), 0)
	if PaintedBody.has(&"kael"):  # Su ropa es la de la lámina: va en el cuerpo, no en piezas.
		_check("Kael lleva la ropa de su lámina", worn.is_empty())
		print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
		get_tree().quit(_failures)
		return
	_check("Kael va vestido (%d piezas en %d mallas) con la paleta" % [sewn, worn.size()], sewn >= 8 and worn.all(func(n: Node) -> bool: return _colors(n).all(func(c: Color) -> bool: return StylePalette.has(c))))
	for pair: Array in [[&"LeftLeg", &"LeftFoot"], [&"RightForeArm", &"RightHand"]]:
		var from: Node3D = kael.body.bone_attachment(Bones.name(pair[0]))
		var to: Vector3 = kael.body.bone_attachment(Bones.name(pair[1])).global_position
		await get_tree().process_frame
		await get_tree().process_frame
		to = kael.body.bone_attachment(Bones.name(pair[1])).global_position
		var piece := from.get_children().filter(func(n: Node) -> bool: return n.is_in_group("outfit"))[0] as Node3D
		var length: float = from.global_position.distance_to(to)
		_check("…%s: la pieza va entre las dos articulaciones" % pair[0], piece.global_position.distance_to(from.global_position) + piece.global_position.distance_to(to) < length * 1.1)
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


## Los colores con los que se cosió una pieza; el escudo, que va suelto, el de su material.
static func _colors(piece: Node) -> Array:
	if piece.has_meta("colors"):
		return piece.get_meta("colors")
	if (piece as MeshInstance3D).mesh is ArrayMesh:  # Sacado de la lámina: sin colores de la paleta.
		return []
	return [(((piece as MeshInstance3D).mesh as PrimitiveMesh).material as StandardMaterial3D).albedo_color]


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
