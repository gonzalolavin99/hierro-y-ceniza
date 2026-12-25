class_name PrologueScene
extends StagedScene
## Escena del prólogo, versión 3 (guion, docs/11_GUION.md, "Un buen hombre"; planos en docs/21 §D): la fogata, donde un niño
## pide la historia → la capital al amanecer, con el pan del Regente y una puerta con tela gris → el salón: Kael se
## arrodilla y el Regente baja hasta él → los recuerdos (la cinta en el mercado; la puerta que Lira no le abre; la cama
## vacía) → la esperanza → el mapa, nombre a nombre → **la primera elección** ("Los detendré" / "Acabaré con ellos"; queda
## en Story) → la espada → el Regente, solo ante el mapa → la despedida de Dov → el camino, la cinta y el título.
## Planos: fire, city, cloth, hall, regent, memory, door, bed, kael, map, choice, sword, alone, gate, road, ribbon, title.
## Uso: Story.play_prologue() (al empezar una partida nueva). Dura unos cinco minutos y medio; se puede saltar.

## Dónde se detiene Kael ante el estrado (z dentro de la sala).
const KAEL_STOP_Z: float = -2.2
## El recuerdo: el mercado (Lira de niña) y la habitación de la cama vacía.
const MEMORY_AT: Vector3 = Vector3(400.0, 0.0, 0.0)
const BED_AT: Vector3 = Vector3(400.0, 0.0, 40.0)
## La calle de la capital y la salida a las montañas.
const ELDER_SEAT: Vector3 = Vector3(0.85, 0.0, 1.0)
const CHILD_SEAT: Vector3 = Vector3(-0.66, 0.0, 0.98)
const CITY_AT: Vector3 = Vector3(700.0, 0.0, 0.0)
const ROAD_AT: Vector3 = Vector3(0.0, 0.0, 1500.0)
## La puerta del cuarto de Lira, y dónde se queda Kael al otro lado.
const DOOR_AT: Vector3 = BED_AT + Vector3(2.0, 0.0, 1.0)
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
## La elección del jugador: &"stop" (los detendré), &"end" (acabaré con ellos) o &"" si no eligió (saltada).
var vow: StringName = &""
## Qué opción está marcada en la elección (0 = detener, 1 = acabar).
var choice_index: int = 0
var _choosing: bool = false
var _choice_box: Control
var _choice_labels: Array[Label] = []
var _tint: ColorRect
var _door_light: MeshInstance3D
var _door_lamp: OmniLight3D
var _sun: DirectionalLight3D
var _kael_grief: Mannequin
var _young_kael: Mannequin
var _lira: Mannequin
var _city_kael: Mannequin
var _kael_at_door: Mannequin
var _road_kael: Mannequin
var _dov: Mannequin
var _bread_woman: Villager
var _fire_cast := SceneCast.new()
var _road_cast := SceneCast.new()
var _door_cast := SceneCast.new()
## La espada, en las manos del Regente.
var _gift: Node3D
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
		&"fire":
			return _fire_cast
		&"memory":
			return _memory_cast
		&"door":
			return _door_cast
		&"gate", &"road", &"ribbon":
			return _road_cast
	return _cast


