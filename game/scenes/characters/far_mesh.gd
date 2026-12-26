class_name FarMesh
extends RefCounted
## Versiones más ligeras de una malla para verla de lejos (docs/24). Las elige el motor según lo que ocupa en pantalla: de cerca
## se ve siempre la entera. Los puntos, los huesos y los gestos son los mismos; solo cambian los triángulos.

const MERGE_ANGLE: float = 60.0
const SPLIT_ANGLE: float = 25.0


static func ready(mesh: ArrayMesh) -> ArrayMesh:
	var maker := ImporterMesh.new()
	maker.set_blend_shape_mode(mesh.blend_shape_mode)
	for i in mesh.get_blend_shape_count():
		maker.add_blend_shape(mesh.get_blend_shape_name(i))
	for i in mesh.get_surface_count():
		maker.add_surface(Mesh.PRIMITIVE_TRIANGLES, mesh.surface_get_arrays(i), mesh.surface_get_blend_shape_arrays(i), {}, mesh.surface_get_material(i))
	maker.generate_lods(MERGE_ANGLE, SPLIT_ANGLE, [])
	return maker.get_mesh()
