# 10 · Guion de voces

Archivo generado por `game/tests/export_voice_script.gd` a partir de `game/scripts/systems/voice_lines.gd`.
**No editar a mano**: cambiar las líneas en `voice_lines.gd` y volver a generarlo.

## Cómo se generan las voces

En local y gratis con **Kokoro** (modelo de voz abierto, licencia Apache 2.0: se puede usar en un juego
comercial). Instalado en `G:\Herramientas\tts`. Sin cuenta ni internet.

1. Si cambian las líneas: `--headless --path game --script res://tests/export_voice_script.gd`
   (regenera este documento y `tools/voice_lines.json`).
2. `G:\Herramientas\tts\venv\Scripts\python tools/gen_voices.py` (desde `G:\Game`): crea los `.wav` en
   `game/assets/audio/voice/<personaje>/`. Solo genera los que faltan; `--all` los rehace todos.
3. Abrir el juego: Godot los importa solo. Si falta alguno, el juego no falla: simplemente calla.

Las **frases** suenan naturales. Los **esfuerzos** (gritos, quejidos) se generan leyendo una interjección
(columna *Lee*); son la parte más débil. Para mejorarlos, sustituir el `.wav` por uno grabado o de un banco
de sonidos libre (CC0) con el mismo nombre. La descripción indica cómo debería sonar.

Guía de contenido (docs/04): nada sobrenatural en ningún texto. La prueba `voice_test` lo revisa sola.

## Kael (`kael`)

*Voz:* Hombre de unos 30 años, soldado de élite. Voz grave y contenida; en combate, esfuerzos secos y controlados. Kokoro: `bm_daniel`.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `kael_attack_1.wav` | attack | Hut! | short sharp exhale through clenched teeth while swinging a sword, adult man |
| `kael_attack_2.wav` | attack | Hup! | quick low grunt of effort, adult man, sword swing |
| `kael_attack_3.wav` | attack | Hah! | brief controlled 'hah' of exertion, adult man |
| `kael_heavy_1.wav` | heavy | Haraah! | strong full-body grunt, adult man bringing a heavy sword down |
| `kael_heavy_2.wav` | heavy | Hyah! | forceful 'hyah', adult man, overhead strike |
| `kael_art_1.wav` | art | Haaah! | short fierce battle shout, adult man, controlled and determined |
| `kael_art_2.wav` | art | Rraaagh! | deep roar of effort, adult man, leaping sword attack |
| `kael_throw_1.wav` | throw | Huff! | quick exhale, adult man throwing a small object |
| `kael_hurt_1.wav` | hurt | Ugh! | pained grunt, adult man struck by a blade |
| `kael_hurt_2.wav` | hurt | Agh! | sharp gasp of pain, adult man |
| `kael_hurt_3.wav` | hurt | Ungh... | teeth-gritted groan of pain, adult man |
| `kael_deathblow_1.wav` | deathblow | Haaah... | low heavy exhale after a decisive final sword strike, adult man |
| `kael_death_1.wav` | death | Aaagh... ahh... | dying groan, adult man collapsing to the ground |

## Soldado (`soldier`)

*Voz:* Hombre de mediana edad, soldado raso curtido. Voz áspera y ruda. Kokoro: `am_onyx`, con algo de aspereza.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `soldier_spot_1.wav` | spot | You shouldn't have come here. | Subtítulo: No deberías haber venido. |
| `soldier_spot_2.wav` | spot | Halt! Who goes there? | Subtítulo: ¡Alto! ¿Quién va? |
| `soldier_spot_3.wav` | spot | Draw your blade. | Subtítulo: Desenvaina. |
| `soldier_spot_4.wav` | spot | There he is! With me! | Subtítulo: ¡Ahí está! ¡Conmigo! |
| `soldier_spot_5.wav` | spot | It's him. The Regent's man. | Subtítulo: Es él. El del Regente. |
| `soldier_spot_6.wav` | spot | Not one step closer to the houses. | Subtítulo: Ni un paso más hacia las casas. |
| `soldier_warn_1.wav` | warn | Back! Stay away from the houses. | Subtítulo: ¡Atrás! No te acerques a las casas. |
| `soldier_surrender_1.wav` | surrender | No... no more. Take it. I only wanted to go home. | Subtítulo: No… no más. Tómala. Yo solo quería volver a casa. |
| `soldier_attack_1.wav` | attack | Rah! | rough grunt, middle-aged man swinging a sword |
| `soldier_attack_2.wav` | attack | Hup! | short aggressive 'hup', middle-aged man |
| `soldier_danger_1.wav` | danger | Raaaagh! | loud aggressive war cry, middle-aged man, before a powerful attack |
| `soldier_danger_2.wav` | danger | Hyaaah! | deep shout of effort, middle-aged man, charging |
| `soldier_hurt_1.wav` | hurt | Ugh! | pained grunt, middle-aged man |
| `soldier_hurt_2.wav` | hurt | Aagh! | sharp cry of pain, middle-aged man |
| `soldier_broken_1.wav` | broken | Hah... agh... | staggered, out-of-breath groan, middle-aged man losing balance |
| `soldier_death_1.wav` | death | Aaargh... ahh... | final dying exhale, middle-aged man |
| `soldier_victory_1.wav` | victory | Stay down. | Subtítulo: No te levantes. |
| `soldier_victory_2.wav` | victory | That's the end of you. | Subtítulo: Hasta aquí llegaste. |
| `soldier_talk_village_1.wav` | talk_village_1 | How many blankets today? | Subtítulo: ¿Cuántas mantas hoy? |
| `soldier_talk_village_2.wav` | talk_village_2 | Nine. Yesterday it was fourteen. | Subtítulo: Nueve. Ayer fueron catorce. |
| `soldier_talk_village_3.wav` | talk_village_3 | So it is going down. | Subtítulo: Entonces va bajando. |
| `soldier_talk_village_4.wav` | talk_village_4 | Or we are running out of blankets. | Subtítulo: O se nos acaban las mantas. |
| `soldier_talk_village_5.wav` | talk_village_5 | ...Let me think it is going down. | Subtítulo: …Déjame pensar que va bajando. |
| `soldier_talk_cape_1.wav` | talk_cape_1 | Aren't you cold? | Subtítulo: ¿Tú no tienes frío? |
| `soldier_talk_cape_2.wav` | talk_cape_2 | I burned it. Orders. We all burned ours. | Subtítulo: La quemé. Órdenes. Las quemamos todos. |
| `soldier_talk_cape_3.wav` | talk_cape_3 | In the middle of winter? | Subtítulo: ¿En pleno invierno? |
| `soldier_talk_cape_4.wav` | talk_cape_4 | The captain threw hers in first. Try arguing with that. | Subtítulo: La capitana echó la suya la primera. A ver quién discute eso. |
| `soldier_talk_cape_5.wav` | talk_cape_5 | Come here. Half a cape each. | Subtítulo: Anda, ven. Media capa para cada uno. |
| `soldier_talk_gate_1.wav` | talk_gate_1 | If just one man comes, what do we do? | Subtítulo: Si viene uno solo, ¿qué hacemos? |
| `soldier_talk_gate_2.wav` | talk_gate_2 | What she said. Warn him first. | Subtítulo: Lo que dijo ella. Avisar primero. |
| `soldier_talk_gate_3.wav` | talk_gate_3 | And if he does not listen? | Subtítulo: ¿Y si no escucha? |
| `soldier_talk_gate_4.wav` | talk_gate_4 | Then he does not reach Bram's door. What is in there does not come out. | Subtítulo: Entonces que no llegue a la puerta de Bram. Lo que hay ahí dentro no sale. |
| `soldier_talk_gate_5.wav` | talk_gate_5 | Have you seen them? | Subtítulo: ¿Tú los has visto? |
| `soldier_talk_gate_6.wav` | talk_gate_6 | I have heard them. That is enough for me. | Subtítulo: Los he oído. Con eso me basta. |
| `soldier_talk_singing_1.wav` | talk_singing_1 | Did you hear singing last night? | Subtítulo: ¿Oíste cantar anoche? |
| `soldier_talk_singing_2.wav` | talk_singing_2 | At the back. No words. Always the same tune. | Subtítulo: Al fondo. Sin letra. Siempre la misma. |
| `soldier_talk_singing_3.wav` | talk_singing_3 | And the big man? | Subtítulo: ¿Y el grandote? |
| `soldier_talk_singing_4.wav` | talk_singing_4 | Sitting against the door. Listening. | Subtítulo: Sentado contra la puerta. Escuchando. |
| `soldier_talk_singing_5.wav` | talk_singing_5 | ...Tonight I sleep in the yard. | Subtítulo: …Yo esta noche duermo en el patio. |
| `soldier_talk_eleven_1.wav` | talk_eleven_1 | She counted the villages again. | Subtítulo: Ha vuelto a contar las aldeas. |
| `soldier_talk_eleven_2.wav` | talk_eleven_2 | And? | Subtítulo: ¿Y? |
| `soldier_talk_eleven_3.wav` | talk_eleven_3 | Eleven. | Subtítulo: Once. |
| `soldier_talk_eleven_4.wav` | talk_eleven_4 | It is always eleven. | Subtítulo: Siempre son once. |
| `soldier_talk_eleven_5.wav` | talk_eleven_5 | That is the whole job, Pere. That it is always eleven. | Subtítulo: Ese es todo el trabajo, Pere. Que siempre sean once. |
| `soldier_suspicious_1.wav` | suspicious | Did you hear that? | Subtítulo: ¿Has oído eso? |
| `soldier_suspicious_2.wav` | suspicious | Who is there? | Subtítulo: ¿Quién anda ahí? |
| `soldier_suspicious_3.wav` | suspicious | There is someone in the trees. | Subtítulo: Ahí hay alguien. |
| `soldier_calm_1.wav` | calm | Nothing. The wind. | Subtítulo: Nada. El viento. |
| `soldier_calm_2.wav` | calm | I need to sleep more. | Subtítulo: Tengo que dormir más. |
| `soldier_calm_3.wav` | calm | I must have dreamt it. | Subtítulo: Me lo habré imaginado. |
| `soldier_lost_1.wav` | lost | He is gone. Stay close to me. | Subtítulo: Se ha ido. No te separes de mí. |
| `soldier_lost_2.wav` | lost | Leave him. The door, watch the door. | Subtítulo: Déjalo. La puerta, tú mira la puerta. |
| `soldier_ally_down_1.wav` | ally_down | No! Get up! Get up! | Subtítulo: ¡No! ¡Levántate! ¡Levántate! |
| `soldier_ally_down_2.wav` | ally_down | Hold on, I am coming! | Subtítulo: ¡Aguanta, que ya voy! |
| `soldier_ally_down_3.wav` | ally_down | You will pay for that! | Subtítulo: ¡Esa la vas a pagar! |
| `soldier_talk_kitchen_1.wav` | talk_kitchen_1 | When the old man falls, the kitchen first. Then the blankets. | Subtítulo: Cuando caiga el viejo, primero la cocina. Luego las mantas. |
| `soldier_talk_kitchen_2.wav` | talk_kitchen_2 | And the people? | Subtítulo: ¿Y la gente? |
| `soldier_talk_kitchen_3.wav` | talk_kitchen_3 | What people? | Subtítulo: ¿Qué gente? |
| `soldier_talk_kitchen_4.wav` | talk_kitchen_4 | ...Right. What people. | Subtítulo: …Ya. Qué gente. |
| `soldier_talk_monkey_1.wav` | talk_monkey_1 | They say he carries a monkey. | Subtítulo: Dicen que lleva un mono. |
| `soldier_talk_monkey_2.wav` | talk_monkey_2 | A monkey? | Subtítulo: ¿Un mono? |
| `soldier_talk_monkey_3.wav` | talk_monkey_3 | On his shoulder. With a scarf. It threw a fruit in the face of the one at the tower. | Subtítulo: En el hombro. Con bufanda. Al de la torre le tiró una fruta a la cara. |
| `soldier_talk_monkey_4.wav` | talk_monkey_4 | And what did he do? | Subtítulo: ¿Y qué hizo? |
| `soldier_talk_monkey_5.wav` | talk_monkey_5 | He ate it. He says it was good. | Subtítulo: Se la comió. Dice que estaba buena. |

## El anciano (`narrator`)

