class_name Outfit
extends RefCounted
## Lo que lleva encima cada personaje para reconocerlo solo por la silueta a 15 m (docs/16_GUIA_DE_ESTILO.md §3 y
## docs/15 §G, 7d): el soldado, yelmo redondo con ala; el lancero, casco cónico de hierro; el arquero, capucha y aljaba;
## el bandido, pañuelo y una sola hombrera; Varga, su capa; Bram, collar de hierro con la llave; Ilse, capucha y capa claras. Kael, cuero y pizarra, sin brillos: pelo oscuro, una hombrera a la
## derecha (en la izquierda va Frank), cinturón, brazales y botas. Piezas simples
## provisionales, colgadas de los huesos, con los colores de StylePalette.

const KINDS: Array[StringName] = [&"soldier", &"spearman", &"archer", &"bandit", &"varga", &"bram", &"trapper", &"shield_guard", &"ilse", &"boy", &"crossbowman", &"sapper", &"orme", &"hornblower", &"aren"]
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
			_cape(body, StylePalette.RUST, 10, 0.5, 0.86, 0.15)
		&"ilse":
			_cape(body, StylePalette.ASH, 6, 0.44, 0.6, 0.13, 0.12)
		DOV:
			_cape(body, StylePalette.SLATE, 9, 0.4, 0.84, 0.17, 0.1)
		&"old_kael":
			_cape(body, StylePalette.EARTH, 9, 0.42, 0.84, 0.17, -0.04)
		&"shield_guard", &"aren":
			_shield(body)


