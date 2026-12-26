class_name BodyMesh
extends RefCounted
## El cuerpo de la gente que se mueve con el esqueleto común: cabeza con cara, manos, camisa, pantalón y botas, en una
## sola malla de pocas caras y con el color en los vértices (docs/16 §3 y §4: 1 llamada de dibujo, < 8.000 triángulos).
## Se calcula a partir de la postura de reposo del esqueleto (Bones), así que se ajusta a cualquiera con estos huesos, y
## sustituye a la malla que traiga el modelo. Es obra propia: no usa ningún modelo descargado.
## Uso: BodyMesh.wear(esqueleto, &"ilse", color_de_la_camisa). Lo que va por encima (cascos, capas…) lo pone Outfit.

## Puntos por anillo: el tronco, la cabeza y la ropa ancha; y los brazos y las piernas. Con 14, el punto 3 queda justo
## delante y el 10 justo detrás: ahí van la nariz, la abertura del chaleco y la raya de la espalda.
const SIDES: int = 14
const LIMB_SIDES: int = 11
## La cabeza, algo mayor que la real y más metida en los hombros: a la distancia de la cámara se lee mejor.
const HEAD: float = 1.12
const HEAD_DROP: float = 0.022
## Medidas pensadas para un esqueleto con esta distancia de la cadera a la cabeza (m); en otro se escalan.
const TORSO: float = 0.6
## En los pesos de un anillo: lo que toca a las piernas, repartido entre las dos según el lado de cada punto.
const LEGS: StringName = &"Legs"

## Lo que distingue a cada uno. chest, waist, hips, limbs y neck multiplican grosores; jaw, el ancho de la mandíbula.
## quilt: chaleco acolchado, a tiras cosidas. patch: remiendos de ese color. ragged: bajos deshilachados (m). studs: remaches en
## el chaleco. cover: [prenda, color] que lleva en la cabeza (HeadMesh._cover). tails: lo que cuelgan por detrás los faldones del gabán. face: los rasgos (HeadMesh.FACE). hat: lleva casco o gorro (el pelo solo asoma). blank: capucha sin cara.
## hair vacío = nada. style: &"short", &"tied" (coleta) o &"braid" (trenza). hood: capucha, y peak lo que sube su punta.
## skirt: [color, largo] del faldón, que se abre con las piernas. vest: chaleco (open: abierto por delante y con cordones).
## mantle: esclavina [color, ancho, largo]. cowl: pañuelo o cuello de piel (fur), y tail, su punta colgando. strap: correa
## cruzada, −1 o 1 según el hombro. sash: faja. fringe: flequillo (si no, el pelo abierto a los lados). shirt: camisa de otro color. apron: mandil [color, largo]. trim: el ribete de chaleco y faldón.
const COMMON: Dictionary = {"chest": 1.0, "waist": 1.0, "hips": 1.0, "limbs": 1.0, "neck": 1.0, "jaw": 1.0, "brow": 1.0,
	"skin": StylePalette.SKIN, "legs": StylePalette.EARTH, "boots": StylePalette.LEATHER, "gloves": null, "hair": null,
	"style": &"short", "beard": null, "hood": null, "peak": 0.0, "skirt": null,
	"vest": null, "open": true, "mantle": null, "cowl": null, "fur": false, "tail": false, "strap": 0, "sash": null, "apron": null, "trim": null,
	"fringe": true, "shirt": null, "face": {}, "hat": false, "blank": false,
	"quilt": false, "patch": null, "ragged": 0.0, "studs": false, "tails": 0.0, "cover": null,
	"gear": [], "tassets": null, "knees": null, "collar": null, "pelt": null, "chain": false}
