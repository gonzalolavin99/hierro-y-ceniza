class_name MountainRing
extends Node3D
## El mundo de alrededor (docs/21): el cielo con sus nubes y las cumbres lejanas. El Paso de Hierro está entre montañas
## (docs/11): cordilleras con barrancas, bosque abajo y nieve arriba, que el aire va aclarando. Toman el color de la niebla
## de cada zona (ZoneMood llama a `tint`). Dos mallas, sin sombras: casi no cuestan.

const AROUND: int = 300
## Radios (m) de la malla: más juntos donde suben las primeras cumbres.
const RADII: Array[float] = [330.0, 352.0, 374.0, 396.0, 418.0, 440.0, 462.0, 484.0, 508.0, 534.0, 562.0, 592.0, 624.0, 658.0, 694.0, 732.0]
const HIGHEST: float = 330.0
const DOME: float = 900.0

## Lo altas que son aquí (1 = las del Paso) y dónde empieza la nieve (m).
var tall: float = 1.0
var snow_line: float = 150.0
var shape_seed: int = 21

var _peaks := ShaderMaterial.new()
var _sky := ShaderMaterial.new()
var _haze := Color.GRAY


func _ready() -> void:
	add_to_group("mountains")
	var world: Texture2D = load("res://assets/textures/surface_world.png")
	_peaks.shader = load("res://scenes/levels/far_peaks.gdshader")
	_peaks.set_shader_parameter("world", world)
	_peaks.set_shader_parameter("snow_line", snow_line)
	_add(range_mesh(shape_seed, tall), _peaks, "Peaks")
	_sky.shader = load("res://scenes/levels/sky_dome.gdshader")
	_sky.set_shader_parameter("world", world)
	var dome := SphereMesh.new()
	dome.radius = DOME
	dome.height = DOME * 2.0
	dome.radial_segments = 24
	dome.rings = 12
	var sky: MeshInstance3D = _add(dome, _sky, "Sky")
	sky.extra_cull_margin = 16384.0  # Va con la cámara (lo coloca el sombreado): no se descarta nunca.


func _add(mesh: Mesh, material: Material, title: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node


## El color del aire que hay delante de las cumbres.
func haze() -> Color:
	return _haze


## `fog`: la niebla de la zona; `sky`: su cielo (StylePalette.SKIES); `sun`: la luz.
func tint(fog: Color, sky: Array = StylePalette.SKIES[&"aldea"], sun: Color = Color("e8dcc8")) -> void:
	_haze = fog.lerp(sky[0], 0.35).darkened(0.04)
	_peaks.set_shader_parameter("haze", _haze)
	_peaks.set_shader_parameter("air", sky[4])
	_peaks.set_shader_parameter("light", sun)
	_sky.set_shader_parameter("horizon", fog.lerp(sky[1], 0.25))
	_sky.set_shader_parameter("zenith", sky[0])
	_sky.set_shader_parameter("lit", sky[1])
	_sky.set_shader_parameter("shade", sky[2])
	_sky.set_shader_parameter("cover", sky[3])
	_sky.set_shader_parameter("stars", sky[5])


## Por dónde está el sol (o la luna), para el resplandor del cielo.
func sun_way(way: Vector3) -> void:
	_sky.set_shader_parameter("sun_way", way)


## La cordillera en redondo: crestas afiladas (ruido «de lomos»), cada vez más altas hacia fuera, siempre las mismas.
static func range_mesh(noise_seed: int, tall_by: float) -> ArrayMesh:
	var ridges := FastNoiseLite.new()
	ridges.seed = noise_seed
	ridges.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ridges.frequency = 1.0 / 360.0
	ridges.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	ridges.fractal_octaves = 4
	ridges.fractal_gain = 0.36
	var broad := FastNoiseLite.new()
	broad.seed = noise_seed + 9
	broad.frequency = 1.0 / 330.0
	broad.fractal_octaves = 2
	var points := PackedVector3Array()
	for r in RADII.size():
		var radius: float = RADII[r]
		var out: float = float(r) / (RADII.size() - 1)
		for i in AROUND:
			var angle: float = TAU * (i + 0.5 * (r % 2)) / AROUND
			var x: float = cos(angle) * radius
			var z: float = sin(angle) * radius
			var crest: float = clampf(ridges.get_noise_2d(x, z) * 0.5 + 0.5, 0.0, 1.0)
			var swell: float = clampf(broad.get_noise_2d(x, z) * 1.1 + 0.66, 0.34, 1.0)
			var rise: float = smoothstep(0.0, 0.75, out) * 0.85 + 0.15
			points.append(Vector3(x, (pow(crest, 1.6) * swell * rise * HIGHEST - 40.0 * (1.0 - out)) * tall_by, z))
	var rough: PackedVector3Array = points.duplicate()  # Se liman las agujas de un solo vértice.
	for r in range(1, RADII.size() - 1):
		for i in AROUND:
			var near: float = 0.0
			for step: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				near += rough[(r + step.x) * AROUND + posmod(i + step.y, AROUND)].y
			points[r * AROUND + i].y = lerpf(rough[r * AROUND + i].y, near * 0.25, 0.55)
	var normals := PackedVector3Array()
	var shades := PackedColorArray()
	var indices := PackedInt32Array()
	for r in RADII.size():
		for i in AROUND:
			var side: Vector3 = points[r * AROUND + (i + 1) % AROUND] - points[r * AROUND + posmod(i - 1, AROUND)]
			var out: Vector3 = points[mini(r + 1, RADII.size() - 1) * AROUND + i] - points[maxi(r - 1, 0) * AROUND + i]
			normals.append(side.cross(out).normalized())
			var far: float = float(r) / (RADII.size() - 1)
			shades.append(Color(far, far, far))
			if r < RADII.size() - 1:
				var a: int = r * AROUND + i
				var b: int = r * AROUND + (i + 1) % AROUND
				indices.append_array([a, a + AROUND, b, b, a + AROUND, b + AROUND])
	for i in normals.size():
		if normals[i].y < 0.0:
			normals[i] = -normals[i]
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = shades
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
