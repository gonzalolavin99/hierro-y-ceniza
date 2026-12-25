class_name StandingDov
extends Node3D
## Dov, de pie, en la Frontera (Acto IV, docs/20 §7): con los carros del Regente si Kael le habló de órdenes, o junto a
## Aren si le dijo la verdad. Al acercarse Kael dice una frase, una vez por partida. No se le puede golpear.

const TALK_RANGE: float = 4.5
const LOOK_RANGE: float = 11.0

## Lo que dice (VoiceLines "dov"). Vacío = calla.
var event: StringName = &""
## Está solo si se cumple `here_if`, y no si se cumple `gone_if`.
var here_if: StringName = &""
var gone_if: StringName = &""
## Se ha ido un rato (no quiere mirar la pelea).
var away: bool = false
## Cómo está: &"behind" (de pie) o &"sit" (en un tocón, pelando patatas al lado de Aren).
var manner: StringName = &"behind"
var body: Mannequin
var stool: Node3D
var _wall: StaticBody3D
var _player: Player


func _ready() -> void:
	add_to_group("dov")
	body = Dov.MANNEQUIN.instantiate() as Mannequin
	body.weapon = Mannequin.Weapon.NONE
	body.body_color = Dov.COLOR
	body.outfit = Outfit.DOV
	add_child(body)
	settle()
	_wall = StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	_wall.add_child(shape)
	add_child(_wall)


## A lo suyo (también después de una escena).
func settle() -> void:
	body.at_ease(manner)
	if manner == &"sit":
		Potato.give(body)


func is_here() -> bool:
	return not away and (here_if == &"" or Story.heard(here_if)) and (gone_if == &"" or not Story.heard(gone_if))


func _sync() -> void:
	if visible == is_here():
		return
	visible = not visible
	if stool:
		stool.visible = visible
	if visible:
		settle()
	_wall.collision_layer = 1 if visible else 0


func _process(_delta: float) -> void:
	_sync()
	if not visible:
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	if get_tree().get_first_node_in_group("cutscene") != null:  # La escena decide a dónde mira.
		return
	var distance: float = global_position.distance_to(_player.global_position)
	if distance < LOOK_RANGE:
		body.look_at_point(_player.global_position + Vector3.UP * 1.6)
	else:
		body.look_ahead()
	if event == &"" or distance > TALK_RANGE or _player.is_dead():
		return
	var mark: StringName = StoryMarks.villager(StringName("dov_%s" % event))
	if not Story.heard(mark) and Voice.say(&"dov", event, global_position + Vector3.UP * 1.6):
		body.acting.talk(Voice.last_seconds, &"sad")
		Story.mark_heard(mark)
		SaveGame.save(_player)
