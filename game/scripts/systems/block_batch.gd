class_name BlockBatch
extends RefCounted
## Junta las piezas quietas de un nivel (cajas, cilindros, rocas) en una malla por trozo de mapa, con el color en los
## vértices: muchas menos llamadas de dibujo (docs/16 §4: < 1.000 por zona) y se ve igual. Cada trozo se sigue
## ocultando solo cuando queda fuera de la cámara. Uso: add() por cada pieza y build() una vez al final.

const CELL: float = 32.0

## Las formas ya leídas (cajas, cilindros…), para todo el juego: ver `_shape`.
static var _shapes: Dictionary[Array, Array] = {}

var pieces: int = 0
## El relieve del nivel, si tiene: cada pieza se posa sobre él.
var relief: Relief
var _cells: Dictionary[Vector2i, Array] = {}
var _cloths: Dictionary[Vector2i, SurfaceTool] = {}


func add(mesh: Mesh, where: Transform3D, color: Color) -> void:
	if relief:
		where = relief.warp(where)
	var cell := Vector2i(floori(where.origin.x / CELL), floori(where.origin.z / CELL))
	if not _cells.has(cell):
		_cells[cell] = []
	_cells[cell].append([mesh, where, color])
	pieces += 1


## Una tela que cuelga y se mueve con el viento: `top` es el centro del borde de arriba y mira hacia el Z de `basis`.
## `sway` (0 a 1): cuánto la mueve el viento; poco si está pegada a una pared.
func cloth(top: Vector3, size: Vector2, color: Color, basis: Basis = Basis(), sway: float = 1.0) -> void:
	const COLUMNS: int = 3
	const ROWS: int = 6
	if relief:
		basis = relief.skew(top) * basis
		top = relief.place(top)
	var cell := Vector2i(floori(top.x / CELL), floori(top.z / CELL))
	if not _cloths.has(cell):
		_cloths[cell] = SurfaceTool.new()
		_cloths[cell].begin(Mesh.PRIMITIVE_TRIANGLES)
	var tool: SurfaceTool = _cloths[cell]
	for row in ROWS:
		for column in COLUMNS:
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var u: float = float(column + corner.x) / COLUMNS
				var down: float = size.y * (row + corner.y) / ROWS
				tool.set_normal(basis.z.normalized())
				tool.set_color(Color(color, sway))
				tool.set_uv(Vector2(u, down))
				tool.add_vertex(top + basis * Vector3((u - 0.5) * size.x, -down, 0.0))
	pieces += 1


## Crea las mallas dentro de `parent` y olvida las piezas. Devuelve cuántas mallas son.
func build(parent: Node3D) -> int:
	var read: Dictionary[Mesh, Array] = {}
	for cell in _cells:
		var node := MeshInstance3D.new()
		node.name = "Blocks_%d_%d" % [cell.x, cell.y]
		node.mesh = merge(_cells[cell], false, read)
		node.add_to_group("level_blocks")
		parent.add_child(node)
	var made: int = _cells.size() + _cloths.size()
	_cells.clear()
	if not _cloths.is_empty():
		var wind := ShaderMaterial.new()
		wind.shader = load("res://scenes/levels/wind_cloth.gdshader")
		for cell in _cloths:
			var sheet := MeshInstance3D.new()
			sheet.name = "Cloth_%d_%d" % [cell.x, cell.y]
			sheet.mesh = _cloths[cell].commit()
			sheet.material_override = wind
			sheet.extra_cull_margin = 0.5
			sheet.add_to_group("level_blocks")
			parent.add_child(sheet)
	_cloths.clear()
	return made


