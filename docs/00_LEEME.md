# 00 · Léeme — Índice y forma de trabajo

## Documentos

| Archivo | Contenido |
|---|---|
| [01_EVALUACION_PC](01_EVALUACION_PC.md) | ¿Puede tu PC? Presupuesto de rendimiento |
| [02_MOTOR_Y_HERRAMIENTAS](02_MOTOR_Y_HERRAMIENTAS.md) | Godot, Git, Blender, fuentes de assets |
| [03_GDD](03_GDD.md) | Diseño del juego: combate, progresión, enemigos, mundo |
| [04_GUIA_DE_CONTENIDO](04_GUIA_DE_CONTENIDO.md) | Qué evitamos (magia, demonios…) y con qué lo sustituimos |
| [05_ROADMAP](05_ROADMAP.md) | Hitos con pruebas y OKs |
| [06_ARQUITECTURA_TECNICA](06_ARQUITECTURA_TECNICA.md) | Estructura del código y convenciones |
| [07_DECISIONES_PENDIENTES](07_DECISIONES_PENDIENTES.md) | Lo que necesito que decidas |
| [08_MEJORAS_FLUIDEZ_Y_ANIMACION](08_MEJORAS_FLUIDEZ_Y_ANIMACION.md) | Pulido paso a paso: qué se cambió, cómo se midió y qué probar |
| [09_ESTADO_Y_TRASPASO](09_ESTADO_Y_TRASPASO.md) | **Empezar aquí en una sesión nueva**: estado, mapa del código, comandos, lecciones |
| [10_GUION_VOCES](10_GUION_VOCES.md) | Guion para generar las voces en local con Kokoro (archivo generado, no editar a mano) |
| [11_GUION](11_GUION.md) | La historia completa: mundo, personajes, jefes, actos, pistas y los dos finales |
| [12_PLAN_PASO_DE_HIERRO](12_PLAN_PASO_DE_HIERRO.md) | Plan del Hito 9: el mapa del Paso de Hierro, sus zonas y el orden de los pasos |
| [13_EQUIPO_DE_UN_ESTUDIO](13_EQUIPO_DE_UN_ESTUDIO.md) | Departamentos y especialistas de un estudio, y quién cubre cada papel aquí |
| [14_REVISION_DEL_ESTUDIO](14_REVISION_DEL_ESTUDIO.md) | Lo que dijo un experto de cada departamento al revisar el proyecto hasta el Hito 9, paso 3 |
| [15_PLAN_DEL_ESTUDIO](15_PLAN_DEL_ESTUDIO.md) | Plan por hito de cada departamento y cuándo algo está «hecho» (aprobado) |
| [16_GUIA_DE_ESTILO](16_GUIA_DE_ESTILO.md) | Cómo debe verse todo el juego (borrador, pendiente del OK del jugador; capturas en `estilo/`) |
| [17_FALLOS](17_FALLOS.md) | Registro de fallos y opiniones de quienes prueban el `.exe` |
| [18_PLAN_MONTANA_ALTA](18_PLAN_MONTANA_ALTA.md) | Plan del Acto II: mapa, cepos, enemigos nuevos, Ilse y Dov |
| [19_PLAN_CIUDAD_DEL_RIO](19_PLAN_CIUDAD_DEL_RIO.md) | Plan del Acto III: mapa, compuertas, enemigos, Orme y la carta (construido en bloques; falta el arte) |
| [20_PLAN_LA_FRONTERA](20_PLAN_LA_FRONTERA.md) | Plan del Acto IV: la Frontera, Aren, los dos finales y los créditos (construido en bloques; falta el arte) |
| [21_PLAN_RELIEVE_Y_DETALLE](21_PLAN_RELIEVE_Y_DETALLE.md) | Relieve de los escenarios, personajes, diálogos, sonido y cinemáticas |
| [22_ACTO_IV_GUION_Y_DISENO](22_ACTO_IV_GUION_Y_DISENO.md) | Acto IV: guion escena a escena y diseño inicial (propuesta) |
| [23_ENCARGOS_DE_ARTE](23_ENCARGOS_DE_ARTE.md) | Encargos para ChatGPT: láminas de los personajes principales |
| [GLOSARIO](GLOSARIO.md) | Términos de desarrollo explicados |

## Cómo trabajamos

```
 Yo propongo / construyo  →  Tú pruebas (F5 en Godot)  →  OK  o  "cambia esto"
          ↑                                                      │
          └──────────────────────────────────────────────────────┘
```

1. **Yo** escribo código, escenas y configuración, y te explico en lenguaje simple qué hice.
2. **Tú** abres Godot, pulsas **F5** (o el botón ▶), juegas y me cuentas qué sientes.
   No necesitas saber programar: "la esquiva es muy lenta" o "no entiendo cuándo desviar"
   es exactamente el feedback que sirve.
3. Con tu **OK**, guardo el cambio en Git (punto de restauración).
4. Lo que yo no puedo hacer: crear cuentas (Adobe/Mixamo), y ver el juego en movimiento —
   para eso me describes lo que pasa o me pasas capturas/clips.

## Pruebas automáticas (TDD)

Cada mejora medible empieza con una prueba automática que reproduce el problema o fija el comportamiento esperado. Primero verificamos que falle; después hacemos el cambio y repetimos las pruebas relacionadas. Estas pruebas complementan tu revisión con F5: los números y las reglas se pueden automatizar, pero la sensación de movimiento y animación la validas tú. Los casos y resultados se anotan en `docs/08_MEJORAS_FLUIDEZ_Y_ANIMACION.md`.

## Reglas del proyecto

- No avanzamos de hito sin tu OK.
- Todo asset nuevo pasa la [guía de contenido](04_GUIA_DE_CONTENIDO.md).
- Primero que se **sienta bien** con cubos; el arte bonito va después.
