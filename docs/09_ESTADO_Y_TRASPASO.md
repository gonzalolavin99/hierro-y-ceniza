# 09 · Estado del proyecto y traspaso

Resumen para retomar el trabajo en una sesión nueva. **Leer primero esto**, después
[00_LEEME](00_LEEME.md), [05_ROADMAP](05_ROADMAP.md) y [08_MEJORAS](08_MEJORAS_FLUIDEZ_Y_ANIMACION.md).

Última actualización: 2026-12-24 · Base de esta revisión: `45d71b8` en `main` (todo está subido a GitHub; el estado
al día es siempre `main`) · Repositorio público:
https://github.com/gonzalolavin99/hierro-y-ceniza

**Convención:** cada PR cambia o añade solo la línea de su paso; no reescribe las de otros.

---

## 1. Dónde estamos

| Hito | Estado |
|---|---|
| 0 · Preparación | ✅ OK del jugador |
| 1 · Movimiento | ✅ OK del jugador |
| 2 · Combate básico | ✅ OK del jugador |
| 3 · Pulido del combate I (sensación) | ✅ OK del jugador (incluye cámara al fijar con vista por encima del hombro) |
| 4 · Pulido del combate II (opciones) | ✅ **OK del jugador: Hito 4 cerrado** (detalle abajo) |
| 5 · IA inteligente y enemigos | ✅ **OK del jugador: Hito 5 cerrado** (detalle abajo) |
| 6 · El loop souls | ✅ **OK del jugador: Hito 6 cerrado** (detalle abajo) |
| 7 · Historia | ✅ **OK del jugador: Hito 7 cerrado** (detalle abajo) |
| 8 · Primer jefe | ✅ **OK del jugador: Hito 8 cerrado** (detalle abajo) |
| 9 · Vertical slice | 🔨 En curso: ver «Hito 9, paso a paso» justo debajo de la tabla |
| 11 · Acto II, la Montaña Alta | 🔨 Entero y con arte; falta la prueba del jugador: ver «Hito 11, paso a paso» y «Arte de los actos I y II, paso a paso» |
| 12 · Acto III, la Ciudad del Río | 🔨 Entero y con arte; falta la prueba del jugador |
| 13 · Acto IV y los finales | 🔨 Entero y con arte; falta la prueba del jugador |
| Extra · Frank | **Frank completo** para el juego actual (detalle abajo) |

### Hito 9, paso a paso

