class_name RibbonTail
extends MeshInstance3D
## El cabo suelto de la cinta de Lira (docs/15 §G, 7c): una tira de tela que cuelga de la muñeca y se queda atrás al
## correr y al dar tajos. Física sencilla: unos pocos puntos con peso y roce del aire, siempre a la misma distancia.

const POINTS: int = 7
const SPACING: float = 0.055
const WIDTH: float = 0.03
## La capa no se mete en el cuerpo: se queda detrás de la espalda (m desde el broche).
const BEHIND: float = 0.02
## Ni en la cadera cuando el tronco se inclina (guardia): distancia al hueso, y lo que se abre el faldón por metro.
const HIP_BACK: float = 0.17
const SKIRT_FLARE: float = 0.2
## La espalda inclinada va abombada: holgura a media altura entre los hombros y la cadera.
const BACK_CURVE: float = 0.06
const GRAVITY: float = 7.0
## Parte de la velocidad que conserva por segundo (el aire frena la tela).
const KEEP: float = 0.03
## Un soplo suave para que quieto no parezca de palo (m/s²).
const BREEZE: float = 0.9
## Si la muñeca salta más que esto en un fotograma (reaparecer, cambiar de plano), la cinta se recoloca de golpe.
const JUMP: float = 1.0
## Con un braceo muy rápido la muñeca adelanta a la tela: ningún tramo de la cinta se alarga más que esto.
const MAX_STRETCH: float = 1.15
## Lo que cada tramo de una capa cae como poco, en partes de su largo.
const MIN_DROP: float = 0.3
## La tela se calcula como mucho a este ritmo, y menos de lejos o fuera de cámara (docs/24): entre medias solo acompaña a su sitio.
const MIN_STEP: float = 1.0 / 90.0
const FAR: float = 16.0
const FAR_STEP: float = 1.0 / 22.0

var points: PackedVector3Array = PackedVector3Array()
var count: int = POINTS
var spacing: float = SPACING
## Ancho arriba y abajo.
var width: Vector2 = Vector2(WIDTH, WIDTH)
var cape: bool = false
## Si la capa trae dibujo (PaintedBody.cape), va entero, de broche a bajo.
var drawn: bool = false
## Lo que los bordes se echan hacia delante, arriba y abajo (m).
var wrap: Vector2 = Vector2(WRAP, WRAP * 0.5)
## Cabo de bufanda: su sitio en la lámina de pintura. Lleva dos caras, con grosor.
var part := Rect2()
var hip_back: float = HIP_BACK
var back_curve: float = BACK_CURVE
var _before: PackedVector3Array = PackedVector3Array()
var _anchor: Node3D
var _hips: Node3D
## Lo grande que es quien la lleva (Lira, de niña, mide 0,6): el cabo se encoge con su cuerpo.
var _size: float = 1.0
var _mesh := ImmediateMesh.new()
## Capas y cabos: malla con índice, y lo que no cambia (dibujo, orden) se calcula una vez.
var _cloth := ArrayMesh.new()
var _uv: PackedVector2Array = PackedVector2Array()
var _order: PackedInt32Array = PackedInt32Array()
var _drawn_from: Vector3 = Vector3.ZERO
var _time: float = 0.0
var from_phase: float = randf() * TAU
var _pending: float = 0.0
var _last_delta: float = 1.0 / 60.0


## `anchor`: de dónde cuelga. `cloth`: el mismo material que la vuelta de la muñeca.
func setup(anchor: Node3D, cloth: Material) -> void:
	_anchor = anchor
	material_override = cloth
	if cloth is StandardMaterial3D:
		var both_sides := cloth.duplicate() as StandardMaterial3D
		both_sides.cull_mode = BaseMaterial3D.CULL_DISABLED
		material_override = both_sides


## La misma tela, pero ancha como una capa: a lo ancho de los hombros y siempre por detrás de la espalda.
func make_cape(rows: int, row_length: float, top: float, bottom: float, hips: Node3D) -> void:
	_hips = hips
	count = rows
	spacing = row_length
	width = Vector2(top, bottom)
	cape = true


