class_name TravelPoint
extends Node3D
## Paso de un acto a otro: un portón de tablas entre dos postes. Junto a él, "Y  Subir a la Montaña Alta": la
## pantalla se funde, la partida se guarda ya en el nivel nuevo (SaveGame.travel) y se carga su escena.
## Con `needs` (una marca de la historia) está cerrado hasta que se cumple. Se cruza hacia −Z.

const USE_RANGE: float = 2.6
const FADE: float = 0.7
const DOOR: Vector3 = Vector3(2.2, 2.8, 0.16)

## Lo que se lee al acercarse, después del botón.
@export var action_text: String = "Seguir"
## Lo que se lee si todavía está cerrado.
@export var locked_text: String = "Cerrado"
## Marca de la historia que lo abre (vacío = siempre abierto).
@export var needs: StringName = &""
## Lo que se lee si ya está abierto pero su nivel todavía no existe (sin `to_level`).
@export var coming_text: String = "Continuará"
## Nivel al que lleva (GameInfo.LEVELS) y dónde aparece Kael allí.
@export var to_level: StringName = &""
@export var arrival: Vector3 = Vector3.ZERO
@export var arrival_facing: float = 0.0

## Para las pruebas: guarda el viaje pero no cambia de escena.
var dry_run: bool = false
var traveling: bool = false
var _player: Player
var _prompt: Label3D


func _ready() -> void:
	add_to_group("interactables")
	add_to_group("travel_points")
	_build()


func is_unlocked() -> bool:
	return to_level != &"" and _is_open()


func _is_open() -> bool:
	return needs == &"" or Story.heard(needs)


func near(player: Player) -> bool:
	if player == null:
		return false
	var d: Vector3 = player.global_position - global_position
	return Vector2(d.x, d.z).length() <= USE_RANGE and absf(d.y) < 2.0


func offers_interaction(player: Player) -> bool:
	return is_unlocked() and not traveling and near(player) and player.state_machine.current.name == &"Ground"


func _process(_delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	_prompt.visible = near(_player) and not traveling and not _player.is_dead()
	if not _prompt.visible:
		return
	_prompt.text = (InputSetup.label(&"interact") + "  " + action_text) if is_unlocked() else (coming_text if _is_open() else locked_text)
	if offers_interaction(_player) and Input.is_action_just_pressed("interact"):
		travel()


func travel() -> void:
	if traveling:
		return
	traveling = true
	_player.state_machine.transition_to(&"Scripted")
	Camps.fade_to(1.0, FADE)
	await get_tree().create_timer(FADE + 0.1, false).timeout
	if not SaveGame.travel(_player, to_level, arrival, arrival_facing):
		# Escenario suelto, sin partida: no hay viaje que guardar.
		Camps.fade_to(0.0, FADE)
		_player.state_machine.transition_to(&"Ground")
		traveling = false
		return
	Camps.fade_to(0.0, 0.9)
	if not dry_run:
		get_tree().change_scene_to_file(GameInfo.LEVELS[to_level])


func _build() -> void:
	var batch := BlockBatch.new()
	for x: float in [-1.0, 1.0]:
		_piece(batch, Vector3(x * (DOOR.x * 0.5 + 0.15), DOOR.y * 0.5 + 0.1, 0.0), Vector3(0.3, DOOR.y + 0.2, 0.34), StylePalette.WOOD)
	_piece(batch, Vector3(0.0, DOOR.y + 0.3, 0.0), Vector3(DOOR.x + 0.8, 0.3, 0.38), StylePalette.WOOD)
	for i in 5:
		_piece(batch, Vector3((i - 2) * DOOR.x / 5.0, DOOR.y * 0.5, 0.0), Vector3(DOOR.x / 5.0 - 0.03, DOOR.y, DOOR.z), StylePalette.WOOD.darkened(0.25 + 0.05 * (i % 2)))
	for y: float in [0.6, 2.1]:
		_piece(batch, Vector3(0.0, y, 0.1), Vector3(DOOR.x, 0.16, 0.06), StylePalette.LEATHER)
	batch.build(self)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(DOOR.x + 0.6, DOOR.y + 0.4, 0.3)
	shape.shape = box
	shape.position.y = box.size.y * 0.5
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
	_prompt.position = Vector3(0.0, 1.7, 0.5)
	_prompt.visible = false
	add_child(_prompt)


static func _piece(batch: BlockBatch, at: Vector3, size: Vector3, color: Color) -> void:
	var box := BoxMesh.new()
	box.size = size
	batch.add(box, Transform3D(Basis(), at), color)
