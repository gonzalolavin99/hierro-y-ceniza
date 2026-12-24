class_name Ilse
extends Enemy
## Ilse, la Cazadora (Acto II, docs/18 §5): la pelea contraria a la de Varga. Dispara de lejos, retrocede, deja cepos y,
## al perder cierta vida, rompe un saquito de humo y cambia de peñasco (estado Hide). No sabe bloquear: si Kael
## llega hasta ella, la hiere. La arena le dice dónde están los peñascos.

## Fracciones de vida (en cada fase) en las que se esconde.
const HIDE_AT: Array[float] = [0.68, 0.36]
const CAN_HIDE_FROM: Array[StringName] = [&"Idle", &"Chase", &"Circle", &"Attack", &"Recoil", &"Evade"]
## Más lejos que esto del centro, retrocede hacia dentro.
const EDGE: float = 12.0

## Centro de la arena y peñascos (en el mundo).
var home: Vector3
var rocks: PackedVector3Array = PackedVector3Array()
## Cuántas veces se ha escondido ya en esta fase.
var _hides: int = 0


func _ready() -> void:
	super()
	phase_changed.connect(func(_phase: int) -> void: _hides = 0)


func _physics_process(delta: float) -> void:
	super(delta)
	if _hides < HIDE_AT.size() and health.ratio() <= HIDE_AT[_hides] and health.current > 0.0 \
			and not rocks.is_empty() and has_target() and state_name() in CAN_HIDE_FROM:
		_hides += 1
		state_machine.transition_to(&"Hide")


func is_hiding() -> bool:
	return state_name() == &"Hide"


## Un golpe o un virote en su escondite la saca de él, descolocada.
func receive_hit(hit: HitData) -> int:
	var result: int = super(hit)
	if result == HitData.Result.HIT and is_hiding():
		state_machine.transition_to(&"Recoil")
	return result


func respawn() -> void:
	super()
	_hides = 0


## Retrocede sin arrinconarse: cerca del borde, gira hacia el centro.
func retreat_direction() -> Vector3:
	var away: Vector3 = super()
	var inward: Vector3 = home - global_position
	inward.y = 0.0
	if inward.length() < EDGE:
		return away
	var side: Vector3 = away.cross(Vector3.UP)
	if side.dot(inward) < 0.0:
		side = -side
	return (side + inward.normalized() * 0.6).normalized()
