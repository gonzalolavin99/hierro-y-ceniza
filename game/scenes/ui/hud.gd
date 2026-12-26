extends CanvasLayer
## HUD al estilo Sekiro:
## - Jugador: vida abajo a la izquierda, postura en el centro inferior.
## - Enemigo (fijado o con el que peleas): vida y postura sobre su cabeza.
## - Punto de fijación y marca roja de golpe mortal.
## Las barras de postura crecen desde el centro y se ocultan vacías.

const POSTURE_COLORS: Array[Color] = [Color(1.0, 0.85, 0.35), Color(1.0, 0.55, 0.15), Color(0.95, 0.2, 0.1)]
## Medio ancho del subtítulo: lo justo para no pisar los avisos de abajo a la izquierda.
const SUBTITLE_HALF: float = 580.0

@onready var _health_fill: ColorRect = $HealthBar/Fill
@onready var _posture_bar: Control = $PostureBar
@onready var _posture_fill: ColorRect = $PostureBar/Fill
@onready var _enemy_panel: Control = $EnemyPanel
@onready var _enemy_name: Label = $EnemyPanel/Name
@onready var _enemy_health_fill: ColorRect = $EnemyPanel/Health/Fill
@onready var _enemy_posture: Control = $EnemyPanel/Posture
@onready var _enemy_posture_fill: ColorRect = $EnemyPanel/Posture/Fill
@onready var _lock_dot: Control = $LockDot
@onready var _deathblow_mark: Control = $DeathblowMark

var _player: Player
var _tool_label: Label
var _bandage_label: Label
var _xp_label: Label
var _xp_gain: Label
var _xp_tween: Tween
var _art_label: Label
var _subtitle_label: Label
var _subtitle_line: String = ""
var _frank_label: Label
var _subtitle_tween: Tween
## Avisos que solo salen las primeras veces (ataques rojos, golpe mortal, curarse).
var hints: TutorialHints
## Enemigo desprevenido que se puede rematar por la espalda ahora mismo (para avisar una vez por ocasión).
var _stealth_target: Enemy


func _ready() -> void:
	add_to_group("hud")
	_build_subtitle()
	Voice.subtitle.connect(_on_subtitle)
	await get_tree().process_frame
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player == null:
		return
	_player.health.changed.connect(_on_health_changed)
	_player.posture.changed.connect(_on_posture_changed)
	_on_health_changed(_player.health.current, _player.health.max_health)
	_on_posture_changed(0.0, _player.posture.max_posture)
	_build_tool_label()
	_player.tools.changed.connect(_on_tools_changed)
	_on_tools_changed()
	_player.bandages_changed.connect(_on_bandages_changed)
	_on_bandages_changed(_player.bandages)
	_build_xp_label()
	_player.xp_changed.connect(_on_xp_changed)
	_on_xp_changed(_player.xp, 0)
	_player.arts.changed.connect(_on_arts_changed)
	_on_arts_changed()
	InputSetup.device_changed.connect(_on_device_changed)
	hints = TutorialHints.new()
	hints.name = "TutorialHints"
	add_child(hints)
	hints.setup(_player)


## Mando ↔ teclado: los nombres de los botones del HUD cambian.
func _on_device_changed(_pad: bool) -> void:
	_on_bandages_changed(_player.bandages)
	_on_arts_changed()
	_on_tools_changed()


func _process(_delta: float) -> void:
	if _player == null:
		return
	_update_frank_label()
	var camera: Camera3D = get_viewport().get_camera_3d()
	var enemy: Enemy = _player.engaged_enemy
	if enemy and (enemy.is_dead() or _player.global_position.distance_to(enemy.global_position) > 20.0):
		enemy = null

	# Los jefes tienen su barra grande (BossBar); sin panel flotante.
	_enemy_panel.visible = enemy != null and not enemy.boss and not camera.is_position_behind(enemy.lock_point())
	if _enemy_panel.visible:
		var head: Vector2 = camera.unproject_position(enemy.lock_point() + Vector3.UP * 1.0)
		_enemy_panel.position = head - Vector2(_enemy_panel.size.x * 0.5, _enemy_panel.size.y)
		_enemy_name.text = enemy.display_name
		_enemy_health_fill.anchor_right = enemy.health.ratio()
		_set_posture_fill(_enemy_posture, _enemy_posture_fill, enemy.posture.ratio())

	var locked: Enemy = _player.lock_target
	_lock_dot.visible = locked != null and not camera.is_position_behind(locked.lock_point())
	if _lock_dot.visible:
		_lock_dot.position = camera.unproject_position(locked.lock_point()) - _lock_dot.size * 0.5

	var exposed: Enemy = _find_exposed_enemy()
	_deathblow_mark.visible = exposed != null
	if exposed:
		_deathblow_mark.position = camera.unproject_position(exposed.lock_point()) - _deathblow_mark.size * 0.5
		_lock_dot.visible = false


