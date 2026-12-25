class_name SoupSeat
extends Node3D
## Un sitio libre en la mesa del Abrigo, con su cuenco (docs/22 §3.6). "X · Sentarse", una vez. +Z mira a la mesa.

const USE_RANGE: float = 1.7
const FRANK_AT: Vector3 = Vector3(-0.42, 0.83, 0.95)
const BOWL_AT: Vector3 = Vector3(0.0, 0.83, 0.78)

var scene: SoupScene
var bowl: Node3D
var girl: Villager
var _prompt: Label3D
var _player: Player


func _ready() -> void:
	add_to_group("interactables")
	add_to_group("soup_seat")
	var batch := BlockBatch.new()
	var stump := CylinderMesh.new()
	stump.top_radius = 0.25
	stump.bottom_radius = 0.28
	stump.height = 0.44
	stump.radial_segments = 11
	stump.rings = 1
	batch.add(stump, Transform3D(Basis(), Vector3(0.0, 0.22, -0.16)), StylePalette.WOOD)
	batch.build(self)
	bowl = make_bowl()
	bowl.position = BOWL_AT
	add_child(bowl)
	_prompt = Label3D.new()
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.no_depth_test = true
	_prompt.fixed_size = true
	_prompt.pixel_size = 0.0012
	_prompt.font_size = 28
	_prompt.outline_size = 8
	_prompt.modulate = Color(1.0, 0.92, 0.75)
	_prompt.position.y = 1.35
	_prompt.visible = false
	add_child(_prompt)


## Dónde está la cara de la niña.
func girl_mouth() -> Vector3:
	return girl.global_position + Vector3.UP * 1.02 if girl else to_global(Vector3(-1.6, 1.0, 0.6))


func offers_interaction(player: Player) -> bool:
	return scene == null and not Story.heard(StoryMarks.SHELTER_SOUP) and player != null and player.state_machine.current.name == &"Ground" \
			and player.global_position.distance_to(global_position) <= USE_RANGE


func _physics_process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	_prompt.visible = offers_interaction(_player)
	if _prompt.visible:
		_prompt.text = InputSetup.label(&"interact") + "  Sentarse"
		if Input.is_action_just_pressed("interact"):
			sit()


func sit() -> void:
	_prompt.visible = false
	scene = SoupScene.new()
	scene.setup(self, _player)
	scene.finished.connect(func() -> void: scene = null)
	add_child(scene)


## Un cuenco de madera con caldo, y la cuchara.
static func make_bowl() -> Node3D:
	var node := Node3D.new()
	var batch := BlockBatch.new()
	var wood := CylinderMesh.new()
	wood.top_radius = 0.1
	wood.bottom_radius = 0.055
	wood.height = 0.075
	wood.radial_segments = 14
	wood.rings = 1
	batch.add(wood, Transform3D(Basis(), Vector3(0.0, 0.0375, 0.0)), StylePalette.WOOD.lightened(0.12))
	var broth := CylinderMesh.new()
	broth.top_radius = 0.086
	broth.bottom_radius = 0.086
	broth.height = 0.006
	broth.radial_segments = 14
	broth.rings = 1
	batch.add(broth, Transform3D(Basis(), Vector3(0.0, 0.077, 0.0)), StylePalette.STRAW.darkened(0.15))
	var spoon := BoxMesh.new()
	spoon.size = Vector3(0.014, 0.014, 0.17)
	batch.add(spoon, Transform3D(Basis(Vector3.RIGHT, 0.5) * Basis(Vector3.UP, 0.5), Vector3(0.05, 0.11, -0.05)), StylePalette.WOOD)
	batch.build(node)
	return node
