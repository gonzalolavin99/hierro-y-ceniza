class_name PlantMesh
extends RefCounted
## Las plantas de cerca, hechas con hojas de verdad (triángulos sueltos): césped, arbustos, helechos, flores, hiedra que
## cuelga y árboles de hoja. Una malla por clase; las siembra Greenery.

enum Kind { TURF, BUSH, FERN, FLOWERS, IVY, TREE, HEATHER, TWIGS }

static var _made: Dictionary[int, ArrayMesh] = {}


static func pick(kind: Kind) -> ArrayMesh:
	if not _made.has(kind):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rng := RandomNumberGenerator.new()
		rng.seed = 40 + int(kind)
		match kind:
			Kind.TURF: _turf(tool, rng)
			Kind.BUSH:
				for blob: Array in [[Vector3(0.0, 0.42, 0.0), 0.5], [Vector3(0.42, 0.28, 0.12), 0.36], [Vector3(-0.32, 0.3, -0.24), 0.38]]:
					_foliage(tool, rng, blob[0], blob[1], 40, 0.17)
			Kind.FERN: _fern(tool, rng)
			Kind.FLOWERS: _flowers(tool, rng)
			Kind.IVY: _ivy(tool, rng)
			Kind.TREE: _tree(tool, rng)
			Kind.HEATHER: _heather(tool, rng)
			Kind.TWIGS: _twigs(tool, rng)
		var material := ShaderMaterial.new()
		if kind == Kind.TURF:
			material.shader = load("res://scenes/levels/wind_grass.gdshader")
		else:
			material.shader = load("res://scenes/levels/leaves.gdshader")
			material.set_shader_parameter("sway", 0.012 if kind == Kind.TREE else 0.03)
		tool.set_material(material)
		_made[kind] = tool.commit()
	return _made[kind]


static func _tri(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, normal: Vector3, shades: Array) -> void:
	for spot: Array in [[a, shades[0]], [b, shades[1]], [c, shades[2]]]:
		tool.set_normal(normal)
		tool.set_color(spot[1] if spot[1] is Color else Color(spot[1], spot[1], spot[1]))
		tool.add_vertex(spot[0])


## Una hoja: rombo de `root` a `root + way`, de `wide` m.
static func _leaf(tool: SurfaceTool, root: Vector3, way: Vector3, wide: float, normal: Vector3, dark: Variant, bright: Variant) -> void:
	var side: Vector3 = way.cross(normal).normalized() * wide * 0.5
	var middle: Vector3 = root + way * 0.45 + normal * way.length() * 0.12
	_tri(tool, root, middle - side, root + way, normal, [dark, bright, bright])
	_tri(tool, root, root + way, middle + side, normal, [dark, bright, bright])


## Un manto de briznas finas, de 1,2 m de ancho.
static func _turf(tool: SurfaceTool, rng: RandomNumberGenerator) -> void:
	for i in 34:
		var angle: float = rng.randf() * TAU
		var foot := Vector3(cos(angle), 0.0, sin(angle)) * sqrt(rng.randf()) * 0.62 + Vector3.DOWN * 0.04
		var turn: float = rng.randf() * TAU
		var wide := Vector3(cos(turn), 0.0, sin(turn)) * rng.randf_range(0.014, 0.024)
		var tip := Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(0.14, 0.34), rng.randf_range(-0.12, 0.12))
		_tri(tool, foot - wide, foot + wide, foot + tip, Vector3.UP, [0.8, 0.8, 1.0])


## Una bola de hojas, con el corazón oscuro.
static func _foliage(tool: SurfaceTool, rng: RandomNumberGenerator, center: Vector3, radius: float, leaves: int, size: float) -> void:
	var core: float = 0.74 if radius < 0.6 else 0.5
	for j in 2:
		for i in 6:
			var a: float = TAU * i / 6.0
			var b: float = TAU * (i + 1) / 6.0
			var p := Vector3(cos(a), 0.0, sin(a)) * radius * core
			var q := Vector3(cos(b), 0.0, sin(b)) * radius * core
			var pole: Vector3 = Vector3.UP * radius * (core if j == 0 else -core * 0.8)
			_tri(tool, center + p, center + q, center + pole, (p + q + pole).normalized(), [0.42, 0.42, 0.5 if j == 0 else 0.25])
	for i in leaves:
		var up: float = 1.0 - 1.75 * (i + 0.5) / leaves
		var angle: float = i * 2.39996
		var flat: float = sqrt(maxf(1.0 - up * up, 0.0))
		var out := Vector3(cos(angle) * flat, up, sin(angle) * flat)
		var way: Vector3 = (out.cross(Vector3(rng.randfn(), rng.randfn(), rng.randfn())).normalized() + out * 0.55 + Vector3.DOWN * 0.25).normalized() * size * rng.randf_range(0.8, 1.4)
		var light: float = lerpf(0.62, 1.15, clampf(up * 0.5 + 0.5, 0.0, 1.0)) * rng.randf_range(0.86, 1.1)
		_leaf(tool, center + out * radius * rng.randf_range(core + 0.02, 0.98), way, size * 0.75, out, light * 0.75, light)


