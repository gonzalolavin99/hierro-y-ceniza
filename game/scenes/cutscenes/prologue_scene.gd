class_name PrologueScene
extends StagedScene
## Escena del prólogo, versión 2 (guion, docs/11_GUION.md, "Un buen hombre"): la fogata del anciano → Kael
## entra en el salón (luz cálida, música esperanzada) y se arrodilla → el Regente baja del estrado: "Levántate"
## → le habla de Lira con pena → recuerdo (Lira, de niña, le ata la cinta; la cama vacía) → la esperanza: cinco
## que cierran los caminos → el mapa, nombre a nombre → **la primera elección** ("Los detendré" / "Acabaré con
## ellos"; el Regente está de acuerdo con las dos; queda en Story) → la cinta → título y la nota que no cuadra.
## Planos: fire, hall, regent, memory, kael, map, choice, ribbon, title.
## Uso: Story.play_prologue() (al empezar una partida nueva).

## Dónde se detiene Kael ante el estrado (z dentro de la sala).
const KAEL_STOP_Z: float = -2.2
## El recuerdo: el mercado (Lira de niña) y la habitación de la cama vacía.
const MEMORY_AT: Vector3 = Vector3(400.0, 0.0, 0.0)
const BED_AT: Vector3 = Vector3(400.0, 0.0, 40.0)
## Dónde se para el Regente al bajar (delante de Kael) y la mesa del mapa (a un lado).
const REGENT_STOP_Z: float = KAEL_STOP_Z - 1.35
const TABLE_AT: Vector3 = Vector3(2.1, 0.0, -2.9)
## Las cinco fichas sobre el mapa (x, z en la mesa) y sus nombres. Están sobre los pozos y pasos de agua (pista).
const TOKENS: Array = [["Bram", Vector2(-0.48, -0.12), &"prologue_bram"], ["Varga", Vector2(-0.22, 0.2), &"prologue_varga"],
	["Ilse", Vector2(0.02, -0.3), &"prologue_ilse"], ["Orme", Vector2(0.3, 0.12), &"prologue_orme"],
	["Aren", Vector2(0.56, -0.22), &"prologue_aren"]]
const CHOICES: Array = [["Los detendré, mi señor.", &"stop"], ["Acabaré con ellos.", &"end"]]

var _kael: Mannequin
var _regent: Mannequin
var _scroll: MeshInstance3D
## La elección del jugador: &"stop" (los detendré), &"end" (acabaré con ellos) o &"" si no eligió (saltada).
var vow: StringName = &""
## Qué opción está marcada en la elección (0 = detener, 1 = acabar).
var choice_index: int = 0
var _choosing: bool = false
var _choice_box: Control
var _choice_labels: Array[Label] = []
var _tint: ColorRect
var _memory_sun: DirectionalLight3D
var _kael_grief: Mannequin
var _young_kael: Mannequin
var _lira: Mannequin
## Quién habla con quién, en el recuerdo (en el salón, _cast).
var _memory_cast := SceneCast.new()
var _tokens: Array[MeshInstance3D] = []
var _token_labels: Array[Label3D] = []
var _sting: AudioStreamPlayer


