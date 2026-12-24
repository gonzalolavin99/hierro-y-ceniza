class_name Outfit
extends RefCounted
## Lo que lleva encima cada personaje para reconocerlo solo por la silueta a 15 m (docs/16_GUIA_DE_ESTILO.md §3 y
## docs/15 §G, 7d): el soldado, yelmo redondo con ala; el lancero, casco cónico de hierro; el arquero, capucha y aljaba;
## el bandido, pañuelo y una sola hombrera; Varga, su capa; Bram, collar de hierro con la llave; Ilse, capucha y capa claras. Kael, cuero y pizarra, sin brillos: pelo oscuro, una hombrera a la
## derecha (en la izquierda va Frank), cinturón, brazales y botas. Piezas simples
## provisionales, colgadas de los huesos, con los colores de StylePalette.

const KINDS: Array[StringName] = [&"soldier", &"spearman", &"archer", &"bandit", &"varga", &"bram", &"trapper", &"shield_guard", &"ilse", &"boy"]
## Los de Kael y Dov van aparte: no son enemigos.
const KAEL: StringName = &"kael"
const DOV: StringName = &"dov"

## Lo cosido de cada tipo, una malla por hueso: la comparten todos los que visten igual. [malla, sitio, colores]
static var _closet: Dictionary[StringName, Dictionary] = {}
static var _pieces: Dictionary[StringName, Array] = {}


static func dress(body: Mannequin, kind: StringName) -> void:
	if kind == &"":
		return
	if not _closet.has(kind):
		_pieces = {}
		_cut(body, kind)
		_closet[kind] = _sew()
	for bone in _closet[kind]:
		var sewn: Array = _closet[kind][bone]
		var piece := MeshInstance3D.new()
		piece.mesh = sewn[0]
		piece.position = sewn[1]
		piece.set_meta("colors", sewn[2])
		piece.add_to_group("outfit")
		piece.visibility_range_end = FarDetail.OUTFIT
		if (sewn[0] as Mesh).get_aabb().get_longest_axis_size() < FarDetail.NO_SHADOW_UNDER:
			piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.bone_attachment(Bones.name(bone)).add_child(piece)
	match kind:  # Lo que se mueve solo.
		&"varga":
			_cape(body, StylePalette.RUST, 9, 0.4, 0.75, 0.15)
		&"ilse":
			_cape(body, StylePalette.ASH, 6, 0.38, 0.62, 0.21)
		DOV:
			_cape(body, StylePalette.SLATE, 7, 0.4, 0.6, 0.23)
		&"shield_guard":
			_shield(body)


