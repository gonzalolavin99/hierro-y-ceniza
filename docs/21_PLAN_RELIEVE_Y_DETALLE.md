# 21 · Plan: montañas de verdad, detalle, voz, cine y Acto IV

Pedido del jugador: *«que no sean tan planos… se supone que avanzamos a las montañas; ahora todo es muy lineal y plano»*. Después, sin
parar: personajes, diálogos y sonido, cinemáticas (sobre todo la primera) y el Acto IV en detalle. Un commit por paso; cada punto
terminado se prueba y pasa a `main`.

## A. Escenarios

| Paso | Qué | Estado |
|---|---|---|
| A1 | El **Relieve**: el nivel se piensa sobre un plano y se posa sobre un terreno con cuestas y curvas | ✅ |
| A2 | Acto I: garganta que serpentea y sube, aldea en bancales, bosque en ladera, fortaleza en lo alto, sendero colgado sobre el valle | ✅ |
| A3 | Acto II: el Puerto en cuesta, el Mirador colgado, puentes sobre barrancos, el pueblo en bancales y la Atalaya en la cumbre | ✅ |
| A4 | Acto III: la ciudad baja por la ladera en terrazas, calles en curva, casas colgadas del monte, y la presa entre el embalse y el valle | ✅ |
| A5 | Segunda pasada: cielo con nubes por zona y cordilleras lejanas con nieve, bosque y barrancas | ✅ |
| A6 | Segunda pasada: paredes por estratos (`CliffDressing`), plantas de verdad (`PlantMesh`), cascadas (`Waterfall`, `Icefall`), bancales, almiares y frutales | ✅ |

### Cómo funciona

- `Relief`: alturas (`climbs`), curvas (`bends`), ondulación (`rough`), ladera (`tilts`) y rellanos llanos (`pads`). `place` lleva un
  punto del plano al mundo; `plan` lo trae de vuelta. `LevelLayout._put`, `_box`, `BlockBatch` y `Occluders` lo aplican solos.
- `Terrain`: dentro de las **salas** (rectángulos por donde se anda), tierra ondulada; fuera, roca con repisas hasta las cumbres, o
  barranco donde lo diga `side`. Fino y con colisión de cerca; tosco de lejos. `terrain.gdshader` mezcla tierra, camino, hierba, roca y nieve.
- `RockMesh` (rocas talladas) y `Greenery` (hierba que se mece y pinos de ladera).
- **Lo que nunca cambia**: las medidas de los combates. Patios de jefe, casas y fogatas están en rellanos llanos.
- Partidas viejas (v2): `SaveGame` posa el sitio de aparecer sobre el terreno nuevo (v3).

## B. Personajes

| Paso | Qué | Estado |
|---|---|---|
| B1 | **Caras esculpidas** (`HeadMesh`): cuencas, pómulos, ojos redondos con párpado, iris y brillo, nariz, labios, cejas, orejas, barba y pelo a mechones; los mismos gestos de antes | ✅ |
| B2 | Rasgos propios para los 25 (`face` en `BodyMesh.LOOKS`): edad, nariz torcida, pecas, sombra de barba, ojos caídos… | ✅ |
| B3 | Ropa cosida: costuras, acolchados, remaches, remiendos, bajos deshilachados, pliegues en mangas y rodillas, suelas y mandiles con bolsillo; faldones largos por detrás para Kael y Dov (sirvieron juntos) | ✅ |
| B4 | **La gente de los pueblos** (`VillagerMesh`): mujer, hombre, anciano, niña, niño, notario y noble; cara, pelo, piel, ropa y tocado distintos para cada uno | ✅ |
| B5 | Frank: cejas de mechones y borde del párpado | ✅ |
| B6 | **Segunda pasada**: equipo de oficio al cinto (`BodyMesh.KIT`), alturas distintas (`TALL`), mangas y calzas con volumen, telas y hierro más limpios, gesto propio en reposo (`warm`) y cara redonda para los niños (`young`) | ✅ |

- Bajo la capucha del prólogo no hay rasgos (`blank`): la cara del anciano no se ve hasta el epílogo.
- Presupuesto: 5.000–9.800 triángulos por persona con todo puesto (antes 3.000–7.000). Con diez en pantalla son 100.000: el escenario ya
  dibuja 400.000–600.000. Sin medir en el PC del jugador.
- Láminas: `docs/estilo/personajes_caras.png`, `personajes_cuerpos.png` y `personajes_pueblo.png`.

## C. Diálogos y sonido