func _build() -> void:
	# Recuerdo: la imagen se vuelve cálida y gastada.
	_tint = ColorRect.new()
	_tint.color = Color(1.0, 0.8, 0.5, 0.2)
	_tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tint.visible = false
	var vignette := ShaderMaterial.new()
	vignette.shader = Shader.new()
	vignette.shader.code = """
shader_type canvas_item;
void fragment() {
	float d = distance(UV, vec2(0.5));
	COLOR = vec4(mix(vec3(1.0, 0.82, 0.55), vec3(0.15, 0.1, 0.05), smoothstep(0.3, 0.75, d)), 0.18 + smoothstep(0.35, 0.8, d) * 0.6);
}
"""
	_tint.material = vignette
	add_child(_tint)
	move_child(_tint, _black.get_index())
	# La elección: dos respuestas, abajo; cruz o stick para cambiar, A para elegir.
	_choice_box = VBoxContainer.new()
	_choice_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_choice_box.offset_left = -360.0
	_choice_box.offset_right = 360.0
	_choice_box.offset_top = -210.0
	_choice_box.offset_bottom = -90.0
	_choice_box.add_theme_constant_override("separation", 10)
	_choice_box.visible = false
	add_child(_choice_box)
	for i in CHOICES.size():
		var option := Label.new()
		option.add_theme_font_size_override("font_size", 32)
		option.add_theme_color_override("font_color", Color(0.98, 0.92, 0.78))
		option.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
		option.add_theme_constant_override("outline_size", 8)
		option.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_choice_box.add_child(option)
		_choice_labels.append(option)
	_build_fire_set()
	_seat_at_fire()
	_build_hall_set()
	_fill_hall()
	_build_memory_sets()
	_build_music("res://assets/audio/music/prologue_hall.wav")
	_sting = AudioStreamPlayer.new()
	_sting.bus = AudioMix.MUSIC
	_sting.process_mode = Node.PROCESS_MODE_ALWAYS
	_sting.stream = load("res://assets/audio/music/prologue_sting.wav")
	_sting.volume_db = -6.0
	add_child(_sting)


func _update_skip(delta: float) -> void:
	if _choosing:
		_update_choice()
	super(delta)


func _finish() -> void:
	_choosing = false
	super()


## En el recuerdo hablan otros dos.
func _talkers() -> SceneCast:
	return _memory_cast if _memory_sun.visible else _cast


