extends Node
## Opciones del jugador (Hito 9, paso 6b): volumen por canal, cámara, vibración, subtítulos, temblor, sangre y gráficos. Se guardan en
## user://settings.cfg (aparte de la partida: "Empezar de nuevo" no las toca), con una copia por si se rompe.
## Uso: Settings.value(&"music") · Settings.change(&"music", 1) · Settings.changed

signal changed(key: StringName)

## Cada opción: nombre en pantalla, valores posibles (se guarda el índice) y el de serie.
const VOLUME: Array[String] = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10"]
const OPTIONS: Dictionary[StringName, Dictionary] = {
	&"music": {"name": "Música", "values": VOLUME, "default": 10},
	&"voice": {"name": "Voces", "values": VOLUME, "default": 10},
	&"sfx": {"name": "Efectos", "values": VOLUME, "default": 10},
	&"ambient": {"name": "Ambiente", "values": VOLUME, "default": 10},
	&"camera": {"name": "Velocidad de la cámara", "values": ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10"], "default": 4},
	&"invert": {"name": "Cámara vertical", "values": ["Normal", "Invertida"], "default": 0},
	&"vibration": {"name": "Vibración del mando", "values": ["No", "Sí"], "default": 1},
	&"subtitles": {"name": "Subtítulos", "values": ["No", "Normales", "Grandes"], "default": 1},
	&"subtitle_box": {"name": "Fondo de los subtítulos", "values": ["No", "Sí"], "default": 0},
	&"shake": {"name": "Temblor de la cámara", "values": ["No", "Suave", "Normal"], "default": 2},
	&"blood": {"name": "Sangre", "values": ["No", "Sí"], "default": 1},
	&"graphics": {"name": "Gráficos", "values": ["Bajos", "Medios", "Altos"], "default": 1},
	&"fullscreen": {"name": "Pantalla completa", "values": ["No", "Sí"], "default": 0},
}
const BUSES: Dictionary[StringName, StringName] = {
	&"music": AudioMix.MUSIC, &"voice": AudioMix.VOICE, &"sfx": AudioMix.SFX, &"ambient": AudioMix.AMBIENT,
}
## Gráficos, de bajos a altos: escala de resolución 3D, tamaño de las sombras del sol, suavizado de bordes y
## sombra suave en las esquinas (SSAO). "Medios" es como se ha visto siempre el juego.
const GRAPHICS: Array[Dictionary] = [
	{"scale": 0.7, "shadows": 1024, "msaa": Viewport.MSAA_DISABLED, "ssao": false},
	{"scale": 1.0, "shadows": 2048, "msaa": Viewport.MSAA_DISABLED, "ssao": false},
	{"scale": 1.0, "shadows": 4096, "msaa": Viewport.MSAA_2X, "ssao": true},
]
const SECTION: String = "opciones"
const BIG_SUBTITLES: float = 1.35

var path: String = "user://settings.cfg"
## Las pruebas no leen ni pisan las opciones reales del jugador; la prueba de las opciones lo activa.
var force_active: bool = false
var _values: Dictionary[StringName, int] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)
	load_file()


func value(key: StringName) -> int:
	return _values.get(key, OPTIONS[key]["default"])


func text(key: StringName) -> String:
	return OPTIONS[key]["values"][value(key)]


## Sube o baja una opción (sin pasarse de sus extremos), la aplica y la guarda.
func change(key: StringName, step: int) -> void:
	set_value(key, value(key) + step)


func set_value(key: StringName, index: int) -> void:
	var wanted: int = clampi(index, 0, OPTIONS[key]["values"].size() - 1)
	if wanted == value(key):
		return
	_values[key] = wanted
	_apply(key)
	save_file()
	changed.emit(key)


## Todo como viene de serie.
func reset() -> void:
	for key in OPTIONS:
		set_value(key, OPTIONS[key]["default"])


# --- Guardar y leer ---------------------------------------------------------------------------

func backup_path() -> String:
	return path + ".bak"


func active() -> bool:
	if force_active:
		return true
	for argument in OS.get_cmdline_args():
		if argument.contains("tests/"):
			return false
	return true


