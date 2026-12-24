class_name BodyMesh
extends RefCounted
## El cuerpo de la gente que se mueve con el esqueleto común: cabeza con cara, manos, camisa, pantalón y botas, en una
## sola malla de pocas caras y con el color en los vértices (docs/16 §3 y §4: 1 llamada de dibujo, < 3.000 triángulos).
## Se calcula a partir de la postura de reposo del esqueleto (Bones), así que se ajusta a cualquiera con estos huesos, y
## sustituye a la malla que traiga el modelo. Es obra propia: no usa ningún modelo descargado.
## Uso: BodyMesh.wear(esqueleto, &"ilse", color_de_la_camisa). Lo que va por encima (cascos, capas…) lo pone Outfit.

const SIDES: int = 10
## Medidas pensadas para un esqueleto con esta distancia de la cadera a la cabeza (m); en otro se escalan.
const TORSO: float = 0.6
## En los pesos de un anillo: lo que toca a las piernas, repartido entre las dos según el lado de cada punto.
const LEGS: StringName = &"Legs"

## Lo que distingue a cada uno. chest, waist, hips, limbs y neck multiplican grosores; jaw, el ancho de la mandíbula.
## hair vacío = nada. style: &"short", &"tied" (coleta) o &"braid" (trenza). hood: capucha, y peak lo que sube su punta.
## skirt: [color, largo] del faldón, que se abre con las piernas.
const COMMON: Dictionary = {"chest": 1.0, "waist": 1.0, "hips": 1.0, "limbs": 1.0, "neck": 1.0, "jaw": 1.0, "brow": 1.0,
	"skin": StylePalette.SKIN, "legs": StylePalette.EARTH, "boots": StylePalette.LEATHER, "gloves": null, "hair": null,
	"style": &"short", "beard": null, "hood": null, "peak": 0.0, "skirt": null}
const LOOKS: Dictionary[StringName, Dictionary] = {
	&"kael": {"legs": StylePalette.SLATE_DARK, "hair": StylePalette.LEATHER, "style": &"tied", "chest": 1.04,
		"skirt": [StylePalette.LEATHER, 0.17]},
	&"soldier": {"legs": StylePalette.SLATE_DARK, "gloves": StylePalette.LEATHER, "skirt": [StylePalette.EARTH, 0.3]},
	&"spearman": {"skirt": [StylePalette.SLATE, 0.42], "legs": StylePalette.EARTH, "limbs": 0.96},
	&"archer": {"hood": StylePalette.MOSS, "skirt": [StylePalette.LEATHER, 0.22], "legs": StylePalette.LEATHER, "limbs": 0.93, "chest": 0.95, "beard": StylePalette.WOOD},
	&"bandit": {"hair": StylePalette.EARTH, "skirt": [StylePalette.WOOD, 0.2], "legs": StylePalette.SLATE_DARK, "beard": StylePalette.LEATHER, "waist": 1.08},
	&"varga": {"skirt": [StylePalette.SLATE_DARK, 0.34], "legs": StylePalette.SLATE_DARK, "hair": StylePalette.LEATHER, "style": &"tied", "chest": 0.95, "waist": 0.88, "hips": 1.02,
		"limbs": 0.92, "neck": 0.86, "jaw": 0.84, "brow": 0.6, "gloves": StylePalette.LEATHER},
	&"bram": {"chest": 1.18, "waist": 1.28, "hips": 1.12, "limbs": 1.22, "neck": 1.3, "jaw": 1.16, "legs": StylePalette.EARTH, "beard": StylePalette.ASH},
	&"trapper": {"hood": StylePalette.WOOD, "peak": 0.02, "skirt": [StylePalette.EARTH, 0.28], "legs": StylePalette.EARTH, "beard": StylePalette.WOOD, "gloves": StylePalette.LEATHER},
	&"shield_guard": {"skirt": [StylePalette.SLATE, 0.32], "chest": 1.1, "waist": 1.1, "limbs": 1.1, "neck": 1.1, "legs": StylePalette.SLATE_DARK, "gloves": StylePalette.LEATHER,
		"hair": StylePalette.WOOD},
	&"ilse": {"hood": StylePalette.ASH, "skirt": [StylePalette.LEATHER, 0.3], "legs": StylePalette.EARTH, "hair": StylePalette.WOOD, "style": &"braid", "chest": 0.91, "waist": 0.84, "hips": 1.0, "limbs": 0.88,
		"neck": 0.82, "jaw": 0.82, "brow": 0.55, "gloves": StylePalette.LEATHER},
	&"boy": {"skirt": [StylePalette.EARTH, 0.34], "legs": StylePalette.WOOD, "hair": StylePalette.WOOD, "chest": 0.86, "waist": 0.86, "hips": 0.88, "limbs": 0.84, "neck": 0.8, "jaw": 0.86,
		"brow": 0.6},
	&"deserter": {"hair": StylePalette.EARTH, "legs": StylePalette.SLATE_DARK, "skirt": [StylePalette.EARTH, 0.3], "limbs": 0.95},
	# Los del prólogo.
	# El anciano y el niño: bajo la capucha no se les ve la cara (hasta el epílogo).
	&"by_the_fire": {"skin": StylePalette.SLATE_DARK, "hood": StylePalette.SLATE_DARK, "brow": 0.0, "skirt": [StylePalette.SLATE_DARK, 0.5]},
	&"young_kael": {"hair": StylePalette.LEATHER, "chest": 0.9, "waist": 0.88, "limbs": 0.88, "neck": 0.86, "jaw": 0.88, "skirt": [StylePalette.LEATHER, 0.2]},
	&"regent": {"hair": StylePalette.ASH, "beard": StylePalette.ASH, "waist": 1.05, "skirt": [StylePalette.SLATE_DARK, 0.66],
		"legs": StylePalette.SLATE_DARK},
	&"lira": {"hair": StylePalette.LEATHER, "style": &"braid", "chest": 0.84, "waist": 0.84, "hips": 0.9, "limbs": 0.82, "neck": 0.78, "jaw": 0.84,
		"brow": 0.5, "skirt": [StylePalette.STEEL, 0.5]},
	&"dov": {"skirt": [StylePalette.LEATHER, 0.24], "legs": StylePalette.SLATE_DARK, "hair": StylePalette.ASH, "beard": StylePalette.ASH, "waist": 1.1, "chest": 1.03},
}