## Lo que cada uno lleva encima además de la ropa: su oficio se lee en el cinto. gear: cosas colgadas del cinto (_gear), de la
## derecha hacia atrás. tassets: escarcelas (láminas que cubren las caderas). knees: rodilleras. collar: cuello levantado. pelt:
## piel sobre los hombros. chain: cadena de cargo.
const KIT: Dictionary[StringName, Dictionary] = {
	&"kael": {"skin": Color("a87d64"), "tails": 0.4, "ragged": 0.014, "gear": [&"flask", &"rope", &"pouch", &"knife"], "knees": StylePalette.LEATHER},
	&"soldier": {"tassets": StylePalette.SLATE_DARK, "gear": [&"pouch", &"knife"], "chest": 1.05},
	&"hornblower": {"gear": [&"pouch", &"flask"], "knees": StylePalette.EARTH},
	&"spearman": {"tassets": StylePalette.SLATE, "gear": [&"pouch"], "limbs": 0.94, "chest": 1.02},
	&"archer": {"tails": 0.16, "gear": [&"knife", &"rope"], "knees": StylePalette.EARTH},
	&"bandit": {"tails": 0.2, "gear": [&"flask", &"rope", &"knife"], "knees": StylePalette.LEATHER, "chest": 1.06},
	&"varga": {"skin": Color("8d695a"), "tails": 0.26, "tassets": StylePalette.SLATE, "knees": StylePalette.SLATE},
	&"bram": {"waist": 1.36, "gear": [&"keys", &"tools"], "knees": StylePalette.LEATHER},
	&"trapper": {"pelt": StylePalette.EARTH, "gear": [&"knife", &"pouch"], "tails": 0.12},
	&"shield_guard": {"tassets": StylePalette.SLATE_DARK, "knees": StylePalette.SLATE, "gear": [&"pouch"]},
	&"crossbowman": {"gear": [&"flask", &"tools"], "collar": StylePalette.SLATE},
	&"sapper": {"gear": [&"flask", &"tools"], "knees": StylePalette.LEATHER},
	&"orme": {"gear": [&"book", &"tools"], "collar": StylePalette.SLATE},
	&"ilse": {"skin": Color("b98468"), "tails": 0.22, "gear": [&"pouch", &"knife"], "knees": StylePalette.LEATHER},
	&"boy": {"gear": [&"rope"]},
	&"aren": {"skin": Color("a37d69"), "tassets": StylePalette.SLATE_DARK, "gear": [&"pouch", &"book"]},
	&"deserter": {"gear": [&"flask"], "collar": StylePalette.SLATE_DARK},
	&"old_kael": {"tails": 0.36, "gear": [&"flask", &"pouch"]},
	&"regent": {"skin": Color("b98b73"), "collar": StylePalette.SLATE_DARK, "chain": true, "gear": [&"keys", &"book"]},
	&"dov": {"gear": [&"flask", &"knife", &"pouch"], "knees": StylePalette.LEATHER},
}
const GREY_EYE := Color("5b6b74")
const GREEN_EYE := Color("55633d")
const LOOKS: Dictionary[StringName, Dictionary] = {
	&"kael": {"tails": 0.24, "patch": StylePalette.EARTH, "ragged": 0.006, "face": {"stubble": 0.7, "gaunt": 0.35, "nose": 1.05, "bend": 0.0016, "lids": 0.3, "age": 0.15, "eye": GREY_EYE}, "shirt": StylePalette.STONE, "vest": StylePalette.LEATHER, "cowl": StylePalette.SLATE, "strap": 1, "legs": StylePalette.SLATE_DARK, "hair": StylePalette.LEATHER, "style": &"tied", "chest": 1.04,
		"skirt": [StylePalette.LEATHER, 0.17]},
	&"soldier": {"quilt": true, "hat": true, "hair": StylePalette.EARTH, "face": {"stubble": 0.5, "nose_w": 1.2, "cheek": 0.8, "lids": 0.35}, "vest": StylePalette.SLATE_DARK, "open": false, "cowl": StylePalette.EARTH, "sash": StylePalette.RUST, "legs": StylePalette.SLATE_DARK, "gloves": StylePalette.LEATHER, "skirt": [StylePalette.EARTH, 0.3]},
	&"hornblower": {"quilt": true, "hat": true, "face": {"warm": 0.3, "young": 0.3, "nose": 1.15, "gaunt": 0.5, "freckles": 0.6, "eyes": 1.06, "eye": GREEN_EYE}, "vest": StylePalette.SLATE, "open": false, "cowl": StylePalette.BONE, "sash": StylePalette.STRAW, "strap": 1, "skirt": [StylePalette.EARTH, 0.3], "legs": StylePalette.SLATE_DARK, "gloves": StylePalette.LEATHER, "hair": StylePalette.EARTH, "limbs": 0.96},
	&"spearman": {"quilt": true, "studs": true, "hat": true, "hair": StylePalette.LEATHER, "jaw": 0.93, "face": {"nose": 1.1, "bend": -0.002, "stubble": 0.9, "gaunt": 0.4, "age": 0.3}, "vest": StylePalette.SLATE, "open": false, "mantle": [StylePalette.SLATE_DARK, 0.225, 0.12], "skirt": [StylePalette.SLATE, 0.42], "legs": StylePalette.EARTH, "limbs": 0.96},
	&"archer": {"ragged": 0.01, "jaw": 0.92, "face": {"gaunt": 0.4, "nose": 1.1, "eye": GREEN_EYE}, "vest": StylePalette.LEATHER, "mantle": [StylePalette.MOSS, 0.22, 0.13], "strap": -1, "hood": StylePalette.MOSS, "skirt": [StylePalette.LEATHER, 0.22], "legs": StylePalette.LEATHER, "limbs": 0.93, "chest": 0.95, "beard": StylePalette.WOOD},
	&"bandit": {"patch": StylePalette.ASH, "ragged": 0.02, "face": {"bend": 0.0035, "nose_w": 1.25, "lids": 0.45, "gaunt": 0.5, "age": 0.35}, "vest": StylePalette.EARTH, "cowl": StylePalette.ASH, "tail": true, "strap": -1, "hair": StylePalette.EARTH, "skirt": [StylePalette.WOOD, 0.2], "legs": StylePalette.SLATE_DARK, "beard": StylePalette.LEATHER, "waist": 1.08},
	&"varga": {"face": {"fem": 0.9, "cheek": 1.2, "nose": 0.9, "nose_w": 0.85, "chin": 0.8, "lids": 0.35, "gaunt": 0.2, "lips": 1.0, "age": 0.15, "tilt": -0.09, "eye": GREY_EYE}, "vest": StylePalette.SLATE_DARK, "open": false, "sash": StylePalette.RUST, "trim": StylePalette.SLATE, "fringe": false, "skirt": [StylePalette.SLATE_DARK, 0.34], "legs": StylePalette.SLATE_DARK, "hair": StylePalette.LEATHER, "style": &"tied", "chest": 0.95, "waist": 0.88, "hips": 1.02,
		"limbs": 0.92, "neck": 0.86, "jaw": 0.92, "brow": 0.6, "gloves": StylePalette.LEATHER},
	&"bram": {"patch": StylePalette.LEATHER, "ragged": 0.012, "face": {"warm": 0.3, "nose_w": 1.45, "nose": 1.05, "bend": 0.003, "age": 0.8, "lids": 0.55, "cheek": 1.2, "long": 0.02, "eyes": 0.94, "eye": GREY_EYE}, "apron": [StylePalette.LEATHER, 0.44], "strap": 1, "skirt": [StylePalette.EARTH, 0.2], "chest": 1.18, "waist": 1.28, "hips": 1.12, "limbs": 1.22, "neck": 1.3, "jaw": 1.16, "legs": StylePalette.EARTH, "beard": StylePalette.ASH},
	&"trapper": {"ragged": 0.014, "face": {"cheek": 1.2, "nose_w": 1.15, "lids": 0.4, "long": 0.035, "age": 0.3}, "vest": StylePalette.LEATHER, "cowl": StylePalette.EARTH, "fur": true, "strap": 1, "hood": StylePalette.WOOD, "peak": 0.02, "skirt": [StylePalette.EARTH, 0.28], "legs": StylePalette.EARTH, "beard": StylePalette.WOOD, "gloves": StylePalette.LEATHER},
	&"shield_guard": {"quilt": true, "studs": true, "hat": true, "face": {"nose_w": 1.3, "chin": 1.3, "stubble": 0.8, "eyes": 0.95, "lids": 0.4}, "vest": StylePalette.SLATE, "open": false, "cowl": StylePalette.BONE, "skirt": [StylePalette.SLATE, 0.32], "chest": 1.1, "waist": 1.1, "limbs": 1.1, "neck": 1.1, "legs": StylePalette.SLATE_DARK, "gloves": StylePalette.LEATHER,
		"hair": StylePalette.WOOD},
	# Los de Orme: obreros, no soldados. Mandil de cuero y nada de rojo.
	&"crossbowman": {"hat": true, "face": {"nose": 1.12, "nose_w": 1.15, "age": 0.35, "freckles": 0.5, "eye": GREEN_EYE}, "apron": [StylePalette.LEATHER, 0.4], "cowl": StylePalette.STRAW, "skirt": [StylePalette.SLATE, 0.2], "legs": StylePalette.SLATE_DARK, "hair": StylePalette.WOOD, "beard": StylePalette.WOOD, "gloves": StylePalette.LEATHER, "waist": 1.06},
	&"orme": {"hat": true, "face": {"warm": 0.3, "nose": 1.22, "age": 1.0, "gaunt": 0.6, "lids": 0.4, "long": 0.015, "tilt": 0.1, "eye": GREY_EYE}, "apron": [StylePalette.LEATHER, 0.62], "vest": StylePalette.SLATE, "strap": -1, "skirt": [StylePalette.SLATE, 0.3], "legs": StylePalette.EARTH, "gloves": StylePalette.LEATHER, "beard": StylePalette.ASH, "hair": StylePalette.ASH, "waist": 1.08, "chest": 0.97},
	&"sapper": {"hat": true, "face": {"nose_w": 1.4, "cheek": 0.9, "eyes": 0.93, "age": 0.3, "long": 0.02}, "apron": [StylePalette.LEATHER, 0.5], "strap": -1, "skirt": [StylePalette.EARTH, 0.22], "legs": StylePalette.EARTH, "gloves": StylePalette.LEATHER, "beard": StylePalette.LEATHER, "hair": StylePalette.LEATHER, "chest": 1.14, "waist": 1.14, "hips": 1.06, "limbs": 1.18, "neck": 1.2, "jaw": 1.08},
	&"ilse": {"face": {"warm": 0.25, "fem": 1.0, "nose": 0.8, "chin": 0.7, "nose_w": 0.82, "cheek": 1.15, "freckles": 0.8, "eyes": 1.08, "tilt": -0.05, "eye": GREEN_EYE}, "vest": StylePalette.LEATHER, "mantle": [StylePalette.ASH, 0.215, 0.15], "cowl": StylePalette.BONE, "fur": true, "strap": -1, "skirt": [StylePalette.LEATHER, 0.3], "legs": StylePalette.EARTH, "hair": StylePalette.WOOD, "style": &"braid", "chest": 0.91, "waist": 0.84, "hips": 1.0, "limbs": 0.88,
		"neck": 0.82, "jaw": 0.93, "brow": 0.55, "gloves": StylePalette.LEATHER},
	&"boy": {"patch": StylePalette.MOSS, "ragged": 0.008, "hat": true, "face": {"young": 0.55, "warm": 0.4, "fem": 0.7, "nose": 0.82, "eyes": 1.16, "cheek": 0.6, "freckles": 1.0, "chin": 0.7, "lids": 0.0}, "vest": StylePalette.EARTH, "cowl": StylePalette.WOOD, "tail": true, "skirt": [StylePalette.EARTH, 0.34], "legs": StylePalette.WOOD, "hair": StylePalette.WOOD, "chest": 0.86, "waist": 0.86, "hips": 0.88, "limbs": 0.84, "neck": 0.8, "jaw": 0.86,
		"brow": 0.6},
	&"aren": {"quilt": true, "ragged": 0.012, "face": {"warm": 0.35, "age": 0.9, "gaunt": 0.8, "nose": 1.12, "bend": -0.0015, "lids": 0.5, "cheek": 1.2, "tilt": 0.08, "eye": GREY_EYE}, "vest": StylePalette.SLATE, "open": false, "cowl": StylePalette.BONE, "sash": StylePalette.STRAW, "apron": [StylePalette.BONE, 0.56], "skirt": [StylePalette.SLATE, 0.6], "legs": StylePalette.SLATE_DARK, "hair": StylePalette.ASH, "beard": StylePalette.ASH, "gloves": StylePalette.LEATHER,
		"chest": 1.08, "waist": 1.06, "limbs": 1.05, "neck": 1.05},
	&"deserter": {"patch": StylePalette.EARTH, "ragged": 0.024, "face": {"warm": 0.6, "gaunt": 0.7, "stubble": 0.9, "eyes": 1.07, "tilt": 0.08, "nose": 0.95, "chin": 0.8}, "vest": StylePalette.SLATE_DARK, "hair": StylePalette.EARTH, "legs": StylePalette.SLATE_DARK, "skirt": [StylePalette.EARTH, 0.3], "limbs": 0.95},
	# Los del prólogo.
	# El anciano y el niño: bajo la capucha no se les ve la cara (hasta el epílogo).
	&"by_the_fire": {"blank": true, "mantle": [StylePalette.SLATE_DARK, 0.24, 0.2], "skin": StylePalette.SLATE_DARK, "hood": StylePalette.SLATE_DARK, "brow": 0.0, "skirt": [StylePalette.SLATE_DARK, 0.5]},
	# El epílogo: aquí sí se les ve la cara. El anciano lleva el pelo atado, como siempre.
	&"old_kael": {"tails": 0.12, "ragged": 0.012, "patch": StylePalette.EARTH, "face": {"warm": 0.5, "gaunt": 0.7, "nose": 1.1, "bend": 0.0016, "lids": 0.5, "age": 1.0, "tilt": 0.08, "eye": GREY_EYE}, "mantle": [StylePalette.SLATE_DARK, 0.235, 0.2], "vest": StylePalette.LEATHER, "cowl": StylePalette.SLATE, "hair": StylePalette.BONE, "style": &"tied", "beard": StylePalette.ASH, "legs": StylePalette.SLATE_DARK, "skirt": [StylePalette.SLATE_DARK, 0.4], "chest": 0.96, "limbs": 0.95},
	&"washer": {"face": {"warm": 0.7, "age": 0.9, "nose_w": 1.2, "lids": 0.45, "thin": true, "tilt": 0.1}, "apron": [StylePalette.BONE, 0.5], "hair": StylePalette.ASH, "style": &"tied", "beard": StylePalette.ASH, "legs": StylePalette.EARTH, "skirt": [StylePalette.EARTH, 0.2], "limbs": 0.97},
	&"child": {"patch": StylePalette.EARTH, "face": {"young": 1.0, "warm": 0.8, "fem": 0.8, "nose": 0.75, "eyes": 1.2, "cheek": 0.5, "chin": 0.6, "lids": 0.0, "freckles": 0.5}, "vest": StylePalette.MOSS, "cowl": StylePalette.EARTH, "hair": StylePalette.LEATHER, "legs": StylePalette.EARTH, "skirt": [StylePalette.MOSS, 0.3], "chest": 0.86, "waist": 0.88, "hips": 0.88, "limbs": 0.86, "neck": 0.76, "jaw": 0.82, "brow": 0.45},
	&"young_kael": {"face": {"young": 0.4, "warm": 0.4, "fem": 0.35, "nose": 0.95, "eyes": 1.08, "chin": 0.85, "lids": 0.1, "eye": GREY_EYE}, "vest": StylePalette.LEATHER, "hair": StylePalette.LEATHER, "chest": 0.9, "waist": 0.88, "limbs": 0.88, "neck": 0.86, "jaw": 0.88, "skirt": [StylePalette.LEATHER, 0.2]},
	&"regent": {"face": {"warm": 0.6, "nose": 1.15, "nose_w": 0.9, "age": 0.7, "gaunt": 0.5, "lids": 0.5, "lips": 0.8, "tilt": -0.05}, "mantle": [StylePalette.SLATE_DARK, 0.225, 0.16], "vest": StylePalette.SLATE_DARK, "trim": StylePalette.ASH, "fringe": false, "hair": StylePalette.ASH, "beard": StylePalette.ASH, "waist": 1.05, "skirt": [StylePalette.SLATE_DARK, 0.66],
		"legs": StylePalette.SLATE_DARK},
	&"lira": {"face": {"young": 0.35, "warm": 0.7, "fem": 1.0, "nose": 0.8, "nose_w": 0.88, "eyes": 1.14, "cheek": 0.7, "chin": 0.75, "lids": 0.0, "eye": GREY_EYE}, "fringe": false, "vest": StylePalette.SLATE, "hair": StylePalette.LEATHER, "style": &"braid", "chest": 0.84, "waist": 0.84, "hips": 0.9, "limbs": 0.82, "neck": 0.78, "jaw": 0.94,
		"brow": 0.5, "skirt": [StylePalette.STEEL, 0.5]},
	&"dov": {"tails": 0.2, "ragged": 0.008, "face": {"warm": 0.5, "nose_w": 1.3, "bend": -0.003, "age": 0.85, "lids": 0.35, "cheek": 1.1, "long": 0.03, "eye": Color("5a3d22")}, "vest": StylePalette.LEATHER, "mantle": [StylePalette.SLATE, 0.235, 0.2], "cowl": StylePalette.SLATE, "skirt": [StylePalette.LEATHER, 0.24], "legs": StylePalette.SLATE_DARK, "hair": StylePalette.ASH, "beard": StylePalette.ASH, "waist": 1.1, "chest": 1.03},
}

## Los gestos de la cara y las manos (formas de mezcla de la malla): los usa BodyActing. Solo los llevan los que hablan.
const SHAPES: Array[StringName] = [&"blink", &"brows_up", &"brows_down", &"brows_sad", &"open", &"smile", &"relax"]
const ACTORS: Array[StringName] = [&"kael", &"varga", &"ilse", &"dov", &"regent", &"lira", &"young_kael", &"bram", &"boy", &"deserter", &"aren", &"old_kael", &"washer", &"child"]

