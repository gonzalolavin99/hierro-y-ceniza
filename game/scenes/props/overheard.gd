class_name Overheard
extends Node
## Dos soldados que hablan de sus cosas y no saben que Kael los oye (docs/21 §C). Mientras hablan se miran, con la espada
## envainada: son gente. Si algo los inquieta, se callan. Al acabar, Frank dice lo que piensa; la conversación no se repite.
## Las frases: VoiceLines, evento "talk_<id>_<n>" (alternan: la primera la dice people[0]).

## A qué distancia (m) empieza a oírse y a cuál deja de seguir (se retoma al volver). Más lejos que el aviso (Enemy.WARN_RANGE).
const HEAR: float = 21.0
const LEAVE: float = 30.0
const PAUSE: float = 0.55
const FRANK_AFTER: float = 1.6

var id: StringName
var people: Array[Enemy] = []
## La frase que toca. Al llegar al final, se acabó.
var line: int = 0
var talking: bool = false
var over: bool = false

var _player: Player
var _wait: float = 0.6


func setup(talk: StringName, who: Array[Enemy]) -> Overheard:
	id = talk
	people = who
	return self


func _ready() -> void:
	add_to_group("overheard")


static func event_of(talk: StringName, n: int) -> StringName:
	return StringName("talk_%s_%d" % [talk, n])


func speaker_of(n: int) -> Enemy:
	return people[(n - 1) % people.size()]


func _physics_process(delta: float) -> void:
	if over:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	if people.any(func(e: Enemy) -> bool: return not is_instance_valid(e) or not _is_calm(e)):
		_stand(false)  # Han oído algo, o han visto a alguien.
		return
	var gap: float = people.map(func(e: Enemy) -> float: return e.global_position.distance_to(_player.global_position)).min()
	if Story.heard(StoryMarks.talk(id)) or gap > (LEAVE if talking else HEAR) or _player.is_dead():
		_stand(false)
		return
	if get_tree().get_first_node_in_group("cutscene") != null:
		return
	_stand(true)
	_wait -= delta
	if _wait > 0.0:
		return
	var next: StringName = event_of(id, line + 1)
	var who: Enemy = speaker_of(line + 1)
	if not VoiceLines.LINES[who.voice].has(next):
		_finish()
	elif Voice.say(who.voice, next, who.lock_point()):  # Si habla el narrador, espera.
		line += 1
		_wait = Voice.last_seconds + PAUSE
		who.body.acting.talk(Voice.last_seconds)
		for other in people:
			if other != who:
				other.body.acting.listen()


## Sin nadie a la vista (los que no hacen ronda esperan en guardia, "Idle", hasta que Kael se acerca).
static func _is_calm(enemy: Enemy) -> bool:
	return not enemy.is_dead() and not enemy.has_target() and (enemy.state_name() == &"Idle" or (enemy.state_name() == &"Patrol" and not enemy.alerted))


## De charla: de pie, tranquilos y con la espada guardada; si no, como estaban.
func _stand(on: bool) -> void:
	if on == talking:
		return
	talking = on
	for enemy in people:
		if is_instance_valid(enemy) and not enemy.is_dead():
			enemy.chatting_with = (people[1] if enemy == people[0] else people[0]) if on else null
			enemy.body.at_ease(&"plain" if on else &"")
			if not on and enemy.state_name() == &"Idle":
				enemy.body.set_blocking(true)


func _finish() -> void:
	over = true
	_stand(false)
	Story.mark_heard(StoryMarks.talk(id))
	SaveGame.save(_player)
	var frank: Frank = _player.frank
	if frank and frank.advisor.can_talk():
		get_tree().create_timer(FRANK_AFTER, false).timeout.connect(func() -> void:
			if is_instance_valid(frank) and frank.advisor.can_talk():
				frank.say(StringName("talk_%s" % id)))
