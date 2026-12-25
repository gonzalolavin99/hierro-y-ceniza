extends Node
## El paso de las cinemáticas (BodyActing, «Andar»): el pie apoyado no resbala, los dos pies pisan por turnos y al
## parar se queda de pie, con las piernas quietas.

const SPEEDS: Array[float] = [0.42, 0.9, 1.25, 1.5]

var _failures: int = 0


func _ready() -> void:
	SaveGame.path = "user://test_gait.json"
	await _walks(&"kael", 1.0)
	await _walks(&"child", 0.62)
	await _kneels()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["OK   " if ok else "FALLO", what])
	if not ok:
		_failures += 1


func _body(outfit: StringName, size: float) -> Mannequin:
	var body := load("res://scenes/characters/mannequin.tscn").instantiate() as Mannequin
	body.weapon = Mannequin.Weapon.NONE
	body.outfit = outfit
	add_child(body)
	body.scale = Vector3.ONE * size
	body.at_ease(&"calm")
	return body


func _walks(outfit: StringName, size: float) -> void:
	var body: Mannequin = _body(outfit, size)
	var skeleton := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var soles: Dictionary = {}
	skeleton.skeleton_updated.connect(func() -> void:
		for side: int in 2:
			var bone: int = skeleton.find_bone(Bones.name(&"LeftFoot" if side == 0 else &"RightFoot"))
			var rest: Transform3D = skeleton.get_bone_global_rest(bone)
			soles[side] = skeleton.global_transform * (skeleton.get_bone_global_pose(bone) * rest.affine_inverse() * Vector3(rest.origin.x, 0.0, rest.origin.z + 0.115)))
	for i in 30:
		await get_tree().process_frame
	for speed: float in SPEEDS:
		var slip: float = 0.0
		var sunk: float = 0.0
		var seen: int = 0
		var last: Dictionary = {}
		var walked: float = 0.0
		var falls: int = body.acting.footfalls
		for i in 700:
			var delta: float = get_process_delta_time()
			body.global_position.z -= speed * delta
			body.update_locomotion(Vector3(0.0, 0.0, -speed), Vector3.FORWARD)
			walked += speed * delta
			await get_tree().process_frame
			if walked > 0.8 * speed:
				for side: int in 2:
					var u: float = fposmod(body.acting._cycle + side * 0.5, 1.0)
					var at: Vector3 = soles.get(side, Vector3.ZERO)
					if u > 0.12 and u < 0.56:
						if last.has(side):
							slip = maxf(slip, absf(at.z - (last[side] as Vector3).z))
							seen += 1
						else:
							last[side] = at
						sunk = maxf(sunk, absf(at.y))
					else:
						last.erase(side)
			if walked > 0.8 * speed + 2.6 * size:
				break
		_check("%s a %.2f m/s: el pie apoyado no resbala (%.1f mm) ni se hunde (%.1f mm)" % [outfit, speed, slip * 1000.0, sunk * 1000.0], seen > 4 and slip < 0.01 and sunk < 0.02)
		_check("%s a %.2f m/s: pisa (%d veces)" % [outfit, speed, body.acting.footfalls - falls], body.acting.footfalls - falls >= 3)
	body.update_locomotion(Vector3.ZERO, Vector3.FORWARD)
	await get_tree().create_timer(0.8).timeout
	_check("%s se para del todo" % outfit, body.acting._gait <= 0.0)
	body.queue_free()


func _kneels() -> void:
	var body: Mannequin = _body(&"kael", 1.0)
	var skeleton := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var at: Dictionary = {}
	skeleton.skeleton_updated.connect(func() -> void:
		at["knee"] = (skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone(Bones.name(&"RightLeg")))).origin.y
		at["hips"] = (skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone(Bones.name(&"Hips")))).origin.y)
	await get_tree().create_timer(0.4).timeout
	var tall: float = at["hips"]
	body.acting.settle(&"kneel", 0.5)
	await get_tree().create_timer(1.0).timeout
	_check("De rodillas, la rodilla toca el suelo (%.2f m) y baja la cadera" % at["knee"], at["knee"] < 0.14 and at["hips"] < tall * 0.7)
	body.acting.stop_moves(0.4)
	await get_tree().create_timer(0.8).timeout
	_check("Y se levanta", absf(at["hips"] - tall) < 0.05)
	body.queue_free()
