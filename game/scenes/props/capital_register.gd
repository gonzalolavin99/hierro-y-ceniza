class_name CapitalRegister
extends Node3D
## El registro de la capital (Acto IV, docs/20 §6): el libro del carro volcado, en el Pinar. Un escribano se lo llevaba a
## Aren y no pudo cruzar entre los saqueadores. Lira está dentro, un mes antes del primer cordón. Se puede pasar por alto;
## Frank lo ve y lo señala, y esta vez no hace bromas. Cuenta (Endings), y no se avisa.

const USE_RANGE: float = 2.0
const FRANK_RANGE: float = 11.0
const PAGE: Vector3 = Vector3(0.24, 0.02, 0.33)

var scene: RegisterScene
var _prompt: Label3D
var _player: Player
var _frank_saw: bool = false


func _ready() -> void:
	add_to_group("interactables")
	add_to_group("capital_register")
	_build()


static func is_there() -> bool:
	return not Story.heard(StoryMarks.CAPITAL_REGISTER)


func offers_interaction(player: Player) -> bool:
	return is_there() and scene == null and player != null and player.state_machine.current.name == &"Ground" \
			and player.global_position.distance_to(global_position) <= USE_RANGE and not _threatened()


## Con un saqueador encima no se lee nada.
func _threatened() -> bool:
	return get_tree().get_nodes_in_group("enemies").any(func(e: Enemy) -> bool: return e.has_target() and not e.is_dead())


func _process(_delta: float) -> void:
	$Book.visible = is_there() or scene != null
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	_frank_points()
	_prompt.visible = offers_interaction(_player)
	if _prompt.visible:
		_prompt.text = InputSetup.label(&"interact") + "  Mirar el libro"
		if Input.is_action_just_pressed("interact"):
			read()


func _frank_points() -> void:
	if _frank_saw or not is_there() or _player.frank == null or _threatened():
		return
	var frank: Frank = _player.frank
	if _player.global_position.distance_to(global_position) > FRANK_RANGE or not frank.advisor.can_talk() or not frank.say(&"register_seen"):
		return
	_frank_saw = true
	frank.point_at(global_position, 2.6)


func read() -> void:
	_prompt.visible = false
	scene = RegisterScene.new()
	scene.setup(self, _player)
	scene.finished.connect(func() -> void: scene = null)
	get_tree().current_scene.add_child(scene)


func take() -> void:
	Story.mark_heard(StoryMarks.CAPITAL_REGISTER)
	if not StoryMarks.CAPITAL_REGISTER in _player.key_items:
		_player.key_items.append(StoryMarks.CAPITAL_REGISTER)
	Sfx.play(&"pickup", global_position)
	if _player.frank and _player.frank.is_with_kael():  # Un buen rato callado, y triste.
		_player.frank.advisor.keep_quiet(60.0)
		_player.frank.gesture(Frank.Pose.SAD, 9.0)


func _build() -> void:
	var batch := BlockBatch.new()
	# El carro, de costado: la caja, las varas y las dos ruedas al aire.
	var tilt := Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, 1.25)
	var at := Vector3(-1.9, 0.75, 0.3)
	_piece(batch, at, Vector3(1.5, 0.12, 2.2), StylePalette.WOOD, tilt)
	for side: float in [-1.0, 1.0]:
		_piece(batch, at + tilt * Vector3(side * 0.72, 0.28, 0.0), Vector3(0.08, 0.5, 2.2), StylePalette.WOOD.darkened(0.15), tilt)
		_piece(batch, at + tilt * Vector3(side * 0.5, 0.0, 1.8), Vector3(0.09, 0.09, 1.7), StylePalette.WOOD, tilt)
		var wheel := CylinderMesh.new()
		wheel.top_radius = 0.52
		wheel.bottom_radius = 0.52
		wheel.height = 0.09
		wheel.radial_segments = 14
		wheel.rings = 1
		batch.add(wheel, Transform3D(tilt * Basis(Vector3.BACK, PI * 0.5), at + tilt * Vector3(side * 0.86, -0.12, -0.2)), StylePalette.LEATHER)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 9:  # Papeles sueltos, pisados.
		_piece(batch, Vector3(rng.randf_range(-1.6, 2.4), 0.012 + i * 0.001, rng.randf_range(-2.0, 1.8)), Vector3(0.2, 0.004, 0.28), StylePalette.BONE.darkened(rng.randf_range(0.0, 0.25)), Basis(Vector3.UP, rng.randf() * TAU))
	batch.build(self)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.4, 1.8, 2.6)
	shape.shape = box
	shape.transform = Transform3D(Basis(Vector3.UP, 0.5), Vector3(-1.9, 0.9, 0.3))
	body.add_child(shape)
	add_child(body)
	# El libro, abierto en el suelo, sobre su saco. Se lee desde el este (+X).
	var book := Node3D.new()
	book.name = "Book"
	book.position.y = 0.1
	book.rotation.y = PI * 0.5
	add_child(book)
	var pages := BlockBatch.new()
	_piece(pages, Vector3(0.0, -0.06, 0.0), Vector3(0.7, 0.09, 0.55), StylePalette.LEATHER)
	_piece(pages, Vector3(0.0, -0.004, 0.0), Vector3(0.53, 0.02, 0.37), StylePalette.SLATE_DARK)
	for side: float in [-1.0, 1.0]:
		_piece(pages, Vector3(side * PAGE.x * 0.52, 0.012, 0.0), PAGE, StylePalette.BONE)
		for i in 9:  # Renglones: todos nombres. El de la derecha, a mitad de página, es el suyo.
			if side > 0.0 and i in [3, 4, 5]:
				continue
			_piece(pages, Vector3(side * PAGE.x * 0.52, 0.0235, -0.125 + i * 0.031), Vector3(rng.randf_range(0.13, 0.2), 0.001, 0.005), StylePalette.SLATE_DARK)
	pages.build(book)
	var line := Label3D.new()
	line.text = "Lira, hija de Doran.\nFiebre gris.\nDentro de las murallas."
	line.font_size = 48
	line.pixel_size = 0.00032
	line.outline_size = 0
	line.modulate = StylePalette.SLATE_DARK
	line.position = Vector3(PAGE.x * 0.52, 0.0245, -0.001)
	line.rotation.x = -PI * 0.5
	book.add_child(line)
	_prompt = Label3D.new()
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.no_depth_test = true
	_prompt.fixed_size = true
	_prompt.pixel_size = 0.0012
	_prompt.font_size = 28
	_prompt.outline_size = 8
	_prompt.modulate = Color(1.0, 0.92, 0.75)
	_prompt.position.y = 1.0
	_prompt.visible = false
	add_child(_prompt)


static func _piece(batch: BlockBatch, at: Vector3, size: Vector3, color: Color, turn: Basis = Basis()) -> void:
	var box := BoxMesh.new()
	box.size = size
	batch.add(box, Transform3D(turn, at), color)
