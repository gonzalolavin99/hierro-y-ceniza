class_name Pavise
extends StaticBody3D
## El escudo de pie del ballestero: tablas altas clavadas en el suelo, delante de él. De frente lo para todo. Se tira de una
## patada, o se lo lleva el agua de un canal; al descansar vuelve a estar en pie.

const SIZE: Vector3 = Vector3(1.15, 1.3, 0.09)
const AHEAD: float = 0.75

var standing: bool = true
var _shape: CollisionShape3D
var _boards: Node3D


func _ready() -> void:
	top_level = true
	collision_layer = 1
	collision_mask = 0
	_shape = CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = SIZE + Vector3(0.0, 0.0, 0.08)
	_shape.shape = box
	_shape.position.y = SIZE.y * 0.5
	add_child(_shape)
	_boards = Node3D.new()
	add_child(_boards)
	var parts: Array = []
	for i in 5:
		var x: float = (i - 2) * SIZE.x / 5.0
		parts.append(Canal._piece(Vector3(x, SIZE.y * 0.5 - absf(i - 2) * 0.03, 0.0), Vector3(SIZE.x / 5.0 - 0.012, SIZE.y - absf(i - 2) * 0.06, 0.05), StylePalette.WOOD.darkened(0.12 * (i % 2))))
	for y: float in [0.3, 0.98]:
		parts.append(Canal._piece(Vector3(0.0, y, -0.035), Vector3(SIZE.x, 0.09, 0.03), StylePalette.SLATE_DARK))
		for i in 5:  # Los clavos.
			parts.append(Canal._piece(Vector3((i - 2) * SIZE.x / 5.0, y, -0.055), Vector3(0.03, 0.03, 0.02), StylePalette.SLATE))
	parts.append(Canal._piece(Vector3(0.0, 0.42, 0.24), Vector3(0.07, 0.95, 0.07), StylePalette.WOOD))
	parts[-1][1] = Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(0.0, 0.42, 0.24))
	var mesh := MeshInstance3D.new()
	mesh.mesh = BlockBatch.merge(parts, true)
	_boards.add_child(mesh)


## Delante de alguien que está en `post` mirando a −Z.
func plant(post: Transform3D) -> void:
	var facing: Vector3 = -post.basis.z.normalized()
	global_transform = Transform3D(Basis.looking_at(facing), post.origin + facing * AHEAD)
	reset_physics_interpolation()
	standing = true
	_boards.rotation = Vector3.ZERO
	_shape.set_deferred("disabled", false)


func fall() -> void:
	if not standing:
		return
	standing = false
	_shape.set_deferred("disabled", true)
	Sfx.play(&"slam", global_position, -8.0)
	CombatFX.dust(global_position + Vector3.UP * 0.1, 0.5)
	create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).tween_property(_boards, "rotation:x", PI * 0.47, 0.5)


## ¿Tapa a su dueño de alguien que está en `from`?
func covers(owner_enemy: Enemy, from: Vector3) -> bool:
	if not standing or owner_enemy.global_position.distance_to(global_position) > 1.3:
		return false
	var to: Vector3 = to_local(from)
	return to.z < 0.0 and absf(to.x) < 0.5 - to.z * 1.2
