class_name PrologueScene
extends PrologueStage
## Escena del prólogo, versión 4 (guion, docs/11_GUION.md, "Un buen hombre"; planos en docs/21 §D): la fogata, donde un niño
## pide la historia → la capital al amanecer, con el pan del Regente y una puerta con tela gris → el salón: Kael se
## arrodilla y el Regente baja hasta él → los recuerdos (la cinta en el mercado; la puerta que Lira no le abre; la guardia en la
## nieve; la cama vacía) → otra vez la fogata, y la pregunta del niño → la esperanza → el mapa, nombre a nombre, con la
## silueta de cada uno → **la primera elección** ("Los detendré" / "Acabaré con ellos"; queda en Story) → la espada → el Regente,
## solo ante el mapa → la última noche en casa → la despedida de Dov → los que vuelven del Paso → la cinta y el título.
## Planos: fire, city, well, cloth, hall, regent, memory, door, guard, bed, embers, kael, map, vision, choice, sword, alone, candle,
## gate, road, carter, ribbon, title. Los decorados y la gente están en PrologueStage.
## Uso: Story.play_prologue() (al empezar una partida nueva). Dura unos nueve minutos; se puede saltar.

const CHOICES: Array = [["Los detendré, mi señor.", &"stop"], ["Acabaré con ellos.", &"end"]]

## La elección del jugador: &"stop" (los detendré), &"end" (acabaré con ellos) o &"" si no eligió (saltada).
var vow: StringName = &""
## Qué opción está marcada en la elección (0 = detener, 1 = acabar).
var choice_index: int = 0
var _choosing: bool = false
var _choice_box: Control
var _choice_labels: Array[Label] = []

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
	move_child(_tint, _bars.get_index())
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
	_build_city()
	_build_visions()
	_build_way_out()
	_sun = DirectionalLight3D.new()
	_sun.shadow_enabled = true
	_sun.directional_shadow_max_distance = 60.0
	_world.add_child(_sun)
	_look_like(&"night")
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


## Quién habla con quién, según dónde estemos.
func _talkers() -> SceneCast:
	match shot:
		&"fire", &"embers":
			return _fire_cast
		&"guard":
			return _watch_cast
		&"memory":
			return _memory_cast
		&"door":
			return _door_cast
		&"gate", &"road", &"carter", &"ribbon":
			return _road_cast
	return _cast


func _run() -> void:
	for act: Callable in acts():
		if not await act.call():
			return
	_finish()


func acts() -> Array[Callable]:
	return [_by_the_fire, _through_the_city, _before_the_regent, _memory, _the_guard, _the_empty_bed, _the_question, _the_hope, _the_map,
		_the_choice, _the_sword, _alone, _the_last_night, _the_farewell, _the_ones_who_return, _the_way]



## 1. La fogata: de la oscuridad del campo, la cámara baja despacio hasta el fuego. Un niño pide la historia.
func _by_the_fire() -> bool:
	shot = &"fire"
	_look_like(&"night")
	_air("wind_loop", -22.0)
	_sound("sfx/fire_1", -14.0)
	_place_camera(FIRE_AT + Vector3(1.2, 3.8, 11.0), FIRE_AT + Vector3(0.0, 2.2, 0.0))
	_push_camera(FIRE_AT + Vector3(0.5, 1.7, 5.2), 13.0, FIRE_AT + Vector3(0.0, 0.9, 0.0))
	await _fade(0.0, 2.6)
	await _wait(1.6)
	if not await _line(&"child", &"prologue_ask", 1.0) or not await _line(&"narrator", &"story_prologue_long", 1.0):
		return false
	# Por detrás de los dos, contra el fuego. Caras, ninguna (hasta el epílogo).
	_place_camera(FIRE_AT + Vector3(-0.25, 1.5, 3.3), FIRE_AT + Vector3(0.05, 0.75, 0.0))
	_push_camera(FIRE_AT + Vector3(-0.1, 1.3, 2.8), 14.0, FIRE_AT + Vector3(0.05, 0.7, 0.0))
	if not await _line(&"narrator", &"story_prologue", 0.9) or not await _line(&"child", &"prologue_brave", 1.4):
		return false
	if not await _line(&"narrator", &"story_prologue_obey", 1.2) or not await _line(&"child", &"prologue_true", 1.3):
		return false
	# Las llamas, cada vez más cerca.
	_sound("sfx/fire_1", -12.0)
	_place_camera(FIRE_AT + Vector3(0.08, 0.8, 1.35), FIRE_AT + Vector3(0.0, 0.3, 0.0))
	_push_camera(FIRE_AT + Vector3(0.05, 0.45, 1.0), 13.0, FIRE_AT + Vector3(0.0, 0.32, 0.0))
	return await _line(&"narrator", &"story_prologue_true", 0.7) and await _line(&"narrator", &"story_prologue_order", 0.4)