## Las piezas de cada uno, apuntadas por hueso.
static func _cut(body: Mannequin, kind: StringName) -> void:
	if SculptedBody.has(kind) and kind != &"orme":  # Todo lo suyo va ya en la malla (docs/24).
		return
	if PaintedBody.has(kind):  # Su ropa ya está pintada (docs/23); aquí, solo lo que hace bulto.
		match kind:
			&"varga":
				for side: float in [-1.0, 1.0]:
					_pauldron(0.1, StylePalette.IRON, side * 0.18, 0.13)
				_piece(&"Neck", _tube(0.082, 0.098, 0.07), StylePalette.IRON, Vector3(0, 0.02, 0))
			&"ilse":  # La aljaba, a la espalda, por encima de la capa.
				var lean := Vector3(0, 0, 0.5)
				var axis: Vector3 = Basis.from_euler(lean).y
				var middle := Vector3(-0.06, 0.02, -0.215)
				_piece(&"Spine2", _tube(0.056, 0.042, 0.42), StylePalette.LEATHER, middle, lean)
				_piece(&"Spine2", _tube(0.059, 0.059, 0.028), StylePalette.EARTH, middle + axis * 0.2, lean)
				for i in 5:
					var off := Vector3(cos(i * 1.257), 0, sin(i * 1.257)) * 0.028
					_piece(&"Spine2", _tube(0.004, 0.004, 0.12), StylePalette.WOOD, middle + axis * 0.26 + off, lean)
					_piece(&"Spine2", _block(Vector3(0.022, 0.055, 0.004)), StylePalette.BONE, middle + axis * (0.29 + 0.01 * (i % 2)) + off, lean + Vector3(0, i * 0.9, 0))
			&"aren":
				_pauldron(0.108, StylePalette.IRON, -0.17, 0.13)
			&"orme":  # Las gafas de alambre y la tiza en la oreja (la ballesta de mano va en la malla).
				for side: float in [-1.0, 1.0]:
					_piece(&"Head", _ring(0.0172, 0.0194), StylePalette.SLATE_DARK, Vector3(side * 0.0315, 0.1065, 0.1165), Vector3(PI * 0.5, side * 0.1, 0))
					var hinge := Vector3(side * 0.064, 0.11, 0.108)
					var temple := Vector3(side * 0.093, 0.113, 0.05)
					var ear := Vector3(side * 0.104, 0.116, -0.02)
					for rod: Array in [[hinge, temple], [temple, ear]]:
						var way: Vector3 = rod[1] - rod[0]
						_piece(&"Head", _block(Vector3(0.0022, 0.0022, way.length())), StylePalette.SLATE_DARK, (rod[0] + rod[1]) * 0.5, Basis.looking_at(way).get_euler())
					_piece(&"Head", _block(Vector3(0.016, 0.0024, 0.0024)), StylePalette.SLATE_DARK, Vector3(side * 0.0575, 0.11, 0.1105), Vector3(0, side * 0.35, 0))
				_piece(&"Head", _block(Vector3(0.028, 0.0024, 0.0024)), StylePalette.SLATE_DARK, Vector3(0, 0.113, 0.1195))
				_piece(&"Head", _tube(0.0052, 0.0052, 0.04), StylePalette.BONE, Vector3(-0.112, 0.133, 0.012), Vector3(1.05, 0, 0.1))
		return
	match kind:
		&"soldier":  # Yelmo redondo con ala, hombreras de hierro y faldón; la faja, del color de la capitana.
			_piece(&"Head", _dome(0.112), StylePalette.SLATE, Vector3(0, 0.16, -0.004), Vector3.ZERO, Vector3(0.95, 1.12, 1.04))
			_piece(&"Head", _tube(0.108, 0.19, 0.036), StylePalette.SLATE_DARK, Vector3(0, 0.158, 0))
			_piece(&"Head", _tube(0.115, 0.117, 0.018), StylePalette.LEATHER, Vector3(0, 0.183, -0.003))
			_piece(&"Head", _tube(0.006, 0.02, 0.03), StylePalette.SLATE_DARK, Vector3(0, 0.295, -0.004))
			for side: float in [-1.0, 1.0]:
				_pauldron(0.095, StylePalette.SLATE, side * 0.17, 0.13)
			_limbs(body, StylePalette.LEATHER, StylePalette.LEATHER)
		&"hornblower":  # El corneta: gorro de paño con vuelta y el cuerno a la cadera (el de tocar es cosa suya).
			_piece(&"Head", _dome(0.114), StylePalette.EARTH, Vector3(0, 0.17, -0.008), Vector3(-0.08, 0, 0), Vector3(1.02, 1.05, 1.1))
			_piece(&"Head", _ring(0.092, 0.126), StylePalette.BONE, Vector3(0, 0.166, -0.004), Vector3(-0.08, 0, 0), Vector3(1, 1.3, 1.07))
			_limbs(body, StylePalette.SLATE_DARK, StylePalette.LEATHER)
		&"spearman":  # Casco cónico de hierro, cota larga y clara.
			_piece(&"Head", _dome(0.114), StylePalette.SLATE, Vector3(0, 0.17, -0.002), Vector3.ZERO, Vector3(0.94, 1.0, 1.04))
			_piece(&"Head", _tube(0.01, 0.07, 0.085), StylePalette.SLATE, Vector3(0, 0.298, -0.002))
			_piece(&"Head", _block(Vector3(0.02, 0.075, 0.012)), StylePalette.SLATE_DARK, Vector3(0, 0.122, 0.119))
			_piece(&"Head", _tube(0.112, 0.114, 0.03), StylePalette.SLATE_DARK, Vector3(0, 0.162, -0.002), Vector3.ZERO, Vector3(0.96, 1.0, 1.05))
			_limbs(body, StylePalette.SLATE_DARK, StylePalette.LEATHER)
		&"archer":  # Capucha y aljaba; ligero.
			_piece(&"Spine2", _tube(0.06, 0.05, 0.5), StylePalette.LEATHER, Vector3(0.05, 0.08, -0.2), Vector3(0, 0, 0.45))
			_piece(&"Spine2", _tube(0.045, 0.045, 0.14), StylePalette.BONE, Vector3(-0.09, 0.37, -0.2), Vector3(0, 0, 0.45))
			_limbs(body, StylePalette.LEATHER, StylePalette.EARTH)
		&"bandit":  # Pañuelo y una sola hombrera; nada a juego.
			_pauldron(0.115, StylePalette.LEATHER, 0.18, 0.12)
			_limbs(body, StylePalette.BONE, StylePalette.LEATHER)
		&"varga":  # Capa óxido, peto oscuro y hombreras iguales: la única con uniforme completo.
			_piece(&"Spine2", _block(Vector3(0.42, 0.07, 0.1)), StylePalette.RUST, Vector3(0, 0.14, -0.1))
			_piece(&"Spine2", _tube(0.185, 0.15, 0.3), StylePalette.SLATE_DARK, Vector3(0, 0.0, 0.0), Vector3.ZERO, Vector3(1, 1, 0.78))
			for side: float in [-1.0, 1.0]:
				_pauldron(0.1, StylePalette.SLATE, side * 0.18, 0.13)
			_piece(&"Neck", _tube(0.085, 0.1, 0.07), StylePalette.SLATE, Vector3(0, 0.02, 0))
			_limbs(body, StylePalette.SLATE, StylePalette.SLATE)
		&"trapper":  # Capuchón de lana, rollo de cuerda en bandolera y polainas claras.
			_piece(&"Spine2", _ring(0.13, 0.19), StylePalette.LEATHER, Vector3(0.0, 0.0, -0.17), Vector3(PI * 0.5, 0, 0))
			_limbs(body, StylePalette.LEATHER, StylePalette.BONE)
		&"shield_guard":  # Capacete plano y un escudo de tablas alto, en el brazo izquierdo.
			_piece(&"Head", _dome(0.112), StylePalette.SLATE_DARK, Vector3(0, 0.165, -0.002), Vector3.ZERO, Vector3(0.96, 0.8, 1.05))
			_piece(&"Head", _tube(0.114, 0.12, 0.028), StylePalette.SLATE, Vector3(0, 0.16, -0.002), Vector3.ZERO, Vector3(0.96, 1.0, 1.05))
			_piece(&"Head", _block(Vector3(0.17, 0.09, 0.014)), StylePalette.SLATE_DARK, Vector3(0, 0.105, -0.125), Vector3(0.2, 0, 0))
			for side: float in [-1.0, 1.0]:  # Las carrilleras.
				_piece(&"Head", _block(Vector3(0.012, 0.11, 0.075)), StylePalette.SLATE_DARK, Vector3(side * 0.099, 0.098, -0.01))
			_pauldron(0.105, StylePalette.SLATE_DARK, -0.17, 0.13)
			_limbs(body, StylePalette.SLATE_DARK, StylePalette.LEATHER)
		&"crossbowman":  # Obrero de Orme: cofia acolchada, caja de virotes en la cadera y el gancho de tensar.
			_piece(&"Head", _dome(0.115), StylePalette.STRAW, Vector3(0, 0.158, -0.01), Vector3(-0.1, 0, 0), Vector3(1.05, 1.16, 1.19))
			_piece(&"Head", _ring(0.1, 0.128), StylePalette.LEATHER, Vector3(0, 0.156, -0.006), Vector3(-0.1, 0, 0), Vector3(1, 1.2, 1.08))
			_piece(&"Hips", _block(Vector3(0.09, 0.24, 0.16)), StylePalette.WOOD, Vector3(-0.22, -0.08, -0.03), Vector3(0, 0, 0.1))
			_piece(&"Hips", _block(Vector3(0.05, 0.1, 0.11)), StylePalette.BONE, Vector3(-0.21, 0.07, -0.03), Vector3(0, 0, 0.1))
			_piece(&"Hips", _block(Vector3(0.025, 0.16, 0.03)), StylePalette.SLATE_DARK, Vector3(0.07, -0.08, 0.17))
			_limbs(body, StylePalette.LEATHER, StylePalette.LEATHER)
		&"sapper":  # Obrero de Orme: casco de cuero con cubrenuca, yugo acolchado en los hombros y un rollo de cuerda.
			_piece(&"Head", _dome(0.118), StylePalette.LEATHER, Vector3(0, 0.15, -0.006), Vector3.ZERO, Vector3(1.0, 0.95, 1.06))
			_piece(&"Head", _block(Vector3(0.22, 0.13, 0.02)), StylePalette.LEATHER, Vector3(0, 0.08, -0.13), Vector3(0.35, 0, 0))
			_piece(&"Spine2", _tube(0.07, 0.07, 0.5), StylePalette.STRAW, Vector3(0, 0.17, -0.09), Vector3(0, 0, PI * 0.5))
			_piece(&"Hips", _ring(0.075, 0.115), StylePalette.STRAW, Vector3(-0.23, -0.1, 0.0), Vector3(0, 0, PI * 0.5))
			_limbs(body, StylePalette.SLATE_DARK, StylePalette.LEATHER)
		&"orme":  # El Ingeniero: gorra plana de paño, bufanda, un compás y un rollo de planos a la espalda.
			_piece(&"Head", _dome(0.115), StylePalette.EARTH, Vector3(0, 0.2, -0.014), Vector3(-0.06, 0, 0), Vector3(1.16, 0.95, 1.22))
			_piece(&"Head", _tube(0.12, 0.112, 0.045), StylePalette.EARTH.darkened(0.25), Vector3(0, 0.185, -0.004), Vector3.ZERO, Vector3(0.99, 1.0, 1.07))
			_piece(&"Head", _block(Vector3(0.17, 0.014, 0.08)), StylePalette.EARTH, Vector3(0, 0.172, 0.145), Vector3(0.18, 0, 0))
			for side: float in [-1.0, 1.0]:  # El compás, en el peto, y la regla plegable en el cinto.
				_piece(&"Spine2", _block(Vector3(0.012, 0.13, 0.01)), StylePalette.SLATE_DARK, Vector3(-0.055 + side * 0.017, -0.03, 0.19), Vector3(0, 0, side * 0.22))
			_piece(&"Spine2", _ball(0.014), StylePalette.SLATE, Vector3(-0.055, 0.035, 0.19))
			_piece(&"Hips", _block(Vector3(0.03, 0.26, 0.05)), StylePalette.STRAW, Vector3(0.2, -0.1, 0.02), Vector3(0, 0, 0.12))
			_piece(&"LeftForeArm", _block(Vector3(0.05, 0.26, 0.05)), StylePalette.WOOD, Vector3(0, 0.13, 0.075))  # La ballesta de mano.
			_piece(&"LeftForeArm", _block(Vector3(0.3, 0.025, 0.03)), StylePalette.SLATE_DARK, Vector3(0, 0.24, 0.09))
			_piece(&"Neck", _ring(0.05, 0.1), StylePalette.BONE, Vector3(0, 0.02, 0.005))
			_piece(&"Spine2", _tube(0.045, 0.045, 0.52), StylePalette.BONE, Vector3(0.02, 0.02, -0.17), Vector3(0, 0, 0.7))
			_limbs(body, StylePalette.SLATE, StylePalette.LEATHER)
		&"ilse":  # Esclavina y capa corta del color de la nieve vieja, cuello de piel y la aljaba en la cadera.
			_piece(&"Hips", _tube(0.055, 0.045, 0.42), StylePalette.LEATHER, Vector3(-0.21, -0.06, -0.06), Vector3(-0.45, 0, 0))
			_piece(&"Hips", _tube(0.04, 0.04, 0.12), StylePalette.BONE, Vector3(-0.21, 0.16, -0.17), Vector3(-0.45, 0, 0))
			_limbs(body, StylePalette.LEATHER, StylePalette.BONE)
		&"boy":  # El muchacho: gorro de lana que le queda grande y una bufanda que le tejió alguien.
			_piece(&"Head", _dome(0.116), StylePalette.MOSS, Vector3(0, 0.172, -0.01), Vector3(-0.12, 0, 0), Vector3(1, 1.15, 1.08))
			_piece(&"Head", _ring(0.088, 0.128), StylePalette.EARTH, Vector3(0, 0.168, -0.004), Vector3(-0.12, 0, 0), Vector3(1, 1.3, 1.06))
			_piece(&"Head", _ball(0.03), StylePalette.EARTH, Vector3(0, 0.305, -0.03))
			_limbs(body, StylePalette.EARTH, StylePalette.BONE)
		&"aren":  # El general: sin yelmo ni insignias. Vendas en los brazos y una vuelta de lino al cuello.
			_pauldron(0.108, StylePalette.SLATE_DARK, -0.17, 0.13)
			_piece(&"Hips", _block(Vector3(0.1, 0.15, 0.1)), StylePalette.LEATHER, Vector3(-0.2, -0.05, -0.04), Vector3(0, 0, 0.1))
			_piece(&"Hips", _tube(0.035, 0.035, 0.1), StylePalette.BONE, Vector3(-0.2, 0.05, -0.04), Vector3(PI * 0.5, 0, 0))
			_limbs(body, StylePalette.BONE, StylePalette.LEATHER)
		DOV:  # El veterano: canas, barba, la manta por los hombros y el mismo cuero que Kael.
			_limbs(body, StylePalette.LEATHER, StylePalette.SLATE_DARK)
		KAEL:
			_pauldron(0.105, StylePalette.SLATE_DARK, -0.17, 0.13)
			_limbs(body, StylePalette.LEATHER, StylePalette.SLATE_DARK)
		&"bram":  # Collar de hierro con la llave y grilletes.
			_piece(&"Neck", _ring(0.105, 0.155), StylePalette.SLATE_DARK, Vector3(0, 0.02, 0.01))
			_piece(&"Spine2", _block(Vector3(0.025, 0.13, 0.02)), StylePalette.STEEL, Vector3(0, 0.0, 0.19))
			_piece(&"Spine2", _ring(0.018, 0.04), StylePalette.STEEL, Vector3(0, 0.085, 0.19), Vector3(PI * 0.5, 0, 0))
			_limbs(body, StylePalette.SLATE_DARK, StylePalette.LEATHER)