## La luz y el aire de cada sitio.
func _look_like(place: StringName) -> void:
	# [sol: color, fuerza, giro] · [fondo] · [niebla] · densidad · ambiente: color, fuerza
	const NONE: Array = [Color.WHITE, 0.0, Vector3.ZERO]
	var looks: Dictionary = {
		&"night": [NONE, Color(0.02, 0.025, 0.045), Color(0.05, 0.05, 0.07), 0.03, Color(0.3, 0.28, 0.3), 0.45],
		&"hall": [NONE, Color(0.015, 0.012, 0.012), Color(0.1, 0.075, 0.05), 0.022, Color(0.5, 0.45, 0.4), 1.0],
		&"dawn": [[Color(1.0, 0.8, 0.56), 1.5, Vector3(-26.0, 62.0, 0.0)], Color(0.78, 0.7, 0.6), Color(0.76, 0.67, 0.56), 0.0065, Color(0.7, 0.7, 0.76), 0.85],
		&"noon": [[Color(1.0, 0.88, 0.7), 1.0, Vector3(-48.0, 34.0, 0.0)], Color(0.74, 0.68, 0.56), Color(0.74, 0.66, 0.54), 0.01, Color(0.66, 0.64, 0.62), 0.5],
		&"home": [NONE, Color(0.012, 0.014, 0.022), Color(0.03, 0.035, 0.05), 0.02, Color(0.34, 0.37, 0.48), 0.34],
		&"road": [[Color(1.0, 0.76, 0.54), 1.25, Vector3(-25.0, 48.0, 0.0)], Color(0.68, 0.65, 0.65), Color(0.62, 0.6, 0.63), 0.006, Color(0.62, 0.66, 0.78), 0.62],
	}
	var look: Array = looks[place]
	_sun.visible = look[0][1] > 0.0
	_sun.light_color = look[0][0]
	_sun.light_energy = look[0][1]
	_sun.rotation_degrees = look[0][2]
	_env.background_color = look[1]
	_env.fog_light_color = look[2]
	_env.fog_density = look[3]
	_env.ambient_light_color = look[4]
	_env.ambient_light_energy = look[5]
	ground = &"earth" if place == &"road" else (&"wood" if place == &"home" else &"stone")


func _run() -> void:
	for act: Callable in acts():
		if not await act.call():
			return
	_finish()


func acts() -> Array[Callable]:
	return [_by_the_fire, _through_the_city, _before_the_regent, _memory, _the_hope, _the_map, _the_choice, _the_sword, _alone, _the_farewell, _the_way]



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
	if not await _line(&"narrator", &"story_prologue", 0.9) or not await _line(&"child", &"prologue_true", 1.3):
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
			_walk(_city_kael, CITY_AT + Vector3(-0.8, 0.0, 9.2), 1.2), 0.9, 1.4):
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
	# La tela gris.
	shot = &"cloth"
	var door: Vector3 = CITY_AT + Vector3(-4.5, 1.7, 5.6)
	_stand_at(_city_kael, CITY_AT + Vector3(-1.4, 0.0, 9.0), CITY_AT + Vector3(-1.4, 0.0, -10.0))
	_walk(_city_kael, CITY_AT + Vector3(-1.4, 0.0, -9.0), 1.15)
	_place_camera(door + Vector3(1.6, 0.05, -1.9), door)
	_push_camera(door + Vector3(1.25, 0.0, -1.6), 9.0, door + Vector3(0.0, -0.1, 0.1))
	return await _line(&"narrator", &"story_prologue_cloth", 1.2)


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
	Voice.say(&"narrator", &"story_prologue_summon")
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
	_kael.play_action(&"kneel", 0.0, 1.0, 0.35)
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
	_kael.stop_action(0.8)  # Se levanta.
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
	if _done:
		return false
	# El sexto día.
	if not await _cut_to(&"bed", func() -> void:
			var bed: Vector3 = BED_AT + Vector3(0.0, 0.5, 0.0)
			_env.ambient_light_energy = 0.55
			_place_camera(BED_AT + Vector3(-2.6, 1.8, 2.7), bed)
			_push_camera(BED_AT + Vector3(-1.9, 1.5, 2.0), 12.0, bed), 1.2, 1.6):
		return false
	if not await _line(&"narrator", &"story_prologue_six", 1.6) or not await _line(&"narrator", &"story_prologue_memory", 1.6):
		return false
	return true


## 5. De vuelta al salón. "Yo también he enterrado a gente." Y una esperanza.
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


## 6. El mapa: los cinco, ficha a ficha, con pena.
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
		if not await _line(&"regent", TOKENS[i][2], 0.8):
			return false
	_face(_kael, _regent.global_position)
	_face(_regent, _kael.global_position)
	_close_up(_kael, 1.6, 1.25)
	if not await _line(&"kael_scene", &"prologue_knew", 0.8):
		return false
	_close_up(_regent, 1.6, 1.2)
	return await _line(&"regent", &"prologue_loved", 0.8)


