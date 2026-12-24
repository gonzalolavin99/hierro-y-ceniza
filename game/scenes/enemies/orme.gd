class_name Orme
extends Enemy
## Tobías Orme, el Ingeniero (Acto III, docs/19 §6). En la fase 1 no pelea él, sino su máquina (OrmeMachine): va subido en
## ella, los golpes a las patas le cuentan a él, y al romperse su postura cae al suelo delante de Kael. Si nadie lo remata,
## vuelve a subir. Tras el primer golpe mortal la máquina queda rota y pelea a pie.

const FALL_TIME: float = 0.5
const CLIMB_TIME: float = 0.7
## A qué distancia del centro de la máquina cae.
const FALL_REACH: float = 3.7
## Estados que aguanta en el suelo sin volver a subir (en la fase 1).
const DOWN: Array[StringName] = [&"Broken", &"Rally", &"Dead", &"Scripted"]
## Vida a pie: esta parte es más corta.
const ON_FOOT_HEALTH: float = 190.0

var machine: OrmeMachine
## Subido en la máquina (o saltando hacia ella).
var riding: bool = false
var _machine_health: float
var _hop: float = 0.0
var _hop_time: float = 1.0
var _hop_from: Vector3
var _hop_to: Vector3


func _ready() -> void:
	super()
	_machine_health = health.max_health


## La arena le da su máquina, y sube.
func mount(its_machine: OrmeMachine) -> void:
	machine = its_machine
	machine.orme = self
	_ride_now()


func _ride_now() -> void:
	riding = true
	_hop = 0.0
	_touchable(false)
	global_position = machine.seat()
	reset_physics_interpolation()
	state_machine.transition_to(&"Ride")


func _touchable(on: bool) -> void:
	hurtbox.set_deferred("monitorable", on)
	set_deferred("collision_layer", _body_layer if on else 0)
	set_deferred("collision_mask", _body_mask if on else 0)


func _physics_process(delta: float) -> void:
	if _hop > 0.0:
		_fly(delta)
		return
	if not riding:
		super(delta)
		if machine and phase() == 1 and state_name() not in DOWN:
			_climb()
		return
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Player
	_look()
	velocity = Vector3.ZERO
	body.consume_root_motion()
	global_position = machine.seat()
	model.global_rotation.y = machine.global_rotation.y
	body.update_locomotion(Vector3.ZERO, get_facing())


## Cae de la máquina hacia Kael (o vuelve a ella) en un salto corto.
func _fly(delta: float) -> void:
	_hop = maxf(_hop - delta, 0.0)
	var t: float = 1.0 - _hop / _hop_time
	var goal: Vector3 = machine.seat() if riding else _hop_to
	global_position = _hop_from.lerp(goal, t) + Vector3.UP * sin(t * PI) * 0.7
	body.consume_root_motion()
	if _hop > 0.0:
		return
	velocity = Vector3.ZERO
	reset_physics_interpolation()
	if not riding:
		_touchable(true)
		CombatFX.dust(global_position, 0.5)


func _start_hop(to: Vector3, seconds: float) -> void:
	_hop_from = global_position
	_hop_to = to
	_hop_time = seconds
	_hop = seconds


func _climb() -> void:
	riding = true
	_touchable(false)
	state_machine.transition_to(&"Ride")
	_start_hop(machine.seat(), CLIMB_TIME)
	machine.rise()


func _fall_off() -> void:
	if not riding:
		return
	riding = false
	machine.slump()
	var way: Vector3 = target.global_position - machine.global_position if target else machine.global_basis.z
	way.y = 0.0
	way = way.normalized() if way.length() > 0.1 else machine.global_basis.z
	var to: Vector3 = machine.global_position + way * FALL_REACH
	if machine.is_outside(to):  # Contra el muro: hacia el centro del patio.
		way = (machine.home - machine.global_position) * Vector3(1.0, 0.0, 1.0)
		to = machine.global_position + way.normalized() * FALL_REACH
	face_direction(target.global_position - to if target else way, 1.0, 10.0)
	_start_hop(to, FALL_TIME)


func _on_posture_broken() -> void:
	_fall_off()
	super()


func _on_health_depleted() -> void:
	_fall_off()
	super()


## Arriba no le alcanza nada: la pólvora la sufre la máquina, el humo hace toser a sus hombres y no se le puede pisar.
func receive_blast(origin: Vector3, damage: float, posture_damage: float) -> void:
	if riding:
		machine.receive_blast(origin, damage, posture_damage)
	else:
		super(origin, damage, posture_damage)


func receive_smoke() -> void:
	if riding:
		machine.choke()
	else:
		super()


func receive_stomp(attacker: Node3D) -> void:
	if not riding:
		super(attacker)


func receive_deathblow(attacker: Node3D) -> void:
	if deathblows_left > 1:
		health.max_health = ON_FOOT_HEALTH
		machine.wreck()
	super(attacker)


func reset_to_post() -> void:
	if is_dead() and deathblows_left <= 0:
		return
	health.max_health = _machine_health
	super()
	if machine:
		machine.reset()
		_ride_now()
