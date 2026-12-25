class_name LegendEnding
extends EndingScene
## Final "La leyenda" (docs/20 §8): Kael ha hecho lo que le pidieron. El Regente entra por la puerta que él abrió, con sus
## carros; a él le cuelgan una medalla en un salón vacío, y Frank se va. En la fogata, el niño pregunta por la gente del
## fuerte, el anciano dice quién fue, y el niño se levanta y se marcha.
## Planos: road, medal, notary, empty, houses, home, fire, child, elder, alone.

const HOME_AT: Vector3 = Vector3(600.0, 0.0, 0.0)
const HOUSES_AT: Vector3 = Vector3(900.0, 0.0, 0.0)
const WAGONS: int = 4
const KAEL_Z: float = -2.2

var _regent: Mannequin
var _kael: Mannequin
var _frank: Frank
var _notary: Villager
var _train: Node3D
var _escort: Array[Mannequin] = []


func _build() -> void:
	super()
	_build_music("res://assets/audio/music/legend.wav")
	_regent = _person(ROAD_AT + Vector3(0.0, 0.0, 6.5), ROAD_AT + Vector3(0.0, 0.0, -20.0), StylePalette.SLATE_DARK, 1.0, false, Mannequin.Weapon.NONE, false, &"regent")
	_regent.name = "Regent"
	for side: float in [-1.0, 1.0]:
		var guard := _person(ROAD_AT + Vector3(side * 1.3, 0.0, 8.2), ROAD_AT + Vector3(side * 1.3, 0.0, -20.0), StylePalette.SLATE, 1.0, false, Mannequin.Weapon.SPEAR, false, &"spearman")
		guard.at_ease(&"guard")
		_escort.append(guard)
	_build_wagons()
	_build_home(HOME_AT)
	_place_set(SceneSet.empty_houses, HOUSES_AT)
	_villager(HOUSES_AT + Vector3(1.6, 0.0, -4.4), HOUSES_AT + Vector3(-1.5, 0.0, -10.0), StylePalette.SLATE, StylePalette.ASH, &"ledger")
	_kael = _person(HALL_AT + Vector3(0.0, 0.0, KAEL_Z), HALL_AT + Vector3(0.0, 0.0, -9.0), KAEL_COLOR, 1.0, false, Mannequin.Weapon.SWORD, true, Outfit.KAEL)
	_kael.name = "Kael"
	_kael.at_ease(&"calm")
	_frank = _perch_frank(_kael)
	_frank.name = "Frank"
	# La mesa del notario, a un lado, con su libro.
	_box(HALL_AT + Vector3(2.4, 0.42, -3.4), Vector3(1.1, 0.84, 0.6), StylePalette.WOOD)
	_notary = _villager(HALL_AT + Vector3(2.6, 0.0, -4.1), HALL_AT + Vector3(0.0, 0.0, KAEL_Z), StylePalette.SLATE, StylePalette.ASH, &"ledger")