## Las piezas de cada uno, apuntadas por hueso.
static func _cut(body: Mannequin, kind: StringName) -> void:
	match kind:
		&"soldier":  # Yelmo redondo con ala, hombreras de hierro y faldón; la faja, del color de la capitana.
			_piece(&"Head", _ball(0.15), StylePalette.SLATE, Vector3(0, 0.13, 0))
			_piece(&"Head", _tube(0.235, 0.235, 0.025), StylePalette.SLATE_DARK, Vector3(0, 0.15, 0))
			_piece(&"Neck", _ring(0.07, 0.13), StylePalette.EARTH, Vector3(0, 0.02, 0))
			for side: float in [-1.0, 1.0]:
				_piece(&"Spine2", _ball(0.095), StylePalette.SLATE, Vector3(side * 0.17, 0.13, 0))
			_skirt(StylePalette.EARTH, 0.3)
			_piece(&"Hips", _block(Vector3(0.09, 0.3, 0.02)), StylePalette.RUST, Vector3(0.09, -0.07, 0.2), Vector3(-0.2, 0, 0))
			_limbs(body, StylePalette.LEATHER, StylePalette.LEATHER)
		&"spearman":  # Casco cónico de hierro, cota larga y clara.
			_piece(&"Head", _tube(0.035, 0.155, 0.22), StylePalette.SLATE, Vector3(0, 0.25, 0))
			_piece(&"Head", _tube(0.155, 0.17, 0.09), StylePalette.SLATE_DARK, Vector3(0, 0.1, -0.02))
			_piece(&"Spine2", _tube(0.09, 0.2, 0.16), StylePalette.SLATE_DARK, Vector3(0, 0.15, 0), Vector3.ZERO, Vector3(1, 1, 0.8))
			_skirt(StylePalette.SLATE, 0.42)
			_limbs(body, StylePalette.SLATE_DARK, StylePalette.LEATHER)
		&"archer":  # Capucha y aljaba; ligero.
			_piece(&"Head", _ball(0.165), StylePalette.MOSS, Vector3(0, 0.12, -0.035))
			_piece(&"Head", _tube(0.0, 0.13, 0.28), StylePalette.MOSS, Vector3(0, 0.17, -0.2), Vector3(-1.9, 0, 0))
			_piece(&"Spine2", _tube(0.06, 0.05, 0.5), StylePalette.LEATHER, Vector3(0.05, 0.08, -0.2), Vector3(0, 0, 0.45))
			_piece(&"Spine2", _tube(0.045, 0.045, 0.14), StylePalette.BONE, Vector3(-0.09, 0.37, -0.2), Vector3(0, 0, 0.45))
			_piece(&"Spine2", _tube(0.08, 0.2, 0.14), StylePalette.MOSS, Vector3(0, 0.16, 0), Vector3.ZERO, Vector3(1, 1, 0.8))
			_skirt(StylePalette.LEATHER, 0.22)
			_limbs(body, StylePalette.LEATHER, StylePalette.EARTH)
		&"bandit":  # Pañuelo y una sola hombrera; nada a juego.
			_piece(&"Neck", _ring(0.075, 0.15), StylePalette.ASH, Vector3(0, 0.05, 0.01))
			_piece(&"Neck", _block(Vector3(0.12, 0.3, 0.03)), StylePalette.ASH, Vector3(0.05, -0.08, -0.16), Vector3(0.25, 0, 0.2))
			_piece(&"Head", _ball(0.125), StylePalette.EARTH, Vector3(0, 0.135, -0.02))
			_piece(&"Spine2", _ball(0.115), StylePalette.LEATHER, Vector3(0.18, 0.12, 0))
			_piece(&"Spine2", _block(Vector3(0.06, 0.5, 0.02)), StylePalette.LEATHER, Vector3(0, 0, 0.135), Vector3(0, 0, -0.6))
			_skirt(StylePalette.WOOD, 0.2)
			_piece(&"Hips", _block(Vector3(0.12, 0.13, 0.08)), StylePalette.EARTH, Vector3(0.17, 0.0, -0.05))
			_limbs(body, StylePalette.BONE, StylePalette.LEATHER)
		&"varga":  # Capa óxido, peto oscuro y hombreras iguales: la única con uniforme completo.
			_piece(&"Spine2", _block(Vector3(0.42, 0.07, 0.1)), StylePalette.RUST, Vector3(0, 0.14, -0.1))
			_piece(&"Spine2", _tube(0.185, 0.15, 0.3), StylePalette.SLATE_DARK, Vector3(0, 0.0, 0.0), Vector3.ZERO, Vector3(1, 1, 0.78))
			for side: float in [-1.0, 1.0]:
				_piece(&"Spine2", _ball(0.1), StylePalette.SLATE, Vector3(side * 0.18, 0.13, 0))
			_piece(&"Neck", _tube(0.085, 0.1, 0.07), StylePalette.SLATE, Vector3(0, 0.02, 0))
			_piece(&"Head", _ball(0.128), StylePalette.LEATHER, Vector3(0, 0.125, -0.025))
			_piece(&"Head", _ball(0.06), StylePalette.LEATHER, Vector3(0, 0.13, -0.16))
			_skirt(StylePalette.SLATE_DARK, 0.34)
			_piece(&"Hips", _tube(0.172, 0.178, 0.05), StylePalette.RUST, Vector3(0, 0.1, 0))
			_limbs(body, StylePalette.SLATE, StylePalette.SLATE)
		&"trapper":  # Capuchón de lana, rollo de cuerda en bandolera y polainas claras.
			_piece(&"Head", _tube(0.05, 0.17, 0.3), StylePalette.BONE, Vector3(0, 0.17, -0.02))
			_piece(&"Neck", _ring(0.07, 0.15), StylePalette.EARTH, Vector3(0, 0.03, 0))
			_piece(&"Spine2", _ring(0.13, 0.19), StylePalette.LEATHER, Vector3(0.0, 0.0, -0.17), Vector3(PI * 0.5, 0, 0))
			_piece(&"Hips", _tube(0.17, 0.2, 0.16), StylePalette.EARTH, Vector3(0, 0.02, 0))
			_skirt(StylePalette.EARTH, 0.28)
			_limbs(body, StylePalette.LEATHER, StylePalette.BONE)
		&"shield_guard":  # Capacete plano y un escudo de tablas alto, en el brazo izquierdo.
			_piece(&"Head", _tube(0.13, 0.15, 0.13), StylePalette.SLATE_DARK, Vector3(0, 0.18, 0))
			_piece(&"Neck", _ring(0.07, 0.14), StylePalette.BONE, Vector3(0, 0.03, 0))
			_piece(&"Spine2", _ball(0.105), StylePalette.SLATE_DARK, Vector3(-0.17, 0.13, 0))
			_skirt(StylePalette.SLATE, 0.32)
			_limbs(body, StylePalette.SLATE_DARK, StylePalette.LEATHER)
		&"ilse":  # Capucha y capa corta del color de la nieve vieja, cuello de piel y la aljaba en la cadera.
			_piece(&"Head", _ball(0.158), StylePalette.ASH, Vector3(0, 0.115, -0.03))
			_piece(&"Head", _tube(0.0, 0.12, 0.2), StylePalette.ASH, Vector3(0, 0.2, -0.13), Vector3(-1.1, 0, 0))
			_piece(&"Neck", _ring(0.07, 0.17), StylePalette.BONE, Vector3(0, 0.0, 0))
			_piece(&"Spine2", _tube(0.09, 0.22, 0.17), StylePalette.ASH, Vector3(0, 0.13, 0), Vector3.ZERO, Vector3(1, 1, 0.82))
			_piece(&"Spine2", _block(Vector3(0.05, 0.5, 0.02)), StylePalette.LEATHER, Vector3(0, -0.04, 0.135), Vector3(0, 0, 0.6))
			_piece(&"Hips", _tube(0.055, 0.045, 0.42), StylePalette.LEATHER, Vector3(-0.21, -0.06, -0.06), Vector3(-0.45, 0, 0))
			_piece(&"Hips", _tube(0.04, 0.04, 0.12), StylePalette.BONE, Vector3(-0.21, 0.16, -0.17), Vector3(-0.45, 0, 0))
			_skirt(StylePalette.LEATHER, 0.3)
			_limbs(body, StylePalette.LEATHER, StylePalette.BONE)
		&"boy":  # El muchacho: gorro de lana que le queda grande y una bufanda que le tejió alguien.
			_piece(&"Head", _ball(0.15), StylePalette.MOSS, Vector3(0, 0.15, -0.015))
			_piece(&"Head", _ring(0.115, 0.165), StylePalette.EARTH, Vector3(0, 0.12, -0.005))
			_piece(&"Neck", _ring(0.065, 0.155), StylePalette.WOOD, Vector3(0, 0.03, 0))
			_piece(&"Neck", _block(Vector3(0.1, 0.34, 0.03)), StylePalette.WOOD, Vector3(-0.07, -0.13, 0.15), Vector3(-0.1, 0, 0.1))
			_skirt(StylePalette.EARTH, 0.34)
			_limbs(body, StylePalette.EARTH, StylePalette.BONE)
		DOV:  # El veterano: canas, barba, la manta por los hombros y el mismo cuero que Kael.
			_piece(&"Head", _ball(0.128), StylePalette.ASH, Vector3(0, 0.125, -0.025))
			_piece(&"Head", _block(Vector3(0.12, 0.1, 0.06)), StylePalette.ASH, Vector3(0, 0.02, 0.085), Vector3(0.2, 0, 0))
			_piece(&"Neck", _ring(0.07, 0.15), StylePalette.SLATE, Vector3(0, 0.02, 0))
			_piece(&"Spine2", _tube(0.09, 0.24, 0.24), StylePalette.SLATE, Vector3(0, 0.1, 0), Vector3.ZERO, Vector3(1, 1, 0.82))
			_skirt(StylePalette.LEATHER, 0.24)
			_limbs(body, StylePalette.LEATHER, StylePalette.SLATE_DARK)
		KAEL:
			_piece(&"Head", _ball(0.13), StylePalette.LEATHER, Vector3(0, 0.125, -0.025))
			_piece(&"Head", _tube(0.03, 0.05, 0.1), StylePalette.LEATHER, Vector3(0, 0.1, -0.15), Vector3(-0.7, 0, 0))
			_piece(&"Neck", _ring(0.07, 0.125), StylePalette.SLATE, Vector3(0, 0.02, 0))
			_piece(&"Spine2", _ball(0.105), StylePalette.SLATE_DARK, Vector3(-0.17, 0.13, 0))
			_piece(&"Spine2", _block(Vector3(0.07, 0.52, 0.02)), StylePalette.LEATHER, Vector3(0.0, 0.0, 0.135), Vector3(0, 0, 0.62))
			_piece(&"Hips", _tube(0.165, 0.175, 0.08), StylePalette.LEATHER, Vector3(0, 0.06, 0))
			_piece(&"Hips", _block(Vector3(0.09, 0.11, 0.06)), StylePalette.EARTH, Vector3(-0.15, 0.0, 0.08))
			_limbs(body, StylePalette.LEATHER, StylePalette.SLATE_DARK)
		&"bram":  # Collar de hierro con la llave, delantal de cuero y grilletes.
			_piece(&"Neck", _ring(0.09, 0.15), StylePalette.SLATE_DARK, Vector3(0, 0.03, 0.01))
			_piece(&"Spine2", _block(Vector3(0.025, 0.13, 0.02)), StylePalette.STEEL, Vector3(0, 0.02, 0.17))
			_piece(&"Spine2", _ring(0.018, 0.04), StylePalette.STEEL, Vector3(0, 0.11, 0.17), Vector3(PI * 0.5, 0, 0))
			_piece(&"Hips", _tube(0.18, 0.19, 0.07), StylePalette.LEATHER, Vector3(0, 0.08, 0))
			_piece(&"Hips", _block(Vector3(0.26, 0.4, 0.025)), StylePalette.LEATHER, Vector3(0, -0.12, 0.19), Vector3(-0.12, 0, 0))
			_limbs(body, StylePalette.SLATE_DARK, StylePalette.LEATHER)