static var _made: Dictionary[String, ArrayMesh] = {}

var _skeleton: Skeleton3D
var _look: Dictionary
var _shirt: Color
var _unit: float
var _points := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()
var _bones := PackedInt32Array()
var _weights := PackedFloat32Array()


## Viste el esqueleto con su cuerpo y esconde la malla que traía. Los iguales comparten malla.
static func wear(skeleton: Skeleton3D, kind: StringName, shirt: Color) -> MeshInstance3D:
	for child in skeleton.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false
	var key: String = "%s %s" % [kind, shirt.to_html()]
	if not _made.has(key):
		var maker := BodyMesh.new()
		maker._skeleton = skeleton
		maker._look = COMMON.merged(LOOKS.get(kind, {}), true)
		maker._shirt = shirt
		_made[key] = maker._make()
	var body := MeshInstance3D.new()
	body.name = "Body"
	body.mesh = _made[key]
	body.skin = skeleton.create_skin_from_rest_transforms()
	body.add_to_group("bodies")
	skeleton.add_child(body)
	body.skeleton = NodePath("..")
	return body


## Solo la cabeza, para la gente que no usa el esqueleto (Villager): la unión con el cuello queda en el origen, mira a
## +Z y `look` cambia lo que haga falta de COMMON.
static func head(look: Dictionary, size: float) -> ArrayMesh:
	var key: String = "%s %.2f" % [look, size]
	if not _made.has(key):
		var maker := BodyMesh.new()
		maker._look = COMMON.merged(look, true)
		maker._unit = size
		maker._head()
		_made[key] = maker._sew()
	return _made[key]


func _make() -> ArrayMesh:
	_unit = (_at(&"Head").y - _at(&"Hips").y) / TORSO
	_torso()
	_skirt()
	_head()
	for side: StringName in [&"Left", &"Right"]:
		_arm(side)
		_leg(side)
	return _sew()