func _run() -> void:
	# 1. Los carros cruzan. Detrás viene el humo.
	shot = &"road"
	_daylight(true, 0.011)
	_place_camera(ROAD_AT + Vector3(1.7, 1.5, -7.0), ROAD_AT + Vector3(-0.2, 2.0, 6.0))
	_push_camera(ROAD_AT + Vector3(2.3, 2.6, -12.5), 15.0, ROAD_AT + Vector3(-0.2, 2.0, 6.0))
	_walk(_regent, ROAD_AT + Vector3(0.0, 0.0, -9.0), 1.05)
	for guard in _escort:
		_walk(guard, guard.global_position + Vector3(0.0, 0.0, -15.5), 1.05)
	create_tween().tween_property(_train, "position:z", _train.position.z - 17.0, 16.0)
	await _fade(0.0, 2.0)
	if not await _line(&"narrator", &"story_legend_1", 2.2):
		return
	# 2. El salón. El Regente se la cuelga.
	if not await _cut_to(&"medal", _in_the_hall, 1.2):
		return
	if not await _line(&"regent", &"legend_thanks", 0.5):
		return
	# Se va por donde vino, sin mirar atrás.
	_cast.dismiss(&"regent")
	_walk(_regent, HALL_AT + Vector3(-1.6, 0.0, 8.0), 1.3)
	await _wait(1.6)
	if _done:
		return
	shot = &"notary"
	_place_camera(HALL_AT + Vector3(1.0, 1.65, -1.6), _notary.global_position + Vector3.UP * 1.45)
	_push_camera(HALL_AT + Vector3(1.2, 1.6, -2.0), 6.0, _notary.global_position + Vector3.UP * 1.45)
	if not await _line(&"villager", &"legend_notary", 1.6):
		return
	# 3. La medalla, y Frank, que la mira y se va.
	shot = &"empty"
	_close_up(_kael, 1.45, 1.3)
	_frank.look_target = _kael.global_position + Vector3(0.0, 1.3, -0.25)
	await _wait(2.4)
	if _done:
		return
	_frank.gesture(Frank.Pose.SAD, 60.0)
	await _wait(1.4)
	if _done:
		return
	_perched.erase(_frank)
	_frank.look_target = null
	_frank.hop_to_ground(_kael.global_position + Vector3(-0.7, 0.0, 0.5), Vector3.BACK, 0.5)
	_place_camera(HALL_AT + Vector3(-1.4, 2.6, -8.0), HALL_AT + Vector3(0.0, 0.8, 1.0))
	_push_camera(HALL_AT + Vector3(-1.0, 3.6, -8.6), 12.0, HALL_AT + Vector3(0.0, 0.8, 1.0))
	await _wait(0.7)
	if _done:
		return
	create_tween().tween_property(_frank, "global_position", HALL_AT + Vector3(-0.6, 0.0, 9.5), 9.0)
	if not await _line(&"narrator", &"story_legend_2", 2.0):
		return
	# 4. Las casas de los que no volvieron, con su tela gris; el notario las cuenta.
	if not await _cut_to(&"houses", _at_the_houses, 1.0, 1.2):
		return
	if not await _line(&"narrator", &"story_legend_houses", 2.2):
		return
	# 5. A casa. La cama sigue hecha.
	if not await _cut_to(&"home", _at_home, 1.2, 1.4):
		return
	await _wait(1.6)
	if not await _line(&"narrator", &"story_legend_home", 2.4):
		return
	# 6. La fogata.
	if not await _to_the_fire() or not await _line(&"narrator", &"story_legend_fire", 1.0):
		return
	_cast.add(&"narrator", _elder, &"sit")
	_cast.add(&"child", _child, &"sit")
	_child_face()
	if not await _line(&"child", &"legend", 1.8):
		return
	_elder_face()
	if not await _line(&"narrator", &"story_ending_legend", 1.8):
		return
	# El niño se levanta y se va.
	shot = &"alone"
	_cast.dismiss(&"child")
	_child.at_ease(&"calm")
	_child.global_position += Vector3(0.15, 0.0, -0.45)  # A un lado del tocón, para no cruzarlo al irse.
	_place_camera(FIRE_AT + Vector3(2.9, 1.5, 3.4), FIRE_AT + Vector3(-0.2, 0.6, 0.0))
	_push_camera(FIRE_AT + Vector3(4.4, 2.2, 5.4), 11.0, FIRE_AT + Vector3(0.2, 0.5, 0.0))
	await _wait(1.6)
	if _done:
		return
	_walk(_child, FIRE_AT + Vector3(-7.0, 0.0, -3.5), 0.85)
	await _wait(6.5)
	if _done:
		return
	await _fade(1.0, 2.4)
	_finish()


func _at_the_houses() -> void:
	_daylight(true, 0.02)
	_place_camera(HOUSES_AT + Vector3(4.6, 1.9, 3.6), HOUSES_AT + Vector3(-1.5, 1.6, -9.0))
	_push_camera(HOUSES_AT + Vector3(3.2, 1.7, 0.6), 9.0, HOUSES_AT + Vector3(-1.5, 1.7, -9.0))