*Voz:* Kael anciano contando la historia junto a una fogata. Voz grave y gastada; habla despacio, dubitativo al corregirse. Kokoro: `bm_lewis`, más lenta y grave, con eco de sala.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `narrator_death_1.wav` | player_death | No... no, that's not how it happened. | Subtítulo: No… no fue así. |
| `narrator_death_2.wav` | player_death | Wait. Let me start again. | Subtítulo: Espera. Déjame empezar de nuevo. |
| `narrator_death_3.wav` | player_death | No... I'm getting ahead of myself. | Subtítulo: No… me estoy adelantando. |
| `narrator_player_death_2_1.wav` | player_death_2 | No... he did not fall there. Every version agrees on that. Almost every one. | Subtítulo: No… él no cayó ahí. En eso coinciden todas las versiones. Casi todas. |
| `narrator_player_death_2_2.wav` | player_death_2 | Hm. My memory is not what it was. | Subtítulo: Mm. Mi memoria ya no es lo que era. |
| `narrator_player_death_3_1.wav` | player_death_3 | No. Let me tell it right, at least this once. | Subtítulo: No. Deja que lo cuente bien, al menos esta vez. |
| `narrator_player_death_3_2.wav` | player_death_3 | That is not how... no. Again. | Subtítulo: No fue así… no. Otra vez. |
| `narrator_player_death_4_1.wav` | player_death_4 | I wish he had fallen there. No... that's not how it happened. | Subtítulo: Ojalá hubiera caído ahí. No… no fue así. |
| `narrator_player_death_4_2.wav` | player_death_4 | Let me rest a moment. Then I'll go on. | Subtítulo: Déjame descansar un momento. Luego sigo. |
| `narrator_story_prologue.wav` | story_prologue | This is the story of a warrior who saved a kingdom. Or so the songs say. | Subtítulo: Esta es la historia de un guerrero que salvó un reino. O eso dicen las canciones. |
| `narrator_story_camp_first.wav` | story_camp_first | The warrior rested by the fire. He never slept well. Not even then. | Subtítulo: El guerrero descansó junto al fuego. Nunca dormía bien. Ni siquiera entonces. |
| `narrator_story_frank_meet.wav` | story_frank_meet | The warrior never learned to speak monkey. But that look... that look, he understood. | Subtítulo: El guerrero nunca aprendió a hablar mono. Pero aquella mirada… aquella sí la entendió. |
| `narrator_story_frank_left.wav` | story_frank_left | The warrior walked right past him. He was not proud of it. The monkey followed him anyway. | Subtítulo: El guerrero pasó de largo. No se sintió orgulloso. El mono lo siguió igual. |
| `narrator_story_prologue_long.wav` | story_prologue_long | That one? It is long. And the night is cold. Come closer to the fire. | Subtítulo: ¿Esa? Es larga. Y la noche es fría. Acércate al fuego. |
| `narrator_story_prologue_true.wav` | story_prologue_true | That is how everyone told it. Listen... and then you tell me. | Subtítulo: Así la contaban todos. Escucha… y luego me lo dices tú. |
| `narrator_story_prologue_city.wav` | story_prologue_city | That winter, in the capital, the bread came from the palace. Every morning. For everyone. | Subtítulo: Aquel invierno, en la capital, el pan salía del palacio. Todas las mañanas. Para todos. |
| `narrator_story_prologue_city_2.wav` | story_prologue_city_2 | People said the Regent's name the way you say good morning. | Subtítulo: La gente decía el nombre del Regente como quien dice buenos días. |
| `narrator_story_prologue_cloth.wav` | story_prologue_cloth | The warrior knew that cloth well. He did not look at it twice. | Subtítulo: El guerrero conocía bien aquella tela. No la miró dos veces. |
| `narrator_story_prologue_six.wav` | story_prologue_six | It took him six. | Subtítulo: Tardó seis. |
| `narrator_story_prologue_order.wav` | story_prologue_order | It all began in the palace. To the warrior, it did not feel like an order. It felt like a promise. | Subtítulo: Todo empezó en el palacio. Al guerrero no le pareció una orden. Le pareció una promesa. |
| `narrator_story_prologue_summon.wav` | story_prologue_summon | They summoned the warrior at dawn. He had never stood so close to the Regent. | Subtítulo: Llamaron al guerrero al amanecer. Nunca había estado tan cerca del Regente. |
| `narrator_story_prologue_memory.wav` | story_prologue_memory | When he came home, the bed was empty. All he had left was the ribbon. | Subtítulo: Cuando volvió a casa, la cama estaba vacía. Solo le quedó la cinta. |
| `narrator_story_prologue_ribbon.wav` | story_prologue_ribbon | The warrior asked nothing more. He only looked at the ribbon on his wrist. | Subtítulo: El guerrero no preguntó nada más. Solo miró la cinta de su muñeca. |
| `narrator_story_prologue_end.wav` | story_prologue_end | His sister's ribbon. And at dawn, he set out for the Iron Pass. | Subtítulo: La cinta de su hermana. Y al amanecer partió hacia el Paso de Hierro. |
| `narrator_story_pass_village.wav` | story_pass_village | The village at the Iron Pass. The rebels had burned it. Everyone knew that. | Subtítulo: La aldea del Paso de Hierro. Los rebeldes la habían quemado. Todos lo sabían. |
| `narrator_story_pass_forest.wav` | story_pass_forest | Smoke rose above the trees. The warrior thought of his sister, and walked faster. | Subtítulo: Sobre los árboles subía humo. El guerrero pensó en su hermana y apuró el paso. |
| `narrator_story_pass_fortress.wav` | story_pass_fortress | The fortress gate. Behind it waited the Jailer and his chain. | Subtítulo: La puerta de la fortaleza. Tras ella esperaban el Carcelero y su cadena. |
| `narrator_story_bram_before.wav` | story_bram_before | They said the Jailer kept prisoners in the dark. They said a lot of things. | Subtítulo: Decían que el Carcelero tenía prisioneros a oscuras. Decían muchas cosas. |
| `narrator_story_bram_after.wav` | story_bram_after | The gate opened. People came out. He did not ask who they were. | Subtítulo: El portón se abrió. Salió gente. Él no preguntó quiénes eran. |
| `narrator_story_bram_key.wav` | story_bram_key | He left the key at the little window. The songs leave that part out. | Subtítulo: Dejó la llave en el ventanuco. En las canciones, esa parte no sale. |
| `narrator_story_varga_before.wav` | story_varga_before | Captain Varga. The finest blade of the rebellion. And the cruelest, they said. | Subtítulo: La capitana Varga. La mejor espada de la rebelión. Y la más cruel, decían. |
| `narrator_story_varga_after.wav` | story_varga_after | The Pass was free. The Regent's wagons rolled in the next morning. Free... yes. | Subtítulo: El Paso quedó libre. Las caravanas del Regente entraron a la mañana siguiente. Libre… sí. |
| `narrator_story_mountain.wav` | story_mountain | The High Mountain. The villagers ran when they saw him. Fear of the war, I suppose. | Subtítulo: La Montaña Alta. Los aldeanos huían al verlo. Miedo a la guerra, supongo. |
| `narrator_story_mountain_start.wav` | story_mountain_start | After Varga, the warrior climbed. The smoke did not reach that high. Nobody told him why. | Subtítulo: Después de Varga, el guerrero subió. Hasta allí no llegaba el humo. Nadie le explicó por qué. |
| `narrator_story_mountain_bridge.wav` | story_mountain_bridge | They say she mended those bridges herself. Plank by plank. A strange thing for someone who wants nobody to cross. | Subtítulo: Dicen que los puentes los arreglaba ella. Tabla por tabla. Raro, para alguien que no quiere que pase nadie. |
| `narrator_story_mountain_healthy.wav` | story_mountain_healthy | There were no grey cloths on the doors. Kael thought they had hidden them. Yes... that is what he thought. | Subtítulo: No había telas grises en las puertas. Kael pensó que las habían escondido. Sí… eso pensó. |
| `narrator_story_vow_stop.wav` | story_vow_stop | He told the Regent he would stop them. He did not say how. | Subtítulo: Le dijo al Regente que los detendría. No le dijo cómo. |
| `narrator_story_vow_end.wav` | story_vow_end | He promised the Regent he would finish them. And he was a man of his word. | Subtítulo: Le prometió al Regente que acabaría con ellos. Y era hombre de palabra. |
| `narrator_story_ilse_before.wav` | story_ilse_before | Ilse the Huntress guarded the mountain road. Against whom, he never asked. | Subtítulo: Ilse, la Cazadora, vigilaba el camino de la montaña. Contra quién, él nunca lo preguntó. |
| `narrator_story_ilse_after.wav` | story_ilse_after | The road was open. Others climbed it after him. Many others. | Subtítulo: El camino quedó abierto. Otros subieron detrás de él. Muchos otros. |
| `narrator_story_river.wav` | story_river | The River City. Its wells were sealed, with signs he did not stop to read. | Subtítulo: La Ciudad del Río. Sus pozos estaban tapiados, con carteles que no se paró a leer. |
| `narrator_story_orme_before.wav` | story_orme_before | The Engineer and his great machine. A weapon against the capital. That is what they told him. | Subtítulo: El Ingeniero y su gran máquina. Un arma contra la capital. Eso le dijeron. |
| `narrator_story_orme_after.wav` | story_orme_after | He did not read the letter on the Engineer's desk. No... he read it. He kept it. | Subtítulo: No leyó la carta de la mesa del Ingeniero. No… sí la leyó. La guardó. |
| `narrator_story_frontier.wav` | story_frontier | The last cordon. No one knows anymore which part is true and which part is the song. | Subtítulo: El último cordón. Ya nadie sabe qué parte es verdad y qué parte es canción. |
| `narrator_story_aren_before.wav` | story_aren_before | General Aren did not draw his sword. He was waiting for him. He only wanted to talk. | Subtítulo: El general Aren no desenvainó. Lo estaba esperando. Solo quería hablar. |
| `narrator_story_ending_legend.wav` | story_ending_legend | The warrior saved the kingdom. That is what the songs say. I was that warrior. And I saved no one. | Subtítulo: El guerrero salvó el reino. Eso dicen las canciones. Yo fui ese guerrero. Y no salvé a nadie. |
| `narrator_story_ending_trial.wav` | story_ending_trial | I was that warrior. And at the end, I did the only thing left to me. I stopped obeying. | Subtítulo: Yo fui ese guerrero. Y al final hice lo único que me quedaba: dejé de obedecer. |
| `narrator_story_river_work.wav` | story_river_work | Everything worked in that city. The mills, the canals, the bells for the water. He found it... suspicious. | Subtítulo: En aquella ciudad todo funcionaba. Los molinos, los canales, la campana del agua. A él le pareció… sospechoso. |
| `narrator_story_river_wells.wav` | story_river_wells | Clean water, the signs said. Do not touch. He thought it was a threat. It was... no. Let me go on. | Subtítulo: Agua limpia, decían los carteles. No tocar. Él creyó que era una amenaza. Era… no. Déjame seguir. |
| `narrator_story_river_water.wav` | story_river_water | The water came down brown that afternoon. From the rain, they said. It had not rained. | Subtítulo: Aquella tarde el agua bajó marrón. Por la lluvia, dijeron. No había llovido. |
| `narrator_story_frontier_halt.wav` | story_frontier_halt | They asked him to lower his sword. He had been given many orders. Nobody had ever asked him. | Subtítulo: Le pidieron que bajara la espada. Le habían ordenado muchas cosas. Pedir… nadie le había pedido nunca nada. |
| `narrator_story_frontier_shelter.wav` | story_frontier_shelter | Behind that wall there was... people. Only people. Eating soup. | Subtítulo: Detrás de aquella muralla había… gente. Solo gente. Comiendo sopa. |
| `narrator_story_legend_1.wav` | story_legend_1 | The Regent came in through the gate the warrior had opened. Behind him, the wagons. And behind the wagons, the fever. | Subtítulo: El Regente entró por la puerta que el guerrero había abierto. Detrás de él, los carros. Y detrás de los carros, la fiebre. |
| `narrator_story_legend_2.wav` | story_legend_2 | They gave him a medal. In a very large hall. There was no one in it. | Subtítulo: Le dieron una medalla. En una sala muy grande. No había nadie. |
| `narrator_story_legend_home.wav` | story_legend_home | He left the medal on the bed. It weighed so little that it made no mark. | Subtítulo: Dejó la medalla encima de la cama. Pesaba tan poco que no dejó marca. |
| `narrator_story_legend_fire.wav` | story_legend_fire | And so the kingdom was saved. And the warrior went home, and... no. There was no one at home. | Subtítulo: Y así se salvó el reino. Y el guerrero volvió a su casa, y… no. En su casa no había nadie. |
| `narrator_story_trial_1.wav` | story_trial_1 | There was no battle. That is why there is no song. | Subtítulo: No hubo batalla. Por eso no hay ninguna canción. |
| `narrator_story_trial_proof.wav` | story_trial_proof | Aren took the proof to the capital, on foot. The nobles read it. One by one, they stopped looking at the Regent. | Subtítulo: Aren llevó las pruebas a la capital, a pie. Los nobles las leyeron. Uno a uno, dejaron de mirar al Regente. |
| `narrator_story_trial_word.wav` | story_trial_word | There were no papers. So Aren took the warrior. And the warrior talked for a whole day, and hid nothing. | Subtítulo: No había papeles. Así que Aren llevó al guerrero. Y el guerrero habló un día entero, y no se calló nada. |
| `narrator_story_trial_2.wav` | story_trial_2 | Then they judged him, too. He said yes to everything. It was nine years. | Subtítulo: Después lo juzgaron a él. Dijo que sí a todo. Fueron nueve años. |
| `narrator_story_trial_3.wav` | story_trial_3 | When he came out, he asked for work in a lazaret. He washed blankets. He boiled the bandages twice. | Subtítulo: Al salir pidió trabajo en un lazareto. Lavaba mantas. Hervía las vendas dos veces. |
| `narrator_story_trial_name.wav` | story_trial_name | A woman asked him who he was. He told her. She looked at him for a while. Then she took the other end of the blanket. | Subtítulo: Una mujer le preguntó quién era. Se lo dijo. Ella se quedó mirándolo. Luego le sujetó la otra punta de la manta. |
| `narrator_story_trial_end.wav` | story_trial_end | Sit down, then. It is a long one. | Subtítulo: Siéntate, entonces. Es larga. |
| `narrator_story_camp_hunters.wav` | story_camp_hunters | That night Frank combed his hair, looking for fleas. He found none. He went on looking. | Subtítulo: Aquella noche Frank le revisó el pelo buscando pulgas. No encontró ninguna. Siguió buscando igual. |
| `narrator_story_camp_fort.wav` | story_camp_fort | Before going up to Varga he cleaned his sword. Twice. It was already clean. | Subtítulo: Antes de subir a por Varga limpió la espada. Dos veces. Ya estaba limpia. |
| `narrator_story_camp_peaks.wav` | story_camp_peaks | It was snowing. His sister never saw the snow. He kept a little in his hand, to show her. ...It melted, of course. | Subtítulo: Nevaba. Su hermana nunca vio la nieve. Él se guardó un poco en la mano, para enseñársela. …Se derritió, claro. |
| `narrator_story_camp_refuge.wav` | story_camp_refuge | Someone had left firewood by that fire. Dry. Nobody said who. He used it, and did not ask. | Subtítulo: Alguien había dejado leña junto a aquella fogata. Seca. Nadie dijo quién. Él la usó, y no preguntó. |
| `narrator_story_camp_aqueduct.wav` | story_camp_aqueduct | The water ran all night above him. Clean. It was the last night he slept straight through. | Subtítulo: El agua corría toda la noche por encima de él. Limpia. Fue la última noche que durmió seguido. |
| `narrator_story_camp_plaza.wav` | story_camp_plaza | He washed his hands at the well. A woman made room for him in the queue. She wished him good night. | Subtítulo: Se lavó las manos en el pozo. Una mujer le hizo sitio en la cola. Le dio las buenas noches. |
| `narrator_story_camp_carts.wav` | story_camp_carts | The wheels had cut that road as deep as a ditch. So many carts. He counted the tracks until he fell asleep. | Subtítulo: Las ruedas habían dejado aquel camino hondo como una zanja. Tantos carros. Contó las huellas hasta dormirse. |
| `narrator_story_camp_last.wav` | story_camp_last | It was his last campfire as a soldier. Frank did not make a sound all night. Neither did he. | Subtítulo: Fue su última fogata de soldado. Frank no chilló en toda la noche. Él tampoco dijo nada. |
| `narrator_story_prologue_obey.wav` | story_prologue_obey | Nobody ever saw him take one step back. | Subtítulo: Nadie lo vio nunca dar un paso atrás. |
| `narrator_story_prologue_well.wav` | story_prologue_well | And at midday everyone went down to the old well with their buckets. As always. | Subtítulo: Y a mediodía bajaban todos con los cubos al pozo viejo. Como siempre. |
| `narrator_story_prologue_door.wav` | story_prologue_door | They summoned the warrior at dawn. He had guarded that door for many nights. He had never walked through it. | Subtítulo: Llamaron al guerrero al amanecer. Había guardado aquella puerta muchas noches. Nunca la había cruzado. |
| `narrator_story_prologue_watch.wav` | story_prologue_watch | Four nights he stood guard on those steps. It snowed on all four. | Subtítulo: Cuatro noches estuvo de guardia en aquellos escalones. Nevó las cuatro. |
| `narrator_story_prologue_thanked.wav` | story_prologue_thanked | He thanked him. | Subtítulo: Le dio las gracias. |
| `narrator_story_prologue_told.wav` | story_prologue_told | She asked him not to. | Subtítulo: Ella le pidió que no entrara. |
| `narrator_story_prologue_could.wav` | story_prologue_could | …Yes. He could have. | Subtítulo: …Sí. Podía. |
| `narrator_story_prologue_floor.wav` | story_prologue_floor | That night he went home. Since she was gone he slept in the hallway, on the floor. He did not dare unmake the bed. | Subtítulo: Aquella noche volvió a casa. Desde que ella faltaba dormía en el pasillo, en el suelo. No se atrevía a deshacer la cama. |
| `narrator_story_prologue_candle.wav` | story_prologue_candle | This time he went in. He lit her candle, and laid the sword where she used to sleep. | Subtítulo: Esta vez entró. Encendió la vela de ella y dejó la espada donde ella dormía. |
| `narrator_story_prologue_leave.wav` | story_prologue_leave | At dawn he picked it up again. The candle he left burning. | Subtítulo: Al amanecer la volvió a coger. La vela la dejó encendida. |
| `narrator_story_prologue_stone.wav` | story_prologue_stone | The warrior carried it with him, the way you carry a pebble in your boot. | Subtítulo: Al guerrero se le quedó dentro, como una piedrecita en la bota. |
| `narrator_story_bram_bed.wav` | story_bram_bed | By the door there was a straw bed. He slept there, on the ground. On the outside. | Subtítulo: Junto a la puerta había un jergón. Dormía ahí, en el suelo. Por fuera. |
| `narrator_story_varga_ribbon.wav` | story_varga_ribbon | On her wrist she wore a blue ribbon, an old one. The same as his. The warrior saw it. He said nothing. | Subtítulo: En la muñeca llevaba una cinta azul, vieja. Igual que la de él. El guerrero la vio. No dijo nada. |
| `narrator_story_ilse_count.wav` | story_ilse_count | That night, no one counted the children. | Subtítulo: Aquella noche nadie contó a los niños. |
| `narrator_story_orme_cup.wav` | story_orme_cup | A tin cup hung from his belt. Every morning he drank the water first, before anyone. | Subtítulo: Del cinto le colgaba un vaso. Todas las mañanas bebía él primero, antes que nadie. |
| `narrator_story_legend_houses.wav` | story_legend_houses | In spring they wrote down the empty houses. They fit on one page. | Subtítulo: En primavera apuntaron las casas vacías. Cabían en una página. |
| `narrator_story_trial_regent.wav` | story_trial_regent | No one shouted at the Regent. They took away his seal, and left him the chair. | Subtítulo: Al Regente nadie le gritó. Le quitaron el sello y le dejaron la silla. |
| `narrator_story_frontier_song.wav` | story_frontier_song | That night the warrior heard someone singing on the other side of the wall. A lullaby. It was the one Lira used to sing. Everyone sings it. | Subtítulo: Aquella noche el guerrero oyó cantar a alguien al otro lado de la muralla. Una canción de cuna. Era la que cantaba Lira. La canta todo el mundo. |

## El Regente (`regent`)

