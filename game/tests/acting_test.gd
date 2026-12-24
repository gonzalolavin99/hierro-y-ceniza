extends Node
## Prueba automática de las posturas (BodyActing) y del reparto de las escenas (SceneCast): fuera de la pelea los brazos
## cuelgan, la espada está envainada, el que habla gesticula y mueve la boca, y al acabar todo vuelve a la guardia.
## Ejecutar: Godot --headless --path game res://tests/acting_test.tscn

var _failures: int = 0


func _ready() -> void:
	var kael: Mannequin = _person(&"kael", Mannequin.Weapon.SWORD, Vector3.ZERO)
	var varga: Mannequin = _person(&"varga", Mannequin.Weapon.SWORD, Vector3(0, 0, -2))
	var sword := kael.get_node("YBot/Skeleton3D/RightHand/Sword") as Node3D
	_check("En la pelea, la espada en la mano", sword.visible and not kael.is_sheathed())
	var cast := SceneCast.new()
	cast.add(&"kael_scene", kael)
	cast.add(&"varga", varga, &"proud")
	cast.look()
	await _wait(1.0)
	_check("En la escena, envainada", not sword.visible and kael.is_sheathed())
	for side: StringName in [&"Left", &"Right"]:
		var drop: float = _at(kael, StringName(side + "Arm")).y - _at(kael, StringName(side + "Hand")).y
		_check("…el brazo cuelga (%s, %.2f m)" % [side, drop], drop > 0.4)
	_check("…de pie, sin agacharse (cadera a %.2f m)" % _at(kael, &"Hips").y, _at(kael, &"Hips").y > 0.85)
	cast.spoke(&"varga", &"intro_2", 4.0)
	var hand: Vector3 = _at(varga, &"RightHand")
	var moved: float = 0.0
	var mouth: float = 0.0
	for i in 20:
		await _wait(0.1)
		moved = maxf(moved, hand.distance_to(_at(varga, &"RightHand")))
		mouth = maxf(mouth, varga.acting.shape_value(&"open"))
	_check("La que habla mueve las manos (%.2f m) y la boca (%.2f)" % [moved, mouth], moved > 0.2 and mouth > 0.3)
	_check("…enfadada: frunce el ceño (%.2f)" % varga.acting.shape_value(&"brows_down"), varga.acting.shape_value(&"brows_down") > 0.7)
	_check("El que escucha, no", not kael.acting.is_talking() and kael.acting.shape_value(&"open") < 0.05)
	cast.dismiss()
	await _wait(0.6)
	_check("Al acabar, otra vez en guardia y con la espada", sword.visible and not kael.is_sheathed() and kael.acting.manner == &"")
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _person(kind: StringName, weapon: Mannequin.Weapon, at: Vector3) -> Mannequin:
	var who := (load("res://scenes/characters/mannequin.tscn") as PackedScene).instantiate() as Mannequin
	who.outfit = kind
	who.weapon = weapon
	who.position = at
	add_child(who)
	return who


func _at(who: Mannequin, bone: StringName) -> Vector3:
	return who.bone_attachment(Bones.name(bone)).global_position


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