## 2. La capital al amanecer: el pan del palacio, la gente que da las gracias y una puerta con tela gris.
func _through_the_city() -> bool:
	if not await _cut_to(&"city", func() -> void:
			_look_like(&"dawn")
			_air("murmur_loop", -17.0)
			_start_music()
			_place_camera(CITY_AT + Vector3(-1.9, 7.5, 27.0), CITY_AT + Vector3(0.4, 5.6, -20.0))
			_push_camera(CITY_AT + Vector3(-1.5, 3.4, 23.5), 11.0, CITY_AT + Vector3(0.6, 3.6, -20.0))
			_walk(_city_kael, CITY_AT + Vector3(-0.8, 0.0, 9.2), 1.2)
			_send_passers(), 0.9, 1.4):
		return false
	_sound("ambient/bird_2", -16.0)
	if not await _line(&"narrator", &"story_prologue_city", 0.8):
		return false
	# La cola del pan.
	_place_camera(CITY_AT + Vector3(0.7, 1.55, -1.3), CITY_AT + Vector3(3.5, 1.15, 3.0))
	_push_camera(CITY_AT + Vector3(0.25, 1.5, 0.2), 9.0, CITY_AT + Vector3(3.4, 1.1, 3.4))
	if not await _line(&"narrator", &"story_prologue_city_2", 0.8):
		return false
	# Una mujer, con su hijo de la mano, le habla al pasar.
	_stand_at(_city_kael, CITY_AT + Vector3(1.0, 0.0, 6.6), CITY_AT + Vector3(1.0, 0.0, -10.0))
	var there: float = _walk(_city_kael, CITY_AT + Vector3(1.0, 0.0, 3.9), 1.2)
	_place_camera(CITY_AT + Vector3(-0.5, 1.6, 1.0), CITY_AT + Vector3(2.0, 1.3, 3.6))
	_push_camera(CITY_AT + Vector3(-0.2, 1.55, 1.4), 9.0, CITY_AT + Vector3(2.0, 1.3, 3.6))
	await _wait(there)
	if _done:
		return false
	_face(_city_kael, _bread_woman.global_position)
	create_tween().tween_property(_bread_woman, "rotation:y", -PI * 0.5, 0.5)
	if not await _line(&"villager", &"prologue_bread", 0.9):
		return false
	# El pozo viejo, a mediodía. Nadie lo mira dos veces; tampoco la cámara se para mucho.
	shot = &"well"
	_sound("ambient/far_bucket_1", -14.0)
	_place_camera(CITY_AT + Vector3(0.6, 2.4, 0.9), CITY_AT + Vector3(-4.4, 0.9, -4.4))
	_push_camera(CITY_AT + Vector3(-0.5, 2.0, -0.5), 9.0, CITY_AT + Vector3(-4.5, 0.8, -4.5))
	if not await _line(&"narrator", &"story_prologue_well", 1.0):
		return false
	# La tela gris.
	shot = &"cloth"
	var door: Vector3 = CITY_AT + Vector3(-4.5, 1.7, 5.6)
	_stand_at(_city_kael, CITY_AT + Vector3(-1.4, 0.0, 9.0), CITY_AT + Vector3(-1.4, 0.0, -10.0))
	_walk(_city_kael, CITY_AT + Vector3(-1.4, 0.0, -9.0), 1.15)
	_place_camera(door + Vector3(1.6, 0.05, -1.9), door)
	_push_camera(door + Vector3(1.25, 0.0, -1.6), 9.0, door + Vector3(0.0, -0.1, 0.1))
	return await _line(&"narrator", &"story_prologue_cloth", 1.2)


## La gente de la calle, cada uno a lo suyo.
func _send_passers() -> void:
	for passer: Array in _passers:
		_walk(passer[0], CITY_AT + passer[1], passer[2])


