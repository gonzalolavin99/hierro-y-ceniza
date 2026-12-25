class_name PaintedBody
extends RefCounted
## La ropa de los que tienen lámina de cuerpo entero (docs/23): el dibujo de frente y el de espaldas, puestos como pintura
## sobre el cuerpo que cose BodyMesh. Aquí está dónde cae cada cosa en cada dibujo; el punto del cuerpo se busca por su
## altura y por el ángulo que ocupa alrededor de su eje, así que nunca se sale de la silueta dibujada.

const FOLDER: String = "res://assets/bodies/"
## Cuánto de la silueta se usa: el borde mismo del dibujo ya tiene fondo.
const INSIDE: float = 0.94
## trunk/mantle: filas [altura, y del dibujo, izquierda, derecha]. Alturas: "neck", "arm" (los hombros), "chest", "belt",
## "hem" (el bajo del faldón), "cape_top" y "cape_hem" (la esclavina), o un número entre el cinto (0) y el bajo (1).
## arm_*/leg_*: [x, y, medio ancho] en hombro, codo, muñeca y punta; cadera, rodilla, tobillo y suela. _r y _l son la
## derecha y la izquierda del personaje. half: por debajo de esa y, el lado izquierdo es el derecho en espejo (algo lo tapa).
## Si no hay "back" (o le falta una parte), por detrás se ve el de delante.
const MAPS: Dictionary[StringName, Dictionary] = {
	&"kael": {
		"skin": [215, 770, 30, 24],
		"front": {
			"trunk": [["neck", 84, 316, 386], ["arm", 98, 302, 408], ["chest", 150, 302, 410], ["belt", 224, 297, 411], [0.55, 290, 286, 422], ["hem", 343, 283, 428]],
			"arm_r": [[290, 118, 25], [256, 195, 18], [234, 258, 12], [233, 316, 9]], "arm_l": [[418, 118, 25], [450, 195, 18], [471, 258, 12], [470, 316, 9]],
			"leg_r": [[312, 330, 27], [307, 415, 24], [291, 525, 16], [286, 568, 22]], "leg_l": [[392, 330, 27], [401, 415, 24], [410, 525, 16], [416, 568, 22]]},
		"back": {
			"trunk": [["neck", 76, 1156, 1210], ["arm", 100, 1118, 1246], ["chest", 150, 1130, 1238], ["belt", 224, 1128, 1240], [0.55, 290, 1110, 1248], ["hem", 346, 1108, 1252]],
			"arm_l": [[1108, 120, 25], [1086, 198, 18], [1062, 258, 12], [1064, 316, 9]], "arm_r": [[1252, 120, 25], [1276, 198, 18], [1300, 258, 12], [1302, 316, 9]],
			"leg_l": [[1137, 350, 27], [1133, 415, 24], [1126, 525, 16], [1118, 567, 20]], "leg_r": [[1228, 350, 27], [1233, 415, 24], [1241, 525, 16], [1249, 567, 20]]}},
	&"regent": {
		"skin": [288, 106, 16, 12],
		"front": {
			"trunk": [["neck", 142, 273, 351], ["arm", 200, 222, 405], ["chest", 312, 224, 396], ["belt", 402, 224, 394], [0.5, 600, 186, 428], ["hem", 832, 164, 456]],
			"mantle": [["cape_top", 156, 268, 356], [&"arm", 190, 222, 402], ["cape_hem", 288, 170, 450]],
			"arm_r": [[205, 290, 32], [163, 400, 28], [143, 490, 22], [148, 590, 16]], "arm_l": [[415, 290, 32], [457, 400, 28], [475, 490, 22], [470, 590, 16]],
			"leg_r": [[250, 520, 32], [246, 735, 32], [243, 945, 25], [234, 1002, 32]], "leg_l": [[372, 520, 32], [372, 735, 32], [374, 945, 25], [386, 1002, 32]]},
		"back": {
			"trunk": [["neck", 146, 1182, 1260], ["arm", 200, 1130, 1310], ["chest", 320, 1138, 1306], ["belt", 398, 1140, 1303], [0.5, 600, 1104, 1342], ["hem", 832, 1074, 1368]],
			"mantle": [["cape_top", 158, 1178, 1264], ["arm", 192, 1132, 1312], ["cape_hem", 296, 1084, 1358]],
			"arm_l": [[1108, 300, 32], [1069, 400, 28], [1054, 490, 21], [1056, 588, 15]], "arm_r": [[1335, 300, 32], [1375, 400, 28], [1388, 490, 21], [1386, 588, 15]],
			"leg_l": [[1160, 520, 32], [1160, 735, 32], [1156, 945, 24], [1151, 1002, 30]], "leg_r": [[1288, 520, 32], [1288, 735, 32], [1290, 945, 24], [1298, 1002, 30]]}},
	&"aren": {
		"skin": [60, 440, 22, 30],
		"half": 345,
		"front": {
			"trunk": [["neck", 182, 212, 326], ["arm", 205, 190, 335], ["chest", 300, 178, 358], ["belt", 412, 174, 352], [0.5, 600, 130, 396], ["hem", 755, 110, 416]],
			"arm_r": [[150, 240, 38], [110, 372, 34], [72, 495, 22], [74, 604, 16]], "arm_l": [[388, 240, 36], [440, 365, 30], [469, 495, 14], [464, 580, 14]],
			"leg_r": [[180, 560, 38], [178, 770, 38], [172, 940, 28], [162, 995, 33]], "leg_l": [[336, 560, 38], [338, 770, 38], [346, 940, 28], [356, 995, 33]]},
		"back": {
			"trunk": [["neck", 164, 1202, 1325], ["arm", 208, 1170, 1345], ["chest", 300, 1175, 1358], ["belt", 418, 1174, 1350], [0.5, 600, 1150, 1390], ["hem", 757, 1130, 1408]],
			"arm_l": [[1132, 235, 38], [1092, 378, 32], [1060, 495, 14], [1060, 582, 13]], "arm_r": [[1380, 262, 34], [1416, 378, 34], [1460, 495, 22], [1457, 602, 16]],
			"leg_l": [[1186, 560, 38], [1186, 770, 38], [1176, 940, 28], [1172, 992, 34]], "leg_r": [[1343, 560, 38], [1343, 770, 38], [1352, 940, 28], [1360, 992, 34]]}},
	&"varga": {
		"skin": [298, 136, 18, 10],
		"front": {
			"trunk": [["neck", 160, 276, 354], ["arm", 205, 246, 388], ["chest", 285, 244, 384], ["belt", 400, 242, 396], [0.45, 500, 214, 424], ["hem", 610, 192, 436]],
			"arm_r": [[207, 235, 30], [170, 372, 27], [125, 492, 18], [121, 584, 14]], "arm_l": [[413, 235, 30], [450, 372, 27], [490, 492, 18], [493, 584, 14]],
			"leg_r": [[245, 520, 32], [238, 705, 30], [223, 940, 23], [212, 1000, 31]], "leg_l": [[380, 520, 32], [385, 705, 30], [398, 940, 23], [408, 1000, 31]]},
		"back": {
			"arm_l": [[1108, 235, 28], [1078, 385, 26], [1035, 492, 18], [1035, 583, 13]], "arm_r": [[1344, 235, 28], [1378, 385, 26], [1411, 492, 18], [1410, 584, 13]]}},
	&"ilse": {
		"skin": [250, 112, 14, 8],
		"front": {
			"trunk": [["neck", 162, 222, 312], ["arm", 205, 195, 350], ["chest", 300, 212, 345], ["belt", 390, 208, 348], [0.5, 490, 180, 372], ["hem", 602, 156, 396]],
			"mantle": [["cape_top", 165, 190, 362], ["arm", 220, 165, 385], ["cape_hem", 332, 118, 422]],
			"arm_r": [[160, 300, 26], [112, 400, 22], [75, 490, 15], [64, 580, 9]], "arm_l": [[160, 300, 26], [112, 400, 22], [75, 490, 15], [64, 580, 9]],
			"leg_r": [[222, 560, 36], [218, 745, 34], [205, 930, 27], [195, 996, 31]], "leg_l": [[335, 560, 36], [340, 745, 34], [350, 930, 27], [362, 996, 31]]},
		"back": {
			"trunk": [["neck", 160, 1200, 1310], ["arm", 215, 1155, 1370], ["chest", 330, 1140, 1390], ["belt", 430, 1140, 1380], [0.4, 515, 1150, 1366], ["hem", 605, 1138, 1376]],
			"mantle": [["cape_top", 165, 1195, 1320], ["arm", 220, 1150, 1372], ["cape_hem", 345, 1110, 1414]],
			"arm_r": [[1385, 330, 26], [1415, 410, 22], [1452, 490, 15], [1468, 580, 9]], "arm_l": [[1385, 330, 26], [1415, 410, 22], [1452, 490, 15], [1468, 580, 9]],
			"leg_l": [[1195, 600, 36], [1190, 750, 34], [1186, 925, 27], [1172, 996, 31]], "leg_r": [[1312, 600, 36], [1318, 750, 34], [1328, 925, 27], [1336, 996, 31]]}},
	&"orme": {
		"skin": [312, 168, 10, 8],
		"front": {
			"trunk": [["neck", 165, 268, 378], ["arm", 205, 212, 432], ["chest", 300, 212, 424], ["belt", 432, 212, 420], [0.5, 610, 188, 446], ["hem", 780, 170, 462]],
			"arm_r": [[178, 270, 38], [150, 385, 32], [131, 500, 18], [134, 600, 13]], "arm_l": [[454, 270, 38], [482, 385, 32], [500, 500, 18], [498, 600, 13]],
			"leg_r": [[240, 640, 40], [238, 800, 42], [225, 915, 32], [217, 990, 36]], "leg_l": [[390, 640, 40], [392, 800, 42], [402, 915, 32], [412, 990, 36]]},
		"back": {
			"trunk": [["neck", 160, 1158, 1284], ["arm", 205, 1108, 1330], ["chest", 300, 1116, 1322], ["belt", 432, 1118, 1318], [0.33, 550, 1112, 1318], ["hem", 780, 1096, 1330]],
			"arm_l": [[1088, 270, 38], [1064, 385, 32], [1036, 500, 18], [1036, 600, 13]], "arm_r": [[1352, 270, 38], [1380, 385, 32], [1406, 500, 18], [1404, 600, 13]],
			"leg_l": [[1148, 640, 42], [1140, 800, 42], [1128, 915, 32], [1115, 992, 34]], "leg_r": [[1282, 640, 42], [1288, 800, 42], [1298, 915, 32], [1306, 992, 34]]}},
	&"bram": {
		"skin": [72, 600, 26, 26],
		"front": {
			"trunk": [["neck", 200, 190, 380], ["arm", 215, 172, 400], ["chest", 300, 160, 405], ["belt", 395, 150, 412], [0.5, 560, 138, 436], ["hem", 732, 116, 446]],
			"arm_r": [[122, 215, 44], [80, 390, 44], [76, 515, 37], [100, 695, 28]], "arm_l": [[422, 215, 44], [470, 390, 44], [488, 515, 34], [472, 692, 24]],
			"leg_r": [[190, 560, 60], [186, 770, 56], [182, 920, 45], [172, 998, 60]], "leg_l": [[365, 560, 60], [368, 770, 56], [376, 920, 45], [392, 998, 60]]},
		"back": {
			"trunk": [["neck", 200, 1160, 1340], ["arm", 215, 1112, 1385], ["chest", 300, 1112, 1385], ["belt", 412, 1108, 1390], [0.5, 560, 1090, 1400], ["hem", 728, 1070, 1420]],
			"arm_l": [[1062, 220, 44], [1036, 390, 42], [1030, 540, 32], [1036, 688, 22]], "arm_r": [[1434, 220, 44], [1455, 390, 42], [1466, 515, 34], [1455, 700, 24]],
			"leg_l": [[1155, 560, 58], [1155, 770, 56], [1140, 920, 45], [1122, 998, 58]], "leg_r": [[1343, 560, 58], [1340, 770, 56], [1346, 920, 45], [1356, 998, 58]]}},
}

