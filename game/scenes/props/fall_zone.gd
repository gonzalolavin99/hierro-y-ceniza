class_name FallZone
extends Area3D
## El fondo de un barranco: si Kael cae hasta aquí, muere, y el relato vuelve a su última fogata. Su morral queda
## arriba, donde pisó por última vez (Player.drop_xp), nunca en el fondo.

@export var size: Vector3 = Vector3(100.0, 4.0, 100.0)


func _ready() -> void:
	add_to_group("fall_zones")
	collision_layer = 0
	collision_mask = 2  # Kael.
	monitorable = false
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	var player := body as Player
	if player == null or player.is_dead():
		return
	player.engaged_enemy = null  # Nadie celebra una caída.
	player.health.take_damage(player.health.max_health * 10.0)
	player.state_machine.transition_to(&"Dead")
