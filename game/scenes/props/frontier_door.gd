class_name FrontierDoor
extends Node3D
## La puerta de la frontera, detrás de Aren: dos hojas pesadas y una tranca. Es lo que él guarda. Solo se abre si Aren cae
## (docs/22 §3.9). El origen es el centro del umbral; por dentro se mira hacia +Z.

const HALF: float = 2.55
const OPEN: float = 1.25

var _leaves: Array[Node3D] = []
var _bar: Node3D
var _wall: StaticBody3D


func _ready() -> void:
	add_to_group("frontier_door")
	var wood: Color = StylePalette.WOOD
	for side: float in [-1.0, 1.0]:
		var leaf := Node3D.new()
		leaf.position = Vector3(side * HALF, 0.0, 0.0)
		add_child(leaf)
		_leaves.append(leaf)
		var batch := BlockBatch.new()
		for i in 5:
			_piece(batch, Vector3(-side * (0.25 + i * 0.505), 2.3, -0.12), Vector3(0.48, 4.6 + 0.1 * sin(i * 2.1 + side), 0.2), wood.darkened(0.12 + 0.05 * (i % 3)))
		for y: float in [0.9, 3.4]:
			_piece(batch, Vector3(-side * HALF * 0.5, y, -0.28), Vector3(HALF - 0.06, 0.24, 0.1), StylePalette.SLATE_DARK)
		batch.build(leaf)
	_wall = StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(5.2, 5.0, 0.4)
	shape.shape = box
	shape.position = Vector3(0.0, 2.5, 0.0)
	_wall.add_child(shape)
	add_child(_wall)
	_bar = Node3D.new()
	add_child(_bar)
	var beam := BlockBatch.new()
	_piece(beam, Vector3(0.0, 2.15, -0.42), Vector3(5.8, 0.34, 0.26), wood.lightened(0.05))
	beam.build(_bar)


## Abierta (0 = cerrada, 1 = de par en par). La tranca ya está en el suelo.
func set_open(amount: float) -> void:
	_bar.position = Vector3(0.0, -2.0, -0.35) if amount > 0.0 else Vector3.ZERO
	_wall.collision_layer = 0 if amount > 0.0 else 1
	for i in 2:
		_leaves[i].rotation.y = (-1.0 if i == 0 else 1.0) * OPEN * amount


## La empuja uno solo: cuesta arrancar.
func push(seconds: float) -> void:
	set_open(0.001)
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(set_open, 0.001, 1.0, seconds)
	Sfx.play(&"creak", global_position + Vector3.UP, 4.0)
	get_tree().create_timer(seconds * 0.45).timeout.connect(func() -> void: Sfx.play(&"creak", global_position + Vector3.UP, 2.0))


static func _piece(batch: BlockBatch, at: Vector3, size: Vector3, color: Color) -> void:
	var box := BoxMesh.new()
	box.size = size
	batch.add(box, Transform3D(Basis(), at), color)