## Una sola malla con todas las `list` (cada una: [malla, Transform3D, Color]). También sirve para vestir un personaje
## (`worn`: es ropa o armas, no escenario). Una cuarta cosa en la pieza dice de qué es (Surface.Kind) sin adivinarlo.
## `read` guarda las mallas propias ya leídas, para compartirlas entre varias llamadas.
static func merge(list: Array, worn: bool = false, read: Dictionary[Mesh, Array] = {}) -> ArrayMesh:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for piece: Array in list:
		var shape: Array = _shape(piece[0], read)
		var arrays: Array = shape[0]
		var where: Transform3D = (piece[1] as Transform3D) * Transform3D(Basis.from_scale(shape[2]), Vector3.ZERO)
		var turn: Basis = where.basis.inverse().transposed()  # Las normales, bien también si la pieza se estira.
		var first: int = points.size()
		var color: Color = piece[2]
		if piece.size() > 3:
			color = Surface.tag(color, piece[3])
		elif worn:
			color = Surface.tag(color, Surface.worn(color, (where * (shape[1] as AABB)).size))
		else:
			color = Surface.tag(color, Surface.world(color, (where * (shape[1] as AABB)).size))
		for index: int in arrays[Mesh.ARRAY_INDEX]:
			indices.append(first + index)
		points.append_array(where * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array))
		for normal: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
			normals.append((turn * normal).normalized())
			colors.append(color)
		if arrays[Mesh.ARRAY_COLOR] != null:  # La pieza trae sus luces y sombras pintadas.
			var shades: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			for i in shades.size():
				colors[first + i] = Color(color.r * shades[i].r, color.g * shades[i].g, color.b * shades[i].b, color.a)
	var surface: Array = []
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX] = points
	surface[Mesh.ARRAY_NORMAL] = normals
	surface[Mesh.ARRAY_COLOR] = colors
	surface[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	mesh.surface_set_material(0, paint())
	return mesh


## La forma de una malla: [sus datos, su caja, cuánto hay que estirarla]. Pedir los datos de una malla obliga a
## esperar a la tarjeta gráfica (unos 4 ms), y un nivel tiene miles de piezas: el Paso tardaba 32 s en construirse.
## Por eso cada forma se lee una vez, a tamaño 1, y cada pieza la estira.
static func _shape(mesh: Mesh, read: Dictionary[Mesh, Array]) -> Array:
	if not mesh is PrimitiveMesh:
		if not read.has(mesh):
			read[mesh] = [mesh.surface_get_arrays(0), mesh.get_aabb(), Vector3.ONE]
		return read[mesh]
	var stretch := Vector3.ONE
	var unit: PrimitiveMesh = mesh
	var key: Array = []
	if mesh is BoxMesh and _solid(mesh.size):
		stretch = mesh.size
		key = [&"box", mesh.subdivide_width, mesh.subdivide_height, mesh.subdivide_depth]
		if not _shapes.has(key):
			unit = mesh.duplicate()
			unit.size = Vector3.ONE
	elif mesh is CylinderMesh and _solid(Vector3(maxf(mesh.top_radius, mesh.bottom_radius), mesh.height, 1.0)):
		var wide: float = maxf(mesh.top_radius, mesh.bottom_radius)
		stretch = Vector3(wide, mesh.height, wide)
		key = [&"cylinder", mesh.top_radius / wide, mesh.bottom_radius / wide, mesh.radial_segments, mesh.rings, mesh.cap_top, mesh.cap_bottom]
		if not _shapes.has(key):
			unit = mesh.duplicate()
			unit.top_radius = key[1]
			unit.bottom_radius = key[2]
			unit.height = 1.0
	else:
		key = [mesh.get_class()]
		for property: Dictionary in mesh.get_property_list():
			if property.usage & PROPERTY_USAGE_STORAGE and not property.name.begins_with("resource_"):
				key.append(mesh.get(property.name))
	if not _shapes.has(key):
		_shapes[key] = [unit.surface_get_arrays(0), unit.get_aabb()]
	return [_shapes[key][0], _shapes[key][1], stretch]


static func _solid(size: Vector3) -> bool:
	return minf(size.x, minf(size.y, size.z)) > 0.0001


## El material de todo lo fundido: el color va en los vértices y su alfa dice de qué es (Surface).
static func paint() -> ShaderMaterial:
	return Surface.material()