## Hombrera: dos placas que se montan, caídas hacia fuera. `x` positivo es el hombro izquierdo.
static func _pauldron(radius: float, color: Color, x: float, y: float) -> void:
	var way: float = signf(x)
	for i in 3:  # De abajo arriba: cada lámina monta sobre la siguiente, con su filo más oscuro.
		var down: float = 2.0 - i
		var at := Vector3(x + way * (0.004 + 0.02 * down), y + 0.012 - 0.034 * down, 0)
		var turn := Vector3(0, 0, way * (-0.38 - 0.24 * down))
		var wide := Vector3(0.94 - 0.03 * down, 0.46, 1.0 - 0.05 * down)
		_piece(&"Spine2", _ball(radius), _edge(color), at, turn, wide * Vector3(1.05, 0.55, 1.05))
		_piece(&"Spine2", _ball(radius), color, at, turn, wide)


## Brazales y botas.
static func _limbs(body: Mannequin, arms: Color, legs: Color) -> void:
	for side: StringName in [&"Left", &"Right"]:
		var fore := StringName(side + "ForeArm")
		var hand := StringName(side + "Hand")
		_sleeve(body, fore, hand, _tube(0.055, 0.045, 0.15), arms, 0.6)
		_sleeve(body, fore, hand, _tube(0.059, 0.058, 0.018), _edge(arms), 0.34)
		_sleeve(body, fore, hand, _tube(0.049, 0.048, 0.016), _edge(arms), 0.85)
		for along: float in [0.5, 0.68]:  # Las correas.
			_sleeve(body, fore, hand, _tube(0.0565 - along * 0.006, 0.0555 - along * 0.006, 0.013), StylePalette.LEATHER, along)
		var shin := StringName(side + "Leg")
		var foot := StringName(side + "Foot")
		_sleeve(body, shin, foot, _tube(0.071, 0.058, 0.2), legs, 0.7)
		_sleeve(body, shin, foot, _tube(0.075, 0.074, 0.02), _edge(legs), 0.46)
		for along: float in [0.6, 0.8]:
			_sleeve(body, shin, foot, _tube(0.0755 - along * 0.012, 0.0745 - along * 0.012, 0.016), StylePalette.LEATHER, along)


