class_name MountainRing
extends Node3D
## Las montañas de alrededor: el Paso de Hierro está entre cumbres (docs/11). Dos cordilleras lejanas, solo silueta,
## una más clara que otra; toman el color de la niebla de cada zona (ZoneMood las actualiza), así siempre quedan
## "detrás del aire". Dos mallas, sin sombras: no cuestan casi nada.

## [radio (m), altura mínima, altura máxima, cuánto más oscura que la niebla]
const RANGES: Array = [[330.0, 60.0, 125.0, 0.07], [250.0, 26.0, 66.0, 0.15]]
const PEAKS: int = 34

var _materials: Array[StandardMaterial3D] = []


func _ready() -> void:
	add_to_group("mountains")
	for i in RANGES.size():
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.disable_fog = true
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_materials.append(material)
		var ring := MeshInstance3D.new()
		ring.mesh = _ridge(RANGES[i], 21 + i)
		ring.material_override = material
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ring)


func tint(fog: Color) -> void:
	for i in _materials.size():
		_materials[i].albedo_color = fog.darkened(RANGES[i][3])


## Una tira de triángulos en círculo: cumbres y collados a alturas distintas, siempre los mismos.
static func _ridge(shape: Array, noise_seed: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = noise_seed
	var tops := PackedVector3Array()
	for i in PEAKS * 2:
		var angle: float = (i + rng.randf_range(-0.3, 0.3)) * TAU / (PEAKS * 2)
		var height: float = rng.randf_range(shape[1], shape[2]) * (1.0 if i % 2 == 0 else 0.55)
		tops.append(Vector3(cos(angle) * shape[0], height, sin(angle) * shape[0]))
	var points := PackedVector3Array()
	for i in tops.size():
		var a: Vector3 = tops[i]
		var b: Vector3 = tops[(i + 1) % tops.size()]
		var low_a := Vector3(a.x, -20.0, a.z)
		var low_b := Vector3(b.x, -20.0, b.z)
		points.append_array([a, b, low_a, b, low_b, low_a])
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
