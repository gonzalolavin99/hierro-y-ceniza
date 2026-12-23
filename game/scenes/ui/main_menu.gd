class_name MainMenu
extends Control
## Menú principal (Hito 9, paso 6a: lo mínimo para dar el `.exe` a probar). Título, versión y:
## Continuar (si hay partida guardada) · Partida nueva (si ya hay una, pide confirmación: se borra) · Opciones (Settings) · Salir.
## Con mando (cruceta/stick y A) o teclado (flechas e Intro). Se construye en código.

const BG_COLOR := Color("1c1e21")
const TITLE_COLOR := Color(0.95, 0.82, 0.6)
const TEXT_COLOR := Color(0.92, 0.88, 0.8)
const DIM_COLOR := Color(0.6, 0.55, 0.5)

## Para las pruebas: no cambiar de escena ni cerrar el juego al elegir (se mira `chosen`).
var dry_run: bool = false
## Lo último que se eligió: &"continue", &"new", &"quit".
var chosen: StringName = &""

var _buttons: Dictionary[StringName, Button] = {}
var _main: VBoxContainer
var _confirm: VBoxContainer
var _options_page: VBoxContainer
var _options: OptionsList
var _music: AudioStreamPlayer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	get_tree().paused = false
	_build()
	_show_main()


func has_save() -> bool:
	return FileAccess.file_exists(SaveGame.path) or FileAccess.file_exists(SaveGame.backup_path())


func press(id: StringName) -> void:
	match id:
		&"continue":
			_start(false)
		&"new":
			if has_save():
				_main.visible = false
				_confirm.visible = true
				_buttons[&"no"].grab_focus()
			else:
				_start(true)
		&"yes":
			SaveGame.erase()
			_start(true)
		&"no":
			_show_main()
		&"options":
			_main.visible = false
			_options_page.visible = true
			_options.focus_first()
		&"options_back":
			_show_main()
			_buttons[&"options"].grab_focus()
		&"quit":
			chosen = &"quit"
			if not dry_run:
				get_tree().quit()


func _start(new_game: bool) -> void:
	chosen = &"new" if new_game else &"continue"
	if dry_run:
		return
	Camps.fade_to(1.0, 0.0)
	get_tree().change_scene_to_file(GameInfo.GAME_SCENE)
	Camps.fade_to(0.0, 0.8)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _options_page.visible:
		get_viewport().set_input_as_handled()
		press(&"options_back")
	elif _confirm.visible:
		get_viewport().set_input_as_handled()
		_show_main()


func _show_main() -> void:
	_confirm.visible = false
	_options_page.visible = false
	_main.visible = true
	_buttons[&"continue"].visible = has_save()
	(_buttons[&"continue"] if has_save() else _buttons[&"new"]).grab_focus()


# --- Construcción --------------------------------------------------------------------

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = BG_COLOR
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	# Un resplandor cálido abajo: la fogata del narrador.
	var glow := ColorRect.new()
	glow.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	glow.offset_top = -380.0
	var gradient := Gradient.new()
	gradient.set_color(0, Color(StylePalette.EMBER, 0.0))
	gradient.set_color(1, Color(StylePalette.EMBER, 0.16))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	var glow_rect := TextureRect.new()
	glow_rect.texture = tex
	glow_rect.stretch_mode = TextureRect.STRETCH_SCALE
	glow_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	glow.color = Color(0, 0, 0, 0)
	glow.add_child(glow_rect)
	add_child(glow)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	center.add_child(column)
	column.add_child(_label(GameInfo.TITLE, 84, TITLE_COLOR))
	column.add_child(_label("Una leyenda del Paso de Hierro", 26, DIM_COLOR))
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 40)
	column.add_child(gap)

	_main = VBoxContainer.new()
	_main.add_theme_constant_override("separation", 10)
	column.add_child(_main)
	for entry in [[&"continue", "Continuar"], [&"new", "Partida nueva"], [&"options", "Opciones"], [&"quit", "Salir"]]:
		_main.add_child(_button(entry[0], entry[1]))

	_confirm = VBoxContainer.new()
	_confirm.add_theme_constant_override("separation", 10)
	column.add_child(_confirm)
	var warning := _label("Ya hay una partida guardada.\nSi empiezas una nueva, se borrará. No se puede deshacer.", 24, TEXT_COLOR)
	_confirm.add_child(warning)
	_confirm.add_child(_button(&"no", "No, volver"))
	_confirm.add_child(_button(&"yes", "Sí, borrar y empezar de nuevo"))

	_options_page = VBoxContainer.new()
	_options_page.add_theme_constant_override("separation", 10)
	column.add_child(_options_page)
	_options = OptionsList.new()
	_options.setup(_option_row)
	_options_page.add_child(_options)
	_options_page.add_child(_button(&"options_back", "Volver"))

	var hint := _label("A / Intro: elegir", 20, DIM_COLOR)
	hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	hint.offset_top = -70.0
	hint.offset_bottom = -40.0
	add_child(hint)
	var version := _label("Versión %s" % GameInfo.VERSION, 18, DIM_COLOR)
	version.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	version.offset_left = -300.0
	version.offset_top = -50.0
	version.offset_right = -30.0
	version.offset_bottom = -20.0
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(version)

	_music = AudioStreamPlayer.new()
	_music.bus = AudioMix.MUSIC
	_music.stream = Ambience._loop("res://assets/audio/music/pass_explore.wav")
	_music.volume_db = -14.0
	_music.autoplay = true
	add_child(_music)


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


## Fila de la lista de opciones: como un botón del menú, pero no es una opción de `press`.
func _option_row() -> Button:
	var row := _button(&"", "")
	_buttons.erase(&"")
	row.custom_minimum_size = Vector2(620, 46)
	row.add_theme_font_size_override("font_size", 26)
	return row


func _button(id: StringName, text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.flat = true
	button.custom_minimum_size = Vector2(460, 54)
	button.add_theme_font_size_override("font_size", 30)
	button.add_theme_color_override("font_color", DIM_COLOR)
	button.add_theme_color_override("font_focus_color", TITLE_COLOR)
	button.add_theme_color_override("font_hover_color", TITLE_COLOR)
	if id != &"":
		button.pressed.connect(press.bind(id))
	button.mouse_entered.connect(button.grab_focus)
	_buttons[id] = button
	return button