## Un cabo de tela con dibujo y grosor, que cuelga por la espalda sin meterse en ella.
func make_tail(where: Rect2, wide: float, long: float, hips: Node3D, hip: float, curve: float) -> void:
	make_cape(8, long / 7.0, wide, wide, hips)
	part = where
	hip_back = hip
	back_curve = curve


func _ready() -> void:
	top_level = true
	process_priority = 10  # Después de mover el cuerpo: si no, va un fotograma por detrás de la muñeca.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # Ya se coloca en cada fotograma.
	global_transform = Transform3D.IDENTITY
	mesh = _cloth if cape else _mesh


func _process(delta: float) -> void:
	if _anchor == null:
		return
	# Pasos ni enormes (tirones) ni diminutos: con cientos de FPS, la caída de un fotograma se perdería al redondear.
	_pending += delta
	var from: Vector3 = _anchor.global_position
	if _pending < _pace(from) and not points.is_empty() and from.distance_to(_drawn_from) < JUMP:
		position = from - _drawn_from
		return
	var step: float = minf(_pending, 1.0 / 20.0)
	_pending = 0.0
	_time += step
	position = Vector3.ZERO
	_drawn_from = from
	if part.size != Vector2.ZERO:
		_fit(_anchor.global_basis.get_scale().y)
	if points.is_empty() or points[0].distance_to(from) > JUMP:
		_hang(from)
	else:
		_move(from, step)
	_draw_strip()


## Cada cuánto se calcula: de lejos, o si la cámara no la ve, con menos basta.
func _pace(from: Vector3) -> float:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return MIN_STEP
	var seen: Vector3 = from - camera.global_position
	return FAR_STEP if seen.length_squared() > FAR * FAR or seen.dot(camera.global_basis.z) > 1.5 else MIN_STEP


func _fit(size: float) -> void:
	var change: float = size / _size
	if is_equal_approx(change, 1.0) or size < 0.01:
		return
	_size = size
	spacing *= change
	width *= change
	hip_back *= change
	back_curve *= change
	points.clear()


## Colgando recta y quieta.
func _hang(from: Vector3) -> void:
	points.resize(count)
	for i in count:
		points[i] = from + Vector3.DOWN * spacing * i
	_before = points.duplicate()


func _move(from: Vector3, step: float) -> void:
	var push := Vector3(sin(_time * 1.7), 0.0, cos(_time * 1.1)) * BREEZE * (1.0 if part.size == Vector2.ZERO else 0.3) + Vector3.DOWN * GRAVITY
	for i in range(1, count):
		var velocity: Vector3 = (points[i] - _before[i]) / _last_delta * pow(KEEP, step)
		_before[i] = points[i]
		points[i] += velocity * step + push * step * step
	points[0] = from
	_last_delta = step
	for pass_number in 4:  # La tela no se estira.
		for i in range(1, count):
			var gap: Vector3 = points[i] - points[i - 1]
			var length: float = gap.length()
			if length < 0.0001:
				continue
			var fix: Vector3 = gap * (1.0 - spacing / length)
			if i == 1:
				points[i] -= fix
			else:
				points[i - 1] += fix * 0.5
				points[i] -= fix * 0.5
		if cape:
			_keep_behind(from)
	if not cape:  # Un último repaso, de la muñeca a la punta: lo que aún quede estirado, se acerca.
		for i in range(1, count):
			points[i] = points[i - 1] + (points[i] - points[i - 1]).limit_length(spacing * MAX_STRETCH)


