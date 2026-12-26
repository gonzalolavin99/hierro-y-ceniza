# 24 · Revisión de los personajes en 3D

Pedido del jugador: revisar todo el sistema (forma, anatomía, proporciones, texturas y animaciones), **corregir solo a Kael**,
enseñar el antes y el después y esperar su visto bueno. Los demás personajes **no se han tocado**.

Estado: **Kael aprobado por el jugador. Su resultado es el mínimo de calidad para todo el elenco.** Los demás van uno a uno, sin
parar a pedir permiso, cada uno con las proporciones de su propia lámina.

## Qué se encontró, por orden de importancia

| # | Defecto | A quién afecta | Causa | Prueba |
|---|---|---|---|---|
| 1 | Franja estirada en el costado: el dibujo se rompe al verlo de lado | Los 7 con lámina | **Confirmada.** `painted_body.gd` proyecta el frente y la espalda; la vista de perfil de la lámina no se usaba | `revision_personajes/fila_antes.jpg`, 2.ª fila |
| 2 | La cabeza se ilumina por el lado contrario al sol; de frente queda oscura y plana | Los 7 con cabeza de retrato | **Confirmada.** Los triángulos de la cabeza están cosidos al revés | Misma imagen, 3.ª y 4.ª fila: cabeza en sombra con el cuerpo a la luz |
| 3 | Cuerpo de "plasticina": tubos lisos, brazos de salchicha, falda de campana, casi todos con el mismo cuerpo | Todos | **Confirmada.** `body_mesh.gd` cose tubos redondos con las mismas medidas de base | Filas en gris; medidas de abajo |
| 4 | Cabeza grande para el cuerpo | Kael | **Confirmada**: medía 6,5 cabezas; su lámina B da unas 8 | Medidas de abajo |
| 5 | Cuello a la vista con corte recto | Kael; se aprecia también en Varga y el Regente | Confirmada en Kael; en los otros, **hipótesis** (a ojo, falta comparar con su lámina) | Fila en gris |
| 6 | Silueta que no cuenta quién es: Aren sin espalda encorvada, Bram recto y poco hondo, Regente sin caída de tela, capa de Varga separada de la espalda | Aren, Bram, Regente, Varga | **Hipótesis** por la vista de perfil; se confirma al medir cada uno contra su lámina B | Fila en gris, de perfil |
| 7 | Dov y Lira siguen con la cara y la ropa del sistema viejo | Dov, Lira | **Confirmada.** Sus láminas llegaron después; ya están guardadas | Fila en color |

## Medidas (en metros, en reposo, sin accesorios de más de una mano)

| | Alto | Cabeza | Cabezas de alto | Ancho de cabeza | Pecho (ancho × fondo) | Cintura (ancho × fondo) | Triángulos |
|---|---|---|---|---|---|---|---|
| Kael, antes | 1,853 | 0,283 | 6,5 | 0,220 | 0,382 × 0,257 | 0,343 × 0,266 | 7.938 |
| **Kael, ahora** | **1,821** | **0,238** | **7,7** | **0,185** | 0,364 × 0,351 ¹ | 0,354 × 0,349 ¹ | **14.644** |
| Regente | 1,835 | 0,265 | 6,9 | 0,232 | 0,367 × 0,252 | 0,349 × 0,266 | 7.822 |
| Aren | 1,822 | 0,256 | 7,1 | 0,223 | 0,396 × 0,263 | 0,357 × 0,273 | 7.510 |
| Varga | 1,837 | 0,260 | 7,1 | 0,209 | 0,349 × 0,245 | 0,336 × 0,266 | 7.580 |
| Bram ² | 1,786 | — ³ | — | 0,299 | 0,433 × 0,276 | 0,450 × 0,270 | 7.780 |
| Ilse | 1,844 | — ³ | — | 0,240 | 0,334 × 0,240 | 0,330 × 0,266 | 8.158 |
| Orme | 1,826 | 0,263 | 7,0 | 0,267 | 0,356 × 0,248 | 0,354 × 0,266 | 7.660 |
| Dov | 1,852 | — ³ | — | 0,237 | 0,378 × 0,262 | 0,412 × 0,338 | 7.676 |
| Lira | 1,851 | 0,283 | 6,6 | 0,233 | 0,309 × 0,292 | 0,314 × 0,266 | 6.840 |

