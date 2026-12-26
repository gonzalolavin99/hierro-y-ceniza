class_name VoiceLines
extends RefCounted
## Todo lo que dicen (o resoplan) los personajes. Voces en inglés con subtítulos en español (D8).
## Los archivos se generan en local con tools/gen_voices.py (voz Kokoro, gratuita) y se guardan como
## assets/audio/voice/<personaje>/<id>.wav (o .mp3 / .ogg). Si falta un archivo, el juego no falla.
##
## Por evento: chance (0–1, probabilidad de hablar), cooldown (segundos sin repetir ese evento) y
## lines: frases {id, en, es} (llevan subtítulo) o esfuerzos {id, say, effort}: `say` es la interjección que lee
## el generador de voz local (tools/gen_voices.py) y `effort` la descripción del sonido buscado.
## Frank (el tití) no habla: sus líneas son chillidos {id, chirp, es} o {id, chirp, effort}. `chirp` es el tipo de
## chillido que sintetiza tools/gen_frank.py y `es`, lo que Kael entiende (va entre «»).
## Cualquier línea puede llevar `name` (opcional): el nombre propio que sale en su subtítulo, en vez del del personaje.

## Nombre que aparece en los subtítulos.
const SPEAKER_NAMES: Dictionary = {&"kael": "Kael", &"soldier": "Soldado", &"narrator": "El anciano", &"regent": "El Regente", &"kael_scene": "Kael", &"varga": "Varga", &"bram": "Bram", &"frank": "Frank", &"lira": "Lira", &"villager": "Aldeano", &"ilse": "Ilse", &"dov": "Dov", &"boy": "El muchacho", &"orme": "Orme", &"worker": "Obrero", &"aren": "Aren", &"guard": "Hombre de Aren", &"child": "El niño"}
## Voces que no salen de un personaje del nivel (el narrador; el Regente en las escenas): suenan igual en
## todas partes (no posicionales) y mandan sobre las demás.
const NARRATORS: Array[StringName] = [&"narrator", &"regent", &"kael_scene", &"lira"]
## Volumen propio (dB) de algunos personajes: Frank, más bajito (que acompañe, no que moleste).
const VOLUME_DB: Dictionary = {&"frank": -7.0}
## Importancia de cada evento cuando varias voces coinciden: la más importante interrumpe a la menos
## importante del mismo personaje o, si ya suenan demasiadas, a la menos importante de la escena.
## Los eventos que no aparecen valen 1 (esfuerzos de ataque, lanzar…).
const EVENT_PRIORITY: Dictionary = {
	&"player_death": 4, &"player_death_2": 4, &"player_death_3": 4, &"player_death_4": 4,
	&"death": 3, &"spot": 3, &"warn": 3, &"victory": 3,
	&"danger": 2, &"broken": 2, &"hurt": 2, &"deathblow": 2,
	&"offended": 3, &"offended_2": 3, &"meet_1": 3, &"meet_2": 3, &"meet_3": 3, &"scared": 2,
	&"hint_soldier": 3, &"hint_spear": 3, &"hint_archer": 3, &"hint_bandit": 3, &"hint_varga": 3, &"hint_danger": 3,
	&"death_first": 3, &"death_again": 3, &"heal_danger": 2, &"bandages_out": 2,
	&"warn_archer": 3, &"warn_behind": 3, &"warn_suspicious": 3, &"find_item": 2, &"gate_go": 3, &"gate_locked": 3, &"gate_done": 3,
	&"surrender": 3, &"hide": 3, &"phase": 3, &"listen_1": 2, &"listen_2": 2, &"listen_3": 2, &"death_heard": 3,
	&"hint_trapper": 3, &"hint_shield": 3, &"hint_ilse": 3, &"warn_trap": 3, &"find_ilse": 3,
	&"hint_crossbow": 3, &"hint_sapper": 3, &"hint_orme": 3, &"seal_seen": 3, &"leg": 2,
	&"truce": 3, &"hint_veteran": 3, &"hint_horn": 3, &"hint_aren": 3, &"register_seen": 3, &"phase_2": 3, &"phase_3": 3, &"like_varga": 2, &"like_bram": 2, &"like_ilse": 2,
	&"suspicious": 2, &"calm": 1, &"lost": 1, &"ally_down": 2, &"mercy": 3,
	&"half": 2, &"parried": 2, &"far": 2, &"heal_seen": 2, &"again": 3, &"thanks": 3,
	&"poacher_note": 3, &"throw_go": 2, &"throw_hit": 3, &"throw_distract": 3, &"throw_boss": 3,
}