## Aparta la capa del cuerpo: de los hombros a la cadera sigue la espalda, y más abajo, el faldón.
func _keep_behind(from: Vector3) -> void:
	var back: Vector3 = -_anchor.global_basis.z
	back.y = 0.0
	back = back.normalized()
	var hips: Vector3 = _hips.global_position - from
	var hip_line: float = hips.dot(back) + hip_back
	for i in range(1, count):
		var down: float = from.y - points[i].y
		var along: float = clampf(down / maxf(-hips.y, 0.05), 0.0, 1.0)
		var wall: float = hip_line * along + back_curve * sin(PI * along) + maxf(down + hips.y, 0.0) * SKIRT_FLARE
		var inside: float = maxf(BEHIND * i if part.size == Vector2.ZERO else 0.004 * i, wall) - (points[i] - from).dot(back)
		if inside > 0.0:
			# También la posición anterior: apartarla de la espalda no debe darle impulso.
			points[i] += back * inside
			_before[i] += back * inside
		var over: float = points[i].y - points[i - 1].y + spacing * MIN_DROP
		if over > 0.0 and part.size == Vector2.ZERO:  # Una capa pesada se levanta, pero no se da la vuelta por encima de la cabeza.
			points[i].y -= over
			_before[i].y -= over


## La capa, con pliegues que se abren hacia abajo y los bordes echados hacia los hombros.
const FOLDS: int = 15
## El cabo de la cinta no cuelga como una tabla: se ondula y se retuerce, más cuanto más abajo.
const CURL: float = 0.016
const TWIST: float = 1.5
const FOLD_DEPTH: float = 0.022
const WRAP: float = 0.09


func _draw_cape() -> void:
	var across: Vector3 = _anchor.global_basis.x.normalized()
	var ahead: Vector3 = _anchor.global_basis.z
	ahead.y = 0.0
	ahead = ahead.normalized()
	var grid: Array[PackedVector3Array] = []
	for i in count:
		var along: Vector3 = (points[mini(i + 1, count - 1)] - points[maxi(i - 1, 0)]).normalized()
		var side: Vector3 = (across - along * across.dot(along)).normalized()
		var out: Vector3 = side.cross(along).normalized()
		if out.dot(_anchor.global_basis.z) > 0.0:
			out = -out  # Hacia fuera de la espalda.
		var down: float = float(i) / (count - 1)
		var half: float = 0.5 * lerpf(width.x, width.y, down)
		var line := PackedVector3Array()
		for f in FOLDS:
			var u: float = f / float(FOLDS - 1) * 2.0 - 1.0
			var fold: float = (sin(u * 12.0 + 0.6) + 0.45 * sin(u * 21.0 + down * 1.4)) * FOLD_DEPTH * lerpf(0.25, 1.0, down)
			line.append(points[i] + side * u * half + out * fold + ahead * u * u * lerpf(wrap.x, wrap.y, down))
		grid.append(line)
	var normals: Array[PackedVector3Array] = []  # Suaves: la tela no tiene cantos.
	for i in count:
		var line := PackedVector3Array()
		for f in FOLDS:
			var wide: Vector3 = grid[i][mini(f + 1, FOLDS - 1)] - grid[i][maxi(f - 1, 0)]
			var long: Vector3 = grid[mini(i + 1, count - 1)][f] - grid[maxi(i - 1, 0)][f]
			line.append(long.cross(wide).normalized())
		normals.append(line)
	if _uv.is_empty():
		for i in count:
			for f in FOLDS:
				if drawn:  # Vista de espaldas, la izquierda del dibujo es la izquierda de quien la lleva.
					_uv.append(Vector2(1.0 - f / (FOLDS - 1.0), i / (count - 1.0)))
				else:  # Metros de tela: para su dibujo (Surface).
					_uv.append(Vector2(f * 0.07 * 8.0 / (FOLDS - 1.0), 1.4 - i * spacing))
		_order = _weave(count, FOLDS, 0, false)
	var spots := PackedVector3Array()
	var light := PackedVector3Array()
	for i in count:
		spots.append_array(grid[i])
		light.append_array(normals[i])
	_show(spots, light, PackedFloat32Array())


## El orden de los triángulos de un paño de `rows` por `cols` puntos.
static func _weave(rows: int, cols: int, first: int, turned: bool) -> PackedInt32Array:
	var out := PackedInt32Array()
	for i in rows - 1:
		for f in cols - 1:
			var a: int = first + i * cols + f
			if turned:
				out.append_array([a, a + cols, a + cols + 1, a, a + cols + 1, a + 1])
			else:
				out.append_array([a, a + 1, a + cols + 1, a, a + cols + 1, a + cols])
	return out


