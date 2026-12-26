class_name LazaretDoor
extends Node3D
## Las puertas del lazareto cuando Bram ya no está (guion §6, 2). Siguen cerradas y Kael tiene la llave. Dentro hay
## gente: una voz pregunta por Bram. Hay dos sitios donde usar la llave, y el juego no dice que importe:
##   - la puerta: se abre, y salen («Salió gente. Él no preguntó quiénes eran.»).
##   - el ventanuco de al lado: se la deja, y los de dentro cierran. Es una de las 6 cosas del final bueno.
## Si Kael se va sin hacer nada, la decisión le espera. Es hijo de BramYard (mismo origen y orientación).

const KEY: StringName = &"bram_key"
const OPENED: StringName = StoryMarks.LAZARET_OPENED
const KEY_LEFT: StringName = StoryMarks.LAZARET_KEY_LEFT
## En las partidas de antes de que hubiera elección, las puertas se abrían solas y el anciano decía esto.
const OLD_OPENED: StringName = &"story_bram_after"
## Dónde se pone Kael, delante de cada cosa, y a qué distancia vale.
const DOOR_SPOT: Vector3 = Vector3(0.0, 0.0, 2.7)
const HATCH_AT: Vector3 = Vector3(4.6, 1.35, 4.0)
const HATCH_SPOT: Vector3 = Vector3(4.6, 0.0, 2.9)
const USE_RANGE: float = 1.7
const VOICE_RANGE: float = 7.0
## La voz de dentro no pisa al que acaba de morir.
const VOICE_AFTER: float = 4.0

signal opened

var window: LitWindow
var _prompt: Label3D
var _player: Player
var _quiet: float = 0.0


func _ready() -> void:
	add_to_group("interactables")
	_build()


static func is_open() -> bool:
	return Story.heard(OPENED) or Story.heard(OLD_OPENED)


static func key_left() -> bool:
	return Story.heard(KEY_LEFT) and not is_open()


static func undecided() -> bool:
	return Story.heard(StoryMarks.BOSS_BRAM) and not is_open() and not key_left()


func _near(player: Player, spot: Vector3) -> bool:
	return player.global_position.distance_to(to_global(spot)) <= USE_RANGE


## ¿Dónde usaría ahora la llave? &"door", &"hatch" o nada.
func choice(player: Player) -> StringName:
	if player == null or not undecided() or not KEY in player.key_items or player.state_machine.current.name != &"Ground":
		return &""
	if _near(player, DOOR_SPOT):
		return &"door"
	return &"hatch" if _near(player, HATCH_SPOT) else &""


func offers_interaction(player: Player) -> bool:
	return choice(player) != &""


func _process(delta: float) -> void:
	window.visible = not is_open()
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	_talk(delta)
	var now: StringName = choice(_player)
	_prompt.visible = now != &""
	if now == &"":
		return
	_prompt.position = Vector3(0.0, 1.7, 3.6) if now == &"door" else HATCH_AT + Vector3(0.0, 0.5, -0.3)
	_prompt.text = InputSetup.label(&"interact") + ("  Abrir las puertas" if now == &"door" else "  Dejar la llave en el ventanuco")
	if Input.is_action_just_pressed("interact"):
		if now == &"door":
			open()
		else:
			leave_key()


## Las voces de dentro: antes de decidir, y al volver más tarde si la llave se quedó con ellos.
func _talk(delta: float) -> void:
	var event: StringName = &""
	if undecided():
		_quiet += delta
		if _quiet >= VOICE_AFTER:
			event = &"lazaret_inside"
	elif key_left() and Story.heard(StoryMarks.BOSS_VARGA):
		event = &"lazaret_later"
	if event == &"" or Story.heard(StoryMarks.villager(event)) or get_tree().get_node_count_in_group("cutscene") > 0:
		return
	if _player.global_position.distance_to(to_global(HATCH_SPOT)) < VOICE_RANGE and Voice.say(&"villager", event, to_global(HATCH_AT)):
		Story.mark_heard(StoryMarks.villager(event))
		SaveGame.save(_player)


func open() -> void:
	Story.mark_heard(OPENED)
	_prompt.visible = false
	Sfx.play(&"block", to_global(Vector3(0.0, 1.5, 3.9)))
	Sfx.play(&"door", to_global(Vector3(0.0, 1.5, 3.9)), 2.0)
	opened.emit()
	SaveGame.save(_player)
	_narrate(&"story_bram_after", 1.5)


func leave_key() -> void:
	Story.mark_heard(KEY_LEFT)
	_prompt.visible = false
	_player.key_items.erase(KEY)
	Sfx.play(&"pickup", to_global(HATCH_AT))
	SaveGame.save(_player)
	_answer()


## Contestan cuando nadie habla (si no, la respuesta se perdía), y luego el anciano.
func _answer() -> void:
	for i in 40:
		var left: float = Voice.phrase_left(true)
		if left <= 0.0 and Voice.say(&"villager", &"lazaret_key", to_global(HATCH_AT)):
			break
		await get_tree().create_timer(maxf(left, 0.0) + 0.2, false).timeout
	_narrate(&"story_bram_key", Voice.last_seconds + 1.2)


func _narrate(event: StringName, after: float) -> void:
	get_tree().create_timer(after, false).timeout.connect(Story.narrate.bind(event))


func _build() -> void:
	window = LitWindow.new().setup(Vector3(0.42, 0.3, 0.05), null)
	window.name = "Hatch"
	window.position = HATCH_AT + Vector3(0.0, 0.0, -0.02)
	add_child(window)
	for x: float in [-0.12, 0.0, 0.12]:
		_piece(Vector3(0.03, 0.34, 0.03), HATCH_AT + Vector3(x, 0.0, -0.07), StylePalette.SLATE_DARK)
	_piece(Vector3(0.62, 0.07, 0.24), HATCH_AT + Vector3(0.0, -0.21, -0.1), StylePalette.WOOD)  # El alféizar.
	_piece(Vector3(0.62, 0.08, 0.1), HATCH_AT + Vector3(0.0, 0.2, -0.04), StylePalette.WOOD)
	_prompt = Label3D.new()
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.no_depth_test = true
	_prompt.fixed_size = true
	_prompt.pixel_size = 0.0012
	_prompt.font_size = 28
	_prompt.outline_size = 8
	_prompt.modulate = Color(1.0, 0.92, 0.75)
	_prompt.visible = false
	add_child(_prompt)


func _piece(size: Vector3, at: Vector3, color: Color) -> void:
	var piece := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	paint.roughness = 1.0
	box.material = paint
	piece.mesh = box
	piece.position = at
	add_child(piece)
