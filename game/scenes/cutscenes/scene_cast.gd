class_name SceneCast
extends RefCounted
## El reparto de una escena: quién habla con qué cuerpo. Pone a cada uno de pie con naturalidad (BodyActing), hace que
## el que habla gesticule y mueva la boca, y que los demás lo miren y escuchen. Lo usan LevelCutscene y PrologueScene.

## El ánimo de cada frase (BodyActing.TALK y FACES). Las que no están, tranquilas.
const MOODS: Dictionary[StringName, StringName] = {
	&"prologue_rise": &"warm", &"prologue_lira": &"sad", &"prologue_grief": &"sad", &"prologue_hope": &"warm",
	&"prologue_bram": &"table", &"prologue_varga": &"table", &"prologue_ilse": &"table", &"prologue_orme": &"table", &"prologue_aren": &"table",
	&"prologue_vow_stop": &"warm", &"prologue_vow_end": &"sad", &"prologue_choice_end": &"angry",
	&"varga_1b": &"angry", &"varga_1c": &"sad", &"intro_1b": &"calm", &"intro_2": &"angry", &"intro_2b": &"sad", &"intro_3": &"sad",
	&"ilse_2": &"angry", &"ilse_3": &"angry", &"intro_4": &"angry",
	&"scene_1": &"warm", &"scene_3": &"sad", &"scene_4": &"sad", &"scene_5": &"sad", &"truth": &"sad", &"orders": &"sad", &"dov_2": &"calm",
	&"orme_1": &"angry", &"orme_2": &"angry",
	&"frank_1": &"warm", &"frank_2": &"warm",
}
const EYES: float = 1.62

var _bodies: Dictionary[StringName, Mannequin] = {}
var _speaker: StringName = &""


func add(speaker: StringName, body: Mannequin, manner: StringName = &"calm") -> void:
	_bodies[speaker] = body
	body.at_ease(manner)


## `speaker` empieza una frase que dura `seconds`. Si no tiene cuerpo (el anciano), los demás solo escuchan.
func spoke(speaker: StringName, event: StringName, seconds: float) -> void:
	_speaker = speaker
	for who in _bodies:
		if not is_instance_valid(_bodies[who]):
			continue
		var acting: BodyActing = _bodies[who].acting
		if who == speaker:
			acting.talk(seconds, MOODS.get(event, &"calm"))
		else:
			acting.listen(&"sad" if MOODS.get(event, &"calm") in [&"sad", &"table"] else &"calm")


## Cada fotograma: se miran entre ellos (el que habla, a quien le escucha).
func look() -> void:
	for who in _bodies:
		for other in _bodies:
			if other != who and is_instance_valid(_bodies[who]) and is_instance_valid(_bodies[other]):
				var head: Vector3 = _bodies[other].bone_attachment(Bones.name(&"Head")).global_position + Vector3.UP * 0.1
				if _bodies[who].global_position.distance_to(head) < 14.0:
					_bodies[who].look_at_point(head)


## `speaker` (o todos) deja la conversación: vuelve a la guardia, con el arma en la mano.
func dismiss(speaker: StringName = &"") -> void:
	for who in _bodies.keys():
		if (speaker == &"" or who == speaker) and is_instance_valid(_bodies[who]):
			_bodies[who].acting.listen()
			_bodies[who].at_ease(&"")
			_bodies[who].look_ahead()
			_bodies.erase(who)