*Voz:* El Regente Malcor: hombre maduro, culto y cálido (prólogo, versión 2: tiene que parecer bueno); habla bajo, cercano, sin prisa. Kokoro: `bm_george`, con poco eco.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `regent_letter_varga.wav` | letter_varga | Kael. I knew I could count on you. The Pass is open, and I will sleep better tonight thanks to you. Ilse remains, in the mountains. Keep warm. | Subtítulo: Kael: sabía que podía contar contigo. El Paso está abierto, y esta noche dormiré mejor gracias a ti. Queda Ilse, en la montaña. Abrígate. |
| `regent_letter_ilse.wav` | letter_ilse | Kael. The mountain is open. Good. The wagons are already climbing. Go on to the river, and do not delay. | Subtítulo: Kael: la montaña está abierta. Bien. Los carros ya suben. Sigue hasta el río y no te demores. |
| `regent_prologue_rise.wav` | prologue_rise | Rise, Kael. You don't kneel here. Not today. | Subtítulo: Levántate, Kael. Aquí no te arrodillas. Hoy no. |
| `regent_prologue_lira.wav` | prologue_lira | I heard about Lira. I'm sorry. Truly. The fever doesn't care whose daughter she was. | Subtítulo: Supe lo de Lira. Lo siento. De verdad. A la fiebre no le importa de quién era hija. |
| `regent_prologue_duty.wav` | prologue_duty | You were on watch that week. Here, for me. I have not forgotten it, Kael. | Subtítulo: Aquella semana estabas de guardia. Aquí, por mí. Eso no se me olvida, Kael. |
| `regent_prologue_fear.wav` | prologue_fear | Fear did. When no one rules, fear does. | Subtítulo: El miedo. Cuando no manda nadie, manda el miedo. |
| `regent_prologue_loved.wav` | prologue_loved | I loved them all. That is why I ask you, and not an army. | Subtítulo: Los quise a todos. Por eso te lo pido a ti, y no a un ejército. |
| `regent_prologue_sword.wav` | prologue_sword | Take it. It was my father's. He used to say it weighs less if you ask it no questions. | Subtítulo: Toma. Era de mi padre. Decía que pesa menos si uno no le hace preguntas. |
| `regent_prologue_grief.wav` | prologue_grief | I have buried people this winter, too. | Subtítulo: Yo también he enterrado a gente este invierno. |
| `regent_prologue_hope.wav` | prologue_hope | There is a way no one else loses their Lira. The fever travels with people. Five of them hold the roads, and let no help through. | Subtítulo: Hay una forma de que nadie más pierda a su Lira. La fiebre viaja con la gente. Hay cinco que cierran los caminos y no dejan pasar la ayuda. |
| `regent_prologue_bram.wav` | prologue_bram | Bram. A huge man. A good one, once. Now he guards a door, and lets no one out. | Subtítulo: Bram. Un hombre enorme. Y bueno, en otro tiempo. Ahora guarda una puerta y no deja salir a nadie. |
| `regent_prologue_varga.wav` | prologue_varga | Varga. The finest captain I ever had. Something broke in her, up at the Pass. They say she burns villages. | Subtítulo: Varga. La mejor capitana que tuve. Algo se le torció en el Paso. Dicen que quema aldeas. |
| `regent_prologue_ilse.wav` | prologue_ilse | Ilse hunts in the mountains. The messengers I send up there... don't come back. | Subtítulo: Ilse caza en la montaña. Los mensajeros que envío allí… no vuelven. |
| `regent_prologue_orme.wav` | prologue_orme | Orme. The cleverest engineer in the kingdom. He holds the river dam in his hands. | Subtítulo: Orme. El ingeniero más listo del reino. Tiene la presa del río en sus manos. |
| `regent_prologue_aren.wav` | prologue_aren | And Aren. Him... you will meet at the end. | Subtítulo: Y Aren. A ese… lo conocerás al final. |
| `regent_prologue_vow_stop.wav` | prologue_vow_stop | Stop them. Yes. Do whatever is necessary, Kael. I trust your judgement. | Subtítulo: Detenerlos. Sí. Haz lo que sea necesario, Kael. Confío en tu juicio. |
| `regent_prologue_vow_end.wav` | prologue_vow_end | Let them suffer no more than they must. I trust you, Kael. | Subtítulo: Que no sufran más de lo necesario. Confío en ti, Kael. |
| `regent_letter_orme.wav` | letter_orme | Kael. Is his banner down? | Subtítulo: Kael: ¿ha caído ya su estandarte? |
| `regent_orme_offer.wav` | orme_offer | Orme. Open the dam and go. There is gold for you and for your people. The city will have to manage. | Subtítulo: Orme: abre la presa y márchate. Hay oro para ti y para los tuyos. La ciudad tendrá que arreglárselas. |
| `regent_legend_thanks.wav` | legend_thanks | The kingdom thanks you, Kael. Rest. Tomorrow there will be work. | Subtítulo: El reino te da las gracias, Kael. Descansa. Mañana habrá trabajo. |
| `regent_prologue_watch.wav` | prologue_watch | Four nights, they tell me. Is there no one waiting for you? | Subtítulo: Cuatro noches, me han dicho. ¿No tienes a nadie esperándote? |
| `regent_prologue_where.wav` | prologue_where | …A fever. Where does she live? | Subtítulo: …Fiebre. ¿Dónde vive? |
| `regent_prologue_two.wav` | prologue_two | Two more nights, Kael. Then you go to her, and you take my own physician. You have my word. | Subtítulo: Dos noches más, Kael. Luego vas con ella y te llevas a mi médico. Tienes mi palabra. |
| `regent_road_thin.wav` | road_thin | Kael. You have grown thin. Eat something, please. | Subtítulo: Kael. Has adelgazado. Come algo, por favor. |
| `regent_road_long.wav` | road_long | One left. How long will you need? | Subtítulo: Queda uno. ¿Cuánto tardarás? |
| `regent_road_noon.wav` | road_noon | Tomorrow at noon these wagons must be on the other side. | Subtítulo: Mañana al mediodía estos carros tienen que estar al otro lado. |
| `regent_road_help.wav` | road_help | Help. ...I told you that already, did I not? | Subtítulo: Ayuda. …Ya te lo dije, ¿no? |
| `regent_road_orme.wav` | road_orme | I offered him a way out. He was a clever man. You are a loyal one. That is better. | Subtítulo: Le ofrecí una salida. Era un hombre listo. Tú eres un hombre leal. Es mejor. |
| `regent_road_aren.wav` | road_aren | Do not talk to Aren. He talks very well. | Subtítulo: Con Aren no hables. Habla muy bien. |

## Kael (`kael_scene`)

*Voz:* Kael en las escenas (la misma voz que en combate, sin eco): sereno, obediente. Kokoro: `bm_daniel`.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `kael_scene_memory_open.wav` | memory_open | Lira. It's me. Open the door. | Subtítulo: Lira. Soy yo. Abre. |
| `kael_scene_memory_orders.wav` | memory_orders | I have to go. Five days. Those are the orders. | Subtítulo: Me tengo que ir. Cinco días. Son órdenes. |
| `kael_scene_memory_always.wav` | memory_always | Always. | Subtítulo: Siempre. |
| `kael_scene_prologue_who.wav` | prologue_who | Who told them to close the roads? | Subtítulo: ¿Quién les mandó cerrarlos? |
| `kael_scene_prologue_knew.wav` | prologue_knew | You knew them all. | Subtítulo: Los conocéis a todos. |
| `kael_scene_prologue_farewell.wav` | prologue_farewell | For the fever to end. | Subtítulo: Que se acabe la fiebre. |
| `kael_scene_prologue_need.wav` | prologue_need | What do you need of me, my lord? | Subtítulo: ¿Qué necesitáis de mí, mi señor? |
| `kael_scene_prologue_promise.wav` | prologue_promise | I promise. | Subtítulo: Lo prometo. |
| `kael_scene_prologue_choice_stop.wav` | prologue_choice_stop | I will stop them, my lord. | Subtítulo: Los detendré, mi señor. |
| `kael_scene_prologue_choice_end.wav` | prologue_choice_end | I will put an end to them. | Subtítulo: Acabaré con ellos. |
| `kael_scene_varga_1.wav` | varga_1 | The Regent says you burn villages. | Subtítulo: El Regente dice que quemáis aldeas. |
| `kael_scene_varga_1b.wav` | varga_1b | It's closed because you close it. His wagons bring grain and physicians, and you turn them back while those people die behind your grey cloths. | Subtítulo: Está cerrado porque tú lo cierras. Sus carros traen grano y médicos, y tú los mandas de vuelta mientras esa gente se muere detrás de tus telas grises. |
| `kael_scene_varga_1c.wav` | varga_1c | I don't need him to. My sister died of this same fever. Nobody came for her. I won't let you make anyone else wait. | Subtítulo: No necesito que me lo diga. Mi hermana murió de esta misma fiebre. Nadie vino a ayudarla. No dejaré que hagas esperar a nadie más. |
| `kael_scene_varga_name.wav` | varga_name | ...Lira. | Subtítulo: …Lira. |
| `kael_scene_varga_2.wav` | varga_2 | I have my orders. | Subtítulo: Tengo mis órdenes. |
| `kael_dov_1.wav` | dov_1 | Did you bring the order? | Subtítulo: ¿Traes la orden? |
| `kael_dov_1b.wav` | dov_1b | And you lost them. | Subtítulo: Y los perdiste. |
| `kael_dov_2.wav` | dov_2 | They must be hiding the sick. | Subtítulo: Estarán escondiendo a los enfermos. |
| `kael_dov_truth.wav` | dov_truth | No. I have not seen it. | Subtítulo: No. No lo he visto. |
| `kael_dov_orders.wav` | dov_orders | We follow orders. | Subtítulo: Cumplimos órdenes. |
| `kael_ilse_1.wav` | ilse_1 | Where are they? | Subtítulo: ¿Dónde están? |
| `kael_ilse_2.wav` | ilse_2 | The Regent says you hunt them. | Subtítulo: El Regente dice que los cazas. |
| `kael_ilse_3.wav` | ilse_3 | Step away from the road. | Subtítulo: Apártate del camino. |
| `kael_ilse_3c.wav` | ilse_3c | Are any of them yours? | Subtítulo: ¿Alguno es tuyo? |
| `kael_ilse_3b.wav` | ilse_3b | In the capital there are many missing. | Subtítulo: En la capital faltan muchos. |
| `kael_scene_frank_1.wav` | frank_1 | Go on. Back to your own kind. | Subtítulo: Anda, vete. Vuelve con los tuyos. |
| `kael_scene_frank_2.wav` | frank_2 | ...Do as you like. | Subtítulo: …Haz lo que quieras. |
| `kael_orme_1.wav` | orme_1 | That machine is aimed at the capital. | Subtítulo: Esa máquina apunta a la capital. |
| `kael_orme_2.wav` | orme_2 | Open the dam. | Subtítulo: Abre la presa. |
| `kael_orme_2c.wav` | orme_2c | I did not come to drink. | Subtítulo: No he venido a beber. |
| `kael_orme_2b.wav` | orme_2b | And you keep it behind a war machine. | Subtítulo: Y la guardas detrás de una máquina de guerra. |
| `kael_register_1.wav` | register_1 | Lira. Daughter of Doran. ...Inside the walls. | Subtítulo: Lira. Hija de Doran. …Dentro de las murallas. |
| `kael_register_2.wav` | register_2 | A month. A month before they closed anything. | Subtítulo: Un mes. Un mes antes de que cerraran nada. |
| `kael_aren_1.wav` | aren_1 | The Regent wants your banner. | Subtítulo: El Regente quiere tu estandarte. |
| `kael_aren_2.wav` | aren_2 | You closed the roads. My sister died waiting for help. | Subtítulo: Cerraste los caminos. Mi hermana murió esperando ayuda. |
| `kael_aren_knows.wav` | aren_knows | ...A month later. You closed them a month later. | Subtítulo: …Un mes después. Los cerraste un mes después. |
| `kael_aren_silent.wav` | aren_silent | That does not matter now. | Subtítulo: Eso ya no importa. |
| `kael_aren_raise.wav` | aren_raise | It is too late for me to go home. | Subtítulo: Ya es tarde para que yo vuelva a casa. |
| `kael_aren_lower.wav` | aren_lower | I am tired, General. | Subtítulo: Estoy cansado, general. |
| `kael_aren_proof.wav` | aren_proof | Take it. It has names. And his seal. | Subtítulo: Toma. Tiene nombres. Y su sello. |
| `kael_aren_word.wav` | aren_word | I have no proof. I have what I did. | Subtítulo: No tengo pruebas. Tengo lo que hice. |
| `kael_camp_1.wav` | camp_1_k | You left home too? | Subtítulo: ¿Tú también te fuiste de casa? |
| `kael_camp_2.wav` | camp_2_k | Lira would have given you a name in one minute. | Subtítulo: Lira te habría puesto nombre en un minuto. |
| `kael_camp_2_b.wav` | camp_2_k2 | ...Something silly. | Subtítulo: …Uno tonto. |
| `kael_camp_3.wav` | camp_3_k | You did not sleep either. | Subtítulo: Tú tampoco has dormido. |
| `kael_camp_4.wav` | camp_4_k | I have not seen one sick person up here. | Subtítulo: Aquí arriba no he visto ni un enfermo. |
| `kael_camp_4_b.wav` | camp_4_k2 | ...It should be. | Subtítulo: …Debería serlo. |
| `kael_camp_5.wav` | camp_5_k | She used to say I snore. | Subtítulo: Ella decía que ronco. |
| `kael_camp_6.wav` | camp_6_k | The Regent said he trusted my judgement. | Subtítulo: El Regente dijo que confiaba en mi juicio. |
| `kael_camp_7.wav` | camp_7_k | They made room for me in the water queue. | Subtítulo: Me hicieron sitio en la cola del agua. |
| `kael_camp_7_b.wav` | camp_7_k2 | No. They do not. | Subtítulo: No. No lo saben. |
| `kael_camp_8.wav` | camp_8_k | When this is over, where will you go? | Subtítulo: Cuando esto acabe, ¿adónde irás? |
| `kael_camp_9.wav` | camp_9_k | You could leave now. I would understand. | Subtítulo: Podrías irte ahora. Lo entendería. |
| `kael_path_pine_1.wav` | path_pine_1 | Before me, who looked after you? | Subtítulo: Antes de mí, ¿quién te cuidaba? |
| `kael_path_pine_3.wav` | path_pine_3 | What became of her? | Subtítulo: ¿Y qué fue de ella? |
| `kael_path_fort_2.wav` | path_fort_2 | No. | Subtítulo: No. |
| `kael_path_fort_4.wav` | path_fort_4 | ...Sorry. | Subtítulo: …Perdona. |
| `kael_path_scarf_1.wav` | path_scarf_1 | Stop chewing the scarf. | Subtítulo: Deja de morder la bufanda. |
| `kael_path_scarf_3.wav` | path_scarf_3 | It's wet. | Subtítulo: Está mojada. |
| `kael_path_mill_2.wav` | path_mill_2 | You have been complaining since the Pass. | Subtítulo: Llevas quejándote desde el Paso. |
| `kael_path_cook_2.wav` | path_cook_2 | Is it her? | Subtítulo: ¿Es ella? |
| `kael_path_cook_4.wav` | path_cook_4 | We'll keep looking. | Subtítulo: Seguiremos mirando. |
| `kael_path_climb_1.wav` | path_climb_1 | You can see the whole village from here. | Subtítulo: Desde aquí se ve toda la aldea. |
| `kael_path_climb_3.wav` | path_climb_3 | From far away it doesn't smell of smoke. | Subtítulo: De lejos no huele a humo. |
| `kael_path_falls_1.wav` | path_falls_1 | Meltwater. It comes down from the High Mountain. | Subtítulo: Agua de deshielo. Baja de la Montaña Alta. |
| `kael_path_falls_3.wav` | path_falls_3 | It shows. | Subtítulo: Se nota. |
| `kael_path_snow_1.wav` | path_snow_1 | Snow. Hold on to the scarf. | Subtítulo: Nieve. Agárrate a la bufanda. |
| `kael_path_snow_3.wav` | path_snow_3 | No. | Subtítulo: No. |
| `kael_path_bridge_1.wav` | path_bridge_1 | New planks. New rope. Somebody looks after this. | Subtítulo: Tablas nuevas. Cuerda nueva. Alguien cuida esto. |
| `kael_path_bridge_3.wav` | path_bridge_3 | …Why mend it, then? | Subtítulo: …¿Y entonces para qué lo arregla? |
| `kael_path_icefall_1.wav` | path_icefall_1 | The water stopped halfway down. | Subtítulo: El agua se quedó quieta a medio caer. |
| `kael_path_icefall_3.wav` | path_icefall_3 | Lira would say it is thinking. | Subtítulo: Lira diría que está pensando. |
| `kael_path_high_1.wav` | path_high_1 | If she hunted messengers, there would be something. A bag. A boot. | Subtítulo: Si cazara mensajeros, quedaría algo. Una bolsa. Una bota. |
| `kael_path_high_3.wav` | path_high_3 | …Quiet, now. | Subtítulo: …Ahora, silencio. |
| `kael_path_canal_1.wav` | path_canal_1 | Buckets, bricks, rope. I haven't seen a single weapon. | Subtítulo: Cubos, ladrillos, cuerda. No he visto ni un arma. |
| `kael_path_canal_3.wav` | path_canal_3 | Hush. | Subtítulo: Anda, calla. |
| `kael_path_wells_1.wav` | path_wells_1 | Clean water, on every sign. | Subtítulo: Agua limpia, en todos los carteles. |
| `kael_path_wells_3.wav` | path_wells_3 | Nothing. That is what's strange. | Subtítulo: Nada. Eso es lo raro. |
| `kael_path_dam_1.wav` | path_dam_1 | He said it was a weapon. | Subtítulo: Me dijo que era un arma. |
| `kael_path_dam_3.wav` | path_dam_3 | I see a dam. With people living under it. | Subtítulo: Veo una presa. Con gente viviendo debajo. |
| `kael_path_carts_1.wav` | path_carts_1 | Cart tracks. All of them going in. | Subtítulo: Huellas de carros. Todas de ida. |
| `kael_path_carts_3.wav` | path_carts_3 | There aren't any. | Subtítulo: No hay. |
| `kael_scene_prologue_sister.wav` | prologue_sister | My sister, my lord. She has a fever. | Subtítulo: A mi hermana, mi señor. Tiene fiebre. |
| `kael_scene_prologue_street.wav` | prologue_street | On the street of the old well. | Subtítulo: En la calle del pozo viejo. |
| `kael_scene_prologue_thanks.wav` | prologue_thanks | Thank you, my lord. | Subtítulo: Gracias, mi señor. |
| `kael_scene_prologue_sent.wav` | prologue_sent | Did they throw you out? | Subtítulo: ¿Os echaron? |
| `kael_bram_1.wav` | bram_1 | Open that door. | Subtítulo: Abre esa puerta. |
| `kael_bram_2.wav` | bram_2 | You have them locked in. | Subtítulo: Los tienes encerrados. |
| `kael_bram_3.wav` | bram_3 | Give me the key. | Subtítulo: Dame la llave. |
| `kael_after_bram.wav` | after_bram | It is over. No one is locking you in now. | Subtítulo: Ya está. Ya no os encierra nadie. |
| `kael_after_ilse.wav` | after_ilse | Come on, Frank. | Subtítulo: Vamos, Frank. |
| `kael_after_orme.wav` | after_orme | One left. | Subtítulo: Queda uno. |
| `kael_road_1.wav` | road_1 | One left, my lord. | Subtítulo: Queda uno, mi señor. |
| `kael_road_2.wav` | road_2 | ...I do not know. | Subtítulo: …No lo sé. |
| `kael_road_3.wav` | road_3 | What are they carrying? | Subtítulo: ¿Qué llevan? |
| `kael_road_4.wav` | road_4 | You offered Orme gold. | Subtítulo: A Orme le ofrecisteis oro. |
| `kael_soup_1.wav` | soup_1 | No. | Subtítulo: No. |
| `kael_soup_2.wav` | soup_2 | My sister. | Subtítulo: Mi hermana. |
| `kael_path_ribbon_2.wav` | path_ribbon_2 | I saw it. | Subtítulo: Ya la he visto. |
| `kael_camp_10_b.wav` | camp_10_k2 | We have to go. | Subtítulo: Hay que ir. |
| `kael_fan_child_3.wav` | fan_child_3 | ...I still do not know. | Subtítulo: …Todavía no lo sé. |
| `kael_fan_child_after_3.wav` | fan_child_after_3 | Another day, he says. | Subtítulo: Otro día, dice. |
| `kael_fan_river_queue_1_3.wav` | fan_river_queue_1_3 | You said you do not take baths. | Subtítulo: Dijiste que no te bañabas. |
| `kael_fan_shelter_girl_2.wav` | fan_shelter_girl_2 | Frank. | Subtítulo: Frank. |
| `kael_path_rope_1.wav` | path_rope_1 | You still have the rope on your ankle. Shall I cut it? | Subtítulo: Aún llevas la cuerda en el tobillo. ¿Te la corto? |
| `kael_path_rope_3.wav` | path_rope_3 | It is a piece of rope. | Subtítulo: Es un trozo de cuerda. |
| `kael_path_rope_alone_1.wav` | path_rope_alone_1 | You still have the rope on your ankle. | Subtítulo: Aún llevas la cuerda en el tobillo. |
| `kael_path_rope_alone_3.wav` | path_rope_alone_3 | ...I should have stopped. | Subtítulo: …Tenía que haberme parado. |
| `kael_path_leaf_1.wav` | path_leaf_1 | You have a leaf in your hair. | Subtítulo: Tienes una hoja en el pelo. |
| `kael_path_leaf_3.wav` | path_leaf_3 | ...It suits you. | Subtítulo: …Te queda bien. |
| `kael_path_weight_2.wav` | path_weight_2 | Less than you. | Subtítulo: Menos que tú. |
| `kael_path_weight_4.wav` | path_weight_4 | ...Yes. | Subtítulo: …Sí. |