| Paso | Qué | Estado |
|---|---|---|
| C1 | **Cada zona suena a lo suyo** (`Ambience.FAR`): ráfagas, hojas, ramas, piedras que ruedan, hielo, un hacha, el cubo del pozo, martillos, puertas, lonas, cucharas. Cuenta cosas: en la aldea y en el abrigo se tose; en el Alto Refugio, nadie; en la Ciudad del Río se trabaja hasta que cae Orme | ✅ |
| C2 | **Eco de cada sitio** (`Ambience.ECHO`) y techo: dentro de una casa suena cerrado y el viento se queda fuera. La montaña tiene su propio viento, que silba | ✅ |
| C3 | **Cuerpo y armas**: hierro que tintinea al andar (quien va cubierto), envainar y desenvainar, el cuerpo que cae, escudos de madera, puertas, papel, la fogata que se aviva, charcos en los canales y el corazón de Kael con poca vida (`Heartbeat`) | ✅ |
| C4 | **Conversaciones oídas** (`Overheard`): ocho parejas de soldados hablan de sus cosas, con nombre propio y la espada guardada, hasta que ven algo. Luego Frank dice lo que piensa | ✅ |
| C5 | Lo que se les escapa: sospechan, se calman, pierden a Kael, llaman al compañero que cae. Los cuatro jefes que se vencen le piden que pare cuando le queda poca vida | ✅ |
| C6 | **Quien se queda, escucha más**: todos los aldeanos añaden algo si Kael sigue a su lado (`<evento>_more`) | ✅ |
| C7 | **Las noches**: cada fogata tiene su recuerdo del anciano (`Campfire.memory`) y, al volver a descansar, Kael habla con Frank (`CampTalk`, dos o tres por acto) | ✅ |
| C8 | **Kael y Frank hablan por el camino** (`PathTalk`): diez charlas cortas al pasar por la cascada, el puente recién arreglado, los carteles de los pozos, las huellas de los carros… No paran el juego, y con peligro se callan | ✅ |
| C9 | **Los jefes hablan en el duelo** (`BossTalk`): si Kael se venda, si para bien varios golpes, si se queda lejos y a media vida. 35 frases; ninguna avisa de un ataque | ✅ |
| C10 | **Más sonidos**: cascadas que rugen de cerca, vigas y troncos que crujen, cencerros en el Alto Refugio, nieve que cae de las ramas, goteras en la ciudad, el hierro que resuena al herir a quien lleva armadura y el equipo de Kael al correr | ✅ |

- Nada de esto es obligatorio ni corta el juego: el que corre se lo pierde, el que escucha entiende antes lo que pasa.
- 🔶 Datos nuevos de la historia: Lira decía que Kael ronca y nunca vio la nieve; el escribano copió el nombre de su madre; el albañil
  puso el último ladrillo del pozo con Orme al lado; los soldados tienen nombre (Rufo, Teo, Berto, Lino, Nuño, Iago, Marcial, Goyo…).
- Las voces nuevas van con subtítulo hasta que Gonzalo las genere con Kokoro; los chillidos de Frank ya suenan.

## D. Cinemáticas

| Paso | Qué | Estado |
|---|---|---|
| D1 | **Decorados de verdad** (`SceneSet`): los de las cinemáticas se hacen con las piezas de los niveles. Salón, capital, mercado, casa de Lira, salida a las montañas, frontera y lazareto | ✅ |
| D2 | **Prólogo, versión 3**: once momentos, unos cinco minutos y medio ([11](11_GUION.md)) | ✅ |
| D3 | **Varga, Ilse, Orme y Dov**: un plano de apertura y una conversación más honda cada uno | ✅ |
| D4 | **Los dos finales**: escenas nuevas (la medalla en la cama; la otra punta de la manta) y decorados nuevos | ✅ |
| D5 | **Fuego de verdad** (`flame.gdshader`): fogatas, braseros y las hogueras de ropa ya no son conos | ✅ |
| D6 | **Prólogo, versión 4**: el pozo, la guardia en la nieve, la pregunta del niño, las cinco siluetas, la última noche y los que vuelven del Paso. La cámara respira; hay nieve y polvo en la luz | ✅ |
| D7 | **Bram habla antes de pelear** y, tras Varga, Ilse y Orme, **un momento de calma** (`AfterScene`) | ✅ |
| D8 | **Finales**: las casas vacías (La leyenda) y la silla del Regente (El juicio) | ✅ |

- Fallos corregidos de paso: en los cortes de las escenas de los jefes la cámara se deslizaba un instante en vez de cortar,
  y un enemigo que persiguiera a Kael podía pegarle mientras hablaba. Ahora esperan quietos.
- Las frases nuevas salen con subtítulo hasta que se generen las voces en el PC (`tools/gen_voices.py`).

## E. Las peleas

Cada uno pelea como es. No cambian la vida, el daño ni los avisos: cambia cómo se mueven, qué golpes dan y cómo los enlazan.

| Paso | Qué | Estado |
|---|---|---|
| E1 | **Nadie se queda clavado** (`FightStyle`): mientras esperan, el bandido entra y sale, el lancero guarda la punta, el del escudo avanza recto, el veterano no da un paso de más, los tiradores van de lado apuntando, Varga ronda y Aren mide (y sin escudo se suelta) | ✅ |
| E2 | **Golpes propios**: el bandido entra, corta y se va; el trampero hace lo mismo y deja un cepo; el lancero da dos estocadas, o golpea con el asta, pincha y recupera su distancia; el veterano empuja y da dos tajos, el último con retraso | ✅ |
| E3 | **Enlaces**: algunos ataques siguen, a veces, con otro que le pega al personaje (el torbellino de Varga con los cuchillos; la patada de Ilse con dos flechas; la serie de Aren con el salto de Ilse). Nunca más de uno seguido, y siempre avisa | ✅ |
| E4 | **Más fluido**: al atacar andando, plantan el pie poco a poco en vez de pararse en seco; nadie repite el mismo ataque una y otra vez; el golpe mortal a un jefe se ve a cámara lenta | ✅ |

## F. Acto IV

El guion escena a escena, el mapa con sus alturas, la luz, la gente y los pasos están en [22](22_ACTO_IV_GUION_Y_DISENO.md).
