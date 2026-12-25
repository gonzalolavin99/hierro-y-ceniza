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

- Bajo la capucha del prólogo no hay rasgos (`blank`): la cara del anciano no se ve hasta el epílogo.
- Presupuesto: 5.000–9.800 triángulos por persona con todo puesto (antes 3.000–7.000). Con diez en pantalla son 100.000: el escenario ya
  dibuja 400.000–600.000. Sin medir en el PC del jugador.
- Láminas: `docs/estilo/personajes_caras.png`, `personajes_cuerpos.png` y `personajes_pueblo.png`.

## C. Diálogos y sonido · D. Cinemáticas · E. Acto IV

Se detallan al empezar cada uno.