## Lira (`lira`)

*Voz:* Lira, la hermana de Kael, de niña (solo en el recuerdo del prólogo). Voz clara y dulce. Kokoro: `bf_emma`, más aguda.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `lira_memory_stay.wav` | memory_stay | Don't come in. If you come in, you take it with you. | Subtítulo: No entres. Si entras, te la llevas tú. |
| `lira_memory_worn.wav` | memory_worn | It's always orders. ...Are you wearing it? | Subtítulo: Siempre son órdenes. …¿La llevas puesta? |
| `lira_memory_then.wav` | memory_then | Then you'll come back. | Subtítulo: Entonces vuelves. |
| `lira_memory_promise.wav` | memory_promise | So you come back. Promise me. | Subtítulo: Para que vuelvas. Prométemelo. |

## Varga (`varga`)

*Voz:* La Capitana Varga: mujer de unos 40 años, duelista y soldado veterana. Voz firme y cortante, cansada de la guerra; nunca grita salvo en los ataques peligrosos. Kokoro: `bf_isabella`, algo más grave.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `varga_spot_1.wav` | spot | So the Regent finally sent his hound. Draw, then. | Subtítulo: Así que el Regente por fin envió a su perro. Desenvaina, entonces. |
| `varga_spot_2.wav` | spot | You're far from the capital, soldier. You should have stayed there. | Subtítulo: Estás lejos de la capital, soldado. Deberías haberte quedado allí. |
| `varga_attack_1.wav` | attack | Hah! | short sharp exhale, adult woman, swift sword strike |
| `varga_attack_2.wav` | attack | Hup! | quick clipped grunt, adult woman, fencing lunge |
| `varga_attack_3.wav` | attack | Hyah! | light fierce cry, adult woman, fast slash |
| `varga_danger_1.wav` | danger | Haaah! | fierce battle shout, adult woman, before a powerful lunge |
| `varga_hurt_1.wav` | hurt | Ugh! | pained grunt, adult woman, struck by a blade |
| `varga_hurt_2.wav` | hurt | Ah! | sharp gasp of pain, adult woman |
| `varga_broken_1.wav` | broken | Hah... hah... | out of breath, adult woman losing her balance |
| `varga_intro_1.wav` | intro_1 | Stop there. Nobody crosses this pass. Not with a seal, not with grain, not with tears. | Subtítulo: Alto ahí. Este paso no lo cruza nadie. Ni con sello, ni con grano, ni con lágrimas. |
| `varga_intro_1b.wav` | intro_1b | I have burned many things this winter. I do not regret a single one. | Subtítulo: He quemado muchas cosas este invierno. No me arrepiento de ninguna. |
| `varga_intro_2b.wav` | intro_2b | Then you know what it is to stand on the wrong side of a door. This one stays shut. | Subtítulo: Entonces sabes lo que es quedarse al otro lado de una puerta. Esta sigue cerrada. |
| `varga_intro_name.wav` | intro_name | What was her name? | Subtítulo: ¿Cómo se llamaba? |
| `varga_intro_name_2.wav` | intro_name_2 | Lira. ...I will not forget it. I am good with names. | Subtítulo: Lira. …No se me va a olvidar. Se me dan bien los nombres. |
| `varga_intro_2.wav` | intro_2 | Such a hurry, those wagons. Have you never wondered why? | Subtítulo: Qué prisa tienen esos carros. ¿Nunca te has preguntado por qué? |
| `varga_intro_3.wav` | intro_3 | And I have mine. I gave them to myself. Draw. | Subtítulo: Y yo las mías. Me las di yo sola. Desenvaina. |
| `varga_phase_1.wav` | phase | Not yet. Look at the smoke, soldier. Ask yourself what we are burning. | Subtítulo: Todavía no. Mira el humo, soldado. Pregúntate qué estamos quemando. |
| `varga_death_1.wav` | death | He told you we burned villages? Look at the smoke... look at what we burn. | Subtítulo: ¿Te dijo que quemábamos aldeas? Mira el humo… mira qué quemamos. |
| `varga_victory_1.wav` | victory | Stay down. You don't know what you're doing. | Subtítulo: No te levantes. No sabes lo que haces. |
| `varga_victory_2.wav` | victory | Go home. Tell him the Pass is closed. | Subtítulo: Vuelve a casa. Dile que el Paso está cerrado. |
| `varga_mercy_1.wav` | mercy | Stop. I am asking you, and I never ask. | Subtítulo: Para. Te lo estoy pidiendo, y yo no pido nada. |
| `varga_mercy_2.wav` | mercy | You are shaking, soldier. Go home. | Subtítulo: Estás temblando, soldado. Vete a casa. |
| `varga_heal_seen_1.wav` | heal_seen | Go on, bandage it. I respect a wound. | Subtítulo: Véndate, anda. Yo respeto a los heridos. |
| `varga_heal_seen_2.wav` | heal_seen | Tighter. Trust me, I know bandages. | Subtítulo: Más apretada. Hazme caso, de vendas sé. |
| `varga_parried_1.wav` | parried | They taught you well. A pity about the teacher. | Subtítulo: Te enseñaron bien. Lástima de maestro. |
| `varga_parried_2.wav` | parried | A good guard. Use it for someone. | Subtítulo: Buena guardia. Úsala para alguien. |
| `varga_far_1.wav` | far | Doubting? Good. That is how looking begins. | Subtítulo: ¿Dudas? Bien. Así se empieza a mirar. |
| `varga_far_2.wav` | far | The road back is behind you. Nobody is closing it. | Subtítulo: El camino de vuelta está detrás de ti. Ese nadie te lo cierra. |
| `varga_half_1.wav` | half | You haven't even asked how many are behind me. | Subtítulo: Ni siquiera has preguntado cuántos hay detrás de mí. |

## Bram (`bram`)

*Voz:* Bram, el Carcelero: hombre enorme de unos 50 años, bueno y agotado. Voz muy grave, lenta y cansada; no amenaza, avisa. Kokoro: `am_onyx`, más lenta y mucho más grave, con algo de aspereza.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `bram_spot_1.wav` | spot | Closed. This door stays closed. Go back. | Subtítulo: Cerrado. Esta puerta no se abre. Vuélvete. |
| `bram_spot_2.wav` | spot | Not one more step. They are sleeping. | Subtítulo: Ni un paso más. Están durmiendo. |
| `bram_attack_1.wav` | attack | Urgh! | deep heavy grunt, huge man, slow massive swing |
| `bram_attack_2.wav` | attack | Huh! | low strained effort, huge man, lifting a great weight |
| `bram_danger_1.wav` | danger | Rraaah! | deep roaring shout, huge man, swinging a heavy chain |
| `bram_hurt_1.wav` | hurt | Unh. | low pained grunt, huge man, barely flinching |
| `bram_broken_1.wav` | broken | Hah... hahh... | heavy exhausted breathing, huge man falling to one knee |
| `bram_phase_1.wav` | phase | I brought them here. One by one. You are not taking them from me. | Subtítulo: Los traje yo. Uno a uno. Y tú no te los vas a llevar. |
| `bram_death_1.wav` | death | The key... don't let them out. You don't know what you're doing. | Subtítulo: La llave… no los dejes salir. No sabes lo que haces. |
| `bram_victory_1.wav` | victory | Sleep. Better you than all of them. | Subtítulo: Duerme. Mejor tú que todos ellos. |
| `bram_mercy_1.wav` | mercy | Stay on the floor. Please. | Subtítulo: Quédate en el suelo. Por favor. |
| `bram_mercy_2.wav` | mercy | I do not want to carry you as well. | Subtítulo: No quiero tener que cargarte a ti también. |
| `bram_heal_seen_1.wav` | heal_seen | Yes, patch it up. That's good. | Subtítulo: Cúrate, sí. Eso está bien. |
| `bram_heal_seen_2.wav` | heal_seen | I have bandages too. Inside. They are not for this. | Subtítulo: Yo también tengo vendas. Dentro. No son para esto. |
| `bram_parried_1.wav` | parried | You hold on. So do they. | Subtítulo: Aguantas. Ellos también aguantan. |
| `bram_parried_2.wav` | parried | Quieter! You'll wake them! | Subtítulo: ¡Más bajo! ¡Que los despiertas! |
| `bram_far_1.wav` | far | Stay there. There is fine. | Subtítulo: Quédate ahí. Ahí estás bien. |
| `bram_far_2.wav` | far | Leave now and I won't tell anyone you came. | Subtítulo: Si te vas ahora, no le digo a nadie que viniste. |
| `bram_half_1.wav` | half | One more song and they'll be asleep. Go before it ends. | Subtítulo: Una canción más y se duermen. Vete antes de que acabe. |
| `bram_intro_1.wav` | intro_1 | Shh. They have only just fallen asleep. | Subtítulo: Chsss. Se acaban de dormir. |
| `bram_intro_2.wav` | intro_2 | And where would they go? With you? | Subtítulo: ¿Y adónde van a ir? ¿Contigo? |
| `bram_intro_3.wav` | intro_3 | Nobody leaves. I sleep against the door. If they scratch, I hear them. | Subtítulo: De aquí no sale nadie. Duermo contra la puerta. Si arañan, los oigo. |
| `bram_intro_4.wav` | intro_4 | Go home, lad. Don’t make me make noise. | Subtítulo: Vete a casa, muchacho. No me hagas hacer ruido. |

## Ilse (`ilse`)

*Voz:* Ilse, la Cazadora: mujer de unos 45 años que vive sola en la montaña. Voz baja y seca, sin prisa; casi nunca la levanta. Kokoro: `bf_alice`, algo más grave y lenta.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `ilse_spot_1.wav` | spot | Slowly, soldier. I heard you two bridges ago. | Subtítulo: Despacio, soldado. Te oigo desde hace dos puentes. |
| `ilse_spot_2.wav` | spot | You again. The mountain is patient. So am I. | Subtítulo: Otra vez tú. La montaña tiene paciencia. Yo también. |
| `ilse_attack_1.wav` | attack | Hup! | short sharp breath through the teeth, adult woman, releasing a bowstring |
| `ilse_attack_2.wav` | attack | Hah! | quick dry exhale, adult woman, knife slash |
| `ilse_danger_1.wav` | danger | Haah! | tense effort cry, adult woman, low sweeping kick |
| `ilse_hurt_1.wav` | hurt | Unh! | short stifled grunt of pain, adult woman |
| `ilse_hurt_2.wav` | hurt | Ah! | sharp gasp of pain, adult woman |
| `ilse_broken_1.wav` | broken | Hah... hah... | out of breath, adult woman on one knee in the snow |
| `ilse_hide_1.wav` | hide | Go on. Look for me. | Subtítulo: Anda. Búscame. |
| `ilse_hide_2.wav` | hide | You make a lot of noise. | Subtítulo: Haces mucho ruido. |
| `ilse_hide_3.wav` | hide | That is how they all look. Straight ahead. | Subtítulo: Así miran todos. Al frente. |
| `ilse_intro_1.wav` | intro_1 | Four messengers came before you. None of them brought a sword. At least you do not pretend. | Subtítulo: Antes de ti vinieron cuatro mensajeros. Ninguno traía espada. Tú, al menos, no disimulas. |
| `ilse_intro_2.wav` | intro_2 | Down there. I sent them back with an empty bag. Did he not tell you? | Subtítulo: Abajo. Los devolví con la bolsa vacía. ¿No te lo contó? |
| `ilse_intro_3.wav` | intro_3 | I hunt whoever climbs up to steal. Nothing else has climbed up this winter. | Subtítulo: Cazo a los que suben a robar. Este invierno no ha subido otra cosa. |
| `ilse_intro_3b.wav` | intro_3b | Nineteen children sleep down there. I count them every night. This winter I haven't lost one. | Subtítulo: Ahí abajo duermen diecinueve niños. Los cuento todas las noches. Este invierno no me ha faltado ninguno. |
| `ilse_intro_3c.wav` | intro_3c | I know. That is why the path is closed. | Subtítulo: Lo sé. Por eso está cerrado el camino. |
| `ilse_intro_3d.wav` | intro_3d | None of them. But they climb up and bring me soup. It is always cold by the time it gets here. I have never told them. | Subtítulo: Ninguno. Pero me suben sopa. Siempre llega fría. Nunca se lo he dicho. |
| `ilse_intro_4.wav` | intro_4 | Did you see one grey cloth in that village? Just one? ...Then the road stays shut. | Subtítulo: ¿Viste una tela gris en ese pueblo? ¿Una sola? …Pues el camino sigue cerrado. |
| `ilse_phase_1.wav` | phase | Behind you there are others who also know the way now. You showed it to them. | Subtítulo: Detrás de ti hay otros que ahora también saben subir. Se lo enseñaste tú. |
| `ilse_listen_1.wav` | listen_1 | ...You are not finishing it. How strange. | Subtítulo: …No rematas. Qué raro. |
| `ilse_listen_2.wav` | listen_2 | There are eleven villages up here. Not one sick. Nobody comes up, nobody goes down. That was all my war. | Subtítulo: Aquí arriba hay once aldeas. Ni un enfermo. Nadie sube, nadie baja. Esa era toda mi guerra. |
| `ilse_listen_3.wav` | listen_3 | When you go through, close it behind you. I do not need you to believe me. Just close it. | Subtítulo: Cuando pases, cierra detrás de ti. No hace falta que me creas. Solo cierra. |
| `ilse_death_1.wav` | death | The road... do not leave it open... | Subtítulo: El camino… no lo dejes abierto… |
| `ilse_death_heard_1.wav` | death_heard | Good. At least... someone heard it. | Subtítulo: Bien. Al menos… alguien lo oyó. |
| `ilse_victory_1.wav` | victory | Go down. I do not chase anyone who goes down. | Subtítulo: Baja. Yo no persigo a nadie que baje. |
| `ilse_victory_2.wav` | victory | One less. Tomorrow there will be another. | Subtítulo: Uno menos. Mañana subirá otro. |
| `ilse_mercy_1.wav` | mercy | Sit in the snow a while. I can wait. | Subtítulo: Siéntate un rato en la nieve. Yo espero. |
| `ilse_mercy_2.wav` | mercy | The path down is still open to you. | Subtítulo: El camino de bajada sigue abierto. Para ti. |
| `ilse_heal_seen_1.wav` | heal_seen | Snow dulls the pain. For a while. | Subtítulo: La nieve quita el dolor. Un rato. |
| `ilse_heal_seen_2.wav` | heal_seen | Make the most of it. You won't get another. | Subtítulo: Aprovecha. No te doy otra. |
| `ilse_parried_1.wav` | parried | Well parried. They don't teach that down there. | Subtítulo: Bien parado. Eso abajo no lo enseñan. |
| `ilse_parried_2.wav` | parried | You're learning to listen. Too late, but you are. | Subtítulo: Vas aprendiendo a escuchar. Tarde, pero vas. |
| `ilse_far_1.wav` | far | Far away is where I live, soldier. | Subtítulo: Lejos es donde yo vivo, soldado. |
| `ilse_far_2.wav` | far | The further you step back, the better I see you. | Subtítulo: Cuanto más te apartas, mejor te veo. |
| `ilse_half_1.wav` | half | Nineteen, soldier. Down there are nineteen. | Subtítulo: Diecinueve, soldado. Ahí abajo hay diecinueve. |

## Orme (`orme`)