## 3. El salón: Kael entra y se arrodilla; el Regente no espera a que suba. Primero, Lira.
func _before_the_regent() -> bool:
	if not await _cut_to(&"hall", func() -> void:
			_look_like(&"hall")
			_air("")
			_sound("sfx/door_2", -9.0)
			_kael.unarm()
			_follow(_kael, Vector3(2.3, 1.0, 2.0), Vector3(0.0, 1.6, -3.0), 2.6)
			_walk(_kael, HALL_AT + Vector3(0.0, 0.0, KAEL_STOP_Z), 1.25), 0.8, 1.0):
		return false
	Voice.say(&"narrator", &"story_prologue_door")
	await _wait(3.4)
	if _done:
		return false
	# Desde detrás del estrado: qué pequeño es quien entra.
	_follow(null)
	_place_camera(HALL_AT + Vector3(1.7, 2.6, -8.2), HALL_AT + Vector3(-0.2, 0.9, 1.0))
	_push_camera(HALL_AT + Vector3(1.3, 2.3, -7.7), 8.0, HALL_AT + Vector3(-0.1, 0.9, -1.0))
	while _walkers.has(_kael) and not _done:
		await get_tree().process_frame
	if _done:
		return false
	_kael.acting.settle(&"kneel", 1.3)
	await _wait(1.6)
	if _done:
		return false
	shot = &"regent"
	_place_camera(HALL_AT + Vector3(1.4, 1.3, KAEL_STOP_Z + 2.4), HALL_AT + Vector3(0.0, 1.4, -5.0))
	await _wait(0.8)
	var down: float = _walk(_regent, HALL_AT + Vector3(0.0, 0.0, REGENT_STOP_Z), 1.0)
	_follow(_regent, Vector3(-2.3, 1.25, 1.9), Vector3(0.0, 1.35, 0.4), 2.0)
	await _wait(down + 0.4)
	if _done:
		return false
	_face(_regent, _kael.global_position)
	if not await _line(&"regent", &"prologue_rise"):
		return false
	_kael.acting.stop_moves(1.1)  # Se levanta.
	await _wait(1.0)
	_follow(null)
	_close_up(_regent, 1.6, 1.3)
	if not await _line(&"regent", &"prologue_lira", 0.8):
		return false
	_over_shoulder(_regent, _kael)
	if not await _line(&"regent", &"prologue_duty", 1.0):
		return false
	_close_up(_kael, 1.6, 1.15)
	await _wait(1.8)  # Kael calla. Se le ve.
	return not _done


## 4. Los recuerdos: la cinta, en el mercado; la puerta que ella no le abre; la cama vacía.
func _memory() -> bool:
	if not await _cut_to(&"memory", func() -> void:
			_look_like(&"noon")
			_tint.visible = true
			_air("murmur_loop", -19.0)
			# De lado, para que se vea que ella es mucho más pequeña que él.
			var between: Vector3 = _between_children()
			_place_camera(between + Vector3(0.5, 1.0, 3.4), between + Vector3(0.0, 0.75, 0.0))
			_push_camera(between + Vector3(0.2, 0.75, 1.75), 7.0, between + Vector3(0.0, 0.55, 0.0))
			_memory_cast.look()
			_lira.acting.manner = &"tie"  # Le ata la cinta; él le tiende la muñeca.
			_young_kael.acting.manner = &"offer", 0.7, 1.0):
		return false
	await _wait(1.8)
	if not await _line(&"lira", &"memory_promise", 0.8):
		return false
	_place_camera(_lira.global_position + Vector3(0.75, 1.3, 1.15), _young_kael.global_position + Vector3(0.0, 1.2, 0.0))
	_push_camera(_lira.global_position + Vector3(0.6, 1.25, 1.0), 5.0, _young_kael.global_position + Vector3(0.0, 1.2, 0.0))
	if not await _line(&"kael_scene", &"prologue_promise", 1.2):
		return false
	# Años después. Ella está al otro lado; por debajo de la puerta se ve su vela.
	if not await _cut_to(&"door", func() -> void:
			_look_like(&"home")
			_air("wind_loop", -24.0)
			_stop_music(1.5)
			_place_camera(DOOR_AT + Vector3(3.1, 1.25, 2.1), DOOR_AT + Vector3(0.4, 0.85, 0.0))
			_push_camera(DOOR_AT + Vector3(2.3, 1.05, 1.6), 14.0, DOOR_AT + Vector3(0.4, 0.8, 0.0)), 0.9, 1.4):
		return false
	_sound("sfx/block_wood_1", -20.0)
	await _wait(0.8)
	if not await _line(&"kael_scene", &"memory_open", 1.0) or not await _line(&"lira", &"memory_stay", 1.0):
		return false
	if not await _line(&"kael_scene", &"memory_orders", 1.0):
		return false
	# Solo la puerta, la tela y la luz de abajo.
	_place_camera(DOOR_AT + Vector3(1.25, 0.5, -1.5), DOOR_AT + Vector3(0.0, 0.75, 0.0))
	_push_camera(DOOR_AT + Vector3(1.0, 0.42, -1.3), 12.0, DOOR_AT + Vector3(0.0, 0.62, 0.05))
	if not await _line(&"lira", &"memory_worn", 0.9) or not await _line(&"kael_scene", &"memory_always", 0.9):
		return false
	if not await _line(&"lira", &"memory_then", 1.0):
		return false
	# La luz de debajo de la puerta se apaga.
	_door_light.visible = false
	create_tween().tween_property(_door_lamp, "light_energy", 0.0, 0.5)
	await _wait(1.8)
	return not _done


