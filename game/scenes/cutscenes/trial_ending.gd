class_name TrialEnding
extends EndingScene
## Final "El juicio" (docs/20 §8): Kael bajó la espada. Aren lleva lo que hay —los papeles, o al propio Kael— a la capital; los
## nobles dejan de mirar al Regente; a Kael lo juzgan también, y dice que sí a todo. Después, un lazareto. En la fogata el
## niño se queda, con un tití viejo en el hombro. Si Kael perdonó al desertor, el niño es su nieto.
## Planos: road, nobles, seal, judged, cell, lazaret, blanket, fire, elder, child, stay.

const CELL_AT: Vector3 = Vector3(600.0, 0.0, 0.0)
const LAZARET_AT: Vector3 = Vector3(800.0, 0.0, 0.0)
const NOBLES: Array[Color] = [StylePalette.SLATE, StylePalette.LEATHER, StylePalette.MOSS, StylePalette.STEEL, StylePalette.EARTH, StylePalette.WOOD]

var _regent: Mannequin
var _aren: Mannequin
var _kael: Mannequin
var _prisoner: Mannequin
var _washer: Mannequin
var _woman: Villager
var _nobles: Array[Villager] = []


func _build() -> void:
	super()
	_build_music("res://assets/audio/music/trial.wav")
	_aren = _person(ROAD_AT + Vector3(-0.6, 0.0, -3.0), ROAD_AT + Vector3(-0.6, 0.0, 30.0), StylePalette.SLATE, 1.0, false, Mannequin.Weapon.NONE, false, &"aren")
	_aren.name = "Aren"
	for holder in _aren.find_children("*", "ShieldHolder", true, false):  # Ha dejado el escudo en casa.
		(holder as Node3D).visible = false
	_kael = _person(ROAD_AT + Vector3(0.7, 0.0, -3.4), ROAD_AT + Vector3(0.7, 0.0, 30.0), KAEL_COLOR, 1.0, false, Mannequin.Weapon.NONE, true, Outfit.KAEL)
	_kael.name = "Kael"
	_aren.at_ease(&"calm")
	_kael.at_ease(&"calm")
	_perch_frank(_kael).name = "Frank"  # En este no se va.
	_regent = _person(HALL_AT + Vector3(0.0, 0.5, -6.0), HALL_AT + Vector3(0.0, 0.5, 2.0), StylePalette.SLATE_DARK, 1.0, false, Mannequin.Weapon.NONE, false, &"regent")
	_regent.name = "Regent"
	_regent.at_ease(&"behind")
	for i in NOBLES.size():
		var at: Vector3 = HALL_AT + Vector3(-2.4 if i % 2 == 0 else 2.4, 0.0, -3.4 + (i / 2) * 1.7)
		_nobles.append(_villager(at, HALL_AT + Vector3(0.0, 0.0, -6.0), NOBLES[i], StylePalette.BONE if i % 3 else StylePalette.STRAW, &"", &"", &"noble"))
	_build_cell()
	_build_lazaret()


func _run() -> void:
	var papers: bool = Endings.has_proof()
	# 1. Dos hombres a pie, y la frontera detrás.
	shot = &"road"
	_daylight(true)
	_place_camera(ROAD_AT + Vector3(2.6, 1.5, 11.0), ROAD_AT + Vector3(0.0, 1.3, 0.0))
	_push_camera(ROAD_AT + Vector3(3.2, 1.9, 14.0), 12.0, ROAD_AT + Vector3(0.0, 1.3, 2.0))
	_walk(_aren, ROAD_AT + Vector3(-0.6, 0.0, 9.0), 1.0)
	_walk(_kael, ROAD_AT + Vector3(0.7, 0.0, 8.6), 1.0)
	await _fade(0.0, 1.8)
	if not await _line(&"narrator", &"story_trial_1", 3.0):
		return
	# 2. Los nobles.
	if not await _cut_to(&"nobles", _before_the_nobles.bind(papers), 1.2):
		return
	Voice.say(&"narrator", &"story_trial_proof" if papers else &"story_trial_word")
	var long: float = Voice.last_seconds
	await _wait(long * 0.55)
	for i in _nobles.size():  # Uno a uno, dejan de mirar al Regente.
		if _done:
			return
		_turn_away(_nobles[i])
		await _wait(0.42)
	await _wait(maxf(long * 0.45 - 0.42 * _nobles.size(), 0.0) + 1.0)
	if _done:
		return
	# 3. El Regente, en su silla, sin nadie delante.
	if not await _cut_to(&"seal", _the_chair, 1.0, 1.2):
		return
	if not await _line(&"narrator", &"story_trial_regent", 2.4):
		return
	# 4. A Kael también.
	if not await _cut_to(&"judged", _alone_in_the_hall):
		return
	Voice.say(&"narrator", &"story_trial_2")
	await _wait(Voice.last_seconds * 0.75)
	if not await _cut_to(&"cell", _in_the_cell, 0.5, 0.8):
		return
	await _wait(3.6)
	if _done:
		return
	# 5. Las mantas.
	if not await _cut_to(&"lazaret", _in_the_lazaret, 1.2, 1.4) or not await _line(&"narrator", &"story_trial_3", 1.6):
		return
	if not await _cut_to(&"blanket", _the_other_end, 0.7, 0.9) or not await _line(&"narrator", &"story_trial_name", 2.4):
		return
	# 6. La fogata. El tití viejo va en el hombro del niño.
	_perch_frank(_child, true).name = "OldFrank"
	if not await _to_the_fire():
		return
	_cast.add(&"narrator", _elder, &"sit")
	_cast.add(&"child", _child, &"sit")
	await _wait(1.2)
	if _done:
		return
	_elder_face()
	if not await _line(&"narrator", &"story_ending_trial", 1.4):
		return
	_child_face()
	if Story.heard(StoryMarks.DESERTER_SPARED):
		if not await _line(&"child", &"trial_grandfather", 0.9) or not await _line(&"child", &"trial_you", 1.4):
			return
	elif not await _line(&"child", &"trial_again", 1.4):
		return
	_elder_face()
	await _wait(0.8)
	if not await _line(&"narrator", &"story_trial_end", 1.0):
		return
	shot = &"stay"
	_place_camera(FIRE_AT + Vector3(2.0, 1.2, 3.2), FIRE_AT + Vector3(0.0, 0.6, 0.0))
	_push_camera(FIRE_AT + Vector3(3.6, 2.0, 5.6), 9.0, FIRE_AT + Vector3(0.0, 0.6, 0.0))
	await _wait(6.0)
	if _done:
		return
	await _fade(1.0, 2.6)
	_finish()