## Capa que cuelga y se mueve (RibbonTail), desde los hombros.
static func _cape(body: Mannequin, color: Color, rows: int, top: float, bottom: float, behind: float, high: float = 0.14) -> void:
	var clasp := Node3D.new()
	clasp.position = Vector3(0, high, -behind)
	body.bone_attachment(Bones.name(&"Spine2")).add_child(clasp)
	var cape := RibbonTail.new()
	cape.name = "Cape"
	cape.make_cape(rows, 0.12, top, bottom, body.bone_attachment(Bones.name(&"Hips")))
	if SculptedBody.has(body.outfit):  # Envuelve la espalda, como en su lámina.
		cape.wrap = Vector2(0.13, 0.17)
		cape.back_curve = 0.03
	cape.drawn = PaintedBody.cape(body.outfit) != null
	cape.setup(clasp, PaintedBody.cape(body.outfit) if cape.drawn else Surface.painted(color, Surface.Kind.CLOTH, true))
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
		sewn[bone] = [BlockBatch.merge(_pieces[bone], true), at, colors]
	return sewn


## Escudo de tablas en el brazo izquierdo. Va colgado del cuerpo, no del hueso, para que tape siempre el frente.
static func _shield(body: Mannequin) -> void:
	const GUARD_GRIP: float = 0.09  # GRIP en tools/gen_guard_shield.py.
	var parts: Array = []
	var colors: Array[Color] = []
	var add := func(mesh: PrimitiveMesh, color: Color, at: Vector3, turn: Vector3 = Vector3.ZERO) -> void:
		parts.append([mesh, Transform3D(Basis.from_euler(turn), at), color])
		colors.append(color)
	for i in 5:  # Tablas, las de fuera algo más cortas; dos flejes y el umbo de hierro.
		add.call(_block(Vector3(0.118, 0.95 - 0.05 * absf(i - 2.0), 0.045)), StylePalette.WOOD, Vector3((i - 2) * 0.124, 0, 0.012 * absf(i - 2.0)))
	for y: float in [-0.3, 0.3]:
		add.call(_block(Vector3(0.62, 0.07, 0.03)), StylePalette.SLATE_DARK, Vector3(0, y, -0.03))
		for x: float in [-0.22, 0.0, 0.22]:
			add.call(_ball(0.018), StylePalette.SLATE, Vector3(x, y, -0.047))
	add.call(_tube(0.05, 0.12, 0.07), StylePalette.SLATE, Vector3(0, 0, -0.055), Vector3(-PI * 0.5, 0, 0))
	var board := MeshInstance3D.new()
	var own: bool = SculptedBody.has(body.outfit)
	if own:  # El de Aren sale de su lámina (tools/gen_shield.py); el del soldado, de tools/gen_guard_shield.py.
		board.mesh = SculptedBody.prop("aren_shield" if body.outfit == &"aren" else "guard_shield")
	else:
		board.mesh = BlockBatch.merge(parts)
		board.set_meta("colors", colors)
	board.name = "Shield"
	board.add_to_group("outfit")
	var holder := ShieldHolder.new()
	holder.body = body
	holder.in_hand = own
	if own and body.outfit != &"aren":
		board.position.x = -GUARD_GRIP  # La agarradera no está en el centro: así el canto deja sitio al puño de la espada.
		holder.highest = 0.22
	if body.outfit == &"aren" and not own:
		board.position.z = -0.08  # Que no lo atraviese el delantal.
	holder.add_child(board)
	body.add_child(holder)