## 5. La guardia: lo que Kael hacía mientras ella estaba al otro lado de la puerta. El Regente sale, se interesa, promete.
## (Quien vuelva a jugar oirá la pregunta de otra manera: ¿dónde vive?)
func _the_guard() -> bool:
	if not await _cut_to(&"guard", func() -> void:
			_look_like(&"watch")
			_night(true)
			_air("wind_high_loop", -17.0)
			_place_camera(CITY_AT + Vector3(2.6, 1.2, -5.5), CITY_AT + Vector3(-0.4, 3.4, -18.0))
			_push_camera(CITY_AT + Vector3(1.2, 1.3, -9.2), 11.0, CITY_AT + Vector3(-0.8, 2.4, -17.0)), 1.0, 1.8):
		return false
	if not await _line(&"narrator", &"story_prologue_watch", 1.2):
		return false
	# Pasos detrás. El Regente baja con la capa puesta, sin escolta.
	_sound("sfx/door_2", -16.0)
	var down: float = _walk(_watch_regent, CITY_AT + Vector3(0.55, 0.0, -16.2), 0.95)
	_place_camera(CITY_AT + WATCH_AT + Vector3(-1.1, 1.65, 2.1), CITY_AT + WATCH_AT + Vector3(0.7, 1.5, -1.2))
	_push_camera(CITY_AT + WATCH_AT + Vector3(-0.9, 1.62, 1.8), 6.0, CITY_AT + WATCH_AT + Vector3(0.7, 1.5, -1.2))
	await _wait(down)
	await _wait(_walk(_watch_regent, CITY_AT + WATCH_AT + Vector3(1.25, 0.0, 0.35), 0.95) + 0.3)
	if _done:
		return false
	_face(_watch_regent, _watch_kael.global_position)
	if not await _line(&"regent", &"prologue_watch", 0.7):
		return false
	_face(_watch_kael, _watch_regent.global_position)
	_close_up(_watch_kael, 1.6, 1.3)
	if not await _line(&"kael_scene", &"prologue_sister", 1.0):
		return false
	_close_up(_watch_regent, 1.6, 1.25)
	if not await _line(&"regent", &"prologue_where", 0.5):
		return false
	_over_shoulder(_watch_regent, _watch_kael)
	if not await _line(&"kael_scene", &"prologue_street", 0.4):
		return false
	_close_up(_watch_regent, 1.6, 1.05)
	await _wait(2.4)  # El Regente calla. Se le ve pensar.
	if _done or not await _line(&"regent", &"prologue_two", 0.8):
		return false
	_close_up(_watch_kael, 1.6, 1.2)
	if not await _line(&"kael_scene", &"prologue_thanks", 0.8):
		return false
	# Se queda solo. Arriba, una ventana se apaga.
	_watch_regent.visible = false
	_watch_cast.dismiss(&"regent")
	_watch_kael.look_ahead()
	_face(_watch_kael, CITY_AT + WATCH_AT + Vector3(0.0, 0.0, 10.0))
	_place_camera(CITY_AT + Vector3(-0.6, 1.7, -9.4), CITY_AT + Vector3(1.4, 3.6, -18.0))
	_push_camera(CITY_AT + Vector3(-0.2, 2.6, -5.6), 9.0, CITY_AT + Vector3(1.4, 3.8, -18.0))
	await _wait(2.4)
	_window.visible = false
	await _wait(1.2)
	return not _done and await _line(&"narrator", &"story_prologue_thanked", 2.0)


## 6. El sexto día.
func _the_empty_bed() -> bool:
	if not await _cut_to(&"bed", func() -> void:
			_night(false)
			_look_like(&"home")
			_air("wind_loop", -24.0)
			_kael_at_door.visible = false
			var bed: Vector3 = BED_AT + Vector3(0.0, 0.5, 0.0)
			_env.ambient_light_energy = 0.55
			_place_camera(BED_AT + Vector3(-2.6, 1.8, 2.7), bed)
			_push_camera(BED_AT + Vector3(-1.9, 1.5, 2.0), 12.0, bed), 1.2, 1.6):
		return false
	if not await _line(&"narrator", &"story_prologue_six", 1.6) or not await _line(&"narrator", &"story_prologue_memory", 1.6):
		return false
	return true


## 7. Otra vez la fogata. El niño pregunta lo que preguntaría cualquiera.
func _the_question() -> bool:
	if not await _cut_to(&"embers", func() -> void:
			_tint.visible = false
			_look_like(&"night")
			_air("wind_loop", -22.0)
			_sound("sfx/fire_1", -13.0)
			_place_camera(FIRE_AT + Vector3(0.75, 1.15, 2.6), FIRE_AT + Vector3(-0.35, 0.72, 0.4))
			_push_camera(FIRE_AT + Vector3(0.55, 1.05, 2.25), 12.0, FIRE_AT + Vector3(-0.35, 0.72, 0.4)), 1.0, 1.4):
		return false
	if not await _line(&"child", &"prologue_why", 1.2) or not await _line(&"narrator", &"story_prologue_told", 0.9):
		return false
	if not await _line(&"child", &"prologue_could", 1.0):
		return false
	_place_camera(FIRE_AT + Vector3(0.12, 0.62, 1.2), FIRE_AT + Vector3(0.0, 0.3, 0.0))
	_push_camera(FIRE_AT + Vector3(0.05, 0.5, 1.0), 9.0, FIRE_AT + Vector3(0.0, 0.3, 0.0))
	await _wait(2.0)  # El anciano tarda en contestar.
	return not _done and await _line(&"narrator", &"story_prologue_could", 1.8)