¹ El fondo incluye los cabos de la bufanda que cuelgan por la espalda; sin ellos son unos 0,30 y 0,27.
² Medida del modelo antes del aumento que le da el juego para que mida unos 3 m.
³ No medible: la barba, el pelo o la trenza llegan más abajo que la barbilla.

Los huesos son los mismos para todos (hombro a hombro 0,360; codo a muñeca 0,270; cadera a rodilla 0,420; rodilla a tobillo
0,423). Las medidas se tomaron con el esqueleto de sustitución; el de Mixamo solo está en el PC del jugador.

## Qué cambia en Kael

- **Cuerpo nuevo**, hecho con cortes: el ancho sale del dibujo de frente y el fondo del dibujo de perfil. Cada punto se pinta con
  la vista que lo ve de verdad; lo tapado se completa con tela vecina. No es la lámina proyectada sobre un muñeco.
- Bufanda con pliegues y cabos sueltos, faldón partido y con forro, antebrazos con forma, vendas, cinta azul y botas con hebillas.
- **Cabeza**: a la escala de su lámina, bien iluminada, sin el cuello cortado, sin motas en la coleta.
- **No cambian**: huesos, animaciones, colisiones, espada, Frank ni la cinta del juego.
- La lámina B **no** tiene hombrera derecha, así que no se le ha puesto.

Coste: unos 6.700 triángulos más, solo en Kael. Supera el límite de 8.000 que teníamos para personajes y queda bajo el de 15.000
de los jefes. Falta medir los FPS en el PC del jugador.

## El pulido de Kael (después de su aprobación)

| Punto | Qué se hizo |
|---|---|
| Pies y botas | Pie más estrecho y corto, con eje curvo; suela aparte que asoma, con tacón, puente y punta levantada; la caña baja hasta el talón |
| Manos y agarre | Palma, nudillos y dedos que se afinan. El puño se calcula **alrededor del mango**: la espada cruza la palma y los dedos la rodean |
| Cabos de la bufanda | Dejan de ir pegados al cuerpo: cuelgan con física (`RibbonTail`), con grosor, dos caras y pliegue; reaccionan al andar y al agacharse |
| Hombros | Manga con cabeza redonda, sin el corte plano; espalda del chaleco limpia debajo de los cabos |
| Reposo | El peso va a una pierna, la cadera sube de ese lado, los hombros compensan y la otra rodilla afloja (`BodyActing._stand`, con un carácter por personaje en `BEARINGS`) |
| Cinta | Azul de lino lavado, apagado, con tres vueltas y nudo |

**Por comprobar en el PC del jugador:** para que la mano agarre de verdad, la hoja va girada 38° respecto a la mano (antes salía
recta, como una prolongación de los dedos). Con las animaciones de Mixamo hay que mirar que los tajos sigan viéndose bien. El
ángulo está en `SculptedBody.grip` y en `GRIP` de `tools/gen_sculpt.py`. El daño no depende de la hoja, así que los golpes aciertan igual.

## Lo que todavía no es perfecto

- El corte del pelo sobre la sien y algún mechón de la frente se ven recortados muy de cerca.
- Al doblar mucho la rodilla, la caña de la bota se separa un poco de la pierna.
- El paso, la guardia y la rodilla en tierra se han probado en poses fijas. Las animaciones reales de Mixamo hay que verlas en el PC.

## Qué se haría con cada uno, si se aprueba

| Personaje | Cambio (ya hecho) | Cómo se comprueba |
|---|---|---|
| Todos los de retrato | Dar la vuelta a los triángulos de la cabeza (`outward`) | Gris: la luz cae del mismo lado que en el cuerpo |
| Regente | Hombros estrechos, algo de vientre, caída del manto y la túnica | Silueta contra `regent_b` |
| Aren | Ancho, espalda encorvada; delantal que no cruce el escudo; agarre izquierdo | Perfil contra `aren_b`; guardia con escudo |
| Varga | Capa pegada a los hombros y unida a la espalda; armadura continua | Perfil contra `varga_b`; estocada |
| Bram | Más espalda y vientre, manos grandes, brazos largos, encorvado, cadena en la muñeca | Perfil contra `bram_b`; cadenazo |
| Ilse | Capa y carcaj desde su perfil; mechón gris | `ilse_b`; tensar el arco |
| Orme | Costado y delantal desde su perfil | `orme_b`; golpe de martillo |
| Kael anciano | Cara y cuerpo nuevos desde su lámina: capa rota, encorvado, coleta blanca y la misma cinta azul ya desteñida | `old_kael_*`; no se ve hasta el epílogo |
| Dov, Lira, Frank | Cara y cuerpo nuevos desde sus láminas; gestos de Frank | `dov_*`, `lira_*`, `frank_*` |

