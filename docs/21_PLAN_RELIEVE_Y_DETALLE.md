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

## B. Personajes · C. Diálogos y sonido · D. Cinemáticas · E. Acto IV

Se detallan al empezar cada uno.