func _run() -> void:
	# 1. La fogata: el anciano empieza a contar.
	shot = &"fire"
	_place_camera(FIRE_AT + Vector3(3.6, 1.3, 3.4), FIRE_AT + Vector3(0.0, 0.6, 0.0))
	_push_camera(FIRE_AT + Vector3(2.4, 1.0, 2.3), 13.0)
	await _fade(0.0, 2.0)
	if not await _line(&"narrator", &"story_prologue"):
		return
	if not await _line(&"narrator", &"story_prologue_order"):
		return
	# 2. El salón, cálido: Kael entra por la alfombra y se arrodilla. Empieza la música.
	await _fade(1.0, 0.7)
	if _done:
		return
	shot = &"hall"
	_start_music()
	_follow(_kael, Vector3(2.6, 1.1, 1.2), Vector3(0.0, 1.3, -1.5))
	var walk_time: float = _walk(_kael, HALL_AT + Vector3(0.0, 0.0, KAEL_STOP_Z), 1.25)
	await _fade(0.0, 0.9)
	Voice.say(&"narrator", &"story_prologue_summon")
	await _wait(maxf(walk_time, Voice.last_seconds + 0.4))
	if _done:
		return
	_kael.play_action(&"kneel", 0.0, 1.0, 0.35)
	# 3. El Regente no espera a que suba: baja del estrado hasta él. "Levántate, Kael."
	shot = &"regent"
	_place_camera(HALL_AT + Vector3(1.4, 1.3, KAEL_STOP_Z + 2.4), HALL_AT + Vector3(0.0, 1.4, -5.0))
	await _wait(0.6)
	var down: float = _walk(_regent, HALL_AT + Vector3(0.0, 0.0, REGENT_STOP_Z), 1.0)
	_follow(_regent, Vector3(-2.2, 0.2, 2.0), Vector3(0.0, 1.5, 0.0), 2.0)
	await _wait(down + 0.2)
	if _done:
		return
	_face(_regent, _kael.global_position)
	if not await _line(&"regent", &"prologue_rise"):
		return
	_kael.stop_action(0.8)  # Se levanta.
	await _wait(0.6)
	# 4. Primero, Lira. Primer plano del Regente.
	_follow(null)
	_close_up(_regent, 1.6, 1.3)
	if not await _line(&"regent", &"prologue_lira"):
		return
	# 5. El recuerdo: Lira, de niña, le ata la cinta. Después, la cama vacía.
	shot = &"memory"
	if not await _memory():
		return
	# 6. De vuelta: "Yo también he enterrado a gente". La esperanza.
	shot = &"regent"
	_close_up(_regent, 1.6, 1.25)
	if not await _line(&"regent", &"prologue_grief"):
		return
	var mid: Vector3 = (_regent.global_position + _kael.global_position) * 0.5
	_place_camera(mid + Vector3(2.6, 1.4, 0.4), mid + Vector3(0.0, 1.4, 0.0))
	_push_camera(mid + Vector3(2.1, 1.4, 0.3), 9.0)
	if not await _line(&"regent", &"prologue_hope"):
		return
	shot = &"kael"
	_close_up(_kael, 1.6, 1.3)
	if not await _line(&"kael_scene", &"prologue_need"):
		return
	# 7. El mapa: los cinco, ficha a ficha, con pena.
	shot = &"map"
	_face(_regent, HALL_AT + TABLE_AT)
	_face(_kael, HALL_AT + TABLE_AT)
	var table: Vector3 = HALL_AT + TABLE_AT + Vector3(0.0, 0.9, 0.0)
	_place_camera(table + Vector3(-0.2, 1.3, 1.1), table)
	_push_camera(table + Vector3(-0.1, 1.05, 0.85), 30.0, table)
	for i in TOKENS.size():
		_light_token(i)
		if not await _line(&"regent", TOKENS[i][2]):
			return
	# 8. La elección (la primera del juego). El Regente está de acuerdo con las dos.
	shot = &"choice"
	_face(_kael, _regent.global_position)
	_face(_regent, _kael.global_position)
	# Por encima del hombro de Kael, mirando al Regente que espera su respuesta.
	var to_regent: Vector3 = (_regent.global_position - _kael.global_position).normalized()
	var shoulder: Vector3 = _kael.global_position - to_regent * 1.1 + to_regent.cross(Vector3.UP) * 0.9 + Vector3.UP * 1.8
	_place_camera(shoulder, _regent.global_position + Vector3.UP * 1.55)
	_push_camera(shoulder + to_regent * 0.25, 8.0, _regent.global_position + Vector3.UP * 1.55)
	vow = await _choose()
	if _done:
		return
	Story.mark_heard(StoryMarks.vow(vow))
	if not await _line(&"kael_scene", StringName("prologue_choice_%s" % vow)):
		return
	_close_up(_regent, 1.6, 1.3)
	if not await _line(&"regent", StringName("prologue_vow_%s" % vow)):
		return
	# 9. La cinta en la muñeca de Kael.
	shot = &"ribbon"
	var wrist: Vector3 = _wrist_position()
	_place_camera(wrist + Vector3(0.9, 0.4, 0.75), wrist)
	_push_camera(wrist + Vector3(0.6, 0.28, 0.5), 7.0, wrist)
	if not await _line(&"narrator", &"story_prologue_ribbon"):
		return
	if not await _line(&"narrator", &"story_prologue_end"):
		return
	# 10. Título. La música se va y entra la nota grave que no cuadra.
	await _fade(1.0, 1.2)
	if _done:
		return
	shot = &"title"
	_stop_music(2.0)
	_sting.play()
	var tween := create_tween()
	tween.tween_property(_title, "modulate:a", 1.0, 1.5)
	tween.tween_interval(2.5)
	tween.tween_property(_title, "modulate:a", 0.0, 1.2)
	await tween.finished
	_finish()