static func _fern(tool: SurfaceTool, rng: RandomNumberGenerator) -> void:
	const FRONDS: int = 9
	for i in FRONDS:
		var angle: float = TAU * (i + rng.randf_range(-0.25, 0.25)) / FRONDS
		var out := Vector3(cos(angle), 0.0, sin(angle))
		var side := Vector3(-out.z, 0.0, out.x)
		var long: float = rng.randf_range(0.5, 0.75)
		var rise: float = rng.randf_range(0.3, 0.5)
		for k in 9:
			var t: float = (k + 0.4) / 9.0
			var at: Vector3 = out * long * t + Vector3.UP * (rise * sin(t * 2.3) + 0.02)
			var next: Vector3 = out * long * (t + 0.08) + Vector3.UP * (rise * sin((t + 0.08) * 2.3) + 0.02)
			var reach: float = 0.19 * (1.12 - t) * minf(0.55 + t * 2.0, 1.0)
			var light: float = 0.7 + 0.4 * t
			for way: float in [-1.0, 1.0]:
				_tri(tool, at, next, at + side * way * reach + out * 0.05 + Vector3.DOWN * 0.02, (Vector3.UP + out * 0.3).normalized(), [light * 0.75, light, light])


## Flores de campo: tallos finos y cabezuelas. El color de la planta tiñe los pétalos.
static func _flowers(tool: SurfaceTool, rng: RandomNumberGenerator) -> void:
	var stem := Color(0.42, 0.5, 0.3)
	for i in 8:
		var angle: float = rng.randf() * TAU
		var foot := Vector3(cos(angle), 0.0, sin(angle)) * rng.randf_range(0.05, 0.42)
		var top: Vector3 = foot + Vector3(rng.randf_range(-0.06, 0.06), rng.randf_range(0.2, 0.4), rng.randf_range(-0.06, 0.06))
		_tri(tool, foot - Vector3(0.012, 0.0, 0.0), foot + Vector3(0.012, 0.0, 0.0), top, Vector3.UP, [stem, stem, stem])
		_leaf(tool, foot, Vector3(cos(angle), 1.2, sin(angle)) * 0.13, 0.04, Vector3.UP, stem, stem)
		for k in 5:
			var turn: float = TAU * k / 5.0
			_leaf(tool, top, Vector3(cos(turn), 0.35, sin(turn)) * 0.06, 0.045, Vector3.UP, 0.8, 1.2)


## Cuelga de su origen hasta 1 m más abajo, pegada a una pared que mira a +Z.
static func _ivy(tool: SurfaceTool, rng: RandomNumberGenerator) -> void:
	for i in 9:
		var x: float = lerpf(-0.8, 0.8, i / 8.0) + rng.randf_range(-0.08, 0.08)
		var long: float = rng.randf_range(0.4, 1.0) * (1.0 - 0.35 * absf(x))
		var count: int = int(long * 10.0)
		for k in count:
			var at := Vector3(x + 0.05 * sin(k * 1.3 + i), -long * k / count, 0.05 + 0.03 * sin(k * 2.1))
			var light: float = rng.randf_range(0.65, 1.1)
			_leaf(tool, at, Vector3(rng.randf_range(-0.1, 0.1), -0.12, 0.05), 0.11, Vector3(rng.randf_range(-0.3, 0.3), 0.35, 1.0).normalized(), light * 0.7, light)


## Un árbol de hoja de 5 m, con su tronco y sus ramas.
static func _tree(tool: SurfaceTool, rng: RandomNumberGenerator) -> void:
	var bark := Color(0.62, 0.5, 0.42)
	var fork := Vector3(0.12, 1.9, 0.0)
	_limb(tool, Vector3(0.0, -0.3, 0.0), fork, 0.2, 0.13, bark)
	for blob: Array in [[Vector3(0.1, 4.1, 0.0), 1.15], [Vector3(1.15, 3.3, 0.35), 0.95], [Vector3(-1.05, 3.25, 0.4), 0.95], [Vector3(0.2, 3.2, -1.05), 0.9], [Vector3(-0.2, 3.0, 1.1), 0.75]]:
		_limb(tool, fork, blob[0], 0.1, 0.03, bark)
		_foliage(tool, rng, blob[0], blob[1], 130, 0.36)