*Voz:* 

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `orme_spot_1.wav` | spot | Mind the wheels! ...And you, stay where you are. | Subtítulo: ¡Cuidado con las ruedas! …Y tú, quieto ahí. |
| `orme_spot_2.wav` | spot | Again? I have a city drinking. Be quick. | Subtítulo: ¿Otra vez? Tengo una ciudad bebiendo. Sé breve. |
| `orme_attack_1.wav` | attack | Huh! | strained effort, old man swinging a heavy mallet |
| `orme_attack_2.wav` | attack | Hah! | short breathless exhale, old man |
| `orme_danger_1.wav` | danger | Rraah! | hoarse shout of effort, old man bringing a mallet down |
| `orme_hurt_1.wav` | hurt | Ugh! | pained grunt, old man |
| `orme_hurt_2.wav` | hurt | Ah! | gasp of pain, old man |
| `orme_broken_1.wav` | broken | Hah... hah... | out of breath, old man leaning on a wheel |
| `orme_intro_1.wav` | intro_1 | I saw you coming along the dam. You were looking at the machine. Everyone looks at the machine. | Subtítulo: Te vi venir por la presa. Mirabas la máquina. Todos miran la máquina. |
| `orme_intro_2.wav` | intro_2 | It is aimed at the road. You came by the road. | Subtítulo: Apunta al camino. Tú has venido por el camino. |
| `orme_intro_3.wav` | intro_3 | Do you know what is under us? Eleven clean wells. It took me two winters to find them. | Subtítulo: ¿Sabes qué hay debajo de nosotros? Once pozos limpios. Tardé dos inviernos en encontrarlos. |
| `orme_intro_3b.wav` | intro_3b | First came the water. The machine came later, when I learned who wanted it. | Subtítulo: Primero fue el agua. La máquina vino después, cuando supe quién la quería. |
| `orme_intro_3c.wav` | intro_3c | Are you thirsty? Go on, drink. It is clean. I had the first cup, as always. | Subtítulo: ¿Tienes sed? Bebe, anda. Está limpia. El primer vaso me lo he bebido yo, como siempre. |
| `orme_intro_4.wav` | intro_4 | No. I already answered that once. | Subtítulo: No. Eso ya lo contesté una vez. |
| `orme_leg_1.wav` | leg | The leg! Prop it up, prop it up! | Subtítulo: ¡La pata! ¡Calzadla, calzadla! |
| `orme_phase_1.wav` | phase | Leave it! All of you, home! That is an order. The first one I ever gave you. | Subtítulo: ¡Dejadlo! ¡Todos a casa! Es una orden. La primera que os doy. |
| `orme_death_1.wav` | death | The water... someone has to look after the water. | Subtítulo: El agua… alguien tiene que cuidar el agua. |
| `orme_victory_1.wav` | victory | Clear the canal. And give him some water, if he wakes. | Subtítulo: Despejad el canal. Y dadle agua, si despierta. |
| `orme_letter_back.wav` | letter_back | No. | Subtítulo: No. |
| `orme_mercy_1.wav` | mercy | Enough, lad! There are bandages in the workshop! | Subtítulo: ¡Basta, muchacho! ¡En el taller hay vendas! |
| `orme_mercy_2.wav` | mercy | I build things! Do not make me do this! | Subtítulo: ¡Yo construyo cosas! ¡No me hagas hacer esto! |
| `orme_heal_seen_1.wav` | heal_seen | That's it, that's it. With boiled water, eh? | Subtítulo: Eso, eso. Y con agua hervida, ¿eh? |
| `orme_heal_seen_2.wav` | heal_seen | Good bandage! Bad idea! | Subtítulo: ¡Buena venda! ¡Mala idea! |
| `orme_parried_1.wav` | parried | With arms like that you could have raised half a canal! | Subtítulo: ¡Con esos brazos me levantabas medio canal! |
| `orme_parried_2.wav` | parried | That was not in my calculations! | Subtítulo: ¡Eso no estaba en mis cálculos! |
| `orme_far_1.wav` | far | Thinking it over? I think everything over twice! | Subtítulo: ¿Te lo estás pensando? ¡Yo lo pienso todo dos veces! |
| `orme_far_2.wav` | far | The door is open, lad! The one out! | Subtítulo: ¡La puerta está abierta, muchacho! ¡La de salir! |
| `orme_half_1.wav` | half | Break it, and tomorrow these people drink mud! | Subtítulo: ¡Si la rompes, mañana esta gente bebe barro! |

## Obrero (`worker`)

*Voz:* 

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `worker_spot_1.wav` | spot | He is on the canal! Get off the canal! | Subtítulo: ¡Está en el canal! ¡Fuera del canal! |
| `worker_spot_2.wav` | spot | Go back. We are working. | Subtítulo: Vuélvete. Aquí se trabaja. |
| `worker_spot_3.wav` | spot | Leave the tools! No, take them! | Subtítulo: ¡Dejad las herramientas! ¡No, cogedlas! |
| `worker_attack_1.wav` | attack | Hup! | work-gang effort, adult man lifting a heavy mallet |
| `worker_danger_1.wav` | danger | Heeave! | long shout of effort, adult man swinging a mallet at the ground |
| `worker_hurt_1.wav` | hurt | Ugh! | pained grunt, adult man |
| `worker_broken_1.wav` | broken | Hah... agh... | out of breath, adult man |
| `worker_death_1.wav` | death | Aah... | last breath, adult man |
| `worker_victory_1.wav` | victory | Shut the gate again. Come on, the water. | Subtítulo: Cierra otra vez la compuerta. Venga, el agua. |
| `worker_talk_breakfast_1.wav` | talk_breakfast_1 | Did you have breakfast? | Subtítulo: ¿Has desayunado? |
| `worker_talk_breakfast_2.wav` | talk_breakfast_2 | Water. The boss tried it first. | Subtítulo: Agua. El jefe la probó primero. |
| `worker_talk_breakfast_3.wav` | talk_breakfast_3 | As always. | Subtítulo: Como siempre. |
| `worker_talk_breakfast_4.wav` | talk_breakfast_4 | One day it will do him harm. | Subtítulo: Un día le va a sentar mal. |
| `worker_talk_breakfast_5.wav` | talk_breakfast_5 | He knows. That is why he drinks before we do. | Subtítulo: Ya lo sabe. Por eso bebe antes que nosotros. |
| `worker_suspicious_1.wav` | suspicious | Is somebody there? This is a work yard! | Subtítulo: ¿Hay alguien? ¡Esto es una obra! |
| `worker_suspicious_2.wav` | suspicious | Who left that open? | Subtítulo: ¿Quién se ha dejado eso abierto? |
| `worker_calm_1.wav` | calm | Rats. Back to work. | Subtítulo: Ratas. A lo nuestro. |
| `worker_calm_2.wav` | calm | Nobody. Better so. | Subtítulo: Nadie. Mejor. |
| `worker_ally_down_1.wav` | ally_down | Somebody get him out of there! | Subtítulo: ¡Que alguien lo saque de ahí! |
| `worker_ally_down_2.wav` | ally_down | He only knew about beams! | Subtítulo: ¡Él solo entendía de vigas! |

## Dov (`dov`)

*Voz:* El sargento Dov: hombre de unos 50 años, veterano y amigo de Kael. Voz cálida y cansada, con humor. Kokoro: `am_michael`, algo más lenta.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `dov_prologue_what.wav` | prologue_what | The Regent himself. What did he want? | Subtítulo: El Regente en persona. ¿Qué quería? |
| `dov_prologue_sword.wav` | prologue_sword | Good sword. Hardly weighs a thing, does it? | Subtítulo: Buena espada. Casi ni pesa, ¿no? |
| `dov_prologue_fire.wav` | prologue_fire | I go back up to the mountain tomorrow. If you ever come by, there's a fire. | Subtítulo: Yo mañana vuelvo a la montaña. Si algún día subes, hay fuego. |
| `dov_scene_1.wav` | scene_1 | You took less than I did to get up here. Sit down, man. The fire is free. | Subtítulo: Tardaste menos que yo en subir. Siéntate, hombre. El fuego es gratis. |
| `dov_scene_1b.wav` | scene_1b | Remember our first watch? It was snowing. You gave me your gloves. | Subtítulo: ¿Te acuerdas de la primera guardia? Nevaba. Me diste tus guantes. |
| `dov_scene_1c.wav` | scene_1c | ...I'm wearing them. | Subtítulo: …Los llevo puestos. |
| `dov_scene_2.wav` | scene_2 | The same as always. Ilse, up there, past the second bridge. After that, the river. | Subtítulo: La de siempre. Ilse, arriba, pasado el segundo puente. Después, el río. |
| `dov_scene_3.wav` | scene_3 | Kael... have you noticed? Nobody coughs in this village. | Subtítulo: Kael… ¿te has fijado? En este pueblo no tose nadie. |
| `dov_scene_4.wav` | scene_4 | Yes. They must be. | Subtítulo: Sí. Será eso. |
| `dov_scene_5.wav` | scene_5 | We were told they poisoned the wells. I have been on this road for a year. Have you ever seen one of them poison a well? | Subtítulo: Nos dijeron que envenenaban los pozos. Llevo un año en este camino. ¿Tú has visto a alguno envenenar un pozo? |
| `dov_truth_1.wav` | truth | ...Neither have I. Go on. I will stay a while, watching the fire. | Subtítulo: …Yo tampoco. Anda, ve. Yo me quedo un rato mirando el fuego. |
| `dov_orders_1.wav` | orders | That is what I tell myself. Every night. | Subtítulo: Eso mismo me digo yo. Todas las noches. |
| `dov_wait_1.wav` | wait | Past the second bridge. And do not run on the planks. | Subtítulo: Pasado el segundo puente. Y no corras por las tablas. |
| `dov_after_1.wav` | after | People are coming up, Kael. People with carts. Is that an order too? | Subtítulo: Está subiendo gente, Kael. Gente con carros. ¿Eso también es una orden? |
| `dov_after_truth_1.wav` | after_truth | You sat right there and told me the truth. So I am going down to see what is in those wagons. | Subtítulo: Tú te sentaste ahí y me dijiste la verdad. Así que yo voy a bajar a ver qué llevan esos carros. |
| `dov_after_orders_1.wav` | after_orders | We follow orders, you said. Well. There they come, up the road. | Subtítulo: Cumplimos órdenes, dijiste. Pues mira. Ahí suben. |
| `dov_river_1.wav` | river_1 | I looked inside the wagons. Paper, Kael. Paper and ink. Not one bandage. | Subtítulo: Miré dentro de los carros. Papel, Kael. Papel y tinta. Ni una venda. |
| `dov_front_orders.wav` | front_orders | The Regent is coming behind, with every wagon he has. I only walk beside them. Those are the orders, aren't they? | Subtítulo: El Regente viene detrás, con todos sus carros. Yo solo camino al lado. Son las órdenes, ¿no? |
| `dov_aren_side.wav` | aren_side | I have seen them, Kael. They get well. Nobody ever told us they got well. | Subtítulo: Los he visto, Kael. Se curan. Nadie nos dijo nunca que se curaban. |
| `dov_aren_leave.wav` | aren_leave | I am not going to watch this. | Subtítulo: Yo no voy a mirar esto. |

## Aren (`aren`)

*Voz:* 

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `aren_intro_1.wav` | intro_1 | Sit, if you like. I have been waiting for you all day. All winter, really. | Subtítulo: Siéntate, si quieres. Llevo todo el día esperándote. Todo el invierno, en realidad. |
| `aren_intro_2.wav` | intro_2 | I have none. Here we use the cloth for bandages. | Subtítulo: No tengo. Aquí la tela la usamos para vendas. |
| `aren_intro_3.wav` | intro_3 | Bram kept a door. Varga burned blankets. Ilse counted children. Orme tasted the water. I asked them to. All four. | Subtítulo: Bram guardaba una puerta. Varga quemaba mantas. Ilse contaba niños. Orme probaba el agua. Se lo pedí yo. A los cuatro. |
| `aren_intro_4.wav` | intro_4 | Is that what he told you? And when did I close them, Kael? What day? | Subtítulo: ¿Eso te dijo él? ¿Y cuándo los cerré, Kael? ¿Qué día? |
| `aren_intro_5.wav` | intro_5 | There are forty-three people behind that wall. A month ago, none of them could stand. Listen to them a moment. | Subtítulo: Detrás de ese muro hay cuarenta y tres personas. Hace un mes no se tenía en pie ninguna. Escúchalas un momento. |
| `aren_intro_6.wav` | intro_6 | Go home. I will tell no one you came. It can be an order, if you still need one. | Subtítulo: Vete a casa. No le diré a nadie que viniste. Puede ser una orden, si todavía necesitas una. |
| `aren_raise.wav` | raise | Then quietly, please. There are people asleep. | Subtítulo: Entonces, sin hacer ruido. Hay gente durmiendo. |
| `aren_lower.wav` | lower | I know. So am I. Come, get up. There is a great deal to do. | Subtítulo: Lo sé. Yo también. Anda, levántate. Hay mucho que hacer. |
| `aren_again.wav` | again | You again. You can still go home, Kael. | Subtítulo: Otra vez tú. Todavía puedes irte a casa, Kael. |
| `aren_phase_2.wav` | phase_2 | Good. Now, the way I taught them. | Subtítulo: Bien. Ahora, como se lo enseñé a ellos. |
| `aren_phase_3.wav` | phase_3 | The shield was for them. This is for you. | Subtítulo: El escudo era para ellos. Esto es para ti. |
| `aren_like_varga.wav` | like_varga | This one was Varga's. | Subtítulo: Esta era de Varga. |
| `aren_like_bram.wav` | like_bram | This one, Bram's. | Subtítulo: Esta, de Bram. |
| `aren_like_ilse.wav` | like_ilse | And this one, Ilse's. | Subtítulo: Y esta, de Ilse. |
| `aren_death.wav` | death | He gave you the sword. I would have given you the truth. | Subtítulo: Él te dio la espada. Yo te habría dado la verdad. |
| `aren_attack_1.wav` | attack | Hah! | short controlled exhale, older man swinging a sword |
| `aren_attack_2.wav` | attack | Hup! | low grunt of effort, older man |
| `aren_danger_1.wav` | danger | Haaah! | firm shout of effort, older man, before a strong attack |
| `aren_hurt_1.wav` | hurt | Ugh. | restrained grunt of pain, older man |
| `aren_hurt_2.wav` | hurt | Unh! | pained grunt through closed teeth, older man |
| `aren_broken_1.wav` | broken | Hah... hah... | out of breath, older man on one knee |
| `aren_victory_1.wav` | victory | Breathe. You can still go home. | Subtítulo: Respira. Todavía puedes irte a casa. |
| `aren_heal_seen_1.wav` | heal_seen | Take your time. Nobody else is in a hurry here. | Subtítulo: Tómate tu tiempo. Aquí nadie más tiene prisa. |
| `aren_heal_seen_2.wav` | heal_seen | My first bandage was worse than that one. | Subtítulo: Mi primera venda fue peor que esa. |
| `aren_parried_1.wav` | parried | Good. You look before you move. | Subtítulo: Bien. Miras antes de moverte. |
| `aren_parried_2.wav` | parried | Someone taught you patience. It wasn't him. | Subtítulo: Alguien te enseñó a tener paciencia. Él no fue. |
| `aren_far_1.wav` | far | At my age one doesn't chase. One waits. | Subtítulo: A mi edad no se corre detrás de nadie. Se espera. |
| `aren_far_2.wav` | far | Breathe. In there they are learning to, as well. | Subtítulo: Respira. Ahí dentro también están aprendiendo. |
| `aren_half_1.wav` | half | Do you hear? They've woken. They want to know who it is. | Subtítulo: ¿Oyes? Se han despertado. Preguntan quién es. |
| `aren_soup.wav` | soup | They gave you soup. Good. Then you already know what I am guarding. | Subtítulo: Te han dado sopa. Bien. Entonces ya sabes lo que guardo. |
| `aren_clean.wav` | clean | You did not touch a single one of mine. You see? You do know how. | Subtítulo: No has tocado a ninguno de los míos. ¿Lo ves? Sabes hacerlo. |
| `aren_fought.wav` | fought | The ones you left on the road had names. I will tell you them, if you like. They are few. | Subtítulo: Los que has dejado en el camino tenían nombre. Te los digo, si quieres. Son pocos. |
| `aren_peel.wav` | peel | Here. Thin peel. Do not take half the potato with it. | Subtítulo: Toma. La piel, fina. No te lleves media patata. |

## Hombre de Aren (`guard`)