## Subtítulos de las frases habladas (voces en inglés, subtítulos en español), abajo al centro.
func _build_subtitle() -> void:
	_subtitle_label = Label.new()
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.add_theme_font_size_override("font_size", 30)
	_subtitle_label.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88))
	_subtitle_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	_subtitle_label.add_theme_constant_override("outline_size", 8)
	_subtitle_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_subtitle_label.offset_left = -SUBTITLE_HALF
	_subtitle_label.offset_right = SUBTITLE_HALF
	_subtitle_label.offset_top = -190.0
	_subtitle_label.offset_bottom = -130.0
	_subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_subtitle_label.grow_vertical = Control.GROW_DIRECTION_BEGIN  # Si son dos renglones, crece hacia arriba.
	_subtitle_label.modulate.a = 0.0
	add_child(_subtitle_label)


func _on_subtitle(text: String, speaker_name: String, seconds: float) -> void:
	_subtitle_line = text
	_subtitle_label.text = "%s:  %s" % [speaker_name, text] if speaker_name != "" else text
	Settings.style_subtitle(_subtitle_label, 30, SUBTITLE_HALF)
	if _subtitle_tween:
		_subtitle_tween.kill()
	_subtitle_label.modulate.a = 1.0
	_subtitle_tween = create_tween()
	_subtitle_tween.tween_interval(seconds)
	_subtitle_tween.tween_property(_subtitle_label, "modulate:a", 0.0, 0.4)
	_subtitle_tween.tween_callback(func() -> void: _subtitle_line = "")


## Quita el subtítulo al momento (al terminar una escena).
func clear_subtitle() -> void:
	if _subtitle_tween:
		_subtitle_tween.kill()
	_subtitle_label.modulate.a = 0.0
	_subtitle_line = ""


## Texto del subtítulo visible ahora (vacío si no hay ninguno).
func subtitle_text() -> String:
	return _subtitle_line


## Arma secundaria equipada y usos restantes, encima de la barra de vida (y la técnica, encima).
func _build_tool_label() -> void:
	_tool_label = Label.new()
	_tool_label.add_theme_font_size_override("font_size", 22)
	_tool_label.add_theme_color_override("font_color", Color(0.92, 0.88, 0.8))
	_tool_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.8))
	_tool_label.add_theme_constant_override("outline_size", 6)
	add_child(_tool_label)
	var health_bar: Control = $HealthBar
	_tool_label.position = health_bar.position + Vector2(0.0, -40.0)
	# Técnica equipada, justo encima del arma secundaria.
	_art_label = _tool_label.duplicate() as Label
	add_child(_art_label)
	_art_label.position = _tool_label.position + Vector2(0.0, -32.0)
	# Vendajes, encima de la técnica.
	_bandage_label = _tool_label.duplicate() as Label
	add_child(_bandage_label)
	_bandage_label.position = _art_label.position + Vector2(0.0, -32.0)
	# Fruta de Frank (solo si va con Kael), encima de los vendajes.
	_frank_label = _tool_label.duplicate() as Label
	add_child(_frank_label)
	_frank_label.position = _bandage_label.position + Vector2(0.0, -32.0)
	_frank_label.visible = false