## 7. La elección (la primera del juego). El Regente está de acuerdo con las dos.
func _the_choice() -> bool:
	shot = &"choice"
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


## 8. La espada: se la da el Regente, con las dos manos.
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


## 9. El Regente se queda solo con su mapa. Con un dedo, tumba la primera ficha. (Quien vuelva a jugar lo entenderá.)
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


## 10. La última puerta. Dov, que no hace muchas preguntas, hace una.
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


## 11. El camino, la cinta y las montañas. El título; y la nota grave que no cuadra.
func _the_way() -> bool:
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
	if not await _line(&"narrator", &"story_prologue_ribbon", 1.0):
		return false
	shot = &"ribbon"
	var wrist: Node3D = _road_kael.find_child("Ribbon", true, false)
	_follow(wrist, Vector3(-0.75, 0.16, -0.5), Vector3.ZERO, 14.0)
	if not await _line(&"narrator", &"story_prologue_end", 1.0):
		return false
	# La montaña entera, y él, muy pequeño.
	shot = &"title"
	_follow(null)
	_stand_at(_road_kael, ROAD_AT + Vector3(0.4, 0.0, -10.0), ROAD_AT + Vector3(0.0, 0.0, -30.0))
	_walk(_road_kael, ROAD_AT + Vector3(0.0, 0.0, -29.0), 1.3)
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


## El anciano y el niño que escucha (de espaldas, sin cara).
func _seat_at_fire() -> void:
	# Vestidos como en los finales (quien vuelva los reconocerá), pero sentados de espaldas a quien mira.
	_fire_cast.still = true
	var elder := _person(FIRE_AT + ELDER_SEAT, FIRE_AT, StylePalette.STONE, 1.0, false, Mannequin.Weapon.NONE, false, &"old_kael")
	elder.name = "Elder"
	_fire_cast.add(&"narrator", elder, &"sit")
	var child := _person(FIRE_AT + CHILD_SEAT, FIRE_AT, StylePalette.STONE, EndingScene.CHILD_SIZE, false, Mannequin.Weapon.NONE, false, &"child")
	child.name = "Child"
	_fire_cast.add(&"child", child, &"sit")
	_stump(FIRE_AT + ELDER_SEAT * 1.13, 0.42)
	_stump(FIRE_AT + CHILD_SEAT * 1.1, 0.26)
	_lamp(FIRE_AT + Vector3(-7.0, 5.0, 6.0), 0.5, 14.0, Color(0.5, 0.6, 0.85))  # La luna, apenas.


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
	_kael.unarm()  # La espada se la dan aquí.
	_build_map_table()


