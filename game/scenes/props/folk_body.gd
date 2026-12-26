class_name FolkBody
extends RefCounted
## La gente de los pueblos con la calidad del elenco (docs/24): cuerpo y cara hechos por tools/gen_cast.py, ya posados con las
## manos juntas delante, porque Villager no usa esqueleto. Cada `guise` tiene uno o varios; el tono de la ropa y de la piel y las
## medidas de la cabeza salen de `seed_`, así ninguno es copia de otro.
## Para volver a los anteriores: `enabled = false` (o borrar assets/folk).

const FOLDER: String = "res://assets/folk/"
const WHO: Dictionary[StringName, Array] = {
	&"man": [&"folk_man_a", &"folk_man_b", &"folk_man_c"], &"woman": [&"folk_woman_a", &"folk_woman_b", &"folk_woman_c", &"folk_woman_d"], &"elder": [&"folk_elder"], &"girl": [&"folk_girl"], &"boy": [&"folk_boy"],
	&"notary": [&"folk_notary"], &"noble": [&"folk_noble"],
}
## A qué altura queda la unión de la cabeza en Villager (m, con size = 1).
const HEAD: float = 1.6
## Los niños tienen la cabeza más grande para su cuerpo.
const CHILD_HEAD: float = 1.2
## Lo más claro que puede salir un tinte (en luz, no en pantalla).
const BRIGHT: float = 1.9

static var enabled: bool = true
static var _data: Dictionary[StringName, Dictionary] = {}
static var _made: Dictionary[String, ArrayMesh] = {}
static var _paint: Dictionary[StringName, StandardMaterial3D] = {}


static func has(guise: StringName) -> bool:
	return enabled and WHO.has(guise) and ResourceLoader.exists("%s%s.json" % [FOLDER, WHO[guise][0]])


static func who(guise: StringName, seed_: int) -> StringName:
	return WHO[guise][seed_ % WHO[guise].size()]


static func _load(id: StringName) -> Dictionary:
	if not _data.has(id):
		_data[id] = (load("%s%s.json" % [FOLDER, id]) as JSON).data
	return _data[id]


## El cuerpo, con el suelo en y = −`up`·size y los brazos de `sleeves` (−1 el derecho, 1 el izquierdo).
static func body(guise: StringName, robe: Color, sleeves: Array, size: float, up: float, seed_: int) -> ArrayMesh:
	var id: StringName = who(guise, seed_)
	var tint: Color = _tint(robe, seed_)
	var key: String = "%s %s %s %s %.2f" % [id, sleeves, tint, _skin(seed_), size]
	if not _made.has(key):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var parts: Array = ["body"]
		for side: float in sleeves:
			parts.append("Left" if side > 0.0 else "Right")
		var from: int = 0
		for part: String in parts:
			from = _sew(tool, _load(id)[part], Transform3D(Basis.from_scale(Vector3.ONE * size), Vector3(0, -up * size, 0)), from, tint, _skin(seed_), _load(id)["skin"])
		tool.generate_tangents()
		var mesh: ArrayMesh = tool.commit()
		mesh.surface_set_material(0, _material(id))
		_made[key] = FarMesh.ready(mesh)
	return _made[key]


## El brazo que gesticula (−1 el derecho, 1 el izquierdo), con el suelo en y = −`up`·size como `body`.
static func arm(guise: StringName, robe: Color, side: float, size: float, up: float, seed_: int) -> FolkArm:
	var id: StringName = who(guise, seed_)
	var name_: String = "Left" if side > 0.0 else "Right"
	var place := Transform3D(Basis.from_scale(Vector3.ONE * size), Vector3(0, -up * size, 0))
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_sew(tool, _load(id)[name_], place, 0, _tint(robe, seed_), _skin(seed_), _load(id)["skin"])
	tool.generate_tangents()
	var joints: Array[Vector3] = []
	for joint: Array in _load(id)["arms"][name_]:
		joints.append(place * SculptedBody._point(joint))
	var made := FolkArm.new()
	made.build(side, joints, tool.commit_to_arrays(), _material(id), size)
	return made


