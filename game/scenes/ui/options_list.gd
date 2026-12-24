class_name OptionsList
extends VBoxContainer
## Lista de opciones (Settings), la misma en la pausa y en el menú principal: arriba y abajo eligen; izquierda y
## derecha cambian el valor; A / Intro pasa al siguiente (y del último vuelve al primero).

var _rows: Dictionary[StringName, Button] = {}


## `make_button` crea cada fila con el aspecto del menú que la usa.
func setup(make_button: Callable) -> void:
	add_theme_constant_override("separation", 4)
	for key: StringName in Settings.OPTIONS:
		var row: Button = make_button.call()
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.pressed.connect(_next.bind(key))
		row.gui_input.connect(_on_row_input.bind(key))
		var label := Label.new()
		label.name = "Value"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
		label.offset_left = -250.0
		label.offset_right = -10.0
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override("font_size", 25)
		label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.6))
		row.add_child(label)
		add_child(row)
		_rows[key] = row
	refresh()
	Settings.changed.connect(func(_key: StringName) -> void: refresh())


func focus_first() -> void:
	(_rows.values()[0] as Button).grab_focus()


func focused_row() -> StringName:
	for key in _rows:
		if _rows[key].has_focus():
			return key
	return &""


func last_row() -> Button:
	return _rows.values()[-1]


func refresh() -> void:
	for key in _rows:
		_rows[key].text = Settings.OPTIONS[key]["name"]
		var index: int = Settings.value(key)
		var last: int = Settings.OPTIONS[key]["values"].size() - 1
		(_rows[key].get_node("Value") as Label).text = "%s  %s  %s" % ["◀" if index > 0 else "   ", Settings.text(key), "▶" if index < last else "   "]


func _next(key: StringName) -> void:
	var count: int = Settings.OPTIONS[key]["values"].size()
	Settings.set_value(key, (Settings.value(key) + 1) % count)
	_sample(key)


func _on_row_input(event: InputEvent, key: StringName) -> void:
	var step: int = 0
	if event.is_action_pressed("ui_left", true):
		step = -1
	elif event.is_action_pressed("ui_right", true):
		step = 1
	if step == 0:
		return
	_rows[key].accept_event()
	Settings.change(key, step)
	_sample(key)


## Al mover el volumen de los efectos, suena uno para oír cómo queda; al poner la vibración, vibra.
func _sample(key: StringName) -> void:
	if key == &"vibration":
		InputSetup.rumble(0.5, 0.5, 0.2)
	var camera: Camera3D = get_viewport().get_camera_3d()
	if key == &"sfx" and camera:
		Sfx.play(&"deflect", camera.global_position)
