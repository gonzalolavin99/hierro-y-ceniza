class_name Aren
extends Enemy
## El general Aren (Acto IV, docs/20 §7): viejo, cansado y el mejor de todos. Espera sentado, con la espada en el suelo; no se
## le puede golpear mientras habla. Lleva mandil debajo de la coraza: pela patatas. Tres golpes mortales: 1, el muro (escudo, paciencia); 2, el maestro (la serie de Varga,
## el golpe de Bram, el salto atrás de Ilse: se los enseñó él, y los nombra la primera vez); 3, tira el escudo y empuña a
## dos manos, con tajos que esperan y amagos.

## Ataques de la fase 2 que nombra la primera vez que los da.
const LESSONS: Dictionary[StringName, StringName] = {&"aren_varga": &"like_varga", &"aren_bram": &"like_bram", &"aren_ilse": &"like_ilse"}
const SEAT_HEIGHT: float = 1.15

## Sentado o hablando: aún no pelea.
var waiting: bool = true
var _taught: Array[StringName] = []
var _holder: ShieldHolder
var _peel_in: float = 0.0


func _ready() -> void:
	super()
	_holder = body.find_children("*", "ShieldHolder", true, false).front() as ShieldHolder
	state_machine.state_changed.connect(_on_state_changed)
	rest()


## Vuelve a su tocón, con el escudo y la espada a un lado.
func rest() -> void:
	waiting = true
	aggro_range = 0.0
	carry_shield(false)
	state_machine.transition_to(&"Scripted")
	body.at_ease(&"sit")
	Potato.give(body)


## De pie, tranquilo, sin armas en la mano.
func stand() -> void:
	body.acting.stop_moves(0.3)
	Potato.take(body)
	if body.acting.manner == &"sit":  # Un paso al frente, para salir del tocón.
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "global_position", global_position + get_facing() * 0.5, 0.7)
	body.at_ease(&"calm")


## Coge la espada y el escudo.
func take_arms() -> void:
	waiting = false
	body.acting.stop_moves(0.1)
	Potato.take(body)
	body.at_ease(&"")
	body.look_ahead()
	carry_shield(true)


func carry_shield(carried: bool) -> void:
	if _holder:
		_holder.visible = carried


func has_shield() -> bool:
	return _holder != null and _holder.visible


## Dónde está el escudo ahora (para dejarlo caer).
func shield_transform() -> Transform3D:
	return _holder.global_transform if _holder else global_transform


func respawn() -> void:
	super()
	_taught.clear()


func receive_hit(hit: HitData) -> int:
	return HitData.Result.IGNORED if waiting else super(hit)


func receive_blast(origin: Vector3, damage: float, posture_damage: float) -> void:
	if not waiting:
		super(origin, damage, posture_damage)


func receive_smoke() -> void:
	if not waiting:
		super()


## Mientras espera, a lo suyo.
func _process(delta: float) -> void:
	if not waiting or body.acting.manner != &"sit" or get_tree().get_first_node_in_group("cutscene") != null:
		_peel_in = 0.0
		return
	_peel_in -= delta
	if _peel_in <= 0.0:
		Potato.peel(body, 9.0)
		_peel_in = 11.5


func _on_state_changed(state: StringName) -> void:
	if state != &"Attack":
		return
	var pattern: StringName = (state_machine.current as EnemyAttackState).pattern
	if LESSONS.has(pattern) and pattern not in _taught and Voice.say(voice, LESSONS[pattern], lock_point()):
		_taught.append(pattern)