func _sew() -> ArrayMesh:
	var surface: Array = []
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX] = _points
	surface[Mesh.ARRAY_NORMAL] = _normals
	surface[Mesh.ARRAY_COLOR] = _colors
	if _skeleton:
		surface[Mesh.ARRAY_BONES] = _bones
		surface[Mesh.ARRAY_WEIGHTS] = _weights
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	mesh.surface_set_material(0, BlockBatch.paint())
	return mesh


# --- Las partes (en la postura de reposo: de pie, brazos en cruz, mirando a +Z) ----------------------

func _torso() -> void:
	var hips: Vector3 = _at(&"Hips")
	var spine: Vector3 = _at(&"Spine")
	var spine1: Vector3 = _at(&"Spine1")
	var spine2: Vector3 = _at(&"Spine2")
	var neck: Vector3 = _at(&"Neck")
	var head: Vector3 = _at(&"Head")
	var shoulder: float = _at(&"LeftArm").y
	var c: float = _look["chest"]
	var w: float = _look["waist"]
	var h: float = _look["hips"]
	var n: float = _look["neck"]
	var legs: Color = _look["legs"]
	var skin: Color = _look["skin"]
	_loft([
		_ring(hips + _v(0, -0.12, 0), 0.08 * h, 0.06, 0.07, {&"Hips": 1.0}, legs),
		_ring(hips + _v(0, -0.07, 0), 0.155 * h, 0.095, 0.115 * h, {&"Hips": 1.0}, legs),
		_ring(hips + _v(0, 0.0, 0), 0.168 * h, 0.105, 0.115 * h, {&"Hips": 1.0}, _shirt),
		_ring(spine, 0.145 * w, 0.105 * w, 0.09, {&"Hips": 0.5, &"Spine": 0.5}, _shirt),
		_ring(spine1, 0.148 * lerpf(w, c, 0.4), 0.112 * w, 0.095, {&"Spine": 0.5, &"Spine1": 0.5}, _shirt),
		_ring(spine2, 0.17 * c, 0.125 * c, 0.108, {&"Spine1": 0.4, &"Spine2": 0.6}, _shirt),
		_ring(Vector3(spine2.x, shoulder - 0.03 * _unit, spine2.z), 0.178 * c, 0.115 * c, 0.112, {&"Spine2": 1.0}, _shirt),
		_ring(Vector3(neck.x, shoulder + 0.035 * _unit, neck.z - 0.005 * _unit), 0.145 * c, 0.078, 0.088, {&"Spine2": 1.0}, _shirt),
		_ring(neck + _v(0, 0.012, 0), 0.078 * n, 0.06, 0.066, {&"Spine2": 0.6, &"Neck": 0.4}, skin),
		_ring(neck + _v(0, 0.035, 0.004), 0.058 * n, 0.054, 0.054, {&"Neck": 1.0}, skin),
		_ring(head + _v(0, 0.03, 0.008), 0.054 * n, 0.05, 0.05, {&"Neck": 0.4, &"Head": 0.6}, skin),
	], 0.86)


