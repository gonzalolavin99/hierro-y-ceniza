class_name StoryMarks
extends RefCounted
## Lista única de las marcas de la historia que se guardan en `Story` (save.json → "story" → "heard").
## Los NOMBRES no se cambian nunca: están en las partidas guardadas de los probadores.
## Uso: Story.mark_heard(StoryMarks.BOSS_VARGA) · Story.heard(StoryMarks.gate(gate_id)). Prueba: story_test.

# Escenas ya vistas.
const SCENE_PROLOGUE: StringName = &"scene_prologue"
const SCENE_VARGA: StringName = &"scene_varga"
const SCENE_BRAM: StringName = &"scene_bram"
const SCENE_DOV: StringName = &"scene_dov"
const SCENE_ILSE: StringName = &"scene_ilse"
const SCENE_ORME: StringName = &"scene_orme"
const SCENE_AREN: StringName = &"scene_aren"
# Jefes vencidos.
const BOSS_VARGA: StringName = &"boss_varga"
const BOSS_BRAM: StringName = &"boss_bram"
const BOSS_ILSE: StringName = &"boss_ilse"
const BOSS_ORME: StringName = &"boss_orme"
# Finales ya vistos (Acto IV). La partida no se cierra: al volver, Aren sigue en su patio.
const ENDING_LEGEND: StringName = &"ending_legend"
const ENDING_TRIAL: StringName = &"ending_trial"
# Qué hizo Kael con la llave de Bram (Acto I).
const LAZARET_OPENED: StringName = &"lazaret_opened"
const LAZARET_KEY_LEFT: StringName = &"lazaret_key_left"
# Kael esperó y la escuchó antes de acabar (Acto II).
const ILSE_LISTENED: StringName = &"ilse_listened"
# Lo que Kael le contestó a Dov (Acto II).
const DOV_TRUTH: StringName = &"dov_truth"
const DOV_ORDERS: StringName = &"dov_orders"
# La carta de la oficina de Orme (Acto III): guardada, dejada en su sitio, o perdida (llegaron los notarios).
const ORME_LETTER: StringName = &"orme_letter"
const ORME_LETTER_LEFT: StringName = &"orme_letter_left"
const ORME_LETTER_LOST: StringName = &"orme_letter_lost"
# El libro del carro volcado (Acto IV): Kael lo leyó y se lo llevó.
const CAPITAL_REGISTER: StringName = &"capital_register"
# La llegada a la Frontera y el Regente en el camino; si se sentó a comer; si ha hecho caer a alguno de los de Aren.
const SCENE_FRONTIER: StringName = &"scene_frontier"
const SCENE_REGENT: StringName = &"scene_regent"
const SHELTER_SOUP: StringName = &"shelter_soup"
const CORDON_FOUGHT: StringName = &"cordon_fought"
# Promesa del prólogo (paso 4.6).
const VOW_STOP: StringName = &"vow_stop"
const VOW_END: StringName = &"vow_end"
# Frank.
const FRANK_MET: StringName = &"frank_met"
const FRANK_FREED: StringName = &"frank_freed"
const FRANK_REST_FIRST: StringName = &"frank_rest_first"
# El desertor (paso 4.3).
const DESERTER_SURRENDERED: StringName = &"deserter_surrendered"
const DESERTER_SPARED: StringName = &"deserter_spared"
const DESERTER_KILLED: StringName = &"deserter_killed"
# El muchacho del Colladito (Acto II).
const BOY_SURRENDERED: StringName = &"boy_surrendered"
const BOY_SPARED: StringName = &"boy_spared"
const BOY_KILLED: StringName = &"boy_killed"

## Todas las marcas fijas (al agregar una constante arriba, agregarla aquí).
const FIXED: Array[StringName] = [
	SCENE_PROLOGUE, SCENE_BRAM, SCENE_VARGA, BOSS_VARGA, BOSS_BRAM, VOW_STOP, VOW_END,
	FRANK_MET, FRANK_FREED, FRANK_REST_FIRST,
	DESERTER_SURRENDERED, DESERTER_SPARED, DESERTER_KILLED,
	SCENE_DOV, SCENE_ILSE, BOSS_ILSE, ILSE_LISTENED, DOV_TRUTH, DOV_ORDERS,
	BOY_SURRENDERED, BOY_SPARED, BOY_KILLED,
	LAZARET_OPENED, LAZARET_KEY_LEFT,
	SCENE_ORME, BOSS_ORME, ORME_LETTER, ORME_LETTER_LEFT, ORME_LETTER_LOST,
	SCENE_AREN, ENDING_LEGEND, ENDING_TRIAL, CAPITAL_REGISTER,
	SCENE_FRONTIER, SCENE_REGENT, SHELTER_SOUP, CORDON_FOUGHT,
]

# Marcas que se arman con un id: prefijo + id.
const PREFIX_NARRATION: String = "story_"  # Narraciones del anciano (eventos del narrador en VoiceLines).
const PREFIX_HINT: String = "hint_"  # Carteles de ayuda aprendidos (tutorial_hints).
const PREFIX_VILLAGER: String = "villager_"  # Frase de un aldeano ya dicha (villager).
const PREFIX_GATE: String = "gate_"  # Puertas con pestillo abiertas (latched_gate).
const PREFIX_CACHE: String = "cache_"  # Escondites ya saqueados (hidden_cache).
const PREFIX_SLUICE: String = "sluice_"  # Canales del Acto III que no están como al empezar (canal).
const PREFIX_TALK: String = "talk_"  # Conversaciones ya oídas: de soldados (overheard) y con Frank (camp_talk).
const PREFIX_AFTER: String = "after_"  # La calma de después de un jefe, ya vista (after_scene).
const PREFIXES: Array[String] = [PREFIX_AFTER, PREFIX_NARRATION, PREFIX_HINT, PREFIX_VILLAGER, PREFIX_GATE, PREFIX_CACHE, PREFIX_SLUICE, PREFIX_TALK]


static func hint(id: StringName) -> StringName:
	return StringName(PREFIX_HINT + String(id))


## Promesa elegida en el prólogo (&"stop" / &"end") → VOW_STOP / VOW_END.
static func vow(choice: StringName) -> StringName:
	return StringName("vow_" + String(choice))


static func villager(event: StringName) -> StringName:
	return StringName(PREFIX_VILLAGER + String(event))


## Frase extra de la promesa de un aldeano ya dicha: "villager_<evento>_vow".
static func villager_vow(event: StringName) -> StringName:
	return StringName(PREFIX_VILLAGER + String(event) + "_vow")


static func gate(id: StringName) -> StringName:
	return StringName(PREFIX_GATE + String(id))


static func cache(id: StringName) -> StringName:
	return StringName(PREFIX_CACHE + String(id))


static func sluice(id: StringName) -> StringName:
	return StringName(PREFIX_SLUICE + String(id))


static func after(boss: StringName) -> StringName:
	return StringName(PREFIX_AFTER + String(boss))


static func talk(id: StringName) -> StringName:
	return StringName(PREFIX_TALK + String(id))


## ¿Es una marca de la lista: fija, o con uno de los prefijos y un id detrás?
static func is_known(mark: StringName) -> bool:
	if mark in FIXED:
		return true
	var text := String(mark)
	for prefix in PREFIXES:
		if text.begins_with(prefix) and text.length() > prefix.length():
			return true
	return false
