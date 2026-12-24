class_name EnemySurrender
extends EnemyState
## Se rinde: suelta el arma, que cae delante de él, y se queda de rodillas. No sale de aquí si no lo matan.


func enter(_msg: Dictionary) -> void:
	enemy.hitbox.deactivate()
	enemy.body.set_trail(false)
	enemy.body.set_blocking(false)
	enemy.body.play_action(&"kneel", 0.0, 1.0, 0.35)
	var held := enemy.body.get_node("YBot/Skeleton3D/RightHand/Sword") as Node3D
	held.visible = false
	var fallen := MeshInstance3D.new()
	var blade := BoxMesh.new()
	blade.size = Vector3(0.05, 0.02, 0.42)
	blade.material = StylePalette.material(StylePalette.STEEL)
	fallen.mesh = blade
	fallen.top_level = true
	enemy.add_child(fallen)
	fallen.global_position = enemy.global_position + enemy.get_facing() * 0.8 + Vector3.UP * 0.02
	fallen.rotation.y = 0.7
	Sfx.play(&"snare_set", fallen.global_position)


func physics_update(delta: float) -> void:
	enemy.move_horizontal(Vector3.ZERO, 0.0, delta, 12.0)
	if enemy.target:
		enemy.face_target(delta, 0.4)