## Lo alto que es cada uno (1: la medida del esqueleto). Solo cambia lo que se ve: los golpes se miden igual.
const TALL: Dictionary[StringName, float] = {
	&"bram": 1.08, &"spearman": 1.05, &"shield_guard": 1.03, &"archer": 1.03, &"varga": 1.02, &"aren": 1.03, &"regent": 1.04, &"hornblower": 0.95,
	&"bandit": 0.98, &"sapper": 0.96, &"orme": 0.95, &"crossbowman": 0.98, &"ilse": 0.95, &"trapper": 1.01, &"dov": 0.98, &"washer": 0.94, &"lira": 0.94, &"old_kael": 0.98,
}

## Los que van pintados con su lámina (PaintedBody): sin los detalles que ya están dibujados, y con el largo que tienen allí.
const PAINTED_COMMON: Dictionary = {"gear": [], "tassets": null, "chain": false, "patch": null, "strap": 0, "vest": null, "apron": null, "studs": false, "quilt": false, "knees": null, "tails": 0.0}
const PAINTED: Dictionary[StringName, Dictionary] = {
	&"kael": {"skirt": [StylePalette.LEATHER, 0.37], "tail": false},
	&"regent": {"skirt": [StylePalette.SLATE_DARK, 0.8]},
	&"aren": {"skirt": [StylePalette.SLATE, 0.62], "tail": false},
	&"varga": {"skirt": [StylePalette.SLATE_DARK, 0.4], "sash": null},
	&"bram": {"skirt": [StylePalette.LEATHER, 0.55]},
	&"orme": {"skirt": [StylePalette.LEATHER, 0.62], "hat": false, "tail": false},
	&"ilse": {"skirt": [StylePalette.LEATHER, 0.34], "tail": false, "tails": 0.0},
}

static var _made: Dictionary[String, ArrayMesh] = {}

var _skeleton: Skeleton3D
var _look: Dictionary
var _shirt: Color
var _acts: bool = false
## De quién es la cabeza sacada de su lámina (PortraitHead); vacío: se esculpe con HeadMesh.
var _portrait: StringName = &""
## Quien tiene lámina de cuerpo entero va pintado con ella (PaintedBody). `_part`: qué se está cosiendo.
var _painted: StringName = &""
var _part: StringName = &"trunk"
var _parts: Array[StringName] = []
var _unit: float
var _points := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()
var _bones := PackedInt32Array()
var _weights := PackedFloat32Array()
## Cuánto mueve cada gesto a cada punto: lo dice `_morph` (punto → {gesto: desplazamiento}) mientras se hace esa parte.
var _morph: Callable = Callable()
var _shifts: Array[Dictionary] = []
var _on_head := PackedByteArray()
## De qué es lo que se está cosiendo (Surface.Kind); −1: se adivina por el color.
var _as: int = -1
var _kinds := PackedInt32Array()
## Los anillos del tronco, para coser encima lo que lo rodea (_on_torso).
var _trunk: Array = []


## Viste el esqueleto con su cuerpo y esconde la malla que traía. Los iguales comparten malla.
static func wear(skeleton: Skeleton3D, kind: StringName, shirt: Color) -> MeshInstance3D:
	for child in skeleton.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false
	var sculpted: bool = SculptedBody.has(kind)
	var key: String = "%s %s%s" % [kind, shirt.to_html(), " esculpido" if sculpted else ""]
	if sculpted and not _made.has(key):
		_made[key] = SculptedBody.make(skeleton, kind, SHAPES if kind in ACTORS else ([] as Array[StringName]))
	if not _made.has(key):
		var maker := BodyMesh.new()
		maker._skeleton = skeleton
		maker._look = COMMON.merged(LOOKS.get(kind, {}), true).merged(KIT.get(kind, {}), true)
		if PaintedBody.has(kind):  # Lo pequeño ya está en el dibujo: solo se cose el bulto grande.
			maker._painted = kind
			maker._look.merge(PAINTED_COMMON.merged(PAINTED.get(kind, {}), true), true)
		maker._shirt = maker._look["shirt"] if maker._look["shirt"] else shirt
		maker._acts = kind in ACTORS
		maker._portrait = kind if PortraitHead.has(kind) else &""
		_made[key] = maker._make()
	var body := MeshInstance3D.new()
	body.name = "Body"
	body.mesh = _made[key]
	body.skin = SculptedBody.skin(skeleton, kind) if sculpted else skeleton.create_skin_from_rest_transforms()
	body.add_to_group("bodies")
	skeleton.add_child(body)
	body.skeleton = NodePath("..")
	if HairRig.has(kind):
		HairRig.wear(skeleton, kind)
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


## El cuerpo de la gente que no usa el esqueleto (Villager), con el suelo en y = −`up`: túnica con pliegues, esclavina,
## cordón, bufanda si `scarf` no es transparente y las mangas de `sleeves` con las manos juntas delante.
static func robe(color: Color, scarf: Color, sleeves: Array, size: float, up: float) -> ArrayMesh:
	var maker := BodyMesh.new()
	maker._look = COMMON.merged({"fur": false}, true)
	maker._unit = size
	maker._robe(color, scarf, sleeves, -up)
	return maker._sew()


func _robe(color: Color, scarf: Color, sleeves: Array, y: float) -> void:
	var on: Dictionary = {&"Hips": 1.0}
	var shade: Color = color.darkened(0.2)
	var folds: Callable = func(i: int) -> Color: return color if i % 2 == 0 else color.darkened(0.09)
	_loft([
		_ring(_v(0, y + 0.0, 0), 0.31, 0.27, 0.27, on, shade, 0.022),
		_ring(_v(0, y + 0.07, 0), 0.3, 0.26, 0.26, on, folds, 0.02),
		_ring(_v(0, y + 0.45, 0), 0.24, 0.2, 0.2, on, folds, 0.013),
		_ring(_v(0, y + 0.86, 0), 0.178, 0.145, 0.14, on, folds, 0.005),
		_ring(_v(0, y + 0.92, 0), 0.165, 0.128, 0.124, on, color),
		_ring(_v(0, y + 1.15, 0), 0.18, 0.138, 0.125, on, color),
		_ring(_v(0, y + 1.33, 0), 0.19, 0.13, 0.125, on, color),
		_ring(_v(0, y + 1.42, 0), 0.12, 0.09, 0.09, on, color),
	], 0.92)
	_loft([_ring(_v(0, y + 0.895, 0), 0.178, 0.14, 0.136, on, StylePalette.LEATHER), _ring(_v(0, y + 0.935, 0), 0.176, 0.139, 0.135, on, StylePalette.LEATHER)], 0.92)
	_lock([_v(0.05, y + 0.91, 0.14), _v(0.055, y + 0.8, 0.175), _v(0.05, y + 0.66, 0.2)], 0.012, on, StylePalette.LEATHER)
	var cape: Callable = func(i: int) -> Color: return shade if i % 2 == 0 else shade.darkened(0.1)
	_loft([
		_ring(_v(0, y + 1.16, 0), 0.262, 0.2, 0.185, on, shade.darkened(0.2), 0.016),
		_ring(_v(0, y + 1.2, 0), 0.258, 0.194, 0.18, on, cape, 0.014),
		_ring(_v(0, y + 1.33, 0), 0.225, 0.155, 0.15, on, cape, 0.006),
		_ring(_v(0, y + 1.42, 0), 0.14, 0.105, 0.105, on, cape),
		_ring(_v(0, y + 1.475, 0), 0.075, 0.07, 0.07, on, cape),
	], 0.95)
	if scarf.a > 0.0:
		_look["tail"] = true
		_cowl(_v(0, y + 1.44, 0), scarf)
	for side: float in sleeves:
		VillagerMesh.arm(self, side, color, y, true)


func _make() -> ArrayMesh:
	_unit = (_at(&"Head").y - _at(&"Hips").y) / TORSO
	_torso()
	_skirt()
	_clothes()
	_kit()
	_unit *= HEAD
	_head()
	_unit /= HEAD
	for side: StringName in [&"Left", &"Right"]:
		_part = &"arm_l" if side == &"Left" else &"arm_r"
		_arm(side)
		_part = &"leg_l" if side == &"Left" else &"leg_r"
		_leg(side)
	return _sew()


func _sew() -> ArrayMesh:
	var surface: Array = []
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX] = _points
	surface[Mesh.ARRAY_NORMAL] = _normals
	var places := PackedVector2Array()  # Dónde está en reposo cada punto, visto desde el lado al que mira su cara.
	places.resize(_points.size())
	for i in range(0, _points.size(), 3):
		var out: Vector3 = (_points[i + 1] - _points[i]).cross(_points[i + 2] - _points[i]).abs()
		for k in range(i, i + 3):
			var p: Vector3 = _points[k]
			places[k] = Vector2(p.x, p.z) if out.y > maxf(out.x, out.z) else (Vector2(p.z, p.y) if out.x > out.z else Vector2(p.x, p.y))
	if _painted:
		places = _places()
	surface[Mesh.ARRAY_TEX_UV] = places
	var made_of: Array[Surface.Kind] = []
	for i in _colors.size():
		made_of.append((_kinds[i] as Surface.Kind) if _kinds[i] >= 0 else _kind(_colors[i], _on_head[i] == 1))
	for i in _points.size():  # Sombra pintada: lo que mira al suelo, más oscuro; y un poco de grano, que no parezca plástico.
		var under: float = clampf(-_normals[i].y, 0.0, 1.0) * 0.3 - maxf(_normals[i].y, 0.0) * 0.05
		if _skeleton:  # Bajo el faldón, en las axilas y donde las botas pisan, más sombra.
			var p: Vector3 = _points[i] / _unit
			var hip: float = _at(&"Hips").y / _unit
			if _look["skirt"] and absf(p.x) < 0.24:
				under += 0.3 * smoothstep(0.0, 0.1, hip - p.y) * smoothstep(-0.12, 0.06, p.y - (hip + 0.08 - float(_look["skirt"][1]))) * (1.0 if Vector2(p.x, p.z).length() < 0.15 else 0.0)
			under += 0.16 * smoothstep(0.12, 0.0, p.y)
		if _painted:
			_colors[i] = Color.WHITE.darkened(clampf(under + (0.17 if _parts[i] == &"skin" else 0.0), 0.0, 0.6))  # El cuello, a la sombra de la barbilla.
			continue
		var grain: float = 0.05 * (absf(fmod(_points[i].dot(Vector3(127.1, 311.7, 74.7)) * 43.7, 1.0)) - 0.5)
		_colors[i] = _colors[i].darkened(under + grain) if under + grain > 0.0 else _colors[i].lightened(-under - grain)
		_colors[i] = Surface.tag(_colors[i], made_of[i])
	surface[Mesh.ARRAY_COLOR] = _colors
	if _skeleton:
		surface[Mesh.ARRAY_BONES] = _bones
		surface[Mesh.ARRAY_WEIGHTS] = _weights
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface, _shapes(mesh) if _acts else [])
	mesh.surface_set_material(0, PaintedBody.material(_painted) if _painted else Surface.material(true))
	if _portrait:
		PortraitHead.sew(mesh, _portrait, _at(&"Head") + _v(0, -HEAD_DROP, 0) * HEAD, _unit * HEAD, _skeleton.find_bone(Bones.name(&"Head")), SHAPES if _acts else ([] as Array[StringName]))
	return mesh