## El recuerdo, con la imagen cálida y gastada por los bordes. Devuelve false si se saltó la escena.
func _memory() -> bool:
	await _fade(1.0, 0.6)
	if _done:
		return false
	_tint.visible = true
	_memory_sun.visible = true
	# De lado, para que se vea que ella es mucho más pequeña que él.
	var between: Vector3 = (_young_kael.global_position + _lira.global_position) * 0.5
	_place_camera(between + Vector3(0.2, 0.75, 2.1), between + Vector3(0.0, 0.6, 0.0))
	_push_camera(between + Vector3(0.15, 0.7, 1.6), 6.0, between + Vector3(0.0, 0.55, 0.0))
	_memory_cast.look()
	_lira.acting.manner = &"tie"  # Le ata la cinta; él le tiende la muñeca.
	_young_kael.acting.manner = &"offer"
	await _fade(0.0, 0.8)
	if not await _line(&"lira", &"memory_promise"):
		return false
	if not await _line(&"kael_scene", &"prologue_promise"):
		return false
	await _fade(1.0, 0.5)
	if _done:
		return false
	# La cama vacía (y, en la puerta, una tela gris que nadie explica).
	var bed: Vector3 = BED_AT + Vector3(0.0, 0.5, 0.0)
	_place_camera(BED_AT + Vector3(-2.2, 1.6, 2.3), bed)
	_push_camera(BED_AT + Vector3(-1.7, 1.45, 1.8), 7.0, bed)
	await _fade(0.0, 0.8)
	if not await _line(&"narrator", &"story_prologue_memory"):
		return false
	await _fade(1.0, 0.6)
	if _done:
		return false
	_tint.visible = false
	_memory_sun.visible = false
	_close_up(_kael, 1.6, 1.3)
	await _fade(0.0, 0.6)
	return not _done


## Enseña la elección y espera. Devuelve &"stop" o &"end" (o &"" si se saltó la escena).
func _choose() -> StringName:
	choice_index = 0
	_choosing = true
	_choice_box.visible = true
	_refresh_choice()
	while _choosing and not _done:
		await get_tree().process_frame
	_choice_box.visible = false
	return CHOICES[choice_index][1] if not _done else &""


## Para pruebas (y para el ratón en el futuro): elige la opción `index`.
func choose(index: int) -> void:
	choice_index = clampi(index, 0, CHOICES.size() - 1)
	_choosing = false


func is_choosing() -> bool:
	return _choosing


func _update_choice() -> void:
	if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("ui_left") \
			or Input.is_action_just_pressed("ui_down") or Input.is_action_just_pressed("ui_right"):
		choice_index = 1 - choice_index
		_refresh_choice()
	elif Input.is_action_just_pressed("ui_accept"):
		_choosing = false


func _refresh_choice() -> void:
	for i in _choice_labels.size():
		var selected: bool = i == choice_index
		_choice_labels[i].text = ("▶  " if selected else "    ") + String(CHOICES[i][0])
		_choice_labels[i].modulate = Color.WHITE if selected else Color(1.0, 1.0, 1.0, 0.5)


## Enciende la ficha `index` del mapa (y su nombre).
func _light_token(index: int) -> void:
	for i in _tokens.size():
		var mat := _tokens[i].material_override as StandardMaterial3D
		mat.emission_enabled = i == index
		_token_labels[i].visible = i <= index


## El pergamino con los cinco nombres, en la mano (hueso) indicada de `body`.
func _attach_scroll(body: Mannequin, hand_path: String) -> void:
	var hand: Node3D = body.get_node_or_null(hand_path)
	if hand == null:
		return
	if _scroll == null:
		_scroll = MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.025
		mesh.bottom_radius = 0.025
		mesh.height = 0.32
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.86, 0.8, 0.64)
		mesh.material = mat
		_scroll.mesh = mesh
	if _scroll.get_parent():
		_scroll.get_parent().remove_child(_scroll)
	hand.add_child(_scroll)
	_scroll.position = Vector3(0.0, 0.08, 0.03)
	_scroll.rotation = Vector3(0.0, 0.0, PI * 0.5)


func _wrist_position() -> Vector3:
	var ribbon: Node3D = _kael.find_child("Ribbon", true, false)
	return ribbon.global_position if ribbon else _kael.global_position + Vector3(0.0, 0.5, 0.3)


