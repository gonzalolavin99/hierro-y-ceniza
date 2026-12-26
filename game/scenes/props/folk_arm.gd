class_name FolkArm
extends Skeleton3D
## El brazo que gesticula de un aldeano de FolkBody (taparle los ojos a la niña, hacerse visera): el mismo brazo del cuerpo, con
## su manga y su mano, doblado por hombro, codo y muñeca. En reposo queda con las manos juntas, como el otro.

enum { STILL, UPPER, FORE, HAND }
## De la muñeca al centro de la palma (m, con size = 1).
const PALM: float = 0.075

var _shoulder: Vector3
var _elbow: Vector3
var _wrist: Vector3
var _palm: Vector3  # Hacia dónde sale la mano, en reposo, por lo que mide.
var _side: float


## `joints`: hombro, codo y muñeca en reposo; `points`, `normals`, `uvs` y `triangles`, la malla, todo en las medidas del cuerpo.
func build(side: float, joints: Array[Vector3], arrays: Array, material: Material, size: float) -> void:
	_side = side
	_shoulder = joints[0]
	_elbow = joints[1]
	_wrist = joints[2]
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var tip := Vector3.ZERO
	var count: int = 0
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var upper: Vector3 = _elbow - _shoulder
	var fore: Vector3 = _wrist - _elbow
	var seam: PackedVector3Array = _seam(points, arrays[Mesh.ARRAY_INDEX], upper)
	for p: Vector3 in points:
		var near: float = INF
		for q: Vector3 in seam:
			near = minf(near, p.distance_squared_to(q))
		var past: float = (p - _elbow).dot((upper.normalized() + fore.normalized()).normalized()) / size
		var out: float = (p - _wrist).dot(fore.normalized()) / size
		var arm: float = smoothstep(0.0, 0.1, sqrt(near) / size)  # Lo que toca el cuerpo se queda con él: la axila no se abre.
		var low: float = smoothstep(-0.045, 0.045, past)
		var hand: float = smoothstep(-0.03, 0.01, out) * low
		bones.append_array([STILL, UPPER, FORE, HAND])
		weights.append_array([1.0 - arm, arm * (1.0 - low), arm * low * (1.0 - hand), arm * low * hand])
		if out > 0.03 and low > 0.9:
			tip += p
			count += 1
	_palm = ((tip / count - _wrist) if count > 0 else fore).normalized() * PALM * size
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	for joint: Array in [["still", Vector3.ZERO], ["upper", _shoulder], ["fore", _elbow], ["hand", _wrist]]:
		var bone: int = add_bone(joint[0])
		set_bone_rest(bone, Transform3D(Basis(), joint[1]))
	reset_bone_poses()
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	var shown := MeshInstance3D.new()
	shown.mesh = mesh
	shown.skin = create_skin_from_rest_transforms()
	add_child(shown)
	shown.skeleton = NodePath("..")


static func _frame(along: Vector3, inward: Vector3) -> Basis:
	var x: Vector3 = along.normalized()
	var z: Vector3 = (inward - x * inward.dot(x)).normalized()
	return Basis(x, z.cross(x), z)


## La costura con el cuerpo: los puntos de los bordes sueltos de la malla, de la mitad del brazo para arriba.
func _seam(points: PackedVector3Array, triangles: PackedInt32Array, upper: Vector3) -> PackedVector3Array:
	var uses: Dictionary[Array, int] = {}
	for i: int in range(0, triangles.size(), 3):
		for k: int in 3:
			var a := Vector3i((points[triangles[i + k]] * 5000.0).round())
			var b := Vector3i((points[triangles[i + (k + 1) % 3]] * 5000.0).round())
			var edge: Array = [a, b] if a < b else [b, a]
			uses[edge] = uses.get(edge, 0) + 1
	var out := PackedVector3Array()
	for edge: Array in uses:
		if uses[edge] == 1 and edge[0] != edge[1]:
			for end: Vector3i in edge:
				var p: Vector3 = Vector3(end) / 5000.0
				if (p - _shoulder).dot(upper.normalized()) < upper.length() * 0.6:
					out.append(p)
	return out


## Dónde queda la palma en reposo, en las medidas del cuerpo.
func rest_palm() -> Vector3:
	return _wrist + _palm


## Dónde está la palma ahora.
func palm() -> Vector3:
	return get_bone_global_pose(HAND) * (_palm)


## Lleva la palma a `goal`: el codo cae hacia fuera y abajo, y la mano se endereza con el antebrazo al alejarse del reposo.
## `shade`: la mano se atraviesa sobre la frente con la palma hacia abajo (la visera).
func reach(goal: Vector3, shade: bool = false) -> void:
	var long_upper: float = _shoulder.distance_to(_elbow)
	var long_fore: float = _elbow.distance_to(_wrist)
	var amount: float = smoothstep(0.0, 1.0, goal.distance_to(rest_palm()) / (long_fore * 1.6))
	var pole_at: Vector3 = Vector3(_side * 0.75, -0.6, -0.55).lerp(Vector3(_side * 0.8, -1.0, 0.1), amount)
	var fore_turn := Quaternion.IDENTITY
	var hand_turn := Quaternion.IDENTITY
	var wrist: Vector3 = _wrist
	var elbow: Vector3 = _elbow
	for step: int in 8:  # La mano depende del antebrazo y el antebrazo de la mano: se afina en unas pocas vueltas.
		var way: Vector3 = goal - hand_turn * _palm - _shoulder
		var far: float = clampf(way.length(), absf(long_upper - long_fore) + 0.01, (long_upper + long_fore) * 0.995)
		way = way.normalized()
		wrist = _shoulder + way * far
		var along: float = (long_upper * long_upper - long_fore * long_fore + far * far) / (2.0 * far)
		var pole: Vector3 = (pole_at - way * pole_at.dot(way)).normalized()
		elbow = _shoulder + way * along + pole * sqrt(maxf(long_upper * long_upper - along * along, 0.0))
		var fore: Vector3 = (wrist - elbow).normalized()
		fore_turn = Quaternion((_wrist - _elbow).normalized(), fore)
		var bent: Vector3 = (fore_turn * _palm).normalized()
		hand_turn = Quaternion.IDENTITY.slerp(Quaternion(bent, fore), amount * 0.8) * fore_turn
		if shade:  # En reposo la palma mira al cuerpo (−Z).
			var across := _frame(Vector3(-_side, 0.12, 0.3), Vector3(0, -1, -0.35)) * _frame(_palm, Vector3.FORWARD).inverse()
			hand_turn = fore_turn.slerp(across.get_rotation_quaternion(), amount)
	set_bone_pose(UPPER, Transform3D(Basis(Quaternion((_elbow - _shoulder).normalized(), (elbow - _shoulder).normalized())), _shoulder))
	set_bone_pose(FORE, Transform3D(Basis(fore_turn), elbow))
	set_bone_pose(HAND, Transform3D(Basis(hand_turn), wrist))