## Dónde cae cada punto en la lámina.
func _places() -> PackedVector2Array:
	var hips: float = _at(&"Hips").y
	var arm: float = _at(&"LeftArm").y
	var belt: float = hips + 0.08 * _unit
	var heights: Dictionary = {"neck": _at(&"Neck").y + 0.05 * _unit, "arm": arm + 0.02 * _unit, "chest": lerpf(belt, arm, 0.55), "belt": belt,
		"hem": belt - (0.035 + (float(_look["skirt"][1]) if _look["skirt"] else 0.2)) * _unit, "cape_top": arm + 0.085 * _unit,
		"cape_hem": arm - (0.035 + (float(_look["mantle"][2]) if _look["mantle"] else 0.2)) * _unit}
	var limbs: Dictionary = {}
	for side: Array in [[&"Left", "_l"], [&"Right", "_r"]]:
		var hand: Vector3 = _at(StringName(side[0] + "Hand"))
		var fore: Vector3 = _at(StringName(side[0] + "ForeArm"))
		var foot: Vector3 = _at(StringName(side[0] + "Foot"))
		limbs[StringName("arm" + side[1])] = [_at(StringName(side[0] + "Arm")), fore, hand, hand + (hand - fore).normalized() * 0.16 * _unit]
		limbs[StringName("leg" + side[1])] = [_at(StringName(side[0] + "UpLeg")), _at(StringName(side[0] + "Leg")), foot, Vector3(foot.x, 0.0, foot.z)]
	return PaintedBody.places(_painted, _points, _parts, heights, limbs)


## De qué es cada color del cuerpo: la piel y el pelo los dice su `look`; el cuero es pardo oscuro; lo demás, tela.
func _kind(color: Color, on_head: bool) -> Surface.Kind:
	var skin: Color = _look.get("skin", StylePalette.SKIN)
	if color.v > 0.8 or color.v < 0.09:
		return Surface.Kind.PLAIN  # Los ojos.
	if absf(color.h - skin.h) < 0.035 and color.s > skin.s * 0.75 and color.v > skin.v * 0.62:
		return Surface.Kind.SKIN
	for tone: Variant in [_look.get("hair"), _look.get("beard")]:
		if on_head and tone != null and _same_paint(color, tone):
			return Surface.Kind.HAIR
	return Surface.Kind.LEATHER if Surface.worn(color) == Surface.Kind.LEATHER else Surface.Kind.CLOTH


## ¿Es `color` el mismo que `tone`, más claro o más oscuro?
func _same_paint(color: Color, tone: Color) -> bool:
	return absf(color.h - tone.h) < 0.012 and absf(color.s - tone.s) < 0.07 and absf(color.v - tone.v) < 0.16


## Una copia de los puntos por cada gesto, con los suyos movidos.
func _shapes(mesh: ArrayMesh) -> Array[Array]:
	var out: Array[Array] = []
	mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	for shape: StringName in SHAPES:
		mesh.add_blend_shape(shape)
		var points: PackedVector3Array = _points.duplicate()
		for i in points.size():
			if _shifts[i].has(shape):
				points[i] += _shifts[i][shape]
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_NORMAL] = _normals
		out.append(arrays)
	return out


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
	var vest: Variant = _look["vest"]
	var open: bool = _look["open"]
	var cloth: Callable = func(i: int) -> Color:
		if vest == null:
			return _shirt if i % 2 == 0 else _shirt.darkened(0.05)
		if open and (i == 2 or i == 3):
			return _shirt
		return (vest as Color).darkened(0.13) if _look["quilt"] and i % 2 == 0 else vest
	var edge: Callable = func(i: int) -> Color: return _shirt if open and (i == 2 or i == 3) else (_look["trim"] if _look["trim"] else (vest if vest else _shirt).darkened(0.25))
	var gap: Dictionary = {2: _v(-0.024, 0, 0), 4: _v(0.024, 0, 0)} if vest and open else {}
	var puff: float = 0.0045 if _look["quilt"] else 0.0015
	_trunk = [
		_ring(hips + _v(0, -0.07, 0), 0.158 * h, 0.1, 0.118 * h, {&"Hips": 1.0}, legs),
		_ring(hips + _v(0, 0.01, 0), 0.166 * h, 0.108, 0.118 * h, {&"Hips": 1.0}, cloth, 0.0, gap),
		_ring(spine, 0.145 * w, 0.108 * w, 0.094, {&"Hips": 0.5, &"Spine": 0.5}, cloth, puff + 0.002, gap),
		_ring(spine1, 0.15 * lerpf(w, c, 0.4), 0.116 * w, 0.1, {&"Spine": 0.5, &"Spine1": 0.5}, cloth, puff, gap),
		_ring(spine2, 0.176 * c, 0.132 * c, 0.114, {&"Spine1": 0.4, &"Spine2": 0.6}, cloth, puff, gap),
		_ring(Vector3(spine2.x, shoulder - 0.045 * _unit, spine2.z), 0.186 * c, 0.13 * c, 0.12, {&"Spine2": 1.0}, cloth, puff, gap),
		_ring(Vector3(neck.x, shoulder + 0.022 * _unit, neck.z - 0.005 * _unit), 0.166 * c, 0.088, 0.1, {&"Spine2": 1.0}, edge, 0.0, gap),
		_ring(Vector3(neck.x, shoulder + 0.052 * _unit, neck.z - 0.004 * _unit), 0.11 * c, 0.076, 0.084, {&"Spine2": 1.0}, _shirt),
		_ring(neck + _v(0, 0.03, 0.0), 0.074 * n, 0.066, 0.068, {&"Spine2": 0.6, &"Neck": 0.4}, _shirt.darkened(0.15)),
		_ring(neck + _v(0, 0.036, 0.004), 0.061 * n, 0.056, 0.056, {&"Neck": 1.0}, skin),
		_ring(head + _v(0, 0.03, 0.008), 0.057 * n, 0.052, 0.052, {&"Neck": 0.4, &"Head": 0.6}, skin),
	]
	_loft(_trunk, 0.84)
	if vest and open:  # Los cordones que lo cierran.
		for k in 4:
			var y: float = lerpf(spine.y + 0.04 * _unit, shoulder - 0.05 * _unit, k / 3.0)
			_band([[y, 1.36], [y + 0.014 * _unit, 1.78]], 0.004, 0.009, vest.darkened(0.3))
			_band([[y + 0.012 * _unit, 1.78], [y + 0.026 * _unit, 1.36]], 0.003, 0.008, vest.darkened(0.45))
	if vest:
		_seams(vest, open, spine.y, shoulder)
	if _look["patch"]:  # Remiendos, cada uno a su altura.
		for spot: Array in [[0.3, 0.75, 0.034], [0.72, 2.45, 0.027], [0.5, 4.3, 0.04]]:
			var y: float = lerpf(spine.y, shoulder, spot[0])
			_band([[y, spot[1] - 0.17], [y + 0.004, spot[1] + 0.17]], spot[2] * 1.15, 0.0045, (_look["patch"] as Color).darkened(0.35))
			_band([[y, spot[1] - 0.15], [y + 0.004, spot[1] + 0.15]], spot[2], 0.0075, _look["patch"])


## Lo que hace que un chaleco parezca cosido: ribetes en la abertura, costuras a los lados y en la espalda, hiladas del
## acolchado y remaches.
func _seams(vest: Color, open: bool, low: float, high: float) -> void:
	var dark: Color = vest.darkened(0.38)
	var lines: Array = [[-0.05, 0.004], [PI + 0.05, 0.004]]
	if open:
		lines.append_array([[1.22, 0.0075], [PI - 1.22, 0.0075]])
	else:
		lines.append([PI * 1.5, 0.004])
	for line: Array in lines:
		var path: Array = []
		for k in 6:
			path.append([lerpf(low - 0.05 * _unit, high - 0.02 * _unit, k / 5.0), line[0]])
		_band(path, line[1], 0.0055, dark)
	if _look["quilt"]:
		for t: float in [0.12, 0.4, 0.68]:
			var path: Array = []
			for k in 15:
				path.append([lerpf(low, high, t), PI * 0.5 + TAU * k / 14.0])
			_band(path, 0.0035, 0.0065, dark)
	if _look["studs"]:
		for t: float in [0.05, 0.33, 0.61, 0.89]:
			for k in 5:
				_box(_on_torso(lerpf(low, high - 0.03 * _unit, t), lerpf(0.5, PI - 0.5, k / 4.0), 0.007), Vector3(0.012, 0.012, 0.009), 0.0, _trunk[_near(lerpf(low, high, t)) + 1][4], StylePalette.ASH.darkened(0.2))


func _head() -> void:
	if _portrait:
		return
	HeadMesh.build(self, _at(&"Head") + (_v(0, -HEAD_DROP, 0) if _skeleton else Vector3.ZERO))


## Mechón o punta de tela: sigue los puntos y se afina.
func _lock(path: Array, radius: float, weights: Dictionary, color: Color, last: Variant = null) -> void:
	var rings: Array = []
	for i in path.size():
		var thin: float = [1.0, 0.95, 0.75, 0.2][mini(int(3.99 * i / (path.size() - 1)), 3)]
		var way: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var side: Vector3 = way.cross(Vector3.BACK if absf(way.z) < 0.8 else Vector3.UP).normalized() * radius * thin * _unit
		var front: Vector3 = side.cross(way).normalized() * radius * thin * _unit * 0.7
		rings.append([path[i], side, front, front, last if last and i > 1 else weights, color.darkened(0.06 * (i % 2))])
	_loft(rings, 1.0, false, 5)


## Trenza por delante del hombro: nudos que se alternan, por fuera de la ropa que lleve.
func _braid(at: Vector3, on: Dictionary, color: Color) -> void:
	var out: float = 0.05 if _look["mantle"] or _look["cowl"] else 0.0
	var body: Dictionary = {&"Spine2": 1.0}
	var path: Array = [at + _v(0.066, 0.05, 0.0), at + _v(0.082, 0.005, 0.045), at + _v(0.09, -0.05, 0.1 + out), at + _v(0.088, -0.105, 0.125 + out),
		at + _v(0.084, -0.16, 0.135 + out), at + _v(0.08, -0.215, 0.138 + out), at + _v(0.078, -0.265, 0.136 + out)]
	var rings: Array = []
	for i in path.size() * 2 - 1:
		var p: Vector3 = path[i / 2] if i % 2 == 0 else (path[i / 2] + path[i / 2 + 1]) * 0.5
		var fat: float = (0.024 if i % 2 == 0 else 0.016) * (1.0 - 0.03 * i)
		rings.append(_ring(p, fat, fat * 0.85, fat * 0.85, on if i < 3 else ({&"Head": 0.4, &"Spine2": 0.6} if i == 3 else body), color if i % 4 < 2 else color.darkened(0.15)))
	_loft(rings, 1.0, false, 6)
	_lock([path[-1], path[-1] + _v(0, -0.02, 0), path[-1] + _v(0.002, -0.06, 0)], 0.014, body, StylePalette.EARTH)