*Voz:* 

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `guard_warn_1.wav` | warn | Halt. Lower your sword and you may pass. | Subtítulo: Alto. Baja la espada y podrás pasar. |
| `guard_warn_2.wav` | warn | That is far enough. The General will talk, if you put that away. | Subtítulo: Hasta ahí. El general quiere hablar contigo, si guardas eso. |
| `guard_truce_1.wav` | truce | Slowly. The General is waiting for you. | Subtítulo: Despacio. El general te está esperando. |
| `guard_truce_2.wav` | truce | Let him through. Aren's orders. | Subtítulo: Dejadlo pasar. Lo ha dicho Aren. |
| `guard_spot_1.wav` | spot | He has drawn! Hold the line! | Subtítulo: ¡Ha desenvainado! ¡Aguantad! |
| `guard_spot_2.wav` | spot | Not one step more. | Subtítulo: Ni un paso más. |
| `guard_spot_3.wav` | spot | Shields. Slowly, as we practised. | Subtítulo: Escudos. Despacio, como lo ensayamos. |
| `guard_attack_1.wav` | attack | Hah! | short disciplined exhale, soldier striking |
| `guard_attack_2.wav` | attack | Hup! | short grunt, soldier behind a shield |
| `guard_danger_1.wav` | danger | Hoooh! | deep shout of effort, soldier before a strong attack |
| `guard_hurt_1.wav` | hurt | Ugh! | pained grunt, soldier |
| `guard_hurt_2.wav` | hurt | Agh! | short cry of pain, soldier |
| `guard_broken_1.wav` | broken | Hah... agh... | out of breath, soldier losing balance |
| `guard_death_1.wav` | death | The tents... do not go near the tents. | Subtítulo: Las tiendas… no te acerques a las tiendas. |
| `guard_victory_1.wav` | victory | Back to your posts. And someone bring a blanket. | Subtítulo: A vuestros puestos. Y que alguien traiga una manta. |
| `guard_talk_allowed_1.wav` | talk_allowed_1 | The general says that if he comes, we let him through. | Subtítulo: Dice el general que, si viene, lo dejemos pasar. |
| `guard_talk_allowed_2.wav` | talk_allowed_2 | The one who beat Varga? | Subtítulo: ¿Al que pudo con Varga? |
| `guard_talk_allowed_3.wav` | talk_allowed_3 | The one who beat Varga. | Subtítulo: Al que pudo con Varga. |
| `guard_talk_allowed_4.wav` | talk_allowed_4 | ...And you can do that? | Subtítulo: …¿Y tú vas a poder? |
| `guard_talk_allowed_5.wav` | talk_allowed_5 | I do not know. That is why my sword is put away. | Subtítulo: No lo sé. Por eso tengo la espada guardada. |
| `guard_talk_soup_1.wav` | talk_soup_1 | How many today? | Subtítulo: ¿Cuántos hoy? |
| `guard_talk_soup_2.wav` | talk_soup_2 | Forty-three. The girl asked for more soup. | Subtítulo: Cuarenta y tres. La niña ha pedido más sopa. |
| `guard_talk_soup_3.wav` | talk_soup_3 | More? Then forty-two and a half. | Subtítulo: ¿Más? Entonces cuarenta y dos y medio. |
| `guard_talk_soup_4.wav` | talk_soup_4 | ...That is the first joke you have made since the bridge. | Subtítulo: …Es la primera broma que haces desde lo del puente. |
| `guard_talk_soup_5.wav` | talk_soup_5 | It is the first good number since the bridge. | Subtítulo: Es el primer número bueno desde lo del puente. |
| `guard_suspicious_1.wav` | suspicious | You there. Come out slowly. | Subtítulo: Tú. Sal despacio. |
| `guard_suspicious_2.wav` | suspicious | Easy, everyone. Look first. | Subtítulo: Tranquilos todos. Primero, mirar. |
| `guard_calm_1.wav` | calm | False alarm. Breathe. | Subtítulo: Falsa alarma. Respirad. |
| `guard_ally_down_1.wav` | ally_down | A stretcher! Bring a stretcher! | Subtítulo: ¡Una camilla! ¡Traed una camilla! |
| `guard_ally_down_2.wav` | ally_down | Do not leave him on the ground! | Subtítulo: ¡No lo dejéis en el suelo! |
| `guard_thanks_1.wav` | thanks | Thank you. Keep to the middle. It is muddy. | Subtítulo: Gracias. Siga por el centro. Hay barro. |
| `guard_last_down_1.wav` | last_down | There are people inside. At least... do not go in running. | Subtítulo: Dentro hay gente. Por lo menos… no entre corriendo. |
| `guard_horn_quits_1.wav` | horn_quits | All right! All right. I will not blow it again. | Subtítulo: ¡Vale! Vale. Ya no lo toco más. |

## El niño (`child`)

*Voz:* 

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `child_prologue_ask.wav` | prologue_ask | Tell me the one about the warrior. | Subtítulo: Cuéntame la del guerrero. |
| `child_prologue_true.wav` | prologue_true | And is it true? | Subtítulo: ¿Y es verdad? |
| `child_legend.wav` | legend | And the people in the fort? | Subtítulo: ¿Y la gente del fuerte? |
| `child_trial_grandfather.wav` | trial_grandfather | My grandfather had a sword. He dropped it one day, in the forest, and a man let him go. | Subtítulo: Mi abuelo tenía una espada. La soltó un día, en el bosque, y un hombre lo dejó marchar. |
| `child_trial_you.wav` | trial_you | He wanted to know if it was you. | Subtítulo: Quería saber si era usted. |
| `child_trial_again.wav` | trial_again | Tell it to me again. But the way it was. | Subtítulo: Cuéntemela otra vez. Pero como fue. |
| `child_prologue_brave.wav` | prologue_brave | Was he brave? | Subtítulo: ¿Era valiente? |
| `child_prologue_why.wav` | prologue_why | And why didn’t he open the door? | Subtítulo: ¿Y por qué no abrió la puerta? |
| `child_prologue_could.wav` | prologue_could | But he could have. | Subtítulo: Pero podía. |

## El muchacho (`boy`)

*Voz:* El muchacho que se rinde: quince o dieciséis años, muerto de miedo. Kokoro: `am_puck`, más aguda.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `boy_spot_1.wav` | spot | Stop! I... I have a knife! | Subtítulo: ¡Quieto! ¡Que… que tengo un cuchillo! |
| `boy_attack_1.wav` | attack | Hah! | nervous clumsy effort, teenage boy, knife slash |
| `boy_hurt_1.wav` | hurt | Ow! | frightened gasp of pain, teenage boy |
| `boy_surrender_1.wav` | surrender | No, no, wait! I give up! I only watch the bridge. My mother is down there. Please. | Subtítulo: ¡No, no, espera! ¡Me rindo! Yo solo vigilo el puente. Mi madre está ahí abajo. Por favor. |
| `boy_death_1.wav` | death | Ah... | short quiet breath out, teenage boy |
| `boy_home_1.wav` | home | I have not told anyone it was you. | Subtítulo: No le he dicho a nadie que eras tú. |
| `boy_home_after_1.wav` | home_after | She taught me to look where I step. Only that. She never let me set one. | Subtítulo: Ella me enseñó a mirar dónde piso. Solo eso. Nunca me dejó armar un cepo. |
| `boy_fan_boy_home_1.wav` | fan_boy_home_1 | Can I hold him a moment? ...He weighs less than a bucket. | Subtítulo: ¿Me lo dejas un momento? …Pesa menos que un cubo. |
| `boy_fan_boy_home_3.wav` | fan_boy_home_3 | Come back any time. You too. | Subtítulo: Vuelve cuando quieras. Tú también. |

## Frank (`frank`)