func save_file() -> void:
	if not active():
		return
	var file := ConfigFile.new()
	for key in OPTIONS:
		file.set_value(SECTION, key, value(key))
	# La versión anterior, si se puede leer, queda de copia.
	if _read(path) != null:
		DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(backup_path()))
	if file.save(path) != OK:
		push_warning("No se pudieron guardar las opciones en %s" % path)


## Lee las opciones (o la copia, si el archivo está roto) y las aplica. Lo que falte o no valga, de serie.
func load_file() -> void:
	_values.clear()
	if active():
		var file: ConfigFile = _read(path)
		if file == null:
			file = _read(backup_path())
		if file:
			for key in OPTIONS:
				if not file.has_section_key(SECTION, key):
					continue  # Opción nueva: el archivo es de una versión anterior.
				var saved: Variant = file.get_value(SECTION, key)
				if saved is int and saved >= 0 and saved < OPTIONS[key]["values"].size():
					_values[key] = saved
	for key in OPTIONS:
		_apply(key)


func _read(from: String) -> ConfigFile:
	if not FileAccess.file_exists(from):
		return null
	var file := ConfigFile.new()
	if file.load(from) != OK or not file.has_section(SECTION):
		return null
	return file


# --- Aplicar ----------------------------------------------------------------------------------

func _apply(key: StringName) -> void:
	match key:
		&"music", &"voice", &"sfx", &"ambient":
			AudioMix.set_user_level(BUSES[key], value(key) / 10.0)
		&"blood":
			CombatFX.blood_level = value(key)
		&"graphics":
			_apply_graphics()
		&"fullscreen":
			_apply_window()


## Cuánto gira la cámara respecto a lo normal (nivel 5 = ×1; de ×0,35 a ×2,1).
func camera_speed() -> float:
	return pow((value(&"camera") + 4.0) / 8.0, 1.5)


func subtitles_on() -> bool:
	return value(&"subtitles") > 0


## Cuánto tiembla la cámara con los golpes (la vibración del mando va aparte).
func shake_scale() -> float:
	return [0.0, 0.4, 1.0][value(&"shake")]


## Prepara un subtítulo (ya con su texto) según las opciones: tamaño de letra y, si se quiere, un fondo oscuro que
## se ajusta a la frase. `half` = medio ancho máximo; el rótulo va anclado al centro.
func style_subtitle(label: Label, base: int, half: float = 700.0) -> void:
	var font_size: int = subtitle_size(base)
	label.add_theme_font_size_override("font_size", font_size)
	if value(&"subtitle_box") == 0:
		label.remove_theme_stylebox_override("normal")
	else:
		var box := StyleBoxFlat.new()
		box.bg_color = Color(0.0, 0.0, 0.0, 0.72)
		box.set_corner_radius_all(6)
		box.content_margin_left = 22.0
		box.content_margin_right = 22.0
		box.content_margin_top = 8.0
		box.content_margin_bottom = 8.0
		label.add_theme_stylebox_override("normal", box)
		var long: float = label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		half = minf(half, long * 0.5 + 30.0)
	label.offset_left = -half
	label.offset_right = half


## Tamaño de letra de un subtítulo, según la opción.
func subtitle_size(base: int) -> int:
	return int(base * BIG_SUBTITLES) if value(&"subtitles") == 2 else base


func _apply_graphics() -> void:
	var quality: Dictionary = GRAPHICS[value(&"graphics")]
	get_tree().root.scaling_3d_scale = quality["scale"]
	get_tree().root.msaa_3d = quality["msaa"]
	RenderingServer.directional_shadow_atlas_set_size(quality["shadows"], true)
	for node in get_tree().root.find_children("*", "WorldEnvironment", true, false):
		_apply_environment(node as WorldEnvironment)


## Cada nivel trae su ambiente: al cargarse, recibe la calidad elegida.
func _on_node_added(node: Node) -> void:
	if node is WorldEnvironment:
		_apply_environment.call_deferred(node)


func _apply_environment(world: WorldEnvironment) -> void:
	if is_instance_valid(world) and world.environment:
		world.environment.ssao_enabled = GRAPHICS[value(&"graphics")]["ssao"]


func _apply_window() -> void:
	if DisplayServer.get_name() == "headless" or not active():
		return
	var full: bool = value(&"fullscreen") == 1
	var is_full: bool = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	if full != is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
