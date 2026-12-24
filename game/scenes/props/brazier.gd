class_name Brazier
extends Node3D
## Brasero de hierro: brasas, una llama baja y luz cálida que tiembla un poco. Da luz a la fortaleza y
## marca por dónde se pasa (ascua = fuego = lugar seguro de ver, docs/16 §2). No quema ni se puede usar.

const HEIGHT: float = 1.05
const ENERGY: float = 1.9
const RANGE: float = 9.0

var light: OmniLight3D
var _flame: MeshInstance3D
var _time: float = 0.0


func _ready() -> void:
	add_to_group("braziers")
	_time = position.x * 1.7 + position.z  # Que no tiemblen todos a la vez.
	var iron := _material(StylePalette.SLATE_DARK)
	for i in 3:
		var leg := _mesh(_box(Vector3(0.06, HEIGHT, 0.06)), iron)
		var turn := Basis(Vector3.UP, i * TAU / 3.0)
		leg.transform = Transform3D(turn * Basis(Vector3.BACK, 0.22), turn * Vector3(0.24, HEIGHT * 0.47, 0.0))
	var bowl := CylinderMesh.new()
	bowl.top_radius = 0.42
	bowl.bottom_radius = 0.24
	bowl.height = 0.28
	bowl.radial_segments = 10
	bowl.rings = 1
	_mesh(bowl, iron).position.y = HEIGHT
	var embers := CylinderMesh.new()
	embers.top_radius = 0.34
	embers.bottom_radius = 0.36
	embers.height = 0.06
	embers.radial_segments = 10
	embers.rings = 1
	_mesh(embers, _glow(Color("b8501c"), 0.9)).position.y = HEIGHT + 0.13
	var tongue := CylinderMesh.new()
	tongue.top_radius = 0.0
	tongue.bottom_radius = 0.2
	tongue.height = 0.5
	tongue.radial_segments = 7
	tongue.rings = 1
	_flame = _mesh(tongue, _glow(Color("d96a1e"), 1.1))
	_flame.position.y = HEIGHT + 0.38
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light = OmniLight3D.new()
	light.light_color = Color(1.0, 0.64, 0.32)
	light.light_energy = ENERGY
	light.omni_range = RANGE
	light.shadow_enabled = false
	light.distance_fade_enabled = true  # De lejos no cuesta.
	light.distance_fade_begin = 45.0
	light.distance_fade_length = 10.0
	light.position.y = HEIGHT + 0.7
	add_child(light)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 0.38
	cylinder.height = HEIGHT + 0.2
	shape.shape = cylinder
	shape.position.y = cylinder.height * 0.5
	body.add_child(shape)
	add_child(body)


func _process(delta: float) -> void:
	_time += delta
	var flicker: float = 0.86 + 0.09 * sin(_time * 9.0) + 0.05 * sin(_time * 21.3 + 1.0)
	light.light_energy = ENERGY * flicker
	_flame.scale = Vector3(1.0, 0.8 + 0.5 * (flicker - 0.72), 1.0)
	_flame.rotation.y = _time * 0.7


func _mesh(mesh: Mesh, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.visibility_range_end = 90.0
	add_child(node)
	return node


static func _box(size: Vector3) -> BoxMesh:
	var box := BoxMesh.new()
	box.size = size
	return box


static func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.9
	return m


static func _glow(color: Color, energy: float) -> StandardMaterial3D:
	var m := _material(color.darkened(0.75))  # Que la luz de al lado no la vuelva amarilla.
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m
