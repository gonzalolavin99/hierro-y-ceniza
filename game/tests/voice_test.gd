extends Node
## Prueba automática del sistema de voces: quién dice qué y cuándo, sin saturar, con subtítulos,
## con todos los audios generados y respetando la guía de contenido.
## Ejecutar: Godot --headless --path game res://tests/voice_test.tscn

## Palabras que la guía de contenido (docs/04) no permite en ningún texto del juego.
const BANNED: Array[String] = ["soul", "spirit", "demon", "devil", "magic", "spell", "witch", "curse", "god", "ghost",
	"undead", "hell", "heaven", "pray", "alma", "espíritu", "demonio", "diablo", "magia", "hechiz", "bruj",
	"maldi", "dios", "fantasma", "infierno", "cielo", "reza"]
## Frases que de momento van solo con subtítulo: su audio lo genera Gonzalo en local con Kokoro
## (tools/gen_voices.py). Al generarlo, quitarlas de aquí.
const AUDIO_PENDING: Array[String] = ["narrator_story_varga_ribbon", "narrator_story_ilse_count", "narrator_story_orme_cup", "narrator_story_legend_houses", "narrator_story_trial_regent", "kael_bram_1", "kael_bram_2", "kael_bram_3", "kael_after_ilse", "kael_after_orme", "bram_intro_1", "bram_intro_2", "bram_intro_3", "bram_intro_4",
	"narrator_story_prologue_obey", "narrator_story_prologue_well", "narrator_story_prologue_door", "narrator_story_prologue_watch", "narrator_story_prologue_thanked", "narrator_story_prologue_told", "narrator_story_prologue_could", "narrator_story_prologue_floor", "narrator_story_prologue_candle", "narrator_story_prologue_leave", "narrator_story_prologue_stone", "regent_prologue_watch", "regent_prologue_where", "regent_prologue_two", "kael_scene_prologue_sister", "kael_scene_prologue_street", "kael_scene_prologue_thanks", "kael_scene_prologue_sent", "villager_prologue_road_1", "villager_prologue_bread_back_1", "villager_prologue_odd_1",
	"varga_intro_name", "varga_intro_name_2", "kael_scene_varga_name", "kael_ilse_3b", "kael_orme_2b", "kael_dov_1b", "narrator_story_legend_home", "narrator_story_trial_name",
	"narrator_story_prologue_long", "narrator_story_prologue_true", "narrator_story_prologue_city", "narrator_story_prologue_city_2", "narrator_story_prologue_cloth", "narrator_story_prologue_six", "kael_scene_memory_open", "kael_scene_memory_orders", "kael_scene_memory_always", "kael_scene_prologue_who", "kael_scene_prologue_knew", "kael_scene_prologue_farewell", "regent_prologue_duty", "regent_prologue_fear", "regent_prologue_loved", "regent_prologue_sword", "lira_memory_stay", "lira_memory_worn", "lira_memory_then", "villager_prologue_bread_1",
	"soldier_warn_1", "villager_sweeper_1", "villager_old_man_1", "villager_child_1", "villager_road_man_1", "villager_mother_1", "soldier_surrender_1",
	"villager_sweeper_after_1", "villager_old_man_after_1", "villager_child_after_1", "villager_road_man_after_1", "villager_mother_after_1",
	"villager_child_vow_stop_1", "villager_mother_vow_stop_1", "villager_mother_vow_end_1",
	"bram_spot_1", "bram_spot_2", "bram_attack_1", "bram_attack_2", "bram_danger_1", "bram_hurt_1", "bram_broken_1", "bram_phase_1", "bram_death_1", "bram_victory_1",
	"narrator_story_mountain_start", "narrator_story_mountain_bridge", "narrator_story_mountain_healthy",
	"kael_dov_1", "kael_dov_2", "kael_dov_truth", "kael_dov_orders", "kael_ilse_1", "kael_ilse_2", "kael_ilse_3",
	"narrator_story_vow_stop", "narrator_story_vow_end",
	"narrator_story_bram_key", "villager_lazaret_inside_1", "villager_lazaret_key_1", "villager_lazaret_later_1",
	"regent_letter_varga", "regent_letter_ilse",
	"villager_mountain_mother_1", "villager_mountain_mother_spared_1", "villager_mountain_mother_killed_1",
	"villager_mountain_flee_1", "villager_mountain_flee_2", "villager_mountain_flee_3",
	"villager_mountain_door_1", "villager_mountain_door_2", "villager_mountain_door_3",
	"villager_mountain_door_1_after", "villager_mountain_door_2_after", "villager_mountain_door_3_after",
	# Acto III.
	"regent_letter_orme", "regent_orme_offer", "narrator_story_river_work", "narrator_story_river_wells",
	"narrator_story_river_water", "kael_orme_1", "kael_orme_2", "villager_river_queue_1",
	"villager_river_queue_2", "villager_river_queue_3", "villager_river_queue_1_after", "villager_river_queue_2_after",
	"villager_river_queue_3_after", "villager_river_notary_1", "villager_river_ask_pass_1", "villager_river_ask_mountain_1",
	# Acto IV.
	"narrator_story_frontier_halt", "narrator_story_frontier_shelter", "narrator_story_legend_1", "narrator_story_legend_2", "narrator_story_legend_fire", "narrator_story_trial_1", "narrator_story_trial_proof", "narrator_story_trial_word", "narrator_story_trial_2", "narrator_story_trial_3", "narrator_story_trial_end", "regent_legend_thanks", "kael_register_1", "kael_register_2", "kael_aren_1", "kael_aren_2", "kael_aren_knows", "kael_aren_silent", "kael_aren_raise", "kael_aren_lower", "kael_aren_proof", "kael_aren_word", "villager_shelter_healer", "villager_shelter_carter", "villager_shelter_girl", "villager_shelter_river", "villager_shelter_scribe", "villager_shelter_scribe_after", "villager_legend_notary",
	"narrator_story_frontier_song", "regent_road_thin", "regent_road_long", "regent_road_noon", "regent_road_help", "regent_road_orme", "regent_road_aren", "kael_road_1", "kael_road_2", "kael_road_3", "kael_road_4", "kael_soup_1", "kael_soup_2", "villager_road_carter", "villager_soup_sick", "villager_soup_eat", "villager_soup_who", "villager_soup_where", "villager_soup_mother"]