static var _paint: Dictionary[StringName, StandardMaterial3D] = {}


static func has(who: StringName) -> bool:
	return MAPS.has(who) and ResourceLoader.exists("%s%s.jpg" % [FOLDER, who])


## La capa dibujada de `who`, o null.
static func cape(who: StringName) -> StandardMaterial3D:
	var path: String = "res://assets/sculpts/%s_cape.png" % who
	if not ResourceLoader.exists(path):
		path = "%s%s_cape.png" % [FOLDER, who]
	if not ResourceLoader.exists(path):
		return null
	var key := StringName("%s_cape" % who)
	if not _paint.has(key):
		var made := StandardMaterial3D.new()
		made.albedo_texture = load(path)
		made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		made.roughness = 1.0
		made.metallic_specular = 0.1
		made.texture_repeat = false
		_paint[key] = made
	return _paint[key]


static func material(who: StringName) -> StandardMaterial3D:
	if not _paint.has(who):
		var made := StandardMaterial3D.new()
		made.albedo_texture = load("%s%s.jpg" % [FOLDER, who])
		made.vertex_color_use_as_albedo = true
		made.vertex_color_is_srgb = true
		made.roughness = 0.92
		made.metallic_specular = 0.2
		made.cull_mode = BaseMaterial3D.CULL_DISABLED
		_paint[who] = made
	return _paint[who]


