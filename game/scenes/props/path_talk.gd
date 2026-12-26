class_name PathTalk
extends Node3D
## Kael y Frank hablan andando (docs/21 §C): al pasar por un sitio que lo pide —una cascada, un puente recién arreglado, un cartel—,
## dos, tres o cuatro frases, una sola vez. No para el juego: siguen hablando mientras Kael camina, y con peligro se callan.
## Las frases: VoiceLines "path_<id>_<n>", de Kael (kael_scene) o de Frank, según quién la tenga.

const PAUSE: float = 0.45
## Si lleva este rato (s) sin poder seguir, lo deja para otra vez.
const PATIENCE: float = 9.0

var id: StringName
var radius: float = 7.0
var line: int = 0
## Solo si la historia lo permite (vacío: siempre).
var only_if: Callable

var _player: Player
var _wait: float = 0.0
var _stuck: float = 0.0


func setup(talk: StringName, at: Vector3, near: float = 7.0) -> PathTalk:
	id = talk
	position = at
	radius = near
	return self


func _ready() -> void:
	add_to_group("path_talks")


static func event_of(talk: StringName, n: int) -> StringName:
	return StringName("path_%s_%d" % [talk, n])


## Quién dice la frase `n` (vacío: no hay más).
static func speaker_of(talk: StringName, n: int) -> StringName:
	for who: StringName in [&"kael_scene", &"frank"]:
		if VoiceLines.LINES[who].has(event_of(talk, n)):
			return who
	return &""


func _physics_process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	if line == 0:
		var to: Vector3 = _player.global_position - global_position
		if Vector2(to.x, to.z).length() > radius or absf(to.y) > 9.0 or Story.heard(StoryMarks.talk(StringName("path_%s" % id))) or not _calm() \
				or (only_if.is_valid() and not only_if.call()):
			return
	_wait -= delta
	if _wait > 0.0:
		return
	var who: StringName = speaker_of(id, line + 1)
	if who == &"":
		_player = null
		set_physics_process(false)
		return
	if _calm() and not Voice.anyone_speaking() and Voice.say(who, event_of(id, line + 1), _player.frank.global_position):
		if line == 0:
			_player.frank.advisor.keep_quiet(18.0)
			Story.mark_heard(StoryMarks.talk(StringName("path_%s" % id)))
		line += 1
		_stuck = 0.0
		_wait = Voice.last_seconds + PAUSE
		if who == &"frank":
			_player.frank.gesture(Frank.Pose.LOOK_OUT, 1.6)
		return
	_stuck += delta
	if line > 0 and _stuck > PATIENCE:
		set_physics_process(false)


## Con Frank en el hombro, sin pelea ni escena.
func _calm() -> bool:
	if _player.is_dead() or _player.lock_target != null or _player.frank == null or not _player.frank.advisor.can_talk() or _player.frank.advisor.in_boss_fight():
		return false
	var ambience := get_tree().get_first_node_in_group("ambience") as Ambience
	return ambience == null or not ambience.in_danger()