static func _piece(bone: StringName, mesh: PrimitiveMesh, color: Color, at: Vector3, turn: Vector3 = Vector3.ZERO, stretch: Vector3 = Vector3.ONE) -> void:
	if not _pieces.has(bone):
		_pieces[bone] = []
	var where := Transform3D(Basis.from_euler(turn) * Basis.from_scale(stretch), at)
	if bone == &"Head":  # Cascos y gorros, a la medida de la cabeza (BodyMesh.HEAD).
		where = Transform3D(Basis.from_scale(Vector3.ONE * BodyMesh.HEAD), Vector3.DOWN * BodyMesh.HEAD_DROP) * where
	_pieces[bone].append([mesh, where, color])


## Pieza que envuelve un brazo o una pierna: va de `bone` a `child`, a la parte `along` del camino (0 a 1), mida lo que
## mida el hueso y mire hacia donde mire en el esqueleto. La parte de arriba del tubo queda del lado de `bone`.
static func _sleeve(body: Mannequin, bone: StringName, child: StringName, mesh: PrimitiveMesh, color: Color, along: float) -> void:
	var skeleton := body.bone_attachment(Bones.name(bone)).get_parent() as Skeleton3D
	var reach: Vector3 = skeleton.get_bone_rest(skeleton.find_bone(Bones.name(child))).origin
	var turn := Quaternion(Vector3.UP, -reach.normalized()) if reach.normalized().y < 0.999 else Quaternion(Vector3.RIGHT, PI)
	_piece(bone, mesh, color, reach * along, turn.get_euler())


## El color de los filos y ribetes de una pieza: el vecino de la paleta.
static func _edge(color: Color) -> Color:
	return {StylePalette.IRON: StylePalette.SLATE, StylePalette.SLATE: StylePalette.SLATE_DARK, StylePalette.SLATE_DARK: StylePalette.SLATE, StylePalette.BONE: StylePalette.ASH,
		StylePalette.LEATHER: StylePalette.EARTH}.get(color, StylePalette.LEATHER)


## Media esfera, con la base en su sitio: el casco no baja por delante de la cara.
static func _dome(radius: float) -> SphereMesh:
	var dome := _ball(radius)
	dome.is_hemisphere = true
	dome.height = radius
	return dome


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