## Capucha de tela: cubre la nuca y los lados, asoma por encima de la frente con el borde doblado y cae por detrás.
func _hood(at: Vector3, on: Dictionary, color: Color, peak: float) -> void:
	var tone: Callable = func(i: int) -> Color: return color.darkened(0.2) if i in [0, 5] else color
	var rim: Color = color.darkened(0.25)
	var was: int = _as
	_as = Surface.Kind.CLOTH
	_loft([
		_ring(at + _v(0, -0.07, -0.01), 0.128, 0.088, 0.118, {&"Head": 0.25, &"Neck": 0.75}, tone, 0.004),
		_ring(at + _v(0, -0.015, -0.018), 0.112, 0.062, 0.124, {&"Head": 0.8, &"Neck": 0.2}, tone, 0.004),
		_ring(at + _v(0, 0.05, -0.018), 0.107, 0.066, 0.134, on, tone, 0.003),
		_ring(at + _v(0, 0.115, -0.012), 0.108, 0.078, 0.143, on, tone, 0.002),
		_ring(at + _v(0, 0.165, -0.006), 0.104, 0.096, 0.144, on, tone),
		_ring(at + _v(0, 0.186, -0.002), 0.099, 0.113, 0.142, on, rim, 0.0, {3: _v(0, 0.012, 0)}),
		_ring(at + _v(0, 0.2, -0.002), 0.097, 0.116, 0.139, on, rim, 0.0, {3: _v(0, 0.014, 0)}),
		_ring(at + _v(0, 0.235 + peak * 0.35, -0.014), 0.077, 0.084, 0.122, on, color, 0.002),
		_ring(at + _v(0, 0.265 + peak, -0.045 - peak * 0.4), 0.046, 0.044, 0.08, on, color),
		_ring(at + _v(0, 0.276 + peak, -0.07 - peak * 0.4), 0.008, 0.01, 0.014, on, color),
	], 0.98)
	_as = was


# --- Lo que se lleva encima (KIT) ----------------------------------------------------------------

func _kit() -> void:
	var hips: Vector3 = _at(&"Hips")
	var belt: Vector3 = hips + _v(0, 0.08, 0)
	var w: float = 0.16 * float(_look["hips"]) * lerpf(_look["waist"], 1.0, 0.5)
	const SLOTS: Array[float] = [PI * 1.0, PI * 1.27, PI * 1.52, PI * 1.74]
	for i in (_look["gear"] as Array).size():
		var angle: float = SLOTS[i]
		var out := Vector3(cos(angle), 0.0, sin(angle))
		var at: Vector3 = belt + Vector3(out.x * (w + 0.03), 0.0, out.z * 0.165) * _unit
		_gear(_look["gear"][i], at, out)
	if _look["tassets"]:
		var iron: Color = _look["tassets"]
		for angle: float in [PI * 0.17, PI * 0.36, PI * 0.64, PI * 0.83]:
			var out := Vector3(cos(angle), 0.0, sin(angle))
			var on: Dictionary = {&"Hips": 0.55, (&"LeftUpLeg" if out.x > 0.0 else &"RightUpLeg"): 0.45}
			for k in 3:  # Tres láminas que se montan.
				var at: Vector3 = belt + Vector3(out.x * (w + 0.028 + 0.016 * k), -0.045 - 0.058 * k, out.z * (0.142 + 0.018 * k)) * _unit
				_box(at, Vector3(0.1 - 0.004 * k, 0.066, 0.014), PI * 0.5 - angle, on, iron.lightened(0.05 * k))
				_box(at + _v(0, -0.03, 0) + out * 0.004 * _unit, Vector3(0.102 - 0.004 * k, 0.01, 0.016), PI * 0.5 - angle, on, iron.darkened(0.35))
	if _look["knees"]:
		for side: StringName in [&"Left", &"Right"]:
			var upper := StringName(side + "UpLeg")
			var lower := StringName(side + "Leg")
			var a: Vector3 = _at(upper)
			var b: Vector3 = _at(lower)
			var c: Vector3 = _at(StringName(side + "Foot"))
			var k: float = _look["limbs"]
			var way: Vector3 = (b - a).normalized()
			var pad: Color = _look["knees"]
			var rows: Array = []
			for row: Array in [[a.lerp(b, 0.84), 0.071, 1.0, 0.95, pad.darkened(0.35)], [a.lerp(b, 0.87), 0.075, 1.16, 0.8, pad], [a.lerp(b, 0.97), 0.077, 1.34, 0.45, pad.lightened(0.06)], [b.lerp(c, 0.1), 0.075, 1.14, 0.2, pad.darkened(0.35)], [b.lerp(c, 0.13), 0.069, 1.0, 0.05, pad]]:
				var ring: Array = _tube(row[0], way, row[1] * k, {upper: row[3], lower: 1.0 - row[3]}, row[4])
				ring[2] = Vector3.BACK * row[1] * k * row[2] * _unit
				ring[3] = Vector3.BACK * row[1] * k * _unit
				rows.append(ring)
			_loft(rows, 1.0, false, LIMB_SIDES)
	var neck: Vector3 = _at(&"Neck")
	var chest: Dictionary = {&"Spine2": 1.0}
	if _look["collar"]:
		var cloth: Color = _look["collar"]
		var gap: Dictionary = {3: _v(0, -0.05, 0.02), 2: _v(-0.01, -0.012, 0.012), 4: _v(0.01, -0.012, 0.012)}
		var on: Dictionary = {&"Spine2": 0.6, &"Neck": 0.4}
		_loft([
			_ring(neck + _v(0, 0.0, 0.0), 0.098, 0.088, 0.088, on, cloth, 0.0, gap),
			_ring(neck + _v(0, 0.05, -0.004), 0.094, 0.09, 0.086, on, cloth.lightened(0.05), 0.0, gap),
			_ring(neck + _v(0, 0.062, -0.004), 0.092, 0.088, 0.084, on, cloth.darkened(0.3), 0.0, gap),
			_ring(neck + _v(0, 0.045, 0.0), 0.076, 0.07, 0.07, on, cloth.darkened(0.4), 0.0, gap),
		], 0.95)
	if _look["pelt"]:  # Una piel echada sobre los hombros, a mechones.
		var fur: Color = _look["pelt"]
		var top := Vector3(neck.x, _at(&"LeftArm").y, neck.z)
		var tone: Callable = func(i: int) -> Color: return fur if i % 2 == 0 else fur.darkened(0.22)
		_as = Surface.Kind.HAIR
		_loft([
			_ring(top + _v(0, 0.07, -0.01), 0.1, 0.09, 0.09, chest, tone, 0.004),
			_ring(top + _v(0, 0.045, -0.01), 0.21, 0.13, 0.15, chest, tone, 0.012),
			_ring(top + _v(0, -0.03, -0.01), 0.255, 0.155, 0.18, chest, tone, 0.018),
			_ring(top + _v(0, -0.1, -0.01), 0.25, 0.165, 0.19, chest, tone, 0.026),
			_ring(top + _v(0, -0.09, -0.01), 0.2, 0.13, 0.15, chest, fur.darkened(0.5), 0.0),
		], 0.94)
		_as = -1
	if _look["chain"]:  # La cadena del cargo: eslabones planos y una placa lisa.
		for i in 13:
			var t: float = i / 6.0 - 1.0
			var at: Vector3 = _on_torso(neck.y - (0.02 + 0.17 * (1.0 - t * t)) * _unit, PI * 0.5 + t * 0.95, 0.055)
			_box(at, Vector3(0.024, 0.017, 0.008), 0.0, chest, StylePalette.ASH if i % 2 == 0 else StylePalette.STRAW)
		_box(_on_torso(neck.y - 0.215 * _unit, PI * 0.5, 0.058), Vector3(0.044, 0.05, 0.01), 0.0, chest, StylePalette.STRAW)


## Una cosa colgada del cinto en `at`; `out`, hacia fuera del cuerpo.
func _gear(thing: StringName, at: Vector3, out: Vector3) -> void:
	var on: Dictionary = {&"Hips": 1.0}
	var turn: float = atan2(out.x, out.z)
	var down: Vector3 = Vector3.DOWN * _unit
	var side: Vector3 = Vector3(out.z, 0.0, -out.x) * _unit
	var away: Vector3 = out * _unit
	match thing:
		&"pouch":
			_box(at + down * 0.05, Vector3(0.088, 0.085, 0.046), turn, on, StylePalette.EARTH)
			_box(at + down * 0.026 + away * 0.006, Vector3(0.096, 0.044, 0.05), turn, on, StylePalette.LEATHER)
			_box(at + down * 0.05 + away * 0.03, Vector3(0.014, 0.018, 0.012), turn, on, StylePalette.ASH)
		&"flask":  # Cantimplora de calabaza con su tapón y su cuerda.
			var rows: Array = []
			for row: Array in [[0.0, 0.012, StylePalette.WOOD], [0.018, 0.016, StylePalette.EARTH], [0.04, 0.033, StylePalette.EARTH], [0.058, 0.026, StylePalette.LEATHER], [0.072, 0.034, StylePalette.EARTH], [0.105, 0.05, StylePalette.EARTH], [0.135, 0.04, StylePalette.EARTH], [0.152, 0.012, StylePalette.EARTH]]:
				rows.append(_ring(at + down * row[0] + away * 0.02, row[1], row[1], row[1], on, row[2]))
			_loft(rows, 1.0, false, 8)
		&"rope":
			_coil(at + down * 0.09 + away * 0.012, side.normalized(), Vector3.DOWN, 0.062, 0.013, on, StylePalette.STRAW.darkened(0.1))
			_coil(at + down * 0.096 + away * 0.034, side.normalized(), Vector3.DOWN, 0.058, 0.013, on, StylePalette.STRAW)
			_box(at + down * 0.035 + away * 0.024, Vector3(0.03, 0.03, 0.05), turn, on, StylePalette.LEATHER)
		&"knife":
			var way: Vector3 = (down + side * 0.35).normalized() * _unit
			_box(at + down * 0.01 + away * 0.012, Vector3(0.034, 0.05, 0.03), turn, on, StylePalette.LEATHER.darkened(0.2))
			_lock([at - way * 0.035 + away * 0.018, at + away * 0.018, at + way * 0.02 + away * 0.018], 0.012, on, StylePalette.WOOD)
			_lock([at + way * 0.02 + away * 0.018, at + way * 0.08 + away * 0.02, at + way * 0.15 + away * 0.022, at + way * 0.19 + away * 0.022], 0.019, on, StylePalette.LEATHER)
		&"keys":
			_coil(at + down * 0.05 + away * 0.016, side.normalized(), Vector3.DOWN, 0.034, 0.005, on, StylePalette.ASH.darkened(0.2))
			for k in 3:
				var foot: Vector3 = at + down * 0.12 + side * (k - 1) * 0.022 + away * (0.018 + 0.004 * k)
				_box(foot, Vector3(0.008, 0.075, 0.006), turn, on, StylePalette.ASH.darkened(0.1 * k))
				_box(foot + down * 0.03 + side * 0.008, Vector3(0.018, 0.014, 0.006), turn, on, StylePalette.ASH.darkened(0.1 * k))
		&"tools":  # Bolsa de herramientas: martillo, cincel y tenazas.
			_box(at + down * 0.06, Vector3(0.12, 0.09, 0.04), turn, on, StylePalette.LEATHER)
			_box(at + down * 0.02 + away * 0.004, Vector3(0.126, 0.018, 0.046), turn, on, StylePalette.EARTH)
			for k in 3:
				var top: Vector3 = at + side * (k - 1) * 0.036
				_box(top - down * 0.02, Vector3(0.012, 0.09, 0.012), turn, on, StylePalette.WOOD if k < 2 else StylePalette.SLATE)
				_box(top - down * (0.066 if k == 0 else 0.05), Vector3(0.044 if k == 0 else 0.016, 0.022, 0.02), turn, on, StylePalette.SLATE)
		&"book":  # Cuaderno atado con una correa.
			_box(at + down * 0.07, Vector3(0.1, 0.13, 0.034), turn + 0.06, on, StylePalette.LEATHER)
			_box(at + down * 0.07, Vector3(0.09, 0.134, 0.024), turn + 0.06, on, StylePalette.BONE)
			_box(at + down * 0.07, Vector3(0.016, 0.138, 0.039), turn + 0.06, on, StylePalette.EARTH)