## 8. De vuelta al salón. "Yo también he enterrado a gente." Y una esperanza.
func _the_hope() -> bool:
	if not await _cut_to(&"kael", func() -> void:
			_tint.visible = false
			_look_like(&"hall")
			_air("")
			_start_music()
			_close_up(_kael, 1.6, 1.2), 1.0, 1.0):
		return false
	await _wait(1.0)
	_close_up(_regent, 1.6, 1.25)
	if not await _line(&"regent", &"prologue_grief", 1.0):
		return false
	var mid: Vector3 = (_regent.global_position + _kael.global_position) * 0.5
	_place_camera(mid + Vector3(2.8, 1.4, 0.5), mid + Vector3(0.0, 1.35, 0.0))
	_push_camera(mid + Vector3(2.1, 1.4, 0.3), 9.0, mid + Vector3(0.0, 1.4, 0.0))
	if not await _line(&"regent", &"prologue_hope"):
		return false
	_over_shoulder(_kael, _regent)
	if not await _line(&"kael_scene", &"prologue_who", 0.8):
		return false
	_close_up(_regent, 1.6, 1.15)
	if not await _line(&"regent", &"prologue_fear", 1.0):
		return false
	_close_up(_kael, 1.6, 1.3)
	return await _line(&"kael_scene", &"prologue_need")


## 9. El mapa: los cinco, ficha a ficha, con pena.
func _the_map() -> bool:
	shot = &"map"
	var table: Vector3 = HALL_AT + TABLE_AT + Vector3(0.0, 0.9, 0.0)
	# Van juntos hasta la mesa.
	_place_camera(table + Vector3(0.6, 1.2, -2.3), table + Vector3(-1.0, 0.4, 0.6))
	_push_camera(table + Vector3(0.4, 0.9, -1.9), 5.0, table + Vector3(-0.8, 0.4, 0.5))
	var arrive: float = maxf(_walk(_regent, HALL_AT + TABLE_AT + Vector3(-1.25, 0.0, -0.1), 1.0), _walk(_kael, HALL_AT + TABLE_AT + Vector3(-0.35, 0.0, 1.15), 1.0))
	await _wait(arrive + 0.2)
	if _done:
		return false
	_face(_regent, HALL_AT + TABLE_AT)
	_face(_kael, HALL_AT + TABLE_AT)
	_sound("sfx/page_1", -12.0)
	for i in TOKENS.size():
		_light_token(i)
		var spot := table + Vector3(TOKENS[i][1].x, 0.02, TOKENS[i][1].y)
		if i in [0, 4]:  # Entero al empezar y al acabar; los demás, de cerca.
			_place_camera(table + Vector3(-0.2, 1.3, 1.1), table)
			_push_camera(table + Vector3(-0.1, 1.05, 0.85), 14.0, table)
		else:
			_place_camera(spot + Vector3(-0.3, 0.42, 0.62), spot)
			_push_camera(spot + Vector3(-0.22, 0.34, 0.5), 9.0, spot)
		if not await _named(i):
			return false
	_face(_kael, _regent.global_position)
	_face(_regent, _kael.global_position)
	_close_up(_kael, 1.6, 1.25)
	if not await _line(&"kael_scene", &"prologue_knew", 0.8):
		return false
	_close_up(_regent, 1.6, 1.2)
	return await _line(&"regent", &"prologue_loved", 0.8)


## El Regente nombra a uno: primero la ficha; después, lo que él quiere que Kael vea.
func _named(i: int) -> bool:
	Voice.say(&"regent", TOKENS[i][2])
	_talkers().spoke(&"regent", TOKENS[i][2], Voice.last_seconds)
	var seconds: float = Voice.last_seconds
	await _wait(1.5)
	if _done:
		return false
	shot = &"vision"
	_look_like(&"vision")
	_env.background_color = VISION_AIR[i]
	_env.fog_light_color = VISION_AIR[i]
	var at: Vector3 = VISION_AT + Vector3(i * SceneSet.VISION_GAP, 0.0, 0.0)
	var from: Array = [[Vector3(1.4, 0.6, 5.0), Vector3(0.0, 1.8, -1.0)], [Vector3(-1.6, 1.1, 4.8), Vector3(0.3, 1.5, -1.0)],
		[Vector3(-1.4, 0.8, 5.8), Vector3(0.2, 2.3, -1.0)], [Vector3(-3.4, 1.2, 5.4), Vector3(-0.4, 1.3, -0.4)], [Vector3(0.9, 1.5, 5.2), Vector3(0.0, 1.0, 0.0)]][i]
	_place_camera(at + from[0], at + from[1])
	_push_camera(at + from[0] * Vector3(0.85, 1.0, 0.82), 9.0, at + from[1])
	if i == 1:
		_sound("sfx/fire_1", -14.0)
	elif i == 2:
		_sound("ambient/far_gust_2", -12.0)
	await _wait(maxf(seconds - 1.5, 2.6) + 0.9)
	shot = &"map"
	_look_like(&"hall")
	return not _done


## 10. La elección (la primera del juego). El Regente está de acuerdo con las dos.
func _the_choice() -> bool:
	shot = &"choice"
	for label in _token_labels:  # Los nombres del mapa taparían las respuestas.
		label.visible = false
	_over_shoulder(_kael, _regent)
	vow = await _choose()
	if _done:
		return false
	Story.mark_heard(StoryMarks.vow(vow))
	_close_up(_kael, 1.6, 1.15)
	if not await _line(&"kael_scene", StringName("prologue_choice_%s" % vow)):
		return false
	_close_up(_regent, 1.6, 1.3)
	return await _line(&"regent", StringName("prologue_vow_%s" % vow), 0.8)


## 11. La espada: se la da el Regente, con las dos manos.
func _the_sword() -> bool:
	if not await _cut_to(&"sword", func() -> void:
			_stand_at(_regent, HALL_AT + Vector3(0.0, 0.0, REGENT_STOP_Z - 0.15), HALL_AT)
			_stand_at(_kael, HALL_AT + Vector3(0.0, 0.0, KAEL_STOP_Z), HALL_AT + Vector3(0.0, 0.0, -6.0))
			_regent.at_ease(&"tie")
			_build_gift()
			_gift.global_transform = Transform3D(Basis(Vector3.BACK, PI * 0.5 + 0.06), _regent.global_position + Vector3(-0.36, 1.2, 0.5))
			var blade: Vector3 = _regent.global_position + Vector3(0.0, 1.14, 0.52)
			_place_camera(blade + Vector3(0.95, 0.62, 1.15), blade + Vector3(0.0, 0.12, -0.2))
			_push_camera(blade + Vector3(0.6, 0.55, 0.95), 9.0, blade + Vector3(0.0, 0.14, -0.2)), 0.6, 0.8):
		return false
	_sound("sfx/glint_1", -16.0)
	if not await _line(&"regent", &"prologue_sword", 1.0):
		return false
	if not await _cut_to(&"sword", func() -> void:
			_gift.visible = false
			_regent.at_ease(&"behind")
			_kael.unarm(false)
			_sound("sfx/sheathe_1", -10.0)
			_close_up(_kael, 1.55, 1.5), 0.3, 0.4):
		return false
	await _wait(1.6)
	return not _done


## 12. El Regente se queda solo con su mapa. Con un dedo, tumba la primera ficha. (Quien vuelva a jugar lo entenderá.)
func _alone() -> bool:
	if not await _cut_to(&"alone", func() -> void:
			_kael.visible = false
			_stop_music(3.0)
			_sound("sfx/door_1", -14.0)
			_light_token(TOKENS.size())
			_stand_at(_regent, HALL_AT + TABLE_AT + Vector3(-0.35, 0.0, -1.0), HALL_AT + TABLE_AT)
			_regent.look_at_point(HALL_AT + TABLE_AT + Vector3(-0.4, 0.95, 0.0))
			_cast.dismiss(&"kael_scene")
			for lamp in _world.find_children("*", "SpotLight3D", true, false):
				(lamp as SpotLight3D).light_energy = 0.9  # Ya se va la luz.
			_place_camera(HALL_AT + Vector3(-1.6, 1.7, 1.6), HALL_AT + TABLE_AT + Vector3(-0.2, 1.0, -0.4))
			_push_camera(HALL_AT + Vector3(0.2, 1.5, -0.6), 9.0, HALL_AT + TABLE_AT + Vector3(-0.2, 1.05, -0.4)), 1.0, 1.4):
		return false
	await _wait(2.6)
	if _done:
		return false
	var token: MeshInstance3D = _tokens[0]
	_place_camera(token.global_position + Vector3(0.34, 0.2, 0.5), token.global_position)
	_push_camera(token.global_position + Vector3(0.26, 0.15, 0.4), 5.0, token.global_position)
	await _wait(1.3)
	if _done:
		return false
	var fall := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(token, "rotation:z", PI * 0.5, 0.35)
	fall.parallel().tween_property(token, "position:y", token.position.y + 0.006, 0.35)
	await _wait(0.35)
	_sound("sfx/block_wood_2", -19.0)
	await _wait(1.9)
	return not _done


