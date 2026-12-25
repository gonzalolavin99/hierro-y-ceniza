class_name Corneta
extends Enemy
## El corneta de Aren (Acto IV, docs/20 §4). Casi no pelea: en cuanto empieza la pelea se aparta, toma aire y toca el
## cuerno (estado Horn). Todos los hombres de Aren que lo oyen acuden y recobran la guardia. Interrumpirlo es la
## respuesta: un virote, un golpe, o la fruta de Frank. Tiene diecisiete años y no se le puede matar: vencido, suelta el cuerno y
## se va para dentro (docs/22 §5).

const HEARD_AT: float = 45.0
const CALL_SECONDS: float = 14.0
const AGAIN_AFTER: float = 16.0
## Interrumpido, tarda menos en volver a intentarlo.
const RETRY_AFTER: float = 7.0

## Por dónde se va (plano del nivel): entra por la puerta del fuerte.
const WAY_HOME: Array[Vector3] = [Vector3(0.0, 0.0, 193.0), Vector3(0.0, 0.0, 201.0), Vector3(-9.0, 0.0, 212.0)]
const RUN: float = 4.2
const GONE_AFTER: float = 14.0

var horn: Node3D
var _dropped: Node3D
var _way: Array[Vector3] = []
var _leaving: float = 0.0
var _next_horn: float = 0.0


func _ready() -> void:
	super()
	yields = true
	death_line = &"horn_quits"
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
	get_tree().call_group("shelter_lights", "go_dark")  # Dentro, esconden a los suyos.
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


## Sin sangre: el golpe es de plano.
func receive_deathblow(_attacker: Node3D) -> void:
	Sfx.play(&"block", lock_point())
	CombatFX.sparks(lock_point(), 10, 4.0)
	deathblows_left = 0
	health.current = 0.0
	health.changed.emit(0.0, health.max_health)
	state_machine.transition_to(&"Dead")


func give_up() -> void:
	horn.visible = false
	body.stop_action(0.2)
	body.acting.stop_moves(0.2)
	body.at_ease(&"calm")
	body.look_ahead()
	_leaving = 0.0
	_way.assign(WAY_HOME.map(Relief.to_world))
	_dropped = horn.duplicate() as Node3D
	_dropped.visible = true
	_dropped.top_level = true
	add_child(_dropped)
	_dropped.global_transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), global_position + get_facing() * 0.4 + Vector3.UP * 0.05)


func walk_off(delta: float) -> void:
	_leaving += delta
	if _leaving < 0.7 or not visible:
		move_horizontal(Vector3.ZERO, 0.0, delta)
		return
	var to: Vector3 = _way[0] - global_position if not _way.is_empty() else Vector3.ZERO
	to.y = 0.0
	if to.length() < 0.6 and not _way.is_empty():
		_way.pop_front()
	if _way.is_empty() or _leaving > GONE_AFTER:
		visible = false
		return
	move_horizontal(to.normalized(), RUN, delta)
	face_direction(to.normalized(), delta)


func respawn() -> void:
	super()
	visible = true
	body.at_ease(&"")
	if _dropped:
		_dropped.queue_free()
		_dropped = null
	_next_horn = 0.0