## …y las de docs/21 §C, por lo que llevan en el id (conversaciones, coletillas, fogatas y avisos).
const PENDING_PARTS: Array[String] = ["_talk_", "_suspicious_", "_calm_", "_lost_", "_ally_down_", "_mercy_", "_story_camp_", "kael_camp_", "_more", "kael_path_", "_heal_seen_", "_parried_", "_far_", "_half_", "soldier_spot_4", "soldier_spot_5", "soldier_spot_6"]
## Personajes de los actos II, III y IV: todavía no tienen ninguna voz generada.
const SPEAKERS_PENDING: Array[StringName] = [&"ilse", &"dov", &"boy", &"orme", &"worker", &"aren", &"guard", &"child"]

var _player: Player
var _enemy: Enemy
var _failures: int = 0
var _spoken: Array = []
var _subtitles: Array[String] = []


func _ready() -> void:
	var level: Node = load("res://scenes/levels/test_level.tscn").instantiate()
	add_child(level)
	_player = get_tree().get_first_node_in_group("player") as Player
	_enemy = get_tree().get_first_node_in_group("enemies") as Enemy
	# Frank (en la red, cerca del inicio) chillaría y ocuparía turnos de voz: aquí no participa.
	for snare in get_tree().get_nodes_in_group("frank_snare"):
		snare.queue_free()
	_player.frank.queue_free()
	Voice.always_speak = true  # Sin azar: cada evento habla si su pausa lo permite.
	Voice.spoken.connect(func(speaker: StringName, event: StringName, _id: String) -> void: _spoken.append([speaker, event]))
	Voice.subtitle.connect(func(text: String, _who: String, _secs: float) -> void: _subtitles.append(text))
	await _run()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _run() -> void:
	# Soldado quieto y lejos: aquí cada evento lo provoca la prueba (si atacara, Kael se quejaría solo).
	_enemy.aggro_range = 0.0
	_enemy.state_machine.transition_to(&"Idle", {"wait": 100.0})
	_enemy.global_position = Vector3(0.0, 0.0, -8.0)
	_enemy.reset_physics_interpolation()
	await _wait(0.3)

	# 1. Datos: cada evento tiene líneas con id; las frases tienen texto en inglés y subtítulo en español.
	var lines_ok: bool = true
	var phrases: int = 0
	for speaker: StringName in VoiceLines.LINES:
		for event: StringName in VoiceLines.LINES[speaker]:
			var data: Dictionary = VoiceLines.LINES[speaker][event]
			for line: Dictionary in data["lines"]:
				lines_ok = lines_ok and line.has("id") and (line.has("effort") or (line.has("en") and line.has("es")) or (line.has("chirp") and line.has("es")))
				if line.has("es"):
					phrases += 1
	_check("Todas las líneas tienen id y texto o descripción de esfuerzo", lines_ok)
	_check("Hay frases con subtítulo (%d)" % phrases, phrases >= 5)

	# 2. Guía de contenido: ninguna palabra prohibida en los textos de voz.
	var found: Array[String] = []
	for speaker: StringName in VoiceLines.LINES:
		for event: StringName in VoiceLines.LINES[speaker]:
			for line: Dictionary in VoiceLines.LINES[speaker][event]["lines"]:
				var text: String = (line.get("en", "") + " " + line.get("es", "") + " " + line.get("effort", "")).to_lower()
				for word in BANNED:
					if (" " + text).contains(" " + word):
						found.append("%s: %s" % [line["id"], word])
	_check("Sin palabras prohibidas por la guía %s" % str(found), found.is_empty())

	# 2b. Cada línea tiene su audio generado (tools/gen_voices.py) y se puede cargar.
	var missing: Array[String] = []
	var silent: Array[String] = []
	for speaker: StringName in VoiceLines.LINES:
		for event: StringName in VoiceLines.LINES[speaker]:
			for line: Dictionary in VoiceLines.LINES[speaker][event]["lines"]:
				if line["id"] in AUDIO_PENDING or speaker in SPEAKERS_PENDING or (speaker != &"frank" and PENDING_PARTS.any(func(part: String) -> bool: return line["id"].contains(part))):
					continue
				var path: String = "res://assets/audio/voice/%s/%s.wav" % [speaker, line["id"]]
				if not ResourceLoader.exists(path):
					missing.append(line["id"])
				elif (load(path) as AudioStream).get_length() < 0.2:
					silent.append(line["id"])
	_check("Todas las líneas tienen su audio %s" % str(missing), missing.is_empty())
	_check("Ningún audio está vacío %s" % str(silent), silent.is_empty())

	# 3. Pausa entre repeticiones: el mismo evento no se repite enseguida.
	Voice.reset()
	var first: bool = Voice.say(&"kael", &"hurt", _player.global_position)
	var again: bool = Voice.say(&"kael", &"hurt", _player.global_position)
	_check("La primera vez habla", first)
	_check("Repetido al instante, calla (no satura)", not again)
	await _wait(VoiceLines.LINES[&"kael"][&"hurt"]["cooldown"] + 0.4)
	_check("Pasada la pausa, vuelve a hablar", Voice.say(&"kael", &"hurt", _player.global_position))

	# 3b. Sin solapamientos: cada personaje habla de uno en uno; lo más importante interrumpe.
	Voice.reset()
	_check("Kael empieza a morir (quejido largo)", Voice.say(&"kael", &"death", _player.global_position))
	_check("Mientras tanto, un grito de ataque suyo se descarta", not Voice.say(&"kael", &"attack", _player.global_position))
	_check("Y un quejido de dolor (menos importante que morir) también", not Voice.say(&"kael", &"hurt", _player.global_position))
	_check("Kael está hablando", Voice.is_speaking(&"kael"))
	Voice.reset()
	_check("Grito de ataque de Kael", Voice.say(&"kael", &"attack", _player.global_position))
	_check("Un golpe recibido lo interrumpe (más importante)", Voice.say(&"kael", &"hurt", _player.global_position))
	_check("Solo suena una voz de Kael (%d)" % Voice.active_count(), Voice.active_count() == 1)
	_check("Otro personaje puede hablar a la vez", Voice.say(&"soldier", &"attack", _enemy.global_position))
	_check("Ahora suenan dos voces (%d)" % Voice.active_count(), Voice.active_count() == 2)
	_check("El narrador habla y manda", Voice.say(&"narrator", &"player_death"))
	_check("Al hablar el narrador se callan los demás (%d)" % Voice.active_count(), Voice.active_count() == 1 and Voice.is_speaking(&"narrator"))
	_check("Nadie pisa al narrador", not Voice.say(&"soldier", &"spot", _enemy.global_position))
	await _wait(4.0)
	_check("Cuando termina, los demás vuelven a poder hablar", Voice.say(&"soldier", &"spot", _enemy.global_position))

	# 4. Las frases muestran su subtítulo (también si faltara el audio, el juego no falla).
	Voice.reset()
	_subtitles.clear()
	_check("Una frase habla", Voice.say(&"soldier", &"spot", _enemy.global_position))
	_check("Muestra el subtítulo en español (%s)" % str(_subtitles), _subtitles.size() == 1 and not _subtitles[0].is_empty())
	await get_tree().process_frame
	var hud_text: String = _hud_subtitle()
	_check("El HUD muestra el subtítulo (\"%s\")" % hud_text, hud_text == _subtitles[0])

	# 5. Los personajes hablan en el juego.
	Voice.reset()
	_spoken.clear()
	_enemy.state_machine.transition_to(&"Attack", {"pattern": &"sweep"})
	await _wait(0.1)
	_check("El soldado grita antes de un ataque peligroso", [&"soldier", &"danger"] in _spoken)
	_enemy.state_machine.transition_to(&"Idle", {"wait": 100.0})
	_spoken.clear()
	_player.state_machine.transition_to(&"Attack", {"move": &"heavy"})
	await _wait(0.1)
	_check("Kael hace un esfuerzo con el golpe pesado", [&"kael", &"heavy"] in _spoken)
	await _wait(1.6)

	# 6. Al morir el jugador, el narrador lo corrige: "No… no fue así."
	Voice.reset()
	_subtitles.clear()
	_spoken.clear()
	_player.health.take_damage(10000.0)
	_player.state_machine.transition_to(&"Dead")
	await _wait(3.2)
	_check("Kael muere con un quejido", [&"kael", &"death"] in _spoken)
	_check("El narrador habla al morir (%s)" % str(_subtitles), [&"narrator", &"player_death"] in _spoken and not _subtitles.is_empty())


func _hud_subtitle() -> String:
	var hud: Node = get_tree().get_first_node_in_group("hud")
	return hud.call("subtitle_text") if hud else ""


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
