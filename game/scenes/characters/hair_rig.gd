class_name HairRig
extends RefCounted
## El pelo en mechones de quien lo tiene en assets/hair (tools/gen_hair.py): otra malla sobre el mismo esqueleto, con huesos
## propios colgados de la cabeza (Hair_*). Los mueve SpringBoneSimulator3D, el del motor: se quedan atrás al girar, rebotan al
## parar y no se meten en los hombros. Los huesos de siempre no cambian de nombre ni de orden: los del pelo van detrás.
## Para volver atrás: borrar assets/hair/<quien>.* y quitar "ghost", "locks" y "neck_mesh" de sus recetas (docs/24).

const FOLDER: String = "res://assets/hair/"
## Lo que el aire empuja el pelo quieto (m/s²), para que no parezca de palo.
const BREEZE: float = 0.12

static var _data: Dictionary[StringName, Dictionary] = {}
static var _meshes: Dictionary[StringName, ArrayMesh] = {}


static func has(who: StringName) -> bool:
	return SculptedBody.has(who) and ResourceLoader.exists("%s%s.json" % [FOLDER, who])


static func _load(who: StringName) -> Dictionary:
	if not _data.has(who):
		_data[who] = (load("%s%s.json" % [FOLDER, who]) as JSON).data
	return _data[who]


## Le pone el pelo al esqueleto. La piel va por orden de `names`: los tres huesos de siempre y los del pelo.
static func wear(skeleton: Skeleton3D, who: StringName) -> MeshInstance3D:
	var data: Dictionary = _load(who)
	var binds: Dictionary[int, Transform3D] = SculptedBody.binds(skeleton, who)
	var head: int = skeleton.find_bone(Bones.name(&"Head"))
	var drawn: Transform3D = skeleton.get_bone_global_rest(head) * binds[head]
	var skin := Skin.new()
	for bone: String in data["names"].slice(0, 3):
		var id: int = skeleton.find_bone(Bones.name(StringName(bone)))
		skin.add_bind(id, binds[id])
	var spring := SpringBoneSimulator3D.new()
	spring.name = "HairSpring"
	spring.setting_count = (data["chains"] as Array).size()
	for c in spring.setting_count:
		var chain: Dictionary = data["chains"][c]
		var up: int = head
		var spots: Array = chain["joints"].duplicate()
		spots.append(chain["end"])
		for i in spots.size():
			var bone: String = "%s_%d" % [chain["name"], i]
			var id: int = skeleton.find_bone(bone)
			if id < 0:
				id = skeleton.add_bone(bone)
				skeleton.set_bone_parent(id, up)
				var rest := Transform3D(Basis(), drawn * SculptedBody._point(spots[i]))
				skeleton.set_bone_rest(id, skeleton.get_bone_global_rest(up).affine_inverse() * rest)
				skeleton.reset_bone_pose(id)
			if i < spots.size() - 1:
				skin.add_bind(id, skeleton.get_bone_global_rest(id).affine_inverse() * drawn)
			up = id
		spring.set_root_bone_name(c, "%s_0" % chain["name"])
		spring.set_end_bone_name(c, "%s_%d" % [chain["name"], spots.size() - 1])
		spring.set_stiffness(c, chain["stiffness"])
		spring.set_drag(c, chain["drag"])
		spring.set_gravity(c, chain["gravity"])
		spring.set_radius(c, chain["radius"])
		spring.set_enable_all_child_collisions(c, true)
	for hit: Array in data["hits"]:  # Lo que el pelo no atraviesa: [hueso, desde él, radio, alto, eje].
		var shape := SpringBoneCollisionCapsule3D.new()
		shape.bone_name = Bones.name(StringName(hit[0]))
		shape.radius = hit[2]
		shape.height = maxf(hit[3], hit[2] * 2.0)
		var rest: Basis = skeleton.get_bone_global_rest(skeleton.find_bone(shape.bone_name)).basis.orthonormalized().inverse()
		shape.position_offset = rest * SculptedBody._point(hit[1])
		shape.rotation_offset = (rest * (Basis() if hit[4] == "y" else Basis(Vector3.BACK, PI / 2.0))).get_rotation_quaternion()
		spring.add_child(shape)
	var hair := MeshInstance3D.new()
	hair.name = "Hair"
	hair.mesh = _mesh(who)
	hair.skin = skin
	hair.add_to_group("bodies")
	skeleton.add_child(hair)
	hair.skeleton = NodePath("..")
	if spring.setting_count == 0:  # Una barba corta: va firme con la cabeza.
		spring.free()
		return hair
	skeleton.add_child(spring)
	spring.external_force = Vector3(1.0, 0.0, 0.4) * BREEZE
	_last.call_deferred(skeleton, spring)  # El último: después de los gestos, la respiración y los pies.
	return hair


static func _last(skeleton: Skeleton3D, spring: SpringBoneSimulator3D) -> void:
	if is_instance_valid(skeleton) and is_instance_valid(spring) and spring.get_parent() == skeleton:
		skeleton.move_child(spring, -1)
		spring.reset()


static func _mesh(who: StringName) -> ArrayMesh:
	if _meshes.has(who):
		return _meshes[who]
	var data: Dictionary = _load(who)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	var points := SculptedBody._vectors(data["points"], 10000.0)
	var across := SculptedBody._vectors(data["tangents"], 1000.0)
	var tangents := PackedFloat32Array()
	var places := PackedVector2Array()
	var shade := PackedColorArray()
	var weights := PackedFloat32Array()
	for i in points.size():
		tangents.append_array([across[i].x, across[i].y, across[i].z, 1.0])
		places.append(Vector2(data["uvs"][i * 2], data["uvs"][i * 2 + 1]) / 10000.0)
		var light: float = float(data["shade"][i]) / 255.0
		shade.append(Color(light, light, light))
	for w: float in data["weights"]:
		weights.append(w / 1000.0)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = SculptedBody._vectors(data["normals"], 1000.0)
	arrays[Mesh.ARRAY_TANGENT] = tangents
	arrays[Mesh.ARRAY_TEX_UV] = places
	arrays[Mesh.ARRAY_COLOR] = shade
	arrays[Mesh.ARRAY_BONES] = PackedInt32Array(data["bones"])
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(data["triangles"])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = load("%s%s.png" % [FOLDER, who])
	paint.normal_enabled = true
	paint.normal_texture = load("%s%s_n.png" % [FOLDER, who])
	paint.vertex_color_use_as_albedo = true
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	paint.alpha_scissor_threshold = 0.4
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.roughness = 0.72
	paint.metallic_specular = 0.3
	mesh.surface_set_material(0, paint)
	_meshes[who] = FarMesh.ready(mesh)
	return _meshes[who]
