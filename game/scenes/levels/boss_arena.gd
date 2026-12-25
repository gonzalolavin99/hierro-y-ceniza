class_name BossArena
extends Node3D
## Base común de los duelos con jefes (Varga y Bram): la zona que los empieza, la barra de abajo, la música de
## dos fases, los valores de cada fase, y lo que pasa al vencerlos (queda guardado en Story, recompensas,
## narración). Cada jefe añade lo suyo en su propia escena (rastrillo, escena previa, puertas…).
## Quien solo quiere saber si hay un duelo (Frank, el ambiente, los campamentos) usa el grupo "arenas".

signal fight_started
signal boss_defeated

const MUSIC_DB: float = -9.0
const SILENT_DB: float = -50.0
## Segundos entre la caída del jefe y la frase del anciano.
const AFTER_DELAY: float = 3.0

## El jefe (null si ya se le venció).
var boss: Enemy
var _bar: BossBar
var _active: bool = false
## Valores de la fase 1 (los de la escena del jefe), para volver a ellos al reiniciar.
var _phase_1: Dictionary = {}
var _music: Array[AudioStreamPlayer] = []
var _music_tween: Tween


func _enter_tree() -> void:
	add_to_group("arenas")


## ¿Hay duelo ahora?
func is_active() -> bool:
	return _active


## Kael murió o descansó: cada duelo vuelve a su principio.
func reset_arena() -> void:
	_active = false
	_bar.hide_boss()
	_stop_music(1.5)


# --- Montaje (lo llama cada arena en su _ready) ----------------------------------------------

func _build_trigger(trigger_name: String, size: Vector3, at: Vector3) -> Area3D:
	var trigger := Area3D.new()
	trigger.name = trigger_name
	trigger.collision_layer = 0
	trigger.collision_mask = 2  # Jugador.
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = at
	trigger.add_child(shape)
	add_child(trigger)
	return trigger


func _build_bar() -> void:
	_bar = BossBar.new()
	add_child(_bar)


## Apunta los valores de fase 1 de lo que cambia en `next` (la fase 2).
func _remember_phase_1(next: Dictionary) -> void:
	_phase_1 = {}
	for key: String in next:
		_phase_1[key] = _phase_value(key)


# --- Fases -----------------------------------------------------------------------------------

func _phase_value(key: String) -> Variant:
	return boss.posture.regen_rate if key == "posture_regen" else boss.get(key)


## Cambia los valores del jefe ("posture_regen" es la recuperación de su postura; el resto, propiedades de Enemy).
func _apply_phase(values: Dictionary) -> void:
	for key: String in values:
		var value: Variant = values[key]
		if key == "posture_regen":
			boss.posture.regen_rate = value
			continue
		if value is Array:
			var typed: Array[StringName] = []
			typed.assign(value)
			value = typed
		boss.set(key, value)
	boss.mind.configure(boss.moveset, boss.danger_moveset, boss.danger_ratio)


# --- Victoria --------------------------------------------------------------------------------

## El jefe cae: marca de la historia, objeto y técnica, barra y música fuera, frase del anciano y guardado.
func _win(flag: StringName, key_item: StringName, art: StringName, after: StringName) -> void:
	_active = false
	Story.mark_heard(flag)
	var player := get_tree().get_first_node_in_group("player") as Player
	var later: bool = flag in AfterScene.BOSSES  # Con escena después, el aviso espera a que acabe.
	var fresh: bool = _reward(player, key_item, art, -1.0 if later else 1.5)
	var notice: Callable = RewardNotice.show_reward.bind(self, key_item, art, 0.6) if later and fresh else Callable()
	_bar.hide_boss(2.5)
	_stop_music(3.5)
	get_tree().create_timer(AFTER_DELAY, false).timeout.connect(_tell_after.bind(flag, after, notice))
	# Al final del fotograma: la experiencia del jefe se suma justo después de avisar de que ha muerto.
	SaveGame.save.call_deferred(player)
	boss_defeated.emit()


## La calma de después: su escena (AfterScene) o, si no puede salir, solo la frase del anciano.
func _tell_after(flag: StringName, after: StringName, notice: Callable) -> void:
	if AfterScene.can_play(get_tree(), flag) and not Story.heard(StoryMarks.after(flag)):
		Story.mark_heard(StoryMarks.after(flag))
		var scene := AfterScene.new()
		scene.setup(self, get_tree().get_first_node_in_group("player") as Player, flag, after)
		if notice.is_valid():
			scene.finished.connect(notice)
		add_child(scene)
		return
	if notice.is_valid():
		notice.call()
	if after != &"":
		Story.narrate(after)


## Da el objeto y la técnica (si aún no los tiene) y lo anuncia en pantalla a los `delay` segundos (menos de 0: ya se
## anunciará). Devuelve si había algo que dar.
func _reward(player: Player, key_item: StringName, art: StringName, delay: float) -> bool:
	if player == null or (key_item in player.key_items and (art == &"" or art in player.arts.unlocked)):
		return false
	if not key_item in player.key_items:
		player.key_items.append(key_item)
	if art != &"":  # Ilse no enseña nada: deja una prueba.
		player.arts.unlock(art)
	if delay >= 0.0:
		RewardNotice.show_reward(self, key_item, art, delay)
	return true


# --- Música ----------------------------------------------------------------------------------

## Pista de música que suena ahora (0 = fase 1, 1 = fase 2, -1 = ninguna).
func music_track() -> int:
	for i in _music.size():
		if _music[i].playing and _music[i].volume_db > SILENT_DB + 1.0:
			return i
	return -1


## Una pista por fase (tools/gen_music.py): mismo ritmo y duración, para pasar de una a otra sin corte.
func _build_music(paths: Array[String]) -> void:
	for path in paths:
		var player := AudioStreamPlayer.new()
		player.bus = AudioMix.MUSIC
		if ResourceLoader.exists(path):
			var stream := (load(path) as AudioStreamWAV).duplicate() as AudioStreamWAV
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_begin = 0
			stream.loop_end = int(stream.get_length() * stream.mix_rate)
			player.stream = stream
		player.volume_db = SILENT_DB
		add_child(player)
		_music.append(player)


## Pasa a la pista `index` en `seconds` (si ya sonaba otra, sigue en el mismo punto del compás).
func _play_music(index: int, seconds: float) -> void:
	var from: float = 0.0
	for player in _music:
		if player.playing:
			from = player.get_playback_position()
	var target: AudioStreamPlayer = _music[index]
	if target.stream == null:
		return
	if not target.playing:
		target.play(from)
	if _music_tween:
		_music_tween.kill()
	_music_tween = create_tween().set_parallel()
	for i in _music.size():
		_music_tween.tween_property(_music[i], "volume_db", MUSIC_DB if i == index else SILENT_DB, seconds)


func _stop_music(seconds: float) -> void:
	if _music_tween:
		_music_tween.kill()
	_music_tween = create_tween().set_parallel()
	for player in _music:
		_music_tween.tween_property(player, "volume_db", SILENT_DB, seconds)
	_music_tween.chain().tween_callback(func() -> void:
		for player in _music:
			player.stop())