## 13. La última noche en casa. Una vela, y la espada donde dormía ella.
func _the_last_night() -> bool:
	if not await _cut_to(&"candle", func() -> void:
			_look_like(&"home")
			_env.ambient_light_energy = 0.42
			_air("wind_loop", -23.0)
			_kael_at_door.visible = true
			_kael_grief.visible = false
			_door_light.visible = false
			_bed_day.light_energy = 0.0
			(_bed_window.material_override as StandardMaterial3D).emission = Color(0.05, 0.07, 0.13)
			(_bed_window.material_override as StandardMaterial3D).albedo_color = Color(0.05, 0.07, 0.13)
			_door_lamp.light_energy = 0.0
			_place_camera(DOOR_AT + Vector3(3.3, 1.5, 2.3), DOOR_AT + Vector3(0.5, 0.95, 0.0))
			_push_camera(DOOR_AT + Vector3(2.7, 1.3, 1.9), 12.0, DOOR_AT + Vector3(0.4, 0.95, 0.0)), 1.0, 1.6):
		return false
	if not await _line(&"narrator", &"story_prologue_floor", 1.2):
		return false
	# Entra. Por debajo de la puerta vuelve a haber luz.
	if not await _cut_to(&"candle", func() -> void:
			_sound("sfx/door_1", -15.0)
			_kael_at_door.visible = false
			_place_camera(DOOR_AT + Vector3(1.25, 0.5, -1.5), DOOR_AT + Vector3(0.0, 0.75, 0.0))
			_push_camera(DOOR_AT + Vector3(1.05, 0.44, -1.35), 6.0, DOOR_AT + Vector3(0.0, 0.62, 0.05)), 0.4, 0.6):
		return false
	await _wait(1.0)
	_door_light.visible = true
	create_tween().tween_property(_door_lamp, "light_energy", 0.7, 0.9)
	await _wait(2.0)
	if _done:
		return false
	if not await _cut_to(&"candle", func() -> void:
			for part in _candle:
				part.visible = true
			_kael_grief.visible = true
			_build_gift()
			_gift.visible = true
			_gift.global_transform = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.UP, PI * 0.5), BED_AT + Vector3(0.1, 0.55, -0.35))
			_place_camera(BED_AT + Vector3(1.7, 1.7, 1.7), BED_AT + Vector3(-0.2, 0.55, -0.8))
			_push_camera(BED_AT + Vector3(1.25, 1.35, 1.1), 14.0, BED_AT + Vector3(-0.25, 0.6, -0.9)), 0.6, 1.0):
		return false
	if not await _line(&"narrator", &"story_prologue_candle", 1.6):
		return false
	_kael_grief.visible = false  # De cerca, la manga taparía la mesilla.
	_place_camera(BED_AT + Vector3(-0.35, 0.95, -0.55), BED_AT + Vector3(-0.86, 0.7, -1.45))
	_push_camera(BED_AT + Vector3(-0.5, 0.88, -0.8), 9.0, BED_AT + Vector3(-0.86, 0.71, -1.45))
	return await _line(&"narrator", &"story_prologue_leave", 1.6)


## 14. La última puerta. Dov, que no hace muchas preguntas, hace una.
func _the_farewell() -> bool:
	if not await _cut_to(&"gate", func() -> void:
			_look_like(&"road")
			_air("wind_loop", -15.0)
			_place_camera(ROAD_AT + Vector3(-3.2, 1.5, -1.5), ROAD_AT + Vector3(0.5, 1.7, 7.0))
			_push_camera(ROAD_AT + Vector3(-2.3, 1.5, 0.4), 8.0, ROAD_AT + Vector3(0.8, 1.45, 5.0))
			_walk(_road_kael, ROAD_AT + Vector3(0.0, 0.0, 4.0), 1.2), 1.2, 1.6):
		return false
	_sound("ambient/bird_4", -15.0)
	while _walkers.has(_road_kael) and not _done:
		await get_tree().process_frame
	if _done:
		return false
	_face(_road_kael, _dov.global_position)
	_face(_dov, _road_kael.global_position)
	if not await _line(&"dov", &"prologue_what", 0.8):
		return false
	_close_up(_road_kael, 1.6, 1.3)
	if not await _line(&"kael_scene", &"prologue_farewell", 1.0):
		return false
	_close_up(_dov, 1.6, 1.2)
	if not await _line(&"dov", &"prologue_sword", 1.6):
		return false
	_over_shoulder(_road_kael, _dov)
	return await _line(&"dov", &"prologue_fire", 0.8)


