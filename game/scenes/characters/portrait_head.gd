class_name PortraitHead
extends RefCounted
## La cabeza de los que tienen lámina (docs/estilo/referencias): la hace tools/gen_face.py a partir del dibujo y aquí se
## cose al esqueleto, con los mismos gestos que las esculpidas (HeadMesh). Un solo material por persona.

const FOLDER: String = "res://assets/faces/"

static var _data: Dictionary[StringName, Dictionary] = {}
static var _paint: Dictionary[StringName, StandardMaterial3D] = {}


static func has(who: StringName) -> bool:
	return ResourceLoader.exists("%s%s.png" % [FOLDER, who])


static func _load(who: StringName) -> Dictionary:
	if not _data.has(who):
		_data[who] = (load("%s%s.json" % [FOLDER, who]) as JSON).data
	return _data[who]


## Alto de la cabeza en su propia medida, de la barbilla a la coronilla (la cola del pelo no cuenta).
static func tall(who: StringName) -> float:
	var flat: Array = _load(who)["points"]
	var top: float = -INF
	var chin: float = INF
	for i in range(0, int(_load(who).get("head_points", flat.size() / 3)) * 3, 3):
		top = maxf(top, flat[i + 1])
		if flat[i + 2] > 0.05:
			chin = minf(chin, flat[i + 1])
	return top - chin


## Añade la cabeza a `mesh` como otra superficie. `at`: la unión con el cuello; `bone`: el hueso (−1: sin esqueleto).
## `outward`: las caras del archivo están al revés (el juego las ilumina por el lado contrario); con true se les da la vuelta.
static func sew(mesh: ArrayMesh, who: StringName, at: Vector3, unit: float, bone: int, names: Array[StringName], outward: bool = false, skeleton: Skeleton3D = null) -> void:
	var data: Dictionary = _load(who)
	var points := _vectors(data["points"], at, unit)
	var normals := _vectors(data["normals"], Vector3.ZERO, 1.0)
	var places := PackedVector2Array()
	var flat: Array = data["uvs"]
	places.resize(points.size())
	for i in points.size():
		places[i] = Vector2(flat[i * 2], flat[i * 2 + 1])
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = places
	var order := PackedInt32Array(data["triangles"])
	if outward:
		for i in range(0, order.size(), 3):
			var last: int = order[i + 2]
			order[i + 2] = order[i + 1]
			order[i + 1] = last
	arrays[Mesh.ARRAY_INDEX] = order
	# Las superficies de una malla con gestos llevan todas lo mismo: también el color.
	var white := PackedColorArray()
	white.resize(points.size())
	white.fill(Color.WHITE)
	arrays[Mesh.ARRAY_COLOR] = white
	if bone >= 0:
		var bones := PackedInt32Array()
		var weights := PackedFloat32Array()
		bones.resize(points.size() * 4)
		weights.resize(points.size() * 4)
		for i in points.size():
			bones[i * 4] = bone
			weights[i * 4] = 1.0
		if data.has("bend"):  # El cuello va en esta misma malla: reparte su giro entre la cabeza, el cuello y el pecho.
			var three: Array[int] = [bone, skeleton.find_bone(Bones.name(&"Neck")), skeleton.find_bone(Bones.name(&"Spine2"))]
			for n in (data["bend"]["at"] as Array).size():
				var i: int = data["bend"]["at"][n]
				for b in 3:
					bones[i * 4 + b] = three[b]
					weights[i * 4 + b] = data["bend"]["w"][n * 3 + b]
		arrays[Mesh.ARRAY_BONES] = bones
		arrays[Mesh.ARRAY_WEIGHTS] = weights
	var tangents := PackedFloat32Array()  # Solo si el cuerpo los trae (SculptedBody): todas las superficies llevan lo mismo.
	if mesh.get_surface_count() > 0 and mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_TANGENT:
		for i in points.size():
			var side: Vector3 = Vector3.UP.cross(normals[i]).normalized() if absf(normals[i].y) < 0.99 else Vector3.RIGHT
			tangents.append_array([side.x, side.y, side.z, 1.0])
		arrays[Mesh.ARRAY_TANGENT] = tangents
	var shapes: Array[Array] = []
	for shape in names:
		var moved: PackedVector3Array = points.duplicate()
		var change: Dictionary = data["shapes"].get(String(shape), {"at": [], "move": []})
		for n in (change["at"] as Array).size():
			moved[int(change["at"][n])] += Vector3(change["move"][n * 3], change["move"][n * 3 + 1], change["move"][n * 3 + 2]) * unit
		var made: Array = []
		made.resize(Mesh.ARRAY_MAX)
		made[Mesh.ARRAY_VERTEX] = moved
		made[Mesh.ARRAY_NORMAL] = normals
		if not tangents.is_empty():
			made[Mesh.ARRAY_TANGENT] = tangents
		shapes.append(made)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, shapes)
	mesh.surface_set_material(mesh.get_surface_count() - 1, material(who))


static func material(who: StringName) -> StandardMaterial3D:
	if not _paint.has(who):
		var made := StandardMaterial3D.new()
		made.albedo_texture = load("%s%s.png" % [FOLDER, who])
		made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		made.alpha_scissor_threshold = 0.45
		made.cull_mode = BaseMaterial3D.CULL_DISABLED
		made.roughness = 0.95
		made.metallic_specular = 0.12
		_paint[who] = made
	return _paint[who]


static func _vectors(flat: Array, at: Vector3, unit: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(flat.size() / 3)
	for i in out.size():
		out[i] = at + Vector3(flat[i * 3], flat[i * 3 + 1], flat[i * 3 + 2]) * unit
	return out
