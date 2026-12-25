---
name: revisar-personajes
description: Audita la anatomía, siluetas, ropa, escala, materiales y deformaciones de personajes 3D del juego. Compara renders con referencias y prepara una corrección piloto.
disable-model-invocation: true
---

# Revisión de personajes

Trabaja en español y usa las indicaciones adicionales del usuario. Por defecto audita el conjunto y corrige solo una copia de Kael. Si se pide solo diagnóstico, no modifiques personajes.

## Ubicar el origen

1. Lee las instrucciones del repositorio y localiza motor, unidades, scripts de generación, fuentes 3D, atlas, esqueletos, animaciones, exportadores, importadores y escena que crea las capturas. Traza el recorrido real desde la fuente hasta el modelo en juego. Indica rutas y símbolos concretos. Distingue mallas hechas a mano, procedurales, proyecciones de imágenes y piezas reutilizadas según la evidencia. No asumas Blender ni un motor concreto.
2. Usa las láminas A para identidad facial y B para silueta y proporciones. Prefiere versiones aprobadas, especialmente Varga y Orme v2. La captura del juego es la línea base. Si falta una referencia, identifícala y continúa con lo disponible. No proyectes la lámina completa como textura sobre un volumen genérico.
3. Conserva originales, cambios locales y ajustes de importación. Usa copias y salidas separadas. Evita instalaciones, envíos de archivos y modificaciones globales. Si hay un generador compartido, prueba con un parámetro local por personaje.

## Medir antes de editar

- Genera una alineación conjunta con pies sobre el mismo plano, misma cámara ortográfica y misma escala mundial. Desactiva el encuadre automático por modelo. Además produce vistas individuales frontal, perfil, espalda y tres cuartos con postura e iluminación constantes. Repite el perfil y tres cuartos con material gris mate uniforme sin texturas ni mapas de normales. Añade vista de malla si es posible.
- Mide en coordenadas mundiales con pose neutra. Registra altura de suelo a coronilla, coronilla a mentón sin pelo ni barba, altura dividida por cabeza, ancho de hombros sin armadura, profundidad de tórax y pelvis, longitud de cuello visible y posición de hombros, codos, muñecas y rodillas. Usa puntos anatómicos o huesos validados. Excluye accesorios. Declara las aproximaciones y deja sin dato lo que no puedas medir. Una caja envolvente que incluye capa o escudo no mide anatomía.
- Compara cada silueta con su propia lámina B alineando los pies y normalizando solo la altura para la superposición. Nunca estires los ejes por separado. Compara también las escalas absolutas entre personajes. No impongas una proporción universal ni reduzcas todas las cabezas un porcentaje fijo.
- Si el volumen falla en gris, revisa geometría, pivotes, escalas heredadas, pose de reposo, transformaciones de importación y pesos. Si falla solo con texturas, revisa UV con damero, costuras laterales, normales, luces horneadas y detalle pintado. Si falla solo dentro del juego, compara cámara, FOV, LOD y animación con el visor.

## Hipótesis de la captura que debes comprobar

- Kael: revisa la relación entre cráneo, cuello, hombros y caja torácica, antebrazos, longitud de piernas y profundidad del perfil. Debe ser atlético y seco. Comprueba la hombrera derecha y la cinta izquierda.
- Malcor: hombros estrechos intencionales, ligera barriga, transición del cuello y caída tridimensional de túnica y esclavina.
- Aren: espalda ancha y algo encorvada. Revisa delantal que parece cruzar el escudo, escalones del borde, UV de madera y agarre izquierdo. Aísla cada pieza para distinguir intersecciones de errores de textura.
- Varga: revisa el hueco entre capa y espalda en perfil, anclajes a hombros, cuello y continuidad de la armadura. Comprueba el movimiento de la capa sin pegar toda la tela a la espalda.
- Bram: casi tres metros en el mundo. Verifica altura real antes de cambiarla. Más masa de espalda, manos grandes, brazos largos, barriga y postura encorvada. Comprueba la cadena del grillete derecho.
- Conserva las diferencias físicas y la identidad de todos los demás. En Dov comprueba hombros relajados, torso robusto y guantes remendados.

## Piloto y validación

Corrige la causa demostrada de mayor impacto en una variante de Kael. Si el perfil está aplanado, reconstruye el volumen por secciones anatómicas y comprueba el contorno en vistas oblicuas. Evita deformar el esqueleto entero para compensar una prenda. Conserva nombres de huesos, jerarquía, puntos de anclaje, animaciones, colisiones y escala del juego. Si el problema solo está en el visor, corrige el visor en una copia.

Renderiza antes y después desde idénticas cámaras, en gris y con materiales. Prueba reposo, caminata y una acción disponible en el motor. Comprueba apoyo de pies, manos, hombros, uniones del cuello, ropa y accesorios. Guarda comparativas y mediciones reproducibles, rutas modificadas y comandos de validación. Explica cómo revertir el piloto. Si no puedes renderizar, informa el bloqueo y deja un procedimiento reproducible sin afirmar que hubo validación visual.

Entrega un diagnóstico priorizado con evidencia, causa confirmada o hipótesis, cambio recomendado y prueba para cada caso. Detente tras el piloto y pide aprobación visual antes de propagar cambios.
