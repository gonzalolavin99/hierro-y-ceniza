class_name Quarrel
extends Arrow
## Virote pesado del ballestero: más rápido que una flecha, y parado con la guardia rompe casi toda la postura. Desviado a
## tiempo no cuesta casi nada, y de lado se esquiva.

const FAST: float = 34.0
const HEAVY_DAMAGE: float = 26.0
const HEAVY_POSTURE: float = 78.0


static func spawn_heavy(parent: Node, from: Vector3, target: Vector3, owner_node: Node3D) -> Quarrel:
	var quarrel := Quarrel.new()
	quarrel.shooter = owner_node
	quarrel.damage = HEAVY_DAMAGE
	quarrel.posture_damage = HEAVY_POSTURE
	var way: Vector3 = (target - from).normalized()
	quarrel.velocity = way * FAST
	parent.add_child(quarrel)
	quarrel.global_position = from
	quarrel.look_at(from + way, Vector3.UP)
	return quarrel


func _build() -> void:
	super()
	scale = Vector3(2.0, 2.0, 0.85)
