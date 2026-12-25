class_name LitTent
extends Node3D
## Tienda larga del Abrigo (docs/22 §3.6), abierta por delante (−Z), con un farol colgado dentro: de noche brilla como una
## lámpara. Solo de vista (lo que choca lo pone el nivel). El farol se puede apagar: si suena el cuerno, los esconden.

const DEEP: float = 3.2
const TOP: float = 3.02
const FOOT: Vector3 = Vector3(2.75, 0.05, 0.0)
const LIGHT: float = 1.5
const FADE: float = 1.2

var lit: bool = true
var _light: OmniLight3D
var _canvas := ShaderMaterial.new()
var _lamp: StandardMaterial3D
var _level: float = 1.0


func _ready() -> void:
	add_to_group("lit_tents")
	_canvas.shader = load("res://scenes/props/lit_tent.gdshader")
	_canvas.set_shader_parameter("canvas", StylePalette.BONE.darkened(0.3))
	_build_canvas()
	_build_frame()
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.7, 0.4)
	_light.light_energy = LIGHT
	_light.omni_range = 6.5
	_light.shadow_enabled = false
	_light.position = Vector3(0.0, 1.9, -0.6)
	add_child(_light)
	set_process(false)


## Encender o apagar el farol, poco a poco.
func set_lit(on: bool) -> void:
	lit = on
	set_process(true)


func _process(delta: float) -> void:
	_level = move_toward(_level, 1.0 if lit else 0.0, delta / FADE)
	_light.light_energy = LIGHT * _level
	_light.visible = _level > 0.01
	_canvas.set_shader_parameter("lit", _level)
	_lamp.emission_energy_multiplier = 2.2 * _level
	if _level == (1.0 if lit else 0.0):
		set_process(false)


func _build_canvas() -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	const LONG: int = 9
	const HIGH: int = 6
	for side: float in [-1.0, 1.0]:
		for i in LONG:
			for j in HIGH:
				for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
					tool.add_vertex(_sheet(side, float(i + c.x) / LONG, float(j + c.y) / HIGH))
	for j in HIGH:  # El fondo, y las dos hojas de delante recogidas a los lados.
		var a: float = float(j) / HIGH
		var b: float = float(j + 1) / HIGH
		for end: float in [1.0]:
			var p: Vector3 = _sheet(-1.0, end, a)
			var q: Vector3 = _sheet(1.0, end, a)
			var r: Vector3 = _sheet(-1.0, end, b)
			var s: Vector3 = _sheet(1.0, end, b)
			for v: Vector3 in [p, q, r, q, s, r]:
				tool.add_vertex(v)
		for side: float in [-1.0, 1.0]:
			var out_a: Vector3 = _sheet(side, 0.0, a)
			var out_b: Vector3 = _sheet(side, 0.0, b)
			var in_a := Vector3(out_a.x * (0.45 + 0.5 * a * a), out_a.y, out_a.z - 0.12)
			var in_b := Vector3(out_b.x * (0.45 + 0.5 * b * b), out_b.y, out_b.z - 0.12)
			for v: Vector3 in [out_a, in_a, out_b, in_a, in_b, out_b]:
				tool.add_vertex(v)
	tool.generate_normals()
	var node := MeshInstance3D.new()
	node.mesh = tool.commit()
	node.material_override = _canvas
	add_child(node)


## La lona cae del caballete al suelo con algo de panza y se comba entre palo y palo. `down`: 0 arriba, 1 abajo.
func _sheet(side: float, along: float, down: float) -> Vector3:
	var z: float = lerpf(-DEEP, DEEP, along)
	var sag: float = 0.1 * absf(sin(along * PI * 3.0))
	var x: float = side * lerpf(0.06, FOOT.x, down) - side * sin(down * PI) * 0.16
	return Vector3(x, lerpf(TOP - sag * (1.0 - down), FOOT.y, down), z + 0.05 * sin(down * 9.0 + along * 5.0))


func _build_frame() -> void:
	var batch := BlockBatch.new()
	var wood: Color = StylePalette.WOOD.darkened(0.2)
	_pole(batch, Vector3(0.0, TOP, -DEEP - 0.25), Vector3(0.0, TOP, DEEP + 0.2), 0.06, wood)
	for z: float in [-DEEP + 0.05, 0.0, DEEP - 0.05]:
		_pole(batch, Vector3(0.0, 0.0, z), Vector3(0.0, TOP + 0.12, z), 0.055, wood)
	for side: float in [-1.0, 1.0]:
		for z: float in [-2.9, -1.0, 1.0, 2.9]:  # Vientos y estacas.
			_pole(batch, Vector3(side * 1.9, 1.05, z), Vector3(side * 3.35, 0.0, z * 1.08), 0.012, StylePalette.STRAW.darkened(0.3))
			_pole(batch, Vector3(side * 3.3, -0.1, z * 1.08), Vector3(side * 3.42, 0.22, z * 1.08), 0.035, wood)
		# Un jergón a cada lado, con su manta.
		_piece(batch, Vector3(side * 1.35, 0.16, 1.1), Vector3(0.85, 0.22, 1.9), StylePalette.STRAW.darkened(0.25))
		_piece(batch, Vector3(side * 1.35, 0.29, 1.3), Vector3(0.9, 0.08, 1.4), StylePalette.STEEL.darkened(0.25) if side > 0.0 else StylePalette.MOSS.darkened(0.05))
		_piece(batch, Vector3(side * 1.35, 0.32, 0.32), Vector3(0.55, 0.12, 0.32), StylePalette.BONE.darkened(0.12))
	_piece(batch, Vector3(0.0, 0.2, 2.5), Vector3(0.6, 0.4, 0.45), wood)
	_pole(batch, Vector3(0.0, TOP, -0.6), Vector3(0.0, 2.2, -0.6), 0.012, StylePalette.LEATHER)
	batch.build(self)
	var lamp := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = 0.13
	ball.height = 0.3
	ball.radial_segments = 8
	ball.rings = 4
	_lamp = StandardMaterial3D.new()
	_lamp.albedo_color = StylePalette.EMBER.darkened(0.6)
	_lamp.emission_enabled = true
	_lamp.emission = Color("f0a24c")
	_lamp.emission_energy_multiplier = 2.2
	ball.material = _lamp
	lamp.mesh = ball
	lamp.position = Vector3(0.0, 2.05, -0.6)
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lamp)


static func _pole(batch: BlockBatch, from: Vector3, to: Vector3, radius: float, color: Color) -> void:
	var run: Vector3 = to - from
	var up: Vector3 = run.normalized()
	var side: Vector3 = (Vector3.RIGHT if absf(up.x) < 0.8 else Vector3.FORWARD).cross(up).normalized()
	var stick := CylinderMesh.new()
	stick.top_radius = radius * 0.85
	stick.bottom_radius = radius
	stick.height = run.length()
	stick.radial_segments = 6
	stick.rings = 1
	batch.add(stick, Transform3D(Basis(side, up, side.cross(up)), (from + to) * 0.5), color)


static func _piece(batch: BlockBatch, at: Vector3, size: Vector3, color: Color) -> void:
	var box := BoxMesh.new()
	box.size = size
	batch.add(box, Transform3D(Basis(), at), color)
