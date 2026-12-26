extends Node
## Herramienta: en qué segundo de cada animación llega el arma (o el pie) más lejos hacia delante, a la altura de un cuerpo. Sirve para
## poner bien "impact" en game/data/attacks. WHO=training_soldier Godot --headless --fixed-fps 60 --path game res://tests/clip_reach.tscn

const CLIPS: Array[StringName] = [&"slash_a", &"slash_b", &"slash_c", &"slash_d", &"shove", &"kick", &"sweep_low", &"combo_one_hand", &"combo_two_hand", &"combo_long", &"spin", &"leap"]


func _ready() -> void:
	add_child(load("res://scenes/levels/test_level.tscn").instantiate())
	for other: Node in get_tree().get_nodes_in_group("enemies"):
		other.queue_free()
	var enemy: Enemy = load("res://scenes/enemies/%s.tscn" % OS.get_environment("WHO")).instantiate()
	add_child(enemy)
	enemy.global_position = Vector3(0, 0, 17)
	enemy.aggro_range = 0.0
	enemy.process_mode = Node.PROCESS_MODE_DISABLED
	enemy.body.process_mode = Node.PROCESS_MODE_ALWAYS
	for clip: StringName in CLIPS:
		var kick: bool = clip == &"kick" or clip == &"shove"
		enemy.body.play_action(clip, 0.0, 1.0, 0.0)
		var line: String = "%-15s" % clip
		var last: float = -1.0
		for i in 200:
			await get_tree().physics_frame
			var t: float = enemy.body.action_time()
			if i > 5 and (t <= last):
				break
			last = t
			if i % 3 == 0:
				var at: Vector3 = enemy.body.bone_attachment(Bones.name(&"LeftToeBase" if clip == &"shove" else &"RightToeBase" if kick else &"RightHand")).global_position if kick else enemy.body.weapon_tip()
				var local: Vector3 = enemy.model.global_transform.affine_inverse() * at
				line += " %.2f:%.1f/%.1f/%.1f" % [t, -local.z, local.y, local.x]
		print(line)
	get_tree().quit()
