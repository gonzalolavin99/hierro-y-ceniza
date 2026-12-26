class_name SculptedBody
extends RefCounted
## El cuerpo esculpido a partir de las tres vistas de la lámina B (tools/gen_sculpt.py): frente, perfil y espalda. Sustituye al
## que cose BodyMesh, pero solo en quien tenga su archivo en assets/sculpts; los demás no cambian.
## Se guarda en la postura del dibujo y se ata a los huesos de siempre: cada hueso trae su articulación marcada en el dibujo, y
## `skin()` la lleva a la del esqueleto (gira y estira lo justo). Así, con los brazos caídos queda como en la lámina.
## Para volver al cuerpo anterior: `enabled = false` (o borrar assets/sculpts/<quien>.*).

const FOLDER: String = "res://assets/sculpts/"
## De qué hueso a cuál va cada tramo (para girarlo y estirarlo a su medida). Los que no están, solo se trasladan.
const ALONG: Dictionary[String, String] = {"LeftArm": "LeftForeArm", "LeftForeArm": "LeftHand", "RightArm": "RightForeArm", "RightForeArm": "RightHand",
	"LeftUpLeg": "LeftLeg", "LeftLeg": "LeftFoot", "RightUpLeg": "RightLeg", "RightLeg": "RightFoot"}
## Medidas del dibujo de la cadera a la cabeza (m), para escalar a otro esqueleto.
const TORSO: float = 0.6

static var enabled: bool = true
static var _data: Dictionary[StringName, Dictionary] = {}
static var _paint: Dictionary[StringName, StandardMaterial3D] = {}
static var _props: Dictionary[StringName, ArrayMesh] = {}


static func has(who: StringName) -> bool:
	return enabled and ResourceLoader.exists("%s%s.json" % [FOLDER, who])


static func _load(who: StringName) -> Dictionary:
	if not _data.has(who):
		_data[who] = (load("%s%s.json" % [FOLDER, who]) as JSON).data
	return _data[who]


## Dónde está cada hueso en la postura del dibujo: bone → [transform que lleva del dibujo al hueso].
static func binds(skeleton: Skeleton3D, who: StringName) -> Dictionary[int, Transform3D]:
	var joints: Dictionary = _load(who)["joints"]
	var size: float = (_rest(skeleton, "Head").origin.y - _rest(skeleton, "Hips").origin.y) / TORSO
	var out: Dictionary[int, Transform3D] = {}
	for b in skeleton.get_bone_count():
		var bone: String = Bones.common(skeleton.get_bone_name(b))
		var drawn: String = bone
		var up: int = b
		while not joints.has(drawn) and skeleton.get_bone_parent(up) >= 0:  # Dedos y puntas: van con el hueso del que cuelgan.
			up = skeleton.get_bone_parent(up)
			drawn = Bones.common(skeleton.get_bone_name(up))
		if not joints.has(drawn):
			continue
		var rest: Transform3D = skeleton.get_bone_global_rest(up)
		var at := _point(joints[drawn])
		var turn := Basis()
		var stretch := Basis.from_scale(Vector3.ONE * size)
		var from := Vector3.ZERO
		var to := Vector3.ZERO
		if ALONG.has(drawn):
			from = _rest(skeleton, ALONG[drawn]).origin - rest.origin
			to = _point(joints[ALONG[drawn]]) - at
		elif drawn.ends_with("Hand"):
			from = rest.origin - _rest(skeleton, drawn.replace("Hand", "ForeArm")).origin
			to = _point(joints[drawn.replace("Hand", "Tip")]) - at
		if to != Vector3.ZERO:
			turn = Basis(Quaternion(from.normalized(), to.normalized()))
			if ALONG.has(drawn):  # Solo se estira a lo largo; el grosor es el del dibujo.
				stretch = _stretch(to.normalized(), from.length() / to.length(), size)
		var local: Transform3D = Transform3D((turn * rest.basis).inverse() * stretch, Vector3.ZERO) * Transform3D(Basis(), -at)
		if up != b:
			local = skeleton.get_bone_global_rest(b).affine_inverse() * rest * local
		out[b] = local
	return out


