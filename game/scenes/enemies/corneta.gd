class_name Corneta
extends Enemy
## El corneta de Aren (Acto IV, docs/20 §4). Casi no pelea: en cuanto empieza la pelea se aparta, toma aire y toca el
## cuerno (estado Horn). Todos los hombres de Aren que lo oyen acuden y recobran la guardia. Interrumpirlo es la
## respuesta: un virote, un golpe, o la fruta de Frank.

const HEARD_AT: float = 45.0
const CALL_SECONDS: float = 14.0
const AGAIN_AFTER: float = 16.0
## Interrumpido, tarda menos en volver a intentarlo.
const RETRY_AFTER: float = 7.0

var horn: Node3D
var _next_horn: float = 0.0


func _ready() -> void:
	super()
	horn = Node3D.new()
	horn.name = "Horn"
	body.bone_attachment(Bones.name(&"RightHand")).add_child(horn)
	for i in 3:  # Tres tramos que se abren y se curvan.
		var piece := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.bottom_radius = 0.014 + i * 0.014
		cone.top_radius = cone.bottom_radius + 0.015
		cone.height = 0.13
		cone.radial_segments = 8
		cone.rings = 1
		cone.material = StylePalette.material(StylePalette.BONE.darkened(0.1 * (2 - i)))
		piece.mesh = cone
		piece.position = Vector3(0.0, 0.06 + i * 0.105, 0.012 * i * i)
		piece.rotation.x = 0.22 * i
		horn.add_child(piece)
	horn.visible = false


func _physics_process(delta: float) -> void:
	super(delta)
	if has_target() and Squad.clock() >= _next_horn and state_name() in [&"Idle", &"Chase", &"Circle"]:
		state_machine.transition_to(&"Horn")


## Los que lo oirían, vivos y de los suyos.
func listeners() -> Array[Enemy]:
	var all: Array[Enemy] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		var other := node as Enemy
		if other != self and other.cordon and not other.is_dead() and other.global_position.distance_to(global_position) <= HEARD_AT:
			all.append(other)
	return all


func blow() -> void:
	_next_horn = Squad.clock() + AGAIN_AFTER
	Sfx.play(&"horn", lock_point())
	for other in listeners():
		other.answer_horn(CALL_SECONDS)


func interrupted() -> void:
	_next_horn = Squad.clock() + RETRY_AFTER


func receive_hit(hit: HitData) -> int:
	var blowing: bool = state_name() == &"Horn"
	var result: int = super(hit)
	if blowing and result == HitData.Result.HIT and state_name() == &"Horn":
		state_machine.transition_to(&"Recoil", {"long": true})
	return result


func respawn() -> void:
	super()
	_next_horn = 0.0