## Experiencia, abajo a la derecha; al ganarla aparece "+N" encima un momento.
func _build_xp_label() -> void:
	_xp_label = _tool_label.duplicate() as Label
	add_child(_xp_label)
	_xp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_xp_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_xp_label.offset_left = -420.0
	_xp_label.offset_right = -48.0
	_xp_label.offset_top = -78.0
	_xp_label.offset_bottom = -46.0
	_xp_gain = _xp_label.duplicate() as Label
	add_child(_xp_gain)
	_xp_gain.offset_top -= 30.0
	_xp_gain.offset_bottom -= 30.0
	_xp_gain.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	_xp_gain.modulate.a = 0.0


func _on_xp_changed(total: int, delta: int) -> void:
	_xp_label.text = "Experiencia  %d" % total
	if delta > 0:
		_xp_gain.text = "+%d" % delta
		if _xp_tween:
			_xp_tween.kill()
		_xp_gain.modulate.a = 1.0
		_xp_tween = create_tween()
		_xp_tween.tween_interval(1.2)
		_xp_tween.tween_property(_xp_gain, "modulate:a", 0.0, 0.6)


## Texto de la experiencia en el HUD (para las pruebas).
func xp_text() -> String:
	return _xp_label.text if _xp_label else ""


func _on_bandages_changed(count: int) -> void:
	_bandage_label.text = "%s  Vendajes  ×%d" % [InputSetup.label(&"heal"), count]
	_bandage_label.modulate = Color(1, 1, 1, 1) if count > 0 else Color(1, 0.45, 0.4, 0.8)


## Texto de los vendajes en el HUD (para las pruebas).
func bandage_text() -> String:
	return _bandage_label.text if _bandage_label else ""


func _on_arts_changed() -> void:
	_art_label.text = "%s  %s" % [InputSetup.label(&"art"), _player.arts.display_name()]


func _on_tools_changed() -> void:
	var tools: PlayerTools = _player.tools
	var left: int = tools.ammo[tools.current]
	_tool_label.text = "%s  %s  ×%d" % [InputSetup.label(&"item"), tools.display_name(), left]
	_tool_label.modulate = Color(1, 1, 1, 1) if left > 0 else Color(1, 0.45, 0.4, 0.8)


## Enemigo al que se le puede dar ya un golpe mortal: con la postura rota, o desprevenido con Kael a su espalda
## y a distancia (aviso del jugador: por la espalda no se sabía desde dónde se le podía matar de un golpe).
func _find_exposed_enemy() -> Enemy:
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if enemy == null:
			continue
		if enemy.can_be_deathblowed() and _player.global_position.distance_to(enemy.global_position) < 6.0:
			return enemy
		if enemy.can_be_stealth_killed(_player):
			if hints and enemy != _stealth_target:
				hints.show_hint(&"stealth")  # Una vez por cada ocasión, no en cada fotograma.
			_stealth_target = enemy
			return enemy
	_stealth_target = null
	return null


func _on_health_changed(current: float, maximum: float) -> void:
	_health_fill.anchor_right = current / maximum


func _on_posture_changed(current: float, maximum: float) -> void:
	_set_posture_fill(_posture_bar, _posture_fill, current / maximum)


func _set_posture_fill(bar: Control, fill: ColorRect, ratio: float) -> void:
	bar.visible = ratio > 0.001
	# Crece desde el centro: 0.5 ± ratio/2
	fill.anchor_left = 0.5 - ratio * 0.5
	fill.anchor_right = 0.5 + ratio * 0.5
	var color_index: int = 0 if ratio < 0.5 else (1 if ratio < 0.8 else 2)
	fill.color = POSTURE_COLORS[color_index]


## "↓ Fruta de Frank" (lista) o con los segundos que faltan; oculto si Frank no va con Kael.
func _update_frank_label() -> void:
	if _frank_label == null:
		return
	var thrower: FrankThrow = _player.frank.thrower if _player.frank else null
	_frank_label.visible = thrower != null and thrower.is_available()
	if not _frank_label.visible:
		return
	if thrower.cooldown_left > 0.0:
		_frank_label.text = "↓  Fruta de Frank  (%d s)" % ceili(thrower.cooldown_left)
		_frank_label.modulate = Color(1.0, 1.0, 1.0, 0.5)
	else:
		_frank_label.text = "↓  Fruta de Frank"
		_frank_label.modulate = Color.WHITE


func frank_text() -> String:
	return _frank_label.text if _frank_label and _frank_label.visible else ""