static func skin(skeleton: Skeleton3D, who: StringName) -> Skin:
	var out := Skin.new()
	var all: Dictionary[int, Transform3D] = binds(skeleton, who)
	for b in skeleton.get_bone_count():
		out.add_bind(b, all.get(b, skeleton.get_bone_global_rest(b).affine_inverse()))
	return out


## El cuerpo, y encima la cabeza de PortraitHead, llevada también a la postura del dibujo. `names`: los gestos de la cara.
static func make(skeleton: Skeleton3D, who: StringName, names: Array[StringName]) -> ArrayMesh:
	var data: Dictionary = _load(who)
	var mesh := ArrayMesh.new()
	mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	for shape in names:
		mesh.add_blend_shape(shape)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	var points := _vectors(data["points"], 10000.0)
	var normals := _vectors(data["normals"], 1000.0)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	var across := _vectors(data["tangents"], 1000.0)
	var tangents := PackedFloat32Array()
	var places := PackedVector2Array()
	var white := PackedColorArray()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var ids: Array[int] = []
	for bone: String in data["names"]:
		var id: int = skeleton.find_bone(Bones.name(StringName(bone)))
		ids.append(id if id >= 0 else skeleton.find_bone(Bones.name(StringName(bone.replace("ToeBase", "Foot")))))
	for i in points.size():
		tangents.append_array([across[i].x, across[i].y, across[i].z, 1.0])
		places.append(Vector2(data["uvs"][i * 2], data["uvs"][i * 2 + 1]) / 10000.0)
		white.append(Color.WHITE)
		for k in 4:
			bones.append(ids[int(data["bones"][i * 4 + k])])
			weights.append(float(data["weights"][i * 4 + k]) / 1000.0)
	arrays[Mesh.ARRAY_TANGENT] = tangents
	arrays[Mesh.ARRAY_TEX_UV] = places
	arrays[Mesh.ARRAY_COLOR] = white
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(data["triangles"])
	var shapes: Array[Array] = []
	for shape in names:
		var moved: PackedVector3Array = points
		var facing: PackedVector3Array = normals
		if shape == &"relax":  # La mano suelta: los dedos casi se estiran.
			moved = points.duplicate()
			var shift := _vectors(data["relax"]["move"], 10000.0)
			for n in shift.size():
				moved[int(data["relax"]["at"][n])] += shift[n]
			facing = normals.duplicate()
			var turned := _vectors(data["relax"]["turn"], 1000.0)
			for n in turned.size():
				facing[int(data["relax"]["at"][n])] = turned[n]
		var made: Array = []
		made.resize(Mesh.ARRAY_MAX)
		made[Mesh.ARRAY_VERTEX] = moved
		made[Mesh.ARRAY_NORMAL] = facing
		made[Mesh.ARRAY_TANGENT] = tangents
		shapes.append(made)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, shapes)
	mesh.surface_set_material(0, material(who))
	if PortraitHead.has(who):
		var head: int = skeleton.find_bone(Bones.name(&"Head"))
		var unit: float = float(data["head"]["tall"]) / PortraitHead.tall(who)
		PortraitHead.sew(mesh, who, _point(data["joints"]["Head"]) + Vector3(0, -float(data["head"]["drop"]), float(data["head"].get("front", 0.0))), unit, head, names, true, skeleton)
	return FarMesh.ready(mesh)


## Los cabos de tela que cuelgan sueltos (la bufanda): cada uno, un RibbonTail con su dibujo.
static func hang(body: Mannequin, who: StringName) -> void:
	var skeleton := body.get_node("YBot/Skeleton3D") as Skeleton3D
	for tail: Dictionary in _load(who).get("tails", []):
		var from := Node3D.new()
		from.position = _point(tail["at"]) - _point(_load(who)["joints"][tail["bone"]])
		body.bone_attachment(Bones.name(StringName(tail["bone"]))).add_child(from)
		var cloth := RibbonTail.new()
		cloth.name = "Tail"
		cloth.make_tail(Rect2(tail["uv"][0], tail["uv"][1], tail["uv"][2], tail["uv"][3]), tail["wide"], tail["long"], body.bone_attachment(Bones.name(&"Hips")), tail["hip"], tail["curve"])
		cloth.setup(from, material(who))
		body.add_child(cloth)