## Se vuelve hacia el centro del salón, de espaldas al estrado.
func _turn_away(noble: Villager) -> void:
	var to: Vector3 = HALL_AT + Vector3(0.0, 0.0, 3.0) - noble.global_position
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(noble, "rotation:y", lerp_angle(noble.rotation.y, atan2(to.x, to.z), 1.0), 0.9)


func _before_the_nobles(papers: bool) -> void:
	_daylight(false)
	_start_music()
	for pair: Array in [[_aren, Vector3(-0.5 if not papers else 0.0, 0.0, 2.6)], [_kael, Vector3(0.6, 0.0, 2.4)]]:
		var body: Mannequin = pair[0]
		_stand_at(body, HALL_AT + pair[1], HALL_AT + Vector3(0.0, 0.0, -6.0))
	_kael.visible = not papers
	if papers:
		_aren.at_ease(&"offer")
		var sheet := _box(Vector3(0.0, 0.1, 0.05), Vector3(0.2, 0.012, 0.28), StylePalette.BONE)
		sheet.reparent(_aren.bone_attachment(Bones.name(&"LeftHand")), false)
	_place_camera(HALL_AT + Vector3(-1.5, 2.3, 5.6), HALL_AT + Vector3(0.0, 1.2, -4.0))
	_push_camera(HALL_AT + Vector3(-1.0, 2.0, 4.2), 12.0, HALL_AT + Vector3(0.0, 1.2, -4.0))


func _the_chair() -> void:
	for noble in _nobles:
		noble.visible = false
	_aren.visible = false
	_kael.visible = false
	_stand_at(_regent, HALL_AT + Vector3(0.0, 0.62, -7.45), HALL_AT + Vector3(0.0, 0.62, 5.0))
	_regent.at_ease(&"sit")
	_place_camera(HALL_AT + Vector3(0.9, 1.9, -2.2), HALL_AT + Vector3(0.0, 1.5, -7.4))
	_push_camera(HALL_AT + Vector3(0.5, 2.6, 3.4), 11.0, HALL_AT + Vector3(0.0, 1.7, -7.4))


func _alone_in_the_hall() -> void:
	for noble in _nobles:
		noble.visible = true
	var lamp := OmniLight3D.new()  # La luz del estrado, que ahora le da en la cara a él.
	lamp.light_color = Color(1.0, 0.78, 0.55)
	lamp.light_energy = 3.0
	lamp.omni_range = 11.0
	lamp.position = HALL_AT + Vector3(1.6, 3.2, -4.6)
	_world.add_child(lamp)
	_regent.visible = false
	_aren.visible = false
	_kael.visible = true
	_stand_at(_kael, HALL_AT + Vector3(0.0, 0.0, -1.6), HALL_AT + Vector3(0.0, 0.0, -6.0))
	for i in _nobles.size():  # Ahora lo miran a él.
		var to: Vector3 = _kael.global_position - _nobles[i].global_position
		_nobles[i].rotation.y = atan2(to.x, to.z)
	_place_camera(HALL_AT + Vector3(0.4, 1.7, -5.4), _kael.global_position + Vector3.UP * 1.3)
	_push_camera(HALL_AT + Vector3(0.3, 1.6, -4.4), 9.0, _kael.global_position + Vector3.UP * 1.4)