static func _limb(tool: SurfaceTool, from: Vector3, to: Vector3, thick: float, thin: float, color: Color) -> void:
	var way: Vector3 = (to - from).normalized()
	var side: Vector3 = way.cross(Vector3.BACK if absf(way.z) < 0.9 else Vector3.RIGHT).normalized()
	var other: Vector3 = way.cross(side)
	for i in 6:
		var a: Vector3 = side * cos(TAU * i / 6.0) + other * sin(TAU * i / 6.0)
		var b: Vector3 = side * cos(TAU * (i + 1) / 6.0) + other * sin(TAU * (i + 1) / 6.0)
		var out: Vector3 = (a + b).normalized()
		_tri(tool, from + a * thick, from + b * thick, to + b * thin, out, [color, color, color])
		_tri(tool, from + a * thick, to + b * thin, to + a * thin, out, [color, color, color])


## Brezo: una mata baja de espigas apretadas.
static func _heather(tool: SurfaceTool, rng: RandomNumberGenerator) -> void:
	for i in 46:
		var angle: float = i * 2.39996
		var far: float = sqrt((i + 0.5) / 46.0)
		var out := Vector3(cos(angle) * far, 0.0, sin(angle) * far)
		var foot: Vector3 = out * 0.3
		var tip: Vector3 = out * 0.52 + Vector3.UP * (0.42 - 0.2 * far + rng.randf_range(-0.05, 0.07))
		_leaf(tool, foot, tip - foot, 0.07, (out + Vector3.UP * 0.8).normalized(), 0.5, rng.randf_range(0.85, 1.2))


## Un arbusto de invierno, sin hojas: varas finas que se abren, con la nieve encima de las ramas.
static func _twigs(tool: SurfaceTool, rng: RandomNumberGenerator) -> void:
	var bark := Color(0.2, 0.15, 0.12)
	var snow := Color(0.82, 0.86, 0.9)
	for i in 13:
		var angle: float = i * 2.39996
		var lean: float = rng.randf_range(0.25, 0.95)
		var way: Vector3 = Vector3(cos(angle) * lean, 1.0, sin(angle) * lean).normalized()
		var knee: Vector3 = way * rng.randf_range(0.3, 0.45)
		_limb3(tool, Vector3(cos(angle), -0.4, sin(angle)) * 0.07, knee, 0.022, 0.014, bark)
		for k in 3:
			var end: Vector3 = knee + (way + Vector3(rng.randf_range(-0.7, 0.7), rng.randf_range(-0.1, 0.5), rng.randf_range(-0.7, 0.7))).normalized() * rng.randf_range(0.2, 0.42)
			_limb3(tool, knee, end, 0.012, 0.004, bark.lightened(0.05 * k))
			_ridge(tool, knee, end, rng.randf_range(0.012, 0.024), snow)
		_ridge(tool, knee * 0.4, knee, 0.024, snow)


static func _limb3(tool: SurfaceTool, from: Vector3, to: Vector3, thick: float, thin: float, color: Color) -> void:
	var way: Vector3 = (to - from).normalized()
	var side: Vector3 = way.cross(Vector3.BACK if absf(way.z) < 0.9 else Vector3.RIGHT).normalized()
	var other: Vector3 = way.cross(side)
	for i in 3:
		var a: Vector3 = side * cos(TAU * i / 3.0) + other * sin(TAU * i / 3.0)
		var b: Vector3 = side * cos(TAU * (i + 1) / 3.0) + other * sin(TAU * (i + 1) / 3.0)
		_tri(tool, from + a * thick, from + b * thick, to + b * thin, (a + b).normalized(), [color, color, color])
		_tri(tool, from + a * thick, to + b * thin, to + a * thin, (a + b).normalized(), [color, color, color])


## La nieve que se queda sobre una rama: un lomo fino por encima.
static func _ridge(tool: SurfaceTool, from: Vector3, to: Vector3, wide: float, color: Color) -> void:
	var side: Vector3 = (to - from).cross(Vector3.UP).normalized() * wide
	var up: Vector3 = Vector3.UP * wide * 1.3
	for way: float in [-1.0, 1.0]:
		_tri(tool, from + side * way, from + up, to + up * 0.5, (Vector3.UP + side.normalized() * way * 0.5).normalized(), [color, color, color])
		_tri(tool, from + side * way, to + up * 0.5, to + side * way * 0.4, (Vector3.UP + side.normalized() * way * 0.5).normalized(), [color, color, color])