## 15. Camino abajo vuelven los que no pudieron pasar. Lo que cuentan no cuadra; Kael no lo pregunta.
func _the_ones_who_return() -> bool:
	shot = &"road"
	_road_cast.look()
	_road_kael.look_ahead()
	_road_cast.dismiss(&"dov")
	_dov.at_ease(&"calm")
	_dov.look_at_point(ROAD_AT + Vector3(0.0, 1.6, -30.0))
	_face(_dov, ROAD_AT + Vector3(0.0, 0.0, -20.0))
	_walk(_road_kael, ROAD_AT + Vector3(0.3, 0.0, -25.0), 1.3)
	_place_camera(ROAD_AT + Vector3(2.7, 1.9, 6.0), ROAD_AT + Vector3(0.0, 2.6, -14.0))
	_push_camera(ROAD_AT + Vector3(2.4, 2.1, 5.0), 9.0, ROAD_AT + Vector3(0.0, 3.0, -16.0))
	_sound("ambient/far_gust_1", -14.0)
	await _wait(5.0)
	if _done:
		return false
	var stop: Vector3 = ROAD_AT + CARTER_AT + Vector3(-1.7, 0.0, 2.6)
	if not await _cut_to(&"carter", func() -> void:
			_stand_at(_road_kael, stop + Vector3(0.0, 0.0, 4.0), stop)
			_walk(_road_kael, stop, 1.2)
			_place_camera(stop + Vector3(-1.6, 1.8, 4.6), ROAD_AT + CARTER_AT + Vector3(0.4, 1.3, 0.0))
			_push_camera(stop + Vector3(-1.1, 1.7, 2.6), 7.0, ROAD_AT + CARTER_AT + Vector3(0.3, 1.3, 0.0)), 0.9, 1.0):
		return false
	await _wait(2.6)
	_face(_road_kael, _carter.global_position)
	if not await _line(&"villager", &"prologue_road", 0.7):
		return false
	_close_up(_road_kael, 1.6, 1.3)
	if not await _line(&"kael_scene", &"prologue_sent", 0.7):
		return false
	var face: Vector3 = _carter.global_position + Vector3.UP * 1.5
	_place_camera(face + Vector3(-0.95, 0.1, 1.5), face)
	_push_camera(face + Vector3(-0.75, 0.08, 1.2), 8.0, face)
	if not await _line(&"villager", &"prologue_bread_back", 0.9):
		return false
	face = _carter_wife.global_position + Vector3.UP * 1.45
	_place_camera(face + Vector3(-1.0, 0.05, 1.3), face)
	_push_camera(face + Vector3(-0.8, 0.05, 1.05), 7.0, face)
	if not await _line(&"villager", &"prologue_odd", 1.2):
		return false
	_close_up(_road_kael, 1.6, 1.15)
	return await _line(&"narrator", &"story_prologue_stone", 1.2)


## 16. La cinta y las montañas. El título; y la nota grave que no cuadra.
func _the_way() -> bool:
	shot = &"ribbon"
	_road_kael.look_ahead()
	_stand_at(_road_kael, ROAD_AT + Vector3(-0.4, 0.0, -20.5), ROAD_AT + Vector3(-0.4, 0.0, -40.0))
	_walk(_road_kael, ROAD_AT + Vector3(-0.4, 0.0, -29.0), 0.85)
	var wrist: Node3D = _road_kael.find_child("Ribbon", true, false)
	_follow(wrist, Vector3(-0.75, 0.16, -0.5), Vector3.ZERO, 14.0)
	if not await _line(&"narrator", &"story_prologue_ribbon", 1.0):
		return false
	if not await _line(&"narrator", &"story_prologue_end", 1.0):
		return false
	# La montaña entera, y él, muy pequeño.
	shot = &"title"
	_follow(null)
	_stand_at(_road_kael, ROAD_AT + Vector3(-0.2, 0.0, -20.0), ROAD_AT + Vector3(0.0, 0.0, -30.0))
	_walk(_road_kael, ROAD_AT + Vector3(0.0, 0.0, -30.0), 1.0)
	_place_camera(ROAD_AT + Vector3(1.0, 3.6, 3.0), ROAD_AT + Vector3(0.0, 9.0, -60.0))
	_push_camera(ROAD_AT + Vector3(1.0, 6.4, 5.5), 12.0, ROAD_AT + Vector3(0.0, 13.0, -60.0))
	_sting.play()
	await _wait(2.2)
	if _done:
		return false
	var tween := create_tween()
	tween.tween_property(_title, "modulate:a", 1.0, 1.6)
	tween.parallel().tween_property(_black, "color:a", 0.5, 1.6)  # Las cumbres son claras: que se lea.
	tween.tween_interval(3.0)
	tween.tween_property(_black, "color:a", 1.0, 1.8)
	tween.tween_property(_title, "modulate:a", 0.0, 1.0)
	await tween.finished
	return true


func _between_children() -> Vector3:
	return (_young_kael.global_position + _lira.global_position) * 0.5


## Por encima del hombro de `from`, mirando a `to`.
func _over_shoulder(from: Mannequin, to: Mannequin) -> void:
	var ahead: Vector3 = (to.global_position - from.global_position).normalized()
	var at: Vector3 = from.global_position - ahead * 0.95 + ahead.cross(Vector3.UP) * 0.62 + Vector3.UP * 1.78
	_place_camera(at, to.global_position + Vector3.UP * 1.5)
	_push_camera(at + ahead * 0.22, 8.0, to.global_position + Vector3.UP * 1.52)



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
		_token_labels[i].visible = i == index or index == TOKENS.size() - 1
