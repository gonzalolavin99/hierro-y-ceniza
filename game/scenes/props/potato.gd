class_name Potato
extends RefCounted
## Las patatas de Aren (docs/22 §3.7): una en la izquierda y un cuchillo corto en la derecha. Quien las tiene, pela.

const NAMES: Array[StringName] = [&"PeelPotato", &"PeelKnife"]


## Le da la patata y el cuchillo a `body`, y se pone a pelar (sentado).
static func give(body: Mannequin) -> void:
	take(body)
	var potato := MeshInstance3D.new()
	potato.name = NAMES[0]
	var ball := SphereMesh.new()
	ball.radius = 0.042
	ball.height = 0.1
	ball.radial_segments = 10
	ball.rings = 6
	ball.material = StylePalette.material(StylePalette.STRAW.lerp(StylePalette.EARTH, 0.35))
	potato.mesh = ball
	potato.position = Vector3(0.0, 0.1, 0.045)
	potato.rotation.z = 1.2
	body.bone_attachment(Bones.name(&"LeftHand")).add_child(potato)
	var knife := Node3D.new()
	knife.name = NAMES[1]
	knife.position = Vector3(0.02, 0.09, 0.03)
	var batch := BlockBatch.new()
	for part: Array in [[Vector3(-0.09, 0.0, 0.0), Vector3(0.1, 0.018, 0.004), StylePalette.STEEL], [Vector3(0.0, 0.0, 0.0), Vector3(0.09, 0.022, 0.018), StylePalette.WOOD]]:
		var box := BoxMesh.new()
		box.size = part[1]
		batch.add(box, Transform3D(Basis(), part[0]), part[2])
	batch.build(knife)
	body.bone_attachment(Bones.name(&"RightHand")).add_child(knife)


static func take(body: Mannequin) -> void:
	for side: StringName in [&"LeftHand", &"RightHand"]:
		for held in body.bone_attachment(Bones.name(side)).get_children():
			if held.name in NAMES:
				held.name = "Gone"
				held.queue_free()


static func has(body: Mannequin) -> bool:
	return body.bone_attachment(Bones.name(&"LeftHand")).has_node(NodePath(NAMES[0]))


## Unas cuantas pasadas de cuchillo.
static func peel(body: Mannequin, seconds: float) -> void:
	var near: PackedVector3Array = BodyActing.pose(&"peel")
	var out: PackedVector3Array = BodyActing.pose(&"peel_out")
	var moves: Array = []
	var t: float = 0.3
	while t < seconds:
		moves.append([t, near])
		moves.append([t + 0.75, out])
		moves.append([t + 1.15, near])
		t += 1.6
	body.acting.perform(moves, 0.4)
