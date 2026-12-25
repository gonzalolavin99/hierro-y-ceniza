# Créditos y licencias de assets

Cada asset externo que entra al proyecto se anota aquí (origen, autor, licencia).

| Asset | Carpeta | Autor / Fuente | Licencia |
|---|---|---|---|
| Godot Engine | — | godotengine.org | MIT |
| Efectos de sonido del combate | game/assets/audio/sfx | Generados con tools/gen_sounds.py (originales) | Propios |
| Sonidos de ambiente (viento, arroyo, pájaros lejanos) | game/assets/audio/ambient | Generados con tools/gen_ambient.py (originales) | Propios |
| Música (Paso de Hierro, prólogo, duelos y exploración) | game/assets/audio/music | Generada con tools/gen_music.py (original) | Propia |
| Láminas de los personajes (cabeza, cuerpo y poses) | docs/estilo/referencias | Encargadas por Gonzalo a ChatGPT con los textos de docs/23 | Propias, según las condiciones del servicio — **por confirmar (Gonzalo)** |
| Cabezas de los personajes con lámina | game/assets/faces | Hechas con tools/gen_face.py a partir de las láminas; los puntos de la cara los marca MediaPipe (Apache 2.0), que solo se usa como herramienta y no va en el juego | Propias |
| Cara de Frank | game/assets/faces/frank_cara.png | Recorte de su lámina, hecho con tools/gen_frank_face.py | Propia |
| Ropa pintada de los personajes con lámina | game/assets/bodies | Hecha con tools/gen_body.py a partir de las láminas de cuerpo entero (docs/estilo/referencias, creadas por el autor con ChatGPT) | Propias |
| Texturas de superficies (tela, cuero, pelo, metal, madera, piedra, tierra) | game/assets/textures | Generadas con tools/gen_surfaces.py (originales) | Propias |
| Mapa del reino (mesa del Regente) | game/assets/textures/map_vaelmar.png | Generado con tools/gen_map.py (original) | Propio |
| Chillidos de Frank | game/assets/audio/voice/frank | Generados con tools/gen_frank.py (originales) | Propios |
| Voces de los personajes | game/assets/audio/voice (todas las carpetas salvo frank) | Generadas en local con Kokoro (paquete `kokoro-onnx`, modelos `kokoro-v1.0.onnx` y `voices-v1.0.bin`) mediante tools/gen_voices.py | Apache 2.0 según `tools/gen_voices.py` — **por confirmar (Gonzalo)** |
| Animaciones de Mixamo (personaje Y Bot; packs en docs/09 § 4) | game/assets/animations/mixamo — **no está en el repositorio** | mixamo.com (Adobe) | Uso gratuito en el juego; los archivos **no se pueden redistribuir**, por eso se descargan aparte (ver docs/06 § Animaciones). Términos exactos **por confirmar (Gonzalo)** |