## Un aro de sección redonda en el plano de `across` y `down`.
func _coil(center: Vector3, across: Vector3, down: Vector3, radius: float, thick: float, on: Dictionary, color: Color) -> void:
	var rings: Array = []
	var out: Vector3 = across.cross(down).normalized()
	for i in 11:
		var angle: float = TAU * i / 10.0
		var way: Vector3 = across * cos(angle) + down * sin(angle)
		rings.append([center + way * radius * _unit, way * thick * _unit, out * thick * _unit, out * thick * _unit, on, color.darkened(0.14 * (i % 2))])
	_loft(rings, 1.0, false, 5)


## Faldón con pliegues: el borde sigue a medias a cada pierna, así se abre al dar un paso en vez de atravesarlas.
func _skirt() -> void:
	if _look["skirt"] == null:
		return
	var at: Vector3 = _at(&"Hips") + _v(0, 0.08, 0)
	var color: Color = _look["skirt"][0]
	var long: float = _look["skirt"][1]
	var hem: Color = _look["trim"] if _look["trim"] else color.darkened(0.3)
	var w: float = 0.16 * float(_look["hips"]) * lerpf(_look["waist"], 1.0, 0.5)
	var h: float = 0.176 * float(_look["hips"])
	var follow: float = smoothstep(0.24, 0.45, long)  # Una falda larga va más con las rodillas: si no, la atraviesan.
	var pleats: Callable = func(i: int) -> Color: return color if i % 2 == 0 else color.darkened(0.12)
	var frayed: Dictionary = {}  # El bajo nunca está del todo recto; el de los pobres, roto.
	for i in SIDES:
		frayed[i] = _v(0, (0.006 + float(_look["ragged"])) * sin(i * 2.7 + long * 40.0) - float(_look["tails"]) * smoothstep(0.35, 0.95, -sin(TAU * (i + 0.5) / SIDES)) * (0.72 if i == 10 else 1.0), 0)
	_loft([
		_ring(at + _v(0, -0.02, 0), w, 0.118, 0.114, {&"Hips": 1.0}, pleats),
		_ring(at + _v(0, -0.09, 0), h + 0.007 * follow, 0.13 + 0.008 * follow, 0.132, {&"Hips": 1.0 - 0.25 * follow, LEGS: 0.25 * follow}, pleats, 0.004),
		_ring(at + _v(0, -0.05 - long * 0.55, 0), h + long * 0.09, 0.134 + long * 0.09 + 0.012 * follow, 0.136 + long * 0.09, {&"Hips": 0.6 - 0.42 * follow, LEGS: 0.4 + 0.42 * follow}, pleats, 0.008),
		_ring(at + _v(0, -0.01 - long, 0), h + long * 0.15, 0.138 + long * 0.15, 0.14 + long * 0.15, {&"Hips": 0.42 - 0.22 * follow, LEGS: 0.58 + 0.22 * follow}, hem, 0.013, frayed),
		_ring(at + _v(0, -0.035 - long, 0), h + long * 0.155, 0.139 + long * 0.155, 0.141 + long * 0.155, {&"Hips": 0.4 - 0.22 * follow, LEGS: 0.6 + 0.22 * follow}, hem, 0.014, frayed),
	], 0.92)
	# El cinturón, con su hebilla; o la faja, con la punta colgando a un lado.
	var hips: Dictionary = {&"Hips": 1.0}
	var belt: Color = _look["sash"] if _look["sash"] else StylePalette.LEATHER.darkened(0.15)
	var tall: float = 0.036 if _look["sash"] else 0.022
	_loft([
		_ring(at + _v(0, -tall, 0), w * 1.07, 0.128, 0.124, hips, belt),
		_ring(at + _v(0, 0.0, 0), w * 1.09, 0.131, 0.127, hips, belt, 0.003 if _look["sash"] else 0.0),
		_ring(at + _v(0, tall, 0), w * 1.05, 0.126, 0.122, hips, belt),
	], 0.92)
	if _look["sash"]:
		_lock([at + _v(0.075, 0.0, 0.125), at + _v(0.08, -0.08, 0.16), at + _v(0.085, -0.17, 0.175), at + _v(0.08, -0.24, 0.18)], 0.03, hips, belt, {&"Hips": 0.6, &"LeftUpLeg": 0.4})
	else:
		_box(at + _v(0, 0, 0.13), Vector3(0.044, 0.04, 0.012), 0.0, hips, StylePalette.ASH)
		_box(at + _v(0, 0, 0.134), Vector3(0.026, 0.022, 0.01), 0.0, hips, belt)
		if (_look["gear"] as Array).is_empty() or not _look["tassets"]:
			_box(at + _v(-0.125, -0.035, 0.085), Vector3(0.07, 0.075, 0.045), -0.75, hips, StylePalette.EARTH)
			_box(at + _v(-0.128, -0.014, 0.088), Vector3(0.076, 0.035, 0.05), -0.75, hips, StylePalette.EARTH.darkened(0.25))


## Lo que va cosido sobre el tronco y se dobla con él: correa, mandil, esclavina y pañuelo.
func _clothes() -> void:
	var neck: Vector3 = _at(&"Neck")
	var up: float = _at(&"LeftArm").y
	var low: float = _at(&"Hips").y + 0.1 * _unit
	var c: float = _look["chest"]
	var chest: Dictionary = {&"Spine2": 1.0}
	if _look["strap"]:
		var way: float = _look["strap"]
		var path: Array = []
		for i in 29:  # De un hombro a la cadera contraria, por delante, y vuelta por la espalda.
			var angle: float = PI * 0.5 - way * (TAU * i / 28.0)
			path.append([lerpf(low, up + (-0.07 if _look["mantle"] else 0.012) * _unit, 0.5 + 0.5 * cos(angle) * -way), angle])
		_band(path, 0.019, 0.016 if _look["mantle"] else 0.03, StylePalette.LEATHER.darkened(0.1))
		if not _look["mantle"]:
			_box(_on_torso(lerpf(low, up, 0.62), PI * 0.5 + way * 0.2, 0.034), Vector3(0.034, 0.04, 0.012), 0.0, chest, StylePalette.ASH)
	if _look["apron"]:
		var color: Color = _look["apron"][0]
		var long: float = _look["apron"][1]
		var hips: Vector3 = _at(&"Hips")
		var under: float = 0.02 + (0.12 * float(_look["skirt"][1]) if _look["skirt"] else 0.0)  # Por encima del faldón.
		var rows: Array = []
		for row: Array in [[up - 0.05 * _unit, 0.5], [lerpf(low, up, 0.45), 0.72], [low, 0.8]]:
			rows.append([_on_torso(row[0], PI * 0.5 + row[1], 0.02), _on_torso(row[0], PI * 0.5, 0.024), _on_torso(row[0], PI * 0.5 - row[1], 0.02), chest if row[1] < 0.6 else {&"Spine1": 0.6, &"Hips": 0.4}])
		for k in 3:
			var t: float = (k + 1) / 3.0
			var y: Vector3 = hips + _v(0, 0.1 - long * t, 0)
			rows.append([y + _v(-0.15 - 0.02 * t, 0, 0.12 + 0.05 * t + under * minf(t * 2.0, 1.0)), y + _v(0, -0.02 * t, 0.175 + 0.05 * t + under * 0.5), y + _v(0.15 + 0.02 * t, 0, 0.12 + 0.05 * t + under * minf(t * 2.0, 1.0)), {&"Hips": 1.0 - 0.75 * t, LEGS: 0.75 * t}])
		_apron(rows, color)
	if _look["mantle"]:
		var color: Color = _look["mantle"][0]
		var wide: float = _look["mantle"][1] * lerpf(c, 1.0, 0.4)
		var long: float = _look["mantle"][2]
		var top := Vector3(neck.x, up, neck.z)
		var folds: Callable = func(i: int) -> Color: return color if i % 2 == 0 else color.darkened(0.08)
		var hem: Color = _look["trim"] if _look["trim"] else color.darkened(0.28)
		_part = &"mantle"
		_loft([
			_ring(top + _v(0, 0.085, 0), 0.075, 0.07, 0.074, chest, folds),
			_ring(top + _v(0, 0.062, 0), 0.13, 0.094, 0.1, chest, folds, 0.002),
			_ring(top + _v(0, 0.03, 0), wide * 0.88, 0.122, 0.124, chest, folds, 0.004),
			_ring(top + _v(0, -0.03, 0), wide, 0.15, 0.145, chest, folds, 0.007),
			_ring(top + _v(0, -0.02 - long * 0.85, 0), wide * 1.05, 0.165, 0.155, chest, hem, 0.013),
			_ring(top + _v(0, -0.035 - long, 0), wide * 1.055, 0.166, 0.156, chest, hem, 0.014),
		], 0.96)
	_part = &"trunk"
	if _look["cowl"]:
		_cowl(neck, _look["cowl"])


