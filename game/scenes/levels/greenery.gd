class_name Greenery
extends RefCounted
## Lo que crece: matas de hierba que se mecen, pinos en las laderas y arbustos. Todo en MultiMesh por trozos de mapa (una
## llamada de dibujo cada uno) y lo pequeño deja de verse de lejos.

const CELL: float = 24.0
const GRASS_SEEN: float = 38.0

static var _tuft: ArrayMesh
static var _pine: Dictionary[bool, ArrayMesh] = {}


## `spots`: [Transform3D, Color] de cada mata.
static func grass(parent: Node3D, spots: Array) -> void:
	if _tuft == null:
		_tuft = _blades()
	_spread(parent, spots, _tuft, "Grass", GRASS_SEEN)


## Pinos lejanos de una ladera (sin tronco que choque). `snowy`: con nieve en las ramas.
static func pines(parent: Node3D, spots: Array, snowy: bool) -> void:
	if not _pine.has(snowy):
		_pine[snowy] = _fir(snowy)
	_spread(parent, spots, _pine[snowy], "SlopePines", 0.0, 60.0)


## Desde qué distancia deja de verse cada clase de planta (0: siempre se ve).
const SEEN: Dictionary = {
	PlantMesh.Kind.TURF: 34.0, PlantMesh.Kind.BUSH: 70.0, PlantMesh.Kind.FERN: 34.0, PlantMesh.Kind.FLOWERS: 34.0,
	PlantMesh.Kind.IVY: 55.0, PlantMesh.Kind.TREE: 0.0, PlantMesh.Kind.HEATHER: 45.0,
	PlantMesh.Kind.TWIGS: 60.0,
}


## Siembra plantas de una clase. Los árboles dan sombra; lo demás, no.
static func sow(parent: Node3D, kind: PlantMesh.Kind, spots: Array) -> void:
	_spread(parent, spots, PlantMesh.pick(kind), "Plants%d" % kind, SEEN[kind], CELL, kind == PlantMesh.Kind.TREE)


static func _spread(parent: Node3D, spots: Array, mesh: Mesh, title: String, seen: float, cell_size: float = CELL, shadow: bool = false) -> void:
	var cells: Dictionary[Vector2i, Array] = {}
	for spot: Array in spots:
		var at: Vector3 = (spot[0] as Transform3D).origin
		var cell := Vector2i(floori(at.x / cell_size), floori(at.z / cell_size))
		if not cells.has(cell):
			cells[cell] = []
		cells[cell].append(spot)
	for cell in cells:
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.use_colors = true
		many.mesh = mesh
		many.instance_count = cells[cell].size()
		var center := Vector3.ZERO
		for spot: Array in cells[cell]:
			center += (spot[0] as Transform3D).origin
		center /= cells[cell].size()
		for i in many.instance_count:
			var where: Transform3D = cells[cell][i][0]
			where.origin -= center
			many.set_instance_transform(i, where)
			many.set_instance_color(i, cells[cell][i][1])
		var node := MultiMeshInstance3D.new()
		node.name = "%s_%d_%d" % [title, cell.x, cell.y]
		node.multimesh = many
		node.position = center  # La distancia a la que se ve cuenta desde aquí.
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_to_group("greenery")
		if seen > 0.0:
			node.visibility_range_end = seen + cell_size * 0.5
			node.visibility_range_end_margin = 6.0
		parent.add_child(node)


static func _blades() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in 9:
		var turn := Basis(Vector3.UP, i * 2.4 + rng.randf_range(-0.3, 0.3))
		var foot: Vector3 = turn * Vector3(0.0, -0.05, rng.randf_range(0.02, 0.16))
		var tall: float = rng.randf_range(0.28, 0.6)
		var lean: Vector3 = turn * Vector3(rng.randf_range(-0.08, 0.08), tall, rng.randf_range(0.06, 0.24))
		var wide: Vector3 = turn * Vector3(rng.randf_range(0.022, 0.036), 0.0, 0.0)
		var middle: Vector3 = foot + lean * 0.55 - Vector3(lean.x, 0.0, lean.z) * 0.18
		for p: Vector3 in [foot - wide, foot + wide, middle - wide * 0.8, foot + wide, middle + wide * 0.8, middle - wide * 0.8, middle - wide * 0.8, middle + wide * 0.8, foot + lean]:
			tool.set_normal(Vector3.UP)
			tool.set_color(Color.WHITE)
			tool.add_vertex(p)
	var material := ShaderMaterial.new()
	material.shader = load("res://scenes/levels/wind_grass.gdshader")
	tool.set_material(material)
	return tool.commit()