## La cabeza y lo que lleve puesto; el origen, en la unión con el cuello (HEAD).
static func head(guise: StringName, robe: Color, size: float, seed_: int) -> ArrayMesh:
	var id: StringName = who(guise, seed_)
	var key: String = "cabeza %s %d %.2f" % [id, seed_, size]
	if not _made.has(key):
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_
		var grow: float = size * (CHILD_HEAD if guise in [&"girl", &"boy"] else 1.0)
		var at: Vector3 = SculptedBody._point(_load(id)["head"]["at"])
		var shape := Vector3(rng.randf_range(0.95, 1.06), rng.randf_range(0.97, 1.04), rng.randf_range(0.97, 1.04))
		var bare := ArrayMesh.new()
		PortraitHead.sew(bare, id, Vector3.ZERO, float(_load(id)["head"]["tall"]) / PortraitHead.tall(id), -1, [] as Array[StringName], true)
		var mesh := ArrayMesh.new()
		var place := Transform3D(Basis.from_scale(shape * grow), Vector3(0, at.y - HEAD, at.z) * size)
		var tool := SurfaceTool.new()
		tool.append_from(bare, 0, place)
		tool.commit(mesh)
		var skin := PortraitHead.material(id).duplicate() as StandardMaterial3D
		skin.albedo_color = _skin(seed_)
		mesh.surface_set_material(0, skin)
		if _load(id).has("hat"):
			var hat := SurfaceTool.new()
			hat.begin(Mesh.PRIMITIVE_TRIANGLES)
			_sew(hat, _load(id)["hat"], place * Transform3D(Basis(), -at), 0, _tint(robe, seed_ + 3), _skin(seed_), _load(id)["skin"])
			hat.generate_tangents()
			hat.commit(mesh)
			mesh.surface_set_material(1, _material(id))
		_made[key] = FarMesh.ready(mesh)
	return _made[key]


## El color de su ropa: tira del que pide la escena sin taparle el dibujo a la tela.
static func _tint(robe: Color, seed_: int) -> Color:
	var top: float = maxf(maxf(robe.r, robe.g), maxf(robe.b, 0.05))
	return Color.WHITE.lerp(Color(robe.r / top, robe.g / top, robe.b / top), 0.45) * (1.05 + 0.06 * (seed_ % 5))


## El tono de piel de cada uno: el mismo en la cara, el cuello y las manos.
static func _skin(seed_: int) -> Color:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_ + 71
	var warm: float = rng.randf_range(0.86, 1.0)
	return Color(warm, warm * rng.randf_range(0.95, 1.0), warm * rng.randf_range(0.92, 1.0))


## El tinte va en los puntos de la malla (la ropa, uno; la piel, otro): así todos los de una misma cara comparten material.
static func _material(id: StringName) -> StandardMaterial3D:
	if not _paint.has(id):
		var made := StandardMaterial3D.new()
		made.albedo_texture = load("%s%s.png" % [FOLDER, id])
		made.vertex_color_use_as_albedo = true
		made.albedo_color = Color(BRIGHT, BRIGHT, BRIGHT).linear_to_srgb()  # Los colores de los puntos no pasan de 1.
		made.normal_enabled = true
		made.normal_texture = load("%s%s_n.png" % [FOLDER, id])
		made.normal_scale = 0.8
		made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		made.alpha_scissor_threshold = 0.5
		made.roughness = 0.9
		made.metallic_specular = 0.22
		_paint[id] = made
	return _paint[id]


static func _ink(color: Color, more: Color = Color.WHITE) -> Color:
	return Color((color.srgb_to_linear() * more / BRIGHT).clamp(), 1.0)


static func _sew(tool: SurfaceTool, part: Dictionary, place: Transform3D, from: int, cloth: Color, skin: Color, tones: Array = []) -> int:
	var points := SculptedBody._vectors(part["points"], 10000.0)
	var normals := SculptedBody._vectors(part["normals"], 1000.0)
	var turn: Basis = place.basis.inverse().transposed()
	var colors := PackedColorArray()
	colors.resize(points.size())
	colors.fill(_ink(cloth))
	var groups: Array = part.get("skin", [])  # Cuello, mano izquierda y mano derecha: cada uno, llevado al tono de la cara.
	for g: int in groups.size():
		for i: int in groups[g]:
			colors[i] = _ink(skin, Color(tones[g][0], tones[g][1], tones[g][2]))
	for i in points.size():
		tool.set_color(colors[i])
		tool.set_normal((turn * normals[i]).normalized())
		tool.set_uv(Vector2(part["uvs"][i * 2], part["uvs"][i * 2 + 1]) / 10000.0)
		tool.add_vertex(place * points[i])
	for i: int in part["triangles"]:
		tool.add_index(from + i)
	return from + points.size()
