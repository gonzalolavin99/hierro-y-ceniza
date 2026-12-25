class_name Occluders
extends RefCounted
## Lo que tapa: los muros, casas y riscos grandes del nivel, para no dibujar a quien queda detrás (oclusión). No se
## ve ni choca. El nivel los apunta con `add` y al final `build` crea un solo OccluderInstance3D.
## Hace falta rendering/occlusion_culling/use_occlusion_culling en project.godot.

## Una caja tapa si al menos dos de sus lados miden esto (m) o más.
const MIN_LONG: float = 3.5
const MIN_SHORT: float = 2.2
## Algo más pequeño que el muro: que nada desaparezca por asomar justo en el borde.
const SHRINK: float = 0.12

var boxes: int = 0
var relief: Relief
var _points := PackedVector3Array()
var _indices := PackedInt32Array()


func add(at: Vector3, size: Vector3, basis: Basis = Basis()) -> void:
	var sides: Array = [size.x, size.y, size.z]
	sides.sort()
	if sides[2] < MIN_LONG or sides[1] < MIN_SHORT or size.y < 1.0:  # El suelo no cuenta.
		return
	var half: Vector3 = (size * 0.5 - Vector3.ONE * SHRINK).max(size * 0.2)
	var first: int = _points.size()
	if relief:
		basis = relief.skew(at) * basis
		at = relief.place(at)
	for corner in 8:
		_points.append(at + basis * Vector3(half.x if corner & 1 else -half.x, half.y if corner & 2 else -half.y, half.z if corner & 4 else -half.z))
	for face: Array in [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]:
		for i: int in [0, 1, 2, 0, 2, 3]:
			_indices.append(first + face[i])
	boxes += 1


func build(parent: Node3D) -> OccluderInstance3D:
	if boxes == 0:
		return null
	var shape := ArrayOccluder3D.new()
	shape.set_arrays(_points, _indices)
	var node := OccluderInstance3D.new()
	node.name = "Occluders"
	node.occluder = shape
	parent.add_child(node)
	return node