## Dónde cae en el dibujo cada punto del cuerpo. `parts`: a qué parte pertenece. `heights`: la altura de cada fila en este
## cuerpo. `limbs`: los cuatro puntos del eje de cada brazo y cada pierna.
static func places(who: StringName, points: PackedVector3Array, parts: Array[StringName], heights: Dictionary, limbs: Dictionary) -> PackedVector2Array:
	var map: Dictionary = MAPS[who]
	var size: Vector2 = (load("%s%s.jpg" % [FOLDER, who]) as Texture2D).get_size()
	var out := PackedVector2Array()
	out.resize(points.size())
	for i in range(0, points.size(), 3):
		var face: Vector3 = (points[i + 2] - points[i]).cross(points[i + 1] - points[i])
		var behind: bool = face.z < 0.0
		var part: StringName = parts[i]
		var side: Dictionary = map["back"] if behind and (map.get("back", {}) as Dictionary).has(String(part)) else map["front"]
		var from_back: bool = side != map["front"]
		if part == &"skin":  # El cuello: un trozo liso de piel.
			var spot: Array = map["skin"]
			for k in range(i, i + 3):
				out[k] = Vector2(spot[0] + spot[2] * (0.5 + 0.5 * _spot(points[k].x, points[k].z)), spot[1] + spot[3] * fposmod(points[k].y * 8.0, 1.0)) / size
			continue
		if not side.has(String(part)):
			part = &"trunk"
		for k in range(i, i + 3):
			if limbs.has(part):
				out[k] = _limb(points[k], limbs[part], side[String(part)], part.begins_with("arm"), from_back) / size
			else:
				out[k] = _trunk(points[k], side[String(part)], heights, from_back, float(map.get("half", INF))) / size
	return out