func _head() -> void:
	var at: Vector3 = _at(&"Head")
	var on: Dictionary = {&"Head": 1.0}
	var skin: Color = _look["skin"]
	var shade: Color = skin.darkened(0.16)
	var jaw: float = _look["jaw"]
	var chin: Color = _look["beard"] if _look["beard"] else skin
	_loft([
		_ring(at + _v(0, -0.012, 0.045), 0.026 * jaw, 0.042, 0.03, on, chin),
		_ring(at + _v(0, 0.012, 0.03), 0.05 * jaw, 0.07, 0.07, on, chin),
		_ring(at + _v(0, 0.045, 0.012), 0.064 * jaw, 0.089, 0.085, on, skin if chin == skin else chin),
		_ring(at + _v(0, 0.062, 0.006), 0.068 * lerpf(jaw, 1.0, 0.4), 0.095, 0.09, on, skin),
		_ring(at + _v(0, 0.09, 0.0), 0.074, 0.098, 0.097, on, skin),
		_ring(at + _v(0, 0.118, 0.0), 0.073, 0.092, 0.1, on, skin),
		_ring(at + _v(0, 0.14, 0.0), 0.076, 0.104, 0.102, on, skin),
		_ring(at + _v(0, 0.18, 0.0), 0.073, 0.096, 0.1, on, skin),
		_ring(at + _v(0, 0.215, -0.005), 0.054, 0.066, 0.076, on, skin),
		_ring(at + _v(0, 0.232, -0.01), 0.022, 0.026, 0.032, on, skin),
	], 0.92, true)
	# Rasgos sencillos: nariz, cejas, ojos hundidos, boca y orejas.
	_wedge(at + _v(0, 0.125, 0.094), at + _v(0, 0.074, 0.122), at + _v(0, 0.066, 0.094), 0.0145, on, skin)
	var hair: Color = _look["hair"] if _look["hair"] else (_look["beard"] if _look["beard"] else StylePalette.LEATHER)
	for side: float in [-1.0, 1.0]:
		_box(at + _v(side * 0.031, 0.114, 0.0855), Vector3(0.024, 0.009, 0.012), side * 0.22, on, StylePalette.SLATE_DARK)
		_box(at + _v(side * 0.031, 0.131, 0.094), Vector3(0.036, 0.009 * float(_look["brow"]) + 0.002, 0.014), side * 0.25, on, hair)
		_box(at + _v(side * 0.076, 0.103, -0.008), Vector3(0.012, 0.045, 0.03), side * -0.3, on, shade)
	_box(at + _v(0, 0.043, 0.0985), Vector3(0.038, 0.006, 0.01), 0.0, on, skin.darkened(0.35))
	if _look["beard"]:  # El bigote.
		_box(at + _v(0, 0.056, 0.098), Vector3(0.056, 0.012, 0.016), 0.0, on, _look["beard"])
	if _look["hair"]:
		_hair(at, on, _look["hair"])
	if _look["hood"]:
		_hood(at, on, _look["hood"], _look["peak"])


## El pelo: un casquete que baja por la nuca y deja libre la cara; detrás, la coleta o la trenza.
func _hair(at: Vector3, on: Dictionary, color: Color) -> void:
	var dark: Color = color.darkened(0.12)
	_loft([
		_ring(at + _v(0, 0.045, -0.052), 0.056, 0.01, 0.052, on, dark),
		_ring(at + _v(0, 0.09, -0.035), 0.078, 0.02, 0.076, on, dark),
		_ring(at + _v(0, 0.135, -0.018), 0.084, 0.062, 0.096, on, color),
		_ring(at + _v(0, 0.165, -0.004), 0.084, 0.1, 0.11, on, color),
		_ring(at + _v(0, 0.2, -0.004), 0.074, 0.094, 0.1, on, color),
		_ring(at + _v(0, 0.232, -0.01), 0.048, 0.056, 0.064, on, color),
		_ring(at + _v(0, 0.246, -0.012), 0.014, 0.018, 0.02, on, color),
	], 0.92, true)
	match _look["style"]:
		&"tied":
			_loft([
				_ring(at + _v(0, 0.165, -0.1), 0.02, 0.02, 0.02, on, StylePalette.EARTH),
				_ring(at + _v(0, 0.15, -0.128), 0.026, 0.022, 0.022, on, color),
				_ring(at + _v(0, 0.09, -0.142), 0.024, 0.02, 0.02, on, color),
				_ring(at + _v(0, 0.02, -0.132), 0.006, 0.006, 0.006, on, dark),
			], 1.0, true)
		&"braid":
			_loft([
				_ring(at + _v(0.05, 0.06, -0.06), 0.022, 0.02, 0.02, on, color),
				_ring(at + _v(0.085, 0.01, -0.02), 0.02, 0.02, 0.02, on, dark),
				_ring(at + _v(0.095, -0.05, 0.05), 0.024, 0.02, 0.02, {&"Head": 0.5, &"Spine2": 0.5}, color),
				_ring(at + _v(0.09, -0.12, 0.11), 0.018, 0.017, 0.017, {&"Spine2": 1.0}, dark),
				_ring(at + _v(0.088, -0.18, 0.135), 0.022, 0.018, 0.018, {&"Spine2": 1.0}, color),
				_ring(at + _v(0.086, -0.25, 0.14), 0.012, 0.01, 0.01, {&"Spine2": 1.0}, StylePalette.EARTH),
				_ring(at + _v(0.086, -0.29, 0.138), 0.004, 0.004, 0.004, {&"Spine2": 1.0}, color),
			], 1.0, true)


