class_name Credits
extends Control
## Los créditos: suben despacio sobre negro y vuelven al menú. Se pueden
## acelerar manteniendo A y saltar con B/Esc. No dicen que haya otro final (docs/20 §2).

const TITLE_COLOR := Color(0.95, 0.82, 0.6)
const TEXT_COLOR := Color(0.9, 0.86, 0.78)
const DIM_COLOR := Color(0.7, 0.65, 0.58)
## Lo que sube por segundo, en píxeles; con A mantenido, FAST veces más.
const SPEED: float = 50.0
const FAST: float = 5.0
## Título de bloque → sus líneas. Lo de fuera tiene que coincidir con CREDITOS.md.
const BLOCKS: Array = [
	["Un juego de", ["Gonzalo"]],
	["", ["Kael, el guerrero", "Lira, su hermana", "El Regente", "La capitana Varga", "Bram, el Carcelero", "Ilse, la Cazadora", "Tobías Orme, el Ingeniero", "El general Aren", "Dov, el que llevaba los carros", "El anciano y el niño"]],
	["y Frank", ["tití de rulos, y el único que nunca obedeció"]],
	["Hecho con", ["Godot Engine · godotengine.org · licencia MIT", "Animaciones de Mixamo · Adobe", "Voces generadas con Kokoro"]],
	["Música, sonidos y texturas", ["Originales, hechos para este juego"]],
	["", ["Ningún tití sufrió daño.", "A Frank le debemos unas uvas."]],
	["", ["Gracias por jugar."]],
]

## Para las pruebas: al terminar no cambia de escena.
var dry_run: bool = false
var done: bool = false

var _column: VBoxContainer
var _overlay_was_visible: bool = false
var _music: AudioStreamPlayer


func _ready() -> void:
	add_to_group("cutscene")  # Start no abre el menú de pausa.
	set_anchors_preset(Control.PRESET_FULL_RECT)
	get_tree().paused = false
	_overlay_was_visible = DebugOverlay.visible
	DebugOverlay.visible = false
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(black)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 10)
	_column.set_anchors_preset(Control.PRESET_TOP_WIDE)
	add_child(_column)
	_column.add_child(_label(GameInfo.TITLE, 72, TITLE_COLOR))
	for block: Array in BLOCKS:
		_gap(74.0)
		if block[0] != "":
			_column.add_child(_label(block[0], 22, DIM_COLOR))
		for line: String in block[1]:
			_column.add_child(_label(line, 30, TEXT_COLOR))
	_column.position.y = get_viewport_rect().size.y
	_music = AudioStreamPlayer.new()
	_music.bus = AudioMix.MUSIC
	_music.volume_db = -12.0
	var path: String = "res://assets/audio/music/credits.wav"
	if ResourceLoader.exists(path):
		_music.stream = load(path)
		_music.autoplay = true
	add_child(_music)


func _process(delta: float) -> void:
	if done:
		return
	var fast: bool = Input.is_action_pressed("ui_accept")
	_column.position.y -= SPEED * (FAST if fast else 1.0) * delta
	if _column.position.y + _column.size.y < 0.0:
		_leave()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_leave()


func _leave() -> void:
	if done:
		return
	done = true
	DebugOverlay.visible = _overlay_was_visible
	if not dry_run:
		get_tree().change_scene_to_file(GameInfo.MENU_SCENE)


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _gap(height: float) -> void:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0.0, height)
	_column.add_child(gap)