## La mesa con el mapa del reino y las cinco fichas (se encienden al nombrarlas).
func _build_map_table() -> void:
	var at: Vector3 = HALL_AT + TABLE_AT
	_place_set(SceneSet.desk, at)
	for spot: Vector2 in [Vector2(-0.72, -0.44), Vector2(0.74, 0.42)]:
		_glow(at + Vector3(spot.x, 0.96, spot.y), Vector3(0.05, 0.14, 0.05), Color(0.8, 0.7, 0.5), 0.25)
		_glow(at + Vector3(spot.x, 1.06, spot.y), Vector3(0.022, 0.05, 0.022), Color(1.0, 0.7, 0.32), 3.0)
	_lamp(at + Vector3(0.0, 1.7, 0.0), 0.3, 3.4)
	var wood := Color(0.34, 0.22, 0.13)
	_box(at + Vector3(0.0, 0.85, 0.0), Vector3(1.7, 0.08, 1.1), wood)
	for x in [-0.75, 0.75]:
		for z in [-0.45, 0.45]:
			_box(at + Vector3(x, 0.42, z), Vector3(0.08, 0.84, 0.08), wood)
	# El pergamino, con el reino dibujado (tools/gen_map.py). Las fichas caen sobre el agua: la pista.
	var sheet := MeshInstance3D.new()
	var paper := PlaneMesh.new()
	paper.size = Vector2(1.5, 0.92)
	sheet.mesh = paper
	var drawn := StandardMaterial3D.new()
	drawn.albedo_texture = load("res://assets/textures/map_vaelmar.png")
	drawn.roughness = 1.0
	sheet.material_override = drawn
	sheet.position = at + Vector3(0.0, 0.897, 0.0)
	_world.add_child(sheet)
	for token in TOKENS:
		var spot: Vector2 = token[1]
		var piece := MeshInstance3D.new()
		piece.mesh = _pawn()
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.18, 0.16, 0.15)
		mat.metallic = 0.6
		mat.emission = Color(1.0, 0.55, 0.2)
		mat.emission_energy_multiplier = 0.9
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
	_place_set(SceneSet.market, MEMORY_AT)
	for who: Array in [[Vector3(-2.2, 0.0, -3.0), Vector3(-1.9, 0.0, -4.8), StylePalette.EARTH, StylePalette.STRAW], [Vector3(2.0, 0.0, -3.1), Vector3(2.2, 0.0, -5.0), StylePalette.SLATE, StylePalette.BONE],
			[Vector3(5.4, 0.0, -2.2), Vector3(4.6, 0.0, -5.0), StylePalette.MOSS, Color.TRANSPARENT], [Vector3(-6.4, 0.0, -2.6), Vector3(-5.6, 0.0, -4.8), StylePalette.STONE, StylePalette.LEATHER]]:
		_villager(MEMORY_AT + who[0], MEMORY_AT + who[1], who[2], who[3])
	_young_kael = _person(MEMORY_AT + Vector3(-0.4, 0.0, 0.0), MEMORY_AT + Vector3(0.4, 0.0, 0.0),
		Color(0.45, 0.4, 0.34), 0.8, false, Mannequin.Weapon.NONE, true, &"young_kael")
	_young_kael.name = "YoungKael"
	_lira = _person(MEMORY_AT + Vector3(0.35, 0.0, 0.0), MEMORY_AT + Vector3(-0.4, 0.0, 0.0),
		StylePalette.STEEL, 0.6, false, Mannequin.Weapon.NONE, false, &"lira")
	_lira.name = "Lira"
	_memory_cast.add(&"kael_scene", _young_kael)
	_memory_cast.add(&"lira", _lira)
	# La casa: el cuarto, la puerta y el pasillo.
	_place_set(SceneSet.home, BED_AT)
	_glow(BED_AT + Vector3(-1.3, 1.7, -1.89), Vector3(0.8, 0.96, 0.02), Color(0.62, 0.66, 0.72), 0.7)
	_door_light = _glow(DOOR_AT + Vector3(0.0, 0.055, 0.0), Vector3(0.05, 0.04, 1.04), Color(1.0, 0.56, 0.22), 1.2)
	_door_lamp = _lamp(DOOR_AT + Vector3(0.8, 0.12, -0.35), 0.7, 2.8)
	_lamp(BED_AT + Vector3(4.6, 1.9, 2.6), 0.55, 5.0, Color(0.6, 0.68, 0.9))
	_kael_at_door = _person(DOOR_AT + Vector3(0.62, 0.0, 0.1), DOOR_AT, KAEL_COLOR, 1.0, false, Mannequin.Weapon.NONE, true, Outfit.KAEL)
	_kael_at_door.name = "KaelAtDoor"
	_door_cast.add(&"kael_scene", _kael_at_door)
	_kael_at_door.look_at_point(DOOR_AT + Vector3(0.0, 1.3, 0.3))
	var window_light := OmniLight3D.new()
	window_light.light_color = Color(0.86, 0.88, 0.95)
	window_light.light_energy = 1.6
	window_light.omni_range = 6.0
	window_light.position = BED_AT + Vector3(-1.0, 2.2, -1.2)
	_world.add_child(window_light)
	_kael_grief = _person(BED_AT + Vector3(-0.8, 0.0, -0.5), BED_AT + Vector3(0.0, 0.3, -0.9), KAEL_COLOR, 1.0, true,
		Mannequin.Weapon.NONE, true, Outfit.KAEL)
	_kael_grief.name = "KaelGrief"


# --- La capital y la salida ----------------------------------------------------------------------------