## Capucha: cubre la nuca y los lados, asoma por encima de la frente y deja ver la cara.
func _hood(at: Vector3, on: Dictionary, color: Color, peak: float) -> void:
	var dark: Color = color.darkened(0.14)
	_loft([
		_ring(at + _v(0, -0.045, -0.02), 0.112, 0.03, 0.1, {&"Head": 0.4, &"Neck": 0.6}, dark),
		_ring(at + _v(0, 0.02, -0.025), 0.108, 0.04, 0.112, on, dark),
		_ring(at + _v(0, 0.09, -0.02), 0.106, 0.05, 0.12, on, color),
		_ring(at + _v(0, 0.15, -0.01), 0.104, 0.075, 0.122, on, color),
		_ring(at + _v(0, 0.182, 0.0), 0.1, 0.132, 0.12, on, color),
		_ring(at + _v(0, 0.225 + peak * 0.35, -0.01), 0.074, 0.098, 0.1, on, color),
		_ring(at + _v(0, 0.262 + peak, -0.035 - peak * 0.4), 0.02, 0.024, 0.032, on, color),
	], 0.95, true)


## Faldón: el borde sigue a medias a cada pierna, así se abre al dar un paso en vez de atravesarlas.
func _skirt() -> void:
	if _look["skirt"] == null:
		return
	var at: Vector3 = _at(&"Hips") + _v(0, 0.08, 0)
	var color: Color = _look["skirt"][0]
	var long: float = _look["skirt"][1]
	var w: float = 0.158 * float(_look["hips"]) * lerpf(_look["waist"], 1.0, 0.5)
	var h: float = 0.176 * float(_look["hips"])
	_loft([
		_ring(at + _v(0, 0.022, 0), w, 0.118, 0.112, {&"Hips": 1.0}, StylePalette.LEATHER),
		_ring(at + _v(0, -0.028, 0), w * 1.04, 0.122, 0.118, {&"Hips": 1.0}, StylePalette.LEATHER),
		_ring(at + _v(0, -0.03, 0), w * 1.01, 0.118, 0.114, {&"Hips": 1.0}, color),
		_ring(at + _v(0, -0.1, 0), h, 0.128, 0.13, {&"Hips": 1.0}, color),
		_ring(at + _v(0, -0.05 - long * 0.55, 0), h + long * 0.1, 0.132 + long * 0.1, 0.134 + long * 0.1, {&"Hips": 0.6, LEGS: 0.4}, color),
		_ring(at + _v(0, -0.03 - long, 0), h + long * 0.17, 0.136 + long * 0.17, 0.138 + long * 0.17, {&"Hips": 0.4, LEGS: 0.6}, color.darkened(0.2)),
	], 0.9)