## Cómo se empuña: el arma respecto al hueso de la mano derecha, cruzando la palma en diagonal y con el filo en el plano de los
## nudillos. `along`: a qué altura del mango va la mano. Los números, los de GRIP en tools/gen_sculpt.py.
static func grip(skeleton: Skeleton3D, who: StringName, along: float) -> Transform3D:
	var hand: Transform3D = _rest(skeleton, "RightHand")
	var inside: Basis = hand.basis.orthonormalized().inverse()
	var out: Vector3 = inside * (hand.origin - _rest(skeleton, "RightForeArm").origin).normalized()
	var front: Vector3 = inside * Vector3.BACK
	front = (front - out * front.dot(out)).normalized()
	var up: Vector3 = inside * Vector3.UP
	up = (up - out * up.dot(out) - front * up.dot(front)).normalized()
	var y: Vector3 = out * cos(deg_to_rad(38.0)) + front * sin(deg_to_rad(38.0))
	var x: Vector3 = up
	var size: float = float(_load(who).get("hand_size", 1.0)) * (_rest(skeleton, "Head").origin.y - _rest(skeleton, "Hips").origin.y) / TORSO
	return Transform3D(Basis(x, y, x.cross(y)), (out * 0.064 - up * 0.0345) * size - y * along)


static func material(who: StringName) -> StandardMaterial3D:
	if not _paint.has(who):
		var made := StandardMaterial3D.new()
		made.albedo_texture = load("%s%s.png" % [FOLDER, who])
		made.normal_enabled = true
		made.normal_texture = load("%s%s_n.png" % [FOLDER, who])
		made.normal_scale = 0.8
		made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR  # Los bajos deshilachados de la bufanda.
		made.alpha_scissor_threshold = 0.5
		made.roughness = 0.9
		made.metallic_specular = 0.22
		_paint[who] = made
	return _paint[who]


static func _rest(skeleton: Skeleton3D, bone: String) -> Transform3D:
	return skeleton.get_bone_global_rest(skeleton.find_bone(Bones.name(StringName(bone))))


static func _point(p: Array) -> Vector3:
	return Vector3(p[0], p[1], p[2])


## Escala `size` en todo, menos a lo largo de `way`, que va a `long`.
static func _stretch(way: Vector3, long: float, size: float) -> Basis:
	var out := Basis()
	for i in 3:
		var axis := Vector3.ZERO
		axis[i] = 1.0
		out[i] = axis * size + way * way[i] * (long - size)
	return out


static func _vectors(flat: Array, by: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(flat.size() / 3)
	for i in out.size():
		out[i] = Vector3(flat[i * 3], flat[i * 3 + 1], flat[i * 3 + 2]) / by
	return out


## Un objeto suelto sacado de la lámina de su dueño (el escudo de Aren), con su material.
static func prop(id: StringName) -> ArrayMesh:
	if not _props.has(id):
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("%s%s.json" % [FOLDER, id]))
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = _vectors(data["points"], 1.0)
		arrays[Mesh.ARRAY_NORMAL] = _vectors(data["normals"], 1.0)
		var places := PackedVector2Array()
		for i in range(0, data["uvs"].size(), 2):
			places.append(Vector2(data["uvs"][i], data["uvs"][i + 1]))
		arrays[Mesh.ARRAY_TEX_UV] = places
		arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(data["triangles"])
		var tool := SurfaceTool.new()
		tool.create_from_arrays(arrays)
		tool.generate_tangents()
		var made: ArrayMesh = tool.commit()
		made.surface_set_material(0, material(id))
		_props[id] = made
	return _props[id]
