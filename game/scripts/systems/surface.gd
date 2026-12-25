class_name Surface
extends RefCounted
## De qué está hecho cada color: tela, cuero, hierro, madera, piedra… Va en el alfa del color de cada vértice y el
## sombreado (surface.gdshader) le pone su dibujo y su relieve. Así nada parece de plástico liso (aviso del jugador),
## con dos texturas pequeñas para todo el juego (tools/gen_surfaces.py).

enum Kind { PLAIN, CLOTH, LEATHER, SKIN, HAIR, METAL, WOOD_UP, WOOD_FLAT, STONE, EARTH, SNOW, MOSS, FUR, MASONRY }

static var _materials: Dictionary[bool, ShaderMaterial] = {}
static var _painted: Dictionary[String, ShaderMaterial] = {}


## El material de todo lo pintado. `on_body`: mallas con huesos (la posición de reposo va en UV).
static func material(on_body: bool = false) -> ShaderMaterial:
	if not _materials.has(on_body):
		var made: ShaderMaterial = _make("surface")
		made.set_shader_parameter("on_body", on_body)
		_materials[on_body] = made
	return _materials[on_body]


## Para una malla de un solo color, sin colores en los vértices. `thin`: se ve por los dos lados y trae su UV (capas).
static func painted(color: Color, kind: Kind, thin: bool = false) -> ShaderMaterial:
	var key: String = "%s %d %s" % [color.to_html(), kind, thin]
	if not _painted.has(key):
		var made: ShaderMaterial = _make("surface_thin" if thin else "surface")
		made.set_shader_parameter("tint", color)
		made.set_shader_parameter("fixed_kind", kind)
		made.set_shader_parameter("on_body", thin)
		_painted[key] = made
	return _painted[key]


static func _make(shader: String) -> ShaderMaterial:
	var made := ShaderMaterial.new()
	made.shader = load("res://scripts/systems/%s.gdshader" % shader)
	made.set_shader_parameter("worn", load("res://assets/textures/surface_worn.png"))
	made.set_shader_parameter("world", load("res://assets/textures/surface_world.png"))
	return made


static func tag(color: Color, kind: Kind) -> Color:
	return Color(color, kind / 16.0)


## Lo que se lleva puesto o en la mano: pardo = cuero, gris azulado = hierro, lo demás = tela. Con el `size` de la pieza,
## el pardo vivo (WOOD) es madera: mangos, tablas, cajas.
static func worn(color: Color, size: Vector3 = Vector3.ZERO) -> Kind:
	if size != Vector3.ZERO and color.h > 0.04 and color.h < 0.14 and color.s > 0.47 and color.v < 0.5:
		return Kind.WOOD_UP if size.y > maxf(size.x, size.z) else Kind.WOOD_FLAT
	if color.s < 0.1 and color.v > 0.5 or color.v > 0.7:
		return Kind.CLOTH
	if color.h > 0.5 and color.h < 0.68:
		return Kind.METAL
	if color.h > 0.04 and color.h < 0.14 and color.s < 0.6 and color.v < 0.5:
		return Kind.LEATHER
	return Kind.CLOTH


## Lo de los escenarios. `size`: la pieza ya colocada (si es más alta que ancha, la veta de la madera va de pie).
static func world(color: Color, size: Vector3) -> Kind:
	if color.v > 0.78 and color.s < 0.12 or color.v > 0.5 and color.h > 0.5 and color.s < 0.09:
		return Kind.SNOW
	if color.h > 0.17 and color.h < 0.45 and color.s > 0.12:
		return Kind.MOSS
	if color.h > 0.03 and color.h < 0.14:
		if color.s > 0.42:
			return Kind.WOOD_UP if size.y > maxf(size.x, size.z) else Kind.WOOD_FLAT
		if color.s > 0.2:
			return Kind.EARTH
	if color.h < 0.2 and color.s < 0.15 and size.y > 0.9:
		return Kind.MASONRY  # Casas y muros: piedra cálida; las rocas son azuladas.
	return Kind.STONE
