class_name MillWheel
extends Node3D
## La rueda de un molino de la Ciudad del Río: gira despacio, siempre, con el agua que le cae encima. Cuando cae Orme el
## agua baja con barro y casi no la mueve. El eje va a lo largo de su Z.

const RADIUS: float = 2.2
const SPEED: float = 0.55
const SPEED_MUDDY: float = 0.09
const PADDLES: int = 12

var way: float = 1.0
var _wheel: MeshInstance3D


func _ready() -> void:
	add_to_group("mill_wheels")
	var parts: Array = []
	for i in PADDLES:
		var turn := Basis(Vector3.BACK, TAU * i / PADDLES)
		parts.append([_slab(Vector3(0.09, 0.62, 0.8)), Transform3D(turn, turn * Vector3(0.0, RADIUS - 0.2, 0.0)), StylePalette.WOOD.darkened(0.1 * (i % 3))])
		for z: float in [-0.36, 0.36]:
			parts.append([_slab(Vector3(TAU * RADIUS / PADDLES * 0.94, 0.2, 0.09)), Transform3D(turn, turn * Vector3(0.0, RADIUS - 0.42, z)), RiverDressing.BEAM])
			if i % 2 == 0:
				parts.append([_slab(Vector3(0.13, RADIUS - 0.4, 0.09)), Transform3D(turn, turn * Vector3(0.0, (RADIUS - 0.4) * 0.5, z)), StylePalette.WOOD])
	parts.append([_slab(Vector3(0.42, 0.42, 1.5)), Transform3D(), RiverDressing.BEAM])
	parts.append([_slab(Vector3(0.5, 0.5, 0.16)), Transform3D(Basis(), Vector3(0.0, 0.0, 0.44)), StylePalette.SLATE_DARK])
	_wheel = MeshInstance3D.new()
	_wheel.mesh = BlockBatch.merge(parts)
	add_child(_wheel)
	_wheel.rotation.z = position.x


func _process(delta: float) -> void:
	_wheel.rotation.z += way * delta * (SPEED_MUDDY if Story.heard(StoryMarks.BOSS_ORME) else SPEED)


static func _slab(size: Vector3) -> BoxMesh:
	var box := BoxMesh.new()
	box.size = size
	return box