func _arm(side: StringName) -> void:
	var root := StringName(side + "Shoulder")
	var upper := StringName(side + "Arm")
	var fore := StringName(side + "ForeArm")
	var hand := StringName(side + "Hand")
	var a: Vector3 = _at(upper)
	var b: Vector3 = _at(fore)
	var c: Vector3 = _at(hand)
	var k: float = _look["limbs"]
	var skin: Color = _look["skin"]
	var glove: Color = _look["gloves"] if _look["gloves"] else skin
	var way: Vector3 = (b - a).normalized()
	var low: Vector3 = (c - b).normalized()
	_loft([
		_tube(a - way * 0.075 * _unit, way, 0.052, {&"Spine2": 0.7, root: 0.3}, _shirt),
		_tube(a - way * 0.03 * _unit, way, 0.068 * k, {root: 0.7, upper: 0.3}, _shirt),
		_tube(a + way * 0.02 * _unit, way, 0.068 * k, {root: 0.3, upper: 0.7}, _shirt),
		_tube(a + way * 0.075 * _unit, way, 0.06 * k, {upper: 1.0}, _shirt),
		_tube(a.lerp(b, 0.62), way, 0.05 * k, {upper: 1.0}, _shirt),
		_tube(a.lerp(b, 0.9), way, 0.045 * k, {upper: 0.8, fore: 0.2}, _shirt),
		_tube(b.lerp(c, 0.06), low, 0.046 * k, {upper: 0.25, fore: 0.75}, _shirt),
		_tube(b.lerp(c, 0.28), low, 0.05 * k, {fore: 1.0}, _shirt),
		_tube(b.lerp(c, 0.84), low, 0.038 * k, {fore: 1.0}, _shirt),
		_tube(b.lerp(c, 0.85), low, 0.03 * k, {fore: 0.9, hand: 0.1}, glove),
		_tube(c, low, 0.029 * k, {fore: 0.4, hand: 0.6}, glove),
	], 1.0)
	# La mano, medio cerrada sobre lo que empuña, y el pulgar por delante.
	var on: Dictionary = {hand: 1.0}
	var up := Vector3.UP * _unit * k
	var front := Vector3.BACK * _unit * k
	_loft([
		[c + low * 0.0 * _unit, up * 0.026, front * 0.03, front * 0.03, on, glove],
		[c + low * 0.035 * _unit, up * 0.023, front * 0.044, front * 0.04, on, glove],
		[c + low * 0.08 * _unit - up * 0.006, up * 0.024, front * 0.043, front * 0.042, on, glove],
		[c + low * 0.115 * _unit - up * 0.018, up * 0.022, front * 0.038, front * 0.038, on, glove],
		[c + low * 0.125 * _unit - up * 0.04, up * 0.013, front * 0.032, front * 0.033, on, glove],
	], 0.8, true)
	_loft([
		[c + low * 0.02 * _unit + front * 0.026, up * 0.013, front * 0.014, front * 0.014, on, glove],
		[c + low * 0.055 * _unit + front * 0.05 - up * 0.008, up * 0.013, front * 0.012, front * 0.012, on, glove],
		[c + low * 0.09 * _unit + front * 0.05 - up * 0.022, up * 0.008, front * 0.008, front * 0.008, on, glove],
	], 1.0, true)


func _leg(side: StringName) -> void:
	var upper := StringName(side + "UpLeg")
	var lower := StringName(side + "Leg")
	var foot := StringName(side + "Foot")
	var a: Vector3 = _at(upper)
	var b: Vector3 = _at(lower)
	var c: Vector3 = _at(foot)
	var k: float = _look["limbs"]
	var legs: Color = _look["legs"]
	var boots: Color = _look["boots"]
	var way: Vector3 = (b - a).normalized()
	var low: Vector3 = (c - b).normalized()
	_loft([
		_tube(a - way * 0.02 * _unit, way, 0.084 * k, {&"Hips": 0.7, upper: 0.3}, legs),
		_tube(a + way * 0.05 * _unit, way, 0.09 * k, {&"Hips": 0.3, upper: 0.7}, legs),
		_tube(a.lerp(b, 0.3), way, 0.084 * k, {upper: 1.0}, legs),
		_tube(a.lerp(b, 0.7), way, 0.066 * k, {upper: 1.0}, legs),
		_tube(a.lerp(b, 0.94), way, 0.058 * k, {upper: 0.7, lower: 0.3}, legs),
		_tube(b.lerp(c, 0.07), low, 0.057 * k, {upper: 0.25, lower: 0.75}, legs),
		_tube(b.lerp(c, 0.26), low, 0.06 * k, {lower: 1.0}, legs),
		_tube(b.lerp(c, 0.42), low, 0.056 * k, {lower: 1.0}, legs),
	], 1.0)
	var ground: Vector3 = Vector3(c.x, 0.0, c.z)
	_loft([
		_tube(b.lerp(c, 0.36), low, 0.06 * k, {lower: 1.0}, boots),
		_tube(b.lerp(c, 0.4), low, 0.067 * k, {lower: 1.0}, boots),
		_tube(b.lerp(c, 0.7), low, 0.057 * k, {lower: 1.0}, boots),
		_tube(b.lerp(c, 0.92), low, 0.047 * k, {lower: 0.7, foot: 0.3}, boots),
		_tube(c + _v(0, -0.02, 0), low, 0.05 * k, {lower: 0.2, foot: 0.8}, boots),
	], 1.0)
	# El pie, del talón a la punta; la punta dobla si el esqueleto tiene ese hueso.
	var toe := StringName(side + "ToeBase")
	var tip: Dictionary = {toe: 1.0} if _skeleton.find_bone(Bones.name(toe)) >= 0 else {foot: 1.0}
	var on: Dictionary = {foot: 1.0}
	var up := Vector3.UP * _unit
	var wide := Vector3.RIGHT * _unit * sqrt(k)
	_loft([
		[ground + _v(0, 0.045, -0.075), wide * 0.022, up * 0.03, up * 0.035, on, boots],
		[ground + _v(0, 0.05, -0.05), wide * 0.036, up * 0.045, up * 0.048, on, boots],
		[ground + _v(0, 0.055, 0.0), wide * 0.04, up * 0.055, up * 0.053, on, boots],
		[ground + _v(0, 0.045, 0.06), wide * 0.043, up * 0.045, up * 0.043, on, boots],
		[ground + _v(0, 0.034, 0.12), wide * 0.047, up * 0.032, up * 0.032, tip, boots],
		[ground + _v(0, 0.026, 0.165), wide * 0.036, up * 0.022, up * 0.024, tip, boots],
		[ground + _v(0, 0.022, 0.183), wide * 0.014, up * 0.01, up * 0.016, tip, boots],
	], 0.75)


