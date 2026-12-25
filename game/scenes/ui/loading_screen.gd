class_name LoadingScreen
extends CanvasLayer
## Pantalla de «Cargando…» al cambiar de nivel (continuar, partida nueva, volver a empezar y viajar entre actos).
## Construir un nivel deja el juego quieto unos segundos: sin avisar, parece que se ha colgado.
## Uso: Camps.loading.open(ruta_del_nivel)

## Por encima del prólogo (70); solo el panel F3 queda delante.
const LAYER: int = 90
const FADE: float = 0.4

## Mientras carga no se atiende a nada más (pulsar dos veces no carga dos veces).
var busy: bool = false
var _root: ColorRect
var _place: Label
var _tween: Tween


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func open(path: String) -> void:
	if busy:
		return
	busy = true
	if _tween:
		_tween.kill()
	_place.text = GameInfo.level_title(path)
	_root.modulate.a = 1.0
	visible = true
	# Lo de antes se queda quieto (que nadie ataque ni guarde), y el cartel se dibuja antes de ponerse a cargar.
	var tree: SceneTree = get_tree()
	tree.paused = true
	for i in 3:
		await tree.process_frame
	tree.paused = false
	var error: Error = tree.change_scene_to_file(path)
	if error == OK:
		await tree.scene_changed
		for i in 3:  # Los primeros fotogramas del nivel van a tirones: que no se vean.
			await tree.process_frame
	else:
		push_error("No se pudo cargar el nivel %s (error %d)" % [path, error])
	busy = false
	_tween = create_tween()
	_tween.tween_property(_root, "modulate:a", 0.0, FADE)
	_tween.tween_callback(hide)


func _build() -> void:
	_root = ColorRect.new()
	_root.color = MainMenu.BG_COLOR
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	center.add_child(column)
	_place = _label("", 56, MainMenu.TITLE_COLOR)
	column.add_child(_place)
	column.add_child(_label("Cargando…", 34, MainMenu.TEXT_COLOR))
	column.add_child(_label("Tarda unos segundos", 22, MainMenu.DIM_COLOR))


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label
