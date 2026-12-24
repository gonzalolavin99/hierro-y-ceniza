class_name SluiceWheel
extends Node3D
## La rueda de una compuerta: llena o vacía su canal. Hay una en cada orilla, así nadie se queda encerrado. Su aro lleva el
## color de los postes del canal que mueve, y el aviso dice qué va a pasar antes de tocarla.

const USE_RANGE: float = 1.9
const HUB: float = 1.15

var canal: Canal
var _wheel: Node3D
var _prompt: Label3D
var _player: Player


func setup(its_canal: Canal) -> void:
	canal = its_canal


func _ready() -> void:
	add_to_group("interactables")
	add_to_group("sluice_wheels")
	_build()


func offers_interaction(player: Player) -> bool:
	return player != null and not canal.is_moving() and _near(player) and player.state_machine.current.name == &"Ground"


func turn() -> void:
	canal.turn()
	Sfx.play(&"chain", global_position + Vector3.UP * HUB, -4.0)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_wheel, "rotation:z", _wheel.rotation.z + TAU * (1.0 if canal.is_full() else -1.0), Canal.FILL_TIME)
	SaveGame.save(_player)


func _near(player: Player) -> bool:
	var gap: Vector3 = player.global_position - global_position
	return absf(gap.y) < 1.5 and Vector2(gap.x, gap.z).length() <= USE_RANGE


func _process(_delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
	_prompt.visible = offers_interaction(_player)
	if not _prompt.visible:
		return
	_prompt.text = InputSetup.label(&"interact") + _caption()
	if Input.is_action_just_pressed("interact"):
		turn()


## El color de su aro.
func _mark() -> Color:
	return canal.mark


func _caption() -> String:
	return "  Vaciar el canal" if canal.is_full() else "  Llenar el canal"


func _build() -> void:
	var stand := MeshInstance3D.new()
	stand.mesh = BlockBatch.merge([
		Canal._piece(Vector3(0.0, 0.6, 0.0), Vector3(0.42, 1.2, 0.34), StylePalette.WOOD),
		Canal._piece(Vector3(0.0, 0.08, 0.0), Vector3(0.8, 0.16, 0.7), StylePalette.SLATE)])
	add_child(stand)
	_wheel = Node3D.new()
	_wheel.position = Vector3(0.0, HUB, -0.3)
	add_child(_wheel)
	var rim := TorusMesh.new()
	rim.inner_radius = 0.44
	rim.outer_radius = 0.54
	rim.rings = 20
	rim.ring_segments = 6
	var parts: Array = [[rim, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO), _mark()]]
	for i in 3:
		var bar: Array = Canal._piece(Vector3.ZERO, Vector3(1.0, 0.07, 0.06), StylePalette.SLATE_DARK)
		bar[1] = Transform3D(Basis(Vector3.BACK, i * PI / 3.0), Vector3.ZERO)
		parts.append(bar)
	var turning := MeshInstance3D.new()
	turning.mesh = BlockBatch.merge(parts, true)
	_wheel.add_child(turning)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.8, 1.6, 0.7)
	shape.shape = box
	shape.position.y = 0.8
	body.add_child(shape)
	add_child(body)
	_prompt = Label3D.new()
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.no_depth_test = true
	_prompt.fixed_size = true
	_prompt.pixel_size = 0.0012
	_prompt.font_size = 28
	_prompt.outline_size = 8
	_prompt.modulate = Color(1.0, 0.92, 0.75)
	_prompt.position = Vector3(0.0, 2.0, 0.0)
	_prompt.visible = false
	add_child(_prompt)