## El mandil: seis tiras con sus arrugas, el bajo cosido, la cinta del cuello y un bolsillo con lo de trabajar.
func _apron(rows: Array, color: Color) -> void:
	const STRIPS: int = 6
	var at := func(r: int, k: int) -> Vector3:
		var t: float = k * 2.0 / STRIPS
		var p: Vector3 = (rows[r][0] as Vector3).lerp(rows[r][1], t) if t <= 1.0 else (rows[r][1] as Vector3).lerp(rows[r][2], t - 1.0)
		var round_: float = sin(PI * fmod(t, 1.0)) * 0.016
		return p + _v(0, 0, round_ + (0.007 if k % 2 == 0 else -0.003) * r / float(rows.size() - 1))
	for r in rows.size() - 1:
		for k in STRIPS:
			var a: Array = [at.call(r, k), at.call(r, k + 1), at.call(r + 1, k + 1), at.call(r + 1, k)]
			var tone: Color = color.darkened(0.1 if k % 2 == 0 else 0.0)
			for tri: Array in [[0, 1, 2], [0, 2, 3]]:
				_triangle(tri.map(func(q: int) -> Vector3: return a[q]), [], tri.map(func(q: int) -> Dictionary: return _spread(rows[r if q < 2 else r + 1][3], _apron_side(k + (1 if q in [1, 2] else 0)), 24)), tone, (a[0] + a[2]) * 0.5 - Vector3.BACK)
	var last: int = rows.size() - 1
	for k in STRIPS:  # El bajo, doblado y cosido.
		var a: Vector3 = at.call(last, k)
		var b: Vector3 = at.call(last, k + 1)
		var up: Vector3 = _v(0, 0.026, 0.004)
		for tri: Array in [[a, b, b + up], [a, b + up, a + up]]:
			_triangle(tri.map(func(p: Vector3) -> Vector3: return p + _v(0, 0, 0.004)), [], [0, 1, 1 if tri[2] == b + up else 0].map(func(q: int) -> Dictionary: return _spread(rows[last][3], _apron_side(k + q), 24)), color.darkened(0.34), a - Vector3.BACK)
	var chest: Dictionary = {&"Spine2": 1.0}
	for side: float in [-1.0, 1.0]:  # La cinta, de las esquinas del peto a la nuca.
		var corner: Vector3 = rows[0][0] if side < 0.0 else rows[0][2]
		_lock([corner, _at(&"Neck") + _v(side * 0.088, 0.03, 0.055), _at(&"Neck") + _v(side * 0.072, 0.045, -0.045)], 0.009, chest, color.darkened(0.3))
	var held: Dictionary = _spread(rows[3][3], _apron_side(2), 24)
	var pocket: Vector3 = (at.call(3, 2) as Vector3).lerp(at.call(4, 2), 0.2) + _v(0, 0, 0.008)
	_box(pocket, Vector3(0.1, 0.1, 0.014), 0.0, held, color.darkened(0.14))
	_box(pocket + _v(0, 0.044, 0.003), Vector3(0.106, 0.014, 0.016), 0.0, held, color.darkened(0.36))
	_lock([pocket + _v(0.022, 0.03, 0.002), pocket + _v(0.024, 0.075, 0.004), pocket + _v(0.026, 0.1, 0.004)], 0.007, held, StylePalette.WOOD)


## El punto del anillo (de 24) que toca a la columna `k` del mandil: cada lado va con su pierna.
static func _apron_side(k: int) -> int:
	return [11, 9, 7, 6, 5, 3, 0][k]


## Pañuelo enrollado, con vueltas desiguales; con `fur`, un cuello de piel a mechones.
func _cowl(neck: Vector3, color: Color) -> void:
	var on: Dictionary = {&"Spine2": 0.75, &"Neck": 0.25}
	var fur: bool = _look["fur"]
	var out: float = 0.016 if _look["mantle"] else 0.0
	var wave: float = 0.011 if fur else 0.004
	var tone: Callable = func(i: int) -> Color: return color if i % 2 == 0 else color.darkened(0.12)
	var turn: Dictionary = {3: _v(0, -0.026, 0.012), 2: _v(0, -0.018, 0.006), 4: _v(0, -0.014, 0.006)}
	_loft([
		_ring(neck + _v(0, -0.022, 0.006), 0.112 + out, 0.096 + out, 0.09 + out, on, tone, wave, turn),
		_ring(neck + _v(0, 0.004, 0.006), 0.128 + out, 0.114 + out, 0.104 + out, on, tone, wave, turn),
		_ring(neck + _v(0, 0.03, 0.006), 0.112 + out, 0.102 + out, 0.096 + out, on, color.darkened(0.25), wave * 0.5, turn),
		_ring(neck + _v(0, 0.038, 0.004), 0.107, 0.096, 0.092, on, tone, wave * 0.6),
		_ring(neck + _v(0, 0.058, 0.004), 0.1, 0.09, 0.088, on, tone, wave),
		_ring(neck + _v(0, 0.072, 0.004), 0.076, 0.07, 0.07, on, color.darkened(0.2)),
	], 0.98)
	if _look["tail"]:
		var chest: Dictionary = {&"Spine2": 1.0}
		_lock([neck + _v(-0.05, 0.0, 0.1), neck + _v(-0.062, -0.07, 0.15), neck + _v(-0.068, -0.16, 0.158), neck + _v(-0.07, -0.25, 0.155), neck + _v(-0.072, -0.3, 0.15)], 0.034, chest, color)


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
		_tube(a - way * 0.085 * _unit - _v(0, 0.012, 0), way, 0.045, {&"Spine2": 0.75, root: 0.25}, _shirt),
		_tube(a - way * 0.03 * _unit - _v(0, 0.01, 0), way, 0.059 * k, {root: 0.7, upper: 0.3}, _shirt.darkened(0.06)),
		_tube(a + way * 0.025 * _unit - _v(0, 0.003, 0), way, 0.069 * k, {root: 0.3, upper: 0.7}, _shirt, 0.002),
		_tube(a + way * 0.085 * _unit, way, 0.068 * k, {upper: 1.0}, _shirt, 0.003),
		_tube(a.lerp(b, 0.52), way, 0.057 * k, {upper: 1.0}, _shirt.darkened(0.08), 0.003),
		_tube(a.lerp(b, 0.66), way, 0.06 * k, {upper: 1.0}, _shirt, 0.003),
		_tube(a.lerp(b, 0.8), way, 0.048 * k, {upper: 0.95, fore: 0.05}, _shirt.darkened(0.1)),
		_tube(a.lerp(b, 0.91), way, 0.057 * k, {upper: 0.8, fore: 0.2}, _shirt, 0.003),
		_tube(b.lerp(c, 0.06), low, 0.046 * k, {upper: 0.25, fore: 0.75}, _shirt.darkened(0.1)),
		_tube(b.lerp(c, 0.26), low, 0.064 * k, {fore: 1.0}, _shirt, 0.005),
		_tube(b.lerp(c, 0.42), low, 0.06 * k, {fore: 1.0}, _shirt.darkened(0.12), 0.004),
		_tube(b.lerp(c, 0.62), low, 0.045 * k, {fore: 1.0}, _shirt.darkened(0.06)),
		_tube(b.lerp(c, 0.76), low, 0.046 * k, {fore: 1.0}, _shirt.darkened(0.22)),
		_tube(b.lerp(c, 0.86), low, 0.041 * k, {fore: 1.0}, _shirt.darkened(0.22)),
		_tube(b.lerp(c, 0.87), low, 0.031 * k, {fore: 0.9, hand: 0.1}, glove),
		_tube(c, low, 0.028 * k, {fore: 0.4, hand: 0.6}, glove),
	], 1.0, false, LIMB_SIDES)
	# La mano, medio cerrada sobre lo que empuña: palma, cuatro dedos en dos tramos y el pulgar.
	var on: Dictionary = {hand: 1.0}
	var up := Vector3.UP * _unit * sqrt(k)
	var front := Vector3.BACK * _unit * sqrt(k)
	var out := low * _unit * sqrt(k)
	_loft([
		[c - out * 0.005, up * 0.024, front * 0.027, front * 0.027, on, glove],
		[c + out * 0.035, up * 0.022, front * 0.041, front * 0.039, on, glove],
		[c + out * 0.085 - up * 0.004, up * 0.017, front * 0.043, front * 0.041, on, glove],
	], 0.85, false, 8)
	for f in 4:
		var z: Vector3 = front * (0.031 - 0.0205 * f)
		var long: float = [0.92, 1.0, 0.95, 0.78][f]
		var thick: float = 0.0108 if f < 3 else 0.0092
		var root_at: Vector3 = c + out * 0.078 - up * 0.004 + z
		var bend: Vector3 = root_at + out * 0.043 * long - up * 0.014
		var last: Vector3 = bend + out * 0.004 - up * 0.036 * long
		_morph = func(p: Vector3) -> Dictionary:  # Mano suelta: los dedos casi se estiran.
			var down: float = maxf((bend - p).dot(up.normalized()) - 0.004 * _unit, 0.0)
			return {&"relax": (up.normalized() * 0.55 + out.normalized() * 0.75) * down}
		_loft([
			[root_at, up * thick, front * thick, front * thick, on, glove],
			[bend, (up + out) * thick * 0.72, front * thick, front * thick, on, glove.darkened(0.08)],
			[last, out * thick * 0.8, front * thick * 0.8, front * thick * 0.8, on, glove.darkened(0.08)],
		], 0.9, false, 5)
	_morph = Callable()
	_loft([
		[c + out * 0.018 + front * 0.024 - up * 0.004, up * 0.013, front * 0.013, front * 0.013, on, glove],
		[c + out * 0.052 + front * 0.05 - up * 0.014, up * 0.012, front * 0.011, front * 0.011, on, glove],
		[c + out * 0.08 + front * 0.05 - up * 0.034, up * 0.008, front * 0.008, front * 0.008, on, glove],
	], 1.0, false, 6)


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
		_tube(a + way * 0.05 * _unit, way, 0.099 * k, {&"Hips": 0.3, upper: 0.7}, legs, 0.002),
		_tube(a.lerp(b, 0.3), way, 0.093 * k, {upper: 1.0}, legs, 0.003),
		_tube(a.lerp(b, 0.62), way, 0.078 * k, {upper: 1.0}, legs.darkened(0.08), 0.003),
		_tube(a.lerp(b, 0.76), way, 0.074 * k, {upper: 1.0}, legs),
		_tube(a.lerp(b, 0.86), way, 0.065 * k, {upper: 0.9, lower: 0.1}, legs.darkened(0.1)),
		_tube(a.lerp(b, 0.95), way, 0.068 * k, {upper: 0.65, lower: 0.35}, legs),
		_tube(b.lerp(c, 0.07), low, 0.061 * k, {upper: 0.25, lower: 0.75}, legs.darkened(0.12)),
		_tube(b.lerp(c, 0.2), low, 0.079 * k, {lower: 1.0}, legs, 0.005),
		_tube(b.lerp(c, 0.31), low, 0.078 * k, {lower: 1.0}, legs.darkened(0.12), 0.005),
		_tube(b.lerp(c, 0.4), low, 0.06 * k, {lower: 1.0}, legs),
	], 1.0, false, LIMB_SIDES)
	var ground: Vector3 = Vector3(c.x, 0.0, c.z)
	_loft([
		_tube(b.lerp(c, 0.31), low, 0.064 * k, {lower: 1.0}, boots.lightened(0.08)),
		_tube(b.lerp(c, 0.33), low, 0.074 * k, {lower: 1.0}, boots.lightened(0.08)),
		_tube(b.lerp(c, 0.45), low, 0.07 * k, {lower: 1.0}, boots.darkened(0.2)),
		_tube(b.lerp(c, 0.46), low, 0.065 * k, {lower: 1.0}, boots),
		_tube(b.lerp(c, 0.7), low, 0.057 * k, {lower: 1.0}, boots),
		_tube(b.lerp(c, 0.92), low, 0.049 * k, {lower: 0.7, foot: 0.3}, boots),
		_tube(c + _v(0, -0.02, 0), low, 0.052 * k, {lower: 0.2, foot: 0.8}, boots),
	], 1.0, false, LIMB_SIDES)
	# El pie, del talón a la punta; la punta dobla si el esqueleto tiene ese hueso.
	var toe := StringName(side + "ToeBase")
	var tip: Dictionary = {toe: 1.0} if _skeleton.find_bone(Bones.name(toe)) >= 0 else {foot: 1.0}
	var on: Dictionary = {foot: 1.0}
	var up := Vector3.UP * _unit
	var wide := Vector3.RIGHT * _unit * sqrt(k)
	var leather: Callable = func(i: int) -> Color: return boots.darkened(0.45) if sin(TAU * (i + 1.0) / LIMB_SIDES) < -0.45 else boots  # La suela.
	_loft([
		[ground + _v(0, 0.045, -0.075), wide * 0.022, up * 0.03, up * 0.035, on, leather],
		[ground + _v(0, 0.05, -0.05), wide * 0.038, up * 0.045, up * 0.048, on, leather],
		[ground + _v(0, 0.055, 0.0), wide * 0.042, up * 0.058, up * 0.053, on, leather],
		[ground + _v(0, 0.045, 0.06), wide * 0.046, up * 0.048, up * 0.043, on, leather],
		[ground + _v(0, 0.036, 0.12), wide * 0.051, up * 0.034, up * 0.034, tip, leather],
		[ground + _v(0, 0.028, 0.165), wide * 0.04, up * 0.024, up * 0.026, tip, leather],
		[ground + _v(0, 0.022, 0.185), wide * 0.016, up * 0.01, up * 0.016, tip, leather],
	], 0.75, false, LIMB_SIDES)
	_loft([  # La correa del empeine.
		[ground + _v(0, 0.062, 0.03), wide * 0.0465, up * 0.056, up * 0.056, on, boots.darkened(0.35)],
		[ground + _v(0, 0.058, 0.05), wide * 0.0485, up * 0.052, up * 0.052, on, boots.darkened(0.35)],
	], 0.75, false, LIMB_SIDES)
	_box(ground + _v(signf(c.x) * 0.045, 0.075, 0.04), Vector3(0.012, 0.022, 0.024), 0.0, on, StylePalette.ASH.darkened(0.35))