## Faldón con su cinturón. Corto y con vuelo: deja correr a las piernas.
static func _skirt(color: Color, length: float) -> void:
	_piece(&"Hips", _tube(0.155, 0.17 + length * 0.22, length), color, Vector3(0, 0.08 - length * 0.5, 0), Vector3.ZERO, Vector3(1, 1, 0.86))
	_piece(&"Hips", _tube(0.165, 0.17, 0.06), StylePalette.LEATHER, Vector3(0, 0.07, 0))


## Brazales y botas.
static func _limbs(body: Mannequin, arms: Color, legs: Color) -> void:
	for side: StringName in [&"Left", &"Right"]:
		_sleeve(body, StringName(side + "ForeArm"), StringName(side + "Hand"), _tube(0.062, 0.05, 0.15), arms, 0.6)
		_sleeve(body, StringName(side + "Leg"), StringName(side + "Foot"), _tube(0.078, 0.062, 0.24), legs, 0.68)


## Capa que cuelga y se mueve (RibbonTail), desde los hombros.
static func _cape(body: Mannequin, color: Color, rows: int, top: float, bottom: float, behind: float) -> void:
	var clasp := Node3D.new()
	clasp.position = Vector3(0, 0.14, -behind)
	body.bone_attachment(Bones.name(&"Spine2")).add_child(clasp)
	var cape := RibbonTail.new()
	cape.name = "Cape"
	cape.make_cape(rows, 0.12, top, bottom)
	cape.setup(clasp, StylePalette.material(color))
	body.add_child(cape)