static func _spot(across: float, deep: float) -> float:
	var angle: float = atan2(across, absf(deep) + 0.0001)
	return lerpf(sin(angle), angle / (PI * 0.5), 0.62) * INSIDE


static func _trunk(p: Vector3, rows: Array, heights: Dictionary, from_back: bool, half: float) -> Vector2:
	var last: int = rows.size() - 1
	var r: int = 0
	while r < last - 1 and p.y < _height(rows[r + 1][0], heights):
		r += 1
	var t: float = clampf(inverse_lerp(_height(rows[r][0], heights), _height(rows[r + 1][0], heights), p.y), 0.0, 1.0)
	var y: float = lerpf(rows[r][1], rows[r + 1][1], t)
	var s: float = _spot(p.x, p.z * 1.3) * (-1.0 if from_back else 1.0)
	if y > half and not from_back:
		s = -absf(s)
	return Vector2(lerpf(lerpf(rows[r][2], rows[r + 1][2], t), lerpf(rows[r][3], rows[r + 1][3], t), 0.5 + 0.5 * s), y)


static func _height(row: Variant, heights: Dictionary) -> float:
	return heights[String(row)] if row is String or row is StringName else lerpf(heights["belt"], heights["hem"], row)


static func _limb(p: Vector3, axis: Array, drawn: Array, arm: bool, from_back: bool) -> Vector2:
	var along: float = p.x if arm else p.y
	var way: float = signf(axis[3].x - axis[0].x) if arm else -1.0
	var r: int = 0
	while r < 2 and (along - (axis[r + 1].x if arm else axis[r + 1].y)) * way > 0.0:
		r += 1
	var a: Vector3 = axis[r]
	var b: Vector3 = axis[r + 1]
	var t: float = clampf(inverse_lerp(a.x if arm else a.y, b.x if arm else b.y, along), -0.35 if r == 0 else 0.0, 1.0)
	var center: Vector3 = a.lerp(b, t)
	var here := Vector2(lerpf(drawn[r][0], drawn[r + 1][0], t), lerpf(drawn[r][1], drawn[r + 1][1], t))
	var wide: float = lerpf(drawn[r][2], drawn[r + 1][2], clampf(t, 0.0, 1.0))
	if not arm:
		return here + Vector2(_spot(p.x - center.x, p.z - center.z) * wide * (-1.0 if from_back else 1.0), 0.0)
	var turn: Array[Vector2] = []  # Hacia dónde queda «arriba» del brazo en cruz, en el dibujo con el brazo caído.
	for q in [r, r + 1]:
		var d: Vector2 = Vector2(drawn[mini(q + 1, 3)][0] - drawn[maxi(q - 1, 0)][0], drawn[mini(q + 1, 3)][1] - drawn[maxi(q - 1, 0)][1]).normalized()
		turn.append(Vector2(-d.y, d.x) if drawn[0][0] > drawn[1][0] else Vector2(d.y, -d.x))
	return here + turn[0].lerp(turn[1], clampf(t, 0.0, 1.0)).normalized() * _spot(p.y - center.y, p.z - center.z) * wide