const LINES: Dictionary = {
	&"kael": {
		&"attack": {"chance": 0.35, "cooldown": 0.6, "lines": [
			{"id": "kael_attack_1", "say": "Hut!", "effort": "short sharp exhale through clenched teeth while swinging a sword, adult man"},
			{"id": "kael_attack_2", "say": "Hup!", "effort": "quick low grunt of effort, adult man, sword swing"},
			{"id": "kael_attack_3", "say": "Hah!", "effort": "brief controlled 'hah' of exertion, adult man"},
		]},
		&"heavy": {"chance": 1.0, "cooldown": 0.8, "lines": [
			{"id": "kael_heavy_1", "say": "Haraah!", "effort": "strong full-body grunt, adult man bringing a heavy sword down"},
			{"id": "kael_heavy_2", "say": "Hyah!", "effort": "forceful 'hyah', adult man, overhead strike"},
		]},
		&"art": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "kael_art_1", "say": "Haaah!", "effort": "short fierce battle shout, adult man, controlled and determined"},
			{"id": "kael_art_2", "say": "Rraaagh!", "effort": "deep roar of effort, adult man, leaping sword attack"},
		]},
		&"throw": {"chance": 0.7, "cooldown": 0.8, "lines": [
			{"id": "kael_throw_1", "say": "Huff!", "effort": "quick exhale, adult man throwing a small object"},
		]},
		&"hurt": {"chance": 1.0, "cooldown": 0.6, "lines": [
			{"id": "kael_hurt_1", "say": "Ugh!", "effort": "pained grunt, adult man struck by a blade"},
			{"id": "kael_hurt_2", "say": "Agh!", "effort": "sharp gasp of pain, adult man"},
			{"id": "kael_hurt_3", "say": "Ungh...", "effort": "teeth-gritted groan of pain, adult man"},
		]},
		&"deathblow": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "kael_deathblow_1", "say": "Haaah...", "effort": "low heavy exhale after a decisive final sword strike, adult man"},
		]},
		&"death": {"chance": 1.0, "cooldown": 2.0, "lines": [
			{"id": "kael_death_1", "say": "Aaagh... ahh...", "effort": "dying groan, adult man collapsing to the ground"},
		]},
	},
	&"soldier": {
		&"spot": {"chance": 1.0, "cooldown": 20.0, "lines": [
			{"id": "soldier_spot_1", "en": "You shouldn't have come here.", "es": "No deberías haber venido."},
			{"id": "soldier_spot_2", "en": "Halt! Who goes there?", "es": "¡Alto! ¿Quién va?"},
			{"id": "soldier_spot_3", "en": "Draw your blade.", "es": "Desenvaina."},
			{"id": "soldier_spot_4", "en": "There he is! With me!", "es": "¡Ahí está! ¡Conmigo!"},
			{"id": "soldier_spot_5", "en": "It's him. The Regent's man.", "es": "Es él. El del Regente."},
			{"id": "soldier_spot_6", "en": "Not one step closer to the houses.", "es": "Ni un paso más hacia las casas."},
		]},
		# Paso 4: los soldados de la aldea avisan antes de atacar (estado Warn). De momento solo subtítulo (sin .wav).
		&"warn": {"chance": 1.0, "cooldown": 5.0, "lines": [
			{"id": "soldier_warn_1", "en": "Back! Stay away from the houses.", "es": "¡Atrás! No te acerques a las casas."},
		]},
		# Paso 4.3: el desertor se rinde (una vez por partida). De momento solo subtítulo (sin .wav).
		&"surrender": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_surrender_1", "en": "No... no more. Take it. I only wanted to go home.", "es": "No… no más. Tómala. Yo solo quería volver a casa."},
		]},
		&"attack": {"chance": 0.4, "cooldown": 0.7, "lines": [
			{"id": "soldier_attack_1", "say": "Rah!", "effort": "rough grunt, middle-aged man swinging a sword"},
			{"id": "soldier_attack_2", "say": "Hup!", "effort": "short aggressive 'hup', middle-aged man"},
		]},
		&"danger": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_danger_1", "say": "Raaaagh!", "effort": "loud aggressive war cry, middle-aged man, before a powerful attack"},
			{"id": "soldier_danger_2", "say": "Hyaaah!", "effort": "deep shout of effort, middle-aged man, charging"},
		]},
		&"hurt": {"chance": 0.8, "cooldown": 0.6, "lines": [
			{"id": "soldier_hurt_1", "say": "Ugh!", "effort": "pained grunt, middle-aged man"},
			{"id": "soldier_hurt_2", "say": "Aagh!", "effort": "sharp cry of pain, middle-aged man"},
		]},
		&"broken": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "soldier_broken_1", "say": "Hah... agh...", "effort": "staggered, out-of-breath groan, middle-aged man losing balance"},
		]},
		&"death": {"chance": 1.0, "cooldown": 2.0, "lines": [
			{"id": "soldier_death_1", "say": "Aaargh... ahh...", "effort": "final dying exhale, middle-aged man"},
		]},
		&"victory": {"chance": 1.0, "cooldown": 10.0, "lines": [
			{"id": "soldier_victory_1", "en": "Stay down.", "es": "No te levantes."},
			{"id": "soldier_victory_2", "en": "That's the end of you.", "es": "Hasta aquí llegaste."},
		]},
		# Lo que hablan entre ellos cuando no saben que Kael los oye (Overheard), y lo que se les escapa (docs/21 §C).
		&"talk_village_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_village_1", "name": "Rufo", "en": "How many blankets today?", "es": "¿Cuántas mantas hoy?"},
		]},
		&"talk_village_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_village_2", "name": "Teo", "en": "Nine. Yesterday it was fourteen.", "es": "Nueve. Ayer fueron catorce."},
		]},
		&"talk_village_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_village_3", "name": "Rufo", "en": "So it is going down.", "es": "Entonces va bajando."},
		]},
		&"talk_village_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_village_4", "name": "Teo", "en": "Or we are running out of blankets.", "es": "O se nos acaban las mantas."},
		]},
		&"talk_village_5": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_village_5", "name": "Rufo", "en": "...Let me think it is going down.", "es": "…Déjame pensar que va bajando."},
		]},
		&"talk_cape_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_cape_1", "name": "Berto", "en": "Aren't you cold?", "es": "¿Tú no tienes frío?"},
		]},
		&"talk_cape_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_cape_2", "name": "Lino", "en": "I burned it. Orders. We all burned ours.", "es": "La quemé. Órdenes. Las quemamos todos."},
		]},
		&"talk_cape_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_cape_3", "name": "Berto", "en": "In the middle of winter?", "es": "¿En pleno invierno?"},
		]},
		&"talk_cape_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_cape_4", "name": "Lino", "en": "The captain threw hers in first. Try arguing with that.", "es": "La capitana echó la suya la primera. A ver quién discute eso."},
		]},
		&"talk_cape_5": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_cape_5", "name": "Berto", "en": "Come here. Half a cape each.", "es": "Anda, ven. Media capa para cada uno."},
		]},
		&"talk_gate_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_gate_1", "name": "Nuño", "en": "If just one man comes, what do we do?", "es": "Si viene uno solo, ¿qué hacemos?"},
		]},
		&"talk_gate_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_gate_2", "name": "Iago", "en": "What she said. Warn him first.", "es": "Lo que dijo ella. Avisar primero."},
		]},
		&"talk_gate_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_gate_3", "name": "Nuño", "en": "And if he does not listen?", "es": "¿Y si no escucha?"},
		]},
		&"talk_gate_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_gate_4", "name": "Iago", "en": "Then he does not reach Bram's door. What is in there does not come out.", "es": "Entonces que no llegue a la puerta de Bram. Lo que hay ahí dentro no sale."},
		]},
		&"talk_gate_5": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_gate_5", "name": "Nuño", "en": "Have you seen them?", "es": "¿Tú los has visto?"},
		]},
		&"talk_gate_6": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_gate_6", "name": "Iago", "en": "I have heard them. That is enough for me.", "es": "Los he oído. Con eso me basta."},
		]},
		&"talk_singing_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_singing_1", "name": "Marcial", "en": "Did you hear singing last night?", "es": "¿Oíste cantar anoche?"},
		]},
		&"talk_singing_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_singing_2", "name": "Goyo", "en": "At the back. No words. Always the same tune.", "es": "Al fondo. Sin letra. Siempre la misma."},
		]},
		&"talk_singing_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_singing_3", "name": "Marcial", "en": "And the big man?", "es": "¿Y el grandote?"},
		]},
		&"talk_singing_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_singing_4", "name": "Goyo", "en": "Sitting against the door. Listening.", "es": "Sentado contra la puerta. Escuchando."},
		]},
		&"talk_singing_5": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_singing_5", "name": "Marcial", "en": "...Tonight I sleep in the yard.", "es": "…Yo esta noche duermo en el patio."},
		]},
		&"talk_eleven_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_eleven_1", "name": "Alda", "en": "She counted the villages again.", "es": "Ha vuelto a contar las aldeas."},
		]},
		&"talk_eleven_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_eleven_2", "name": "Pere", "en": "And?", "es": "¿Y?"},
		]},
		&"talk_eleven_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_eleven_3", "name": "Alda", "en": "Eleven.", "es": "Once."},
		]},
		&"talk_eleven_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_eleven_4", "name": "Pere", "en": "It is always eleven.", "es": "Siempre son once."},
		]},
		&"talk_eleven_5": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_eleven_5", "name": "Alda", "en": "That is the whole job, Pere. That it is always eleven.", "es": "Ese es todo el trabajo, Pere. Que siempre sean once."},
		]},
		&"suspicious": {"chance": 1.0, "cooldown": 14.0, "lines": [
			{"id": "soldier_suspicious_1", "en": "Did you hear that?", "es": "¿Has oído eso?"},
			{"id": "soldier_suspicious_2", "en": "Who is there?", "es": "¿Quién anda ahí?"},
			{"id": "soldier_suspicious_3", "en": "There is someone in the trees.", "es": "Ahí hay alguien."},
		]},
		&"calm": {"chance": 0.8, "cooldown": 14.0, "lines": [
			{"id": "soldier_calm_1", "en": "Nothing. The wind.", "es": "Nada. El viento."},
			{"id": "soldier_calm_2", "en": "I need to sleep more.", "es": "Tengo que dormir más."},
			{"id": "soldier_calm_3", "en": "I must have dreamt it.", "es": "Me lo habré imaginado."},
		]},
		&"lost": {"chance": 1.0, "cooldown": 20.0, "lines": [
			{"id": "soldier_lost_1", "en": "He is gone. Stay close to me.", "es": "Se ha ido. No te separes de mí."},
			{"id": "soldier_lost_2", "en": "Leave him. The door, watch the door.", "es": "Déjalo. La puerta, tú mira la puerta."},
		]},
		&"ally_down": {"chance": 1.0, "cooldown": 12.0, "lines": [
			{"id": "soldier_ally_down_1", "en": "No! Get up! Get up!", "es": "¡No! ¡Levántate! ¡Levántate!"},
			{"id": "soldier_ally_down_2", "en": "Hold on, I am coming!", "es": "¡Aguanta, que ya voy!"},
			{"id": "soldier_ally_down_3", "en": "You will pay for that!", "es": "¡Esa la vas a pagar!"},
		]},
		&"talk_kitchen_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_kitchen_1", "name": "Saqueador", "en": "When the old man falls, the kitchen first. Then the blankets.", "es": "Cuando caiga el viejo, primero la cocina. Luego las mantas."},
		]},
		&"talk_kitchen_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_kitchen_2", "name": "Otro saqueador", "en": "And the people?", "es": "¿Y la gente?"},
		]},
		&"talk_kitchen_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_kitchen_3", "name": "Saqueador", "en": "What people?", "es": "¿Qué gente?"},
		]},
		&"talk_kitchen_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_kitchen_4", "name": "Otro saqueador", "en": "...Right. What people.", "es": "…Ya. Qué gente."},
		]},
		&"talk_monkey_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_monkey_1", "name": "Ginés", "en": "They say he carries a monkey.", "es": "Dicen que lleva un mono."},
		]},
		&"talk_monkey_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_monkey_2", "name": "Blas", "en": "A monkey?", "es": "¿Un mono?"},
		]},
		&"talk_monkey_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_monkey_3", "name": "Ginés", "en": "On his shoulder. With a scarf. It threw a fruit in the face of the one at the tower.", "es": "En el hombro. Con bufanda. Al de la torre le tiró una fruta a la cara."},
		]},
		&"talk_monkey_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_monkey_4", "name": "Blas", "en": "And what did he do?", "es": "¿Y qué hizo?"},
		]},
		&"talk_monkey_5": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "soldier_talk_monkey_5", "name": "Ginés", "en": "He ate it. He says it was good.", "es": "Se la comió. Dice que estaba buena."},
		]},
	},
	&"narrator": {
		# Al morir Kael: el anciano se corrige. Una lista por acto (Story.death_event()); envejecen con la historia.
		&"player_death": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_death_1", "en": "No... no, that's not how it happened.", "es": "No… no fue así."},
			{"id": "narrator_death_2", "en": "Wait. Let me start again.", "es": "Espera. Déjame empezar de nuevo."},
			{"id": "narrator_death_3", "en": "No... I'm getting ahead of myself.", "es": "No… me estoy adelantando."},
		]},
		&"player_death_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_player_death_2_1", "en": "No... he did not fall there. Every version agrees on that. Almost every one.", "es": "No… él no cayó ahí. En eso coinciden todas las versiones. Casi todas."},
			{"id": "narrator_player_death_2_2", "en": "Hm. My memory is not what it was.", "es": "Mm. Mi memoria ya no es lo que era."},
		]},
		&"player_death_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_player_death_3_1", "en": "No. Let me tell it right, at least this once.", "es": "No. Deja que lo cuente bien, al menos esta vez."},
			{"id": "narrator_player_death_3_2", "en": "That is not how... no. Again.", "es": "No fue así… no. Otra vez."},
		]},
		&"player_death_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_player_death_4_1", "en": "I wish he had fallen there. No... that's not how it happened.", "es": "Ojalá hubiera caído ahí. No… no fue así."},
			{"id": "narrator_player_death_4_2", "en": "Let me rest a moment. Then I'll go on.", "es": "Déjame descansar un momento. Luego sigo."},
		]},
		# Narraciones de historia (Story.narrate): suenan una sola vez por partida. Ver docs/11_GUION.md.
		# Prólogo y campamento.
		&"story_prologue": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue", "en": "This is the story of a warrior who saved a kingdom. Or so the songs say.", "es": "Esta es la historia de un guerrero que salvó un reino. O eso dicen las canciones."},
		]},
		&"story_camp_first": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_camp_first", "en": "The warrior rested by the fire. He never slept well. Not even then.", "es": "El guerrero descansó junto al fuego. Nunca dormía bien. Ni siquiera entonces."},
		]},
		# Frank (escena de la red, FrankMeet; o si Kael pasa de largo).
		&"story_frank_meet": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_frank_meet", "en": "The warrior never learned to speak monkey. But that look... that look, he understood.", "es": "El guerrero nunca aprendió a hablar mono. Pero aquella mirada… aquella sí la entendió."},
		]},
		&"story_frank_left": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_frank_left", "en": "The warrior walked right past him. He was not proud of it. The monkey followed him anyway.", "es": "El guerrero pasó de largo. No se sintió orgulloso. El mono lo siguió igual."},
		]},
		# Escena del prólogo (PrologueScene), después de story_prologue.
		&"story_prologue_long": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_long", "en": "That one? It is long. And the night is cold. Come closer to the fire.", "es": "¿Esa? Es larga. Y la noche es fría. Acércate al fuego."},
		]},
		&"story_prologue_true": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_true", "en": "That is how everyone told it. Listen... and then you tell me.", "es": "Así la contaban todos. Escucha… y luego me lo dices tú."},
		]},
		&"story_prologue_city": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_city", "en": "That winter, in the capital, the bread came from the palace. Every morning. For everyone.", "es": "Aquel invierno, en la capital, el pan salía del palacio. Todas las mañanas. Para todos."},
		]},
		&"story_prologue_city_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_city_2", "en": "People said the Regent's name the way you say good morning.", "es": "La gente decía el nombre del Regente como quien dice buenos días."},
		]},
		&"story_prologue_cloth": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_cloth", "en": "The warrior knew that cloth well. He did not look at it twice.", "es": "El guerrero conocía bien aquella tela. No la miró dos veces."},
		]},
		&"story_prologue_six": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_six", "en": "It took him six.", "es": "Tardó seis."},
		]},
		&"story_prologue_order": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_order", "en": "It all began in the palace. To the warrior, it did not feel like an order. It felt like a promise.", "es": "Todo empezó en el palacio. Al guerrero no le pareció una orden. Le pareció una promesa."},
		]},
		&"story_prologue_summon": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_summon", "en": "They summoned the warrior at dawn. He had never stood so close to the Regent.", "es": "Llamaron al guerrero al amanecer. Nunca había estado tan cerca del Regente."},
		]},
		&"story_prologue_memory": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_memory", "en": "When he came home, the bed was empty. All he had left was the ribbon.", "es": "Cuando volvió a casa, la cama estaba vacía. Solo le quedó la cinta."},
		]},
		&"story_prologue_ribbon": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_ribbon", "en": "The warrior asked nothing more. He only looked at the ribbon on his wrist.", "es": "El guerrero no preguntó nada más. Solo miró la cinta de su muñeca."},
		]},
		&"story_prologue_end": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_end", "en": "His sister's ribbon. And at dawn, he set out for the Iron Pass.", "es": "La cinta de su hermana. Y al amanecer partió hacia el Paso de Hierro."},
		]},
		# Acto I: el Paso de Hierro.
		&"story_pass_village": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_pass_village", "en": "The village at the Iron Pass. The rebels had burned it. Everyone knew that.", "es": "La aldea del Paso de Hierro. Los rebeldes la habían quemado. Todos lo sabían."},
		]},
		&"story_pass_forest": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_pass_forest", "en": "Smoke rose above the trees. The warrior thought of his sister, and walked faster.", "es": "Sobre los árboles subía humo. El guerrero pensó en su hermana y apuró el paso."},
		]},
		&"story_pass_fortress": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_pass_fortress", "en": "The fortress gate. Behind it waited the Jailer and his chain.", "es": "La puerta de la fortaleza. Tras ella esperaban el Carcelero y su cadena."},
		]},
		&"story_bram_before": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_bram_before", "en": "They said the Jailer kept prisoners in the dark. They said a lot of things.", "es": "Decían que el Carcelero tenía prisioneros a oscuras. Decían muchas cosas."},
		]},
		&"story_bram_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_bram_after", "en": "The gate opened. People came out. He did not ask who they were.", "es": "El portón se abrió. Salió gente. Él no preguntó quiénes eran."},
		]},
		&"story_bram_key": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_bram_key", "en": "He left the key at the little window. The songs leave that part out.", "es": "Dejó la llave en el ventanuco. En las canciones, esa parte no sale."},
		]},
		&"story_varga_before": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_varga_before", "en": "Captain Varga. The finest blade of the rebellion. And the cruelest, they said.", "es": "La capitana Varga. La mejor espada de la rebelión. Y la más cruel, decían."},
		]},
		&"story_varga_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_varga_after", "en": "The Pass was free. The Regent's wagons rolled in the next morning. Free... yes.", "es": "El Paso quedó libre. Las caravanas del Regente entraron a la mañana siguiente. Libre… sí."},
		]},
		# Acto II: la Montaña Alta.
		&"story_mountain": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_mountain", "en": "The High Mountain. The villagers ran when they saw him. Fear of the war, I suppose.", "es": "La Montaña Alta. Los aldeanos huían al verlo. Miedo a la guerra, supongo."},
		]},
		&"story_mountain_start": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_mountain_start", "en": "After Varga, the warrior climbed. The smoke did not reach that high. Nobody told him why.", "es": "Después de Varga, el guerrero subió. Hasta allí no llegaba el humo. Nadie le explicó por qué."},
		]},
		&"story_mountain_bridge": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_mountain_bridge", "en": "They say she mended those bridges herself. Plank by plank. A strange thing for someone who wants nobody to cross.", "es": "Dicen que los puentes los arreglaba ella. Tabla por tabla. Raro, para alguien que no quiere que pase nadie."},
		]},
		&"story_mountain_healthy": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_mountain_healthy", "en": "There were no grey cloths on the doors. Kael thought they had hidden them. Yes... that is what he thought.", "es": "No había telas grises en las puertas. Kael pensó que las habían escondido. Sí… eso pensó."},
		]},
		# Lo que prometió en el prólogo, camino de Ilse (NarrationZone.by_vow).
		&"story_vow_stop": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_vow_stop", "en": "He told the Regent he would stop them. He did not say how.", "es": "Le dijo al Regente que los detendría. No le dijo cómo."},
		]},
		&"story_vow_end": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_vow_end", "en": "He promised the Regent he would finish them. And he was a man of his word.", "es": "Le prometió al Regente que acabaría con ellos. Y era hombre de palabra."},
		]},
		&"story_ilse_before": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_ilse_before", "en": "Ilse the Huntress guarded the mountain road. Against whom, he never asked.", "es": "Ilse, la Cazadora, vigilaba el camino de la montaña. Contra quién, él nunca lo preguntó."},
		]},
		&"story_ilse_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_ilse_after", "en": "The road was open. Others climbed it after him. Many others.", "es": "El camino quedó abierto. Otros subieron detrás de él. Muchos otros."},
		]},
		# Acto III: la Ciudad del Río.
		&"story_river": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_river", "en": "The River City. Its wells were sealed, with signs he did not stop to read.", "es": "La Ciudad del Río. Sus pozos estaban tapiados, con carteles que no se paró a leer."},
		]},
		&"story_orme_before": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_orme_before", "en": "The Engineer and his great machine. A weapon against the capital. That is what they told him.", "es": "El Ingeniero y su gran máquina. Un arma contra la capital. Eso le dijeron."},
		]},
		&"story_orme_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_orme_after", "en": "He did not read the letter on the Engineer's desk. No... he read it. He kept it.", "es": "No leyó la carta de la mesa del Ingeniero. No… sí la leyó. La guardó."},
		]},
		# Acto IV: la Frontera.
		&"story_frontier": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_frontier", "en": "The last cordon. No one knows anymore which part is true and which part is the song.", "es": "El último cordón. Ya nadie sabe qué parte es verdad y qué parte es canción."},
		]},
		&"story_aren_before": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_aren_before", "en": "General Aren did not draw his sword. He was waiting for him. He only wanted to talk.", "es": "El general Aren no desenvainó. Lo estaba esperando. Solo quería hablar."},
		]},
		# Los dos finales (epílogo junto a la fogata).
		&"story_ending_legend": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_ending_legend", "en": "The warrior saved the kingdom. That is what the songs say. I was that warrior. And I saved no one.", "es": "El guerrero salvó el reino. Eso dicen las canciones. Yo fui ese guerrero. Y no salvé a nadie."},
		]},
		&"story_ending_trial": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_ending_trial", "en": "I was that warrior. And at the end, I did the only thing left to me. I stopped obeying.", "es": "Yo fui ese guerrero. Y al final hice lo único que me quedaba: dejé de obedecer."},
		]},
		# Acto III: lo que se ve por el camino.
		&"story_river_work": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_river_work", "en": "Everything worked in that city. The mills, the canals, the bells for the water. He found it... suspicious.", "es": "En aquella ciudad todo funcionaba. Los molinos, los canales, la campana del agua. A él le pareció… sospechoso."},
		]},
		&"story_river_wells": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_river_wells", "en": "Clean water, the signs said. Do not touch. He thought it was a threat. It was... no. Let me go on.", "es": "Agua limpia, decían los carteles. No tocar. Él creyó que era una amenaza. Era… no. Déjame seguir."},
		]},
		&"story_river_water": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_river_water", "en": "The water came down brown that afternoon. From the rain, they said. It had not rained.", "es": "Aquella tarde el agua bajó marrón. Por la lluvia, dijeron. No había llovido."},
		]},
		# Acto IV: por el camino, y las escenas de los dos finales (docs/20).
		&"story_frontier_halt": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_frontier_halt", "en": "They asked him to lower his sword. He had been given many orders. Nobody had ever asked him.", "es": "Le pidieron que bajara la espada. Le habían ordenado muchas cosas. Pedir… nadie le había pedido nunca nada."},
		]},
		&"story_frontier_shelter": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_frontier_shelter", "en": "Behind that wall there was... people. Only people. Eating soup.", "es": "Detrás de aquella muralla había… gente. Solo gente. Comiendo sopa."},
		]},
		&"story_legend_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_legend_1", "en": "The Regent came in through the gate the warrior had opened. Behind him, the wagons. And behind the wagons, the fever.", "es": "El Regente entró por la puerta que el guerrero había abierto. Detrás de él, los carros. Y detrás de los carros, la fiebre."},
		]},
		&"story_legend_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_legend_2", "en": "They gave him a medal. In a very large hall. There was no one in it.", "es": "Le dieron una medalla. En una sala muy grande. No había nadie."},
		]},
		&"story_legend_home": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_legend_home", "en": "He left the medal on the bed. It weighed so little that it made no mark.", "es": "Dejó la medalla encima de la cama. Pesaba tan poco que no dejó marca."},
		]},
		&"story_legend_fire": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_legend_fire", "en": "And so the kingdom was saved. And the warrior went home, and... no. There was no one at home.", "es": "Y así se salvó el reino. Y el guerrero volvió a su casa, y… no. En su casa no había nadie."},
		]},
		&"story_trial_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_trial_1", "en": "There was no battle. That is why there is no song.", "es": "No hubo batalla. Por eso no hay ninguna canción."},
		]},
		&"story_trial_proof": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_trial_proof", "en": "Aren took the proof to the capital, on foot. The nobles read it. One by one, they stopped looking at the Regent.", "es": "Aren llevó las pruebas a la capital, a pie. Los nobles las leyeron. Uno a uno, dejaron de mirar al Regente."},
		]},
		&"story_trial_word": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_trial_word", "en": "There were no papers. So Aren took the warrior. And the warrior talked for a whole day, and hid nothing.", "es": "No había papeles. Así que Aren llevó al guerrero. Y el guerrero habló un día entero, y no se calló nada."},
		]},
		&"story_trial_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_trial_2", "en": "Then they judged him, too. He said yes to everything. It was nine years.", "es": "Después lo juzgaron a él. Dijo que sí a todo. Fueron nueve años."},
		]},
		&"story_trial_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_trial_3", "en": "When he came out, he asked for work in a lazaret. He washed blankets. He boiled the bandages twice.", "es": "Al salir pidió trabajo en un lazareto. Lavaba mantas. Hervía las vendas dos veces."},
		]},
		&"story_trial_name": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_trial_name", "en": "A woman asked him who he was. He told her. She looked at him for a while. Then she took the other end of the blanket.", "es": "Una mujer le preguntó quién era. Se lo dijo. Ella se quedó mirándolo. Luego le sujetó la otra punta de la manta."},
		]},
		&"story_trial_end": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_trial_end", "en": "Sit down, then. It is a long one.", "es": "Siéntate, entonces. Es larga."},
		]},
		# La primera vez que descansa en cada fogata (Campfire.memory). La de la aldea es story_camp_first.
		&"story_camp_hunters": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_camp_hunters", "en": "That night Frank combed his hair, looking for fleas. He found none. He went on looking.", "es": "Aquella noche Frank le revisó el pelo buscando pulgas. No encontró ninguna. Siguió buscando igual."},
		]},
		&"story_camp_fort": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_camp_fort", "en": "Before going up to Varga he cleaned his sword. Twice. It was already clean.", "es": "Antes de subir a por Varga limpió la espada. Dos veces. Ya estaba limpia."},
		]},
		&"story_camp_peaks": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_camp_peaks", "en": "It was snowing. His sister never saw the snow. He kept a little in his hand, to show her. ...It melted, of course.", "es": "Nevaba. Su hermana nunca vio la nieve. Él se guardó un poco en la mano, para enseñársela. …Se derritió, claro."},
		]},
		&"story_camp_refuge": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_camp_refuge", "en": "Someone had left firewood by that fire. Dry. Nobody said who. He used it, and did not ask.", "es": "Alguien había dejado leña junto a aquella fogata. Seca. Nadie dijo quién. Él la usó, y no preguntó."},
		]},
		&"story_camp_aqueduct": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_camp_aqueduct", "en": "The water ran all night above him. Clean. It was the last night he slept straight through.", "es": "El agua corría toda la noche por encima de él. Limpia. Fue la última noche que durmió seguido."},
		]},
		&"story_camp_plaza": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_camp_plaza", "en": "He washed his hands at the well. A woman made room for him in the queue. She wished him good night.", "es": "Se lavó las manos en el pozo. Una mujer le hizo sitio en la cola. Le dio las buenas noches."},
		]},
		&"story_camp_carts": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_camp_carts", "en": "The wheels had cut that road as deep as a ditch. So many carts. He counted the tracks until he fell asleep.", "es": "Las ruedas habían dejado aquel camino hondo como una zanja. Tantos carros. Contó las huellas hasta dormirse."},
		]},
		&"story_camp_last": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_camp_last", "en": "It was his last campfire as a soldier. Frank did not make a sound all night. Neither did he.", "es": "Fue su última fogata de soldado. Frank no chilló en toda la noche. Él tampoco dijo nada."},
		]},
		&"story_prologue_obey": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_obey", "en": "Nobody ever saw him take one step back.", "es": "Nadie lo vio nunca dar un paso atrás."},
		]},
		&"story_prologue_well": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_well", "en": "And at midday everyone went down to the old well with their buckets. As always.", "es": "Y a mediodía bajaban todos con los cubos al pozo viejo. Como siempre."},
		]},
		# «story_prologue_summon» (la de arriba) ya no se dice en el prólogo: contradice la escena de la guardia.
		&"story_prologue_door": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_door", "en": "They summoned the warrior at dawn. He had guarded that door for many nights. He had never walked through it.", "es": "Llamaron al guerrero al amanecer. Había guardado aquella puerta muchas noches. Nunca la había cruzado."},
		]},
		&"story_prologue_watch": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_watch", "en": "Four nights he stood guard on those steps. It snowed on all four.", "es": "Cuatro noches estuvo de guardia en aquellos escalones. Nevó las cuatro."},
		]},
		&"story_prologue_thanked": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_thanked", "en": "He thanked him.", "es": "Le dio las gracias."},
		]},
		&"story_prologue_told": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_told", "en": "She asked him not to.", "es": "Ella le pidió que no entrara."},
		]},
		&"story_prologue_could": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_could", "en": "…Yes. He could have.", "es": "…Sí. Podía."},
		]},
		&"story_prologue_floor": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_floor", "en": "That night he went home. Since she was gone he slept in the hallway, on the floor. He did not dare unmake the bed.", "es": "Aquella noche volvió a casa. Desde que ella faltaba dormía en el pasillo, en el suelo. No se atrevía a deshacer la cama."},
		]},
		&"story_prologue_candle": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_candle", "en": "This time he went in. He lit her candle, and laid the sword where she used to sleep.", "es": "Esta vez entró. Encendió la vela de ella y dejó la espada donde ella dormía."},
		]},
		&"story_prologue_leave": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_leave", "en": "At dawn he picked it up again. The candle he left burning.", "es": "Al amanecer la volvió a coger. La vela la dejó encendida."},
		]},
		&"story_prologue_stone": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_prologue_stone", "en": "The warrior carried it with him, the way you carry a pebble in your boot.", "es": "Al guerrero se le quedó dentro, como una piedrecita en la bota."},
		]},
		&"story_bram_bed": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_bram_bed", "en": "By the door there was a straw bed. He slept there, on the ground. On the outside.", "es": "Junto a la puerta había un jergón. Dormía ahí, en el suelo. Por fuera."},
		]},
		&"story_varga_ribbon": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_varga_ribbon", "en": "On her wrist she wore a blue ribbon, an old one. The same as his. The warrior saw it. He said nothing.", "es": "En la muñeca llevaba una cinta azul, vieja. Igual que la de él. El guerrero la vio. No dijo nada."},
		]},
		&"story_ilse_count": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_ilse_count", "en": "That night, no one counted the children.", "es": "Aquella noche nadie contó a los niños."},
		]},
		&"story_orme_cup": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_orme_cup", "en": "A tin cup hung from his belt. Every morning he drank the water first, before anyone.", "es": "Del cinto le colgaba un vaso. Todas las mañanas bebía él primero, antes que nadie."},
		]},
		&"story_legend_houses": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_legend_houses", "en": "In spring they wrote down the empty houses. They fit on one page.", "es": "En primavera apuntaron las casas vacías. Cabían en una página."},
		]},
		&"story_trial_regent": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_trial_regent", "en": "No one shouted at the Regent. They took away his seal, and left him the chair.", "es": "Al Regente nadie le gritó. Le quitaron el sello y le dejaron la silla."},
		]},
		&"story_frontier_song": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "narrator_story_frontier_song", "en": "That night the warrior heard someone singing on the other side of the wall. A lullaby. It was the one Lira used to sing. Everyone sings it.", "es": "Aquella noche el guerrero oyó cantar a alguien al otro lado de la muralla. Una canción de cuna. Era la que cantaba Lira. La canta todo el mundo."},
		]},
	},
	# El Regente Malcor: solo habla en las escenas (no está en el nivel).
	# El Regente (prólogo, versión 2): cálido, cercano, nunca dice "curar".
	&"regent": {
		# Sus cartas (SealedLetter): cada una, más corta y más fría.
		&"letter_varga": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_letter_varga", "en": "Kael. I knew I could count on you. The Pass is open, and I will sleep better tonight thanks to you. Ilse remains, in the mountains. Keep warm.", "es": "Kael: sabía que podía contar contigo. El Paso está abierto, y esta noche dormiré mejor gracias a ti. Queda Ilse, en la montaña. Abrígate."},
		]},
		&"letter_ilse": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_letter_ilse", "en": "Kael. The mountain is open. Good. The wagons are already climbing. Go on to the river, and do not delay.", "es": "Kael: la montaña está abierta. Bien. Los carros ya suben. Sigue hasta el río y no te demores."},
		]},
		&"prologue_rise": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_rise", "en": "Rise, Kael. You don't kneel here. Not today.", "es": "Levántate, Kael. Aquí no te arrodillas. Hoy no."},
		]},
		&"prologue_lira": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_lira", "en": "I heard about Lira. I'm sorry. Truly. The fever doesn't care whose daughter she was.", "es": "Supe lo de Lira. Lo siento. De verdad. A la fiebre no le importa de quién era hija."},
		]},
		&"prologue_duty": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_duty", "en": "You were on watch that week. Here, for me. I have not forgotten it, Kael.", "es": "Aquella semana estabas de guardia. Aquí, por mí. Eso no se me olvida, Kael."},
		]},
		&"prologue_fear": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_fear", "en": "Fear did. When no one rules, fear does.", "es": "El miedo. Cuando no manda nadie, manda el miedo."},
		]},
		&"prologue_loved": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_loved", "en": "I loved them all. That is why I ask you, and not an army.", "es": "Los quise a todos. Por eso te lo pido a ti, y no a un ejército."},
		]},
		&"prologue_sword": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_sword", "en": "Take it. It was my father's. He used to say it weighs less if you ask it no questions.", "es": "Toma. Era de mi padre. Decía que pesa menos si uno no le hace preguntas."},
		]},
		&"prologue_grief": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_grief", "en": "I have buried people this winter, too.", "es": "Yo también he enterrado a gente este invierno."},
		]},
		&"prologue_hope": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_hope", "en": "There is a way no one else loses their Lira. The fever travels with people. Five of them hold the roads, and let no help through.", "es": "Hay una forma de que nadie más pierda a su Lira. La fiebre viaja con la gente. Hay cinco que cierran los caminos y no dejan pasar la ayuda."},
		]},
		&"prologue_bram": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_bram", "en": "Bram. A huge man. A good one, once. Now he guards a door, and lets no one out.", "es": "Bram. Un hombre enorme. Y bueno, en otro tiempo. Ahora guarda una puerta y no deja salir a nadie."},
		]},
		&"prologue_varga": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_varga", "en": "Varga. The finest captain I ever had. Something broke in her, up at the Pass. They say she burns villages.", "es": "Varga. La mejor capitana que tuve. Algo se le torció en el Paso. Dicen que quema aldeas."},
		]},
		&"prologue_ilse": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_ilse", "en": "Ilse hunts in the mountains. The messengers I send up there... don't come back.", "es": "Ilse caza en la montaña. Los mensajeros que envío allí… no vuelven."},
		]},
		&"prologue_orme": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_orme", "en": "Orme. The cleverest engineer in the kingdom. He holds the river dam in his hands.", "es": "Orme. El ingeniero más listo del reino. Tiene la presa del río en sus manos."},
		]},
		&"prologue_aren": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_aren", "en": "And Aren. Him... you will meet at the end.", "es": "Y Aren. A ese… lo conocerás al final."},
		]},
		&"prologue_vow_stop": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_vow_stop", "en": "Stop them. Yes. Do whatever is necessary, Kael. I trust your judgement.", "es": "Detenerlos. Sí. Haz lo que sea necesario, Kael. Confío en tu juicio."},
		]},
		&"prologue_vow_end": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_vow_end", "en": "Let them suffer no more than they must. I trust you, Kael.", "es": "Que no sufran más de lo necesario. Confío en ti, Kael."},
		]},
		# Acto III: la carta tras Orme, y la que le escribió a él (está en su oficina).
		&"letter_orme": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_letter_orme", "en": "Kael. Is his banner down?", "es": "Kael: ¿ha caído ya su estandarte?"},
		]},
		&"orme_offer": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_orme_offer", "en": "Orme. Open the dam and go. There is gold for you and for your people. The city will have to manage.", "es": "Orme: abre la presa y márchate. Hay oro para ti y para los tuyos. La ciudad tendrá que arreglárselas."},
		]},
		# Final "La leyenda": la medalla.
		&"legend_thanks": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_legend_thanks", "en": "The kingdom thanks you, Kael. Rest. Tomorrow there will be work.", "es": "El reino te da las gracias, Kael. Descansa. Mañana habrá trabajo."},
		]},
		&"prologue_watch": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_watch", "en": "Four nights, they tell me. Is there no one waiting for you?", "es": "Cuatro noches, me han dicho. ¿No tienes a nadie esperándote?"},
		]},
		&"prologue_where": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_where", "en": "…A fever. Where does she live?", "es": "…Fiebre. ¿Dónde vive?"},
		]},
		&"prologue_two": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_prologue_two", "en": "Two more nights, Kael. Then you go to her, and you take my own physician. You have my word.", "es": "Dos noches más, Kael. Luego vas con ella y te llevas a mi médico. Tienes mi palabra."},
		]},
		&"road_thin": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_road_thin", "en": "Kael. You have grown thin. Eat something, please.", "es": "Kael. Has adelgazado. Come algo, por favor."},
		]},
		&"road_long": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_road_long", "en": "One left. How long will you need?", "es": "Queda uno. ¿Cuánto tardarás?"},
		]},
		&"road_noon": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_road_noon", "en": "Tomorrow at noon these wagons must be on the other side.", "es": "Mañana al mediodía estos carros tienen que estar al otro lado."},
		]},
		&"road_help": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_road_help", "en": "Help. ...I told you that already, did I not?", "es": "Ayuda. …Ya te lo dije, ¿no?"},
		]},
		&"road_orme": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_road_orme", "en": "I offered him a way out. He was a clever man. You are a loyal one. That is better.", "es": "Le ofrecí una salida. Era un hombre listo. Tú eres un hombre leal. Es mejor."},
		]},
		&"road_aren": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "regent_road_aren", "en": "Do not talk to Aren. He talks very well.", "es": "Con Aren no hables. Habla muy bien."},
		]},
	},
	# Kael en las escenas (voz no posicional, como el narrador).
	&"kael_scene": {
		&"memory_open": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_memory_open", "en": "Lira. It's me. Open the door.", "es": "Lira. Soy yo. Abre."},
		]},
		&"memory_orders": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_memory_orders", "en": "I have to go. Five days. Those are the orders.", "es": "Me tengo que ir. Cinco días. Son órdenes."},
		]},
		&"memory_always": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_memory_always", "en": "Always.", "es": "Siempre."},
		]},
		&"prologue_who": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_prologue_who", "en": "Who told them to close the roads?", "es": "¿Quién les mandó cerrarlos?"},
		]},
		&"prologue_knew": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_prologue_knew", "en": "You knew them all.", "es": "Los conocéis a todos."},
		]},
		&"prologue_farewell": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_prologue_farewell", "en": "For the fever to end.", "es": "Que se acabe la fiebre."},
		]},
		&"prologue_need": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_prologue_need", "en": "What do you need of me, my lord?", "es": "¿Qué necesitáis de mí, mi señor?"},
		]},
		&"prologue_promise": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_prologue_promise", "en": "I promise.", "es": "Lo prometo."},
		]},
		&"prologue_choice_stop": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_prologue_choice_stop", "en": "I will stop them, my lord.", "es": "Los detendré, mi señor."},
		]},
		&"prologue_choice_end": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_prologue_choice_end", "en": "I will put an end to them.", "es": "Acabaré con ellos."},
		]},
		&"varga_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_varga_1", "en": "The Regent says you burn villages.", "es": "El Regente dice que quemáis aldeas."},
		]},
		# Conversación con Varga ampliada (aviso del jugador, 2026-11-11: la razón para luchar era muy vaga). Kael
		# cree de verdad que ella deja morir a la gente: los carros del Regente traen grano y médicos, y ella
		# los manda de vuelta. Y lleva su herida: Lira murió de esta misma fiebre y nadie fue a ayudarla.
		&"varga_1b": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_varga_1b", "en": "It's closed because you close it. His wagons bring grain and physicians, and you turn them back while those people die behind your grey cloths.", "es": "Está cerrado porque tú lo cierras. Sus carros traen grano y médicos, y tú los mandas de vuelta mientras esa gente se muere detrás de tus telas grises."},
		]},
		&"varga_1c": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_varga_1c", "en": "I don't need him to. My sister died of this same fever. Nobody came for her. I won't let you make anyone else wait.", "es": "No necesito que me lo diga. Mi hermana murió de esta misma fiebre. Nadie vino a ayudarla. No dejaré que hagas esperar a nadie más."},
		]},
		&"varga_name": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_varga_name", "en": "...Lira.", "es": "…Lira."},
		]},
		&"varga_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_varga_2", "en": "I have my orders.", "es": "Tengo mis órdenes."},
		]},
		# Acto II: con Dov, junto al fuego, y con Ilse.
		&"dov_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_dov_1", "en": "Did you bring the order?", "es": "¿Traes la orden?"},
		]},
		&"dov_1b": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_dov_1b", "en": "And you lost them.", "es": "Y los perdiste."},
		]},
		&"dov_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_dov_2", "en": "They must be hiding the sick.", "es": "Estarán escondiendo a los enfermos."},
		]},
		&"dov_truth": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_dov_truth", "en": "No. I have not seen it.", "es": "No. No lo he visto."},
		]},
		&"dov_orders": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_dov_orders", "en": "We follow orders.", "es": "Cumplimos órdenes."},
		]},
		&"ilse_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_ilse_1", "en": "Where are they?", "es": "¿Dónde están?"},
		]},
		&"ilse_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_ilse_2", "en": "The Regent says you hunt them.", "es": "El Regente dice que los cazas."},
		]},
		&"ilse_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_ilse_3", "en": "Step away from the road.", "es": "Apártate del camino."},
		]},
		&"ilse_3c": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_ilse_3c", "en": "Are any of them yours?", "es": "¿Alguno es tuyo?"},
		]},
		&"ilse_3b": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_ilse_3b", "en": "In the capital there are many missing.", "es": "En la capital faltan muchos."},
		]},
		&"frank_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_frank_1", "en": "Go on. Back to your own kind.", "es": "Anda, vete. Vuelve con los tuyos."},
		]},
		&"frank_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_frank_2", "en": "...Do as you like.", "es": "…Haz lo que quieras."},
		]},
		# Acto III: con Orme.
		&"orme_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_orme_1", "en": "That machine is aimed at the capital.", "es": "Esa máquina apunta a la capital."},
		]},
		&"orme_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_orme_2", "en": "Open the dam.", "es": "Abre la presa."},
		]},
		&"orme_2c": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_orme_2c", "en": "I did not come to drink.", "es": "No he venido a beber."},
		]},
		&"orme_2b": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_orme_2b", "en": "And you keep it behind a war machine.", "es": "Y la guardas detrás de una máquina de guerra."},
		]},
		# Acto IV: ante el libro y ante Aren.
		&"register_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_register_1", "en": "Lira. Daughter of Doran. ...Inside the walls.", "es": "Lira. Hija de Doran. …Dentro de las murallas."},
		]},
		&"register_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_register_2", "en": "A month. A month before they closed anything.", "es": "Un mes. Un mes antes de que cerraran nada."},
		]},
		&"aren_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_aren_1", "en": "The Regent wants your banner.", "es": "El Regente quiere tu estandarte."},
		]},
		&"aren_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_aren_2", "en": "You closed the roads. My sister died waiting for help.", "es": "Cerraste los caminos. Mi hermana murió esperando ayuda."},
		]},
		&"aren_knows": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_aren_knows", "en": "...A month later. You closed them a month later.", "es": "…Un mes después. Los cerraste un mes después."},
		]},
		&"aren_silent": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_aren_silent", "en": "That does not matter now.", "es": "Eso ya no importa."},
		]},
		&"aren_raise": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_aren_raise", "en": "It is too late for me to go home.", "es": "Ya es tarde para que yo vuelva a casa."},
		]},
		&"aren_lower": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_aren_lower", "en": "I am tired, General.", "es": "Estoy cansado, general."},
		]},
		&"aren_proof": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_aren_proof", "en": "Take it. It has names. And his seal.", "es": "Toma. Tiene nombres. Y su sello."},
		]},
		&"aren_word": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_aren_word", "en": "I have no proof. I have what I did.", "es": "No tengo pruebas. Tengo lo que hice."},
		]},
		# Junto al fuego, con Frank (CampTalk): el único a quien le habla así.
		&"camp_1_k": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_1", "en": "You left home too?", "es": "¿Tú también te fuiste de casa?"},
		]},
		&"camp_2_k": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_2", "en": "Lira would have given you a name in one minute.", "es": "Lira te habría puesto nombre en un minuto."},
		]},
		&"camp_2_k2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_2_b", "en": "...Something silly.", "es": "…Uno tonto."},
		]},
		&"camp_3_k": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_3", "en": "You did not sleep either.", "es": "Tú tampoco has dormido."},
		]},
		&"camp_4_k": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_4", "en": "I have not seen one sick person up here.", "es": "Aquí arriba no he visto ni un enfermo."},
		]},
		&"camp_4_k2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_4_b", "en": "...It should be.", "es": "…Debería serlo."},
		]},
		&"camp_5_k": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_5", "en": "She used to say I snore.", "es": "Ella decía que ronco."},
		]},
		&"camp_6_k": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_6", "en": "The Regent said he trusted my judgement.", "es": "El Regente dijo que confiaba en mi juicio."},
		]},
		&"camp_7_k": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_7", "en": "They made room for me in the water queue.", "es": "Me hicieron sitio en la cola del agua."},
		]},
		&"camp_7_k2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_7_b", "en": "No. They do not.", "es": "No. No lo saben."},
		]},
		&"camp_8_k": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_8", "en": "When this is over, where will you go?", "es": "Cuando esto acabe, ¿adónde irás?"},
		]},
		&"camp_9_k": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_9", "en": "You could leave now. I would understand.", "es": "Podrías irte ahora. Lo entendería."},
		]},
		&"path_pine_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_pine_1", "en": "Before me, who looked after you?", "es": "Antes de mí, ¿quién te cuidaba?"},
		]},
		&"path_pine_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_pine_3", "en": "What became of her?", "es": "¿Y qué fue de ella?"},
		]},
		&"path_fort_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_fort_2", "en": "No.", "es": "No."},
		]},
		&"path_fort_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_fort_4", "en": "...Sorry.", "es": "…Perdona."},
		]},
		&"path_scarf_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_scarf_1", "en": "Stop chewing the scarf.", "es": "Deja de morder la bufanda."},
		]},
		&"path_scarf_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_scarf_3", "en": "It's wet.", "es": "Está mojada."},
		]},
		&"path_mill_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_mill_2", "en": "You have been complaining since the Pass.", "es": "Llevas quejándote desde el Paso."},
		]},
		&"path_cook_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_cook_2", "en": "Is it her?", "es": "¿Es ella?"},
		]},
		&"path_cook_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_cook_4", "en": "We'll keep looking.", "es": "Seguiremos mirando."},
		]},
		&"path_climb_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_climb_1", "en": "You can see the whole village from here.", "es": "Desde aquí se ve toda la aldea."},
		]},
		&"path_climb_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_climb_3", "en": "From far away it doesn't smell of smoke.", "es": "De lejos no huele a humo."},
		]},
		&"path_falls_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_falls_1", "en": "Meltwater. It comes down from the High Mountain.", "es": "Agua de deshielo. Baja de la Montaña Alta."},
		]},
		&"path_falls_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_falls_3", "en": "It shows.", "es": "Se nota."},
		]},
		&"path_snow_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_snow_1", "en": "Snow. Hold on to the scarf.", "es": "Nieve. Agárrate a la bufanda."},
		]},
		&"path_snow_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_snow_3", "en": "No.", "es": "No."},
		]},
		&"path_bridge_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_bridge_1", "en": "New planks. New rope. Somebody looks after this.", "es": "Tablas nuevas. Cuerda nueva. Alguien cuida esto."},
		]},
		&"path_bridge_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_bridge_3", "en": "…Why mend it, then?", "es": "…¿Y entonces para qué lo arregla?"},
		]},
		&"path_icefall_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_icefall_1", "en": "The water stopped halfway down.", "es": "El agua se quedó quieta a medio caer."},
		]},
		&"path_icefall_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_icefall_3", "en": "Lira would say it is thinking.", "es": "Lira diría que está pensando."},
		]},
		&"path_high_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_high_1", "en": "If she hunted messengers, there would be something. A bag. A boot.", "es": "Si cazara mensajeros, quedaría algo. Una bolsa. Una bota."},
		]},
		&"path_high_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_high_3", "en": "…Quiet, now.", "es": "…Ahora, silencio."},
		]},
		&"path_canal_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_canal_1", "en": "Buckets, bricks, rope. I haven't seen a single weapon.", "es": "Cubos, ladrillos, cuerda. No he visto ni un arma."},
		]},
		&"path_canal_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_canal_3", "en": "Hush.", "es": "Anda, calla."},
		]},
		&"path_wells_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_wells_1", "en": "Clean water, on every sign.", "es": "Agua limpia, en todos los carteles."},
		]},
		&"path_wells_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_wells_3", "en": "Nothing. That is what's strange.", "es": "Nada. Eso es lo raro."},
		]},
		&"path_dam_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_dam_1", "en": "He said it was a weapon.", "es": "Me dijo que era un arma."},
		]},
		&"path_dam_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_dam_3", "en": "I see a dam. With people living under it.", "es": "Veo una presa. Con gente viviendo debajo."},
		]},
		&"path_carts_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_carts_1", "en": "Cart tracks. All of them going in.", "es": "Huellas de carros. Todas de ida."},
		]},
		&"path_carts_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_carts_3", "en": "There aren't any.", "es": "No hay."},
		]},
		&"prologue_sister": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_prologue_sister", "en": "My sister, my lord. She has a fever.", "es": "A mi hermana, mi señor. Tiene fiebre."},
		]},
		&"prologue_street": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_prologue_street", "en": "On the street of the old well.", "es": "En la calle del pozo viejo."},
		]},
		&"prologue_thanks": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_prologue_thanks", "en": "Thank you, my lord.", "es": "Gracias, mi señor."},
		]},
		&"prologue_sent": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_scene_prologue_sent", "en": "Did they throw you out?", "es": "¿Os echaron?"},
		]},
		&"bram_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_bram_1", "en": "Open that door.", "es": "Abre esa puerta."},
		]},
		&"bram_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_bram_2", "en": "You have them locked in.", "es": "Los tienes encerrados."},
		]},
		&"bram_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_bram_3", "en": "Give me the key.", "es": "Dame la llave."},
		]},
		&"after_bram": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_after_bram", "en": "It is over. No one is locking you in now.", "es": "Ya está. Ya no os encierra nadie."},
		]},
		&"after_ilse": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_after_ilse", "en": "Come on, Frank.", "es": "Vamos, Frank."},
		]},
		&"after_orme": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_after_orme", "en": "One left.", "es": "Queda uno."},
		]},
		&"road_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_road_1", "en": "One left, my lord.", "es": "Queda uno, mi señor."},
		]},
		&"road_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_road_2", "en": "...I do not know.", "es": "…No lo sé."},
		]},
		&"road_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_road_3", "en": "What are they carrying?", "es": "¿Qué llevan?"},
		]},
		&"road_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_road_4", "en": "You offered Orme gold.", "es": "A Orme le ofrecisteis oro."},
		]},
		&"soup_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_soup_1", "en": "No.", "es": "No."},
		]},
		&"soup_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_soup_2", "en": "My sister.", "es": "Mi hermana."},
		]},
		&"path_ribbon_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_ribbon_2", "en": "I saw it.", "es": "Ya la he visto."},
		]},
		&"camp_10_k2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_camp_10_b", "en": "We have to go.", "es": "Hay que ir."},
		]},
		# Lo que le dicen a Frank y lo que él contesta (FrankChat), y charlas nuevas.
		&"fan_child_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_fan_child_3", "en": "...I still do not know.", "es": "…Todavía no lo sé."},
		]},
		&"fan_child_after_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_fan_child_after_3", "en": "Another day, he says.", "es": "Otro día, dice."},
		]},
		&"fan_river_queue_1_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_fan_river_queue_1_3", "en": "You said you do not take baths.", "es": "Dijiste que no te bañabas."},
		]},
		&"fan_shelter_girl_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_fan_shelter_girl_2", "en": "Frank.", "es": "Frank."},
		]},
		&"path_rope_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_rope_1", "en": "You still have the rope on your ankle. Shall I cut it?", "es": "Aún llevas la cuerda en el tobillo. ¿Te la corto?"},
		]},
		&"path_rope_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_rope_3", "en": "It is a piece of rope.", "es": "Es un trozo de cuerda."},
		]},
		&"path_rope_alone_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_rope_alone_1", "en": "You still have the rope on your ankle.", "es": "Aún llevas la cuerda en el tobillo."},
		]},
		&"path_rope_alone_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_rope_alone_3", "en": "...I should have stopped.", "es": "…Tenía que haberme parado."},
		]},
		&"path_leaf_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_leaf_1", "en": "You have a leaf in your hair.", "es": "Tienes una hoja en el pelo."},
		]},
		&"path_leaf_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_leaf_3", "en": "...It suits you.", "es": "…Te queda bien."},
		]},
		&"path_weight_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_weight_2", "en": "Less than you.", "es": "Menos que tú."},
		]},
		&"path_weight_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "kael_path_weight_4", "en": "...Yes.", "es": "…Sí."},
		]},
	},
	# Lira, la hermana de Kael, de niña (el recuerdo del prólogo).
	&"lira": {
		&"memory_stay": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "lira_memory_stay", "en": "Don't come in. If you come in, you take it with you.", "es": "No entres. Si entras, te la llevas tú."},
		]},
		&"memory_worn": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "lira_memory_worn", "en": "It's always orders. ...Are you wearing it?", "es": "Siempre son órdenes. …¿La llevas puesta?"},
		]},
		&"memory_then": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "lira_memory_then", "en": "Then you'll come back.", "es": "Entonces vuelves."},
		]},
		&"memory_promise": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "lira_memory_promise", "en": "So you come back. Promise me.", "es": "Para que vuelvas. Prométemelo."},
		]},
	},
	# La Capitana Varga (jefa del Paso de Hierro). Duelista: segura, cortante, cansada de la guerra.
	&"varga": {
		&"spot": {"chance": 1.0, "cooldown": 5.0, "lines": [
			{"id": "varga_spot_1", "en": "So the Regent finally sent his hound. Draw, then.", "es": "Así que el Regente por fin envió a su perro. Desenvaina, entonces."},
			{"id": "varga_spot_2", "en": "You're far from the capital, soldier. You should have stayed there.", "es": "Estás lejos de la capital, soldado. Deberías haberte quedado allí."},
		]},
		&"attack": {"chance": 0.5, "cooldown": 0.7, "lines": [
			{"id": "varga_attack_1", "say": "Hah!", "effort": "short sharp exhale, adult woman, swift sword strike"},
			{"id": "varga_attack_2", "say": "Hup!", "effort": "quick clipped grunt, adult woman, fencing lunge"},
			{"id": "varga_attack_3", "say": "Hyah!", "effort": "light fierce cry, adult woman, fast slash"},
		]},
		&"danger": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "varga_danger_1", "say": "Haaah!", "effort": "fierce battle shout, adult woman, before a powerful lunge"},
		]},
		&"hurt": {"chance": 0.7, "cooldown": 0.6, "lines": [
			{"id": "varga_hurt_1", "say": "Ugh!", "effort": "pained grunt, adult woman, struck by a blade"},
			{"id": "varga_hurt_2", "say": "Ah!", "effort": "sharp gasp of pain, adult woman"},
		]},
		&"broken": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "varga_broken_1", "say": "Hah... hah...", "effort": "out of breath, adult woman losing her balance"},
		]},
		# Escena antes del duelo (VargaIntro).
		&"intro_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "varga_intro_1", "en": "Stop there. Nobody crosses this pass. Not with a seal, not with grain, not with tears.", "es": "Alto ahí. Este paso no lo cruza nadie. Ni con sello, ni con grano, ni con lágrimas."},
		]},
		&"intro_1b": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "varga_intro_1b", "en": "I have burned many things this winter. I do not regret a single one.", "es": "He quemado muchas cosas este invierno. No me arrepiento de ninguna."},
		]},
		&"intro_2b": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "varga_intro_2b", "en": "Then you know what it is to stand on the wrong side of a door. This one stays shut.", "es": "Entonces sabes lo que es quedarse al otro lado de una puerta. Esta sigue cerrada."},
		]},
		&"intro_name": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "varga_intro_name", "en": "What was her name?", "es": "¿Cómo se llamaba?"},
		]},
		&"intro_name_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "varga_intro_name_2", "en": "Lira. ...I will not forget it. I am good with names.", "es": "Lira. …No se me va a olvidar. Se me dan bien los nombres."},
		]},
		&"intro_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "varga_intro_2", "en": "Such a hurry, those wagons. Have you never wondered why?", "es": "Qué prisa tienen esos carros. ¿Nunca te has preguntado por qué?"},
		]},
		&"intro_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "varga_intro_3", "en": "And I have mine. I gave them to myself. Draw.", "es": "Y yo las mías. Me las di yo sola. Desenvaina."},
		]},
		&"phase": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "varga_phase_1", "en": "Not yet. Look at the smoke, soldier. Ask yourself what we are burning.", "es": "Todavía no. Mira el humo, soldado. Pregúntate qué estamos quemando."},
		]},
		&"death": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "varga_death_1", "en": "He told you we burned villages? Look at the smoke... look at what we burn.", "es": "¿Te dijo que quemábamos aldeas? Mira el humo… mira qué quemamos."},
		]},
		&"victory": {"chance": 1.0, "cooldown": 10.0, "lines": [
			{"id": "varga_victory_1", "en": "Stay down. You don't know what you're doing.", "es": "No te levantes. No sabes lo que haces."},
			{"id": "varga_victory_2", "en": "Go home. Tell him the Pass is closed.", "es": "Vuelve a casa. Dile que el Paso está cerrado."},
		]},
		# A Kael le queda poca vida: ninguno de ellos quiere matarlo.
		&"mercy": {"chance": 1.0, "cooldown": 25.0, "lines": [
			{"id": "varga_mercy_1", "en": "Stop. I am asking you, and I never ask.", "es": "Para. Te lo estoy pidiendo, y yo no pido nada."},
			{"id": "varga_mercy_2", "en": "You are shaking, soldier. Go home.", "es": "Estás temblando, soldado. Vete a casa."},
		]},
		&"heal_seen": {"chance": 1.0, "cooldown": 25.0, "lines": [
			{"id": "varga_heal_seen_1", "en": "Go on, bandage it. I respect a wound.", "es": "Véndate, anda. Yo respeto a los heridos."},
			{"id": "varga_heal_seen_2", "en": "Tighter. Trust me, I know bandages.", "es": "Más apretada. Hazme caso, de vendas sé."},
		]},
		&"parried": {"chance": 1.0, "cooldown": 30.0, "lines": [
			{"id": "varga_parried_1", "en": "They taught you well. A pity about the teacher.", "es": "Te enseñaron bien. Lástima de maestro."},
			{"id": "varga_parried_2", "en": "A good guard. Use it for someone.", "es": "Buena guardia. Úsala para alguien."},
		]},
		&"far": {"chance": 1.0, "cooldown": 30.0, "lines": [
			{"id": "varga_far_1", "en": "Doubting? Good. That is how looking begins.", "es": "¿Dudas? Bien. Así se empieza a mirar."},
			{"id": "varga_far_2", "en": "The road back is behind you. Nobody is closing it.", "es": "El camino de vuelta está detrás de ti. Ese nadie te lo cierra."},
		]},
		&"half": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "varga_half_1", "en": "You haven't even asked how many are behind me.", "es": "Ni siquiera has preguntado cuántos hay detrás de mí."},
		]},
	},
	# Bram, el Carcelero (mini-jefe). Un hombre enorme y bueno, agotado: no guarda presos, guarda enfermos.
	&"bram": {
		&"spot": {"chance": 1.0, "cooldown": 20.0, "lines": [
			{"id": "bram_spot_1", "en": "Closed. This door stays closed. Go back.", "es": "Cerrado. Esta puerta no se abre. Vuélvete."},
			{"id": "bram_spot_2", "en": "Not one more step. They are sleeping.", "es": "Ni un paso más. Están durmiendo."},
		]},
		&"attack": {"chance": 0.5, "cooldown": 1.5, "lines": [
			{"id": "bram_attack_1", "say": "Urgh!", "effort": "deep heavy grunt, huge man, slow massive swing"},
			{"id": "bram_attack_2", "say": "Huh!", "effort": "low strained effort, huge man, lifting a great weight"},
		]},
		&"danger": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "bram_danger_1", "say": "Rraaah!", "effort": "deep roaring shout, huge man, swinging a heavy chain"},
		]},
		&"hurt": {"chance": 0.4, "cooldown": 1.5, "lines": [
			{"id": "bram_hurt_1", "say": "Unh.", "effort": "low pained grunt, huge man, barely flinching"},
		]},
		&"broken": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "bram_broken_1", "say": "Hah... hahh...", "effort": "heavy exhausted breathing, huge man falling to one knee"},
		]},
		&"phase": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "bram_phase_1", "en": "I brought them here. One by one. You are not taking them from me.", "es": "Los traje yo. Uno a uno. Y tú no te los vas a llevar."},
		]},
		&"death": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "bram_death_1", "en": "The key... don't let them out. You don't know what you're doing.", "es": "La llave… no los dejes salir. No sabes lo que haces."},
		]},
		&"victory": {"chance": 1.0, "cooldown": 10.0, "lines": [
			{"id": "bram_victory_1", "en": "Sleep. Better you than all of them.", "es": "Duerme. Mejor tú que todos ellos."},
		]},
		# A Kael le queda poca vida: ninguno de ellos quiere matarlo.
		&"mercy": {"chance": 1.0, "cooldown": 25.0, "lines": [
			{"id": "bram_mercy_1", "en": "Stay on the floor. Please.", "es": "Quédate en el suelo. Por favor."},
			{"id": "bram_mercy_2", "en": "I do not want to carry you as well.", "es": "No quiero tener que cargarte a ti también."},
		]},
		&"heal_seen": {"chance": 1.0, "cooldown": 25.0, "lines": [
			{"id": "bram_heal_seen_1", "en": "Yes, patch it up. That's good.", "es": "Cúrate, sí. Eso está bien."},
			{"id": "bram_heal_seen_2", "en": "I have bandages too. Inside. They are not for this.", "es": "Yo también tengo vendas. Dentro. No son para esto."},
		]},
		&"parried": {"chance": 1.0, "cooldown": 30.0, "lines": [
			{"id": "bram_parried_1", "en": "You hold on. So do they.", "es": "Aguantas. Ellos también aguantan."},
			{"id": "bram_parried_2", "en": "Quieter! You'll wake them!", "es": "¡Más bajo! ¡Que los despiertas!"},
		]},
		&"far": {"chance": 1.0, "cooldown": 30.0, "lines": [
			{"id": "bram_far_1", "en": "Stay there. There is fine.", "es": "Quédate ahí. Ahí estás bien."},
			{"id": "bram_far_2", "en": "Leave now and I won't tell anyone you came.", "es": "Si te vas ahora, no le digo a nadie que viniste."},
		]},
		&"half": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "bram_half_1", "en": "One more song and they'll be asleep. Go before it ends.", "es": "Una canción más y se duermen. Vete antes de que acabe."},
		]},
		&"intro_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "bram_intro_1", "en": "Shh. They have only just fallen asleep.", "es": "Chsss. Se acaban de dormir."},
		]},
		&"intro_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "bram_intro_2", "en": "And where would they go? With you?", "es": "¿Y adónde van a ir? ¿Contigo?"},
		]},
		&"intro_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "bram_intro_3", "en": "Nobody leaves. I sleep against the door. If they scratch, I hear them.", "es": "De aquí no sale nadie. Duermo contra la puerta. Si arañan, los oigo."},
		]},
		&"intro_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "bram_intro_4", "en": "Go home, lad. Don’t make me make noise.", "es": "Vete a casa, muchacho. No me hagas hacer ruido."},
		]},
	},
	# Ilse, la Cazadora (jefa de la Montaña Alta). Seca, paciente, acostumbrada a estar sola.
	&"ilse": {
		&"spot": {"chance": 1.0, "cooldown": 5.0, "lines": [
			{"id": "ilse_spot_1", "en": "Slowly, soldier. I heard you two bridges ago.", "es": "Despacio, soldado. Te oigo desde hace dos puentes."},
			{"id": "ilse_spot_2", "en": "You again. The mountain is patient. So am I.", "es": "Otra vez tú. La montaña tiene paciencia. Yo también."},
		]},
		&"attack": {"chance": 0.35, "cooldown": 1.0, "lines": [
			{"id": "ilse_attack_1", "say": "Hup!", "effort": "short sharp breath through the teeth, adult woman, releasing a bowstring"},
			{"id": "ilse_attack_2", "say": "Hah!", "effort": "quick dry exhale, adult woman, knife slash"},
		]},
		&"danger": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "ilse_danger_1", "say": "Haah!", "effort": "tense effort cry, adult woman, low sweeping kick"},
		]},
		&"hurt": {"chance": 0.7, "cooldown": 0.6, "lines": [
			{"id": "ilse_hurt_1", "say": "Unh!", "effort": "short stifled grunt of pain, adult woman"},
			{"id": "ilse_hurt_2", "say": "Ah!", "effort": "sharp gasp of pain, adult woman"},
		]},
		&"broken": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "ilse_broken_1", "say": "Hah... hah...", "effort": "out of breath, adult woman on one knee in the snow"},
		]},
		&"hide": {"chance": 1.0, "cooldown": 8.0, "lines": [
			{"id": "ilse_hide_1", "en": "Go on. Look for me.", "es": "Anda. Búscame."},
			{"id": "ilse_hide_2", "en": "You make a lot of noise.", "es": "Haces mucho ruido."},
			{"id": "ilse_hide_3", "en": "That is how they all look. Straight ahead.", "es": "Así miran todos. Al frente."},
		]},
		&"intro_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_intro_1", "en": "Four messengers came before you. None of them brought a sword. At least you do not pretend.", "es": "Antes de ti vinieron cuatro mensajeros. Ninguno traía espada. Tú, al menos, no disimulas."},
		]},
		&"intro_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_intro_2", "en": "Down there. I sent them back with an empty bag. Did he not tell you?", "es": "Abajo. Los devolví con la bolsa vacía. ¿No te lo contó?"},
		]},
		&"intro_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_intro_3", "en": "I hunt whoever climbs up to steal. Nothing else has climbed up this winter.", "es": "Cazo a los que suben a robar. Este invierno no ha subido otra cosa."},
		]},
		&"intro_3b": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_intro_3b", "en": "Nineteen children sleep down there. I count them every night. This winter I haven't lost one.", "es": "Ahí abajo duermen diecinueve niños. Los cuento todas las noches. Este invierno no me ha faltado ninguno."},
		]},
		&"intro_3c": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_intro_3c", "en": "I know. That is why the path is closed.", "es": "Lo sé. Por eso está cerrado el camino."},
		]},
		&"intro_3d": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_intro_3d", "en": "None of them. But they climb up and bring me soup. It is always cold by the time it gets here. I have never told them.", "es": "Ninguno. Pero me suben sopa. Siempre llega fría. Nunca se lo he dicho."},
		]},
		&"intro_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_intro_4", "en": "Did you see one grey cloth in that village? Just one? ...Then the road stays shut.", "es": "¿Viste una tela gris en ese pueblo? ¿Una sola? …Pues el camino sigue cerrado."},
		]},
		&"phase": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_phase_1", "en": "Behind you there are others who also know the way now. You showed it to them.", "es": "Detrás de ti hay otros que ahora también saben subir. Se lo enseñaste tú."},
		]},
		&"listen_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_listen_1", "en": "...You are not finishing it. How strange.", "es": "…No rematas. Qué raro."},
		]},
		&"listen_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_listen_2", "en": "There are eleven villages up here. Not one sick. Nobody comes up, nobody goes down. That was all my war.", "es": "Aquí arriba hay once aldeas. Ni un enfermo. Nadie sube, nadie baja. Esa era toda mi guerra."},
		]},
		&"listen_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_listen_3", "en": "When you go through, close it behind you. I do not need you to believe me. Just close it.", "es": "Cuando pases, cierra detrás de ti. No hace falta que me creas. Solo cierra."},
		]},
		&"death": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_death_1", "en": "The road... do not leave it open...", "es": "El camino… no lo dejes abierto…"},
		]},
		&"death_heard": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_death_heard_1", "en": "Good. At least... someone heard it.", "es": "Bien. Al menos… alguien lo oyó."},
		]},
		&"victory": {"chance": 1.0, "cooldown": 10.0, "lines": [
			{"id": "ilse_victory_1", "en": "Go down. I do not chase anyone who goes down.", "es": "Baja. Yo no persigo a nadie que baje."},
			{"id": "ilse_victory_2", "en": "One less. Tomorrow there will be another.", "es": "Uno menos. Mañana subirá otro."},
		]},
		# A Kael le queda poca vida: ninguno de ellos quiere matarlo.
		&"mercy": {"chance": 1.0, "cooldown": 25.0, "lines": [
			{"id": "ilse_mercy_1", "en": "Sit in the snow a while. I can wait.", "es": "Siéntate un rato en la nieve. Yo espero."},
			{"id": "ilse_mercy_2", "en": "The path down is still open to you.", "es": "El camino de bajada sigue abierto. Para ti."},
		]},
		&"heal_seen": {"chance": 1.0, "cooldown": 25.0, "lines": [
			{"id": "ilse_heal_seen_1", "en": "Snow dulls the pain. For a while.", "es": "La nieve quita el dolor. Un rato."},
			{"id": "ilse_heal_seen_2", "en": "Make the most of it. You won't get another.", "es": "Aprovecha. No te doy otra."},
		]},
		&"parried": {"chance": 1.0, "cooldown": 30.0, "lines": [
			{"id": "ilse_parried_1", "en": "Well parried. They don't teach that down there.", "es": "Bien parado. Eso abajo no lo enseñan."},
			{"id": "ilse_parried_2", "en": "You're learning to listen. Too late, but you are.", "es": "Vas aprendiendo a escuchar. Tarde, pero vas."},
		]},
		&"far": {"chance": 1.0, "cooldown": 30.0, "lines": [
			{"id": "ilse_far_1", "en": "Far away is where I live, soldier.", "es": "Lejos es donde yo vivo, soldado."},
			{"id": "ilse_far_2", "en": "The further you step back, the better I see you.", "es": "Cuanto más te apartas, mejor te veo."},
		]},
		&"half": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "ilse_half_1", "en": "Nineteen, soldier. Down there are nineteen.", "es": "Diecinueve, soldado. Ahí abajo hay diecinueve."},
		]},
	},
	# Tobías Orme, el Ingeniero (jefe de la Ciudad del Río). Mayor, cansado, habla de agua como otros hablan de sus hijos.
	&"orme": {
		&"spot": {"chance": 1.0, "cooldown": 20.0, "lines": [
			{"id": "orme_spot_1", "en": "Mind the wheels! ...And you, stay where you are.", "es": "¡Cuidado con las ruedas! …Y tú, quieto ahí."},
			{"id": "orme_spot_2", "en": "Again? I have a city drinking. Be quick.", "es": "¿Otra vez? Tengo una ciudad bebiendo. Sé breve."},
		]},
		&"attack": {"chance": 0.4, "cooldown": 0.7, "lines": [
			{"id": "orme_attack_1", "say": "Huh!", "effort": "strained effort, old man swinging a heavy mallet"},
			{"id": "orme_attack_2", "say": "Hah!", "effort": "short breathless exhale, old man"},
		]},
		&"danger": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "orme_danger_1", "say": "Rraah!", "effort": "hoarse shout of effort, old man bringing a mallet down"},
		]},
		&"hurt": {"chance": 0.8, "cooldown": 0.6, "lines": [
			{"id": "orme_hurt_1", "say": "Ugh!", "effort": "pained grunt, old man"},
			{"id": "orme_hurt_2", "say": "Ah!", "effort": "gasp of pain, old man"},
		]},
		&"broken": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "orme_broken_1", "say": "Hah... hah...", "effort": "out of breath, old man leaning on a wheel"},
		]},
		&"intro_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "orme_intro_1", "en": "I saw you coming along the dam. You were looking at the machine. Everyone looks at the machine.", "es": "Te vi venir por la presa. Mirabas la máquina. Todos miran la máquina."},
		]},
		&"intro_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "orme_intro_2", "en": "It is aimed at the road. You came by the road.", "es": "Apunta al camino. Tú has venido por el camino."},
		]},
		&"intro_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "orme_intro_3", "en": "Do you know what is under us? Eleven clean wells. It took me two winters to find them.", "es": "¿Sabes qué hay debajo de nosotros? Once pozos limpios. Tardé dos inviernos en encontrarlos."},
		]},
		&"intro_3b": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "orme_intro_3b", "en": "First came the water. The machine came later, when I learned who wanted it.", "es": "Primero fue el agua. La máquina vino después, cuando supe quién la quería."},
		]},
		&"intro_3c": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "orme_intro_3c", "en": "Are you thirsty? Go on, drink. It is clean. I had the first cup, as always.", "es": "¿Tienes sed? Bebe, anda. Está limpia. El primer vaso me lo he bebido yo, como siempre."},
		]},
		&"intro_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "orme_intro_4", "en": "No. I already answered that once.", "es": "No. Eso ya lo contesté una vez."},
		]},
		&"leg": {"chance": 1.0, "cooldown": 6.0, "lines": [
			{"id": "orme_leg_1", "en": "The leg! Prop it up, prop it up!", "es": "¡La pata! ¡Calzadla, calzadla!"},
		]},
		&"phase": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "orme_phase_1", "en": "Leave it! All of you, home! That is an order. The first one I ever gave you.", "es": "¡Dejadlo! ¡Todos a casa! Es una orden. La primera que os doy."},
		]},
		&"death": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "orme_death_1", "en": "The water... someone has to look after the water.", "es": "El agua… alguien tiene que cuidar el agua."},
		]},
		&"victory": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "orme_victory_1", "en": "Clear the canal. And give him some water, if he wakes.", "es": "Despejad el canal. Y dadle agua, si despierta."},
		]},
		&"letter_back": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "orme_letter_back", "en": "No.", "es": "No."},
		]},
		# A Kael le queda poca vida: ninguno de ellos quiere matarlo.
		&"mercy": {"chance": 1.0, "cooldown": 25.0, "lines": [
			{"id": "orme_mercy_1", "en": "Enough, lad! There are bandages in the workshop!", "es": "¡Basta, muchacho! ¡En el taller hay vendas!"},
			{"id": "orme_mercy_2", "en": "I build things! Do not make me do this!", "es": "¡Yo construyo cosas! ¡No me hagas hacer esto!"},
		]},
		&"heal_seen": {"chance": 1.0, "cooldown": 25.0, "lines": [
			{"id": "orme_heal_seen_1", "en": "That's it, that's it. With boiled water, eh?", "es": "Eso, eso. Y con agua hervida, ¿eh?"},
			{"id": "orme_heal_seen_2", "en": "Good bandage! Bad idea!", "es": "¡Buena venda! ¡Mala idea!"},
		]},
		&"parried": {"chance": 1.0, "cooldown": 30.0, "lines": [
			{"id": "orme_parried_1", "en": "With arms like that you could have raised half a canal!", "es": "¡Con esos brazos me levantabas medio canal!"},
			{"id": "orme_parried_2", "en": "That was not in my calculations!", "es": "¡Eso no estaba en mis cálculos!"},
		]},
		&"far": {"chance": 1.0, "cooldown": 30.0, "lines": [
			{"id": "orme_far_1", "en": "Thinking it over? I think everything over twice!", "es": "¿Te lo estás pensando? ¡Yo lo pienso todo dos veces!"},
			{"id": "orme_far_2", "en": "The door is open, lad! The one out!", "es": "¡La puerta está abierta, muchacho! ¡La de salir!"},
		]},
		&"half": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "orme_half_1", "en": "Break it, and tomorrow these people drink mud!", "es": "¡Si la rompes, mañana esta gente bebe barro!"},
		]},
	},
	# Los obreros de Orme: el ballestero y el zapador. No son soldados, y se nota.
	&"worker": {
		&"spot": {"chance": 1.0, "cooldown": 20.0, "lines": [
			{"id": "worker_spot_1", "en": "He is on the canal! Get off the canal!", "es": "¡Está en el canal! ¡Fuera del canal!"},
			{"id": "worker_spot_2", "en": "Go back. We are working.", "es": "Vuélvete. Aquí se trabaja."},
			{"id": "worker_spot_3", "en": "Leave the tools! No, take them!", "es": "¡Dejad las herramientas! ¡No, cogedlas!"},
		]},
		&"attack": {"chance": 0.4, "cooldown": 0.7, "lines": [
			{"id": "worker_attack_1", "say": "Hup!", "effort": "work-gang effort, adult man lifting a heavy mallet"},
		]},
		&"danger": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "worker_danger_1", "say": "Heeave!", "effort": "long shout of effort, adult man swinging a mallet at the ground"},
		]},
		&"hurt": {"chance": 0.8, "cooldown": 0.6, "lines": [
			{"id": "worker_hurt_1", "say": "Ugh!", "effort": "pained grunt, adult man"},
		]},
		&"broken": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "worker_broken_1", "say": "Hah... agh...", "effort": "out of breath, adult man"},
		]},
		&"death": {"chance": 1.0, "cooldown": 2.0, "lines": [
			{"id": "worker_death_1", "say": "Aah...", "effort": "last breath, adult man"},
		]},
		&"victory": {"chance": 1.0, "cooldown": 10.0, "lines": [
			{"id": "worker_victory_1", "en": "Shut the gate again. Come on, the water.", "es": "Cierra otra vez la compuerta. Venga, el agua."},
		]},
		# Lo que hablan entre ellos cuando no saben que Kael los oye (Overheard), y lo que se les escapa (docs/21 §C).
		&"talk_breakfast_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "worker_talk_breakfast_1", "name": "Martín", "en": "Did you have breakfast?", "es": "¿Has desayunado?"},
		]},
		&"talk_breakfast_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "worker_talk_breakfast_2", "name": "Sancho", "en": "Water. The boss tried it first.", "es": "Agua. El jefe la probó primero."},
		]},
		&"talk_breakfast_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "worker_talk_breakfast_3", "name": "Martín", "en": "As always.", "es": "Como siempre."},
		]},
		&"talk_breakfast_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "worker_talk_breakfast_4", "name": "Sancho", "en": "One day it will do him harm.", "es": "Un día le va a sentar mal."},
		]},
		&"talk_breakfast_5": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "worker_talk_breakfast_5", "name": "Martín", "en": "He knows. That is why he drinks before we do.", "es": "Ya lo sabe. Por eso bebe antes que nosotros."},
		]},
		&"suspicious": {"chance": 1.0, "cooldown": 14.0, "lines": [
			{"id": "worker_suspicious_1", "en": "Is somebody there? This is a work yard!", "es": "¿Hay alguien? ¡Esto es una obra!"},
			{"id": "worker_suspicious_2", "en": "Who left that open?", "es": "¿Quién se ha dejado eso abierto?"},
		]},
		&"calm": {"chance": 0.8, "cooldown": 14.0, "lines": [
			{"id": "worker_calm_1", "en": "Rats. Back to work.", "es": "Ratas. A lo nuestro."},
			{"id": "worker_calm_2", "en": "Nobody. Better so.", "es": "Nadie. Mejor."},
		]},
		&"ally_down": {"chance": 1.0, "cooldown": 12.0, "lines": [
			{"id": "worker_ally_down_1", "en": "Somebody get him out of there!", "es": "¡Que alguien lo saque de ahí!"},
			{"id": "worker_ally_down_2", "en": "He only knew about beams!", "es": "¡Él solo entendía de vigas!"},
		]},
	},
	# El sargento Dov, compañero de Kael desde hace años. Le trae las órdenes y empieza a no creerlas.
	&"dov": {
		&"prologue_what": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_prologue_what", "en": "The Regent himself. What did he want?", "es": "El Regente en persona. ¿Qué quería?"},
		]},
		&"prologue_sword": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_prologue_sword", "en": "Good sword. Hardly weighs a thing, does it?", "es": "Buena espada. Casi ni pesa, ¿no?"},
		]},
		&"prologue_fire": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_prologue_fire", "en": "I go back up to the mountain tomorrow. If you ever come by, there's a fire.", "es": "Yo mañana vuelvo a la montaña. Si algún día subes, hay fuego."},
		]},
		&"scene_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_scene_1", "en": "You took less than I did to get up here. Sit down, man. The fire is free.", "es": "Tardaste menos que yo en subir. Siéntate, hombre. El fuego es gratis."},
		]},
		&"scene_1b": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_scene_1b", "en": "Remember our first watch? It was snowing. You gave me your gloves.", "es": "¿Te acuerdas de la primera guardia? Nevaba. Me diste tus guantes."},
		]},
		&"scene_1c": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_scene_1c", "en": "...I'm wearing them.", "es": "…Los llevo puestos."},
		]},
		&"scene_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_scene_2", "en": "The same as always. Ilse, up there, past the second bridge. After that, the river.", "es": "La de siempre. Ilse, arriba, pasado el segundo puente. Después, el río."},
		]},
		&"scene_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_scene_3", "en": "Kael... have you noticed? Nobody coughs in this village.", "es": "Kael… ¿te has fijado? En este pueblo no tose nadie."},
		]},
		&"scene_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_scene_4", "en": "Yes. They must be.", "es": "Sí. Será eso."},
		]},
		&"scene_5": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_scene_5", "en": "We were told they poisoned the wells. I have been on this road for a year. Have you ever seen one of them poison a well?", "es": "Nos dijeron que envenenaban los pozos. Llevo un año en este camino. ¿Tú has visto a alguno envenenar un pozo?"},
		]},
		&"truth": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_truth_1", "en": "...Neither have I. Go on. I will stay a while, watching the fire.", "es": "…Yo tampoco. Anda, ve. Yo me quedo un rato mirando el fuego."},
		]},
		&"orders": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_orders_1", "en": "That is what I tell myself. Every night.", "es": "Eso mismo me digo yo. Todas las noches."},
		]},
		&"wait": {"chance": 1.0, "cooldown": 60.0, "lines": [
			{"id": "dov_wait_1", "en": "Past the second bridge. And do not run on the planks.", "es": "Pasado el segundo puente. Y no corras por las tablas."},
		]},
		&"after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_after_1", "en": "People are coming up, Kael. People with carts. Is that an order too?", "es": "Está subiendo gente, Kael. Gente con carros. ¿Eso también es una orden?"},
		]},
		# Y, según lo que Kael le contestó, algo más.
		&"after_truth": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_after_truth_1", "en": "You sat right there and told me the truth. So I am going down to see what is in those wagons.", "es": "Tú te sentaste ahí y me dijiste la verdad. Así que yo voy a bajar a ver qué llevan esos carros."},
		]},
		&"after_orders": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_after_orders_1", "en": "We follow orders, you said. Well. There they come, up the road.", "es": "Cumplimos órdenes, dijiste. Pues mira. Ahí suben."},
		]},
		&"river_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_river_1", "en": "I looked inside the wagons. Paper, Kael. Paper and ink. Not one bandage.", "es": "Miré dentro de los carros. Papel, Kael. Papel y tinta. Ni una venda."},
		]},
		# Acto IV: con los carros, si Kael le habló de órdenes; junto a Aren, si le dijo la verdad.
		&"front_orders": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_front_orders", "en": "The Regent is coming behind, with every wagon he has. I only walk beside them. Those are the orders, aren't they?", "es": "El Regente viene detrás, con todos sus carros. Yo solo camino al lado. Son las órdenes, ¿no?"},
		]},
		&"aren_side": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_aren_side", "en": "I have seen them, Kael. They get well. Nobody ever told us they got well.", "es": "Los he visto, Kael. Se curan. Nadie nos dijo nunca que se curaban."},
		]},
		&"aren_leave": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "dov_aren_leave", "en": "I am not going to watch this.", "es": "Yo no voy a mirar esto."},
		]},
	},
	# El general Aren (Acto IV). Tranquilo, cansado y sin rencor: es el único que se lo cuenta todo.
	&"aren": {
		&"intro_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_intro_1", "en": "Sit, if you like. I have been waiting for you all day. All winter, really.", "es": "Siéntate, si quieres. Llevo todo el día esperándote. Todo el invierno, en realidad."},
		]},
		&"intro_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_intro_2", "en": "I have none. Here we use the cloth for bandages.", "es": "No tengo. Aquí la tela la usamos para vendas."},
		]},
		&"intro_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_intro_3", "en": "Bram kept a door. Varga burned blankets. Ilse counted children. Orme tasted the water. I asked them to. All four.", "es": "Bram guardaba una puerta. Varga quemaba mantas. Ilse contaba niños. Orme probaba el agua. Se lo pedí yo. A los cuatro."},
		]},
		&"intro_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_intro_4", "en": "Is that what he told you? And when did I close them, Kael? What day?", "es": "¿Eso te dijo él? ¿Y cuándo los cerré, Kael? ¿Qué día?"},
		]},
		&"intro_5": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_intro_5", "en": "There are forty-three people behind that wall. A month ago, none of them could stand. Listen to them a moment.", "es": "Detrás de ese muro hay cuarenta y tres personas. Hace un mes no se tenía en pie ninguna. Escúchalas un momento."},
		]},
		&"intro_6": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_intro_6", "en": "Go home. I will tell no one you came. It can be an order, if you still need one.", "es": "Vete a casa. No le diré a nadie que viniste. Puede ser una orden, si todavía necesitas una."},
		]},
		&"raise": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_raise", "en": "Then quietly, please. There are people asleep.", "es": "Entonces, sin hacer ruido. Hay gente durmiendo."},
		]},
		&"lower": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_lower", "en": "I know. So am I. Come, get up. There is a great deal to do.", "es": "Lo sé. Yo también. Anda, levántate. Hay mucho que hacer."},
		]},
		&"again": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_again", "en": "You again. You can still go home, Kael.", "es": "Otra vez tú. Todavía puedes irte a casa, Kael."},
		]},
		&"phase_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_phase_2", "en": "Good. Now, the way I taught them.", "es": "Bien. Ahora, como se lo enseñé a ellos."},
		]},
		&"phase_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_phase_3", "en": "The shield was for them. This is for you.", "es": "El escudo era para ellos. Esto es para ti."},
		]},
		&"like_varga": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_like_varga", "en": "This one was Varga's.", "es": "Esta era de Varga."},
		]},
		&"like_bram": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_like_bram", "en": "This one, Bram's.", "es": "Esta, de Bram."},
		]},
		&"like_ilse": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_like_ilse", "en": "And this one, Ilse's.", "es": "Y esta, de Ilse."},
		]},
		&"death": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_death", "en": "He gave you the sword. I would have given you the truth.", "es": "Él te dio la espada. Yo te habría dado la verdad."},
		]},
		&"attack": {"chance": 0.35, "cooldown": 1.0, "lines": [
			{"id": "aren_attack_1", "say": "Hah!", "effort": "short controlled exhale, older man swinging a sword"},
			{"id": "aren_attack_2", "say": "Hup!", "effort": "low grunt of effort, older man"},
		]},
		&"danger": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "aren_danger_1", "say": "Haaah!", "effort": "firm shout of effort, older man, before a strong attack"},
		]},
		&"hurt": {"chance": 0.7, "cooldown": 0.6, "lines": [
			{"id": "aren_hurt_1", "say": "Ugh.", "effort": "restrained grunt of pain, older man"},
			{"id": "aren_hurt_2", "say": "Unh!", "effort": "pained grunt through closed teeth, older man"},
		]},
		&"broken": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "aren_broken_1", "say": "Hah... hah...", "effort": "out of breath, older man on one knee"},
		]},
		&"victory": {"chance": 1.0, "cooldown": 10.0, "lines": [
			{"id": "aren_victory_1", "en": "Breathe. You can still go home.", "es": "Respira. Todavía puedes irte a casa."},
		]},
		&"heal_seen": {"chance": 1.0, "cooldown": 25.0, "lines": [
			{"id": "aren_heal_seen_1", "en": "Take your time. Nobody else is in a hurry here.", "es": "Tómate tu tiempo. Aquí nadie más tiene prisa."},
			{"id": "aren_heal_seen_2", "en": "My first bandage was worse than that one.", "es": "Mi primera venda fue peor que esa."},
		]},
		&"parried": {"chance": 1.0, "cooldown": 30.0, "lines": [
			{"id": "aren_parried_1", "en": "Good. You look before you move.", "es": "Bien. Miras antes de moverte."},
			{"id": "aren_parried_2", "en": "Someone taught you patience. It wasn't him.", "es": "Alguien te enseñó a tener paciencia. Él no fue."},
		]},
		&"far": {"chance": 1.0, "cooldown": 30.0, "lines": [
			{"id": "aren_far_1", "en": "At my age one doesn't chase. One waits.", "es": "A mi edad no se corre detrás de nadie. Se espera."},
			{"id": "aren_far_2", "en": "Breathe. In there they are learning to, as well.", "es": "Respira. Ahí dentro también están aprendiendo."},
		]},
		&"half": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_half_1", "en": "Do you hear? They've woken. They want to know who it is.", "es": "¿Oyes? Se han despertado. Preguntan quién es."},
		]},
		&"soup": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_soup", "en": "They gave you soup. Good. Then you already know what I am guarding.", "es": "Te han dado sopa. Bien. Entonces ya sabes lo que guardo."},
		]},
		&"clean": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_clean", "en": "You did not touch a single one of mine. You see? You do know how.", "es": "No has tocado a ninguno de los míos. ¿Lo ves? Sabes hacerlo."},
		]},
		&"fought": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_fought", "en": "The ones you left on the road had names. I will tell you them, if you like. They are few.", "es": "Los que has dejado en el camino tenían nombre. Te los digo, si quieres. Son pocos."},
		]},
		&"peel": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "aren_peel", "en": "Here. Thin peel. Do not take half the potato with it.", "es": "Toma. La piel, fina. No te lleves media patata."},
		]},
	},
	# Los hombres de Aren: dan el alto antes de pelear, y dejan pasar a quien baja la espada (docs/20 §3).
	&"guard": {
		&"warn": {"chance": 1.0, "cooldown": 5.0, "lines": [
			{"id": "guard_warn_1", "en": "Halt. Lower your sword and you may pass.", "es": "Alto. Baja la espada y podrás pasar."},
			{"id": "guard_warn_2", "en": "That is far enough. The General will talk, if you put that away.", "es": "Hasta ahí. El general quiere hablar contigo, si guardas eso."},
		]},
		&"truce": {"chance": 1.0, "cooldown": 14.0, "lines": [
			{"id": "guard_truce_1", "en": "Slowly. The General is waiting for you.", "es": "Despacio. El general te está esperando."},
			{"id": "guard_truce_2", "en": "Let him through. Aren's orders.", "es": "Dejadlo pasar. Lo ha dicho Aren."},
		]},
		&"spot": {"chance": 1.0, "cooldown": 20.0, "lines": [
			{"id": "guard_spot_1", "en": "He has drawn! Hold the line!", "es": "¡Ha desenvainado! ¡Aguantad!"},
			{"id": "guard_spot_2", "en": "Not one step more.", "es": "Ni un paso más."},
			{"id": "guard_spot_3", "en": "Shields. Slowly, as we practised.", "es": "Escudos. Despacio, como lo ensayamos."},
		]},
		&"attack": {"chance": 0.4, "cooldown": 0.7, "lines": [
			{"id": "guard_attack_1", "say": "Hah!", "effort": "short disciplined exhale, soldier striking"},
			{"id": "guard_attack_2", "say": "Hup!", "effort": "short grunt, soldier behind a shield"},
		]},
		&"danger": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_danger_1", "say": "Hoooh!", "effort": "deep shout of effort, soldier before a strong attack"},
		]},
		&"hurt": {"chance": 0.8, "cooldown": 0.6, "lines": [
			{"id": "guard_hurt_1", "say": "Ugh!", "effort": "pained grunt, soldier"},
			{"id": "guard_hurt_2", "say": "Agh!", "effort": "short cry of pain, soldier"},
		]},
		&"broken": {"chance": 1.0, "cooldown": 1.0, "lines": [
			{"id": "guard_broken_1", "say": "Hah... agh...", "effort": "out of breath, soldier losing balance"},
		]},
		&"death": {"chance": 0.5, "cooldown": 8.0, "lines": [
			{"id": "guard_death_1", "en": "The tents... do not go near the tents.", "es": "Las tiendas… no te acerques a las tiendas."},
		]},
		&"victory": {"chance": 1.0, "cooldown": 10.0, "lines": [
			{"id": "guard_victory_1", "en": "Back to your posts. And someone bring a blanket.", "es": "A vuestros puestos. Y que alguien traiga una manta."},
		]},
		# Lo que hablan entre ellos cuando no saben que Kael los oye (Overheard), y lo que se les escapa (docs/21 §C).
		&"talk_allowed_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_talk_allowed_1", "name": "Elvira", "en": "The general says that if he comes, we let him through.", "es": "Dice el general que, si viene, lo dejemos pasar."},
		]},
		&"talk_allowed_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_talk_allowed_2", "name": "Tomé", "en": "The one who beat Varga?", "es": "¿Al que pudo con Varga?"},
		]},
		&"talk_allowed_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_talk_allowed_3", "name": "Elvira", "en": "The one who beat Varga.", "es": "Al que pudo con Varga."},
		]},
		&"talk_allowed_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_talk_allowed_4", "name": "Tomé", "en": "...And you can do that?", "es": "…¿Y tú vas a poder?"},
		]},
		&"talk_allowed_5": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_talk_allowed_5", "name": "Elvira", "en": "I do not know. That is why my sword is put away.", "es": "No lo sé. Por eso tengo la espada guardada."},
		]},
		&"talk_soup_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_talk_soup_1", "name": "Olalla", "en": "How many today?", "es": "¿Cuántos hoy?"},
		]},
		&"talk_soup_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_talk_soup_2", "name": "Bastián", "en": "Forty-three. The girl asked for more soup.", "es": "Cuarenta y tres. La niña ha pedido más sopa."},
		]},
		&"talk_soup_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_talk_soup_3", "name": "Olalla", "en": "More? Then forty-two and a half.", "es": "¿Más? Entonces cuarenta y dos y medio."},
		]},
		&"talk_soup_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_talk_soup_4", "name": "Bastián", "en": "...That is the first joke you have made since the bridge.", "es": "…Es la primera broma que haces desde lo del puente."},
		]},
		&"talk_soup_5": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_talk_soup_5", "name": "Olalla", "en": "It is the first good number since the bridge.", "es": "Es el primer número bueno desde lo del puente."},
		]},
		&"suspicious": {"chance": 1.0, "cooldown": 14.0, "lines": [
			{"id": "guard_suspicious_1", "en": "You there. Come out slowly.", "es": "Tú. Sal despacio."},
			{"id": "guard_suspicious_2", "en": "Easy, everyone. Look first.", "es": "Tranquilos todos. Primero, mirar."},
		]},
		&"calm": {"chance": 0.8, "cooldown": 14.0, "lines": [
			{"id": "guard_calm_1", "en": "False alarm. Breathe.", "es": "Falsa alarma. Respirad."},
		]},
		&"ally_down": {"chance": 1.0, "cooldown": 12.0, "lines": [
			{"id": "guard_ally_down_1", "en": "A stretcher! Bring a stretcher!", "es": "¡Una camilla! ¡Traed una camilla!"},
			{"id": "guard_ally_down_2", "en": "Do not leave him on the ground!", "es": "¡No lo dejéis en el suelo!"},
		]},
		&"thanks": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_thanks_1", "en": "Thank you. Keep to the middle. It is muddy.", "es": "Gracias. Siga por el centro. Hay barro."},
		]},
		&"last_down": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_last_down_1", "en": "There are people inside. At least... do not go in running.", "es": "Dentro hay gente. Por lo menos… no entre corriendo."},
		]},
		&"horn_quits": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "guard_horn_quits_1", "en": "All right! All right. I will not blow it again.", "es": "¡Vale! Vale. Ya no lo toco más."},
		]},
	},
	# El niño de la fogata: solo se le ve y se le oye en el epílogo.
	&"child": {
		&"prologue_ask": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "child_prologue_ask", "en": "Tell me the one about the warrior.", "es": "Cuéntame la del guerrero."},
		]},
		&"prologue_true": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "child_prologue_true", "en": "And is it true?", "es": "¿Y es verdad?"},
		]},
		&"legend": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "child_legend", "en": "And the people in the fort?", "es": "¿Y la gente del fuerte?"},
		]},
		&"trial_grandfather": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "child_trial_grandfather", "en": "My grandfather had a sword. He dropped it one day, in the forest, and a man let him go.", "es": "Mi abuelo tenía una espada. La soltó un día, en el bosque, y un hombre lo dejó marchar."},
		]},
		&"trial_you": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "child_trial_you", "en": "He wanted to know if it was you.", "es": "Quería saber si era usted."},
		]},
		&"trial_again": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "child_trial_again", "en": "Tell it to me again. But the way it was.", "es": "Cuéntemela otra vez. Pero como fue."},
		]},
		&"prologue_brave": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "child_prologue_brave", "en": "Was he brave?", "es": "¿Era valiente?"},
		]},
		&"prologue_why": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "child_prologue_why", "en": "And why didn’t he open the door?", "es": "¿Y por qué no abrió la puerta?"},
		]},
		&"prologue_could": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "child_prologue_could", "en": "But he could have.", "es": "Pero podía."},
		]},
	},
	# El muchacho: un trampero de quince o dieciséis años que se rinde en mitad de la pelea.
	&"boy": {
		&"spot": {"chance": 1.0, "cooldown": 20.0, "lines": [
			{"id": "boy_spot_1", "en": "Stop! I... I have a knife!", "es": "¡Quieto! ¡Que… que tengo un cuchillo!"},
		]},
		&"attack": {"chance": 0.4, "cooldown": 1.0, "lines": [
			{"id": "boy_attack_1", "say": "Hah!", "effort": "nervous clumsy effort, teenage boy, knife slash"},
		]},
		&"hurt": {"chance": 0.8, "cooldown": 0.6, "lines": [
			{"id": "boy_hurt_1", "say": "Ow!", "effort": "frightened gasp of pain, teenage boy"},
		]},
		&"surrender": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "boy_surrender_1", "en": "No, no, wait! I give up! I only watch the bridge. My mother is down there. Please.", "es": "¡No, no, espera! ¡Me rindo! Yo solo vigilo el puente. Mi madre está ahí abajo. Por favor."},
		]},
		&"death": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "boy_death_1", "say": "Ah...", "effort": "short quiet breath out, teenage boy"},
		]},
		&"home": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "boy_home_1", "en": "I have not told anyone it was you.", "es": "No le he dicho a nadie que eras tú."},
		]},
		&"home_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "boy_home_after_1", "en": "She taught me to look where I step. Only that. She never let me set one.", "es": "Ella me enseñó a mirar dónde piso. Solo eso. Nunca me dejó armar un cepo."},
		]},
		# Lo que le dicen a Frank y lo que él contesta (FrankChat), y charlas nuevas.
		&"fan_boy_home_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "boy_fan_boy_home_1", "en": "Can I hold him a moment? ...He weighs less than a bucket.", "es": "¿Me lo dejas un momento? …Pesa menos que un cubo."},
		]},
		&"fan_boy_home_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "boy_fan_boy_home_3", "en": "Come back any time. You too.", "es": "Vuelve cuando quieras. Tú también."},
		]},
	},
	# Frank, el tití: chilla; el subtítulo es lo que Kael entiende (D22). Suena desde su hombro.
	&"frank": {
		# Atrapado en la red, cuando Kael se acerca.
		&"trapped": {"chance": 1.0, "cooldown": 10.0, "lines": [
			{"id": "frank_trapped_1", "chirp": "call", "es": "«¡Eh! ¡Tú, el de la espada! ¡Aquí arriba!»"},
			{"id": "frank_trapped_2", "chirp": "call", "es": "«¡Sácame de aquí, por favor!»"},
			{"id": "frank_trapped_3", "chirp": "chatter", "es": "«No muerdo. Casi nunca.»"},
		]},
		# Escena de la red.
		&"meet_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_meet_1", "chirp": "happy", "es": "«¡Por fin! Dos días aquí colgado.»"},
		]},
		&"meet_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_meet_2", "chirp": "sad", "es": "«Los míos no me quieren. Por los rulos.»"},
		]},
		&"meet_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_meet_3", "chirp": "chatter", "es": "«Me quedo contigo. Alguien tiene que cuidarte.»"},
		]},
		# Si Kael pasa de largo: se suelta solo y lo sigue, ofendido.
		&"offended": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_offended_1", "chirp": "indignant", "es": "«¡Ni las gracias! Ya me solté yo solo, ¿eh?»"},
		]},
		&"offended_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_offended_2", "chirp": "chatter", "es": "«Bueno. Te sigo igual. Alguien tiene que cuidarte.»"},
		]},
		# --- Consejos y bromas (FrankAdvisor). Nunca da la respuesta exacta: da pistas. ---
		# Se venda con un enemigo alerta cerca: se tapa la cara.
		&"heal_danger": {"chance": 1.0, "cooldown": 60.0, "lines": [
			{"id": "frank_heal_danger_1", "chirp": "indignant", "es": "«¿Ahora? ¿En serio?»"},
			{"id": "frank_heal_danger_2", "chirp": "alarm_talk", "es": "«¡Que te está mirando!»"},
			{"id": "frank_heal_danger_3", "chirp": "chatter", "es": "«Vendarse delante de él… Valiente. O tonto.»"},
		]},
		&"heal": {"chance": 0.15, "cooldown": 180.0, "lines": [
			{"id": "frank_heal_1", "chirp": "chatter", "es": "«Aprieta fuerte. Así.»"},
			{"id": "frank_heal_2", "chirp": "twitter", "es": "«Ya está. Como nuevo. Casi.»"},
			{"id": "frank_heal_3", "chirp": "whisper", "es": "«No mires. Mírame a mí. Eso.»"},
			{"id": "frank_heal_4", "chirp": "chatter", "es": "«Sopla. Con las pupas se sopla.»"},
		]},
		&"bandages_out": {"chance": 1.0, "cooldown": 180.0, "lines": [
			{"id": "frank_bandages_out_1", "chirp": "chatter", "es": "«No quedan vendas. En un campamento te dan más.»"},
		]},
		# Al reaparecer tras morir.
		&"death_first": {"chance": 0.6, "cooldown": 0.0, "lines": [
			{"id": "frank_death_first_1", "chirp": "chatter", "es": "«Bueno. Otra vez. Yo no he visto nada.»"},
			{"id": "frank_death_first_2", "chirp": "twitter", "es": "«Te guardé el sitio en el hombro.»"},
			{"id": "frank_death_first_3", "chirp": "chatter", "es": "«Eso dolió de mirar. Vamos otra vez.»"},
			{"id": "frank_death_first_4", "chirp": "sad", "es": "«No me hagas eso. …Venga. Vamos.»"},
		]},
		&"death_again": {"chance": 0.5, "cooldown": 0.0, "lines": [
			{"id": "frank_death_again_1", "chirp": "chatter", "es": "«Respira. Míralo antes de pegarle.»"},
			{"id": "frank_death_again_2", "chirp": "happy", "es": "«Cada vez aguantas más. Lo estoy contando.»"},
			{"id": "frank_death_again_3", "chirp": "chatter", "es": "«No pasa nada por perder. Yo pierdo siempre a todo y mírame.»"},
			{"id": "frank_death_again_4", "chirp": "happy", "es": "«Otra vez. Yo te sujeto la bufanda.»"},
		]},
		# Pistas según quién lo venció (a partir de la segunda vez).
		&"hint_soldier": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_soldier_1", "chirp": "chatter", "es": "«Para el golpe justo cuando llega. Se cansan antes que tú.»"},
			{"id": "frank_hint_soldier_2", "chirp": "chatter", "es": "«Cuando se tambalea, ¡ahí! No lo dejes respirar.»"},
		]},
		&"hint_spear": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_spear_1", "chirp": "chatter", "es": "«La lanza llega lejos. Pégate a él.»"},
			{"id": "frank_hint_spear_2", "chirp": "chatter", "es": "«Si pincha en rojo, no te apartes: ve hacia la punta.»"},
		]},
		&"hint_archer": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_archer_1", "chirp": "chatter", "es": "«El del arco no sabe pelear de cerca. Corre hacia él.»"},
		]},
		&"hint_bandit": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_bandit_1", "chirp": "chatter", "es": "«Ese es rápido. Espera a que falle, y entonces, tú.»"},
		]},
		&"hint_varga": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_varga_1", "chirp": "chatter", "es": "«Cuando salta, apártate. Cuando cae, ¡pégale!»"},
			{"id": "frank_hint_varga_2", "chirp": "chatter", "es": "«Sus cuchillos se paran con la espada. Como un golpe más.»"},
			{"id": "frank_hint_varga_3", "chirp": "chatter", "es": "«Cuando gira y barre en rojo… ¡salta!»"},
		]},
		&"hint_trapper": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_trapper_1", "chirp": "chatter", "es": "«Ese deja los dientes de hierro donde vas a pisar. Hazlo pisar a él.»"},
		]},
		&"hint_shield": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_shield_1", "chirp": "chatter", "es": "«De frente es una puerta. A las puertas se les da una patada.»"},
			{"id": "frank_hint_shield_2", "chirp": "chatter", "es": "«Detrás no tiene escudo. Lo he mirado bien.»"},
		]},
		&"hint_ilse": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_ilse_1", "chirp": "chatter", "es": "«Cuando se esconde, busca el brillo del arco. Y corre.»"},
			{"id": "frank_hint_ilse_2", "chirp": "chatter", "es": "«Las flechas también se paran con la espada. Una a una.»"},
			{"id": "frank_hint_ilse_3", "chirp": "chatter", "es": "«Mira al suelo. Ella siempre mira al suelo.»"},
		]},
		&"hint_danger": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_danger_1", "chirp": "chatter", "es": "«Rojo es que no se para. Si barre, salta; si pincha, ve hacia él.»"},
		]},
		# La Montaña Alta (Acto II).
		&"zone_mountain": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_zone_mountain_1", "chirp": "sad", "es": "«Frío. Frío. Frío. ¿Lo he dicho ya? Frío.»"},
		]},
		&"zone_refuge": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_zone_refuge_1", "chirp": "sad", "es": "«Se esconden de ti, no de mí. Yo soy pequeño.»"},
		]},
		&"zone_bridge": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_zone_bridge_1", "chirp": "sad", "es": "«No mires abajo. Ya miré yo por los dos.»"},
		]},
		&"warn_trap": {"chance": 1.0, "cooldown": 30.0, "lines": [
			{"id": "frank_warn_trap_1", "chirp": "alarm_talk", "es": "«¡Eso muerde! ¡No lo pises!»"},
		]},
		&"trap_held": {"chance": 0.6, "cooldown": 45.0, "lines": [
			{"id": "frank_trap_held_1", "chirp": "indignant", "es": "«¡Te dije que mordía!»"},
		]},
		&"find_ilse": {"chance": 1.0, "cooldown": 6.0, "lines": [
			{"id": "frank_find_ilse_1", "chirp": "chatter", "es": "«¡Allí! ¡Allí brilla!»"},
			{"id": "frank_find_ilse_2", "chirp": "chatter", "es": "«¡Detrás de esa roca!»"},
		]},
		# Lugares (después del anciano).
		&"zone_village": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_zone_village_1", "chirp": "twitter", "es": "«Huele a pan… y a humo. Más a humo.»"},
		]},
		&"zone_forest": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_zone_forest_1", "chirp": "happy", "es": "«¡Árboles! Por fin algo de mi tamaño. Bueno, más grande.»"},
		]},
		&"zone_fortress": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_zone_fortress_1", "chirp": "sad", "es": "«Muros altos. No me gustan los muros altos.»"},
		]},
		# Campamento.
		&"rest_first": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_rest_first_1", "chirp": "happy", "es": "«Fuego, comida y nadie persiguiéndonos. Me gusta.»"},
		]},
		&"rest": {"chance": 0.2, "cooldown": 300.0, "lines": [
			{"id": "frank_rest_1", "chirp": "twitter", "es": "«Duerme. Yo vigilo. …Un rato.»"},
			{"id": "frank_rest_2", "chirp": "chatter", "es": "«¿Has comido algo hoy? Yo sí. Tu pan.»"},
			{"id": "frank_rest_3", "chirp": "twitter", "es": "«Hoy el cuento lo pongo yo: había una vez un plátano. Fin.»"},
			{"id": "frank_rest_4", "chirp": "happy", "es": "«Esta parte me gusta. La de no hacer nada contigo.»"},
			{"id": "frank_rest_5", "chirp": "whisper", "es": "«Échate para allá, que ocupas tu sitio y el mío.»"},
		]},
		# Le rompen la guardia a Kael.
		&"stagger": {"chance": 0.3, "cooldown": 60.0, "lines": [
			{"id": "frank_stagger_1", "chirp": "alarm_talk", "es": "«¡Respira, grandullón!»"},
			{"id": "frank_stagger_2", "chirp": "alarm_talk", "es": "«¡Apártate, que viene otra!»"},
		]},
		# Después de un golpe mortal: la conciencia de Kael (nunca en un duelo con jefe).
		&"kill": {"chance": 0.12, "cooldown": 240.0, "lines": [
			{"id": "frank_kill_4", "chirp": "chatter", "es": "«Ya está. Ya pasó. Respira.»"},
			{"id": "frank_kill_5", "chirp": "whisper", "es": "«Te tiembla un poco la mano. No se lo digo a nadie.»"},
			{"id": "frank_kill_6", "chirp": "twitter", "es": "«Peleas como quien barre. Muy serio.»"},
		]},
		# Las dudas llegan con los actos: en el primero, ninguna; en el segundo, estas; desde el tercero, las de abajo.
		&"kill_2": {"chance": 0.12, "cooldown": 240.0, "lines": [
			{"id": "frank_kill_1", "chirp": "sad", "es": "«Ese también tenía a alguien esperándolo en casa…»"},
			{"id": "frank_kill_2", "chirp": "sad", "es": "«¿Seguro que eran rebeldes?»"},
		]},
		&"kill_3": {"chance": 0.12, "cooldown": 240.0, "lines": [
			{"id": "frank_kill_3", "chirp": "chatter", "es": "«El Regente no se mancha las manos, ¿eh? Para eso estás tú.»"},
			{"id": "frank_kill_7", "chirp": "sad", "es": "«Yo ya no quiero contar.»"},
		]},
		# Varias paradas buenas seguidas sin que lo toquen.
		&"clang": {"chance": 0.5, "cooldown": 150.0, "lines": [
			{"id": "frank_clang_1", "chirp": "happy", "es": "«¡Clin, clin, clin! Otra vez, que me gusta.»"},
			{"id": "frank_clang_2", "chirp": "happy", "es": "«¡Ni te ha rozado! ¡Ni a mí!»"},
		]},
		# Le queda muy poca vida.
		&"pale": {"chance": 0.6, "cooldown": 90.0, "lines": [
			{"id": "frank_pale_1", "chirp": "alarm_talk", "es": "«¡Estás blanco! ¡Venda, venda!»"},
			{"id": "frank_pale_2", "chirp": "alarm_talk", "es": "«¡Grandullón! ¡Que no te aguanto yo solo!»"},
		]},
		# Ha salido vivo por los pelos.
		&"safe": {"chance": 0.6, "cooldown": 240.0, "lines": [
			{"id": "frank_safe_1", "chirp": "sad", "es": "«Creí que te caías. No me gusta creer eso.»"},
			{"id": "frank_safe_2", "chirp": "twitter", "es": "«Ya. Ya está. Te noto el corazón desde aquí.»"},
		]},
		# Kael lleva rato quieto.
		&"idle_long": {"chance": 1.0, "cooldown": 240.0, "lines": [
			{"id": "frank_idle_long_1", "chirp": "chatter", "es": "«¿Nos quedamos a vivir aquí?»"},
			{"id": "frank_idle_long_2", "chirp": "chatter", "es": "«Si no vas tú, voy yo. …No. Mejor tú.»"},
			{"id": "frank_idle_long_3", "chirp": "twitter", "es": "«Me aburro. Te voy a peinar.»"},
			{"id": "frank_idle_long_4", "chirp": "twitter", "es": "«Te he contado las canas. Una. Le he puesto nombre.»"},
			{"id": "frank_idle_long_5", "chirp": "chatter", "es": "«¿Sabes silbar? Yo tampoco. Podemos no saber juntos.»"},
			{"id": "frank_idle_long_6", "chirp": "happy", "es": "«Desde aquí arriba se está muy bien. Que lo sepas.»"},
			{"id": "frank_idle_long_7", "chirp": "whisper", "es": "«Si nos quedamos muy quietos, a lo mejor el mundo se arregla solo.»"},
		]},
		# --- Avisos de peligro (FrankAdvisor): chilla y señala. ---
		&"warn_archer": {"chance": 1.0, "cooldown": 25.0, "lines": [
			{"id": "frank_warn_archer_1", "chirp": "alarm_talk", "es": "«¡El del arco! ¡Te apunta!»"},
			{"id": "frank_warn_archer_2", "chirp": "alarm_talk", "es": "«¡Flecha! ¡Cúbrete!»"},
		]},
		&"warn_behind": {"chance": 1.0, "cooldown": 20.0, "lines": [
			{"id": "frank_warn_behind_1", "chirp": "alarm_talk", "es": "«¡Detrás de ti!»"},
			{"id": "frank_warn_behind_2", "chirp": "alarm_talk", "es": "«¡Por la espalda, grandullón!»"},
		]},
		&"warn_suspicious": {"chance": 1.0, "cooldown": 40.0, "lines": [
			{"id": "frank_warn_suspicious_1", "chirp": "whisper", "es": "«Shh… Ese ha oído algo.»"},
			{"id": "frank_warn_suspicious_2", "chirp": "whisper", "es": "«Quieto. Agáchate.»"},
		]},
		# --- Hallazgos: señala lo escondido y abre pestillos desde el otro lado. ---
		&"find_item": {"chance": 1.0, "cooldown": 6.0, "lines": [
			{"id": "frank_find_item_1", "chirp": "chatter", "es": "«¡Eh! Ahí hay algo.»"},
			{"id": "frank_find_item_2", "chirp": "chatter", "es": "«Mira allí. ¿Lo ves? Yo sí.»"},
		]},
		&"found_item": {"chance": 0.4, "cooldown": 30.0, "lines": [
			{"id": "frank_found_item_1", "chirp": "happy", "es": "«¡La mitad es mía!»"},
			{"id": "frank_found_item_2", "chirp": "happy", "es": "«¿Ves? Sin mí, ni lo encuentras.»"},
			{"id": "frank_found_item_3", "chirp": "chatter", "es": "«¿Se come? …Pues vaya.»"},
		]},
		&"poacher_note": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_poacher_note_1", "chirp": "sad", "es": "«…Esa jaula era para mí.»"},
		]},
		&"gate_locked": {"chance": 1.0, "cooldown": 30.0, "lines": [
			{"id": "frank_gate_locked_1", "chirp": "chatter", "es": "«Cerrado por dentro… Déjame a mí.»"},
		]},
		&"gate_go": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_gate_go_1", "chirp": "chatter", "es": "«Espera aquí. No toques nada.»"},
		]},
		&"gate_done": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_gate_done_1", "chirp": "happy", "es": "«¡Pestillo fuera! De nada, ¿eh?»"},
		]},
		# --- Distraer (FrankThrow): lanza una fruta. ---
		&"throw_go": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_throw_go_1", "chirp": "squeak", "effort": "little effort squeak, small monkey throwing something"},
		]},
		&"throw_hit": {"chance": 0.6, "cooldown": 0.0, "lines": [
			{"id": "frank_throw_hit_1", "chirp": "happy", "es": "«¡En toda la cara!»"},
			{"id": "frank_throw_hit_2", "chirp": "happy", "es": "«¡Ja! ¿Quieres otra?»"},
		]},
		&"throw_distract": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_throw_distract_1", "chirp": "whisper", "es": "«Ya mira para otro lado. ¡Ahora!»"},
			{"id": "frank_throw_distract_2", "chirp": "whisper", "es": "«Shh… Por detrás. Despacio.»"},
		]},
		&"throw_boss": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_throw_boss_1", "chirp": "indignant", "es": "«Ni la ha despeinado.»"},
		]},
		&"throw_wait": {"chance": 1.0, "cooldown": 8.0, "lines": [
			{"id": "frank_throw_wait_1", "chirp": "chatter", "es": "«Espera, que busco otra fruta.»"},
			{"id": "frank_throw_wait_2", "chirp": "chatter", "es": "«Me la comí. Dame un momento.»"},
		]},
		&"throw_nobody": {"chance": 1.0, "cooldown": 8.0, "lines": [
			{"id": "frank_throw_nobody_1", "chirp": "chatter", "es": "«¿A quién se la tiro? No veo a nadie.»"},
		]},
		# Sonidos sin subtítulo.
		&"happy": {"chance": 0.6, "cooldown": 3.0, "lines": [
			{"id": "frank_happy_1", "chirp": "happy", "effort": "little rising trill of a happy small monkey"},
			{"id": "frank_happy_2", "chirp": "squeak", "effort": "short cheerful squeak"},
		]},
		&"idle": {"chance": 0.3, "cooldown": 90.0, "lines": [
			{"id": "frank_idle_1", "chirp": "twitter", "effort": "soft twittering to himself, small monkey"},
			{"id": "frank_idle_2", "chirp": "squeak", "effort": "curious little squeak"},
		]},
		&"scared": {"chance": 0.2, "cooldown": 15.0, "lines": [
			{"id": "frank_scared_1", "chirp": "alarm", "effort": "sharp startled shriek of a small monkey"},
			{"id": "frank_scared_2", "chirp": "squeak", "effort": "frightened squeak"},
		]},
		# Acto III: la Ciudad del Río.
		&"zone_river": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_zone_river_1", "chirp": "chatter", "es": "«Agua. Mucha agua. Frank no nada. Que conste.»"},
		]},
		&"hint_crossbow": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_crossbow_1", "chirp": "chatter", "es": "«Tarda en cargar. Cuenta hasta tres y corre.»"},
			{"id": "frank_hint_crossbow_2", "chirp": "chatter", "es": "«Ese virote no lo pares quieto. O lo desvías o te apartas.»"},
		]},
		&"hint_sapper": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_sapper_1", "chirp": "chatter", "es": "«Cuando la maza se queda clavada, es tu turno.»"},
			{"id": "frank_hint_sapper_2", "chirp": "chatter", "es": "«¡El suelo! ¡Salta cuando pegue al suelo!»"},
		]},
		&"hint_orme": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_orme_1", "chirp": "chatter", "es": "«Las patas. Todo lo que tiene patas se cae.»"},
			{"id": "frank_hint_orme_2", "chirp": "chatter", "es": "«Hay dos ruedas. Con agua debajo, resbala.»"},
		]},
		&"seal_seen": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_seal_seen_1", "chirp": "sad", "es": "«Ese sello. Ahí. Ese papel.»"},
		]},
		# Acto IV: la Frontera.
		&"zone_frontier": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_zone_frontier_1", "chirp": "chatter", "es": "«Nadie nos pega. Qué raro. No me fío.»"},
		]},
		&"truce": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_truce_1", "chirp": "whisper", "es": "«¿La guardas? …¿De verdad? Bien. Bien.»"},
		]},
		&"hint_veteran": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_veteran_1", "chirp": "chatter", "es": "«Ese no te sigue. Vete para atrás y respira.»"},
			{"id": "frank_hint_veteran_2", "chirp": "chatter", "es": "«Contra la madera, una patada.»"},
		]},
		&"hint_horn": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_horn_1", "chirp": "chatter", "es": "«Al del cuerno, el primero.»"},
		]},
		&"hint_aren": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_hint_aren_1", "chirp": "chatter", "es": "«Eso lo hacía la capitana. Y eso otro, el grandote.»"},
			{"id": "frank_hint_aren_2", "chirp": "chatter", "es": "«Te mira las manos. No hagas siempre lo mismo.»"},
		]},
		&"register_seen": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_register_seen_1", "chirp": "sad", "es": "«Un libro. Ahí.»"},
		]},
		# Lo que piensa de lo que han oído (Overheard) y lo que contesta junto al fuego (CampTalk).
		&"talk_village": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_talk_village", "chirp": "chatter", "es": "«Cuentan mantas. Yo cuento panes. Cada uno lo suyo.»"},
		]},
		&"talk_cape": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_talk_cape", "chirp": "whisper", "es": "«Media capa cada uno. …Eso lo hago yo contigo.»"},
		]},
		&"talk_gate": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_talk_gate", "chirp": "sad", "es": "«¿Qué hay detrás de esa puerta? …No. No me lo digas.»"},
		]},
		&"talk_singing": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_talk_singing", "chirp": "twitter", "es": "«Una cárcel que canta. Yo tampoco duermo hoy.»"},
		]},
		&"talk_eleven": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_talk_eleven", "chirp": "chatter", "es": "«Once. Yo solo sé contar hasta banana.»"},
		]},
		&"talk_breakfast": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_talk_breakfast", "chirp": "whisper", "es": "«Yo pruebo tu pan por lo mismo. …Más o menos.»"},
		]},
		&"talk_allowed": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_talk_allowed", "chirp": "sad", "es": "«Hablan de ti. …No pongas esa cara. O sí.»"},
		]},
		&"talk_soup": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_talk_soup", "chirp": "happy", "es": "«Hay sopa. Lo he oído clarísimo.»"},
		]},
		&"camp_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_camp_1", "chirp": "sad", "es": "«Me fueron. Es distinto.»"},
		]},
		&"camp_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_camp_2", "chirp": "chatter", "es": "«Ya tengo nombre. …¿Cuál me habría puesto?»"},
		]},
		&"camp_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_camp_3", "chirp": "chatter", "es": "«Te mueves mucho. Casi me caigo dos veces.»"},
		]},
		&"camp_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_camp_4", "chirp": "whisper", "es": "«Yo tampoco. …¿Eso no es bueno?»"},
		]},
		&"camp_5": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_camp_5", "chirp": "happy", "es": "«Roncas.»"},
		]},
		&"camp_6": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_camp_6", "chirp": "whisper", "es": "«¿Y tú?»"},
		]},
		&"camp_7": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_camp_7", "chirp": "sad", "es": "«No saben quién eres.»"},
		]},
		&"camp_8": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_camp_8", "chirp": "twitter", "es": "«A donde vayas tú. …Si hay comida.»"},
		]},
		&"camp_9": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_camp_9", "chirp": "chatter", "es": "«Alguien tiene que cuidarte. Ya te lo dije.»"},
		]},
		&"path_pine_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_pine_2", "chirp": "chatter", "es": "«Una cocinera. Me guardaba las peladuras.»"},
		]},
		&"path_pine_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_pine_4", "chirp": "sad", "es": "«No lo sé. Por eso miro en todas las cocinas.»"},
		]},
		&"path_fort_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_fort_1", "chirp": "whisper", "es": "«¿Estás nervioso?»"},
		]},
		&"path_fort_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_fort_3", "chirp": "whisper", "es": "«Me estás apretando la cola.»"},
		]},
		&"path_scarf_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_scarf_2", "chirp": "chatter", "es": "«No la muerdo. La caliento.»"},
		]},
		&"path_scarf_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_scarf_4", "chirp": "happy", "es": "«Eso es que funciona.»"},
		]},
		&"path_mill_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_mill_1", "chirp": "chatter", "es": "«Yo trabajo como un molino: sin quejarme.»"},
		]},
		&"path_mill_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_mill_3", "chirp": "indignant", "es": "«Eso es cantar.»"},
		]},
		&"path_cook_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_cook_1", "chirp": "happy", "es": "«Huele a cocina. ¡Huele a cocina!»"},
		]},
		&"path_cook_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_cook_3", "chirp": "sad", "es": "«No. …Pero también guarda las peladuras.»"},
		]},
		&"path_climb_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_climb_2", "chirp": "whisper", "es": "«Qué pequeña. Parece que no le duele nada.»"},
		]},
		&"path_climb_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_climb_4", "chirp": "sad", "es": "«De lejos nada huele a nada.»"},
		]},
		&"path_falls_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_falls_2", "chirp": "chatter", "es": "«Yo me bañé una vez. No lo recomiendo.»"},
		]},
		&"path_falls_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_falls_4", "chirp": "happy", "es": "«…¿Eso ha sido una broma? ¡Has hecho una broma!»"},
		]},
		&"path_snow_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_snow_2", "chirp": "chatter", "es": "«¿Esto se come?»"},
		]},
		&"path_snow_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_snow_4", "chirp": "squeak", "es": "«Tarde.»"},
		]},
		&"path_bridge_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_bridge_2", "chirp": "chatter", "es": "«Será la que no quiere que pase nadie.»"},
		]},
		&"path_bridge_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_bridge_4", "chirp": "whisper", "es": "«Eso digo yo.»"},
		]},
		&"path_icefall_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_icefall_2", "chirp": "twitter", "es": "«Se habrá cansado.»"},
		]},
		&"path_icefall_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_icefall_4", "chirp": "sad", "es": "«Me habría caído bien.»"},
		]},
		&"path_high_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_high_2", "chirp": "whisper", "es": "«Yo solo he visto leña apilada. Para otros.»"},
		]},
		&"path_canal_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_canal_2", "chirp": "chatter", "es": "«A lo mejor tiran los ladrillos muy fuerte.»"},
		]},
		&"path_canal_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_canal_4", "chirp": "happy", "es": "«Has sonreído. La segunda de este mes. Las cuento.»"},
		]},
		&"path_wells_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_wells_2", "chirp": "chatter", "es": "«¿Y qué tiene de malo?»"},
		]},
		&"path_wells_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_wells_4", "chirp": "whisper", "es": "«A mí me parece lo normal.»"},
		]},
		&"path_dam_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_dam_2", "chirp": "whisper", "es": "«¿Tú ves un arma?»"},
		]},
		&"path_dam_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_dam_4", "chirp": "sad", "es": "«Entonces mírala bien. Antes de entrar.»"},
		]},
		&"path_carts_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_carts_2", "chirp": "chatter", "es": "«¿Y las de vuelta?»"},
		]},
		&"path_carts_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_carts_4", "chirp": "sad", "es": "«…No me gusta contar así.»"},
		]},
		&"after_varga": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_after_varga_1", "chirp": "sad", "es": "«¿Y ahora quién les lleva el agua?»"},
		]},
		&"after_ilse": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_after_ilse_1", "chirp": "sad", "es": "«Diecinueve. Yo sí me acuerdo.»"},
		]},
		&"talk_kitchen": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_talk_kitchen", "chirp": "indignant", "es": "«A esos sí. A esos sí que no los quiero cerca de una cocina.»"},
		]},
		&"path_ribbon_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_ribbon_1", "chirp": "sad", "es": "«Ese lleva una cinta como la tuya.»"},
		]},
		&"camp_10": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_camp_10", "chirp": "sad", "es": "«¿Y si no vamos?»"},
		]},
		&"camp_10_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_camp_10_b", "chirp": "sad", "es": "«¿Quién lo dice?»"},
		]},
		&"peel": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_peel", "chirp": "chatter", "es": "«La piel es mía.»"},
		]},
		# Lo que le dicen a Frank y lo que él contesta (FrankChat), y charlas nuevas.
		&"fan_child_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_child_2", "chirp": "happy", "es": "«Listo, el niño.»"},
		]},
		&"fan_child_after_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_child_after_2", "chirp": "sad", "es": "«…Dile que otro día. Díselo tú, que yo no puedo.»"},
		]},
		&"fan_sweeper_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_sweeper_2", "chirp": "whisper", "es": "«He pisado poquito.»"},
		]},
		&"fan_old_man_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_old_man_2", "chirp": "chatter", "es": "«Es verdad. Comemos mucho.»"},
		]},
		&"fan_road_man_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_road_man_2", "chirp": "whisper", "es": "«Me río mejor por fuera.»"},
		]},
		&"fan_mother_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_mother_2", "chirp": "happy", "es": "«¡Cucú!»"},
		]},
		&"fan_mountain_door_3_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_mountain_door_3_2", "chirp": "chatter", "es": "«Buena pregunta.»"},
		]},
		&"fan_boy_home_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_boy_home_2", "chirp": "indignant", "es": "«Menos que un cubo vacío, será.»"},
		]},
		&"fan_river_queue_1_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_river_queue_1_2", "chirp": "happy", "es": "«¡Medio cubo! Con eso me baño.»"},
		]},
		&"fan_river_queue_2_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_river_queue_2_2", "chirp": "twitter", "es": "«Uno, dos, tres… banana.»"},
		]},
		&"fan_river_queue_3_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_river_queue_3_2", "chirp": "sad", "es": "«A mí también él.»"},
		]},
		&"fan_shelter_healer_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_shelter_healer_2", "chirp": "chatter", "es": "«Son cuatro. No lo había pensado nunca.»"},
		]},
		&"fan_shelter_carter_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_shelter_carter_2", "chirp": "chatter", "es": "«Tú, poco a poco. Yo te espero arriba.»"},
		]},
		&"fan_shelter_girl_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_shelter_girl_4", "chirp": "happy", "es": "«Gracias. Por fin alguien.»"},
		]},
		&"fan_shelter_river_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_shelter_river_2", "chirp": "indignant", "es": "«¿Mejores que quién?»"},
		]},
		&"fan_shelter_scribe_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_fan_shelter_scribe_2", "chirp": "whisper", "es": "«Yo me apunto solo. Al desayuno.»"},
		]},
		&"path_rope_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_rope_2", "chirp": "indignant", "es": "«No. Es de cuando me bajaste.»"},
		]},
		&"path_rope_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_rope_4", "chirp": "happy", "es": "«Es mi trozo de cuerda.»"},
		]},
		&"path_rope_alone_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_rope_alone_2", "chirp": "indignant", "es": "«Es de cuando me bajé yo solito.»"},
		]},
		&"path_rope_alone_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_rope_alone_4", "chirp": "whisper", "es": "«Ya. Pero no me he bajado del hombro, ¿no?»"},
		]},
		&"path_leaf_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_leaf_2", "chirp": "chatter", "es": "«Déjala. Los rulos son para guardar cosas.»"},
		]},
		&"path_leaf_4": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_leaf_4", "chirp": "happy", "es": "«Repítelo. Más alto.»"},
		]},
		&"path_weight_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_weight_1", "chirp": "whisper", "es": "«¿Pesa mucho, la espada?»"},
		]},
		&"path_weight_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_path_weight_3", "chirp": "indignant", "es": "«Mentira.»"},
		]},
		&"talk_monkey": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "frank_talk_monkey", "chirp": "indignant", "es": "«Era la mejor que tenía.»"},
		]},
	},
	# Aldeanos (pasos 4.2 y 4.5): cada uno tiene su frase de antes de Varga (`<x>`) y la de después (`<x>_after`,
	# solo si Story tiene "boss_varga"). Cada frase se dice una vez por partida (Story "villager_<evento>").
	# Antes de Varga, una frase extra según la promesa del prólogo (`<x>_vow_stop` / `<x>_vow_end`, paso 4.6;
	# marca Story `villager_<x>_vow`). Sin evento `child_vow_end`, la niña se calla.
	# De momento solo subtítulo (el inglés es provisional, para la voz futura); `name` es el nombre del subtítulo.
	&"villager": {
		&"prologue_bread": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_prologue_bread_1", "name": "Aldeana", "en": "Are you going to the palace? Tell him thank you. Tell him my children have eaten.", "es": "¿Vas al palacio? Dale las gracias. Dile que mis hijos han comido."},
		]},
		&"sweeper": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_sweeper_1", "name": "Aldeana", "en": "No one goes in. The captain said so. Not even for bread.", "es": "No se entra. La capitana lo dijo. Ni por pan."},
		]},
		&"sweeper_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_sweeper_after_1", "name": "Aldeana", "en": "No one came to the door today. Nor yesterday.", "es": "Hoy nadie vino a la puerta. Ni ayer."},
		]},
		&"old_man": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_old_man_1", "name": "Viejo", "en": "My son's blankets... they burned them yesterday. All of them. He was standing there.", "es": "Las mantas de mi hijo… las quemaron ayer. Todas. Con él delante."},
		]},
		&"old_man_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_old_man_after_1", "name": "Viejo", "en": "No one burns the clothes anymore. She said it was the only thing that worked.", "es": "Ya nadie quema la ropa. Ella decía que era lo único que servía."},
		]},
		&"child": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_child_1", "name": "Niño", "en": "That's the captain. She says we can't come out.", "es": "Es la capitana. Dice que no podemos salir."},
		]},
		&"child_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_child_after_1", "name": "Niño", "en": "Have you seen the captain? She didn't bring the water today.", "es": "¿Ha visto a la capitana? Hoy no ha traído el agua."},
		]},
		&"road_man": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_road_man_1", "name": "Aldeano", "en": "They sent soldiers, not physicians. Again.", "es": "Mandaron soldados, no médicos. Otra vez."},
		]},
		&"road_man_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_road_man_after_1", "name": "Aldeano", "en": "They say the Regent's wagons are coming at last. I hope they bring physicians.", "es": "Dicen que por fin vienen los carros del Regente. Ojalá traigan médicos."},
		]},
		&"mother": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mother_1", "name": "Madre", "en": "Don't look, girl. Keep walking.", "es": "No mires, hija. Tú sigue andando."},
		]},
		&"mother_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mother_after_1", "name": "Madre", "en": "Don't look, girl. He's leaving.", "es": "No mires, hija. Ya se va."},
		]},
		# Tras las puertas del lazareto, sin Bram (LazaretDoor).
		&"lazaret_inside": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_lazaret_inside_1", "name": "Una voz", "en": "Bram? Is that you? ...We heard blows.", "es": "¿Bram? ¿Eres tú? …Hemos oído golpes."},
		]},
		&"lazaret_song": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_lazaret_song_1", "name": "Una niña", "en": "He did not sing tonight.", "es": "Hoy no ha cantado."},
		]},
		&"lazaret_key": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_lazaret_key_1", "name": "Una voz", "en": "The key...? All right. We will lock it from the inside. We know how he did things.", "es": "¿La llave…? Está bien. Cerramos por dentro. Sabemos cómo lo hacía él."},
		]},
		&"lazaret_later": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_lazaret_later_1", "name": "Una voz", "en": "Nobody has gone out. Two of us can stand now.", "es": "No ha salido nadie. Dos ya se tienen en pie."},
		]},
		# Alto Refugio (Acto II): huyen de Kael y hablan desde dentro de las casas.
		&"mountain_flee": {"chance": 1.0, "cooldown": 2.5, "lines": [
			{"id": "villager_mountain_flee_1", "name": "Aldeana", "en": "It is one from below! Inside!", "es": "¡Es uno de los de abajo! ¡Adentro!"},
			{"id": "villager_mountain_flee_2", "name": "Aldeano", "en": "The door, the door!", "es": "¡La puerta, la puerta!"},
			{"id": "villager_mountain_flee_3", "name": "Madre", "en": "Leave the bucket! Run!", "es": "¡Deja el cubo! ¡Corre!"},
		]},
		&"mountain_door_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mountain_door_1", "name": "Aldeana", "en": "Nobody is sick here. Go away. Please.", "es": "Aquí no hay nadie enfermo. Váyase. Por favor."},
		]},
		&"mountain_door_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mountain_door_2", "name": "Viejo", "en": "Did you come to count us? The last one also came to count us.", "es": "¿Viene a contarnos? El último también venía a contarnos."},
		]},
		&"mountain_door_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mountain_door_3", "name": "Niño", "en": "Mama, is that the one with the sword?", "es": "Mamá, ¿ese es el de la espada?"},
		]},
		&"mountain_door_1_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mountain_door_1_after", "name": "Aldeana", "en": "And who watches the road now?", "es": "¿Y ahora quién vigila el camino?"},
		]},
		&"mountain_door_2_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mountain_door_2_after", "name": "Viejo", "en": "Carts are coming up. I had never seen carts up here.", "es": "Suben carros. Yo nunca había visto carros aquí arriba."},
		]},
		&"mountain_door_3_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mountain_door_3_after", "name": "Niño", "en": "Mama, when is the lady with the bow coming?", "es": "Mamá, ¿cuándo viene la señora del arco?"},
		]},
		# La cuarta puerta: la madre del muchacho (RefugeFolk.mother_event()).
		&"mountain_mother": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mountain_mother_1", "name": "Una madre", "en": "My son is up there, minding the bridge. He is only a boy. Please.", "es": "Mi hijo está arriba, cuidando el puente. Es un crío. Por favor."},
		]},
		&"mountain_mother_spared": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mountain_mother_spared_1", "name": "Una madre", "en": "He came back. He will not tell me what happened. ...Thank you, whoever you are.", "es": "Ha vuelto. No me quiere contar qué pasó. …Gracias, sea quien sea."},
		]},
		&"mountain_mother_killed": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mountain_mother_killed_1", "name": "Una madre", "en": "He is late. He is never late for supper.", "es": "Tarda. Él nunca tarda a la hora de cenar."},
		]},
		&"child_vow_stop": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_child_vow_stop_1", "name": "Niño", "en": "Are you here to stop them? The bad ones, I mean?", "es": "¿Usted viene a detenerlos? ¿A los malos, digo?"},
		]},
		&"mother_vow_stop": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mother_vow_stop_1", "name": "Madre", "en": "Look, girl. Maybe this one listens.", "es": "Mire, hija. Quizá este sí escucha."},
		]},
		&"mother_vow_end": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mother_vow_end_1", "name": "Madre", "en": "Come, girl. Away from him.", "es": "Ven, hija. Lejos de él."},
		]},
		# Acto III: la cola del agua en la Plaza de los Pozos, antes y después de Orme.
		&"river_queue_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_queue_1", "name": "Aguadora", "en": "Two buckets each. The bell rings at noon. Do not push.", "es": "Dos cubos por casa. A mediodía suena la campana. No empuje."},
		]},
		&"river_queue_2": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_queue_2", "name": "Viejo", "en": "The Engineer tastes it every morning, before anyone. Every morning.", "es": "El Ingeniero la prueba cada mañana, antes que nadie. Cada mañana."},
		]},
		&"river_queue_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_queue_3", "name": "Muchacha", "en": "That well is shut because of my brother. Nobody else got sick after that.", "es": "Ese pozo se tapió por mi hermano. Después no enfermó nadie más."},
		]},
		&"river_queue_1_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_queue_1_after", "name": "Aguadora", "en": "It smells of mud. Nobody has rung the bell.", "es": "Huele a barro. Nadie ha tocado la campana."},
		]},
		&"river_queue_2_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_queue_2_after", "name": "Viejo", "en": "They wrote down my house. I asked about the water. They wrote that down too.", "es": "Apuntaron mi casa. Pregunté por el agua. También lo apuntaron."},
		]},
		&"river_queue_3_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_queue_3_after", "name": "Muchacha", "en": "And who will taste it tomorrow?", "es": "¿Y mañana quién la prueba?"},
		]},
		&"river_notary": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_notary_1", "name": "Notario", "en": "Empty. Empty. Occupied... for now. Next one.", "es": "Vacía. Vacía. Ocupada… de momento. La siguiente."},
		]},
		# Lo que se pregunta, al volver, en la aldea del Paso y en la montaña.
		&"river_ask_pass": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_ask_pass_1", "name": "Aldeana", "en": "The stream comes down cloudy. Did something happen up the river?", "es": "El arroyo baja turbio. ¿Ha pasado algo en el río?"},
		]},
		&"river_ask_mountain": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_ask_mountain_1", "name": "Aldeana", "en": "You came from below. Is the water still good there?", "es": "Usted viene de abajo. ¿Allí el agua sigue buena?"},
		]},
		# Acto IV: el Abrigo, detrás de la empalizada de Aren. Nadie se aparta de Kael.
		&"shelter_healer": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_shelter_healer", "name": "Curandera", "en": "Wipe your boots. Everyone comes in here, but with clean boots.", "es": "Límpiese las botas. Aquí entra todo el mundo, pero con las botas limpias."},
		]},
		&"shelter_carter": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_shelter_carter", "name": "Carretero", "en": "They carried me in. Look: yesterday I walked once around the yard.", "es": "A mí me trajeron en brazos. Mire: ayer di una vuelta entera al patio."},
		]},
		&"shelter_girl": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_shelter_girl", "name": "Niña", "en": "Are you sick too? There is soup.", "es": "¿Usted también está malo? Hay sopa."},
		]},
		&"shelter_river": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_shelter_river", "name": "Aguadora", "en": "I came from the River City. Nobody can drink there now. Here they boil it twice.", "es": "Vengo de la Ciudad del Río. Allí ya no se puede beber. Aquí la hierven dos veces."},
		]},
		&"shelter_scribe": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_shelter_scribe", "name": "Escribano", "en": "I took a book from the capital. I lost it in the pinewood, with the cart. Only names. But all of the names.", "es": "Saqué un libro de la capital. Lo perdí en el pinar, con el carro. Solo eran nombres. Pero eran todos los nombres."},
		]},
		&"shelter_scribe_after": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_shelter_scribe_after", "name": "Escribano", "en": "You read it? ...I am sorry. I looked for someone in it, too.", "es": "¿Lo ha leído? …Lo siento. Yo también busqué a alguien."},
		]},
		&"legend_notary": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_legend_notary", "name": "Notario", "en": "Kael... how is that written?", "es": "Kael… ¿cómo se escribe?"},
		]},
		# Lo que añaden si Kael se queda un rato con ellos ("<evento>_more", docs/21 §C).
		&"sweeper_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_sweeper_more", "name": "Aldeana", "en": "If you are thirsty, there is a bucket outside. Not the one inside. That one is theirs.", "es": "Si tiene sed, hay un cubo aquí fuera. El de dentro, no. El de dentro es de ellos."},
		]},
		&"sweeper_after_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_sweeper_after_more", "name": "Aldeana", "en": "I sweep because if I stop, I think.", "es": "Barro porque, si paro, pienso."},
		]},
		&"old_man_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_old_man_more", "name": "Viejo", "en": "He coughed at night, quietly, so I would not hear. And I pretended I did not.", "es": "Tosía de noche, bajito, para que yo no lo oyera. Y yo hacía como que no."},
		]},
		&"old_man_after_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_old_man_after_more", "name": "Viejo", "en": "I kept one shirt. I know I should not. ...Do not tell anyone.", "es": "Me guardé una camisa. Ya sé que no debía. …No lo cuente."},
		]},
		&"child_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_child_more", "name": "Niño", "en": "She taught me to tie my boots. Double knot, for running.", "es": "Me enseñó a atarme las botas. Con lazada doble, para correr."},
		]},
		&"child_after_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_child_after_more", "name": "Niño", "en": "I made her another drawing. This one has no smoke.", "es": "Le he hecho otro dibujo. Este no tiene humo."},
		]},
		&"road_man_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_road_man_more", "name": "Aldeano", "en": "I wrote three letters to the capital. I don't know if anyone lets them through.", "es": "Escribí tres cartas a la capital. No sé si alguien las deja pasar."},
		]},
		&"road_man_after_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_road_man_after_more", "name": "Aldeano", "en": "Some gentlemen came by with a book. They were writing down the houses. It must be for the bread.", "es": "Han pasado unos señores con un libro. Apuntaban las casas. Será para repartir el pan."},
		]},
		&"mother_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mother_more", "name": "Madre", "en": "I am not asking you to help. I am asking you not to knock.", "es": "No le pido que ayude. Le pido que no llame a la puerta."},
		]},
		&"mother_after_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mother_after_more", "name": "Madre", "en": "Her forehead is cool. Cool. ...Forgive me. It is all I count these days.", "es": "Tiene la frente fría. Fría. …Perdone. Hace días que no pienso en otra cosa."},
		]},
		&"mountain_mother_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mountain_mother_more", "name": "Una madre", "en": "I knitted the scarf long, so it would last him. This year it almost fits.", "es": "Le hice la bufanda larga, para que le durase. Este año casi le queda bien."},
		]},
		&"mountain_mother_spared_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mountain_mother_spared_more", "name": "Una madre", "en": "He ate for three. And he slept with the door open.", "es": "Ha comido por tres. Y ha dormido con la puerta abierta."},
		]},
		&"mountain_mother_killed_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_mountain_mother_killed_more", "name": "Una madre", "en": "I keep his plate by the fire. So it does not get cold.", "es": "Le tengo el plato junto al fuego. Así no se enfría."},
		]},
		&"river_queue_1_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_queue_1_more", "name": "Aguadora", "en": "We used to drink from the river. There used to be more of us.", "es": "Antes bebíamos del río. Antes éramos más."},
		]},
		&"river_queue_2_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_queue_2_more", "name": "Viejo", "en": "He says that if it makes him ill, then we will know not to. He laughs at it all by himself.", "es": "Dice que, si le sienta mal, ya sabremos que no. Se ríe él solo."},
		]},
		&"river_queue_3_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_queue_3_more", "name": "Muchacha", "en": "I laid the last brick myself. He asked me, and he stayed until I finished.", "es": "El último ladrillo lo puse yo. Me lo pidió él, y se quedó hasta que acabé."},
		]},
		&"river_queue_1_after_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_queue_1_after_more", "name": "Aguadora", "en": "My grandmother always kept three full jars, just in case. We used to laugh at her.", "es": "Mi abuela guardaba siempre tres cántaros llenos, por si acaso. Nos reíamos de ella."},
		]},
		&"river_queue_2_after_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_queue_2_after_more", "name": "Viejo", "en": "They made me sign. I cannot read. I signed.", "es": "Me hicieron firmar. No sé leer. Firmé."},
		]},
		&"river_queue_3_after_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_queue_3_after_more", "name": "Muchacha", "en": "Someone left a cup of clean water at his door. Nobody touches it.", "es": "Alguien ha dejado un vaso de agua limpia en su puerta. Nadie lo toca."},
		]},
		&"river_notary_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_river_notary_more", "name": "Notario", "en": "Do not look at me like that. I only write what has happened. ...Or what is going to.", "es": "No me mire así. Yo solo escribo lo que ya ha pasado. …O lo que va a pasar."},
		]},
		&"shelter_healer_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_shelter_healer_more", "name": "Curandera", "en": "Clean hands, bandages, boiled water. There is no other secret. I wish there were.", "es": "Manos limpias, vendas, agua hervida. No hay más secreto. Ojalá lo hubiera."},
		]},
		&"shelter_carter_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_shelter_carter_more", "name": "Carretero", "en": "The first week I counted the empty beds. Now I count who walks to the door.", "es": "La primera semana contaba las camas vacías. Ahora cuento quién llega andando a la puerta."},
		]},
		&"shelter_girl_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_shelter_girl_more", "name": "Niña", "en": "I stir it. It is the most important job. The general said so.", "es": "Yo la remuevo. Es el trabajo más importante. Lo dijo el general."},
		]},
		&"shelter_river_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_shelter_river_more", "name": "Aguadora", "en": "I left my door unlocked. What for, a lock.", "es": "Dejé la puerta sin llave. Para qué, la llave."},
		]},
		&"shelter_scribe_more": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_shelter_scribe_more", "name": "Escribano", "en": "I copied names from eight to eight. One day I copied my mother's.", "es": "Copiaba nombres de ocho a ocho. Un día copié el de mi madre."},
		]},
		&"prologue_road": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_prologue_road_1", "name": "Carretero", "en": "Going up to the Pass, soldier? Save yourself the walk. It is closed.", "es": "¿Subes al Paso, soldado? Ahórratelo. Está cerrado."},
		]},
		&"prologue_bread_back": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_prologue_bread_back_1", "name": "Carretero", "en": "A woman with a sword turned us back. She threw a sack of bread in the cart, as you would to a dog.", "es": "Nos echó una mujer con espada. Nos tiró un saco de pan al carro, como a los perros."},
		]},
		&"prologue_odd": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_prologue_odd_1", "name": "Su mujer", "en": "And not to drink along the way, she said. As if the water were hers too.", "es": "Y que no bebiéramos por el camino, dijo. Como si el agua también fuera suya."},
		]},
		&"road_carter": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_road_carter", "name": "Carretero", "en": "That is him. The one who opens the roads.", "es": "Es él. El que abre los caminos."},
		]},
		&"soup_sick": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_soup_sick", "name": "Niña", "en": "Are you sick too?", "es": "¿Usted también está malo?"},
		]},
		&"soup_eat": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_soup_eat", "name": "Niña", "en": "Well, you look it. Eat.", "es": "Pues tiene cara. Coma."},
		]},
		&"soup_who": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_soup_who", "name": "Niña", "en": "Who tied that for you?", "es": "¿Quién le ató eso?"},
		]},
		&"soup_where": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_soup_where", "name": "Niña", "en": "And where is she?", "es": "¿Y dónde está?"},
		]},
		&"soup_mother": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_soup_mother", "name": "Niña", "en": "...I am waiting for my mother too.", "es": "…A mi madre también la espero."},
		]},
		# Lo que le dicen a Frank y lo que él contesta (FrankChat), y charlas nuevas.
		&"fan_child_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_child_1", "name": "Niño", "en": "Is he yours? Or are you his?", "es": "¿Es suyo? ¿O es usted de él?"},
		]},
		&"fan_child_after_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_child_after_1", "name": "Niño", "en": "Does he want to stay? I have a blanket his size.", "es": "¿Se quiere quedar? Tengo una manta de su tamaño."},
		]},
		&"fan_sweeper_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_sweeper_1", "name": "Aldeana", "en": "That one had better not step where I swept. ...Fine. Let him.", "es": "Ese, que no pise lo barrido. …Bueno. Que pise."},
		]},
		&"fan_old_man_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_old_man_1", "name": "Viejo", "en": "My son wanted one of those. I told him they eat too much.", "es": "Mi hijo quería uno de esos. Le dije que comían mucho."},
		]},
		&"fan_old_man_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_old_man_3", "name": "Viejo", "en": "...I should have brought him one.", "es": "…Se lo tenía que haber traído."},
		]},
		&"fan_road_man_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_road_man_1", "name": "Aldeano", "en": "In the capital they sell them in cages. That one laughs better.", "es": "En la capital los venden en jaulas. Ese se ríe mejor."},
		]},
		&"fan_mother_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_mother_1", "name": "Madre", "en": "My daughter is peeking through my fingers. It is the monkey.", "es": "Mi hija está mirando entre mis dedos. Es por el mono."},
		]},
		&"fan_mother_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_mother_3", "name": "Madre", "en": "...She laughed. Did you hear? She laughed.", "es": "…Se ha reído. ¿Lo ha oído? Se ha reído."},
		]},
		&"fan_mountain_door_3_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_mountain_door_3_1", "name": "Niño", "en": "Mama, he has a monkey. Do bad men have monkeys?", "es": "Mamá, lleva un mono. ¿Los malos llevan mono?"},
		]},
		&"fan_river_queue_1_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_river_queue_1_1", "name": "Aguadora", "en": "The monkey has a mouth too. Half a bucket for him.", "es": "El mono también tiene boca. Medio cubo para él."},
		]},
		&"fan_river_queue_2_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_river_queue_2_1", "name": "Viejo", "en": "Look at him, he is counting the buckets.", "es": "Mírelo, está contando los cubos."},
		]},
		&"fan_river_queue_3_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_river_queue_3_1", "name": "Muchacha", "en": "My brother would have liked him.", "es": "A mi hermano le habría gustado."},
		]},
		&"fan_shelter_healer_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_shelter_healer_1", "name": "Curandera", "en": "And that one, he washes his hands. All four.", "es": "Y ese, que se lave las manos. Las cuatro."},
		]},
		&"fan_shelter_carter_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_shelter_carter_1", "name": "Carretero", "en": "If I could climb like that one, I would be home by now.", "es": "Si yo trepara como ese, ya estaría en mi casa."},
		]},
		&"fan_shelter_girl_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_shelter_girl_1", "name": "Niña", "en": "What is his name?", "es": "¿Cómo se llama?"},
		]},
		&"fan_shelter_girl_3": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_shelter_girl_3", "name": "Niña", "en": "That is an old gentleman’s name.", "es": "Es nombre de señor mayor."},
		]},
		&"fan_shelter_river_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_shelter_river_1", "name": "Aguadora", "en": "There were mice in my house. This one has better manners.", "es": "En mi casa había ratones. Este tiene mejores modales."},
		]},
		&"fan_shelter_scribe_1": {"chance": 1.0, "cooldown": 0.0, "lines": [
			{"id": "villager_fan_shelter_scribe_1", "name": "Escribano", "en": "Nobody ever wrote him down, did they? ...Good. It is better that way.", "es": "A él no lo ha apuntado nadie, ¿verdad? …Mejor. Así está bien."},
		]},
	},
}
