class_name FrankChat
extends Node
## La gente le habla a Frank (docs/11 §12): cuando ya le ha dicho a Kael lo suyo y él se queda un momento más, se fija en el
## tití. Dos, tres o cuatro frases, una sola vez por persona. Quien habla mira al que contesta y Frank responde con un gesto
## (Frank.LINE_POSES). No para el juego: si Kael se va o hay peligro, se queda ahí.
## Las frases: VoiceLines "fan_<id>_<n>", de quien la tenga (un aldeano, el muchacho, Kael o Frank).

const SPEAKERS: Array[StringName] = [&"villager", &"boy", &"kael_scene", &"frank"]
const PAUSE: float = 0.4
## Si Kael se aleja más que esto (m), se acabó.
const LEAVE: float = 8.0
## Si no puede seguir en este rato (s), también.
const PATIENCE: float = 6.0

var id: StringName
var line: int = 0

var _at: Vector3
var _player: Player
var _wait: float = 0.3
var _stuck: float = 0.0


static func event_of(who: StringName, n: int) -> StringName:
	return StringName("fan_%s_%d" % [who, n])


static func speaker_of(who: StringName, n: int) -> StringName:
	for speaker: StringName in SPEAKERS:
		if VoiceLines.LINES[speaker].has(event_of(who, n)):
			return speaker
	return &""


static func mark(who: StringName) -> StringName:
	return StoryMarks.talk(StringName("fan_%s" % who))


## ¿Tiene algo que decirle a Frank, y Frank va con Kael, tranquilo?
static func can_begin(who: StringName, player: Player) -> bool:
	return who != &"" and speaker_of(who, 1) != &"" and not Story.heard(mark(who)) and player.frank != null \
			and player.frank.advisor.can_talk() and not player.frank.advisor.is_quiet() and player.lock_target == null \
			and player.get_tree().get_first_node_in_group("frank_chat") == null


## `at`: la boca de quien le habla (en el mundo).
static func begin(who: StringName, player: Player, at: Vector3) -> FrankChat:
	var chat := FrankChat.new()
	chat.id = who
	chat._at = at
	chat._player = player
	player.add_child(chat)
	return chat


func _ready() -> void:
	add_to_group("frank_chat")
	_player.frank.advisor.keep_quiet(20.0)
	_player.frank.look_target = _at


func _exit_tree() -> void:
	if is_instance_valid(_player) and _player.frank:
		_player.frank.look_target = null


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	var who: StringName = speaker_of(id, line + 1)
	if who == &"" or _player.is_dead() or _player.global_position.distance_to(_at) > LEAVE or not _player.frank.advisor.can_talk():
		queue_free()
		return
	_stuck += delta
	if _stuck > PATIENCE:
		queue_free()
		return
	var from: Vector3 = _at if who in [&"villager", &"boy"] else _player.frank.global_position
	if Voice.anyone_speaking() or not Voice.say(who, event_of(id, line + 1), from):
		return
	if line == 0:
		Story.mark_heard(mark(id))
		SaveGame.save(_player)
		_player.frank.gesture(Frank.Pose.TILT, Voice.last_seconds)  # ¿Me hablan a mí?
	line += 1
	_stuck = 0.0
	_wait = Voice.last_seconds + PAUSE