## El anciano y el niño que escucha (de espaldas, sin cara).
func _seat_at_fire() -> void:
	# El anciano, sentado junto al fuego, mirándolo.
	var elder := _person(FIRE_AT + Vector3(1.1, 0.0, 0.5), FIRE_AT, Color(0.36, 0.33, 0.3), 1.0, true,
		Mannequin.Weapon.NONE, false, &"by_the_fire")
	elder.name = "Elder"
	# El niño, al otro lado, de espaldas a la cámara.
	var child := _person(FIRE_AT + Vector3(-1.0, 0.0, -0.7), FIRE_AT, Color(0.25, 0.3, 0.26), 0.62, true,
		Mannequin.Weapon.NONE, false, &"by_the_fire")
	child.name = "Child"


## El Regente en el estrado, sus guardias, Kael y el mapa.
func _fill_hall() -> void:
	# El Regente en el estrado, dos guardias con lanza y Kael arrodillado ante él.
	_regent = _person(HALL_AT + Vector3(0.0, 0.5, -6.0), HALL_AT + Vector3(0.0, 0.5, 2.0), Color(0.16, 0.12, 0.2), 1.0, false,
		Mannequin.Weapon.NONE, false, &"regent")
	_regent.name = "Regent"
	for x in [-2.0, 2.0]:
		var guard := _person(HALL_AT + Vector3(x, 0.5, -6.6), HALL_AT + Vector3(x, 0.5, 2.0), Color(0.3, 0.1, 0.1), 1.0, false, Mannequin.Weapon.SPEAR, false, &"spearman")
		guard.name = "Guard"
		guard.at_ease(&"guard")
	_kael = _person(HALL_AT + Vector3(0.0, 0.0, 7.0), HALL_AT + Vector3(0.0, 0.0, -6.0), KAEL_COLOR, 1.0, false, Mannequin.Weapon.SWORD, true, Outfit.KAEL)
	_kael.name = "Kael"
	_cast.add(&"kael_scene", _kael)
	_cast.add(&"regent", _regent, &"behind")
	_build_map_table()


## La mesa con el mapa del reino y las cinco fichas (se encienden al nombrarlas).
func _build_map_table() -> void:
	var at: Vector3 = HALL_AT + TABLE_AT
	var wood := Color(0.34, 0.22, 0.13)
	_box(at + Vector3(0.0, 0.85, 0.0), Vector3(1.7, 0.08, 1.1), wood)
	for x in [-0.75, 0.75]:
		for z in [-0.45, 0.45]:
			_box(at + Vector3(x, 0.42, z), Vector3(0.08, 0.84, 0.08), wood)
	_box(at + Vector3(0.0, 0.895, 0.0), Vector3(1.5, 0.01, 0.92), Color(0.82, 0.74, 0.56))  # Pergamino.
	# Ríos y caminos de agua dibujados (las fichas están encima de ellos: la pista).
	var ink := Color(0.25, 0.35, 0.5)
	var river := _box(at + Vector3(0.0, 0.902, 0.0), Vector3(1.3, 0.004, 0.025), ink)
	river.rotation.y = 0.15
	var branch := _box(at + Vector3(-0.3, 0.902, 0.02), Vector3(0.025, 0.004, 0.55), ink)
	branch.rotation.y = 0.4
	for token in TOKENS:
		var spot: Vector2 = token[1]
		var piece := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.035
		mesh.bottom_radius = 0.045
		mesh.height = 0.07
		piece.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.18, 0.16, 0.15)
		mat.metallic = 0.6
		mat.emission = Color(1.0, 0.55, 0.2)
		mat.emission_energy_multiplier = 2.5
		piece.material_override = mat
		piece.position = at + Vector3(spot.x, 0.935, spot.y)
		_world.add_child(piece)
		_tokens.append(piece)
		var label := Label3D.new()
		label.text = token[0]
		label.font_size = 36
		label.pixel_size = 0.0022
		label.outline_size = 10
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color(1.0, 0.92, 0.75)
		label.position = piece.position + Vector3(0.0, 0.09, 0.0)
		label.visible = false
		_world.add_child(label)
		_token_labels.append(label)


