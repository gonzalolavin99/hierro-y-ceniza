class_name ChoiceBox
extends VBoxContainer
## Elegir una respuesta en una escena: opciones una debajo de otra, con las flechas (o el stick) y A. Sin tiempo y sin
## decir cuál es "la buena". Uso: `var i: int = await box.ask(["Sí.", "No."])` (−1 si la escena se cierra antes).

var index: int = 0
var _options: Array = []
var _labels: Array[Label] = []
var _asking: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	offset_left = -360.0
	offset_right = 360.0
	offset_top = -210.0
	offset_bottom = -90.0
	add_theme_constant_override("separation", 10)
	visible = false


func ask(options: Array) -> int:
	_options = options
	index = 0
	for label in _labels:
		label.queue_free()
	_labels.clear()
	for i in options.size():
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 30)
		label.add_theme_color_override("font_color", Color(0.96, 0.92, 0.82))
		label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03))
		label.add_theme_constant_override("outline_size", 8)
		add_child(label)
		_labels.append(label)
	_refresh()
	_asking = true
	visible = true
	await get_tree().process_frame  # La pulsación que cerró la frase anterior no elige.
	while _asking and is_inside_tree():
		await get_tree().process_frame
	visible = false
	return index


## Elige la opción `i` (también la usan las pruebas). −1 = cerrar sin elegir.
func choose(i: int) -> void:
	index = clampi(i, -1, _options.size() - 1)
	_asking = false


func is_asking() -> bool:
	return _asking


func _process(_delta: float) -> void:
	if not _asking:
		return
	if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("ui_left"):
		index = posmod(index - 1, _options.size())
		_refresh()
	elif Input.is_action_just_pressed("ui_down") or Input.is_action_just_pressed("ui_right"):
		index = posmod(index + 1, _options.size())
		_refresh()
	elif Input.is_action_just_pressed("ui_accept"):
		_asking = false


func _refresh() -> void:
	for i in _labels.size():
		_labels[i].text = ("▶  " if i == index else "    ") + String(_options[i])
		_labels[i].modulate = Color.WHITE if i == index else Color(1.0, 1.0, 1.0, 0.5)