func _in_the_cell() -> void:
	_place_camera(CELL_AT + Vector3(1.5, 1.5, 1.7), CELL_AT + Vector3(-0.3, 0.9, -0.6))
	_push_camera(CELL_AT + Vector3(1.2, 1.4, 1.4), 7.0, CELL_AT + Vector3(-0.3, 0.9, -0.6))


func _in_the_lazaret() -> void:
	_daylight(true)
	_place_camera(LAZARET_AT + Vector3(2.9, 1.6, 3.2), LAZARET_AT + Vector3(-0.2, 1.1, 0.0))
	_push_camera(LAZARET_AT + Vector3(2.2, 1.5, 2.6), 11.0, LAZARET_AT + Vector3(-0.1, 1.15, 0.0))


## Ella, al otro lado de la tina: los dos, a la misma altura.
func _the_other_end() -> void:
	var tub: Vector3 = LAZARET_AT + Vector3(0.1, 0.0, 0.6)
	_woman.visible = true
	_place_camera(tub + Vector3(2.6, 1.45, 0.35), tub + Vector3(0.0, 1.15, 0.1))
	_push_camera(tub + Vector3(2.0, 1.4, 0.3), 12.0, tub + Vector3(0.0, 1.2, 0.1))


# --- Decorados ----------------------------------------------------------------------------------------

func _build_cell() -> void:
	var stone := StylePalette.SLATE_DARK
	_box(CELL_AT + Vector3(0.0, -0.05, 0.0), Vector3(4.4, 0.1, 4.4), stone)
	_box(CELL_AT + Vector3(0.0, 1.5, -1.9), Vector3(4.4, 3.2, 0.3), stone.lightened(0.08))
	_box(CELL_AT + Vector3(-1.9, 1.5, 0.0), Vector3(0.3, 3.2, 4.4), stone.lightened(0.04))
	_box(CELL_AT + Vector3(-0.4, 0.21, -1.0), Vector3(1.7, 0.42, 0.7), StylePalette.WOOD)
	_glow(CELL_AT + Vector3(0.9, 2.3, -1.73), Vector3(0.5, 0.34, 0.04), Color(0.72, 0.77, 0.81), 1.0)
	for i in 3:
		_box(CELL_AT + Vector3(0.78 + i * 0.12, 2.3, -1.7), Vector3(0.03, 0.36, 0.03), StylePalette.SLATE_DARK)
	var beam := SpotLight3D.new()
	beam.light_color = Color(0.8, 0.86, 0.95)
	beam.light_energy = 4.0
	beam.spot_range = 7.0
	beam.spot_angle = 26.0
	beam.position = CELL_AT + Vector3(1.0, 2.4, -1.4)
	_world.add_child(beam)
	beam.look_at(CELL_AT + Vector3(-0.5, 0.7, -0.5))
	_prisoner = _person(CELL_AT + Vector3(-0.4, 0.0, -0.75), CELL_AT + Vector3(0.6, 0.0, 1.5), StylePalette.STONE, 1.0, false, Mannequin.Weapon.NONE, true, &"young_kael")
	_prisoner.name = "Prisoner"
	_prisoner.at_ease(&"sit")


func _build_lazaret() -> void:
	_place_set(SceneSet.lazaret, LAZARET_AT)
	Campfire.flames(_world, LAZARET_AT + Vector3(-1.9, 0.02, 0.9), 0.55)
	# La tina.
	var tub := MeshInstance3D.new()
	var barrel := CylinderMesh.new()
	barrel.top_radius = 0.5
	barrel.bottom_radius = 0.42
	barrel.height = 0.75
	barrel.radial_segments = 14
	barrel.material = StylePalette.material(StylePalette.WOOD)
	tub.mesh = barrel
	tub.position = LAZARET_AT + Vector3(0.1, 0.375, 0.6)
	_world.add_child(tub)
	_box(LAZARET_AT + Vector3(0.1, 0.77, 0.6), Vector3(0.62, 0.05, 0.42), StylePalette.BONE)
	_washer = _person(LAZARET_AT + Vector3(-0.1, 0.0, -0.1), LAZARET_AT + Vector3(0.1, 0.0, 0.6), StylePalette.STONE, 1.0, false, Mannequin.Weapon.NONE, true, &"washer")
	_washer.name = "Washer"
	_washer.at_ease(&"tie")
	_perch_frank(_washer)
	_villager(LAZARET_AT + Vector3(-3.0, 0.0, -0.6), LAZARET_AT, StylePalette.MOSS, StylePalette.BONE, &"", &"sit")
	_woman = _villager(LAZARET_AT + Vector3(0.25, 0.0, 1.4), LAZARET_AT, StylePalette.EARTH, StylePalette.STEEL)
	_woman.visible = false
	_villager(LAZARET_AT + Vector3(-2.0, 0.0, -4.0), LAZARET_AT + Vector3(1.0, 0.0, -4.0), StylePalette.SLATE, StylePalette.STRAW)
