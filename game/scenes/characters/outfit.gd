class_name Outfit
extends RefCounted
## Lo que lleva encima cada personaje para reconocerlo solo por la silueta a 15 m (docs/16_GUIA_DE_ESTILO.md §3 y
## docs/15 §G, 7d): el soldado, yelmo redondo con ala; el lancero, casco cónico de hierro; el arquero, capucha y aljaba;
## el bandido, pañuelo y una sola hombrera; Varga, su capa; Bram, collar de hierro con la llave. Kael, cuero y pizarra, sin brillos: pelo oscuro, una hombrera a la
## derecha (en la izquierda va Frank), cinturón, brazales y botas. Piezas simples
## provisionales, colgadas de los huesos, con los colores de StylePalette.

const KINDS: Array[StringName] = [&"soldier", &"spearman", &"archer", &"bandit", &"varga", &"bram", &"trapper", &"shield_guard"]
## El de Kael va aparte: no es un enemigo.
const KAEL: StringName = &"kael"


static func dress(body: Mannequin, kind: StringName) -> void:
	match kind:
		&"soldier":
			_piece(body, &"Head", _ball(0.15), StylePalette.SLATE, Vector3(0, 0.13, 0))
			_piece(body, &"Head", _tube(0.235, 0.235, 0.025), StylePalette.SLATE_DARK, Vector3(0, 0.15, 0))
		&"spearman":
			_piece(body, &"Head", _tube(0.035, 0.155, 0.22), StylePalette.SLATE, Vector3(0, 0.25, 0))
			_piece(body, &"Head", _tube(0.155, 0.17, 0.09), StylePalette.SLATE_DARK, Vector3(0, 0.1, -0.02))
		&"archer":
			_piece(body, &"Head", _ball(0.165), StylePalette.MOSS, Vector3(0, 0.12, -0.035))
			_piece(body, &"Head", _tube(0.0, 0.13, 0.28), StylePalette.MOSS, Vector3(0, 0.17, -0.2), Vector3(-1.9, 0, 0))
			_piece(body, &"Spine2", _tube(0.06, 0.05, 0.5), StylePalette.LEATHER, Vector3(0.05, 0.08, -0.2), Vector3(0, 0, 0.45))
			_piece(body, &"Spine2", _tube(0.045, 0.045, 0.14), StylePalette.BONE, Vector3(-0.09, 0.37, -0.2), Vector3(0, 0, 0.45))
		&"bandit":
			_piece(body, &"Neck", _ring(0.075, 0.15), StylePalette.ASH, Vector3(0, 0.05, 0.01))
			_piece(body, &"Neck", _block(Vector3(0.12, 0.3, 0.03)), StylePalette.ASH, Vector3(0.05, -0.08, -0.16), Vector3(0.25, 0, 0.2))
			_piece(body, &"Spine2", _ball(0.115), StylePalette.LEATHER, Vector3(0.18, 0.12, 0))
		&"varga":
			_piece(body, &"Spine2", _block(Vector3(0.42, 0.07, 0.1)), StylePalette.RUST, Vector3(0, 0.14, -0.1))
			var clasp := Node3D.new()
			clasp.position = Vector3(0, 0.14, -0.15)
			body.bone_attachment(Bones.name(&"Spine2")).add_child(clasp)
			var cape := RibbonTail.new()
			cape.name = "Cape"
			cape.make_cape(9, 0.12, 0.4, 0.75)
			cape.setup(clasp, StylePalette.material(StylePalette.RUST))
			body.add_child(cape)
		&"trapper":  # Capuchón de lana, rollo de cuerda en bandolera y un cepo a la espalda.
			_piece(body, &"Head", _tube(0.05, 0.17, 0.3), StylePalette.BONE, Vector3(0, 0.17, -0.02))
			_piece(body, &"Spine2", _ring(0.13, 0.19), StylePalette.LEATHER, Vector3(0.0, 0.0, -0.17), Vector3(PI * 0.5, 0, 0))
			_piece(body, &"Hips", _tube(0.17, 0.2, 0.16), StylePalette.EARTH, Vector3(0, 0.02, 0))
		&"shield_guard":  # Capacete plano y un escudo de tablas alto, en el brazo izquierdo.
			_piece(body, &"Head", _tube(0.13, 0.15, 0.13), StylePalette.SLATE_DARK, Vector3(0, 0.18, 0))
			_shield(body)
		KAEL:
			_piece(body, &"Head", _ball(0.13), StylePalette.LEATHER, Vector3(0, 0.125, -0.025))
			_piece(body, &"Head", _tube(0.03, 0.05, 0.1), StylePalette.LEATHER, Vector3(0, 0.1, -0.15), Vector3(-0.7, 0, 0))
			_piece(body, &"Neck", _ring(0.07, 0.125), StylePalette.SLATE, Vector3(0, 0.02, 0))
			_piece(body, &"Spine2", _ball(0.105), StylePalette.SLATE_DARK, Vector3(-0.17, 0.13, 0))
			_piece(body, &"Spine2", _block(Vector3(0.07, 0.52, 0.02)), StylePalette.LEATHER, Vector3(0.0, 0.0, 0.135), Vector3(0, 0, 0.62))
			_piece(body, &"Hips", _tube(0.165, 0.175, 0.08), StylePalette.LEATHER, Vector3(0, 0.06, 0))
			_piece(body, &"Hips", _block(Vector3(0.09, 0.11, 0.06)), StylePalette.EARTH, Vector3(-0.15, 0.0, 0.08))
			for side: StringName in [&"Left", &"Right"]:
				_sleeve(body, StringName(side + "ForeArm"), StringName(side + "Hand"), _tube(0.062, 0.05, 0.15), StylePalette.LEATHER, 0.6)
				_sleeve(body, StringName(side + "Leg"), StringName(side + "Foot"), _tube(0.078, 0.062, 0.24), StylePalette.SLATE_DARK, 0.68)
		&"bram":
			_piece(body, &"Neck", _ring(0.09, 0.15), StylePalette.SLATE_DARK, Vector3(0, 0.03, 0.01))
			_piece(body, &"Spine2", _block(Vector3(0.025, 0.13, 0.02)), StylePalette.STEEL, Vector3(0, 0.02, 0.17))
			_piece(body, &"Spine2", _ring(0.018, 0.04), StylePalette.STEEL, Vector3(0, 0.11, 0.17), Vector3(PI * 0.5, 0, 0))