*Voz:* Frank, el tití: no habla, chilla. Chillidos sintetizados (tools/gen_frank.py, sin Kokoro): agudos, rápidos y tiernos. El subtítulo es lo que Kael entiende.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `frank_trapped_1.wav` | trapped | (chillido: call) | «¡Eh! ¡Tú, el de la espada! ¡Aquí arriba!» |
| `frank_trapped_2.wav` | trapped | (chillido: call) | «¡Sácame de aquí, por favor!» |
| `frank_trapped_3.wav` | trapped | (chillido: chatter) | «No muerdo. Casi nunca.» |
| `frank_meet_1.wav` | meet_1 | (chillido: happy) | «¡Por fin! Dos días aquí colgado.» |
| `frank_meet_2.wav` | meet_2 | (chillido: sad) | «Los míos no me quieren. Por los rulos.» |
| `frank_meet_3.wav` | meet_3 | (chillido: chatter) | «Me quedo contigo. Alguien tiene que cuidarte.» |
| `frank_offended_1.wav` | offended | (chillido: indignant) | «¡Ni las gracias! Ya me solté yo solo, ¿eh?» |
| `frank_offended_2.wav` | offended_2 | (chillido: chatter) | «Bueno. Te sigo igual. Alguien tiene que cuidarte.» |
| `frank_heal_danger_1.wav` | heal_danger | (chillido: indignant) | «¿Ahora? ¿En serio?» |
| `frank_heal_danger_2.wav` | heal_danger | (chillido: alarm_talk) | «¡Que te está mirando!» |
| `frank_heal_danger_3.wav` | heal_danger | (chillido: chatter) | «Vendarse delante de él… Valiente. O tonto.» |
| `frank_heal_1.wav` | heal | (chillido: chatter) | «Aprieta fuerte. Así.» |
| `frank_heal_2.wav` | heal | (chillido: twitter) | «Ya está. Como nuevo. Casi.» |
| `frank_heal_3.wav` | heal | (chillido: whisper) | «No mires. Mírame a mí. Eso.» |
| `frank_heal_4.wav` | heal | (chillido: chatter) | «Sopla. Con las pupas se sopla.» |
| `frank_bandages_out_1.wav` | bandages_out | (chillido: chatter) | «No quedan vendas. En un campamento te dan más.» |
| `frank_death_first_1.wav` | death_first | (chillido: chatter) | «Bueno. Otra vez. Yo no he visto nada.» |
| `frank_death_first_2.wav` | death_first | (chillido: twitter) | «Te guardé el sitio en el hombro.» |
| `frank_death_first_3.wav` | death_first | (chillido: chatter) | «Eso dolió de mirar. Vamos otra vez.» |
| `frank_death_first_4.wav` | death_first | (chillido: sad) | «No me hagas eso. …Venga. Vamos.» |
| `frank_death_again_1.wav` | death_again | (chillido: chatter) | «Respira. Míralo antes de pegarle.» |
| `frank_death_again_2.wav` | death_again | (chillido: happy) | «Cada vez aguantas más. Lo estoy contando.» |
| `frank_death_again_3.wav` | death_again | (chillido: chatter) | «No pasa nada por perder. Yo pierdo siempre a todo y mírame.» |
| `frank_death_again_4.wav` | death_again | (chillido: happy) | «Otra vez. Yo te sujeto la bufanda.» |
| `frank_hint_soldier_1.wav` | hint_soldier | (chillido: chatter) | «Para el golpe justo cuando llega. Se cansan antes que tú.» |
| `frank_hint_soldier_2.wav` | hint_soldier | (chillido: chatter) | «Cuando se tambalea, ¡ahí! No lo dejes respirar.» |
| `frank_hint_spear_1.wav` | hint_spear | (chillido: chatter) | «La lanza llega lejos. Pégate a él.» |
| `frank_hint_spear_2.wav` | hint_spear | (chillido: chatter) | «Si pincha en rojo, no te apartes: ve hacia la punta.» |
| `frank_hint_archer_1.wav` | hint_archer | (chillido: chatter) | «El del arco no sabe pelear de cerca. Corre hacia él.» |
| `frank_hint_bandit_1.wav` | hint_bandit | (chillido: chatter) | «Ese es rápido. Espera a que falle, y entonces, tú.» |
| `frank_hint_varga_1.wav` | hint_varga | (chillido: chatter) | «Cuando salta, apártate. Cuando cae, ¡pégale!» |
| `frank_hint_varga_2.wav` | hint_varga | (chillido: chatter) | «Sus cuchillos se paran con la espada. Como un golpe más.» |
| `frank_hint_varga_3.wav` | hint_varga | (chillido: chatter) | «Cuando gira y barre en rojo… ¡salta!» |
| `frank_hint_trapper_1.wav` | hint_trapper | (chillido: chatter) | «Ese deja los dientes de hierro donde vas a pisar. Hazlo pisar a él.» |
| `frank_hint_shield_1.wav` | hint_shield | (chillido: chatter) | «De frente es una puerta. A las puertas se les da una patada.» |
| `frank_hint_shield_2.wav` | hint_shield | (chillido: chatter) | «Detrás no tiene escudo. Lo he mirado bien.» |
| `frank_hint_ilse_1.wav` | hint_ilse | (chillido: chatter) | «Cuando se esconde, busca el brillo del arco. Y corre.» |
| `frank_hint_ilse_2.wav` | hint_ilse | (chillido: chatter) | «Las flechas también se paran con la espada. Una a una.» |
| `frank_hint_ilse_3.wav` | hint_ilse | (chillido: chatter) | «Mira al suelo. Ella siempre mira al suelo.» |
| `frank_hint_danger_1.wav` | hint_danger | (chillido: chatter) | «Rojo es que no se para. Si barre, salta; si pincha, ve hacia él.» |
| `frank_zone_mountain_1.wav` | zone_mountain | (chillido: sad) | «Frío. Frío. Frío. ¿Lo he dicho ya? Frío.» |
| `frank_zone_refuge_1.wav` | zone_refuge | (chillido: sad) | «Se esconden de ti, no de mí. Yo soy pequeño.» |
| `frank_zone_bridge_1.wav` | zone_bridge | (chillido: sad) | «No mires abajo. Ya miré yo por los dos.» |
| `frank_warn_trap_1.wav` | warn_trap | (chillido: alarm_talk) | «¡Eso muerde! ¡No lo pises!» |
| `frank_trap_held_1.wav` | trap_held | (chillido: indignant) | «¡Te dije que mordía!» |
| `frank_find_ilse_1.wav` | find_ilse | (chillido: chatter) | «¡Allí! ¡Allí brilla!» |
| `frank_find_ilse_2.wav` | find_ilse | (chillido: chatter) | «¡Detrás de esa roca!» |
| `frank_zone_village_1.wav` | zone_village | (chillido: twitter) | «Huele a pan… y a humo. Más a humo.» |
| `frank_zone_forest_1.wav` | zone_forest | (chillido: happy) | «¡Árboles! Por fin algo de mi tamaño. Bueno, más grande.» |
| `frank_zone_fortress_1.wav` | zone_fortress | (chillido: sad) | «Muros altos. No me gustan los muros altos.» |
| `frank_rest_first_1.wav` | rest_first | (chillido: happy) | «Fuego, comida y nadie persiguiéndonos. Me gusta.» |
| `frank_rest_1.wav` | rest | (chillido: twitter) | «Duerme. Yo vigilo. …Un rato.» |
| `frank_rest_2.wav` | rest | (chillido: chatter) | «¿Has comido algo hoy? Yo sí. Tu pan.» |
| `frank_rest_3.wav` | rest | (chillido: twitter) | «Hoy el cuento lo pongo yo: había una vez un plátano. Fin.» |
| `frank_rest_4.wav` | rest | (chillido: happy) | «Esta parte me gusta. La de no hacer nada contigo.» |
| `frank_rest_5.wav` | rest | (chillido: whisper) | «Échate para allá, que ocupas tu sitio y el mío.» |
| `frank_stagger_1.wav` | stagger | (chillido: alarm_talk) | «¡Respira, grandullón!» |
| `frank_stagger_2.wav` | stagger | (chillido: alarm_talk) | «¡Apártate, que viene otra!» |
| `frank_kill_4.wav` | kill | (chillido: chatter) | «Ya está. Ya pasó. Respira.» |
| `frank_kill_5.wav` | kill | (chillido: whisper) | «Te tiembla un poco la mano. No se lo digo a nadie.» |
| `frank_kill_6.wav` | kill | (chillido: twitter) | «Peleas como quien barre. Muy serio.» |
| `frank_kill_1.wav` | kill_2 | (chillido: sad) | «Ese también tenía a alguien esperándolo en casa…» |
| `frank_kill_2.wav` | kill_2 | (chillido: sad) | «¿Seguro que eran rebeldes?» |
| `frank_kill_3.wav` | kill_3 | (chillido: chatter) | «El Regente no se mancha las manos, ¿eh? Para eso estás tú.» |
| `frank_kill_7.wav` | kill_3 | (chillido: sad) | «Yo ya no quiero contar.» |
| `frank_clang_1.wav` | clang | (chillido: happy) | «¡Clin, clin, clin! Otra vez, que me gusta.» |
| `frank_clang_2.wav` | clang | (chillido: happy) | «¡Ni te ha rozado! ¡Ni a mí!» |
| `frank_pale_1.wav` | pale | (chillido: alarm_talk) | «¡Estás blanco! ¡Venda, venda!» |
| `frank_pale_2.wav` | pale | (chillido: alarm_talk) | «¡Grandullón! ¡Que no te aguanto yo solo!» |
| `frank_safe_1.wav` | safe | (chillido: sad) | «Creí que te caías. No me gusta creer eso.» |
| `frank_safe_2.wav` | safe | (chillido: twitter) | «Ya. Ya está. Te noto el corazón desde aquí.» |
| `frank_idle_long_1.wav` | idle_long | (chillido: chatter) | «¿Nos quedamos a vivir aquí?» |
| `frank_idle_long_2.wav` | idle_long | (chillido: chatter) | «Si no vas tú, voy yo. …No. Mejor tú.» |
| `frank_idle_long_3.wav` | idle_long | (chillido: twitter) | «Me aburro. Te voy a peinar.» |
| `frank_idle_long_4.wav` | idle_long | (chillido: twitter) | «Te he contado las canas. Una. Le he puesto nombre.» |
| `frank_idle_long_5.wav` | idle_long | (chillido: chatter) | «¿Sabes silbar? Yo tampoco. Podemos no saber juntos.» |
| `frank_idle_long_6.wav` | idle_long | (chillido: happy) | «Desde aquí arriba se está muy bien. Que lo sepas.» |
| `frank_idle_long_7.wav` | idle_long | (chillido: whisper) | «Si nos quedamos muy quietos, a lo mejor el mundo se arregla solo.» |
| `frank_warn_archer_1.wav` | warn_archer | (chillido: alarm_talk) | «¡El del arco! ¡Te apunta!» |
| `frank_warn_archer_2.wav` | warn_archer | (chillido: alarm_talk) | «¡Flecha! ¡Cúbrete!» |
| `frank_warn_behind_1.wav` | warn_behind | (chillido: alarm_talk) | «¡Detrás de ti!» |
| `frank_warn_behind_2.wav` | warn_behind | (chillido: alarm_talk) | «¡Por la espalda, grandullón!» |
| `frank_warn_suspicious_1.wav` | warn_suspicious | (chillido: whisper) | «Shh… Ese ha oído algo.» |
| `frank_warn_suspicious_2.wav` | warn_suspicious | (chillido: whisper) | «Quieto. Agáchate.» |
| `frank_find_item_1.wav` | find_item | (chillido: chatter) | «¡Eh! Ahí hay algo.» |
| `frank_find_item_2.wav` | find_item | (chillido: chatter) | «Mira allí. ¿Lo ves? Yo sí.» |
| `frank_found_item_1.wav` | found_item | (chillido: happy) | «¡La mitad es mía!» |
| `frank_found_item_2.wav` | found_item | (chillido: happy) | «¿Ves? Sin mí, ni lo encuentras.» |
| `frank_found_item_3.wav` | found_item | (chillido: chatter) | «¿Se come? …Pues vaya.» |
| `frank_poacher_note_1.wav` | poacher_note | (chillido: sad) | «…Esa jaula era para mí.» |
| `frank_gate_locked_1.wav` | gate_locked | (chillido: chatter) | «Cerrado por dentro… Déjame a mí.» |
| `frank_gate_go_1.wav` | gate_go | (chillido: chatter) | «Espera aquí. No toques nada.» |
| `frank_gate_done_1.wav` | gate_done | (chillido: happy) | «¡Pestillo fuera! De nada, ¿eh?» |
| `frank_throw_go_1.wav` | throw_go | (chillido: squeak) | little effort squeak, small monkey throwing something |
| `frank_throw_hit_1.wav` | throw_hit | (chillido: happy) | «¡En toda la cara!» |
| `frank_throw_hit_2.wav` | throw_hit | (chillido: happy) | «¡Ja! ¿Quieres otra?» |
| `frank_throw_distract_1.wav` | throw_distract | (chillido: whisper) | «Ya mira para otro lado. ¡Ahora!» |
| `frank_throw_distract_2.wav` | throw_distract | (chillido: whisper) | «Shh… Por detrás. Despacio.» |
| `frank_throw_boss_1.wav` | throw_boss | (chillido: indignant) | «Ni la ha despeinado.» |
| `frank_throw_wait_1.wav` | throw_wait | (chillido: chatter) | «Espera, que busco otra fruta.» |
| `frank_throw_wait_2.wav` | throw_wait | (chillido: chatter) | «Me la comí. Dame un momento.» |
| `frank_throw_nobody_1.wav` | throw_nobody | (chillido: chatter) | «¿A quién se la tiro? No veo a nadie.» |
| `frank_happy_1.wav` | happy | (chillido: happy) | little rising trill of a happy small monkey |
| `frank_happy_2.wav` | happy | (chillido: squeak) | short cheerful squeak |
| `frank_idle_1.wav` | idle | (chillido: twitter) | soft twittering to himself, small monkey |
| `frank_idle_2.wav` | idle | (chillido: squeak) | curious little squeak |
| `frank_scared_1.wav` | scared | (chillido: alarm) | sharp startled shriek of a small monkey |
| `frank_scared_2.wav` | scared | (chillido: squeak) | frightened squeak |
| `frank_zone_river_1.wav` | zone_river | (chillido: chatter) | «Agua. Mucha agua. Frank no nada. Que conste.» |
| `frank_hint_crossbow_1.wav` | hint_crossbow | (chillido: chatter) | «Tarda en cargar. Cuenta hasta tres y corre.» |
| `frank_hint_crossbow_2.wav` | hint_crossbow | (chillido: chatter) | «Ese virote no lo pares quieto. O lo desvías o te apartas.» |
| `frank_hint_sapper_1.wav` | hint_sapper | (chillido: chatter) | «Cuando la maza se queda clavada, es tu turno.» |
| `frank_hint_sapper_2.wav` | hint_sapper | (chillido: chatter) | «¡El suelo! ¡Salta cuando pegue al suelo!» |
| `frank_hint_orme_1.wav` | hint_orme | (chillido: chatter) | «Las patas. Todo lo que tiene patas se cae.» |
| `frank_hint_orme_2.wav` | hint_orme | (chillido: chatter) | «Hay dos ruedas. Con agua debajo, resbala.» |
| `frank_seal_seen_1.wav` | seal_seen | (chillido: sad) | «Ese sello. Ahí. Ese papel.» |
| `frank_zone_frontier_1.wav` | zone_frontier | (chillido: chatter) | «Nadie nos pega. Qué raro. No me fío.» |
| `frank_truce_1.wav` | truce | (chillido: whisper) | «¿La guardas? …¿De verdad? Bien. Bien.» |
| `frank_hint_veteran_1.wav` | hint_veteran | (chillido: chatter) | «Ese no te sigue. Vete para atrás y respira.» |
| `frank_hint_veteran_2.wav` | hint_veteran | (chillido: chatter) | «Contra la madera, una patada.» |
| `frank_hint_horn_1.wav` | hint_horn | (chillido: chatter) | «Al del cuerno, el primero.» |
| `frank_hint_aren_1.wav` | hint_aren | (chillido: chatter) | «Eso lo hacía la capitana. Y eso otro, el grandote.» |
| `frank_hint_aren_2.wav` | hint_aren | (chillido: chatter) | «Te mira las manos. No hagas siempre lo mismo.» |
| `frank_register_seen_1.wav` | register_seen | (chillido: sad) | «Un libro. Ahí.» |
| `frank_talk_village.wav` | talk_village | (chillido: chatter) | «Cuentan mantas. Yo cuento panes. Cada uno lo suyo.» |
| `frank_talk_cape.wav` | talk_cape | (chillido: whisper) | «Media capa cada uno. …Eso lo hago yo contigo.» |
| `frank_talk_gate.wav` | talk_gate | (chillido: sad) | «¿Qué hay detrás de esa puerta? …No. No me lo digas.» |
| `frank_talk_singing.wav` | talk_singing | (chillido: twitter) | «Una cárcel que canta. Yo tampoco duermo hoy.» |
| `frank_talk_eleven.wav` | talk_eleven | (chillido: chatter) | «Once. Yo solo sé contar hasta banana.» |
| `frank_talk_breakfast.wav` | talk_breakfast | (chillido: whisper) | «Yo pruebo tu pan por lo mismo. …Más o menos.» |
| `frank_talk_allowed.wav` | talk_allowed | (chillido: sad) | «Hablan de ti. …No pongas esa cara. O sí.» |
| `frank_talk_soup.wav` | talk_soup | (chillido: happy) | «Hay sopa. Lo he oído clarísimo.» |
| `frank_camp_1.wav` | camp_1 | (chillido: sad) | «Me fueron. Es distinto.» |
| `frank_camp_2.wav` | camp_2 | (chillido: chatter) | «Ya tengo nombre. …¿Cuál me habría puesto?» |
| `frank_camp_3.wav` | camp_3 | (chillido: chatter) | «Te mueves mucho. Casi me caigo dos veces.» |
| `frank_camp_4.wav` | camp_4 | (chillido: whisper) | «Yo tampoco. …¿Eso no es bueno?» |
| `frank_camp_5.wav` | camp_5 | (chillido: happy) | «Roncas.» |
| `frank_camp_6.wav` | camp_6 | (chillido: whisper) | «¿Y tú?» |
| `frank_camp_7.wav` | camp_7 | (chillido: sad) | «No saben quién eres.» |
| `frank_camp_8.wav` | camp_8 | (chillido: twitter) | «A donde vayas tú. …Si hay comida.» |
| `frank_camp_9.wav` | camp_9 | (chillido: chatter) | «Alguien tiene que cuidarte. Ya te lo dije.» |
| `frank_path_pine_2.wav` | path_pine_2 | (chillido: chatter) | «Una cocinera. Me guardaba las peladuras.» |
| `frank_path_pine_4.wav` | path_pine_4 | (chillido: sad) | «No lo sé. Por eso miro en todas las cocinas.» |
| `frank_path_fort_1.wav` | path_fort_1 | (chillido: whisper) | «¿Estás nervioso?» |
| `frank_path_fort_3.wav` | path_fort_3 | (chillido: whisper) | «Me estás apretando la cola.» |
| `frank_path_scarf_2.wav` | path_scarf_2 | (chillido: chatter) | «No la muerdo. La caliento.» |
| `frank_path_scarf_4.wav` | path_scarf_4 | (chillido: happy) | «Eso es que funciona.» |
| `frank_path_mill_1.wav` | path_mill_1 | (chillido: chatter) | «Yo trabajo como un molino: sin quejarme.» |
| `frank_path_mill_3.wav` | path_mill_3 | (chillido: indignant) | «Eso es cantar.» |
| `frank_path_cook_1.wav` | path_cook_1 | (chillido: happy) | «Huele a cocina. ¡Huele a cocina!» |
| `frank_path_cook_3.wav` | path_cook_3 | (chillido: sad) | «No. …Pero también guarda las peladuras.» |
| `frank_path_climb_2.wav` | path_climb_2 | (chillido: whisper) | «Qué pequeña. Parece que no le duele nada.» |
| `frank_path_climb_4.wav` | path_climb_4 | (chillido: sad) | «De lejos nada huele a nada.» |
| `frank_path_falls_2.wav` | path_falls_2 | (chillido: chatter) | «Yo me bañé una vez. No lo recomiendo.» |
| `frank_path_falls_4.wav` | path_falls_4 | (chillido: happy) | «…¿Eso ha sido una broma? ¡Has hecho una broma!» |
| `frank_path_snow_2.wav` | path_snow_2 | (chillido: chatter) | «¿Esto se come?» |
| `frank_path_snow_4.wav` | path_snow_4 | (chillido: squeak) | «Tarde.» |
| `frank_path_bridge_2.wav` | path_bridge_2 | (chillido: chatter) | «Será la que no quiere que pase nadie.» |
| `frank_path_bridge_4.wav` | path_bridge_4 | (chillido: whisper) | «Eso digo yo.» |
| `frank_path_icefall_2.wav` | path_icefall_2 | (chillido: twitter) | «Se habrá cansado.» |
| `frank_path_icefall_4.wav` | path_icefall_4 | (chillido: sad) | «Me habría caído bien.» |
| `frank_path_high_2.wav` | path_high_2 | (chillido: whisper) | «Yo solo he visto leña apilada. Para otros.» |
| `frank_path_canal_2.wav` | path_canal_2 | (chillido: chatter) | «A lo mejor tiran los ladrillos muy fuerte.» |
| `frank_path_canal_4.wav` | path_canal_4 | (chillido: happy) | «Has sonreído. La segunda de este mes. Las cuento.» |
| `frank_path_wells_2.wav` | path_wells_2 | (chillido: chatter) | «¿Y qué tiene de malo?» |
| `frank_path_wells_4.wav` | path_wells_4 | (chillido: whisper) | «A mí me parece lo normal.» |
| `frank_path_dam_2.wav` | path_dam_2 | (chillido: whisper) | «¿Tú ves un arma?» |
| `frank_path_dam_4.wav` | path_dam_4 | (chillido: sad) | «Entonces mírala bien. Antes de entrar.» |
| `frank_path_carts_2.wav` | path_carts_2 | (chillido: chatter) | «¿Y las de vuelta?» |
| `frank_path_carts_4.wav` | path_carts_4 | (chillido: sad) | «…No me gusta contar así.» |
| `frank_after_varga_1.wav` | after_varga | (chillido: sad) | «¿Y ahora quién les lleva el agua?» |
| `frank_after_ilse_1.wav` | after_ilse | (chillido: sad) | «Diecinueve. Yo sí me acuerdo.» |
| `frank_talk_kitchen.wav` | talk_kitchen | (chillido: indignant) | «A esos sí. A esos sí que no los quiero cerca de una cocina.» |
| `frank_path_ribbon_1.wav` | path_ribbon_1 | (chillido: sad) | «Ese lleva una cinta como la tuya.» |
| `frank_camp_10.wav` | camp_10 | (chillido: sad) | «¿Y si no vamos?» |
| `frank_camp_10_b.wav` | camp_10_2 | (chillido: sad) | «¿Quién lo dice?» |
| `frank_peel.wav` | peel | (chillido: chatter) | «La piel es mía.» |
| `frank_fan_child_2.wav` | fan_child_2 | (chillido: happy) | «Listo, el niño.» |
| `frank_fan_child_after_2.wav` | fan_child_after_2 | (chillido: sad) | «…Dile que otro día. Díselo tú, que yo no puedo.» |
| `frank_fan_sweeper_2.wav` | fan_sweeper_2 | (chillido: whisper) | «He pisado poquito.» |
| `frank_fan_old_man_2.wav` | fan_old_man_2 | (chillido: chatter) | «Es verdad. Comemos mucho.» |
| `frank_fan_road_man_2.wav` | fan_road_man_2 | (chillido: whisper) | «Me río mejor por fuera.» |
| `frank_fan_mother_2.wav` | fan_mother_2 | (chillido: happy) | «¡Cucú!» |
| `frank_fan_mountain_door_3_2.wav` | fan_mountain_door_3_2 | (chillido: chatter) | «Buena pregunta.» |
| `frank_fan_boy_home_2.wav` | fan_boy_home_2 | (chillido: indignant) | «Menos que un cubo vacío, será.» |
| `frank_fan_river_queue_1_2.wav` | fan_river_queue_1_2 | (chillido: happy) | «¡Medio cubo! Con eso me baño.» |
| `frank_fan_river_queue_2_2.wav` | fan_river_queue_2_2 | (chillido: twitter) | «Uno, dos, tres… banana.» |
| `frank_fan_river_queue_3_2.wav` | fan_river_queue_3_2 | (chillido: sad) | «A mí también él.» |
| `frank_fan_shelter_healer_2.wav` | fan_shelter_healer_2 | (chillido: chatter) | «Son cuatro. No lo había pensado nunca.» |
| `frank_fan_shelter_carter_2.wav` | fan_shelter_carter_2 | (chillido: chatter) | «Tú, poco a poco. Yo te espero arriba.» |
| `frank_fan_shelter_girl_4.wav` | fan_shelter_girl_4 | (chillido: happy) | «Gracias. Por fin alguien.» |
| `frank_fan_shelter_river_2.wav` | fan_shelter_river_2 | (chillido: indignant) | «¿Mejores que quién?» |
| `frank_fan_shelter_scribe_2.wav` | fan_shelter_scribe_2 | (chillido: whisper) | «Yo me apunto solo. Al desayuno.» |
| `frank_path_rope_2.wav` | path_rope_2 | (chillido: indignant) | «No. Es de cuando me bajaste.» |
| `frank_path_rope_4.wav` | path_rope_4 | (chillido: happy) | «Es mi trozo de cuerda.» |
| `frank_path_rope_alone_2.wav` | path_rope_alone_2 | (chillido: indignant) | «Es de cuando me bajé yo solito.» |
| `frank_path_rope_alone_4.wav` | path_rope_alone_4 | (chillido: whisper) | «Ya. Pero no me he bajado del hombro, ¿no?» |
| `frank_path_leaf_2.wav` | path_leaf_2 | (chillido: chatter) | «Déjala. Los rulos son para guardar cosas.» |
| `frank_path_leaf_4.wav` | path_leaf_4 | (chillido: happy) | «Repítelo. Más alto.» |
| `frank_path_weight_1.wav` | path_weight_1 | (chillido: whisper) | «¿Pesa mucho, la espada?» |
| `frank_path_weight_3.wav` | path_weight_3 | (chillido: indignant) | «Mentira.» |
| `frank_talk_monkey.wav` | talk_monkey | (chillido: indignant) | «Era la mejor que tenía.» |

## Aldeano (`villager`)

*Voz:* Gente de la aldea, cansada y con miedo (la fiebre, los soldados del Regente). Hablan bajo y sin adornos. Una voz por persona: Aldeana `bf_alice`, Viejo `am_adam` (más lento y grave), Niño `af_sky` (más aguda), Madre `bf_lily`, Aldeano `bm_fable`.

