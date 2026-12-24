class_name BlockBatch
extends RefCounted
## Junta las piezas quietas de un nivel (cajas, cilindros, rocas) en una malla por trozo de mapa, con el color en los
## vértices: muchas menos llamadas de dibujo (docs/16 §4: < 1.000 por zona) y se ve igual. Cada trozo se sigue
## ocultando solo cuando queda fuera de la cámara. Uso: add() por cada pieza y build() una vez al final.

const CELL: float = 32.0

var pieces: int = 0
var _cells: Dictionary[Vector2i, Array] = {}


func add(mesh: PrimitiveMesh, where: Transform3D, color: Color) -> void:
	var cell := Vector2i(floori(where.origin.x / CELL), floori(where.origin.z / CELL))
	if not _cells.has(cell):
		_cells[cell] = []
	_cells[cell].append([mesh, where, color])
	pieces += 1


## Crea las mallas dentro de `parent` y olvida las piezas. Devuelve cuántas mallas son.
func build(parent: Node3D) -> int:
	var material := StandardMaterial3D.new()
	material.roughness = 1.0
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	for cell in _cells:
		var points := PackedVector3Array()
		var normals := PackedVector3Array()
		var colors := PackedColorArray()
		var indices := PackedInt32Array()
		for piece: Array in _cells[cell]:
			var arrays: Array = (piece[0] as PrimitiveMesh).get_mesh_arrays()
			var where: Transform3D = piece[1]
			var turn: Basis = where.basis.inverse().transposed()  # Las normales, bien también si la pieza se estira.
			var first: int = points.size()
			for index: int in arrays[Mesh.ARRAY_INDEX]:
				indices.append(first + index)
			points.append_array(where * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array))
			for normal: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
				normals.append((turn * normal).normalized())
				colors.append(piece[2])
		var surface: Array = []
		surface.resize(Mesh.ARRAY_MAX)
		surface[Mesh.ARRAY_VERTEX] = points
		surface[Mesh.ARRAY_NORMAL] = normals
		surface[Mesh.ARRAY_COLOR] = colors
		surface[Mesh.ARRAY_INDEX] = indices
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
		mesh.surface_set_material(0, material)
		var node := MeshInstance3D.new()
		node.name = "Blocks_%d_%d" % [cell.x, cell.y]
		node.mesh = mesh
		node.add_to_group("level_blocks")
		parent.add_child(node)
	var made: int = _cells.size()
	_cells.clear()
	return made
