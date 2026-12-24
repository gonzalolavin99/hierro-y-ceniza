class_name OrmeLetter
extends Node3D
## La carta de la oficina de Orme (Acto III, docs/19 §7): el Regente le ofrecía oro por abrir la presa y marcharse, y él
## contestó al dorso. Kael la lee y elige: guardarla o dejarla donde estaba. Solo guardarla cuenta, y no se avisa.
## Se puede pasar por alto. Mientras siga en la mesa se puede volver a leer; si Kael descansa cuando Orme ya no está, los
## notarios se la llevan. Frank reconoce el sello: se tapa los ojos y, luego, la señala.

const ITEM: StringName = &"regent_letter"
const USE_RANGE: float = 1.9
## Dónde se pone Kael, delante de la mesa.
const READER_AT: Vector3 = Vector3(1.25, -0.9, 0.0)
const FRANK_RANGE: float = 6.5
const PAPER_SIZE: Vector3 = Vector3(0.24, 0.006, 0.32)

var scene: OrmeLetterScene
var paper: Node3D
var _prompt: Label3D
var _player: Player
var _frank_saw: bool = false


func _ready() -> void:
	add_to_group("interactables")
	add_to_group("orme_letter")
	_build()
	add_to_group("world_changers")
	on_world_reset.call_deferred()


## Sigue en la mesa.
static func is_there() -> bool:
	return not Story.heard(StoryMarks.ORME_LETTER) and not Story.heard(StoryMarks.ORME_LETTER_LOST)


## Al descansar, morir o cargar la partida: sin Orme, ya han pasado los notarios.
func on_world_reset() -> void:
	if is_there() and Story.heard(StoryMarks.BOSS_ORME):
		Story.mark_heard(StoryMarks.ORME_LETTER_LOST)


func offers_interaction(player: Player) -> bool:
	return is_there() and scene == null and player != null and player.state_machine.current.name == &"Ground" \
			and player.global_position.distance_to(to_global(READER_AT)) <= USE_RANGE


func _process(_delta: float) -> void:
	visible = is_there() or scene != null
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	_frank_points()
	_prompt.visible = offers_interaction(_player)
	if _prompt.visible:
		_prompt.text = InputSetup.label(&"interact") + "  Leer la carta"
		if Input.is_action_just_pressed("interact"):
			read()


func _frank_points() -> void:
	if _frank_saw or not is_there() or Story.heard(StoryMarks.ORME_LETTER_LEFT) or _player.frank == null:
		return
	var frank: Frank = _player.frank
	if _player.global_position.distance_to(global_position) > FRANK_RANGE or not frank.advisor.can_talk() or not frank.say(&"seal_seen"):
		return
	_frank_saw = true
	frank.gesture(Frank.Pose.COVER_EYES, 1.6)
	await get_tree().create_timer(1.6, false).timeout
	if is_there() and scene == null and is_instance_valid(frank) and frank.mode == Frank.Mode.PERCHED:
		frank.point_at(global_position, 2.6)


func read() -> void:
	_prompt.visible = false
	scene = OrmeLetterScene.new()
	scene.setup(self, _player)
	scene.finished.connect(func() -> void: scene = null)
	get_tree().current_scene.add_child(scene)


func keep() -> void:
	Story.unmark(StoryMarks.ORME_LETTER_LEFT)
	Story.mark_heard(StoryMarks.ORME_LETTER)
	if not ITEM in _player.key_items:
		_player.key_items.append(ITEM)
	Sfx.play(&"pickup", global_position)
	# «No… sí la leyó. La guardó.» Si Orme sigue en pie, el anciano lo contará al final.
	if Story.heard(StoryMarks.BOSS_ORME):
		get_tree().create_timer(1.5, false).timeout.connect(Story.narrate.bind(&"story_orme_after"))


func leave() -> void:
	Story.mark_heard(StoryMarks.ORME_LETTER_LEFT)


## Le da la vuelta en la mesa (`back`: el lado donde contestó Orme).
func turn_over(back: bool) -> void:
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(paper, "position:y", 0.2, 0.25)
	tween.parallel().tween_property(paper, "rotation:z", PI if back else 0.0, 0.5)
	tween.tween_property(paper, "position:y", 0.01, 0.2)


func _build() -> void:
	paper = Node3D.new()
	paper.position.y = 0.01
	paper.rotation.y = PI * 0.5 + 0.08  # Escrita para quien se sienta… del lado de Kael.
	add_child(paper)
	_piece(PAPER_SIZE, Vector3.ZERO, StylePalette.BONE)
	for i in 6:  # Los renglones del Regente, y su sello.
		_piece(Vector3(0.17 if i < 5 else 0.09, 0.001, 0.006), Vector3(0.0 if i < 5 else -0.04, 0.0036, -0.1 + i * 0.026), StylePalette.SLATE_DARK)
	var wax := MeshInstance3D.new()
	var seal := CylinderMesh.new()
	seal.top_radius = 0.022
	seal.bottom_radius = 0.026
	seal.height = 0.008
	seal.radial_segments = 14
	seal.material = _paint(StylePalette.SLATE_DARK)
	wax.mesh = seal
	wax.position = Vector3(0.05, 0.006, 0.1)
	paper.add_child(wax)
	var answer := Label3D.new()  # Al dorso, una palabra.
	answer.text = "No."
	answer.font_size = 96
	answer.pixel_size = 0.0009
	answer.outline_size = 0
	answer.modulate = StylePalette.SLATE_DARK
	answer.double_sided = false
	answer.position.y = -0.0042
	answer.rotation = Vector3(PI * 0.5, PI, 0.0)
	paper.add_child(answer)
	_prompt = Label3D.new()
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.no_depth_test = true
	_prompt.fixed_size = true
	_prompt.pixel_size = 0.0012
	_prompt.font_size = 28
	_prompt.outline_size = 8
	_prompt.modulate = Color(1.0, 0.92, 0.75)
	_prompt.position.y = 0.55
	_prompt.visible = false
	add_child(_prompt)


func _paint(color: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	paint.roughness = 1.0
	return paint


func _piece(size: Vector3, at: Vector3, color: Color) -> void:
	var piece := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	box.material = _paint(color)
	piece.mesh = box
	piece.position = at
	paper.add_child(piece)