## Un abeto de 7 m: nueve pisos de ramas sueltas que caen hacia la punta, con el corazón oscuro para que no se transparente.
static func _fir(snowy: bool) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	var put := func(p: Vector3, normal: Vector3, light: float, white: float) -> void:
		tool.set_normal(normal)
		tool.set_color(Color(0.3, 0.36, 0.33).lerp(Color(0.95, 1.0, 1.05), white) if snowy else Color(light, light, light))
		tool.add_vertex(p)
	const FLOORS: int = 9
	for i in 6:  # El corazón.
		var a: float = TAU * i / 6.0
		var b: float = TAU * (i + 1) / 6.0
		var out := Vector3(cos((a + b) * 0.5), 0.25, sin((a + b) * 0.5)).normalized()
		put.call(Vector3(0.0, 6.7, 0.0), out, 0.42, 0.25)
		put.call(Vector3(cos(a) * 0.95, 1.05, sin(a) * 0.95), out, 0.2, 0.0)
		put.call(Vector3(cos(b) * 0.95, 1.05, sin(b) * 0.95), out, 0.2, 0.0)
	for k in FLOORS:
		var t: float = float(k) / (FLOORS - 1)
		var high: float = lerpf(1.45, 6.25, pow(t, 0.92))
		var long: float = lerpf(1.95, 0.42, pow(t, 0.85))
		var arms: int = 9 - k / 2
		for i in arms:
			var angle: float = TAU * (i + 0.5 * (k % 2) + rng.randf_range(-0.18, 0.18)) / arms
			var out := Vector3(cos(angle), 0.0, sin(angle))
			var side := Vector3(-out.z, 0.0, out.x)
			var reach: float = long * rng.randf_range(0.82, 1.16)
			var root: Vector3 = Vector3.UP * (high + 0.5 * long * 0.55) + out * 0.05
			var middle: Vector3 = out * reach * 0.58 + Vector3.UP * (high + 0.1 * long)
			var tip: Vector3 = out * reach + Vector3.UP * (high - 0.26 * long + rng.randf_range(-0.05, 0.05))
			var wide: Vector3 = side * reach * PI / arms * 1.05
			var fall: Vector3 = Vector3.DOWN * 0.2 * long
			var up: Vector3 = (out * 0.55 + Vector3.UP).normalized()
			for way: float in [-1.0, 1.0]:  # Cada rama: dos caídas a los lados del nervio, como un tejadillo.
				var edge: Vector3 = middle + wide * way + fall
				var lean: Vector3 = (up + side * way * 0.55).normalized()
				put.call(root, lean, 0.52, 0.55)
				put.call(middle, lean, 0.82, 1.0)
				put.call(edge, lean, 0.44, 0.35)
				put.call(middle, lean, 0.82, 1.0)
				put.call(tip, lean, 1.0, 0.75)
				put.call(edge, lean, 0.44, 0.35)
	for i in 5:  # La guía.
		var a: float = TAU * i / 5.0
		put.call(Vector3(0.0, 7.1, 0.0), Vector3.UP, 1.0, 1.0)
		put.call(Vector3(cos(a) * 0.2, 6.35, sin(a) * 0.2), Vector3(cos(a), 0.5, sin(a)).normalized(), 0.6, 0.4)
		put.call(Vector3(cos(a + 1.26) * 0.2, 6.35, sin(a + 1.26) * 0.2), Vector3(cos(a), 0.5, sin(a)).normalized(), 0.6, 0.4)
	for i in 4:
		var a: float = TAU * i / 4.0
		var b: float = TAU * (i + 1) / 4.0
		for p: Vector3 in [Vector3(cos(a) * 0.2, -0.6, sin(a) * 0.2), Vector3(0, 2.4, 0), Vector3(cos(b) * 0.2, -0.6, sin(b) * 0.2)]:
			tool.set_normal(Vector3(cos(a), 0.0, sin(a)))
			tool.set_color(Color(0.45, 0.36, 0.3))
			tool.add_vertex(p)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 1.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED  # A contraluz, el brillo rasante los dejaba blancos.
	tool.set_material(material)
	return tool.commit()