## La cola del pan, un niño que mira al soldado, dos guardias en la puerta de palacio y Kael, que sube la calle.
func _build_city() -> void:
	_place_set(SceneSet.capital, CITY_AT)
	var table: Vector3 = CITY_AT + Vector3(4.3, 0.0, 1.5)
	_villager(table + Vector3(0.95, 0.0, 0.0), CITY_AT + Vector3(0.0, 0.0, 1.5), StylePalette.BONE.darkened(0.2), StylePalette.STRAW)
	var robes: Array[Color] = [StylePalette.EARTH, StylePalette.SLATE, StylePalette.MOSS, StylePalette.STONE, StylePalette.LEATHER]
	for i in 5:
		var spot: Vector3 = CITY_AT + Vector3(2.85 + 0.18 * (i % 2), 0.0, 1.3 + i * 1.02)
		var who := _villager(spot, CITY_AT + Vector3(2.9, 0.0, 0.2) if i else table, robes[i], StylePalette.BONE if i % 2 else StylePalette.STRAW)
		if i == 2:
			_bread_woman = who
	var small := Villager.new()
	small.robe = StylePalette.STEEL
	small.size = 0.62
	small.bold = true
	small.position = _bread_woman.position + Vector3(-0.55, 0.0, 0.35)
	small.rotation.y = -PI * 0.5
	_world.add_child(small)
	for x: float in [-3.7, 3.7]:
		var guard := _person(CITY_AT + Vector3(x, 0.0, -15.2), CITY_AT + Vector3(x, 0.0, 10.0), Color(0.3, 0.1, 0.1), 1.0, false, Mannequin.Weapon.SPEAR, false, &"spearman")
		guard.name = "GateGuard"
		guard.at_ease(&"guard")
	_city_kael = _person(CITY_AT + Vector3(-0.6, 0.0, 21.0), CITY_AT, KAEL_COLOR, 1.0, false, Mannequin.Weapon.NONE, true, Outfit.KAEL)
	_city_kael.name = "CityKael"
	_city_kael.at_ease(&"calm")


## La última puerta de la capital: Dov, apoyado en la mañana, y Kael ya con la espada.
func _build_way_out() -> void:
	_place_set(SceneSet.road, ROAD_AT)
	_road_kael = _person(ROAD_AT + Vector3(0.0, 0.0, 9.4), ROAD_AT, KAEL_COLOR, 1.0, false, Mannequin.Weapon.SWORD, true, Outfit.KAEL)
	_road_kael.name = "RoadKael"
	_dov = _person(ROAD_AT + Vector3(1.5, 0.0, 3.0), ROAD_AT + Vector3(0.0, 0.0, 9.0), Color(0.4, 0.38, 0.35), 1.0, false, Mannequin.Weapon.NONE, false, &"dov")
	_dov.name = "Dov"
	_road_cast.add(&"kael_scene", _road_kael)
	_road_cast.add(&"dov", _dov)


## Una ficha de madera torneada, como un peón.
func _pawn() -> ArrayMesh:
	var parts: Array = []
	for ring: Array in [[0.034, 0.038, 0.014, 0.0], [0.014, 0.027, 0.045, 0.029], [0.022, 0.018, 0.008, 0.055]]:
		var piece := MountainDressing._cone(ring[0], ring[1], ring[2])
		parts.append([piece, Transform3D(Basis(), Vector3.UP * (ring[3] - 0.028)), Color.WHITE])
	var ball := SphereMesh.new()
	ball.radius = 0.019
	ball.height = 0.038
	ball.radial_segments = 14
	ball.rings = 7
	parts.append([ball, Transform3D(Basis(), Vector3.UP * 0.046), Color.WHITE])
	return BlockBatch.merge(parts)


## La espada del padre del Regente, sobre las dos manos de quien la entrega.
func _build_gift() -> void:
	_gift = Node3D.new()
	_world.add_child(_gift)
	for mesh: ArrayMesh in [Mannequin.blade_mesh(), Mannequin.hilt_mesh(), Mannequin.guard_mesh()]:
		var piece := MeshInstance3D.new()
		piece.mesh = mesh
		piece.material_override = Surface.material(true)
		_gift.add_child(piece)
