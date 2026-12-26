extends Node
## Prueba automática del pelo en mechones (hair_rig.gd, docs/24): los huesos de siempre no cambian, la malla está bien atada,
## el pelo se queda atrás al girar y vuelve a su sitio, y no se estira.
## Godot --headless --path game res://tests/hair_test.tscn

var _failures: int = 0


func _ready() -> void:
	for kind: StringName in [&"lira", &"varga", &"bram", &"ilse", &"kael", &"old_kael", &"aren", &"dov", &"orme"]:
		await _try(kind)
	var small := _person(&"lira")  # En el recuerdo es una niña: todo se encoge con ella.
	small.scale = Vector3.ONE * 0.6
	var tail := small.find_children("Tail*", "MeshInstance3D", true, false)[0] as RibbonTail
	await _wait(0.8)
	var hang: float = tail.points[0].distance_to(tail.points[-1])
	_check("lira, de niña: las tiras del lazo miden lo suyo (%.2f m)" % hang, hang > 0.17 and hang < 0.24)
	small.queue_free()
	_check("quien no tiene pelo aparte sigue igual", not HairRig.has(&"regent") and not HairRig.has(&"boy"))
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _try(kind: StringName) -> void:
	var plain := _person(&"regent")
	var who := _person(kind)
	var bones := who.get_node("YBot/Skeleton3D") as Skeleton3D
	var before := plain.get_node("YBot/Skeleton3D") as Skeleton3D
	var same: bool = true
	for i in before.get_bone_count():
		same = same and bones.get_bone_name(i) == before.get_bone_name(i) and bones.get_bone_parent(i) == before.get_bone_parent(i)
	_check("%s: los huesos de siempre, con su nombre y su orden" % kind, same)
	var hair := bones.get_node("Hair") as MeshInstance3D
	var arrays: Array = hair.mesh.surface_get_arrays(0)
	var triangles: int = (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	_check("%s: el pelo, en una sola pieza de %d triángulos" % [kind, triangles], hair.mesh.get_surface_count() == 1 and triangles < 17000)
	var bad: int = 0
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var used: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	for i in weights.size() / 4:
		if absf(weights[i * 4] + weights[i * 4 + 1] + weights[i * 4 + 2] + weights[i * 4 + 3] - 1.0) > 0.01:
			bad += 1
	for bone in used:
		bad += int(bone >= hair.skin.get_bind_count())
	_check("%s: …cada punto cuelga de sus huesos (%d mal)" % [kind, bad], bad == 0)
	if not bones.has_node("HairSpring"):  # Una barba corta no cuelga: va firme con la cabeza.
		_check("%s: pelo corto, sin huesos de más" % kind, bones.get_bone_count() == before.get_bone_count())
		plain.queue_free()
		who.queue_free()
		return
	var tips: Array[int] = []
	for i in range(before.get_bone_count(), bones.get_bone_count()):
		if bones.get_bone_children(i).is_empty():
			tips.append(i)
	var seen: Array[Vector3] = []
	var pull: Array[float] = [0.0]
	var spring := bones.get_node("HairSpring") as SpringBoneSimulator3D
	spring.modification_processed.connect(func() -> void:  # Fuera de aquí el esqueleto da la postura sin el muelle.
		seen.assign(_spots(bones, tips))
		pull[0] = maxf(pull[0], _stretch(bones, before.get_bone_count())))
	await _wait(0.9)
	_check("%s: el muelle va el último, después de los gestos" % kind,
			bones.get_children().filter(func(n: Node) -> bool: return n is SkeletonModifier3D).back() == spring)
	var still: Array[Vector3] = seen.duplicate()
	var lag: float = 0.0
	var turned: float = 0.0
	while turned < 0.4:  # Media vuelta en menos de medio segundo.
		await get_tree().process_frame
		turned += get_process_delta_time()
		who.rotation.y += PI * get_process_delta_time() / 0.4
		var now: Array[Vector3] = seen
		for i in tips.size():
			lag = maxf(lag, now[i].distance_to(still[i]))
	_check("%s: al girar, el pelo se queda atrás (%.1f cm)" % [kind, lag * 100.0], lag > 0.004 and lag < 0.6)
	_check("%s: …sin estirarse (%.2f mm)" % [kind, pull[0] * 1000.0], pull[0] < 0.002)
	await _wait(1.6)
	var back: float = 0.0
	var rested: Array[Vector3] = seen
	for i in tips.size():
		back = maxf(back, rested[i].distance_to(still[i]))
	_check("%s: …y vuelve a su sitio (a %.1f cm)" % [kind, back * 100.0], back < 0.06)
	plain.queue_free()
	who.queue_free()


func _person(kind: StringName) -> Mannequin:
	var who := (load("res://scenes/characters/mannequin.tscn") as PackedScene).instantiate() as Mannequin
	who.outfit = kind
	add_child(who)
	who.at_ease(&"calm")
	return who


## Las puntas, vistas desde la cabeza.
func _spots(bones: Skeleton3D, tips: Array[int]) -> Array[Vector3]:
	var head: Transform3D = bones.get_bone_global_pose(bones.find_bone(Bones.name(&"Head"))).affine_inverse()
	var out: Array[Vector3] = []
	for i in tips:
		out.append(head * bones.get_bone_global_pose(i).origin)
	return out


func _stretch(bones: Skeleton3D, from: int) -> float:
	var worst: float = 0.0
	for i in range(from, bones.get_bone_count()):
		var up: int = bones.get_bone_parent(i)
		var long: float = bones.get_bone_global_rest(i).origin.distance_to(bones.get_bone_global_rest(up).origin)
		worst = maxf(worst, absf(bones.get_bone_global_pose(i).origin.distance_to(bones.get_bone_global_pose(up).origin) - long))
	return worst


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check(what: String, ok: bool) -> void:
	print("[%s] %s" % ["OK" if ok else "FALLO", what])
	if not ok:
		_failures += 1