- Paso 1 · plan (`docs/12_PLAN_PASO_DE_HIERRO.md`): ✅ aprobado (OK).
- Paso 2 · prólogo nuevo: ✅ hecho (el jugador siguió adelante).
- Paso 3 · nivel en bloques (`scenes/levels/iron_pass.tscn`, escena principal): hecho; **falta la segunda prueba y el OK del jugador**.
- Cimientos: hechos; falta el OK a la guía de estilo y el cuerpo base CC0.
- Paso 6a · menú principal, versión, registro de errores y `.exe` (Release v0.9.4 de prueba): hecho; falta dárselo a 3–5 personas.
- **Paso 4 · en curso** (en todo lo hecho falta el OK del jugador):
  - 4.1 soldados que avisan (#7): hecho.
  - 4.2 aldeanos con su frase (#8): hecho.
  - 4.3 el desertor (#17): hecho.
  - 4.4 la lista de raciones (#19): hecho.
  - 4.5 la 2.ª frase tras Varga (#20): hecho.
  - 4.6 la promesa del prólogo (#22): hecho.
  - Lista única de marcas de la historia (#32): hecha.
  - Gestos de barrer y tapar los ojos (#29): hechos. Sentarse (el anciano, ante la hoguera) y mirar a lo lejos (el hombre del camino): hechos; falta el OK del jugador.
  - Los aldeanos se apartan a su paso con «Acabaré con ellos» (#41): hecho.
  - Bus de eventos `Events`, estrenado con el susto de los aldeanos ante un soldado en alerta (#46): hecho.
  - La hoguera crepita (#33): hecho.
  - Voces Kokoro: generadas todas (A.69).
  - Murmullo de gente dentro de tres casas, que calla con la alarma; y silbido de alarma de los soldados, que suena al momento aunque alguien hable (#25): hecho; falta el OK del jugador.
- **Paso 5 · en curso:**
  - 5.1 Bram, gigante de ~3 m, quieto en el lazareto con su barra de jefe: hecho; falta el OK del jugador.
  - 5.2 la cámara se aleja al fijar a Bram y sus pies pisan bien a 3 m (#58): hecho; falta el OK del jugador.
  - 5.3 Bram vencido queda guardado (`boss_bram`) y no reaparece: hecho; falta el OK del jugador.
  - 5.4 Bram lanza un barrido amplio y lento con aviso largo cuando Kael entra en su patio: hecho; falta el OK del jugador.
  - Los ataques de todos los enemigos son archivos de datos (`game/data/attacks/*.tres`), con los mismos valores: hecho.
  - 5.5 martillazo de Bram: estrecho y corto; si falla se queda clavado 1,5 s, expuesto (#68): hecho; falta el OK del jugador.
  - 5.6 la cadena barre en círculo a los tobillos (rojo: salta; alcanza 5,5 m): hecho; falta el OK del jugador.
  - 5.7 el grillete, lanzado en línea recta (rojo: aparta o salta), arrastra a Kael a sus pies: hecho; falta el OK del jugador.
  - 5.8 `BossArena`, base común de Varga y Bram; Bram tiene música propia y fase 2 a media vida (golpe doble): hecho; falta el OK del jugador.
  - 5.9 Bram vencido da su llave y el Golpe de Martillo, con aviso en pantalla; el lazareto se abre; frases de Bram
    (de momento solo subtítulos: falta generar su voz con Kokoro): hecho; falta el OK del jugador.
  - Al caer Bram, los enfermos salen del lazareto y bajan al valle (`LazaretPeople`): hecho; falta el OK del jugador.
  - 5.10 Bram camina despacio hacia Kael (pisadas que retumban) y, si Kael se va, vuelve a su puerta: hecho; falta el OK del jugador.
  - Falta: que el jugador lo pruebe y diga cuántos intentos le costó (objetivo: 2–6), la voz de Bram y sus
    animaciones propias.
- Vibración del mando en golpes, desvíos y pisadas de Bram, con su opción (`InputSetup.rumble`): hecho; falta el OK del jugador.
- Paso 6b · opciones (volumen por canal, subtítulos, sangre, gráficos, pantalla completa) en la pausa y en el menú
  principal, guardadas en `user://settings.cfg`; pausa sola al desconectarse el mando: hecho; falta el OK del jugador
  y medir los FPS con gráficos bajos en su PC (objetivo: ≥ 45 en la peor zona).
- Paso 7 · arte: en curso (en todo lo hecho falta el OK del jugador).
  - 7g niebla y color del sol por zona (`ZoneMood`, colores de `StylePalette.ZONES`); estela de la espada gris acero: hecho.
  - 7c la cinta de Lira cuelga y se mueve (`RibbonTail`): hecho.
  - Audio del 7, pisadas de Kael y de los enemigos en tierra, hierba, piedra y madera (`Footsteps`); 5 variantes de cada choque; roce de la ropa: hecho.
  - 7c los giros de golpe se ven en 0,1 s (`Mannequin.ease_turn`); golpe según de dónde viene, tambaleo de postura rota y caída con polvo: hecho; falta el OK del jugador.
  - Rendimiento: las piezas quietas del Paso se funden por trozos de 32 m (`BlockBatch`): hecho.
  - 7f aldea vestida con los colores de la guía (`PassDressing.village`), provisional hasta los kits: hecho; falta el OK del jugador.
  - 7f camino, bosque y fortaleza vestidos (`PassDressing`), provisional hasta los kits: hecho; falta el OK del jugador.
  - 7g braseros en la fortaleza (`Brazier`) y aire de cada zona: ceniza, hojas, polvo (`ZoneAir`): hecho; falta el OK del jugador.
  - 7f patio de Varga vestido (`VargaArena._dress`): hecho; falta el OK del jugador.
  - 7g humo de verdad en las hogueras de ropa (`SmokeColumn`): hecho; falta el OK del jugador.
  - 7f pinos de montaña en el bosque (`_pine_crown`): hecho; falta el OK del jugador.
  - 7g montañas de fondo del color de la niebla (`MountainRing`): hecho; falta el OK del jugador.
  - 7g las telas y los pendones se mueven con el viento (`BlockBatch.cloth`): hecho; falta el OK del jugador.
  - 7g velas en las ventanas de las casas habitadas; se apagan con la alarma (`LitWindow`): hecho; falta el OK del jugador.
  - 7g polvo al rodar, correr a tope y caer (`CombatFX.scuff`): hecho; falta el OK del jugador.
  - 7c Kael de cuero y pizarra, ya no de rojo (el rojo es peligro o Varga): pelo, hombrera, cinturón, brazales y botas (`Outfit`): hecho; falta el OK del jugador.
  - 7d aldeanos con faldón, manto y mangas en vez de cápsulas (`Villager._sew`): hecho; falta el OK del jugador.
  - 7e Frank con cejas y párpados que cambian con la pose, dedos y orejas (sus piezas, fundidas): hecho; falta el OK del jugador.
  - 7e Frank tiene 10 poses: otea al entrar en una zona, dormita junto al fuego, anima al reaparecer y se rasca si esperas: hecho; falta el OK del jugador.
  - 7 (audio) la fortaleza tiene ambiente propio (lona, cadenas, madera y un martillo lejano), solo arriba: hecho; falta el OK del jugador.
  - 6 (audio, docs/15 D) si Kael perdona al desertor, 12 s de silencio: hecho; falta el OK del jugador.
  - 7 (rendimiento) los muros, casas y riscos tapan: lo que queda detrás no se dibuja (`Occluders`): hecho.
  - 7 (rendimiento) la ropa y la utilería pequeña no se dibujan de lejos (`FarDetail`) y la sombra del sol usa 2 tramos: hecho.
  - 7 el aviso rojo, comprobado con la luz de las 4 zonas; el destello de la espada ya no se ve rosa (`StylePalette.DANGER`): hecho; falta el OK del jugador.
  - Opciones nuevas: temblor de la cámara (No / Suave / Normal) y fondo de los subtítulos: hecho; falta el OK del jugador.
  - El menú principal tiene paisaje: el Paso al anochecer y la fogata, sin el anciano (no se le ve hasta el epílogo) (`MenuBackdrop`, dibujado en 2D): hecho; falta el OK del jugador.
  - 7d siluetas provisionales: yelmo, casco cónico, capucha y aljaba, pañuelo, capa de Varga y collar con la llave de
    Bram (`Outfit`): hecho; falta verlas sobre el maniquí de Mixamo (hechas con uno provisional).

### Hito 11, paso a paso (Acto II, sin arte)

- 11.1 plan del acto ([18_PLAN_MONTANA_ALTA](18_PLAN_MONTANA_ALTA.md)): hecho; falta el OK del jugador.
- 11.2 textos del acto: Ilse, Dov, el muchacho, el pueblo, el anciano y Frank (con voz desde A.69): hecho; falta el OK del jugador.
- 11.3 partidas con más de un nivel: Kael viaja con todo lo suyo, «Continuar» abre el acto donde se quedó y el morral espera en su nivel: hecho.
- 11.4 la zona en bloques, de la entrada a la Atalaya de Ilse, con dos puentes (caerse mata), dos fogatas, atajo y puerta desde el patio de Varga: hecho; falta que el jugador la recorra. De paso: en el Paso, Kael empieza mirando al camino (miraba a la roca).
- 11.5 los cepos: sujetan a Kael 1,1 s sin matarlo; se saltan, se cruzan con el paso rápido o se desarman de un tajo; también atrapan enemigos: hecho; falta que el jugador los sienta.
- 11.6 enemigos nuevos: el trampero (deja cepos al retirarse) y el guardia con escudo (se abre con patada, por la espalda o desviando el remate); los enemigos no saltan solos a los barrancos, pero empujados caen: hecho; falta que el jugador los pelee.
- 11.7 Alto Refugio: la gente huye de Kael a sus casas y solo quedan las voces tras las puertas (cambian cuando Ilse ya no está): hecho; falta que el jugador lo vea.
- 11.8 el muchacho del Colladito: con poca vida se rinde; si Kael lo deja ir, aparece en el pueblo; si lo mata, no vuelve; el juego no dice nada: hecho; falta que el jugador lo pruebe.
- 11.9 Dov junto al fuego: la escena, su pregunta (se guarda la respuesta, sin avisar) y lo que dice después: hecho; falta que el jugador la vea y dé el OK a los textos.
- 11.10 Ilse: tiro sencillo, doble, abanico y rasante (se salta), cepos al saltar atrás, se esconde con humo y cambia de peñasco, y fase 2: hecho en bloques; falta que el jugador la pruebe y diga si es justa.
- 11.11 Ilse: escena antes del duelo, escucharla (3 s sin rematarla en la última postura rota; solo se apunta si se la deja llegar al final), muerte con otra frase y la bolsa de los mensajeros: hecho; falta que el jugador lo vea.
- 11.12 sonidos (cepo que salta y que se monta, arco, pisada en nieve) y música (duelo de Ilse en dos fases y exploración de la montaña), todo sintético: hecho; falta que el jugador lo oiga.
- 11.13 Frank en la montaña: comenta las zonas, avisa de los cepos que hay delante, encuentra a Ilse por el brillo, da pistas de los enemigos nuevos y calla cuando ella cae: hecho; falta que el jugador lo vea.
- 11.14 prueba completa: las 64 pruebas automáticas pasan (`walls` y `varga` son largas: con `--fixed-fps 60` acaban en segundos). Un duelo automático que solo ataca, sin cubrirse, vence a Ilse en unos 100 s y recibe unas 8 vidas de daño: hecho; falta la prueba del jugador, que decide la dificultad.

### Arte de los actos I y II, paso a paso (sin descargar nada; falta el OK del jugador en todo)

Plan: A.1 roca, nieve, Puerto, Mirador y puentes · A.2 Alto Refugio · A.3 Colladito, rellano y Atalaya · A.4 aire y luz de la montaña · A.5 Ilse, Dov, el muchacho y la gente del pueblo · A.6 soldados, bandidos, Varga y Bram · A.7 comprobar rendimiento, avisos rojos y paleta.

- A.1 roca con nieve, bordes de barranco, huellas, Puerto, Mirador y puentes (`MountainDressing`): hecho.
- A.2 Alto Refugio: casas nevadas con humo y vela, ropa tendida de color, mesa, muñeco de nieve y pinos: hecho.
- A.3 Colladito, rellano del trampero y la Atalaya (cobertizo de Ilse, blancos y peñascos del duelo): hecho.
- A.4 luz de sol bajo, el pueblo con color propio (`refugio`), la Atalaya fría y nieve que cae (`ZoneAir`): hecho.
- A.5 y A.6 ropa de todos (`Outfit`): Ilse, Dov y el muchacho con silueta propia; soldados, lanceros, arqueros, bandidos, Varga y Bram con faldón, brazales y botas; bufandas en Alto Refugio. Cosida en una malla por hueso: hecho; falta verla sobre el maniquí de Mixamo.
- A.7 Paso de Hierro: bordes de camino irregulares, manchas de barro, guijarros y rocas con lascas y musgo: hecho.
- A.8 prueba completa (64 de 64) y capturas en `docs/estilo/`; dibujos por zona medidos aquí: hasta unos 550 en la montaña y unos 940 en la aldea del Paso (límite, 1.000). Hecho; falta medir los FPS en el PC del jugador y verlo con los cuerpos de Mixamo.
- A.9 cuerpos de verdad en lugar de los maniquíes (`BodyMesh`): cara, manos, ropa, faldones que se abren con las piernas, pelo, barbas y capuchas para Kael, los diez enemigos, Dov, el desertor y la gente del prólogo; cara para los aldeanos; espada con filo y punta y escudo de tablas con hierro. Todo hecho aquí, sin descargar nada. Kael ya no va de rojo en el prólogo. Falta verlo con las animaciones de Mixamo.
- A.10 el final del acto se ve: detrás de Ilse está el portón del camino que guardaba y la garganta que baja al río (`TravelPoint` sin nivel todavía: «Continuará en el Acto III»).
- A.11 soltura (`BodyLife`): todos respiran (más hondo si están heridos), giran la cabeza hacia quien les importa y acompañan con el tronco al arrancar, frenar y girar. Durante un golpe se aparta: la punta de la espada cambia menos de 10 cm y los tiempos no se tocan. Kael y Dov, y Kael e Ilse, se miran en sus escenas.
- A.12 capas con pliegues que caen por los hombros (Varga, Ilse, Dov), hombreras de placas y cascos que dejan ver la cara. Capturas: `docs/estilo/personajes_acto2.png` y `escena_dov.png` (con animaciones provisionales). Prueba nueva `body_test`; las 65 pruebas pasan.
- A.13 (historia) cartas del Regente en las fogatas: una tras Varga y otra, más corta y más fría, tras Ilse. Frank le tiene miedo al sello. Prueba `act2_story_test`. Textos 🔶.
- A.14 (historia) el anciano recuerda lo que Kael prometió en el prólogo, camino de Ilse; si estaba hablando, la frase espera su turno (antes se perdía: vale para todas las narraciones de zona). Dos escondites de la montaña guardan ahora un objeto que cuenta algo: la Tablilla del Mirador y la Cuenta de Alto Refugio. Textos 🔶.
- A.15 (historia) lo que hace Kael tiene consecuencias en Alto Refugio: la madre del muchacho (cuarta puerta) dice una cosa u otra según su suerte, el muchacho perdonado habla de Ilse cuando ya no está, Dov recuerda lo que se le contestó, y al caer Ilse la calle se llena de carros del Regente (`RegentWagons`). Textos 🔶.
- A.16 (historia) la llave de Bram es ahora una decisión (una de las 6 del final bueno): abrir el lazareto o dejarla por el ventanuco. Varga lleva una cinta azul como la de Kael y la Tela gris se consigue en un escondite del bosque. Arreglado: en las casas del este la tela gris se dibujaba del revés, casi negra. Prueba `lazaret_door_test`. Textos 🔶.
- A.17 La tela gris de la fiebre tiene color propio (`StylePalette.GREY_CLOTH`): antes era hueso y con la luz de la aldea se veía beige.
- A.18 Segunda capa del Paso de Hierro (`PassLife`): en el patio de armas, tiendas, mesa, muñecos de entrenar, carros y paja; rodadas en la calle y la rampa; hierba y claros en el bosque. `pass_life_test` comprueba que nada estorba el paso.
- A.19 Montaña Alta, segunda capa: ventisqueros redondeados al pie de las paredes, pinos nevados en lo alto y rampas con nieve en los lados, piedras, huellas y varas (`MountainDressing.drift`, `slope`).
- A.20 capturas nuevas de los dos actos en `docs/estilo/` (`acto1_*`, `acto2_*`) y los dos colores nuevos en la guía de estilo.
- A.21 los personajes, rehechos: cabeza y cara nuevas (nariz, ojos con blanco, orejas, bigote), pelo a mechones, ropa por capas (camisa, chaleco con cordones, esclavina, pañuelo enrollado, faja o cinturón con hebilla, faldón con pliegues), manos con dedos, botas con vuelta, hombreras de láminas, brazales con correas, cascos que dejan ver los ojos y espada con cruz y pomo. Los aldeanos, con la misma mano. Límite por cuerpo en `body_test`: 5.000 triángulos (la guía permite 8.000). Capturas: `docs/estilo/personajes_acto1.png`, `personajes_acto2.png` y `personajes_cerca.png`. Falta verlos con las animaciones de verdad, en el PC del jugador.
- A.22 Aviso del jugador (perdió contra Varga y volvió al principio): fogata nueva, «Campamento de la fortaleza», en el **patio de la guardia**, una zona nueva sin enemigos entre la fortaleza y Varga, que ahora está 24 m más al este. Sustituye a la regla anterior de «sin fogata a su puerta».
- A.23 Aviso del jugador (las puertas se abrían y algo invisible no dejaba entrar): el lazareto ya no es un bloque; tiene interior (camas, mesa de curas, brasero y un escondite) y se entra en cuanto se abren. Cerradas siguen bloqueando.
- A.24 Escenas naturales: posturas por código (`BodyActing`), gestos al hablar, caras con párpados, cejas y boca (`BodyMesh.SHAPES`), espada envainada en las conversaciones y Dov sentado en un tocón. El reparto de cada escena lo lleva `SceneCast`.
- A.25 Bram rehecho: postura propia (encorvado, brazos colgando), cada golpe animado por código (`BramMoves`), la cadena hiere justo al pasar por Kael, el grillete se ve enganchado mientras lo arrastra. Más difícil: dos golpes mortales (la fase 2 llega con el primero), espera menos, responde con un manotazo si le pegan seguido y, en la fase 2, doble vuelta de cadena.
- A.26 Fuera la plasticina: superficies con dibujo y relieve en personajes y escenarios (`Surface`, texturas de `tools/gen_surfaces.py`), muros de sillares y pinos con ramas en punta (`BranchMesh`).
- A.27 Frank rehecho: cuerpo fundido en una sola forma, pelaje rizado por capas, rulos de tirabuzón, orejas con mechones y cola a anillos (`FrankFur`).
- A.28 Acto III, paso 4: las compuertas. Cada canal tiene dos ruedas de su color; lleno, la corriente devuelve a Kael a su orilla sin daño y se lleva a los enemigos; se guarda.
- A.29 Acto III, paso 5: el ballestero. Escudo de pie que se tira de una patada (o se lo lleva el agua), virote pesado que casi rompe la guardia y una recarga larga, que es su momento débil.
- A.30 Acto III, paso 6: el zapador. Maza a dos manos con posturas propias; si falla, levanta una onda que se salta y la maza queda clavada 1,7 s.
- A.31 Acto III, paso 7: la Plaza de los Pozos. Cola con cubos ante el único pozo abierto; se apartan de Kael, hablan tres, y tras Orme la cola se deshace al descansar.
- A.32 Acto III, paso 8: la carta de la oficina de Orme. Frank la señala; se lee, se le da la vuelta y se elige guardarla o dejarla; sin Orme, al descansar se la llevan los notarios.
- A.33 Acto III, paso 9: la máquina de Orme. Dos ballestas gigantes, ariete y giro; se le gana por las patas, y el agua del patio la hace resbalar. Con la postura rota, Orme cae al alcance de Kael.
- A.34 Acto III, paso 10: Orme a pie (maza y ballesta de mano), su escena desde lo alto de la máquina y los Cuadernos de Orme 🔶. El anciano solo se corrige si Kael guardó la carta.
- A.35 Acto III, paso 11: después de Orme. Notarios en la plaza (llegan al descansar), tercera carta del Regente 🔶, Dov mirando los carros si se le dijo la verdad, y en el Paso y Alto Refugio preguntan por el agua.
- A.36 Acto III, paso 12: música de Orme (dos fases) y de la ciudad, crujido de la máquina, campana del agua (calla cuando cae Orme), voz propia de ballesteros y zapadores, y Frank comenta la ciudad.
- A.37 Acto III, paso 13: prueba completa y documentos al día. El acto se juega entero en bloques; siguiente: su arte, o el Acto IV en bloques.
- A.38 Arte del Acto III, paso 1: murallas con zócalo, pilastras, cornisa e hiedra; puertas en arco; calle de losas; y la ciudad de tejados que se ve detrás (RiverDressing).
- A.39 Arte del Acto III, pasos 2 y 3: el acueducto con su caída de agua, bordes de los canales, fuentes, bancos y macetas; los molinos son casas de vigas con ruedas que giran (casi se paran cuando cae Orme).
- A.40 Arte del Acto III, paso 4: la Plaza de los Pozos con casas habitadas (humo y velas), pozos de sillares, puestos de mercado, tilos, ropa tendida y fuente.
- A.41 Arte del Acto III, paso 5: talleres con portones, poleas, fragua, grúa, saetas y una máquina a medio hacer; la oficina de Orme por dentro (planos, libros, maqueta, catre).
- A.42 Arte del Acto III, pasos 6 y 7: la presa con el embalse a un lado y el río muy abajo al otro (compuertas que sueltan agua); el patio de Orme con torres, galería, marcas de tiro y planos.
- A.43 Arte del Acto III, paso 8: ballestero, zapador y Orme de cerca (madera de verdad en escudo, maza y ballesta; gorra, compás y regla de Orme; el delantal ya no se pincha con la túnica).
- A.44 Arte del Acto III, paso 9: luz de tarde en la ciudad, aire frío en la presa, hojas y agua en el aire, menos niebla; capturas en docs/estilo/acto3_*.png. Unos 270 dibujos y 440.000 triángulos en lo peor, medido sin tarjeta gráfica: faltan los FPS del PC.
- A.45 Acto IV en bloques, jugable de principio a fin (docs/20, pasos 1 a 14): la Frontera (zona, veterano del cordón, corneta, el Abrigo y su gente, el registro de la capital), bajar la espada, y Aren: conversación, decisión y duelo en tres fases (vida 340, postura 230, tres golpes mortales).
- A.46 Los dos finales: `StagedScene` (sacada de PrologueScene: decorado propio, cámara, subtítulos, saltar con A) → `EndingScene` → `LegendEnding` y `TrialEnding`. Los lanza `Story.play_ending`, desde `ArenYard.ended`. Al acabar: créditos (`credits.tscn`), menú, y la partida queda en la última fogata con Aren esperando.
- A.47 En una escena con decorado, `Voice.staged` hace que todos hablen como el narrador (el juego está en pausa y el reloj de las voces, parado: sin esto, el niño y el notario no llegaban a hablar).
- A.48 Falta en el Acto IV: el arte, las voces de Kokoro de las frases nuevas, y probar en el PC la dificultad de Aren (medida solo con un jugador automático), los FPS y las animaciones reales.
- A.49 Los tres primeros actos tienen relieve de verdad (docs/21): los niveles siguen pensándose sobre un plano y `Relief`/`Terrain` los posan sobre la montaña. Los patios de jefe, las casas, los canales y las fogatas se quedan en llano: ningún combate cambia de medidas.
- A.50 personajes esculpidos: caras con ojos redondos, párpados, labios, barba y pelo a mechones (HeadMesh), rasgos propios para los 25, ropa cosida y remendada, y aldeanos todos distintos (VillagerMesh). docs/21 §B.
- A.51 sonido (docs/21 §C): sonidos lejanos y eco por zona, viento de montaña, armaduras, envainar/desenvainar, caídas, puertas, papel, charcos y el corazón con poca vida. Sin oír todavía por el jugador.
- A.52 diálogos (docs/21 §C): soldados que hablan sin saber que Kael los oye, avisos de los enemigos, jefes que piden que pare, aldeanos que añaden algo si Kael se queda, un recuerdo por fogata y charlas de Kael con Frank. Prueba: dialogue_test.
- A.53 cinemáticas (docs/21 §D): prólogo versión 3 (unos 5,5 min), escenas de Varga, Ilse, Orme y Dov ampliadas, escenas nuevas en los dos finales, decorados SceneSet y fuego con shader. En una escena nadie pega a Kael y los cortes de cámara son limpios. Pruebas: prologue_test, endings_test, varga_test.
- A.54 Acto IV (docs/22): guion escena a escena y diseño inicial (alturas, luz de una sola noche, gente, sonido y 13 pasos). Nada de lo marcado 🔶 está en el juego todavía; espera el OK del jugador.
- A.55 Escenarios, segunda pasada (1): cielo con nubes que pasan (`sky_dome`), cordilleras lejanas con volumen, bosque abajo y nieve arriba (`far_peaks`, MountainRing), monte de cerca con lomos y barrancas (Terrain) y menos niebla, para que se vea lejos. Cada zona tiene su cielo en `StylePalette.SKIES`.
- A.56 Escenarios, segunda pasada (2): las paredes de roca van por estratos retranqueados con musgo o nieve en cada repisa, moles detrás y cascajo al pie (`CliffDressing`, sabe qué lado es monte por `terrain`); hay césped, helechos, arbustos, flores, brezo, hiedra y árboles de hoja (`PlantMesh`, sembrados con `LevelLayout._plant_one` y `Greenery.sow`); ramas de pino sueltas y con dientes (`BranchMesh`); cascada con poza en el bosque y cascadas heladas en los barrancos; en la aldea, muretes de piedra seca, almiares, frutales y setos. Peor vista medida: ~460 llamadas de dibujo y ~1,05 M triángulos.
- A.57 **Personajes, segunda pasada.** Cada uno lleva el equipo de su oficio colgado del cinto (cantimplora, cuerda, llaves, herramientas, cuaderno, cuchillo), y según quién sea escarcelas, rodilleras, cuello alto, una piel al hombro o la cadena del cargo. Bram es más alto y ancho; el corneta, Ilse, Orme y el zapador, más bajos (solo se ve: los golpes se miden igual). Mangas y calzas con volumen, telas y hierro menos rayados, blancos que ya no se queman. Caras con gesto propio en reposo y rostro redondo para los niños. La gente de los pueblos lleva también lo de su trabajo y camisa con cuello.
- A.58 **Diálogos y sonido, segunda pasada.** Kael y Frank hablan por el camino (`PathTalk`, diez charlas), los cinco jefes comentan el duelo (`BossTalk`), hay cascadas que rugen, crujidos, cencerros, nieve que cae y goteras, y el hierro suena al golpear armaduras. Las frases de Frank ya suenan; las demás van con subtítulo hasta generar sus voces en el PC.
- A.59 **Cinemáticas, segunda pasada.** El prólogo pasa de cinco a unos nueve minutos con seis momentos nuevos; Bram tiene escena antes de pelear; tras Varga, Ilse y Orme hay un momento de calma; y los dos finales ganan un plano. La tela gris ya no se quema en blanco al sol.
- A.60 **Las peleas, segunda pasada.** Cada enemigo se mueve a su manera mientras espera (`FightStyle`), cinco ataques nuevos con carácter, ataques que enlazan con otro a veces, frenadas suaves y cámara lenta en el golpe mortal a los jefes. Falta probar la dificultad jugando.
- A.61 **La Frontera es un puerto de montaña (Acto IV).** Se sube 15 m, del camino de los carros al patio: curvas con la caída al lado, hondonada del Pinar, fuerte en tres terrazas. Empalizada tronco a tronco, torres, carros cubiertos del Regente, tiendas que brillan por dentro, mesa y olla, marcas de tiza, vendas (y el estandarte de Aren hecho tiras). El acto pasa en una sola noche: siete luces, de la tarde al amanecer (`StylePalette.HOURS`). Las partidas guardadas en la Frontera antigua se recolocan solas.
- A.62 **Acto IV, la llegada y el Regente** (docs/22 §3.0–3.4): dos cinemáticas nuevas (la caravana y la empalizada; el Regente con su manta, junto al carro). El humo de las cocinas ya se ve. Un hombre del Alto lleva una cinta azul, el que da el alto da las gracias si Kael baja la espada, y el último en caer pide una cosa. Pisar un escalón ya no saca la espada.
- A.63 **Acto IV, el Abrigo**: Kael puede sentarse a comer (una vez; no da nada). Si suena el cuerno, las tiendas se apagan una a una. Al corneta, que tiene 17 años, no se le puede matar: suelta el cuerno y se va. Desde la última fogata se oye a alguien tararear la nana de Lira.
- A.64 **Acto IV, el Patio y los finales**: Aren y Dov pelan patatas (mandil, cuchillo y cubo). Aren sabe si Kael comió y si tocó a los suyos. El duelo empieza sin música; la fase 2 cita a Varga, Bram e Ilse; en la 3 se calla y queda una flauta. Dos puentes nuevos: la puerta de la frontera que Kael abre solo (la leyenda) y la patata que Aren le da (el juicio). Prueba nueva: `frontier_story_test`.
- A.65 **El viaje entero, comprobado**: prueba nueva `journey_test`, que recorre los cuatro niveles de verdad (cae el jefe, se abre el portón, se cruza, «Continuar» abre donde quedó, y al volver atrás el jefe no reaparece). Quitado un aviso de error al cerrar una zona. Falta que una persona lo juegue: dificultad, FPS, animaciones y voces.
- A.66 **Nadie se queda clavado**: en guardia, un enemigo ya no descansa dos veces seguidas (Aren podía quedarse quieto unos 4 s por azar).
- A.67 **El prólogo, repasado tras ver el video**: los nombres del mapa ya no tapan las respuestas de Kael; las velas tienen llama de verdad (`Campfire.candle_flame`); el cuarto de Lira tiene sus cuatro paredes; por la puerta de la ciudad se ve la calle con sus casas; y los subtítulos de las cinemáticas van dentro de la banda negra.
- A.68 **Todos caminan de verdad en las cinemáticas** (aviso del jugador: resbalaban sin mover las piernas). Paso calculado en `BodyActing` («Andar»): talón, dedos, rodilla, cadera, brazos; el pie apoyado queda clavado al suelo (`gait_test`: menos de 2 mm). Se vuelven dando pasitos, arrancan y frenan poco a poco, y las pisadas suenan cuando pisan. Kael se arrodilla con una rodilla en tierra, las faldas y mandiles siguen a las piernas, y por la capital pasea gente.
- A.69 **Todos los diálogos se oyen**: generadas las 487 voces que faltaban (ya no queda ninguna frase sin audio salvo los chillidos de Frank, que son otra cosa) con las mismas voces de Kokoro del PC, y comprobadas una a una transcribiéndolas. `gen_voices.py` admite `KOKORO_MODELS` para usar otra carpeta de modelos. `voice_test` exige ahora audio en todas.
- A.70 (PR #80, hecho en el PC del jugador) vistas ya con Mixamo, las capas de Varga, Ilse y Dov no atraviesan el cuerpo en guardia (`RibbonTail`), y `turn_test` corregida (detalle en doc 08): hecho; OK del jugador.
- A.71 (PR #80) Aviso del jugador (al continuar partida no se entendía si cargaba): pantalla de «Cargando…» con el nombre de la zona (`LoadingScreen`, `Camps.loading.open`) en Continuar, Partida nueva, Empezar de nuevo y los viajes entre actos. Y la carga del Paso baja de unos 38 s a unos 6 (`BlockBatch._shape`; detalle en doc 08). Prueba `loading_test`. OK del jugador.
- A.72 **Nadie se come el final de una frase**: las narraciones que coinciden esperan su turno (`Story._queue`), una escena deja acabar a quien estaba hablando (y repite su subtítulo), el anciano se corrige cuando el jefe termina su frase de victoria, y un quejido ya no corta lo que un jefe le está diciendo a Kael (`Voice.phrase_left`).
- A.73 **Frank ya no chilla** (aviso del jugador: agudo y molesto): voz nueva, redonda y de pecho, de unos 650 Hz de media en vez de 2.100, a la mitad de volumen y sin nada de agudos (`tools/gen_frank.py`).
- A.74 **La sospecha llega por pasos**: en el Acto I ya nadie da a entender que Kael está en el bando equivocado; todo lo que se dice es verdad pero se entiende al revés. Las dudas de Frank tras un golpe mortal empiezan en el Acto II. Frank tiene 36 frases nuevas: cinco charlas por el camino con Kael (la cocinera que le guardaba peladuras, y su continuación en la Frontera), celebra varias paradas seguidas, se asusta cuando a Kael le queda muy poca vida y se lo dice al salir vivo. docs/23 reúne los encargos de dibujos para rehacer las caras
- A.75 **Las caras de las láminas**: Kael, el Regente, Varga y Aren llevan la cara de sus dibujos (docs/23). `tools/gen_face.py` mide la cara en la lámina (frente y perfil), hace la cabeza en 3D (unos 3.500 triángulos: piel, pelo, orejas, coleta), pinta su textura y los gestos (parpadeo, cejas, boca, sonrisa); `PortraitHead` la cose al cuerpo. Dónde está cada cosa en el dibujo va en `tools/faces/<quien>.json`. Los que aún no tienen lámina siguen con la cabeza esculpida.
- A.76 **La cara de Bram**: calva, melena, barba y trenza de su lámina. `gen_face.py` tiene un modo `mane` para quien lleva el pelo y la barba rodeándole la cara.
- A.77 **La ropa de las láminas** (pedido: «trata de que se vea como una cara real»; más énfasis en el diseño): Kael, el Regente, Aren, Varga y Bram llevan puesta la ropa de su lámina de cuerpo entero, por delante y por detrás (`PaintedBody`, `tools/gen_body.py`); la capa rota de Varga es la dibujada. Fuera las piezas viejas (brazales negros, collar de Bram). Las cabezas, redondas: más anillos, la sien en curva y luz de cabeza redonda, sin cantos ni escalón en la ceja.
- A.78 **Nadie gira como un robot** (pedido): en las cinemáticas, quien cambia de rumbo anda en curva; la cabeza va primero, luego el pecho y al final los pies; si le hablan mientras anda, mira hacia allí y se vuelve al llegar.
- A.79 **Ilse, de su lámina**: cara, canas, cicatrices, trenza por encima del hombro, capa, aljaba con flechas y la cuerda de nudos. Las cabezas de todos, sin restos del papel del dibujo.
- A.80 Arreglo: al dejar la llave en el lazareto mientras alguien hablaba, la respuesta de dentro se perdía; ahora espera su turno.
- A.81 **Orme, de su lámina**: calva, bigotazo, delantal con sus herramientas, gafas de alambre y tiza en la oreja (de bulto) y su ballesta de mano. Las caras de todos, sin cortes en las sienes: cara, sien y oreja sacan el dibujo del perfil por su hondura. Gola de hierro para Varga y nuca de Ilse.
- A.82 Revisión de personajes ([docs/24](24_REVISION_DE_PERSONAJES.md)): piloto de Kael con cuerpo esculpido desde las tres vistas de su lámina y cabeza a escala y bien iluminada. **Espera la aprobación del jugador antes de tocar a los demás o pasar a main.** Originales en `docs/personajes_originales/`. Guardadas las láminas de Dov, Frank, Lira y Kael anciano.
- A.83 Kael aprobado: su acabado es el mínimo para todo el elenco. Pulido final (botas con suela, puño que rodea el mango, bufanda con física, hombros, postura con el peso en una pierna, cinta apagada). Detalle en docs/24. **Mirar en el PC**: la hoja va girada 38° respecto a la mano.
- A.84 Regente esculpido desde su lámina: hombros estrechos, algo de vientre, esclavina y túnica con caída y ribetes, cadena en 3D, anillo solo en la mano derecha, botas propias. Arreglado de paso un defecto de las caras (triángulos del revés en el carrillo) también en Kael.
- A.85 Aren esculpido: ancho y cargado de espaldas, gambesón acolchado limpio debajo del delantal, tirantes y lazada en 3D, hombrera propia y escudo sacado de la lámina (el mismo que se apoya en su patio). El escudo llega a la mano y no lo atraviesa el delantal.
- A.86 Varga esculpida: armadura por piezas (gorguera, coraza, hombreras dobles, faldones, rodilleras), embozo y capa que envuelve la espalda, fajín y cuchillos en relieve; el moño, cerrado y con pelo debajo.
- A.87 Bram esculpido: ancho, de brazos largos y manos grandes; calva, melena y barba son piezas propias con pelo de su lámina (la cabeza vieja se deformaba); mandil, tirantes cruzados, llave en relieve y grillete roto. La cara se cuadra ahora por los ojos y la boca.
- A.88 Ilse esculpida: esclavina con cuello de piel, bufanda, jubón, faldón, polainas cruzadas, trenza por delante y aljaba con flechas en la malla; la capa corta, de paño limpio. Las capas ya no pueden darse la vuelta por encima de la cabeza (`RibbonTail.MIN_DROP`).
- A.89 Orme esculpido: camisa arremangada, peto con libreta y herramientas en relieve, mandil abierto por detrás, jarro colgado y ballesta de mano de madera y acero en la malla. `gen_sculpt.py` sabe hacer tubos (`rods`).
- A.90 Dov esculpido: cabeza nueva desde su lámina (rizos con volumen, sienes canas, barba con dos mechas), chaleco, esclavina, capa larga y guantes remendados.
- A.91 Lira esculpida: melena larga con volumen, trenza con la cinta azul, chal, delantal con lazo y falda. Estatura propia (0,94).
- A.92 Kael anciano esculpido: las mismas cicatrices, coronilla despejada y coleta, manto roto en capas, bufanda deshilachada y la cinta azul desteñida en la muñeca.
- A.93 Frank rehecho desde su lámina: cara pintada con ojos de verdad que parpadean, abanicos blancos, mechones sueltos, bufanda, cuerda de la red en el tobillo, cola gorda a anillos, codos y gesto de brazos cruzados (cuando se ofende).
- A.94 Segunda fase de los personajes (docs/24): pilotos de Varga y Lira con cuello de una pieza, pelo en mechones con movimiento propio (hair_rig.gd, gen_hair.py), lazo que cuelga, manos con uñas y botas de suela entera. Kael, sin tocar, de control. Aprobados por el jugador; siguen los demás.
- A.95 **Segunda fase de personajes, todo el elenco** (aprobada por el jugador): manos, uñas, botas, cuellos de una pieza, pelo y barbas con volumen, y sin agujeros mirando desde arriba. Detalle, medidas y cómo volver atrás: docs/24.
- A.96 **Optimización de personajes**: telas, mallas y cuerpo entero se calculan menos de lejos (docs/24, «Optimización»). Quien pelea va siempre a ritmo completo.
- A.97 **Tercera fase de personajes** (pedida por el jugador): Kael sin la lámina negra junto al ojo; oreja de Aren, mandíbula de Orme y nuca de Ilse; enemigos y aldeanos con la calidad del elenco (`tools/gen_cast.py`). Detalle, coste y cómo volver atrás: docs/24.
- A.98 **Golpes de las láminas**: Aren, Varga e Ilse pelean con las posturas que pasó el jugador (`sheet_moves.gd`), y el arma llega justo cuando hiere (`sheet_moves_test`). El golpe que se aguanta se lee siempre con la espada en alto.
- A.99 Escudo nuevo del soldado con escudo (`tools/gen_guard_shield.py`), distinto del de Aren, y sujeto por su agarradera: ya no sube por encima de la cabeza en los tajos. Falta que tenga golpes propios de escudo. Detalle y foto: docs/24.
- A.100 El brazo de los aldeanos que gesticulan es el de su cuerpo, con manga y mano de verdad (`FolkArm`). Detalle y foto: docs/24.
- A.101 Dos aldeanas nuevas (`folk_woman_c`, `folk_woman_d`), sin cicatrices heredadas, y el cuello y las manos de todos los aldeanos del tono de su cara. Detalle y foto: docs/24.
- A.102 La cinta de Kael ya no se estira al correr con las animaciones de Mixamo (`RibbonTail.MAX_STRETCH`). `zone_air_test` usaba alturas del mapa antiguo y Kael caía al vacío: corregida.
- A.103 **Golpes que hieren cuando el arma llega** (`tests/strike_audit`: `WHO=bandit,varga [OUT=carpeta]`, mide a cuánto está el arma al herir; `tests/clip_reach`, cuándo llega cada animación). Tiempos `impact` corregidos en unos 30 ataques; paso corto al frente (`SheetMoves.STEP`, `BramMoves.STEP`; Bram y el zapador solo lo dan si con uno corto llegan, `STEP_REACH`: apartarse sigue sirviendo). Golpes propios del escudero (empujón, tajo por encima, estocada) y barrido bajo del lancero. Se quedan algo cortos: el manotazo de Bram desde lejos (1 m), el segundo golpe de `thrust_combo` (1 m) y el barrido del lancero (0,6 m).
- A.104 Estela de la espada en arco que se difumina (`SwordTrail`); polvo, hollín y sangre en copos blandos (`CombatFX`).
- A.105 **Revisión de los cuatro escenarios** (antes y ahora en `docs/revision_escenarios/`; fotos con `tests/tour_shot`, y `AT="x,y,z,grados;…"` para sitios sueltos): faroles de hierro y cristal, tienda de lona, cumbres lejanas sin agujas y borde del mapa que baja (`Terrain._mountains`), abetos rama a rama y sin brillo blanco, matas de invierno (`PlantMesh.Kind.TWIGS`), copos redondos, patio de Varga con sillería y niebla baja, puertas con pestillo de tablas, subtítulo que no pisa los avisos y sin matorral sobre los campamentos (`LevelLayout.CAMP_CLEAR`).
- A.106 Acto IV: noche algo más clara y el patio de Aren con losas, cobertizo, huerto, mantas a secar y banco. El centro sigue llano y libre para el duelo. Sin trofeos ni telas grises.
- A.107 **Frank duerme hecho un ovillo**: si Kael se queda junto al fuego, cabecea, baja del hombro y se tumba a su lado con la cola alrededor (`Frank.curl_up` / `wake_up`); al levantarse Kael, vuelve al hombro. Foto: `docs/revision_escenarios/frank_dormido.jpg`, con `tests/frank_sleep_shot`.
- A.108 FPS **peleando** medidos (`FIGHT=1` en `tests/perf_probe`): Paso y Frontera, tabla en docs/01. El lancero ya no se queda corto: el segundo golpe del combo y el barrido bajo llegan (`tests/strike_audit`).
- A.109 **Bram también tiene escena después** (`AfterScene`): su jergón por fuera de la puerta (`BramYard.BED_AT`, está ahí desde el principio), siete cuencos limpios, la voz del ventanuco y una niña que dice que hoy no ha cantado. Luego decide Kael con la llave, como antes. Puertas del lazareto de tablas.
- A.110 Charlas de antes con algo de vida propia: a Ilse le suben sopa y siempre llega fría; Orme ofrece agua (prepara el vaso de la escena de después). Fotos de cualquier escena de jefe: `tests/after_shot` (con `ANTES="x,z"`, la de antes).
- A.111 **Frank, más cerca de su lámina y con más vida.** Rulos como mechones con pelo y brillo (`FrankFur.ringlets`), flequillo, pelo del cuerpo en mechones, ojos con iris de verdad (`frank_eye.gdshader`), boca con lengua y dientes, abanicos que suben y bajan (`Frank.EARS`) y el índice estirado al señalar. Diez gestos nuevos (WAVE, PEEK, LOOK_HANDS, GROOM, EAT, LAUGH, SHIVER, HUG, YAWN, TILT); `Frank.LINE_POSES` ata una frase a un gesto, y si no pasa nada hace algo suyo cada 13–26 s (`FrankAdvisor._fidget`). Cuesta 0,46 ms por fotograma (antes 0,31), medido con `tests/frank_cost`. Fotos: `tests/frank_look_shot` y `tests/frank_shoulder_shot`.
- A.112 **La gente le habla a Frank** (`FrankChat`): dieciséis charlas cortas, de quince personas (el niño tiene dos), una vez cada una, si Kael se queda con ellas después de lo suyo. Tres charlas nuevas por el camino (la cuerda del tobillo, distinta según quién lo soltó; la hoja; el peso de la espada) y dos soldados de la montaña que han oído hablar del mono. 25 frases de Frank y 37 voces nuevas. Prueba `frank_chat_test`.

### Hitos cerrados, en detalle

- **Hito 4 · Pulido del combate II:**
  - Repertorio de 9 movimientos.
  - Ataques peligrosos (barrido, estocada, agarre) y pisotón hechos (OK del jugador).
  - Armas secundarias hechas (OK del jugador).
  - Técnicas Martillo y Ráfaga + desbloqueo y sistema de voces con subtítulos hechos (OK del jugador).
  - Voces generadas en local con Kokoro. Pulido fino de audio/diálogo, más adelante.
- **Hito 5 · IA inteligente y enemigos:**
  - IA que lee al jugador, pelea en grupo con turnos, patrulla y sigilo, bandido, lancero y arquero, grupo mixto.
  - Caminar agachado fabricado a partir de caminar (sin descargas).
- **Hito 6 · El loop souls**, todos hechos y probados (OK):
  - Paso 1 (vendajes), paso 2 (campamento), paso 3 (experiencia y morral).
  - Paso 4 (atributos), paso 5 (guardado), paso 6 (menú de pausa).
- **Hito 7 · Historia:**
  - Paso 1 (guion, `docs/11_GUION.md`) escrito y aprobado (OK); decisiones D18–D21 tomadas.
  - Paso 2 (textos del narrador) hecho y probado (OK).
  - Paso 3 (descripciones de objetos e inventario) hecho y probado (OK).
  - Paso 4 (escena del prólogo) hecho y probado (OK).
- **Hito 8 · Primer jefe:**
  - Paso 1 (arena, rastrillo, barra de jefa y 2 golpes mortales) hecho y probado (OK).
  - Pasos 2–3 (repertorio acrobático, cuchillos, fase 2 y voz propia) hechos y probados (OK).
  - Paso 4 (reacciones a los golpes, escena previa, música, estandarte) hecho y probado (OK).
- **Extra · Frank:**
  - Paso 1 (Frank, la red y su escena) hecho y probado (OK).
  - Paso 2 (consejos y bromas) hecho y probado (OK).
  - Paso 3 (avisos, escondites y la despensa) hecho y probado (OK).
  - Paso 4 (fruta para distraer) hecho y probado (OK).


**Prioridad del jugador (D14):** combate y movimiento pulidos y variados → historia → diseño de personajes.
El mundo: **El Paso de Hierro en bloques** (`scenes/levels/iron_pass.tscn`, escena principal; todo se construye
en `iron_pass_layout.gd`, el primer nodo, antes que Kael). El patio de pruebas (`test_level.tscn`) sigue para las
pruebas automáticas. El guardado anota el nivel: una partida de otro nivel no se carga.

## 2. Lo que funciona hoy (F5 en Godot)

**Movimiento:** correr, paso rápido con invulnerabilidad (esquiva animada según la dirección), mantener B
para esprintar, salto con margen tras la cornisa ("coyote"), cámara con SpringArm, fijar objetivo (R3) y
cambiar de objetivo con el stick derecho.

**Combate estilo Sekiro:**
- Postura (sin aguante). Guardia y **desvío** con ventana de 0,2 s que se achica si se pulsa seguido
  (castigo acumulativo, se borra a los 0,5 s o al desviar). Golpe mortal al romper la postura.
- Repertorio (datos en `game/scenes/player/moves.gd`):

| Botón (mando / teclado) | Movimiento |
|---|---|
| RB ×3 / J | Combo ligero (tres tramos del combo a una mano) |
| RT / L | Golpe pesado |
| LB+RB / K+J | Técnica equipada: Torbellino, Golpe de Martillo o Ráfaga |
| Cruceta ↑ / 3 | Cambiar de técnica (solo las desbloqueadas) |
| Cruceta ↓ / G | Frank lanza una fruta (distrae; recarga 40 s) |
| Y / F | Patada: rompe la guardia |
| B mantenido + RB | Ataque a la carrera |
| RB al final del paso | Contraataque tras esquiva |
| A + RB / Espacio + J | Ataque en salto |
| LB / K | Guardia / desvío |
| B / Shift | Paso rápido / correr |
| R3 / Tab | Fijar objetivo |
| A en el aire junto al enemigo | Pisotón (daña su postura; interrumpe el barrido) |
| B hacia el enemigo ante una estocada | Pisar la hoja (mucha postura, queda expuesto) |
| LT / Q | Arma secundaria equipada |
| X / R | Vendarse (cura 45 %; quieto y sin guardia 1,4 s; 3 vendajes) |
| Y / E junto a la fogata | Descansar (sin enemigos que te vean cerca) |
| Start / Esc | Pausa: continuar, controles, empezar de nuevo, salir |
| L3 / C | Agacharse (alterna): sigilo; por la espalda sin que te vean, ataque = golpe mortal |
| Cruceta ← → / 1, 2 | Cambiar de arma secundaria |

- **Ataques peligrosos** (aviso rojo: destello rojo en el filo, "!" rojo sobre la cabeza y sonido grave; no se
  pueden bloquear ni desviar): **barrido** (saltar), **estocada** (pisar la hoja con paso hacia él, o esquivar a un
  lado), **agarre** (esquivar o saltar). Datos en `enemies/states/attack.gd`; tipos en `HitData.Kind`.
- **Armas secundarias** (`player/tools.gd`, `weapons/`): ballesta de muñeca (10 virotes; un virote durante la
  preparación de un ataque lo interrumpe; en guardia lo bloquea), bomba de humo (3; aturde 2,6 s: ni ataca ni
  bloquea, estado `Dazed`), bomba de pólvora (3; 25 de daño y 35 de postura aunque esté en guardia, interrumpe;
  radio 2,8 m, también te daña si estás cerca). Se rellenan al reaparecer. HUD: arma y usos sobre la vida.
- **Técnicas** (`player/arts.gd`, datos en `moves.gd`): una equipada (LB+RB), cruceta ↑ cambia entre las
  desbloqueadas. Torbellino de serie; Golpe de Martillo y Ráfaga se desbloquean (en el escenario de pruebas,
  todas desde el inicio: `Player.start_with_all_arts`). La Ráfaga contra alguien en guardia provoca su contraataque.
- **Voces** (autoload `Voice`, líneas en `systems/voice_lines.gd`): esfuerzos de Kael y del soldado, frases del
  soldado (al verte, al ganarte) y del narrador al morir ("No… no fue así."), con subtítulos en español abajo al
  centro. Probabilidad y pausa por evento para no saturar; turnos para que no se pisen: cada personaje dice una
  cosa a la vez, como mucho 2 voces a la vez (gana la más importante, `EVENT_PRIORITY`) y el narrador calla al resto. Audios generados en local y gratis con **Kokoro**
  (licencia Apache 2.0) por `tools/gen_voices.py`: Kael `bm_daniel`, soldado `am_onyx`, anciano `bm_lewis`, aldeanos (una voz por persona, `NAME_VOICES`). Guion: docs/10.
- **IA que lee al jugador** (`enemies/enemy_mind.gd`): observa solo lo visible (desvíos, esquivas, guardia,
  ataques) y decide al empezar cada ataque. Desvías 3+ seguidos → retrasa golpes (espada arriba 0,25–0,5 s); 5+ →
  a veces amaga. Abusas del paso rápido → estocadas. Guardia 2 s+ → barridos y agarres. Atacas sin pausa →
  contraataca tras 2 bloqueos. Un golpe que te acierta borra la racha. F3 muestra "IA lee". Las pruebas que no
  tratan de la IA usan `mind.predictable = true` (ritmo fijo); la IA se prueba en `ai_test`.
- **Pelea en grupo** (autoload `Squad`, estado `enemies/states/circle.gd`): como en Sekiro ataca uno cada vez
  (el turno lo recibe quien más rato lleva esperando; 0,6 s de respiro entre enemigos distintos). Los demás
  esperan a 3,6 m con la guardia alta, se separan ≥75° entre ellos y rodean hacia tu espalda. Los tajos no
  hieren a compañeros. Si muere el fijado, se fija el siguiente. Arena de grupo en el escenario (x=32, 3 soldados).
  Con un solo enemigo nada cambia. Se prueba en `group_test`.
- **Sigilo** (Enemy `starts_unaware`, `patrol_points`; estados `patrol.gd` y `suspicious.gd`): sospecha 0→1 por
  vista (cono 120°, 15 m, rayo de ojos a pecho: agachado se esconde tras muros bajos; agachado cuesta más verte)
  y oído (`Player.noise_radius()`: quieto 0, agachado 1 m, andar 3, correr 6, esprintar 10, atacar 6). Solo el
  oído no pasa de 0,8 (hace falta verte, salvo a <2 m). 0,35 = "?" y va a mirar; 1 = "!" y alerta a los que
  estén a 12 m. Si te pierde 4 s, busca y vuelve a la ronda. Desprevenido no se cubre. Golpe mortal por sorpresa
  con el jugador a su espalda o costado (≤2,4 m). Agacharse: C / L3 (alterna). El soldado de práctica y los del
  grupo siguen empezando alerta. Patio de sigilo en x=-34 con 2 guardias. Se prueba en `stealth_test`;
  capturas con `tests/stealth_shot.tscn`.
- **Soldados que avisan** (Enemy `warns_first`, estado `warn.gd`; los 5 de a pie de la aldea): tranquilos en su
  puesto (`Patrol`). Al ver a Kael a ≤10 m se ponen en guardia, lo miran y dicen «¡Atrás! No te acerques a las
  casas.» (de momento solo subtítulo). Pelean (`alert()`, y avisan a los de 12 m) si Kael se acerca a <5 m, si
  sigue a ≤10 m 3 s después del aviso o si golpea. A >12 m vuelven al puesto. Se reinicia al morir o descansar
  (`respawn`). Sin golpe mortal por la espalda.
- **Aldeanos** (`scenes/props/villager.gd`, `Villager`, grupo `villagers`): 5 en la aldea, más la hija de la madre.
  No son enemigos: sin vida ni zona de golpes, no se pueden fijar y tienen colisión. A ≤4 m de Kael dicen su
  frase una sola vez por partida (Story `villager_<evento>`, se guarda); la cabeza lo mira (≤60°). Hablante
  `villager` en `VoiceLines`, con `name` por línea. De momento solo subtítulo. Tras vencer a Varga (Story
  `boss_varga`) cada uno dice una 2.ª frase una vez por partida (evento `<x>_after`, marca
  `villager_<x>_after`); si no oyó la 1.ª, dice solo la 2.ª. Antes de Varga, tras su 1.ª frase, la niña (`child`) y
  la madre dicen una frase según la promesa del prólogo (eventos `<x>_vow_stop`/`<x>_vow_end`, marca
  `villager_<x>_vow`); con «Acabaré con ellos» la niña calla y baja el dibujo. Prueba `villagers_test`.
  Gestos (#29): la barrendera barre (la escoba se balancea siempre; `BROOM_*`) y la madre tapa los ojos de su hija
  con la mano cuando Kael está a ≤7 m (`cover_eyes_of`, solo visual, no se guarda). La hija está a ~0,64 m de la madre; `villagers_test` lo vigila (#35).
  Con «Acabaré con ellos» (`vow_end`, también tras Varga) se apartan hasta 0,6 m si Kael pasa a <1,8 m y vuelven a >4 m, con un rayo contra los muros; la hija copia a la madre (#41, solo visual, no se guarda).
- **Desertor** (`scenes/props/deserter.gd`, `Deserter`, grupo `deserters`): soldado de Varga apartado al oeste de la
  aldea. No es un `Enemy` (ni `Squad`, ni bombas, ni enemigo obligatorio): maniquí con colisión y `Hurtbox`. A ≤6 m
  de Kael suelta la espada, se arrodilla y dice `soldier_surrender_1` (una vez por partida). Marcas de `Story`
  (se guardan): `deserter_surrendered`, `deserter_spared` (Kael se alejó >20 m sin golpearlo, o murió o descansó con él rendido y vivo) y `deserter_killed`.
  `Camps.reset_world()` llama a `on_world_reset`: si fue perdonado, tras descansar está junto al pozo con un cubo,
  en silencio. `Deserter.is_spared()` es la variable del final bueno (hoy no la usa nadie). Prueba `villagers_test`.
- **Ataques como datos** (`game/data/attacks/*.tres`; `scripts/combat/attack_pattern.gd` y `attack_swing.gd`): un archivo por
  ataque, que se abre y se ajusta en el editor. `AttackPattern.find(&"single")` lo pide por su nombre de archivo;
  `attack.gd` solo lo ejecuta. `attack_data_test` vigila que los datos sean lógicos y que existan todos los ataques
  que usan los enemigos.
- **Tipos de enemigo** (grupo "Tipo" en Enemy): `moveset`, `danger_moveset`, `danger_ratio`, `idle_wait`,
  `evade_chance`, `damage_scale`; la mente usa ese repertorio (`EnemyMind.configure`). Cada tipo es una escena que
  hereda de `training_soldier.tscn` y cambia esos valores, la vida, la postura y el color. **Bandido**
  (`bandit.tscn`): ataques `quick`, `flurry` (3 tajos), `lunge` (embestida: avanza hasta 1,4 m durante la
  preparación), `double`; peligrosos barrido y agarre. Esquiva (`states/evade.gd`): ve empezar tu ataque a ≤3,2 m,
  reacciona en 0,1 s, salta 2,4 m atrás o en diagonal sin que le alcancen los golpes los primeros 0,22 s, y la
  mitad de las veces embiste después. Círculo del bandido en el escenario (x=12, z=34). Se prueba en `enemy_types_test`.
  **Lancero** (`spearman.tscn`): `Mannequin.weapon = SPEAR` (lanza montada en código sobre la espada), golpe que
  llega más lejos (Hitbox más larga, `strike_distance` 2,5, `attack_range` 3,3), `spear_thrust`, `spear_swing`,
  `thrust_combo`; peligrosos estocada y barrido; `keep_away_range` 1,9: si te pegas, `Evade` hacia atrás y
  estocada (cada 2,5 s como mucho). Círculo en x=-12, z=34.
  **Arquero** (`archer.tscn`): `weapon = BOW` (arco en la mano izquierda, orientado con `BOW_GRIP` medido con
  `tests/bow_probe.gd`), pose de guardia `bow_aim`, `ranged`, `can_block = false`. Estado `Shoot`: tensa 0,95 s,
  apunta 0,6 s con destello, suelta una `Arrow` (`weapons/arrow.gd`, 26 m/s, se bloquea/desvía como un tajo; si
  estás invulnerable pasa de largo). No usa los turnos de Squad para disparar. Retrocede caminando si estás a
  <5 m; a <2,2 m, patada (`kick_push`). Campo con muro en z=50. Animaciones Longbow renombradas:
  `bow_draw`, `bow_aim`, `bow_shoot`, `bow_walk_back` (esta aún sin usar).
  En grupo, el arquero pide turno a Squad como los demás (lo tiene mientras tensa y apunta; lo suelta al
  disparar), así nunca coinciden su flecha y un tajo. Zona "GRUPO MIXTO" (x=34, z=46). `group_test` sección 4.
  Rendimiento con 9 enemigos en el escenario: 60 FPS con vsync, 223 sin él (`tests/perf_probe.tscn`).
- **Vendajes** (Player `max_bandages` 3, `bandage_heal_ratio` 0,45, señal `bandages_changed`; estado
  `player/states/heal.gd`): 1,4 s quieto y sin guardia, cura a los 0,9 s; golpe antes = no cura ni gasta;
  paso rápido para cancelar desde 1,05 s. Se reponen en `respawn()`. HUD "X Vendajes ×N" encima de la técnica.
  Sonido `bandage` (gen_sounds.py). Castigo de la IA: `Enemy._watch_player_heal()` (≤7 m, alerta, no
  predecible, nadie más atacando): toma el turno y lanza `lunge`/`quick`, o `Shoot` si es arquero.
  Animación provisional `heal` = `idle_4` (0,9→2,3 s). Se prueba en `heal_test`.
- **Campamento** (`scenes/props/campfire.gd`, `class_name Campfire`, grupo `campfires`; piezas en código:
  piedras, leños, conos de llama, luz que titila, tienda, petate, sonido `fire` en bucle). Autoload `Camps`
  (`scripts/systems/camps.gd`): `fade_to(alpha, s, texto)` y `reset_world()` (borra flechas, `Enemy.reset_to_post()`
  en todos, `Squad.reset()`). Estado `player/states/rest.gd` (3,6 s: oscurece 0,5→1,3; repone a 1,4 con
  `Campfire.rest()` = `Player.restore()` + `set_spawn()` + `reset_world()`; aclara 2,6→3,5). `Player.wants_rest()`
  va antes de la patada en `ground.gd` (ambas en Y). Muerte (`player/states/dead.gd`): fundido 2,6→3,4,
  `respawn()` + `reset_world()`. `Enemy.respawn_delay` ahora vale 0 por defecto (no reaparecen solos).
  Se prueba en `campfire_test`; capturas con `campfire_shot`.
- **Experiencia** (Player `xp` con señal `xp_changed(total, delta)`, `gain_xp`, `drop_xp`, `recover_xp`;
  `Enemy.xp_reward`, se da en `enemies/states/dead.gd`). Al morir (`player/states/dead.gd` → `drop_xp()`) se
  borra el morral anterior y, si lleva algo, aparece un `XpSatchel` (`scenes/props/xp_satchel.gd`, grupo
  `xp_satchels`) en el suelo donde cayó (`_last_floor_position` si murió en el aire). Se recoge al pasar a
  ≤1,3 m (sonido `pickup`). HUD: `xp_text()`, "+N" que se desvanece. Se prueba en `xp_test`; capturas `xp_shot`.
- **Atributos** (`scripts/components/attributes.gd`, `class_name Attributes`, hijo del Player creado en código;
  `to_dict`/`from_dict` listos para el guardado). `Player.raise_attribute()` cobra y llama a `apply_attributes()`
  (vida/postura máximas); `Player.make_hit()` aplica Fuerza y Destreza (lo usa `player/states/attack.gd`).
  Menú `scenes/ui/level_menu.gd` (`LevelMenu`, grupo `level_menu`, lo crea `Camps` y vive en `Camps.level_menu`):
  botones con foco (ui_up/ui_down/ui_accept), `ui_cancel` cierra. `rest.gd` lo abre al aclararse la pantalla y
  no termina hasta que se cierra; la cámara no gira con el menú abierto. Las pruebas que descansan cierran el
  menú con `Camps.level_menu.close()`. Se prueba en `attributes_test`; captura `level_menu_shot`.
- **Guardado** (autoload `SaveGame`, `scripts/systems/save_game.gd`; JSON en `user://save.json`): guarda xp,
  atributos, `spawn` [x, y, z, grados] y el morral. Llamadas a `SaveGame.save(player)` en `Campfire.rest()`,
  `Player.raise_attribute()`, `Player.drop_xp()` (al morir) y `Player.recover_xp()`. Carga en
  `SaveGame.on_player_ready()` (diferido desde `Player._ready`). Solo actúa si la escena actual es la
  principal (`active()`), así las pruebas que cargan el nivel no tocan la partida; `save_test` usa
  `path = "user://save_test.json"` y `force_active = true`. Para empezar de cero: borrar ese archivo.
- **Historia** (`scripts/systems/story.gd`, autoload `Story`): `act` (1–4) y narraciones ya oídas. Todas las marcas de `Story` están en `scripts/systems/story_marks.gd` (`StoryMarks`: constantes fijas y prefijos `story_`/`hint_`/`villager_`/`gate_`/`cache_`). Sus nombres no se cambian (partidas guardadas). Una marca nueva va primero ahí. Prueba: `story_test` §7.
  `Story.narrate(&"story_x")` hace hablar al anciano una sola vez por partida; `Story.death_event()` da las
  frases de muerte del acto. Se guarda en `save.json` ("story") y se reinicia en `on_player_ready`. Zonas
  `NarrationZone` (`scenes/props/narration_zone.gd`, Area3D con `event`, `size` y `act` opcional) en el
  nivel bajo el nodo `Narration`. Frases en `VoiceLines` (narrador, eventos `story_*` y `player_death_N`);
  tras cambiarlas: exportar el guion y `gen_voices.py`. Prueba `story_test`.
- **Jefes** (`Enemy.boss`, `Enemy.deathblows`): `deathblows_left`; un golpe mortal que no es el último pasa
  al estado `Rally` (de rodillas, invulnerable 2,4 s, se rehace con vida y postura llenas) y emite
  `phase_changed`; `phase()` da la fase. Un jefe vencido no vuelve con `reset_to_post`. Barra `BossBar`
  (`scenes/ui/boss_bar.gd`); el HUD no pone panel flotante a los jefes.
- **Arena de Varga** (`scenes/levels/varga_arena.gd`, `VargaArena`, grupo "arenas", en el nivel en x = 84):
  todo en código (suelo, muros, torre del rastrillo, niebla en capas, braseros, campamento a la entrada).
  `DuelTrigger` → `start_fight()` (baja el rastrillo `AnimatableBody3D`, `aggro_range` 60, barra, narración
  `story_varga_before`). `Camps.reset_world()` llama a `reset_arena()`. Al caer: `Story` "boss_varga" (se
  guarda), rastrillo arriba, narración `story_varga_after`. Varga: `scenes/enemies/varga.tscn` (hereda del
  soldado). Prueba `varga_test`; capturas `tests/arena_shot` y `tests/varga_shot`.
- **Varga, repertorio y fases**: archivos `varga_*` en `game/data/attacks/` (`AttackPattern` y `AttackSwing`), con los campos:
  `leap` (salta hacia ti y cae en el impacto), `hop` (salto atrás), `throw: N` (lanza N cuchillos en abanico
  en vez de tajar; `ThrowingKnife`, `scenes/weapons/knife.gd`, hereda de `Arrow`), `no_hit`. En `Enemy`:
  `voice` (personaje de voz), `evade_counters`, `counter_pattern`, `ranged_patterns` + `ranged_cooldown`
  (los usa `Chase` a 4,5–14 m). La fase 2 la aplica la arena (`VargaArena.PHASE_2`) al recibir
  `phase_changed`, y vuelve a la fase 1 en `reset_arena()`.
- **Reacciones a los golpes**: `PlayerHitstun.strength_of(daño, peligroso o hit.heavy)` → LIGHT/MEDIUM/HEAVY
  (umbrales 18 y 34 de daño); cada fuerza con su empujón, frenado (`BRAKE`), duración y animación; por la
  espalda no se gira. `HitData.heavy` lo ponen los ataques `leap`. Enemigos: fuera de `Attack`/`Broken`/`Rally`
  reciben `push` y `play_reaction` (hit/hit_light). Prueba `hit_react_test`.
- **Invulnerable ≠ sin cuerpo**: `Enemy.set_vulnerable(false)` quita la zona de golpes y pone `collision_layer`
  a 0 (Kael lo atraviesa), pero mantiene la colisión con el suelo. Si un enemigo cae 20 m bajo su puesto,
  vuelve a él (`FALL_LIMIT`).
- **Pausa y escenas**: el menú de pausa quita su pausa 0,08 s después de cerrarse; no lo hace si hay una
  escena en el grupo "cutscene" (si no, tras "Empezar de nuevo" el prólogo corría con el juego en marcha).
  El soldado de práctica junto al inicio tiene `aggro_range` 6 (no ataca nada más aparecer).
- **Escenas en el nivel**: base común `LevelCutscene` (`scenes/cutscenes/level_cutscene.gd`): bandas negras,
  cámara propia, HUD oculto, subtítulos propios, mantener A la salta, Kael en `Scripted`. Cada escena escribe
  `_begin()`, `_run()` (guion con `await _line(...)` / `_wait(...)`, que devuelven false si se saltó) y `_end()`
  (también al saltarla: dejarlo todo como al terminar). `VargaIntro` (`varga_intro.gd`): Varga también en
  `Scripted` (el del enemigo acepta `walk_velocity`); la lanza la arena la primera vez (`Story` "scene_varga").
  `FrankMeet` (`frank_meet.gd`): la escena de la red. Capturas `tests/varga_intro_shot`, `tests/frank_shot`.
- **Frank, el tití** (`scenes/companions/frank.gd`, `Frank`): lo crea `Player._ready` (`player.frank`), oculto.
  Modos HIDDEN / TRAPPED (sigue a la red) / GROUND / RUNNING / HOPPING / PERCHED (en el hombro: sigue al hueso
  `mixamorig_LeftArm` vía `Mannequin.bone_attachment()`, un poco hacia el cuello). Poses IDLE, CLING,
  COVER_EYES, POINT, SAD, TOUCH_CURLS… (lista completa en `Frank.Pose`). `say(evento)` = `Voice.say(&"frank", …)`. Se recoloca con
  `Story.changed` (partida nueva o cargada): `Story` "frank_met" (va con Kael) y "frank_freed" (Kael lo soltó).
  **La red** (`scenes/props/frank_snare.gd`, `FrankSnare`, en test_level junto al inicio): pide ayuda a menos de
  11 m; "Y  Soltar al tití" a menos de 2,3 m lanza `FrankMeet`; si Kael lo vio y se aleja 26 m, Frank se
  suelta solo y lo alcanza corriendo (ofendido). Chillidos: `tools/gen_frank.py` (lee `tools/voice_lines.json`;
  líneas `{id, chirp, es}` o `{id, chirp, effort}`); `gen_voices.py` salta a Frank. Prueba `frank_test`.
- **Consejos y bromas de Frank** (`scenes/companions/frank_advisor.gd`, `FrankAdvisor`, hijo de Frank:
  `frank.advisor`): escucha `state_machine.state_changed` (Heal, Rest, Dead → Ground), `bandages_changed`,
  `posture.broken` y `Voice.spoken` (kael/deathblow, narrator/story_pass_*, varga/death). Solo habla si
  Frank está PERCHED y no hay escena. `is_quiet()` (duelo con jefe activo o 25 s tras la muerte de Varga)
  calla bromas y parloteo, no pistas. Pistas por `Enemy.display_name` (`HINTS`); `respawn_event(killer,
  muertes)`. Al reaparecer espera a que calle el anciano. `frank.gesture(pose, segundos)`. Prueba
  `frank_tips_test`.
- **Avisos y hallazgos de Frank** (paso 3): `FrankAdvisor` escucha el `state_changed` de cada enemigo
  (Shoot contra Kael → warn_archer; Chase con el enemigo a la espalda de la cámara, `is_behind()` → warn_behind;
  Suspicious → warn_suspicious) y busca escondites a `HiddenCache.FIND_RANGE`. `frank.point_at(punto, s)`:
  pose POINT, se gira en el hombro hacia el objetivo. **Escondites** (`scenes/props/hidden_cache.gd`,
  `HiddenCache`: `cache_id`, `reward_xp`, `reward_item`; Story "cache_<id>"). **Puerta con pestillo**
  (`scenes/props/latched_gate.gd`, `LatchedGate`: `gate_id`, Story "gate_<id>"; puerta en el lado -Z local, que
  en el escenario mira hacia el inicio; la puerta es un `AnimatableBody3D` con `sync_to_physics = false`
  para que su colisión siga a la bisagra). Objeto clave nuevo `poacher_note`. Prueba `frank_finds_test`;
  capturas `tests/frank_finds_shot`.
- **Fruta de Frank** (paso 4; `scenes/companions/frank_throw.gd`, `FrankThrow`, `frank.thrower`; acción
  `frank_throw` = cruz abajo / G): `pick_target()` (fijado, o el más centrado delante de la cámara a 16 m o
  menos), `throw_at()` lanza `FrankFruit` (`scenes/weapons/fruit.gd`, arco sin colisiones) y al llegar:
  desprevenido → `Suspicious` hacia donde cayó (3 m detrás, al otro lado de Kael); alerta → `Dazed`
  {"seconds": 1.4} (el estado Dazed acepta ahora la duración); jefe → solo `flinch`. `cooldown_left` (40 s);
  el HUD lo muestra (`frank_text()`). `thrower.distracted` evita que Frank además avise «ha oído algo».
  En plena pelea la fruta sigue el hueso de la cabeza (`bone_attachment("mixamorig_Head")`) en el vuelo.
- **Que Frank no agobie**: `Frank.CHATTY` (comentarios de charla) + `chat_gap` (30 s mínimo entre dos; las
  pruebas lo ponen a 0). Avisos, pistas y escenas no esperan. `VoiceLines.VOLUME_DB` (Frank −7 dB).
  Chillidos: `tools/gen_frank.py` con `PITCH` 0,62 y `SOFT_CUTOFF` 3,8 kHz (`--all` para rehacerlos).
  Prueba `frank_throw_test`.
- **Enemigos intocables** (`Enemy.set_vulnerable(false)`, al rehacerse o al morir): capa de cuerpo 0 y máscara
  solo `WORLD_LAYER` (1): ni Kael choca con ellos ni ellos con Kael (antes un jefe podía quedarse de pie sobre
  él).
- **Música** (`tools/gen_music.py` → `assets/audio/music/varga_duel_1/2.wav`, bucles de 40 s a 96 ppm): la
  arena la pone en bucle (`AudioStreamWAV.LOOP_FORWARD`), cambia de pista en la fase 2 en el mismo punto
  del compás y la apaga al reiniciar o al vencer.
- **Escena del prólogo** (`scenes/cutscenes/prologue_scene.gd`, `PrologueScene`, CanvasLayer capa 70, grupo
  "cutscene"): mundo 3D propio (SubViewport `own_world_3d`) con dos decorados hechos en código (fogata en el
  origen, sala del Regente en x = 200), maniquíes quietos (`Mannequin.Weapon.NONE`, `ribbon`), cámara con
  acercamientos lentos, subtítulos propios y fundidos. Espera cada frase con `Voice.last_seconds`. La lanza
  `Story.start_if_new()` (diferido desde `Player._ready`) solo si es la escena principal y no se vio
  (`scene_prologue` en `Story`); pausa el árbol; al terminar quita la pausa y guarda. Mantener A / Start 1 s
  la salta; el menú de pausa no se abre durante una escena. El Regente es un "narrador" (voz no posicional)
  en `VoiceLines.NARRATORS`. Prueba `prologue_test`; capturas `tests/prologue_shot`.
  **Versión 2** (Hito 9, paso 2; guion "Un buen hombre"): salón con luz dorada y música cálida
  (`assets/audio/music/prologue_hall.wav` en bucle; `prologue_sting.wav`, la nota que no cuadra, en el título;
  ambas de `tools/gen_music.py`). Planos: fire, hall, regent (baja del estrado: "Levántate"), memory (decorados
  en x = 400: mercado con Lira de niña y Kael chico; habitación con la cama vacía y una tela gris en la puerta;
  tinte cálido con viñeta `_tint`, sol `_memory_sun`), kael, map (mesa con cinco fichas que se encienden al
  nombrarlas, `TOKENS`), choice, ribbon, title. **Elección** (`_choose()`, cruz/stick para cambiar, A para
  elegir; `choose(i)` para pruebas): `vow` = &"stop" / &"end", guardado en `Story` como "vow_stop" / "vow_end".
  Voz nueva **Lira** (`bf_emma`, aguda; narradora). El Regente, con menos eco y tono normal.
- **Descripciones de objetos** (`scripts/systems/item_lore.gd`, `ItemLore`): `ITEMS` (nombre, tipo, texto) y
  `ORDER`; `owned(player)` = siempre espada/cinta/vendaje + armas secundarias + técnicas desbloqueadas +
  `Player.key_items` (objetos clave, guardados en `save.json`). Se ven en Pausa → Inventario. Al añadir un arma,
  técnica u objeto: escribir su descripción (la prueba `lore_test` lo exige y revisa la guía de contenido).
- **Menú de pausa** (`scenes/ui/pause_menu.gd`, `PauseMenu`, lo crea `Camps` en `Camps.pause_menu`, capa 58,
  `PROCESS_MODE_ALWAYS`): `get_tree().paused`; páginas main/controls/confirm con botones con foco. Esc es
  "pause" y "ui_cancel" a la vez: primero vuelve atrás, en la principal cierra. Al cerrar, la pausa se quita
  0,08 s después (para que la A de "Continuar" no haga saltar). "Empezar de nuevo" = `SaveGame.erase()` +
  `reload_current_scene()` (en pruebas `reload_on_restart = false` y se mira `restart_count`). La lista de
  controles está en `PauseMenu.CONTROLS`: **actualizarla al añadir controles**. Prueba `pause_test`;
  capturas `pause_shot`.
- **Caminar agachado**: la mezcla `crouch_loco` del maniquí usa `crouch_idle` (crouching_3) y `crouch_fwd/back/left/right`.
  No hay FBX de caminar agachado: `build_anim_library.gd` los fabrica a partir de los de caminar de pie
  (`FALLBACK`) con el taller `AnimPolish` (`hips_drop` 0,36 m + `spine_pitch` 20°: rodillas dobladas con los
  pies en su sitio y tronco inclinado). Capturas: `tests/crouch_shot`. Si algún día se descargan los de Mixamo,
  quitar esos retoques de `POLISH` y medir `CROUCH_SPEEDS`.
- **Soldado de práctica:** se acerca en guardia, avisa con un destello en el filo y un "ting", 4 patrones
  normales y ~1 de cada 3 ataques peligroso,
  bloquea fuera de sus ataques, contraataca tras 3 bloqueos, retrocede si le desvían el último tajo, se
  arrodilla al romperse la postura, muere y reaparece (solo en pruebas).
- **Sensación:** hitstop, chispas, sangre mínima (configurable), temblor de cámara, estela del filo,
  reacciones según la dirección del golpe, choque de espadas que empuja a ambos.
- **Sonido:** 18 efectos sintetizados propios (desvío metálico con chirrido, bloqueo, impacto, tajos,
  postura rota, golpe mortal, destello). `tools/gen_sounds.py`.

**Animación:** maniquí Y Bot de Mixamo (cuerpo provisional, no es el diseño final de Kael) con 40
animaciones; mezcla de locomoción, guardia solo en el torso, acciones cruzadas, **paso real** (root motion)
con magnetismo de ataque, **ritmo de esgrima** (preparación lenta → impacto seco → peso), postura baja y
tajos que nacen de la cadera (taller `AnimPolish`), **apoyo de pies** con IK e inclinación en rampas.

**Rendimiento:** ~140–165 FPS en la GTX 1050 en el escenario de pruebas (objetivo mínimo: 45).

## 3. Cómo está construido (mapa rápido)

```
game/
├── scenes/characters/   mannequin.gd/.tscn (cuerpo animado, árbol de animación por código),
│                        foot_grounding.gd (apoyo de pies), sword_trail.gd (estela)
├── scenes/player/       player.gd, camera_rig.gd, moves.gd (repertorio), states/ (Ground, Sprint,
│                        Dash, Air, Attack, Block, Hitstun, Stagger, Deathblow, Dead)
├── scenes/enemies/      enemy.gd, training_soldier.tscn, states/ (Idle, Chase, Attack, Recoil, Broken, Dead)
├── scenes/ui/           hud (vida, postura, barras del enemigo, ◆ golpe mortal), debug_overlay (F3)
├── scripts/components/  health, posture, hitbox, hurtbox, hit_data
├── scripts/systems/     input_setup (controles por código), combat_fx, sfx, squad, camps
├── assets/audio/sfx/    sonidos generados
├── assets/animations/   mixamo/ (NO está en Git: licencia) + mixamo_library.res (generada)
└── tests/               pruebas automáticas y herramientas (ver §4)
tools/                   gen_test_level.py (escenario), gen_sounds.py, blender/ (experimental)
```

Autoloads (en el orden de `game/project.godot`): `InputSetup`, `DebugOverlay`, `CombatFX`, `Sfx`, `Voice`, `Squad`, `Camps`, `SaveGame`, `Story`. Capas físicas: 1 mundo, 2 jugador,
3 enemigos, 4 hurtbox jugador, 5 hurtbox enemigos.

## 4. Herramientas y comandos

Godot: `G:\Herramientas\Godot\Godot_v4.7.2-stable_win64_console.exe` (abrir el editor: `Abrir Godot.bat`).

| Para qué | Comando (desde `G:\Game\game`) |
|---|---|
| Pruebas (ejecutar SIEMPRE tras cambios) | `--headless --path . res://tests/movement_test.tscn` · `combat_test.tscn` · `moveset_test.tscn` · `camera_test.tscn` · `danger_test.tscn` · `tools_test.tscn` · `arts_test.tscn` · `voice_test.tscn` · `ai_test.tscn` · `group_test.tscn` · `stealth_test.tscn` · `enemy_types_test.tscn` · `heal_test.tscn` · `campfire_test.tscn` · `xp_test.tscn` · `attributes_test.tscn` · `save_test.tscn` · `pause_test.tscn` · `story_test.tscn` · `lore_test.tscn` · `prologue_test.tscn` · `varga_test.tscn` · `hit_react_test.tscn` · `frank_test.tscn` · `frank_tips_test.tscn` · `frank_finds_test.tscn` · `frank_throw_test.tscn` · `iron_pass_test.tscn` (el nivel: piezas, enemigos sobre suelo firme, se llega a pie a cada zona, farolillos, atajo y su puerta) · `combo_settle_test.tscn` (el soldado baja el arma tras su último golpe; la guardia corta el ataque de Kael y desvía) · `anim_audit.tscn` (con `--fixed-fps 60`) |
| Regenerar biblioteca de animaciones | `--headless --path . --script res://tests/build_anim_library.gd` |
| Medir impactos (mano / pie) | `--script res://tests/measure_swings.gd` · `measure_feet.gd` |
| Verificar el taller de animación | `--script res://tests/polish_check.gd` |
| Capturas (con ventana) | `res://tests/visual_check.tscn -- <carpeta>` · `polish_preview.tscn` · `anim_preview.tscn` · `ramp_shot.tscn` · `iron_pass_shot.tscn` (el Paso de Hierro desde 8 sitios y el mapa desde arriba) |
| Medir pies | `res://tests/feet_probe.tscn` (con ventana) |
| Regenerar escenario / sonidos | `python tools/gen_test_level.py` · `python tools/gen_sounds.py` (desde `G:\Game`) |
| Voces (tras cambiar `voice_lines.gd`) | `--headless --path . --script res://tests/export_voice_script.gd` y luego, desde `G:\Game`: `G:\Herramientas\tts\venv\Scripts\python tools/gen_voices.py` (`--all` rehace todas) |

Mixamo en un PC nuevo: ver [06_ARQUITECTURA_TECNICA](06_ARQUITECTURA_TECNICA.md) § Animaciones.
Archivos usados: Great Sword Pack + One/Two Hand Sword Combo + Sword Fight One + 4 Standing Dodge
(Y Bot, FBX Binary, With Skin, 30 fps), renombrados en minúsculas en `assets/animations/mixamo/`.

## 5. Lecciones aprendidas (evitan horas de depuración)

- **`surface_get_arrays` espera a la tarjeta gráfica** (unos 4 ms por malla, también `get_mesh_arrays`): con miles de
  piezas son decenas de segundos. Sin ventana no se nota: medir la carga siempre **con ventana**.
- **Enemigos colocados girados en el nivel**: el modelo gira *dentro* del cuerpo, así que `Enemy.face_direction`
  pasa la dirección del mundo a la del cuerpo. Sin eso, un enemigo puesto con 180° te da la espalda al pelear
  (pasó con lancero, arquero, bandido y guardias). Lo comprueba `enemy_types_test` (sección 9).
- **El modelo de Mixamo mira hacia +Z**; el nodo `YBot` está girado 180°. Cualquier código que cambie
  `_bot.basis` debe conservar ese giro (`_bot_facing`). Hay prueba automática.
- **Empujones (`push`)**: se suman solo al movimiento de cada fotograma y se restan después; si se
  acumulan en `velocity`, la patada lanza al rival 20 m. Hay prueba.
- **Pose de huesos con modificadores**: la pose ajustada (pies, IK) solo existe justo tras la señal
  `skeleton_updated`; leerla en otro momento da la pose sin ajustar.
- **Tobillo natural del Y Bot: 10,7 cm** sobre el suelo (`foot_grounding.gd`).
- **Blender cambia la orientación de los huesos al exportar FBX**: los retoques se hacen en Godot
  (`tests/anim_polish.gd`). Blender (`G:\Herramientas\Blender`) queda para modelado.
- **Hitstop**: se restaura midiendo tiempo real en `_process` (con temporizadores se quedaba en cámara lenta).
- Al editar archivos con scripts, **no abrir en modo escritura antes de leer** (se vaciaron archivos así).
- `class_name` nuevos: ejecutar una vez `--headless --editor --quit` para refrescar la caché de clases.
- Animaciones descartadas por la guía de contenido: *casting*, *spell cast*, *power up*.
- **Tiempo de juego ≠ tiempo real** en las pruebas sin ventana (0,7 s de juego ≈ 0,57 s reales). Las esperas y
  pausas del juego deben medirse en tiempo de juego (`delta`), nunca con `Time.get_ticks_msec()`.
- **Funciones anónimas de GDScript copian las variables locales**: `var n = 0; var f = func(): n += 1` nunca
  cambia `n` fuera. En pruebas, contar con variables de la clase.
- **Voz Kokoro**: las interjecciones con consonantes sueltas ("Hh!", "Nngh", "Hmph") se leen **deletreadas**
  ("eich-eich"). `gen_voices.py` lo detecta por los fonemas y se detiene. Usar "Hut!", "Huff!", "Ungh...", "Rah!".
- Entorno de voz: `G:\Herramientas\tts` (venv con `kokoro-onnx` + modelos `kokoro-v1.0.onnx` y `voices-v1.0.bin`,
  de github.com/thewh1teagle/kokoro-onnx, release model-files-v1.0). En un PC nuevo: crear el venv e instalar
  `kokoro-onnx soundfile`, y descargar esos dos archivos en `models/`.

- **Nivel construido en código**: los bordes de cajas que se tocan deben solaparse un poco; si una caja acaba
  justo donde empieza otra (la meseta y la rampa, el patio de Varga), un rayo hacia abajo en ese borde no toca
  nada y queda una "grieta". `iron_pass_test` lo detecta (búsqueda a pie por una rejilla de 1 m, con la rampa y el
  suelo de debajo como sitios distintos).

- **Clips de Mixamo con varios tajos** (`combo_one_hand`, `combo_two_hand`): si un patrón acaba a mitad del
  clip, el clip sigue hacia el tajo siguiente y parece un golpe más que nunca llega. Anotar dónde empieza cada
  tajo en `EnemyAttackState.CLIP_STRIKES`.
- **Mando o teclado**: `InputSetup.using_pad` cambia con lo último que se tocó (señal `device_changed`); los textos
  con botones usan `InputSetup.label(acción)`. Las pruebas usan InputEventAction, que no cambia el aparato.
  El ratón mueve la cámara solo con teclado y jugando (`InputSetup.playing`); velocidad y sentido, en las opciones.

## 6. Reglas del proyecto (resumen)

- El jugador no tiene experiencia: explicar en español simple. Él prueba y da OK; no se avanza de hito sin OK.
- **Contenido:** nada de magia, demonios, espíritus, no-muertos, brujería, ocultismo, "almas" ni deidades.
  **Solo enemigos humanos.** Sin mundo abierto (zonas conectadas que se desbloquean).
- Una sola dificultad: la IA debe ser lista, no tramposa. Jefes muy completos y distintos entre sí.
- Sonido: nunca audio extraído de otros juegos. Voces: Kokoro en local (`tools/gen_voices.py`, `.wav`), en inglés + subtítulos ES.
- Git: commit tras cada OK, mensajes en español, **sin ninguna mención a asistentes de IA**, correo noreply
  de GitHub. Los archivos de instrucciones de los asistentes (`CLAUDE.md`, `AGENTS.md`) están excluidos del
  repositorio (`.git/info/exclude`). Mixamo nunca se sube (licencia).
- **Rama principal protegida** (ruleset «Proteger main» en Ajustes → Rules): no se puede borrar ni recibir
  push forzado, y todo entra por PR (0 aprobaciones). Sin excepciones (*bypass*): los agentes usan la misma
  cuenta. En una emergencia, el dueño desactiva el ruleset y lo reactiva después.
- TDD: para cada ajuste medible, primero una prueba que falla; documentar en `08_MEJORAS`.

## 7. Siguiente paso recomendado

### Para retomar en una conversación nueva (2026-11-08)

**Actualización 2026-11-09 (cierre del paso 3, plan del estudio):**
- **Tutorial nuevo**: soldado de práctica a ritmo fijo, solo con golpes normales; luego el soldado del barrido,
  que solo hace barridos rojos; el bandido pasa al escondite del bosque. Carteles nuevos: patada y agacharse.
- **Avisos de las primeras veces** (`TutorialHints`, lo crea el HUD: `hud.hints`).
- **Fogatas**: la 2.ª está en el campamento de los cazadores; `VargaArena.with_campfire = false` en el Paso.
- **Pose de aguantar la espada** en lo alto (`EnemyAttackState`: `HOLD_RISE`, `HOLD_EARLIEST`, `HOLD_CREEP`
  0,005; prueba `hold_pose_test`).
- `Camps.reset_world()` también borra los proyectiles de Kael y la fruta de Frank.
- Pruebas nuevas: `tutorial_hints`, `hold_pose`, `save_iron_pass` y `respawn_clean`.
- **Ejecutor nuevo**: `bash game/tests/run_all.sh` (todas —hoy 45—, 4 a la vez, ≈ 4,5 min, termina con "N/N OK";
  encuentra solas las pruebas `*_test.tscn`). `run_all.sh rapido` lanza 6 pruebas en unos 30 s, y
  `run_all.sh ai save` solo esas dos. En otro PC: `GODOT=/ruta/a/godot bash game/tests/run_all.sh`; sin las
  animaciones de Mixamo se salta, avisando, las pruebas que las necesitan.
- **FPS del Paso** medidos con `perf_probe.tscn -- iron_pass`: la peor zona, la aldea, da 82 FPS (ver doc 01).
- Alcance congelado de la slice y lista de cambios: doc 12, §7–8. Lista de comprobación del paso 3 para
  probar con F5: doc 15, sección A.
- **Falta**: la prueba del jugador con F5 y su OK → commit. Después, los Cimientos (doc 15, B).

**Paso 6a, `.exe` de prueba (2026-11-11, en curso):**
- **Música de fondo** en el Paso (`Ambience`): `pass_explore.wav`, muy suave, y la capa `pass_tension.wav`, que
  entra cuando un enemigo cercano te descubre (`in_danger()`) y siempre en el mismo punto del compás. Calla en el
  duelo con un jefe. Las dos salen de `tools/gen_music.py`.
- **Menú principal** (`scenes/ui/main_menu.tscn`, `MainMenu`): ahora es la escena con la que arranca el juego
  (F5). Tiene Continuar (si hay partida), Partida nueva (si ya hay una, pide confirmar y la borra) y Salir, y
  muestra la versión. La pausa no se abre en el menú. **`GameInfo`** guarda `VERSION` (subirla en cada `.exe`),
  `GAME_SCENE` y `MENU_SCENE`. `SaveGame.active()` y `Story.should_play_prologue()` comparan con
  `GAME_SCENE`, no con la escena principal. Prueba `main_menu_test`.
- **Registro de errores** en el `.exe` (`debug/file_logging`): se guarda en `user://logs` (en Windows,
  `%APPDATA%\Godotpp_userdata\Hierro y Ceniza\logs`).
- **Exportación**: `game/export_presets.cfg` (Windows, todo en un `.exe`, sin las pruebas) → `build/HierroYCeniza.exe`
  (fuera de Git). **El `.exe` ya se exporta** (2026-11-11). Las plantillas oficiales de 4.7.2 (solo las de Windows) están en
  `G:\Herramientas\Godot\templates` (no en C:) y el preset las usa como `custom_template`. Para exportar, desde
  `G:\Game\game`: `Godot_v4.7.2-stable_win64_console.exe --headless --path . --export-release "Windows"
  ../build/HierroYCeniza.exe` (unos 143 MB). `build/LEEME.txt` es la hoja para los probadores y
  `docs/17_FALLOS.md`, el registro de fallos. El `.exe` no acepta una escena por la línea de órdenes: siempre
  empieza en el menú.
- **Releases de GitHub** (con el OK del jugador, 2026-11-11): la v0.9.4 está publicada como versión de prueba
  (pre-release) con el `.exe` y `LEEME_como_jugar.txt`:
  https://github.com/gonzalolavin99/hierro-y-ceniza/releases/tag/v0.9.4. Por cada `.exe` nuevo: subir
  `GameInfo.VERSION` y `application/*_version` del preset, exportar y `gh release create vX.Y.Z --prerelease`.
  descargarlas de godotengine.org, así que antes hace falta el permiso del jugador.

**Cimientos (2026-11-11, doc 15 B):**
- **Canales de sonido** (`game/default_bus_layout.tres`, `AudioMix`): Musica, Voz, Efectos y Ambiente. `Voice`
  baja la música y el ambiente 6 dB mientras alguien habla (`_update_duck`). `Sfx` usa un reproductor libre y
  nunca repite la misma variante dos veces seguidas.
- **Ambiente del Paso** (`scenes/levels/ambience.gd`, `Ambience`; sonidos de `tools/gen_ambient.py`): viento en
  bucle, que sopla más arriba; el arroyo junto al sendero del atajo (con una franja de agua de vista); pájaros
  lejanos cada 5–13 s, que callan en la fortaleza y en el duelo con un jefe; la hoguera de la ropa de la aldea crepita (sonido 3D, ~18 m, canal Ambiente;
  `IronPassLayout._fire_sound`). Prueba `audio_mix_test`.
- **Enemigos que duermen** (`Squad.update_sleep`, `Enemy.set_asleep/can_sleep`): en el Paso de Hierro
  (`Squad.sleep_distance` = 40 m), los enemigos tranquilos y lejanos se quedan con `PROCESS_MODE_DISABLED`.
  F3 muestra "Enemigos activos". La peor zona pasa de 82 a 129 FPS. Prueba `enemy_sleep_test`.
- **Esqueleto común** (`scripts/components/bones.gd`, clase `Bones`; "BoneMap" ya lo usa Godot): el código pide
  `Bones.name(&"Hips")` o `Bones.path(&"Hips")`. "mixamorig" solo aparece en esa tabla.
- **Guía de estilo** (`docs/16_GUIA_DE_ESTILO.md`) y su paleta (`StylePalette`); escena de prueba
  `tests/style_probe.tscn -- <carpeta>` (capturas en `docs/estilo/`). **Falta el OK del jugador.**
- **Hecho de otra forma (A.9, cuerpo propio)**: el cuerpo base CC0 (Quaternius) para sustituir al Y Bot. Hay que descargarlo,
  así que antes hace falta el permiso del jugador.
- Lección: `--headless --editor --quit` (para importar archivos nuevos) a veces se queda colgado; usar
  siempre `timeout 120` delante.

**Arreglos tras la 2.ª prueba del jugador (2026-11-11):**
- **La cámara ya no se mete en los muros**: el SpringArm tiene una esfera de 0,3 m (`camera_probe`). Kael no
  atravesaba la roca: `walls_test` lo empuja contra las paredes del camino de 50 maneras.
- **Escenas en el nivel**: `LevelCutscene.clear_view()` adelanta la cámara si hay un muro entre ella y lo que se
  mira. El rincón de la red de Frank es más grande (x 5,5–14, z 94–104) y la red cuelga en (10, 0, 99).
- **Soltar a Frank**: Y / E ya no da una patada junto a algo con lo que se puede interactuar
  (`Player.interaction_nearby()`, grupo "interactables", `offers_interaction()` en la red, las puertas y los
  escondites). En la escena, Kael levanta la espada y corta la cuerda (`slash_a` con `play_shaped`).
- **Golpe por la espalda**: si un enemigo desprevenido tiene a Kael a su espalda a distancia de remate, sale la
  marca roja ◆ sobre él (`hud._find_exposed_enemy`), y las 3 primeras ocasiones un aviso (`TutorialHints`
  "stealth").
- **Bram**: el cartel del lazareto dice claro que aún no está hecho (paso 5) y que se sigue hacia Varga. (2026-11: ya no hay cartel; Bram está en el lazareto, paso 5.1.)
- **Varga, conversación ampliada** (doc 11): 4 frases nuevas (`intro_1b`, `intro_2b`, `kael_scene varga_1b`,
  `varga_1c`), con la voz de Kokoro. Kael cree que ella deja morir a la gente, y su hermana murió de la fiebre.
- **Nadie se queda encima de otro**: `Enemy._slide_off_player()` y `Player._slide_off_enemy()`. Si uno queda
  apoyado en el otro, deja de chocar con él 0,35 s y resbala hacia fuera (`stack_test`).
- Las rampas de las torres entran 0,4 m en la torre (había una "grieta" en el borde).
- 36/36 pruebas OK (nuevas: `walls`, `stack`).

**Dónde quedamos (antes):** Hito 9, **paso 3** (nivel en bloques del Paso de Hierro) hecho, con los arreglos de la
primera prueba del jugador: la guardia corta cualquier ataque de Kael (no las técnicas), los soldados ya no
amagan un tercer golpe, los carteles muestran solo los botones del aparato en uso, farolillos y sendero que
guían, y la puerta atrancada del atajo en la aldea. Las 30 pruebas pasan (`bash game/tests/run_all.sh`).
**Falta:** que el jugador lo pruebe con F5 y dé el OK → entonces **commit** (nada de esto está en Git aún:
nivel nuevo, `combo_settle_test`, cambios en `attack.gd`, `input_setup.gd`, `latched_gate.gd`,
`save_game.gd`, etc.). El paso 2 (prólogo nuevo) ya está en `d9767af`; el jugador siguió adelante sin
objeciones.

**Pasos que faltan del Hito 9** (detalle en `05_ROADMAP.md` y `12_PLAN_PASO_DE_HIERRO.md`):
1. **Paso 4 — la gente de la aldea** (el siguiente): aldeanos con frases sutiles que hagan sospechar lo que
   pasa de verdad; los soldados de la aldea son **de Varga y guardan la cuarentena** (Kael cree que son
   rebeldes): primero avisan ("¡Atrás! No te acerques a las casas") y solo luego atacan; el desertor. Quitar
   el cartel provisional "(Aldeanos: paso 4)".
   **4.1 hecho** (soldados que avisan, #2): falta el OK del jugador y la voz Kokoro de `soldier_warn_1`.
   **4.2 hecho** (aldeanos con su frase, #3): falta el OK del jugador, el texto en inglés definitivo y la voz
   Kokoro de las 5 frases (`AUDIO_PENDING` en `voice_test`). Quitado el cartel provisional.
   **4.3 hecho** (el desertor, #13): falta el OK del jugador y la voz Kokoro (`soldier_surrender_1` en
   `AUDIO_PENDING`).
   **4.4 hecho** (lista de raciones en un morral junto al pozo, #14): falta el OK del jugador.
   **4.5 hecho** (2.ª frase de los aldeanos tras Varga, #15): falta el OK del jugador, el inglés definitivo y la
   voz Kokoro (5 ids `villager_*_after_1` en `AUDIO_PENDING`).
   **4.6 hecho** (la promesa cambia a la niña y la madre, #21): falta el OK del jugador, el inglés definitivo y la
   voz Kokoro (3 ids `villager_*_vow_*_1` en `AUDIO_PENDING`). Se apartan a su paso solo con «Acabaré con ellos» (#41):
   falta el OK del jugador.
   **Voces pendientes, listas para generar** (#43): el guion y el generador ya incluyen las 15 voces (soldado que
   avisa y se rinde, 13 de aldeanos). Gonzalo corre `gen_voices.py` (fila «Voces» de la tabla de comandos), escucha
   y sube los `.wav` de `soldier/` y `villager/`; luego se quitan de `AUDIO_PENDING`.
   **Gestos cotidianos (#29), parte:** barrer y tapar los ojos, hechos; falta el OK del jugador. También
   sentarse y mirar a lo lejos (`Villager.gesture`).
2. **Paso 5 — Bram**, gigante de unos 3 m (hueco ya preparado en el lazareto de la fortaleza). 5.1 hecho (quieto, sin ataques); 5.2 cámara y pies a escala hechos; 5.3 hecho (vencido, ya se guarda y no reaparece); 5.4 hecho (un barrido amplio y lento; bloquearlo castiga la postura, desviarlo funciona); ataques en `.tres`, `BossArena`, martillazo, cadena, grillete, Martillo y llave hechos (5.5–5.10); falta: el OK del jugador, su voz y sus animaciones.
3. **Paso 6b — menú y opciones completos**: hecho (`Settings`, `OptionsList`); falta el OK del jugador.
4. **Paso 7 — arte**: estilo, Kael, enemigos, jefes, Frank (mejorar su modelo), iluminación; vestir el nivel.

**Pendiente de decidir por el jugador:** ¿se mantiene la revelación final "Yo fui ese guerrero"? (ver
memoria del narrador: siempre en tercera persona hasta entonces). Pulido fino de audio y diálogo, más
adelante.

**Referencia:** los puestos de un estudio de videojuegos y quién cubre cada uno aquí están en
[13_EQUIPO_DE_UN_ESTUDIO](13_EQUIPO_DE_UN_ESTUDIO.md). La revisión de un experto por departamento
(2026-11-09: notas, problemas y recomendaciones) está en [14_REVISION_DEL_ESTUDIO](14_REVISION_DEL_ESTUDIO.md), y el plan por hito que propusieron
(**aprobado por el jugador el 2026-11-09**; el orden ya está en el roadmap) en [15_PLAN_DEL_ESTUDIO](15_PLAN_DEL_ESTUDIO.md).
Orden: cierre del paso 3 → Cimientos → `.exe` de prueba (6a) → aldeanos (4) → Bram (5) → menú completo (6b) →
arte en partes (7) → prueba final → Hitos 10–13. **El juego no se va a
vender** (proyecto personal): no se planifica marketing ni localización.
Arreglos de 2026-11-09: guardado v2 seguro (`.tmp` + `.bak`, migración, validación), técnicas bloqueadas en el
nivel real (`start_with_all_arts = false`; las técnicas se guardan) y retrasos de la IA fijos por ataque
(`AttackPattern.hold_swing`; la racha cuenta ataques, `EnemyMind.begin_attack`).

### Historial

1. **Hito 7 — historia**: borrador del guion en `docs/11_GUION.md` (OK del jugador; decisiones D18–D21 tomadas). Textos del narrador hechos (OK). Descripciones de objetos hechas (OK). Escena del prólogo hecha (OK). **Hito 7 cerrado.**
   **Hito 8** (Capitana Varga) empezado: ver `05_ROADMAP.md`. Hechos repertorio, fase 2 y voz (OK). Pulido de Varga hecho (OK). **Hito 8 cerrado.** Frank, paso 1 (crearlo, la red y su escena) hecho y probado (OK); paso 2 (consejos y bromas) hecho y probado (OK); paso 3 (avisos y hallazgos) hecho y probado (OK); paso 4 (fruta para distraer) hecho y probado (OK). Con él, Frank queda completo para el juego actual (guion §12; la carta y el registro llegarán con sus zonas).
2. **Ajustes tras la prueba del jugador (2026-11-05)**, con su OK: A / B del mando en los menús
   (`InputSetup._pad`: Godot no los trae en `ui_accept` / `ui_cancel`), pisotón más exigente (1,6 m, de cara
   al enemigo), la guardia corta los tajos ligeros en cualquier momento salvo en el impacto
   (`Attack.FREE_GUARD`), estocada del lancero apuntada y estirada a mano (`Mannequin.set_spear_thrust`,
   alcance 2,8 m = su zona de daño; captura `tests/spear_shot`), recuperación de 0,36 s tras el paso rápido
   (encadenar pasos ya no supera el trote; correr = mantener B sin soltar) y caminar agachado de verdad.
   Esquiva = **voltereta** (pedido del jugador): con dirección rueda hacia allí (se gira, también fijado),
   3,6 m en 0,68 s, invulnerable 0,36 s, recuperación 0,12 s; si venía corriendo usa la de carrera. Sin
   dirección, paso atrás. FBX descargados por el jugador: `roll_stand.fbx` ("Stand To Roll", tramo 0,85–2,0 s)
   y `roll_sprint.fbx` ("Sprinting Forward Roll", 0,45–1,17 s). Capturas: `tests/roll_shot`.
3. Pulido fino de audio y diálogo (volúmenes, mezcla, variedad), pedido por el jugador para más adelante.