## El recuerdo: un mercado de día (Lira, de niña, y Kael, un chico) y la habitación de la cama vacía.
func _build_memory_sets() -> void:
	# Mercado.
	_box(MEMORY_AT + Vector3(0.0, -0.05, 0.0), Vector3(20.0, 0.1, 20.0), Color(0.55, 0.47, 0.36))
	var cloths: Array[Color] = [Color(0.75, 0.45, 0.25), Color(0.35, 0.5, 0.6), Color(0.7, 0.62, 0.35)]
	for i in 3:
		var stall: Vector3 = MEMORY_AT + Vector3(-3.0 + i * 3.0, 0.0, -3.2)
		_box(stall + Vector3(0.0, 0.5, 0.0), Vector3(2.0, 1.0, 0.8), Color(0.4, 0.28, 0.17))
		var roof := _box(stall + Vector3(0.0, 2.1, 0.3), Vector3(2.3, 0.05, 1.6), cloths[i])
		roof.rotation.x = 0.18
		for x in [-1.0, 1.0]:
			_box(stall + Vector3(x, 1.05, 0.9), Vector3(0.07, 2.1, 0.07), Color(0.4, 0.28, 0.17))
	_young_kael = _person(MEMORY_AT + Vector3(-0.4, 0.0, 0.0), MEMORY_AT + Vector3(0.4, 0.0, 0.0),
		Color(0.45, 0.4, 0.34), 0.8, false, Mannequin.Weapon.NONE, true, &"young_kael")
	_young_kael.name = "YoungKael"
	_lira = _person(MEMORY_AT + Vector3(0.35, 0.0, 0.0), MEMORY_AT + Vector3(-0.4, 0.0, 0.0),
		StylePalette.STEEL, 0.6, false, Mannequin.Weapon.NONE, false, &"lira")
	_lira.name = "Lira"
	_memory_cast.add(&"kael_scene", _young_kael)
	_memory_cast.add(&"lira", _lira)
	_memory_sun = DirectionalLight3D.new()
	_memory_sun.light_color = Color(1.0, 0.86, 0.62)
	_memory_sun.light_energy = 1.6
	_memory_sun.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	_memory_sun.visible = false
	_world.add_child(_memory_sun)
	# La habitación: cama vacía, ventana y la puerta con una tela gris atada.
	var floor_color := Color(0.36, 0.3, 0.24)
	var wall := Color(0.5, 0.45, 0.38)
	_box(BED_AT + Vector3(0.0, -0.05, 0.0), Vector3(6.0, 0.1, 6.0), floor_color)
	_box(BED_AT + Vector3(0.0, 1.5, -2.0), Vector3(6.0, 3.0, 0.2), wall)
	_box(BED_AT + Vector3(2.0, 1.5, 0.0), Vector3(0.2, 3.0, 6.0), wall)
	_box(BED_AT + Vector3(0.0, 0.25, -0.9), Vector3(1.0, 0.3, 1.9), Color(0.4, 0.28, 0.17))  # Cama.
	_box(BED_AT + Vector3(0.0, 0.43, -0.75), Vector3(0.95, 0.06, 1.5), Color(0.6, 0.6, 0.58))  # Manta.
	_box(BED_AT + Vector3(1.88, 1.05, 1.0), Vector3(0.06, 2.1, 1.0), Color(0.32, 0.22, 0.14))  # Puerta.
	_box(BED_AT + Vector3(1.84, 1.3, 0.62), Vector3(0.04, 0.5, 0.12), Color(0.5, 0.5, 0.5))  # Tela gris.
	var window_light := OmniLight3D.new()
	window_light.light_color = Color(1.0, 0.82, 0.6)
	window_light.light_energy = 1.6
	window_light.omni_range = 6.0
	window_light.position = BED_AT + Vector3(-1.0, 2.2, -1.2)
	_world.add_child(window_light)
	_kael_grief = _person(BED_AT + Vector3(-0.8, 0.0, -0.5), BED_AT + Vector3(0.0, 0.3, -0.9), KAEL_COLOR, 1.0, true,
		Mannequin.Weapon.NONE, true, Outfit.KAEL)
	_kael_grief.name = "KaelGrief"