## Une las piezas de cada hueso en una sola malla: menos llamadas de dibujo, y cada tipo se cose una vez.
static func _sew() -> Dictionary:
	var sewn: Dictionary = {}
	for bone in _pieces:
		var at: Vector3 = (_pieces[bone][0][1] as Transform3D).origin
		var colors: Array[Color] = []
		for piece: Array in _pieces[bone]:
			piece[1] = Transform3D(Basis(), -at) * (piece[1] as Transform3D)
			colors.append(piece[2])
		sewn[bone] = [BlockBatch.merge(_pieces[bone]), at, colors]
	return sewn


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


static func _piece(bone: StringName, mesh: PrimitiveMesh, color: Color, at: Vector3, turn: Vector3 = Vector3.ZERO, stretch: Vector3 = Vector3.ONE) -> void:
	if not _pieces.has(bone):
		_pieces[bone] = []
	_pieces[bone].append([mesh, Transform3D(Basis.from_euler(turn) * Basis.from_scale(stretch), at), color])


## Pieza que envuelve un brazo o una pierna: va de `bone` a `child`, a la parte `along` del camino (0 a 1), mida lo que
## mida el hueso y mire hacia donde mire en el esqueleto. La parte de arriba del tubo queda del lado de `bone`.
static func _sleeve(body: Mannequin, bone: StringName, child: StringName, mesh: PrimitiveMesh, color: Color, along: float) -> void:
	var skeleton := body.bone_attachment(Bones.name(bone)).get_parent() as Skeleton3D
	var reach: Vector3 = skeleton.get_bone_rest(skeleton.find_bone(Bones.name(child))).origin
	var turn := Quaternion(Vector3.UP, -reach.normalized()) if reach.normalized().y < 0.999 else Quaternion(Vector3.RIGHT, PI)
	_piece(bone, mesh, color, reach * along, turn.get_euler())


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