# --- Herramientas ----------------------------------------------------------------------------------

func _at(bone: StringName) -> Vector3:
	if _skeleton == null:
		return Vector3.ZERO
	return _skeleton.get_bone_global_rest(_skeleton.find_bone(Bones.name(bone))).origin


func _v(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z) * _unit


## Anillo horizontal: ancho, cuánto sale por delante y por detrás.
func _ring(center: Vector3, wide: float, front: float, back: float, weights: Dictionary, color: Color) -> Array:
	return [center, Vector3.RIGHT * wide * _unit, Vector3.BACK * front * _unit, Vector3.BACK * back * _unit, weights, color]


## Anillo redondo alrededor de un brazo o una pierna que va hacia `way`.
func _tube(center: Vector3, way: Vector3, radius: float, weights: Dictionary, color: Color) -> Array:
	var side: Vector3 = way.cross(Vector3.BACK).normalized() * radius * _unit
	var front: Vector3 = side.cross(way).normalized() * radius * _unit
	return [center, side, front, front, weights, color]


## Piel entre anillos, tapada por los dos extremos. `round_` < 1 la hace más cuadrada; `flat`, a facetas.
## El color de cada tramo es el de su anillo de abajo.
func _loft(rings: Array, round_: float, flat: bool = false) -> void:
	var grid: Array[PackedVector3Array] = []
	for ring: Array in rings:
		var loop := PackedVector3Array()
		for i in SIDES:
			var angle: float = TAU * (i + 0.5) / SIDES
			var x: float = signf(cos(angle)) * pow(absf(cos(angle)), round_)
			var z: float = signf(sin(angle)) * pow(absf(sin(angle)), round_)
			loop.append(ring[0] + ring[1] * x + (ring[2] if z > 0.0 else ring[3]) * z)
		grid.append(loop)
	var smooth: Array[PackedVector3Array] = []
	for r in rings.size():
		var normals := PackedVector3Array()
		for i in SIDES:
			var around: Vector3 = grid[r][(i + 1) % SIDES] - grid[r][(i + SIDES - 1) % SIDES]
			var along: Vector3 = grid[mini(r + 1, rings.size() - 1)][i] - grid[maxi(r - 1, 0)][i]
			var normal: Vector3 = around.cross(along).normalized()
			normals.append(normal if normal.dot(grid[r][i] - rings[r][0]) >= 0.0 else -normal)
		smooth.append(normals)
	for r in rings.size() - 1:
		var middle: Vector3 = (rings[r][0] + rings[r + 1][0]) * 0.5
		for i in SIDES:
			var j: int = (i + 1) % SIDES
			var at: Array = [[r, i], [r, j], [r + 1, j], [r, i], [r + 1, j], [r + 1, i]]
			for t in [0, 3]:
				var tri: Array = [at[t], at[t + 1], at[t + 2]]
				var p: Array = tri.map(func(c: Array) -> Vector3: return grid[c[0]][c[1]])
				var n: Array = [] if flat else tri.map(func(c: Array) -> Vector3: return smooth[c[0]][c[1]])
				_triangle(p, n, tri.map(func(c: Array) -> Dictionary: return _spread(rings[c[0]][4], c[1])), rings[r][5], middle)
	for end: int in [0, rings.size() - 1]:
		var inside: Vector3 = rings[1][0] if end == 0 else rings[end - 1][0]
		for i in SIDES:
			var on: Dictionary = rings[end][4]
			_triangle([rings[end][0], grid[end][i], grid[end][(i + 1) % SIDES]], [], [_spread(on, -1), _spread(on, i), _spread(on, (i + 1) % SIDES)], rings[end][5], inside)


