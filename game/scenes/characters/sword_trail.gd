class_name SwordTrail
extends MeshInstance3D
## Estela del filo: una cinta que une las últimas posiciones de la base y la punta de la espada
## y se desvanece. Solo es un rastro de aire cortado, gris acero, sin brillo "mágico".

@export var lifetime: float = 0.12
@export var color: Color = Color(0.74, 0.82, 0.9, 0.32)

## Trozos entre muestra y muestra: con pocos FPS, la cinta seguiría siendo una curva.
const SMOOTH: int = 6

var base_node: Node3D
var tip_node: Node3D
var emitting: bool = false:
	set(value):
		emitting = value
		if not value:
			_fading = true

var _points: Array[Dictionary] = []  # {base, tip, time}
var _fading: bool = false
var _mesh := ImmediateMesh.new()


func _ready() -> void:
	top_level = true
	mesh = _mesh
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	material_override = mat
	global_transform = Transform3D.IDENTITY


func _process(_delta: float) -> void:
	var now: float = Time.get_ticks_msec() / 1000.0
	if emitting and base_node and tip_node:
		_points.append({"base": base_node.global_position, "tip": tip_node.global_position, "time": now})
	while not _points.is_empty() and now - float(_points[0]["time"]) > lifetime:
		_points.pop_front()
	_mesh.clear_surfaces()
	if _points.size() < 2:
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var last: Array = []
	for i in _points.size() - 1:
		for k in SMOOTH + (1 if i == _points.size() - 2 else 0):
			var row: Array = _row(i, float(k) / SMOOTH, now)
			if not last.is_empty():
				for side in 2:  # De la nada, en mitad de la hoja, a lo más claro, cerca de la punta; y otra vez a la nada.
					for corner: Array in [[last, side], [last, side + 1], [row, side + 1], [last, side], [row, side + 1], [row, side]]:
						_mesh.surface_set_color(corner[0][corner[1]][1])
						_mesh.surface_add_vertex(corner[0][corner[1]][0])
			last = row
	_mesh.surface_end()


## Un corte de la cinta entre las muestras `i` e `i + 1`: [[posición, color] ×3]. La punta va en curva, no a saltos.
func _row(i: int, t: float, now: float) -> Array:
	var a: Dictionary = _points[maxi(i - 1, 0)]
	var b: Dictionary = _points[i]
	var c: Dictionary = _points[i + 1]
	var d: Dictionary = _points[mini(i + 2, _points.size() - 1)]
	var base: Vector3 = (b["base"] as Vector3).cubic_interpolate(c["base"], a["base"], d["base"], t)
	var tip: Vector3 = (b["tip"] as Vector3).cubic_interpolate(c["tip"], a["tip"], d["tip"], t)
	var age: float = clampf((now - lerpf(b["time"], c["time"], t)) / lifetime, 0.0, 1.0)
	var fade: float = (1.0 - age) * (1.0 - age)
	var clear := Color(color, 0.0)
	return [[base.lerp(tip, lerpf(0.35, 0.8, age)), clear], [base.lerp(tip, 0.93), Color(color, color.a * fade)], [tip, clear]]