func _at_home() -> void:
	_daylight(false)
	_env.ambient_light_energy = 0.45
	(_kael.find_child("Medal", true, false) as Node3D).reparent(_world)
	var medal := _world.get_node("Medal") as Node3D
	medal.global_transform = Transform3D(Basis(), HOME_AT + Vector3(0.05, 0.515, -0.55))
	_stand_at(_kael, HOME_AT + Vector3(-0.95, 0.0, -0.35), HOME_AT + Vector3(0.0, 0.0, -0.6))
	_kael.look_at_point(medal.global_position)
	var bed: Vector3 = HOME_AT + Vector3(-0.2, 0.75, -0.6)
	_place_camera(HOME_AT + Vector3(1.2, 1.15, 1.5), bed)
	_push_camera(HOME_AT + Vector3(0.85, 1.0, 0.95), 11.0, bed)


func _in_the_hall() -> void:
	_daylight(false)
	_start_music()
	_stand_at(_regent, HALL_AT + Vector3(0.0, 0.0, KAEL_Z - 1.2), _kael.global_position)
	_cast.add(&"regent", _regent, &"behind")
	_cast.add(&"kael_scene", _kael)
	_hang_medal()
	var mid: Vector3 = HALL_AT + Vector3(0.0, 1.35, KAEL_Z - 0.6)
	_place_camera(mid + Vector3(-2.7, 0.2, 0.5), mid)
	_push_camera(mid + Vector3(-2.2, 0.15, 0.4), 9.0, mid)


## Un disco de hierro con un cordón, en el pecho.
func _hang_medal() -> void:
	var medal := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 0.045
	disc.bottom_radius = 0.045
	disc.height = 0.012
	disc.radial_segments = 16
	disc.rings = 1
	disc.material = StylePalette.material(StylePalette.STEEL)
	medal.mesh = disc
	medal.name = "Medal"
	medal.rotation.x = PI * 0.5
	medal.position = Vector3(0.0, -0.02, 0.185)
	_kael.bone_attachment(Bones.name(&"Spine2")).add_child(medal)


## La caravana del Regente: cajas con ruedas, la tela gris en los costados y, detrás, el humo.
func _build_wagons() -> void:
	_train = Node3D.new()
	_train.position = ROAD_AT + Vector3(0.0, 0.0, 14.0)
	_world.add_child(_train)
	for i in WAGONS:
		var z: float = i * 5.2
		for part: Array in [[Vector3(0.0, 0.85, z), Vector3(1.7, 0.16, 3.1), StylePalette.WOOD], [Vector3(0.0, 1.35, z), Vector3(1.6, 0.9, 2.9), StylePalette.WOOD.darkened(0.12)],
				[Vector3(0.0, 1.84, z), Vector3(1.75, 0.1, 3.0), StylePalette.GREY_CLOTH], [Vector3(0.84, 1.5, z), Vector3(0.05, 0.7, 2.6), StylePalette.GREY_CLOTH], [Vector3(-0.84, 1.5, z), Vector3(0.05, 0.7, 2.6), StylePalette.GREY_CLOTH]]:
			_box(part[0], part[1], part[2]).reparent(_train, false)
		for x: float in [-0.95, 0.95]:
			for w: float in [-0.95, 0.95]:
				var wheel := MeshInstance3D.new()
				var round_mesh := CylinderMesh.new()
				round_mesh.top_radius = 0.46
				round_mesh.bottom_radius = 0.46
				round_mesh.height = 0.1
				round_mesh.radial_segments = 14
				round_mesh.rings = 1
				round_mesh.material = StylePalette.material(StylePalette.LEATHER)
				wheel.mesh = round_mesh
				wheel.rotation.z = PI * 0.5
				wheel.position = Vector3(x, 0.46, z + w)
				_train.add_child(wheel)
	for i in 3:
		var smoke := SmokeColumn.new().setup(9.0, 16)
		smoke.position = Vector3((i - 1) * 6.0, 0.2, WAGONS * 5.2 - 1.0)
		_train.add_child(smoke)
