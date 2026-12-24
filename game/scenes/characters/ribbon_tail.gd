class_name RibbonTail
extends MeshInstance3D
## El cabo suelto de la cinta de Lira (docs/15 §G, 7c): una tira de tela que cuelga de la muñeca y se queda atrás al
## correr y al dar tajos. Física sencilla: unos pocos puntos con peso y roce del aire, siempre a la misma distancia.

const POINTS: int = 7
const SPACING: float = 0.055
const WIDTH: float = 0.03
const GRAVITY: float = 7.0
## Parte de la velocidad que conserva por segundo (el aire frena la tela).
const KEEP: float = 0.03
## Un soplo suave para que quieto no parezca de palo (m/s²).
const BREEZE: float = 0.9
## Si la muñeca salta más que esto en un fotograma (reaparecer, cambiar de plano), la cinta se recoloca de golpe.
const JUMP: float = 1.0

var points: PackedVector3Array = PackedVector3Array()
var _before: PackedVector3Array = PackedVector3Array()
var _anchor: Node3D
var _mesh := ImmediateMesh.new()
var _time: float = 0.0
var _last_delta: float = 1.0 / 60.0


## `anchor`: de dónde cuelga. `cloth`: el mismo material que la vuelta de la muñeca.
func setup(anchor: Node3D, cloth: StandardMaterial3D) -> void:
	_anchor = anchor
	var both_sides := cloth.duplicate() as StandardMaterial3D
	both_sides.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = both_sides


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # Ya se coloca en cada fotograma.
	global_transform = Transform3D.IDENTITY
	mesh = _mesh


func _process(delta: float) -> void:
	if _anchor == null or delta <= 0.0:
		return
	var step: float = minf(delta, 1.0 / 20.0)
	_time += step
	var from: Vector3 = _anchor.global_position
	if points.is_empty() or points[0].distance_to(from) > JUMP:
		_hang(from)
	else:
		_move(from, step)
	_draw_strip()


## Colgando recta y quieta.
func _hang(from: Vector3) -> void:
	points.resize(POINTS)
	for i in POINTS:
		points[i] = from + Vector3.DOWN * SPACING * i
	_before = points.duplicate()


func _move(from: Vector3, step: float) -> void:
	var push := Vector3(sin(_time * 1.7), 0.0, cos(_time * 1.1)) * BREEZE + Vector3.DOWN * GRAVITY
	for i in range(1, POINTS):
		var velocity: Vector3 = (points[i] - _before[i]) / _last_delta * pow(KEEP, step)
		_before[i] = points[i]
		points[i] += velocity * step + push * step * step
	points[0] = from
	_last_delta = step
	for pass_number in 4:  # La tela no se estira.
		for i in range(1, POINTS):
			var gap: Vector3 = points[i] - points[i - 1]
			var length: float = gap.length()
			if length < 0.0001:
				continue
			var fix: Vector3 = gap * (1.0 - SPACING / length)
			if i == 1:
				points[i] -= fix
			else:
				points[i - 1] += fix * 0.5
				points[i] -= fix * 0.5


func _draw_strip() -> void:
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in POINTS:
		var along: Vector3 = (points[mini(i + 1, POINTS - 1)] - points[maxi(i - 1, 0)]).normalized()
		var side: Vector3 = along.cross(_anchor.global_basis.x.normalized())
		if side.length() < 0.1:
			side = along.cross(Vector3.FORWARD if absf(along.z) < 0.9 else Vector3.RIGHT)
		side = side.normalized()
		var half: Vector3 = side * WIDTH * 0.5 * (1.0 if i < POINTS - 1 else 0.6)
		_mesh.surface_set_normal(side.cross(along).normalized())
		_mesh.surface_add_vertex(points[i] - half)
		_mesh.surface_set_normal(side.cross(along).normalized())
		_mesh.surface_add_vertex(points[i] + half)
	_mesh.surface_end()
