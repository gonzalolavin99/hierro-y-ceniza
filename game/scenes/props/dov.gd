class_name Dov
extends Node3D
## Dov, compañero de Kael, sentado junto a la fogata de Alto Refugio (Acto II). Trae la orden siguiente. Se habla con
## él una vez (DovScene); luego, al pasar cerca, dice una frase, y otra cuando Ilse ya no está. No se le puede golpear.

const MANNEQUIN: PackedScene = preload("res://scenes/characters/mannequin.tscn")
const USE_RANGE: float = 2.6
const TALK_RANGE: float = 4.5
## Mira a Kael desde más lejos de lo que habla.
const LOOK_RANGE: float = 9.0
const COLOR := Color(0.36, 0.33, 0.3)
const AFTER: StringName = &"dov_after"

var body: Mannequin
var scene: DovScene
## Dónde está el fuego: Kael se sienta al otro lado.
var fire: Vector3
var _wall: StaticBody3D
var _player: Player
var _prompt: Label3D
var _said_wait: bool = false


func _ready() -> void:
	add_to_group("interactables")
	add_to_group("dov")
	body = MANNEQUIN.instantiate() as Mannequin
	body.weapon = Mannequin.Weapon.NONE
	body.body_color = COLOR
	body.outfit = Outfit.DOV
	add_child(body)
	body.at_ease(&"sit")  # En un tocón, junto al fuego.
	var stump := MeshInstance3D.new()
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.24
	trunk.bottom_radius = 0.28
	trunk.height = 0.4
	trunk.radial_segments = 10
	trunk.rings = 1
	stump.mesh = BlockBatch.merge([[trunk, Transform3D(Basis(), Vector3(0.0, 0.2, 0.04)), StylePalette.WOOD]])
	add_child(stump)
	_wall = StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.4
	shape.shape = capsule
	shape.position.y = 0.7
	_wall.add_child(shape)
	add_child(_wall)
	_prompt = Label3D.new()
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.no_depth_test = true
	_prompt.fixed_size = true
	_prompt.pixel_size = 0.0012
	_prompt.font_size = 28
	_prompt.outline_size = 8
	_prompt.modulate = Color(1.0, 0.92, 0.75)
	_prompt.position.y = 1.9
	_prompt.visible = false
	add_child(_prompt)
	face(fire)


func face(at: Vector3) -> void:
	var to: Vector3 = at - global_position
	rotation.y = atan2(-to.x, -to.z)


## Dónde se pone Kael para la escena: enfrente, con el fuego en medio y a un lado.
func guest_spot() -> Vector3:
	var to: Vector3 = fire - global_position
	to.y = 0.0
	return global_position + to + to.normalized().rotated(Vector3.UP, -0.6) * 1.9


func head_height() -> float:
	return 1.1


func can_talk() -> bool:
	return not Story.heard(StoryMarks.SCENE_DOV) and not Story.heard(StoryMarks.BOSS_ILSE)


## Si Kael le dijo la verdad, al caer Orme ya ha bajado a la Ciudad del Río (RiverNotaries).
static func has_gone_down() -> bool:
	return Story.heard(StoryMarks.DOV_TRUTH) and Story.heard(StoryMarks.BOSS_ORME)


func offers_interaction(player: Player) -> bool:
	return can_talk() and scene == null and _distance(player) <= USE_RANGE and player.state_machine.current.name == &"Ground"


func _distance(player: Player) -> float:
	return global_position.distance_to(player.global_position) if player else INF


func _process(_delta: float) -> void:
	if visible == has_gone_down():
		visible = not visible
		_wall.collision_layer = 1 if visible else 0
	if not visible:
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	if _distance(_player) < LOOK_RANGE:  # Levanta la vista del fuego.
		body.look_at_point(_player.global_position + Vector3.UP * 1.6)
	else:
		body.look_ahead()
	_prompt.visible = offers_interaction(_player)
	if _prompt.visible:
		_prompt.text = InputSetup.label(&"interact") + "  Hablar con Dov"
		if Input.is_action_just_pressed("interact"):
			talk()
		return
	if scene != null or _player.is_dead() or _distance(_player) > TALK_RANGE:
		return
	if Story.heard(StoryMarks.BOSS_ILSE):
		_say_after()
	elif not _said_wait and Story.heard(StoryMarks.SCENE_DOV):
		_said_wait = Voice.say(&"dov", &"wait", global_position + Vector3.UP * 1.1)


## Ya sin Ilse: primero los carros; después, algo según lo que Kael le contestó.
func _say_after() -> void:
	var event: StringName = &"after"
	if Story.heard(StoryMarks.villager(AFTER)):
		if Voice.is_speaking(&"dov"):
			return
		if Story.heard(StoryMarks.DOV_TRUTH):
			event = &"after_truth"
		elif Story.heard(StoryMarks.DOV_ORDERS):
			event = &"after_orders"
	var mark: StringName = StoryMarks.villager(StringName("dov_%s" % event))
	if not Story.heard(mark) and Voice.say(&"dov", event, global_position + Vector3.UP * 1.1):
		Story.mark_heard(mark)
		SaveGame.save(_player)


func talk() -> void:
	_prompt.visible = false
	scene = DovScene.new()
	scene.setup(self, _player)
	scene.finished.connect(func() -> void:
		scene = null
		_said_wait = true)  # Acaban de hablar: la frase corta, otro día.
	get_tree().current_scene.add_child(scene)
