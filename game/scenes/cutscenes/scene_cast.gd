class_name SceneCast
extends RefCounted
## El reparto de una escena: quién habla con qué cuerpo. Pone a cada uno de pie con naturalidad (BodyActing), hace que
## el que habla gesticule y mueva la boca, y que los demás lo miren y escuchen. Lo usan LevelCutscene y PrologueScene.

## El ánimo de cada frase (BodyActing.TALK y FACES); "quién/frase" manda sobre "frase". Las que no están, tranquilas.
const MOODS: Dictionary[StringName, StringName] = {
	&"prologue_rise": &"warm", &"prologue_lira": &"sad", &"prologue_grief": &"sad", &"prologue_hope": &"warm",
	&"prologue_duty": &"sad", &"prologue_fear": &"sad", &"prologue_loved": &"sad", &"prologue_sword": &"still", &"prologue_who": &"angry", &"prologue_farewell": &"sad",
	&"prologue_what": &"warm", &"dov/prologue_sword": &"calm", &"prologue_fire": &"warm", &"memory_orders": &"sad", &"memory_open": &"sad",
	&"prologue_watch": &"warm", &"prologue_where": &"still", &"prologue_two": &"warm", &"prologue_sister": &"sad", &"prologue_street": &"sad", &"prologue_thanks": &"warm",
	&"prologue_bram": &"table", &"prologue_varga": &"table", &"prologue_ilse": &"table", &"prologue_orme": &"table", &"prologue_aren": &"table",
	&"prologue_vow_stop": &"warm", &"prologue_vow_end": &"sad", &"prologue_choice_end": &"angry",
	&"varga_1b": &"angry", &"varga_1c": &"sad", &"intro_1b": &"calm", &"intro_2": &"angry", &"intro_2b": &"sad", &"intro_3": &"sad",
	&"intro_name": &"sad", &"intro_name_2": &"sad", &"varga_name": &"sad", &"ilse/intro_3b": &"warm", &"ilse/intro_3c": &"sad", &"ilse_3b": &"sad",
	&"bram/intro_1": &"warm", &"bram/intro_2": &"calm", &"bram/intro_3": &"sad", &"bram/intro_4": &"sad", &"bram_1": &"calm", &"bram_2": &"angry", &"bram_3": &"calm", &"after_ilse": &"sad", &"after_orme": &"sad",
	&"orme_2b": &"angry", &"scene_1b": &"warm", &"scene_1c": &"warm", &"dov_1b": &"warm",
	&"ilse_2": &"angry", &"ilse_3": &"angry", &"intro_4": &"angry",
	&"scene_1": &"warm", &"scene_3": &"sad", &"scene_4": &"sad", &"scene_5": &"sad", &"truth": &"sad", &"orders": &"sad", &"dov_2": &"calm",
	&"orme_1": &"angry", &"orme_2": &"angry",
	&"frank_1": &"warm", &"frank_2": &"warm",
	&"register_1": &"sad", &"register_2": &"sad", &"aren_1": &"calm", &"aren_2": &"angry", &"aren_knows": &"sad", &"aren_silent": &"angry",
	&"aren_raise": &"sad", &"aren_lower": &"sad", &"aren_proof": &"sad", &"aren_word": &"sad", &"aren_side": &"warm", &"aren_leave": &"sad",
	&"aren/intro_2": &"calm", &"aren/intro_3": &"sad", &"aren/intro_4": &"calm", &"aren/intro_5": &"warm", &"aren/intro_6": &"warm", &"lower": &"warm", &"raise": &"sad", &"legend_thanks": &"warm",
	&"road_thin": &"warm", &"road_long": &"still", &"road_noon": &"calm", &"road_help": &"warm", &"road_orme": &"still", &"road_aren": &"still", &"road_1": &"calm", &"road_2": &"sad", &"road_3": &"calm", &"road_4": &"calm",
	&"soup_1": &"calm", &"soup_2": &"sad", &"soup_mother": &"sad", &"aren/soup": &"warm", &"aren/clean": &"warm", &"aren/fought": &"sad", &"aren/peel": &"warm",
	&"trial_grandfather": &"warm", &"trial_you": &"warm", &"trial_again": &"warm", &"legend": &"sad",
}
const EYES: float = 1.62

var _bodies: Dictionary[StringName, Mannequin] = {}
## Que nadie vuelva la cabeza (el que está de espaldas, sigue de espaldas).
var still: bool = false
var _speaker: StringName = &""


func add(speaker: StringName, body: Mannequin, manner: StringName = &"calm") -> void:
	_bodies[speaker] = body
	body.at_ease(manner)


## `speaker` empieza una frase que dura `seconds`. Si no tiene cuerpo (el anciano), los demás solo escuchan.
func spoke(speaker: StringName, event: StringName, seconds: float) -> void:
	_speaker = speaker
	var mood: StringName = MOODS.get(StringName("%s/%s" % [speaker, event]), MOODS.get(event, &"calm"))
	for who in _bodies:
		if not is_instance_valid(_bodies[who]):
			continue
		var acting: BodyActing = _bodies[who].acting
		if who == speaker:
			acting.talk(seconds, mood)
		else:
			acting.listen(&"sad" if mood in [&"sad", &"table"] else &"calm")


## Cada fotograma: se miran entre ellos (el que habla, a quien le escucha).
func look() -> void:
	if still:
		return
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