func _show(spots: PackedVector3Array, light: PackedVector3Array, tangents: PackedFloat32Array) -> void:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = spots
	arrays[Mesh.ARRAY_NORMAL] = light
	arrays[Mesh.ARRAY_TEX_UV] = _uv
	arrays[Mesh.ARRAY_INDEX] = _order
	if not tangents.is_empty():
		arrays[Mesh.ARRAY_TANGENT] = tangents
	_cloth.clear_surfaces()
	_cloth.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


## El cabo: dos caras separadas (más en el centro que en los bordes) y combado a lo ancho, con una onda que baja por la tela.
const TAIL_COLS: int = 5
const TAIL_THICK: float = 0.011


func _draw_tail() -> void:
	var across: Vector3 = _anchor.global_basis.x.normalized()
	if _uv.is_empty():
		for face in 2:
			for i in count:
				for f in TAIL_COLS:
					_uv.append(part.position + part.size * Vector2(1.0 - f / float(TAIL_COLS - 1), float(i) / (count - 1)))
		_order = _weave(count, TAIL_COLS, 0, true) + _weave(count, TAIL_COLS, count * TAIL_COLS, false)
	var outside := PackedVector3Array()
	var inside := PackedVector3Array()
	var light := PackedVector3Array()
	var dark := PackedVector3Array()
	var tangents := PackedFloat32Array()
	for i in count:
		var along: Vector3 = (points[mini(i + 1, count - 1)] - points[maxi(i - 1, 0)]).normalized()
		var side: Vector3 = (across - along * across.dot(along)).normalized()
		var out: Vector3 = side.cross(along).normalized()
		if out.dot(_anchor.global_basis.z) > 0.0:
			out = -out
		var down: float = float(i) / (count - 1)
		for f in TAIL_COLS:
			var u: float = f / float(TAIL_COLS - 1) * 2.0 - 1.0
			var wave: float = sin(u * 2.4 + i * 0.9 + from_phase) * 0.009 * (0.35 + down) + (1.0 - u * u) * 0.008
			var slope: float = cos(u * 2.4 + i * 0.9 + from_phase) * 0.0216 * (0.35 + down) - u * 0.016
			var normal: Vector3 = (out - side * slope * _size / (0.5 * width.x)).normalized()
			var middle: Vector3 = points[i] + side * u * 0.5 * width.x + out * (wave + 0.004) * _size
			var thick: Vector3 = normal * TAIL_THICK * _size * 0.5 * (1.0 - u * u * 0.85)
			outside.append(middle + thick)
			inside.append(middle - thick)
			light.append(normal)
			dark.append(-normal)
			tangents.append_array([-across.x, -across.y, -across.z, 1.0])
	_show(outside + inside, light + dark, tangents + tangents)


func _draw_strip() -> void:
	if part.size != Vector2.ZERO:
		_draw_tail()
		return
	if cape:
		_draw_cape()
		return
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in count:
		var along: Vector3 = (points[mini(i + 1, count - 1)] - points[maxi(i - 1, 0)]).normalized()
		var across: Vector3 = _anchor.global_basis.x.normalized()
		var side: Vector3 = along.cross(across)
		if side.length() < 0.1:
			side = along.cross(Vector3.FORWARD if absf(along.z) < 0.9 else Vector3.RIGHT)
		side = side.normalized()
		var down: float = float(i) / (count - 1)
		var face: Vector3 = side.cross(along).normalized()
		var at: Vector3 = points[i] + face * CURL * down * sin(i * 1.5 - _time * 2.4) + side * CURL * 0.6 * down * sin(i * 0.9 + _time * 1.6)
		side = side.rotated(along, TWIST * down * sin(_time * 0.8 + 0.7))
		var half: Vector3 = side * 0.5 * lerpf(width.x, width.y, down) * (0.45 if i == count - 1 else 1.0)
		_mesh.surface_set_normal(side.cross(along).normalized())
		_mesh.surface_add_vertex(at - half)
		_mesh.surface_set_normal(side.cross(along).normalized())
		_mesh.surface_add_vertex(at + half)
	_mesh.surface_end()