## El resto del elenco: hecho

Mismo método que Kael, cada uno con las medidas de **su** lámina B (no se reutilizan las de Kael). Límite: 15.000 triángulos.

| Personaje | Triángulos | Lo suyo | Alto (Kael = 1) |
|---|---|---|---|
| Regente | ver A.84 | Manto largo, porte recto, cara cuidada | 1,04 |
| Aren | 13.814 | Ancho, delantal de herrero, escudo | 1,03 |
| Varga | 14.942 | Capa unida a la espalda, armadura continua | 1,02 |
| Bram | 10.456 | Espalda y vientre grandes, melena y barba con volumen, cadena | 1,08 |
| Ilse | 14.854 | Capa, carcaj con flechas, trenza | 0,95 |
| Orme | 12.506 | Mandil abierto por detrás, herramientas, ballesta de mano | 0,95 |
| Dov | menos de 15.000 | Rizos, esclavina, capa larga, guantes remendados | 0,98 |
| Lira | 11.600 | Melena larga, trenza con cinta, chal, delantal con lazo | 0,94 |
| Kael anciano | 14.692 | Mismas cicatrices, coronilla despejada, manto roto, cinta desteñida | 0,98 |
| Frank | 98.754 (antes 59.804) | Cara de su lámina, abanicos blancos, bufanda, cuerda en el tobillo, codos y gesto de brazos cruzados | — |

Comparativas: `docs/revision_personajes/<quien>_{cuerpo,gris,cara,poses,juego,detalles}.jpg` (Frank: `cuerpo, cara, gestos, juego`).

**Aproximaciones y restos conocidos.** Lo que tapan los brazos en la lámina se rellena con tela de al lado; en la melena de Lira se nota
un corte de costado, muy de cerca. Kael anciano va menos encorvado que en su lámina (la postura la pone la animación). Sin comprobar aquí: las animaciones reales de Mixamo y los FPS en el PC del jugador.

### Frank, segunda pasada (2026-12-26)

Fotos: `revision_personajes/frank_antes_ahora.jpg` y `frank_gestos_nuevos.jpg`. **Espera la opinión del jugador.**

| Punto | Antes | Ahora |
|---|---|---|
| Rulos | Tubos lisos, como fideos, y la cabeza plana | Mechones con pelo, brillo y punta; dos pisos en la coronilla y flequillo |
| Ojos | Iris liso y pupila con picos | Ámbar con rayitas, borde oscuro, sombra del párpado y dos brillos |
| Pelo del cuerpo | Granulado, con pocos mechones | Mechones ondulados por encima, sobre todo en patas y espalda |
| Boca | Un óvalo oscuro | Hueco, lengua y dientes de arriba |
| Orejas | Quietas | Suben, caen y dan tirones según lo que siente |
| Manos | Señalaba con la mano abierta | Señala con el índice |

**Se queda corto respecto a la lámina:** el pelo del lomo es menos rizado y la bufanda, más lisa.

## Segunda fase: pilotos de Varga y Lira (aprobados por el jugador)

Kael **no se ha tocado**: sirve de control. Los demás tampoco. Fotos: `revision_personajes/fase2_<quien>_cabeza.jpg` y `_cuerpo.jpg`.

| Punto | Causa encontrada | Qué se hizo |
|---|---|---|
| Cuello | La cabeza se cortaba en la mandíbula y el cuello era un tubo aparte, de otro color. En Lira, el trozo de atrás era pelo pintado | `gen_face.py` (`neck_mesh`): el cuello es de la misma pieza que la cabeza, con su piel, y se dobla entre cabeza, cuello y pecho sin separarse |
| Frente de Lira | La malla de la cara acababa en un canto a la altura del pelo | `forehead`: la frente sigue, redonda, por debajo del pelo |
| Pelo | Una cáscara lisa con el dibujo pegado: sin volumen y rígida | `gen_hair.py`: mechones con grosor, en capas. Lira: melena de cuatro capas, trenza de tres cabos y cinta. Varga: pelo hacia atrás y moño con vueltas y puntas quemadas |
| Movimiento del pelo | No existía | `hair_rig.gd`: huesos propios `Hair_*` y el muelle del motor (`SpringBoneSimulator3D`); no se mete en los hombros |
| Ropa | El lazo del mandil era pintura; el chal tenía cantos en los hombros | Las dos tiras del lazo cuelgan y se mueven (`RibbonTail`, como los cabos de Kael); hombros del chal redondeados |
| Manos | Rayas oscuras entre los dedos (sombras del dibujo) y sin uñas | Piel limpia, pliegues en los nudillos y uñas con bulto |
| Botas | Puntera abierta y suela a trozos | Suela entera alrededor del pie, sin huecos; puntera y talón cerrados |

**No cambian**: identidad, proporciones, huesos de siempre (los del pelo van detrás), animaciones, colisiones ni agarre de la espada.

### Lo que cuesta

| | Triángulos antes | Ahora | Piezas que se dibujan, antes | Ahora | Memoria de vídeo |
|---|---|---|---|---|---|
| Kael (control) | 14.830 | 14.830 | 12 | 12 | igual |
| Varga | 15.194 | 20.614 | 9 | 12 | +5 MB |
| Lira | 11.508 | 25.766 | 6 | 15 | +7 MB |

Cálculo por personaje y fotograma, sin dibujar (máquina de pruebas): Kael 0,6 ms antes y ahora; Varga 0,5 ms antes y ahora; Lira 0,1 → 0,6 ms
(como Kael). Sin tarjeta gráfica, dibujar cuatro Varga tarda 1,5 veces más, y cuatro Lira, 2,7: por eso el aumento se reserva a quien sale de cerca.
Los FPS de verdad **solo se pueden medir en el PC del jugador**: aquí no hay tarjeta gráfica. En su PC: `res://tests/perf_probe.tscn`.

### Lo que todavía no es perfecto

- Costado del mandil de Lira: queda un corte suave en el dibujo a la altura de la mano (la mano lo tapaba en la lámina).
- Varga: se adivina la línea entre la barba rapada y el cuello, y la tela de su hombro izquierdo está estirada (ya estaba).
- El paso y los ataques de verdad (Mixamo) no se han visto aquí: solo con el esqueleto de sustitución.

### Repetir o volver atrás

Orden: `gen_face.py` → `gen_sculpt.py` → `gen_hair.py` (`tools/hair/<quien>.json`). Prueba: `res://tests/hair_test.tscn`.
Los modelos de antes están en `docs/personajes_originales/modelos/fase1/`: copiar `<quien>_cara.*` sobre `game/assets/faces/`,
`<quien>_cuerpo*.json/png` sobre `game/assets/sculpts/`, `<quien>_cara_receta.json` sobre `tools/faces/`, `<quien>_cuerpo_receta.json` sobre `tools/sculpt/`, y borrar `game/assets/hair/<quien>*`.

## Segunda fase: el resto del elenco

Con los pilotos aprobados, lo mismo en Kael, Regente, Aren, Bram, Ilse, Orme, Dov y Kael anciano. Fotos: `revision_personajes/fase2_<quien>_*.jpg`.

| Punto | Qué se hizo | Quién |
|---|---|---|
| Manos y botas | `"fine"`: piel limpia, nudillos, uñas; suela y puntera enteras. `"glove"`: dónde acaba la tela, para no borrar vendas, guantes ni mitones. `"ring"`: el anillo del Regente se conserva | Los ocho |
| Cuello | `neck_mesh`: de una pieza con la cabeza | Regente, Aren, Orme, Dov, Kael anciano |
| Pelo y barba con volumen | Melena, barba y trenza de Bram; trenza de Ilse; rizos y barba de Dov; barba y bigote de Aren; coleta de los dos Kael y barba del anciano | Kael, Aren, Bram, Ilse, Dov, Kael anciano |
| Agujeros vistos desde arriba | Hombros cerrados (todos los `arm_*` y `cap*`), `"close"` en la coronilla de Bram y `"floor"`: tela oscura entre la garganta y el cuello de la ropa | Todos |

El Regente y Orme siguen con su pelo de antes: es corto y pegado, y no gana con mechones.

### Triángulos del pelo

Bram 16.670 · Dov 14.814 · Aren 6.640 · Kael anciano 6.414 · Varga 4.380 · Ilse 3.584 · Kael 1.686. De lejos bajan solos (abajo).

### Optimización

Milisegundos de cálculo por personaje y fotograma, sin dibujar, en la máquina de pruebas:

| | Al empezar | Ahora, de cerca | Ahora, de lejos y sin pelear |
|---|---|---|---|
| Kael | 0,58 | 0,26 | 0,10 |
| Varga | 0,50 | 0,26 | 0,10 |
| Lira | 0,62 | 0,31 | 0,13 |
| Bram | sin medir | 0,17 | 0,06 |

- **Telas** (`ribbon_tail.gd`): 90 pasos por segundo como mucho, y 22 a más de 16 m o a la espalda de la cámara.
- **Mallas** (`far_mesh.gd`): versiones más ligeras para lejos, que elige el motor. Lira: 25.766 triángulos a 2 m, 12.414 a 10 m, 10.048 a 20 m.
- **Cuerpo entero** (`mannequin.gd`, `_rest_far`): quien no pelea y está a más de 16 m, o detrás de la cámara, se mueve a 20 pasos por segundo. En guardia o peleando, nunca: los golpes no cambian.
- **Texturas de las caras**: comprimidas y con versiones pequeñas para lejos.

Los FPS de verdad siguen sin medirse: aquí no hay tarjeta gráfica. En el PC del jugador: `res://tests/perf_probe.tscn`.

### Lo que todavía no es perfecto

Lo que estaba aquí (oreja de Aren, mandíbula de Orme, nuca de Ilse y la lámina negra junto al ojo de Kael) está corregido en la tercera fase.

## Tercera fase: retoques, enemigos, aldeanos y golpes

Fotos: `revision_personajes/fase3_enemigos.jpg` y `fase3_aldeanos.jpg`.

**Retoques del elenco.** Opciones nuevas de los generadores:

| Opción | Dónde | Para qué |
|---|---|---|
| `bare`, `forehead` | `gen_face.py` | Sien y frente de piel limpia, para que el pelo lo pongan los mechones de bulto |
| `own_sides`, `ear_out` | `gen_face.py` | Cada lado de la cara con su dibujo, y cuánto sale la oreja (Aren) |
| `jaw_up` | `gen_face.py` | Curva de la mandíbula (Orme) |
| `forelocks`, `calm` | `gen_hair.py` | Mechones de la frente en 3D, y cuánto se alisan (Kael) |
| `gather` | `gen_hair.py` | Recoge el pelo de la nuca en la trenza (Ilse) |

**Enemigos y aldeanos** (`tools/gen_cast.py`, recetas en `tools/cast/`). No tienen lámina: la cara es mezcla de dos del elenco (forma y pintura por
separado) y el cuerpo, uno del elenco con otras telas, colores, piezas quitadas y su casco o gorro. Los aldeanos (`folk_*`) no usan esqueleto: se
guardan ya posados en `game/assets/folk/` y los monta `folk_body.gd`, que varía tono de ropa y piel y medidas de la cabeza.

Coste en el Paso (22 enemigos, 6 aldeanos), antes de la segunda fase → ahora: peor momento 632 → 652 llamadas de dibujo, 1,52 → 1,38 millones de
triángulos, texturas 49 → 93 MB.

**Golpes de las láminas de posturas** (`sheet_moves.gd`). Aren: empujón de escudo, tajo por encima, estocada y mandoble a dos manos. Varga: estocada a
fondo, tajo de arriba, salto y guadaña. Ilse: dos flechas en cuclillas, deja el cepo rodilla en tierra y esquiva echándose atrás. Bram ya tenía los suyos
(`bram_moves.gd`). Tiempos y daños no cambian; las series rápidas siguen con las animaciones descargadas. `BLADE` en una postura dice adónde apunta la espada.
`sheet_moves_test` comprueba que el arma está tocando a Kael en el momento en que lo hiere.

### Volver atrás

Enemigo: borrar `game/assets/sculpts/<quien>*` y `game/assets/faces/<quien>.*`. Aldeanos: `FolkBody.enabled = false`. Golpes: quitar la entrada de `SheetMoves.WHO`.

### Lo que todavía no es perfecto

- Las aldeanas comparten dos caras: varían en tono, medidas y ropa, pero se parecen. El Paso entero solo tiene seis aldeanos.
- Cómo se enlazan estos golpes con las animaciones de Mixamo hay que verlo en el PC.

## Cuarta fase: el escudo del soldado

`tools/gen_guard_shield.py` (numpy y Pillow) hace el escudo de `shield_guard`: cinco tablas desiguales con pintura pizarra gastada, una cambiada y
atada con cuerda, cantos y flejes de hierro y una placa en punta. Es más alto y tosco que el de Aren. 2.790 triángulos. Antes y después:
`revision_personajes/fase4_escudo.jpg`. Con las animaciones de Mixamo (`res://tests/shield_shot.tscn`) ya no sube por encima de la cabeza
(`ShieldHolder.highest`) ni lo atraviesa el faldón.

**Falta:** sus golpes son los de espada a dos manos, y el «escudazo» es una patada cuya pierna cruza la tabla. Necesita golpes propios.
Volver atrás: borrar `game/assets/sculpts/guard_shield*` y, en `Outfit._shield`, usar `own` solo con Aren.

## Cuarta fase: el brazo que gesticula

La madre que tapa los ojos a la niña y el hombre que se hace visera usan ya el brazo de su propio cuerpo (`folk_arm.gd`): la misma manga y la misma
mano, doblado por hombro, codo y muñeca, sin que se abra la axila. En reposo junta las manos, como el resto. Las articulaciones van en
`game/assets/folk/*.json` (`arms`, las escribe `gen_cast.py`). Antes y después: `revision_personajes/fase4_brazo.jpg`; se repite con
`res://tests/gesture_shot.tscn`. Con `FolkBody.enabled = false` vuelve el sencillo.

## Cuarta fase: dos aldeanas más, y la piel del mismo tono

Ya son cuatro mujeres: `folk_woman_c` (curtida, cara ancha) y `folk_woman_d` (mayor, canosa, con capucha). En `gen_cast.py`:
- Las tres cicatrices de Ilse ya no se heredan (`healed`): su sitio lo ocupa la otra mejilla en espejo. Rehechas también `folk_woman_a`, `folk_woman_b` y la niña.
- Con `"skin_safe": true` en `hair`, teñir el pelo no mancha la piel.
- El cuello y las manos van del tono de la cara (`bare`, `skin` en los `.json`): la ropa se tiñe por un lado y la piel por otro, en los puntos de la malla.
- La capucha de un aldeano gira entera con la cabeza: antes, partida, se le veían rendijas.

Foto: `revision_personajes/fase4_aldeanas.jpg`; se repite con `GUISE=woman OUT=<carpeta> godot --path game res://tests/folk_shot.tscn`.
**Falta:** de cerca aún se nota la junta del pelo en la sien, y las cuatro se parecen porque parten de Ilse y Lira.

## Cómo repetirlo

```
python tools/gen_sculpt.py kael                     # cuerpo: tools/sculpt/kael.json + lámina B
WHO=kael OUT=<carpeta> TAG=ahora_ godot --path game res://tests/character_sheet.tscn          # fotos y medidas
WHO=kael OUT=<carpeta> TAG=antes_ OLD=1 godot --path game res://tests/character_sheet.tscn    # el cuerpo de antes
WHO=kael,regent,aren,varga,bram,ilse,orme,dov,lira LINE=1 OLD=1 OUT=<carpeta> TAG=antes_ godot --path game res://tests/character_sheet.tscn
```

`gen_sculpt.py` necesita numpy y OpenCV; el juego no.

## Cómo volver atrás

1. Solo el cuerpo: en `game/scenes/characters/sculpted_body.gd`, poner `enabled` en `false`.
2. Todo: copiar `docs/personajes_originales/modelos/kael/cabeza.json` y `cabeza.png` sobre `game/assets/faces/kael.json` y
   `kael.png`, y borrar `game/assets/sculpts/kael.*`.

Con cualquier otro es igual: borrar `game/assets/sculpts/<quien>*` devuelve el cuerpo de antes; en Dov, Lira y Kael anciano, borrar también
`game/assets/faces/<quien>.*` (no tenían cabeza de lámina). Frank: copiar los tres `frank*.txt` de `docs/personajes_originales/generadores/`.

Los modelos y generadores originales de todos están en `docs/personajes_originales/`.

## Archivos

Nuevos: `tools/gen_sculpt.py`, `tools/sculpt/kael.json`, `game/assets/sculpts/kael.*`,
`game/scenes/characters/sculpted_body.gd`, `game/tests/character_sheet.*`.
Cambiados: `body_mesh.gd`, `portrait_head.gd`, `tools/gen_face.py`, `tools/faces/kael.json`, `game/assets/faces/kael.*`,
`game/tests/body_test.gd`.