## Escudo de tablas en el brazo izquierdo. Va colgado del cuerpo, no del hueso, para que tape siempre el frente.
static func _shield(body: Mannequin) -> void:
	var board := MeshInstance3D.new()
	var mesh := _block(Vector3(0.62, 0.95, 0.06))
	mesh.material = StylePalette.material(StylePalette.WOOD)
	board.mesh = mesh
	board.name = "Shield"
	board.add_to_group("outfit")
	var holder := ShieldHolder.new()
	holder.body = body
	holder.add_child(board)
	body.add_child(holder)


static func _piece(body: Mannequin, bone: StringName, mesh: PrimitiveMesh, color: Color, at: Vector3, turn: Vector3 = Vector3.ZERO) -> void:
	mesh.material = StylePalette.material(color)
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.position = at
	piece.rotation = turn
	piece.add_to_group("outfit")
	piece.visibility_range_end = FarDetail.OUTFIT
	if mesh.get_aabb().get_longest_axis_size() < FarDetail.NO_SHADOW_UNDER:
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.bone_attachment(Bones.name(bone)).add_child(piece)


## Pieza que envuelve un brazo o una pierna: va de `bone` a `child`, a la parte `along` del camino (0 a 1), mida lo que
## mida el hueso y mire hacia donde mire en el esqueleto. La parte de arriba del tubo queda del lado de `bone`.
static func _sleeve(body: Mannequin, bone: StringName, child: StringName, mesh: PrimitiveMesh, color: Color, along: float) -> void:
	var skeleton := body.bone_attachment(Bones.name(bone)).get_parent() as Skeleton3D
	var reach: Vector3 = skeleton.get_bone_rest(skeleton.find_bone(Bones.name(child))).origin
	var turn := Quaternion(Vector3.UP, -reach.normalized()) if reach.normalized().y < 0.999 else Quaternion(Vector3.RIGHT, PI)
	_piece(body, bone, mesh, color, reach * along, turn.get_euler())


static func _ball(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	return mesh


static func _tube(top: float, bottom: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 1
	return mesh


static func _ring(inner: float, outer: float) -> TorusMesh:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 12
	mesh.ring_segments = 6
	return mesh


static func _block(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh
