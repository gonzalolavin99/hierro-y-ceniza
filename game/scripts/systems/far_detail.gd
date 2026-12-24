class_name FarDetail
extends RefCounted
## Detalles que de lejos no se notan y no hace falta dibujar (rendimiento). Nunca para lo que guía o avisa: faroles,
## braseros, cuerpos y armas de los enemigos.

const OUTFIT: float = 45.0
const PROPS: float = 60.0
## Una pieza de ropa más pequeña que esto (m) no proyecta sombra: ya la da el cuerpo.
const NO_SHADOW_UNDER: float = 0.3


## Todo lo que se ve dentro de `root` deja de dibujarse a más de `meters` de la cámara.
static func limit(root: Node, meters: float) -> void:
	if root is GeometryInstance3D:
		(root as GeometryInstance3D).visibility_range_end = meters
	for child in root.get_children():
		limit(child, meters)
