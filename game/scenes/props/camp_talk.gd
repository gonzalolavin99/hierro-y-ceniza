class_name CampTalk
extends Node
## Kael y Frank junto al fuego (docs/21 §C): dos o tres frases, después de descansar. Kael solo le habla así a él. Hay unas
## pocas por acto, en orden; una por descanso, y nunca la misma dos veces. Kael: VoiceLines "camp_<n>_k"; Frank: "camp_<n>".

## Las que tocan en cada acto.
const BY_ACT: Dictionary = {1: [1, 2, 3], 2: [4, 5], 3: [6, 7], 4: [8, 9]}
## La de la última fogata: solo allí, y antes que ninguna (la empieza Frank).
const LAST: int = 10
const LAST_RANGE: float = 9.0
const START: float = 1.2
const PAUSE: float = 0.7

var number: int
var _player: Player


## La siguiente conversación sin oír de este acto (0 = no queda).
static func next_talk() -> int:
	for n: int in BY_ACT[Story.act]:
		if not Story.heard(StoryMarks.talk(StringName("camp_%d" % n))):
			return n
	return 0


## Empieza la que toque, si queda alguna y Frank va con Kael. Devuelve si va a haber conversación.
static func begin(player: Player) -> bool:
	var n: int = next_talk()
	if Story.act == 4 and not Story.heard(StoryMarks.talk(StringName("camp_%d" % LAST))) \
			and player.global_position.distance_to(Relief.arrival(&"frontier", FrontierLayout.LAST_FIRE)) < LAST_RANGE:
		n = LAST
	if n == 0 or player.frank == null or player.frank.mode != Frank.Mode.PERCHED:
		return false
	var talk := CampTalk.new()
	talk.number = n
	talk._player = player
	player.add_child(talk)
	return true


func _ready() -> void:
	_player.frank.advisor.keep_quiet(20.0)
	await _calm(START)
	for step: Array in [[&"kael_scene", "camp_%d_k"], [&"frank", "camp_%d"], [&"kael_scene", "camp_%d_k2"], [&"frank", "camp_%d_2"]]:
		var event := StringName((step[1] as String) % number)
		if not VoiceLines.LINES[step[0]].has(event):
			continue
		while not _can_go_on() or not Voice.say(step[0], event, _player.frank.global_position):
			if _player.is_dead() or _in_danger():
				queue_free()
				return
			await _calm(0.3)
		if step[0] == &"frank":
			_player.frank.gesture(Frank.Pose.CLING, 2.0)
		Story.mark_heard(StoryMarks.talk(StringName("camp_%d" % number)))
		await _calm(Voice.last_seconds + PAUSE)
	SaveGame.save(_player)
	queue_free()


## Con el menú del campamento cerrado y nadie hablando.
func _can_go_on() -> bool:
	return not Camps.level_menu.is_open() and not Voice.anyone_speaking() and get_tree().get_first_node_in_group("cutscene") == null


func _in_danger() -> bool:
	var ambience := get_tree().get_first_node_in_group("ambience") as Ambience
	return ambience != null and ambience.in_danger()


func _calm(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout
