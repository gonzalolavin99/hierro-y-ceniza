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
un corte de costado, muy de cerca. Kael anciano va menos encorvado que en su lámina (la postura la pone la animación). El gesto «dormido
hecho un ovillo» de Frank es de momento una cabezada sentado. Sin comprobar aquí: las animaciones reales de Mixamo y los FPS en el PC del jugador.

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