## Reparte el peso de LEGS entre la pierna izquierda (+X) y la derecha según el punto `i` del anillo (−1: el centro).
static func _spread(weights: Dictionary, i: int) -> Dictionary:
	if not weights.has(LEGS):
		return weights
	var left: float = 0.5 if i < 0 else smoothstep(-0.8, 0.8, cos(TAU * (i + 0.5) / SIDES))
	return {&"Hips": weights[&"Hips"], &"LeftUpLeg": weights[LEGS] * left, &"RightUpLeg": weights[LEGS] * (1.0 - left)}


## Cuña de tres puntos (arriba, punta, base) con algo de ancho: la nariz.
func _wedge(top: Vector3, tip: Vector3, base: Vector3, wide: float, on: Dictionary, color: Color) -> void:
	var l: Vector3 = base - Vector3.RIGHT * wide * _unit
	var r: Vector3 = base + Vector3.RIGHT * wide * _unit
	var inside: Vector3 = (top + base) * 0.5 - Vector3.BACK * 0.02 * _unit
	for tri: Array in [[top, tip, l], [top, tip, r], [tip, l, r]]:
		_triangle(tri, [], [on, on, on], color, inside)


## Caja pequeña, girada `turn` sobre el eje vertical.
func _box(center: Vector3, size: Vector3, turn: float, on: Dictionary, color: Color) -> void:
	var basis := Basis(Vector3.UP, turn).scaled_local(size * 0.5 * _unit)
	for axis in 3:
		for way: float in [-1.0, 1.0]:
			var out := Vector3.ZERO
			out[axis] = way
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = 1.0
			var v := Vector3.ZERO
			v[(axis + 2) % 3] = 1.0
			var corner: Array = [out - u - v, out + u - v, out + u + v, out - u + v].map(func(p: Vector3) -> Vector3: return center + basis * p)
			_triangle([corner[0], corner[1], corner[2]], [], [on, on, on], color, center)
			_triangle([corner[0], corner[2], corner[3]], [], [on, on, on], color, center)


## Un triángulo que mira hacia fuera de `inside`. Sin normales, a faceta.
func _triangle(p: Array, normals: Array, weights: Array, color: Color, inside: Vector3) -> void:
	var out: Vector3 = (p[1] - p[0]).cross(p[2] - p[0])
	if out.length_squared() < 1e-14:
		return
	var order: Array = [0, 2, 1]
	if out.dot((p[0] + p[1] + p[2]) / 3.0 - inside) < 0.0:
		out = -out
		order = [0, 1, 2]
	for i: int in order:
		_points.append(p[i])
		_normals.append(out.normalized() if normals.is_empty() else normals[i])
		_colors.append(color)
		if _skeleton == null:
			continue
		var bones: Array = (weights[i] as Dictionary).keys()
		for slot in 4:
			_bones.append(_skeleton.find_bone(Bones.name(bones[slot])) if slot < bones.size() else 0)
			_weights.append(weights[i][bones[slot]] if slot < bones.size() else 0.0)