| Archivo | Cuándo suena | Lee | Cómo debería sonar / subtítulo |
|---|---|---|---|
| `villager_prologue_bread_1.wav` | prologue_bread | Are you going to the palace? Tell him thank you. Tell him my children have eaten. | Subtítulo: ¿Vas al palacio? Dale las gracias. Dile que mis hijos han comido. |
| `villager_sweeper_1.wav` | sweeper | No one goes in. The captain said so. Not even for bread. | Subtítulo: No se entra. La capitana lo dijo. Ni por pan. |
| `villager_sweeper_after_1.wav` | sweeper_after | No one came to the door today. Nor yesterday. | Subtítulo: Hoy nadie vino a la puerta. Ni ayer. |
| `villager_old_man_1.wav` | old_man | My son's blankets... they burned them yesterday. All of them. He was standing there. | Subtítulo: Las mantas de mi hijo… las quemaron ayer. Todas. Con él delante. |
| `villager_old_man_after_1.wav` | old_man_after | No one burns the clothes anymore. She said it was the only thing that worked. | Subtítulo: Ya nadie quema la ropa. Ella decía que era lo único que servía. |
| `villager_child_1.wav` | child | That's the captain. She says we can't come out. | Subtítulo: Es la capitana. Dice que no podemos salir. |
| `villager_child_after_1.wav` | child_after | Have you seen the captain? She didn't bring the water today. | Subtítulo: ¿Ha visto a la capitana? Hoy no ha traído el agua. |
| `villager_road_man_1.wav` | road_man | They sent soldiers, not physicians. Again. | Subtítulo: Mandaron soldados, no médicos. Otra vez. |
| `villager_road_man_after_1.wav` | road_man_after | They say the Regent's wagons are coming at last. I hope they bring physicians. | Subtítulo: Dicen que por fin vienen los carros del Regente. Ojalá traigan médicos. |
| `villager_mother_1.wav` | mother | Don't look, girl. Keep walking. | Subtítulo: No mires, hija. Tú sigue andando. |
| `villager_mother_after_1.wav` | mother_after | Don't look, girl. He's leaving. | Subtítulo: No mires, hija. Ya se va. |
| `villager_lazaret_inside_1.wav` | lazaret_inside | Bram? Is that you? ...We heard blows. | Subtítulo: ¿Bram? ¿Eres tú? …Hemos oído golpes. |
| `villager_lazaret_song_1.wav` | lazaret_song | He did not sing tonight. | Subtítulo: Hoy no ha cantado. |
| `villager_lazaret_key_1.wav` | lazaret_key | The key...? All right. We will lock it from the inside. We know how he did things. | Subtítulo: ¿La llave…? Está bien. Cerramos por dentro. Sabemos cómo lo hacía él. |
| `villager_lazaret_later_1.wav` | lazaret_later | Nobody has gone out. Two of us can stand now. | Subtítulo: No ha salido nadie. Dos ya se tienen en pie. |
| `villager_mountain_flee_1.wav` | mountain_flee | It is one from below! Inside! | Subtítulo: ¡Es uno de los de abajo! ¡Adentro! |
| `villager_mountain_flee_2.wav` | mountain_flee | The door, the door! | Subtítulo: ¡La puerta, la puerta! |
| `villager_mountain_flee_3.wav` | mountain_flee | Leave the bucket! Run! | Subtítulo: ¡Deja el cubo! ¡Corre! |
| `villager_mountain_door_1.wav` | mountain_door_1 | Nobody is sick here. Go away. Please. | Subtítulo: Aquí no hay nadie enfermo. Váyase. Por favor. |
| `villager_mountain_door_2.wav` | mountain_door_2 | Did you come to count us? The last one also came to count us. | Subtítulo: ¿Viene a contarnos? El último también venía a contarnos. |
| `villager_mountain_door_3.wav` | mountain_door_3 | Mama, is that the one with the sword? | Subtítulo: Mamá, ¿ese es el de la espada? |
| `villager_mountain_door_1_after.wav` | mountain_door_1_after | And who watches the road now? | Subtítulo: ¿Y ahora quién vigila el camino? |
| `villager_mountain_door_2_after.wav` | mountain_door_2_after | Carts are coming up. I had never seen carts up here. | Subtítulo: Suben carros. Yo nunca había visto carros aquí arriba. |
| `villager_mountain_door_3_after.wav` | mountain_door_3_after | Mama, when is the lady with the bow coming? | Subtítulo: Mamá, ¿cuándo viene la señora del arco? |
| `villager_mountain_mother_1.wav` | mountain_mother | My son is up there, minding the bridge. He is only a boy. Please. | Subtítulo: Mi hijo está arriba, cuidando el puente. Es un crío. Por favor. |
| `villager_mountain_mother_spared_1.wav` | mountain_mother_spared | He came back. He will not tell me what happened. ...Thank you, whoever you are. | Subtítulo: Ha vuelto. No me quiere contar qué pasó. …Gracias, sea quien sea. |
| `villager_mountain_mother_killed_1.wav` | mountain_mother_killed | He is late. He is never late for supper. | Subtítulo: Tarda. Él nunca tarda a la hora de cenar. |
| `villager_child_vow_stop_1.wav` | child_vow_stop | Are you here to stop them? The bad ones, I mean? | Subtítulo: ¿Usted viene a detenerlos? ¿A los malos, digo? |
| `villager_mother_vow_stop_1.wav` | mother_vow_stop | Look, girl. Maybe this one listens. | Subtítulo: Mire, hija. Quizá este sí escucha. |
| `villager_mother_vow_end_1.wav` | mother_vow_end | Come, girl. Away from him. | Subtítulo: Ven, hija. Lejos de él. |
| `villager_river_queue_1.wav` | river_queue_1 | Two buckets each. The bell rings at noon. Do not push. | Subtítulo: Dos cubos por casa. A mediodía suena la campana. No empuje. |
| `villager_river_queue_2.wav` | river_queue_2 | The Engineer tastes it every morning, before anyone. Every morning. | Subtítulo: El Ingeniero la prueba cada mañana, antes que nadie. Cada mañana. |
| `villager_river_queue_3.wav` | river_queue_3 | That well is shut because of my brother. Nobody else got sick after that. | Subtítulo: Ese pozo se tapió por mi hermano. Después no enfermó nadie más. |
| `villager_river_queue_1_after.wav` | river_queue_1_after | It smells of mud. Nobody has rung the bell. | Subtítulo: Huele a barro. Nadie ha tocado la campana. |
| `villager_river_queue_2_after.wav` | river_queue_2_after | They wrote down my house. I asked about the water. They wrote that down too. | Subtítulo: Apuntaron mi casa. Pregunté por el agua. También lo apuntaron. |
| `villager_river_queue_3_after.wav` | river_queue_3_after | And who will taste it tomorrow? | Subtítulo: ¿Y mañana quién la prueba? |
| `villager_river_notary_1.wav` | river_notary | Empty. Empty. Occupied... for now. Next one. | Subtítulo: Vacía. Vacía. Ocupada… de momento. La siguiente. |
| `villager_river_ask_pass_1.wav` | river_ask_pass | The stream comes down cloudy. Did something happen up the river? | Subtítulo: El arroyo baja turbio. ¿Ha pasado algo en el río? |
| `villager_river_ask_mountain_1.wav` | river_ask_mountain | You came from below. Is the water still good there? | Subtítulo: Usted viene de abajo. ¿Allí el agua sigue buena? |
| `villager_shelter_healer.wav` | shelter_healer | Wipe your boots. Everyone comes in here, but with clean boots. | Subtítulo: Límpiese las botas. Aquí entra todo el mundo, pero con las botas limpias. |
| `villager_shelter_carter.wav` | shelter_carter | They carried me in. Look: yesterday I walked once around the yard. | Subtítulo: A mí me trajeron en brazos. Mire: ayer di una vuelta entera al patio. |
| `villager_shelter_girl.wav` | shelter_girl | Are you sick too? There is soup. | Subtítulo: ¿Usted también está malo? Hay sopa. |
| `villager_shelter_river.wav` | shelter_river | I came from the River City. Nobody can drink there now. Here they boil it twice. | Subtítulo: Vengo de la Ciudad del Río. Allí ya no se puede beber. Aquí la hierven dos veces. |
| `villager_shelter_scribe.wav` | shelter_scribe | I took a book from the capital. I lost it in the pinewood, with the cart. Only names. But all of the names. | Subtítulo: Saqué un libro de la capital. Lo perdí en el pinar, con el carro. Solo eran nombres. Pero eran todos los nombres. |
| `villager_shelter_scribe_after.wav` | shelter_scribe_after | You read it? ...I am sorry. I looked for someone in it, too. | Subtítulo: ¿Lo ha leído? …Lo siento. Yo también busqué a alguien. |
| `villager_legend_notary.wav` | legend_notary | Kael... how is that written? | Subtítulo: Kael… ¿cómo se escribe? |
| `villager_sweeper_more.wav` | sweeper_more | If you are thirsty, there is a bucket outside. Not the one inside. That one is theirs. | Subtítulo: Si tiene sed, hay un cubo aquí fuera. El de dentro, no. El de dentro es de ellos. |
| `villager_sweeper_after_more.wav` | sweeper_after_more | I sweep because if I stop, I think. | Subtítulo: Barro porque, si paro, pienso. |
| `villager_old_man_more.wav` | old_man_more | He coughed at night, quietly, so I would not hear. And I pretended I did not. | Subtítulo: Tosía de noche, bajito, para que yo no lo oyera. Y yo hacía como que no. |
| `villager_old_man_after_more.wav` | old_man_after_more | I kept one shirt. I know I should not. ...Do not tell anyone. | Subtítulo: Me guardé una camisa. Ya sé que no debía. …No lo cuente. |
| `villager_child_more.wav` | child_more | She taught me to tie my boots. Double knot, for running. | Subtítulo: Me enseñó a atarme las botas. Con lazada doble, para correr. |
| `villager_child_after_more.wav` | child_after_more | I made her another drawing. This one has no smoke. | Subtítulo: Le he hecho otro dibujo. Este no tiene humo. |
| `villager_road_man_more.wav` | road_man_more | I wrote three letters to the capital. I don't know if anyone lets them through. | Subtítulo: Escribí tres cartas a la capital. No sé si alguien las deja pasar. |
| `villager_road_man_after_more.wav` | road_man_after_more | Some gentlemen came by with a book. They were writing down the houses. It must be for the bread. | Subtítulo: Han pasado unos señores con un libro. Apuntaban las casas. Será para repartir el pan. |
| `villager_mother_more.wav` | mother_more | I am not asking you to help. I am asking you not to knock. | Subtítulo: No le pido que ayude. Le pido que no llame a la puerta. |
| `villager_mother_after_more.wav` | mother_after_more | Her forehead is cool. Cool. ...Forgive me. It is all I count these days. | Subtítulo: Tiene la frente fría. Fría. …Perdone. Hace días que no pienso en otra cosa. |
| `villager_mountain_mother_more.wav` | mountain_mother_more | I knitted the scarf long, so it would last him. This year it almost fits. | Subtítulo: Le hice la bufanda larga, para que le durase. Este año casi le queda bien. |
| `villager_mountain_mother_spared_more.wav` | mountain_mother_spared_more | He ate for three. And he slept with the door open. | Subtítulo: Ha comido por tres. Y ha dormido con la puerta abierta. |
| `villager_mountain_mother_killed_more.wav` | mountain_mother_killed_more | I keep his plate by the fire. So it does not get cold. | Subtítulo: Le tengo el plato junto al fuego. Así no se enfría. |
| `villager_river_queue_1_more.wav` | river_queue_1_more | We used to drink from the river. There used to be more of us. | Subtítulo: Antes bebíamos del río. Antes éramos más. |
| `villager_river_queue_2_more.wav` | river_queue_2_more | He says that if it makes him ill, then we will know not to. He laughs at it all by himself. | Subtítulo: Dice que, si le sienta mal, ya sabremos que no. Se ríe él solo. |
| `villager_river_queue_3_more.wav` | river_queue_3_more | I laid the last brick myself. He asked me, and he stayed until I finished. | Subtítulo: El último ladrillo lo puse yo. Me lo pidió él, y se quedó hasta que acabé. |
| `villager_river_queue_1_after_more.wav` | river_queue_1_after_more | My grandmother always kept three full jars, just in case. We used to laugh at her. | Subtítulo: Mi abuela guardaba siempre tres cántaros llenos, por si acaso. Nos reíamos de ella. |
| `villager_river_queue_2_after_more.wav` | river_queue_2_after_more | They made me sign. I cannot read. I signed. | Subtítulo: Me hicieron firmar. No sé leer. Firmé. |
| `villager_river_queue_3_after_more.wav` | river_queue_3_after_more | Someone left a cup of clean water at his door. Nobody touches it. | Subtítulo: Alguien ha dejado un vaso de agua limpia en su puerta. Nadie lo toca. |
| `villager_river_notary_more.wav` | river_notary_more | Do not look at me like that. I only write what has happened. ...Or what is going to. | Subtítulo: No me mire así. Yo solo escribo lo que ya ha pasado. …O lo que va a pasar. |
| `villager_shelter_healer_more.wav` | shelter_healer_more | Clean hands, bandages, boiled water. There is no other secret. I wish there were. | Subtítulo: Manos limpias, vendas, agua hervida. No hay más secreto. Ojalá lo hubiera. |
| `villager_shelter_carter_more.wav` | shelter_carter_more | The first week I counted the empty beds. Now I count who walks to the door. | Subtítulo: La primera semana contaba las camas vacías. Ahora cuento quién llega andando a la puerta. |
| `villager_shelter_girl_more.wav` | shelter_girl_more | I stir it. It is the most important job. The general said so. | Subtítulo: Yo la remuevo. Es el trabajo más importante. Lo dijo el general. |
| `villager_shelter_river_more.wav` | shelter_river_more | I left my door unlocked. What for, a lock. | Subtítulo: Dejé la puerta sin llave. Para qué, la llave. |
| `villager_shelter_scribe_more.wav` | shelter_scribe_more | I copied names from eight to eight. One day I copied my mother's. | Subtítulo: Copiaba nombres de ocho a ocho. Un día copié el de mi madre. |
| `villager_prologue_road_1.wav` | prologue_road | Going up to the Pass, soldier? Save yourself the walk. It is closed. | Subtítulo: ¿Subes al Paso, soldado? Ahórratelo. Está cerrado. |
| `villager_prologue_bread_back_1.wav` | prologue_bread_back | A woman with a sword turned us back. She threw a sack of bread in the cart, as you would to a dog. | Subtítulo: Nos echó una mujer con espada. Nos tiró un saco de pan al carro, como a los perros. |
| `villager_prologue_odd_1.wav` | prologue_odd | And not to drink along the way, she said. As if the water were hers too. | Subtítulo: Y que no bebiéramos por el camino, dijo. Como si el agua también fuera suya. |
| `villager_road_carter.wav` | road_carter | That is him. The one who opens the roads. | Subtítulo: Es él. El que abre los caminos. |
| `villager_soup_sick.wav` | soup_sick | Are you sick too? | Subtítulo: ¿Usted también está malo? |
| `villager_soup_eat.wav` | soup_eat | Well, you look it. Eat. | Subtítulo: Pues tiene cara. Coma. |
| `villager_soup_who.wav` | soup_who | Who tied that for you? | Subtítulo: ¿Quién le ató eso? |
| `villager_soup_where.wav` | soup_where | And where is she? | Subtítulo: ¿Y dónde está? |
| `villager_soup_mother.wav` | soup_mother | ...I am waiting for my mother too. | Subtítulo: …A mi madre también la espero. |
| `villager_fan_child_1.wav` | fan_child_1 | Is he yours? Or are you his? | Subtítulo: ¿Es suyo? ¿O es usted de él? |
| `villager_fan_child_after_1.wav` | fan_child_after_1 | Does he want to stay? I have a blanket his size. | Subtítulo: ¿Se quiere quedar? Tengo una manta de su tamaño. |
| `villager_fan_sweeper_1.wav` | fan_sweeper_1 | That one had better not step where I swept. ...Fine. Let him. | Subtítulo: Ese, que no pise lo barrido. …Bueno. Que pise. |
| `villager_fan_old_man_1.wav` | fan_old_man_1 | My son wanted one of those. I told him they eat too much. | Subtítulo: Mi hijo quería uno de esos. Le dije que comían mucho. |
| `villager_fan_old_man_3.wav` | fan_old_man_3 | ...I should have brought him one. | Subtítulo: …Se lo tenía que haber traído. |
| `villager_fan_road_man_1.wav` | fan_road_man_1 | In the capital they sell them in cages. That one laughs better. | Subtítulo: En la capital los venden en jaulas. Ese se ríe mejor. |
| `villager_fan_mother_1.wav` | fan_mother_1 | My daughter is peeking through my fingers. It is the monkey. | Subtítulo: Mi hija está mirando entre mis dedos. Es por el mono. |
| `villager_fan_mother_3.wav` | fan_mother_3 | ...She laughed. Did you hear? She laughed. | Subtítulo: …Se ha reído. ¿Lo ha oído? Se ha reído. |
| `villager_fan_mountain_door_3_1.wav` | fan_mountain_door_3_1 | Mama, he has a monkey. Do bad men have monkeys? | Subtítulo: Mamá, lleva un mono. ¿Los malos llevan mono? |
| `villager_fan_river_queue_1_1.wav` | fan_river_queue_1_1 | The monkey has a mouth too. Half a bucket for him. | Subtítulo: El mono también tiene boca. Medio cubo para él. |
| `villager_fan_river_queue_2_1.wav` | fan_river_queue_2_1 | Look at him, he is counting the buckets. | Subtítulo: Mírelo, está contando los cubos. |
| `villager_fan_river_queue_3_1.wav` | fan_river_queue_3_1 | My brother would have liked him. | Subtítulo: A mi hermano le habría gustado. |
| `villager_fan_shelter_healer_1.wav` | fan_shelter_healer_1 | And that one, he washes his hands. All four. | Subtítulo: Y ese, que se lave las manos. Las cuatro. |
| `villager_fan_shelter_carter_1.wav` | fan_shelter_carter_1 | If I could climb like that one, I would be home by now. | Subtítulo: Si yo trepara como ese, ya estaría en mi casa. |
| `villager_fan_shelter_girl_1.wav` | fan_shelter_girl_1 | What is his name? | Subtítulo: ¿Cómo se llama? |
| `villager_fan_shelter_girl_3.wav` | fan_shelter_girl_3 | That is an old gentleman’s name. | Subtítulo: Es nombre de señor mayor. |
| `villager_fan_shelter_river_1.wav` | fan_shelter_river_1 | There were mice in my house. This one has better manners. | Subtítulo: En mi casa había ratones. Este tiene mejores modales. |
| `villager_fan_shelter_scribe_1.wav` | fan_shelter_scribe_1 | Nobody ever wrote him down, did they? ...Good. It is better that way. | Subtítulo: A él no lo ha apuntado nadie, ¿verdad? …Mejor. Así está bien. |