# --- Herramientas ----------------------------------------------------------------------------------

func _at(bone: StringName) -> Vector3:
	if _skeleton == null:
		return Vector3.ZERO
	return _skeleton.get_bone_global_rest(_skeleton.find_bone(Bones.name(bone))).origin


func _v(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z) * _unit


## Anillo horizontal: ancho, cuánto sale por delante y por detrás.
## `color` puede ser una función del tramo (qué color va entre el punto i y el siguiente). `wave`: pliegues, cuánto entran
## y salen los puntos alternos. `moved`: puntos sueltos que se apartan de su sitio.
func _ring(center: Vector3, wide: float, front: float, back: float, weights: Dictionary, color: Variant, wave: float = 0.0, moved: Dictionary = {}) -> Array:
	return [center, Vector3.RIGHT * wide * _unit, Vector3.BACK * front * _unit, Vector3.BACK * back * _unit, weights, color, wave * _unit, moved]


## Punto sobre el tronco, a la altura `y` y en el ángulo `angle` (PI/2: delante), separado `lift` de él.
func _on_torso(y: float, angle: float, lift: float) -> Vector3:
	var r: int = _near(y)
	var low: Array = _trunk[r]
	var high: Array = _trunk[r + 1]
	var t: float = clampf(inverse_lerp(low[0].y, high[0].y, y), 0.0, 1.0)
	var x: float = signf(cos(angle)) * pow(absf(cos(angle)), 0.84)
	var z: float = signf(sin(angle)) * pow(absf(sin(angle)), 0.84)
	var center: Vector3 = low[0].lerp(high[0], t)
	var deep: Vector3 = low[2].lerp(high[2], t) if z > 0.0 else low[3].lerp(high[3], t)
	var at: Vector3 = center + low[1].lerp(high[1], t) * x + deep * z
	return Vector3(at.x, y, at.z) + Vector3(cos(angle), 0.0, sin(angle)) * lift * _unit


func _near(y: float) -> int:
	for r in _trunk.size() - 2:
		if y < _trunk[r + 1][0].y:
			return r
	return _trunk.size() - 2


## Tira cosida al tronco por los puntos [altura, ángulo]: `half`, medio ancho; `lift`, lo que sobresale.
func _band(path: Array, half: float, lift: float, color: Color) -> void:
	var line: Array[Vector3] = []
	var edges: Array = []
	for p: Array in path:
		line.append(_on_torso(p[0], p[1], lift))
	for i in path.size():
		var way: Vector3 = (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var out := Vector3(cos(path[i][1]), 0.35 if path[i][0] > _trunk[5][0].y else 0.0, sin(path[i][1])).normalized()
		var side: Vector3 = way.cross(out).normalized() * half * _unit
		var weights: Dictionary = _trunk[_near(path[i][0]) + 1][4]
		edges.append([line[i] - side, line[i] + side, out, weights])
	for i in path.size() - 1:
		var a: Array = edges[i]
		var b: Array = edges[i + 1]
		var inside: Vector3 = (line[i] + line[i + 1]) * 0.5 - (a[2] + b[2]) * 0.1
		_triangle([a[0], a[1], b[1]], [a[2], a[2], b[2]], [a[3], a[3], b[3]], color, inside)
		_triangle([a[0], b[1], b[0]], [a[2], b[2], b[2]], [a[3], b[3], b[3]], color, inside)


## Anillo redondo alrededor de un brazo o una pierna que va hacia `way`.
func _tube(center: Vector3, way: Vector3, radius: float, weights: Dictionary, color: Color, wave: float = 0.0) -> Array:
	var side: Vector3 = way.cross(Vector3.BACK).normalized() * radius * _unit
	var front: Vector3 = side.cross(way).normalized() * radius * _unit
	return [center, side, front, front, weights, color, wave * _unit, {}]


## Piel entre anillos, tapada por los dos extremos. `round_` < 1 la hace más cuadrada; `flat`, a facetas.
## El color de cada tramo es el de su anillo de abajo.
func _loft(rings: Array, round_: float, flat: bool = false, sides: int = SIDES) -> void:
	var grid: Array[PackedVector3Array] = []
	for ring: Array in rings:
		var loop := PackedVector3Array()
		for i in sides:
			var angle: float = TAU * (i + 0.5) / sides
			var x: float = signf(cos(angle)) * pow(absf(cos(angle)), round_)
			var z: float = signf(sin(angle)) * pow(absf(sin(angle)), round_)
			var point: Vector3 = ring[0] + ring[1] * x + (ring[2] if z > 0.0 else ring[3]) * z
			if ring.size() > 6:
				point += (point - ring[0]).normalized() * ring[6] * (1.0 if i % 2 == 0 else -1.0)
				point += ring[7].get(i, Vector3.ZERO)
			loop.append(point)
		grid.append(loop)
	var smooth: Array[PackedVector3Array] = []
	for r in rings.size():
		var normals := PackedVector3Array()
		for i in sides:
			var around: Vector3 = grid[r][(i + 1) % sides] - grid[r][(i + sides - 1) % sides]
			var along: Vector3 = grid[mini(r + 1, rings.size() - 1)][i] - grid[maxi(r - 1, 0)][i]
			var normal: Vector3 = around.cross(along).normalized()
			normals.append(normal if normal.dot(grid[r][i] - rings[r][0]) >= 0.0 else -normal)
		smooth.append(normals)
	for r in rings.size() - 1:
		var middle: Vector3 = (rings[r][0] + rings[r + 1][0]) * 0.5
		for i in sides:
			var j: int = (i + 1) % sides
			var at: Array = [[r, i], [r, j], [r + 1, j], [r, i], [r + 1, j], [r + 1, i]]
			for t in [0, 3]:
				var tri: Array = [at[t], at[t + 1], at[t + 2]]
				var p: Array = tri.map(func(c: Array) -> Vector3: return grid[c[0]][c[1]])
				var n: Array = [] if flat else tri.map(func(c: Array) -> Vector3: return smooth[c[0]][c[1]])
				_triangle(p, n, tri.map(func(c: Array) -> Dictionary: return _spread(rings[c[0]][4], c[1], sides)), _tint(rings[r][5], i), middle)
	for end: int in [0, rings.size() - 1]:
		var inside: Vector3 = rings[1][0] if end == 0 else rings[end - 1][0]
		for i in sides:
			var on: Dictionary = rings[end][4]
			_triangle([rings[end][0], grid[end][i], grid[end][(i + 1) % sides]], [], [_spread(on, -1, sides), _spread(on, i, sides), _spread(on, (i + 1) % sides, sides)], _tint(rings[end][5], i), inside)


static func _tint(color: Variant, i: int) -> Color:
	return color.call(i) if color is Callable else color


## Reparte el peso de LEGS entre la pierna izquierda (+X) y la derecha según el punto `i` del anillo (−1: el centro).
static func _spread(weights: Dictionary, i: int, sides: int) -> Dictionary:
	if not weights.has(LEGS):
		return weights
	var left: float = 0.5 if i < 0 else smoothstep(-0.8, 0.8, cos(TAU * (i + 0.5) / sides))
	return {&"Hips": weights[&"Hips"], &"LeftUpLeg": weights[LEGS] * left, &"RightUpLeg": weights[LEGS] * (1.0 - left)}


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
## `color` puede ser uno por punto.
func _triangle(p: Array, normals: Array, weights: Array, color: Variant, inside: Vector3) -> void:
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
		_colors.append(color[i] if color is Array else color)
		_kinds.append(_as)
		_parts.append(&"skin" if _part == &"trunk" and _painted and (color is Color) and color == _look["skin"] else _part)
		_on_head.append(1 if (weights[i] as Dictionary).has(&"Head") else 0)
		_shifts.append(_morph.call(p[i]) if _morph.is_valid() else {})
		if _skeleton == null:
			continue
		var bones: Array = (weights[i] as Dictionary).keys()
		for slot in 4:
			_bones.append(_skeleton.find_bone(Bones.name(bones[slot])) if slot < bones.size() else 0)
			_weights.append(weights[i][bones[slot]] if slot < bones.size() else 0.0)
