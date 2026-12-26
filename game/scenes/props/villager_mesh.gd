class_name VillagerMesh
extends RefCounted
## La gente de los pueblos (docs/21 §B): cada cual con su ropa, su cabeza y su edad, para que ninguno parezca copia de otro.
## `guise`: &"man" (blusón, calzas y botas), &"woman" (corpiño, falda, mandil y toquilla), &"elder" (capa con capucha), &"girl",
## &"boy", &"notary" (ropón largo con botonadura) o &"noble" (ropón con cuello de piel). Lo que varía dentro de cada uno sale de
## `seed_`. Cose con BodyMesh; el suelo está en y = −`up`.

const SKINS: Array[Color] = [Color("d9a47c"), Color("c98d66"), Color("e0b08c"), Color("b97c57")]
const HAIRS: Array[Color] = [StylePalette.LEATHER, StylePalette.EARTH, StylePalette.WOOD, Color("2b2521"), Color("6d4a2a")]


## De quién se trata, si no lo dicen: por lo que cuenta, lo que lleva y su tamaño.
static func guess(event: StringName, prop: StringName, gesture: StringName, size: float, seed_: int) -> StringName:
	var name_: String = event
	if size < 0.75:
		return &"boy" if name_ == "" and seed_ % 2 == 0 else &"girl"
	if prop == &"ledger" or name_.contains("notary") or name_.contains("scribe"):
		return &"notary"
	for word: String in ["mother", "sweeper", "healer", "queue_2", "shelter_river"]:
		if name_.contains(word):
			return &"woman"
	if name_.contains("old_man") or name_.contains("queue_3"):
		return &"elder"
	if name_ != "" or gesture == &"gaze":
		return &"man"
	return [&"woman", &"man", &"elder", &"woman", &"man"][seed_ % 5]


## La cabeza: rasgos, pelo y lo que lleve encima.
static func head(guise: StringName, robe: Color, scarf: Color, size: float, seed_: int) -> ArrayMesh:
	if FolkBody.has(guise):
		return FolkBody.head(guise, robe, size, seed_)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var cloth: Color = scarf if scarf.a > 0.0 else robe.lightened(0.12)
	var skin: Color = SKINS[rng.randi() % SKINS.size()]
	var hair: Color = HAIRS[rng.randi() % HAIRS.size()]
	var face: Dictionary = {"nose": rng.randf_range(0.9, 1.15), "nose_w": rng.randf_range(0.95, 1.35), "bend": rng.randf_range(-0.002, 0.002), "cheek": rng.randf_range(0.7, 1.3),
		"gaunt": rng.randf_range(0.1, 0.8), "chin": rng.randf_range(0.8, 1.2), "lids": rng.randf_range(0.15, 0.5), "age": rng.randf_range(0.1, 0.6), "tilt": rng.randf_range(-0.03, 0.1), "warm": 0.25 + 0.15 * (seed_ % 5),
		"eye": [Color("4a3a28"), BodyMesh.GREY_EYE, BodyMesh.GREEN_EYE][rng.randi() % 3]}
	var look: Dictionary = {"skin": skin, "hair": hair, "jaw": rng.randf_range(0.92, 1.06), "face": face}
	if guise not in [&"girl", &"boy"] and rng.randi() % 4 == 0:  # Canas.
		look["hair"] = StylePalette.ASH
		face["age"] = 0.8
	match guise:
		&"woman":
			face.merge({"fem": 0.9, "nose": rng.randf_range(0.78, 0.94), "nose_w": rng.randf_range(0.8, 0.95), "chin": 0.75, "gaunt": rng.randf_range(0.0, 0.4)}, true)
			look.merge({"jaw": rng.randf_range(0.9, 0.96), "brow": 0.55, "fringe": false}, true)
			if rng.randi() % 3 == 0:
				look["style"] = &"bun"
			else:
				look.merge({"cover": [&"kerchief", cloth.darkened(0.08)], "hat": true}, true)
		&"girl", &"boy":
			face.merge({"young": 1.0, "warm": 0.8, "fem": 0.9 if guise == &"girl" else 0.6, "nose": 0.76, "nose_w": 0.95, "eyes": 1.2, "chin": 0.6, "cheek": 0.5, "gaunt": 0.0, "age": 0.0, "lids": 0.0, "bend": 0.0, "freckles": rng.randf_range(0.0, 1.0)}, true)
			look.merge({"jaw": 0.95, "brow": 0.45, "style": &"braid_back" if guise == &"girl" else &"short"}, true)
		&"elder":
			face.merge({"age": 1.0, "gaunt": 0.7, "lids": 0.5, "long": rng.randf_range(0.02, 0.06), "tilt": 0.1}, true)
			look.merge({"hair": null, "hood": robe.darkened(0.2), "beard": [StylePalette.ASH, StylePalette.BONE.darkened(0.12)][rng.randi() % 2]}, true)
		&"notary":
			face.merge({"stubble": 0.0, "nose": 1.15, "nose_w": 0.95}, true)
			look.merge({"cover": [&"coif", StylePalette.SLATE_DARK], "hat": true}, true)
		&"noble":
			face.merge({"gaunt": 0.0, "cheek": 1.3, "lids": 0.55, "lips": 0.85}, true)
			look.merge({"cover": [&"flat", robe.darkened(0.25)], "hat": true, "fringe": false}, true)
			if rng.randi() % 2 == 0:
				look["beard"] = look["hair"]
		_:
			if rng.randi() % 5 < 3:
				look["beard"] = look["hair"]
			else:
				face["stubble"] = 0.8
			match rng.randi() % 4:
				0: look.merge({"cover": [&"straw", StylePalette.STRAW.darkened(0.12)], "hat": true}, true)
				1, 2: look.merge({"cover": [&"cap", cloth.darkened(0.12)], "hat": true}, true)
				_: face["thin"] = rng.randi() % 2 == 0
	return BodyMesh.head(look, size * (1.2 if guise in [&"girl", &"boy"] else 1.03))


## El cuerpo. `sleeves`: los brazos que lleva juntos delante (−1, 1); el que falta es el que gesticula (Villager).
static func body(guise: StringName, robe: Color, scarf: Color, sleeves: Array, size: float, up: float, seed_: int) -> ArrayMesh:
	if FolkBody.has(guise):
		return FolkBody.body(guise, robe, sleeves, size, up, seed_)
	if guise == &"elder":
		return BodyMesh.robe(robe, scarf, sleeves, size, up)
	var m := BodyMesh.new()
	var same := RandomNumberGenerator.new()  # La piel de las manos y el cuello, la misma que la de la cara.
	same.seed = seed_
	m._look = BodyMesh.COMMON.merged({"fur": guise == &"noble", "skin": SKINS[same.randi() % SKINS.size()]}, true)
	m._unit = size
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_ + 7
	match guise:
		&"woman", &"girl":
			_dress(m, robe, scarf, -up, rng)
		&"notary", &"noble":
			_gown(m, robe, -up, guise == &"noble")
		_:
			_smock(m, robe, -up, rng)
	if guise in [&"man", &"woman", &"noble"]:  # Lo que cuelga del cinto dice de qué vive.
		var trade: Array = [[&"tools", &"pouch"], [&"rope", &"flask"], [&"knife", &"pouch"], [&"flask", &"tools"]][rng.randi() % 4] if guise == &"man" else ([&"keys", &"book"] if guise == &"noble" else [[&"keys", &"pouch"], [&"pouch"], [&"flask", &"keys"]][rng.randi() % 3])
		for i in trade.size():
			var angle: float = [PI * 0.98, PI * 1.72][i]
			var out := Vector3(cos(angle), 0.0, sin(angle))
			m._gear(trade[i], m._v(out.x * (0.198 if guise != &"woman" else 0.18), -up + 0.915, out.z * 0.15), out)
	var linen: Color = robe if guise in [&"notary", &"noble"] else [StylePalette.STONE.lightened(0.1), StylePalette.ASH, robe.lightened(0.1)][rng.randi() % 3]
	if scarf.a > 0.0 or guise == &"noble":
		m._look["tail"] = guise == &"man" or guise == &"boy"
		m._cowl(m._v(0, -up + 1.43, 0), scarf if scarf.a > 0.0 else StylePalette.BONE)
	if guise in [&"woman", &"girl"]:
		linen = StylePalette.STONE.lightened(0.1)  # Las mangas son de la misma camisa.
	for side: float in sleeves:
		arm(m, side, linen, -up, guise in [&"notary", &"noble"])
	return m._sew()


const ON: Dictionary = {&"Hips": 1.0}


static func _pleats(color: Color, deep: float = 0.12) -> Callable:
	return func(i: int) -> Color: return color if i % 2 == 0 else color.darkened(deep)


## Tronco con camisa: `low`, hasta dónde baja.
static func _trunk(m: BodyMesh, y: float, color: Color, slim: float) -> void:
	m._as = Surface.Kind.CLOTH
	m._loft([
		m._ring(m._v(0, y + 0.88, 0), 0.158, 0.118, 0.116, ON, color),
		m._ring(m._v(0, y + 1.02, 0), 0.15 * slim, 0.116, 0.108, ON, color, 0.002),
		m._ring(m._v(0, y + 1.18, 0), 0.172 * lerpf(slim, 1.0, 0.5), 0.133, 0.118, ON, color, 0.002),
		m._ring(m._v(0, y + 1.32, 0), 0.186 * lerpf(slim, 1.0, 0.5), 0.12, 0.118, ON, color),
		m._ring(m._v(0, y + 1.385, 0), 0.15 * lerpf(slim, 1.0, 0.5), 0.088, 0.098, ON, color),
		m._ring(m._v(0, y + 1.43, 0), 0.075, 0.066, 0.068, ON, color.darkened(0.2)),
	], 0.9)
	m._loft([  # El cuello vuelto de la camisa.
		m._ring(m._v(0, y + 1.405, 0.002), 0.112, 0.1, 0.09, ON, color.lightened(0.06), 0.004, {3: m._v(0, -0.03, 0.006)}),
		m._ring(m._v(0, y + 1.45, 0), 0.08, 0.074, 0.072, ON, color.lightened(0.06), 0.002, {3: m._v(0, -0.028, 0.0)}),
		m._ring(m._v(0, y + 1.442, 0), 0.066, 0.06, 0.06, ON, color.darkened(0.3), 0.0, {3: m._v(0, -0.02, 0.0)}),
	], 0.95)
	m._as = Surface.Kind.SKIN
	m._loft([
		m._ring(m._v(0, y + 1.435, 0.004), 0.056, 0.053, 0.053, ON, m._look["skin"]),
		m._ring(m._v(0, y + 1.53, 0.008), 0.053, 0.05, 0.05, ON, m._look["skin"]),
	], 0.9)
	m._as = -1


## Ella: corpiño con cordones, falda de mucho vuelo, mandil y toquilla cruzada.
static func _dress(m: BodyMesh, robe: Color, scarf: Color, y: float, rng: RandomNumberGenerator) -> void:
	var bodice: Color = [robe.darkened(0.28), StylePalette.LEATHER, StylePalette.SLATE_DARK][rng.randi() % 3]
	_trunk(m, y, StylePalette.STONE.lightened(0.1), 0.86)
	m._loft([  # La falda, con su cenefa.
		m._ring(m._v(0, y + 0.02, 0), 0.32, 0.29, 0.3, ON, robe.darkened(0.35), 0.026),
		m._ring(m._v(0, y + 0.1, 0), 0.31, 0.28, 0.29, ON, _pleats(robe), 0.025),
		m._ring(m._v(0, y + 0.45, 0), 0.258, 0.226, 0.24, ON, _pleats(robe), 0.019),
		m._ring(m._v(0, y + 0.78, 0), 0.198, 0.158, 0.17, ON, _pleats(robe), 0.009),
		m._ring(m._v(0, y + 0.92, 0), 0.146, 0.118, 0.114, ON, robe, 0.002),
	], 0.94, false, 18)
	m._loft([  # El corpiño, escotado, sobre la camisa.
		m._ring(m._v(0, y + 0.9, 0), 0.158, 0.127, 0.122, ON, bodice.darkened(0.2)),
		m._ring(m._v(0, y + 0.95, 0), 0.142, 0.116, 0.112, ON, bodice, 0.002),
		m._ring(m._v(0, y + 1.1, 0), 0.158, 0.133, 0.12, ON, bodice, 0.002),
		m._ring(m._v(0, y + 1.215, 0), 0.178, 0.146, 0.13, ON, bodice.darkened(0.2)),
		m._ring(m._v(0, y + 1.235, 0), 0.172, 0.138, 0.124, ON, bodice.darkened(0.2)),
	], 0.9)
	for k in 4:
		for side: float in [-1.0, 1.0]:
			m._box(m._v(side * 0.0, y + 0.99 + k * 0.055, 0.137 + 0.003 * k), Vector3(0.06, 0.005, 0.004), 0.0, ON, StylePalette.BONE.darkened(0.25))
	if rng.randi() % 3 > 0:  # El mandil, arrugado.
		var linen: Color = [StylePalette.ASH, StylePalette.STONE.lightened(0.12), StylePalette.BONE.darkened(0.12)][rng.randi() % 3]
		var grid: Array = []
		for row: Array in [[0.915, 0.075, 0.13], [0.78, 0.11, 0.172], [0.5, 0.135, 0.238], [0.2, 0.15, 0.292]]:
			var line: Array = []
			for k in 7:
				var t: float = lerpf(-1.0, 1.0, k / 6.0)
				line.append(m._v(row[1] * t, y + row[0], row[2] - 0.055 * t * t + (0.008 if k % 2 == 0 else -0.004)))
			grid.append(line)
		for r in grid.size() - 1:
			for k in 6:
				var a: Array = [grid[r][k], grid[r][k + 1], grid[r + 1][k + 1], grid[r + 1][k]]
				for tri: Array in [[0, 1, 2], [0, 2, 3]]:
					m._triangle(tri.map(func(q: int) -> Vector3: return a[q]), [], [ON, ON, ON], linen.darkened(0.1 if k % 2 == 0 else 0.0), a[0] - Vector3.BACK)
		m._loft([m._ring(m._v(0, y + 0.905, 0), 0.162, 0.134, 0.126, ON, linen.darkened(0.15)), m._ring(m._v(0, y + 0.93, 0), 0.156, 0.13, 0.122, ON, linen.darkened(0.15))], 0.92)
	if scarf.a > 0.0:  # La toquilla: baja en pico por la espalda y se anuda delante.
		var back: Dictionary = {8: m._v(0, -0.06, 0), 9: m._v(0, -0.13, 0), 10: m._v(0, -0.17, 0), 11: m._v(0, -0.13, 0), 12: m._v(0, -0.06, 0)}
		m._loft([
			m._ring(m._v(0, y + 1.2, 0), 0.232, 0.176, 0.17, ON, scarf.darkened(0.3), 0.012, back),
			m._ring(m._v(0, y + 1.225, 0), 0.23, 0.172, 0.168, ON, _pleats(scarf), 0.011, back),
			m._ring(m._v(0, y + 1.34, 0), 0.2, 0.146, 0.146, ON, _pleats(scarf), 0.005),
			m._ring(m._v(0, y + 1.42, 0), 0.115, 0.094, 0.1, ON, _pleats(scarf)),
		], 0.94)
		for side: float in [-1.0, 1.0]:
			m._lock([m._v(0, y + 1.235, 0.168), m._v(side * 0.03, y + 1.18, 0.18), m._v(side * 0.045, y + 1.09, 0.17)], 0.02, ON, scarf.darkened(0.12))


## Él: blusón hasta el muslo con cinto, chaleco o no, calzas y botas.
static func _smock(m: BodyMesh, robe: Color, y: float, rng: RandomNumberGenerator) -> void:
	var legs: Color = [StylePalette.EARTH, StylePalette.SLATE_DARK, StylePalette.LEATHER][rng.randi() % 3]
	var long: float = rng.randf_range(0.0, 0.14)
	for side: float in [-1.0, 1.0]:
		var hip: Vector3 = m._v(side * 0.085, y + 0.86, 0)
		var foot: Vector3 = m._v(side * 0.115, y + 0.09, -0.01)
		var way: Vector3 = (foot - hip).normalized()
		m._loft([
			m._tube(hip, way, 0.094, ON, legs), m._tube(hip.lerp(foot, 0.3), way, 0.084, ON, legs), m._tube(hip.lerp(foot, 0.46), way, 0.07, ON, legs.darkened(0.1)),
			m._tube(hip.lerp(foot, 0.52), way, 0.074, ON, legs), m._tube(hip.lerp(foot, 0.68), way, 0.066, ON, legs),
		], 1.0, false, 9)
		var boot: Color = StylePalette.LEATHER.darkened(0.1)
		m._loft([
			m._tube(hip.lerp(foot, 0.6), way, 0.078, ON, boot.lightened(0.1)), m._tube(hip.lerp(foot, 0.67), way, 0.075, ON, boot.darkened(0.2)), m._tube(hip.lerp(foot, 0.68), way, 0.07, ON, boot),
			m._tube(hip.lerp(foot, 0.86), way, 0.056, ON, boot), m._tube(foot, way, 0.055, ON, boot),
		], 1.0, false, 9)
		var ground: Vector3 = Vector3(foot.x, y * m._unit, foot.z)
		var up: Vector3 = Vector3.UP * m._unit
		var wide: Vector3 = Vector3.RIGHT * m._unit
		m._loft([
			[ground + m._v(0, 0.045, -0.06), wide * 0.03, up * 0.04, up * 0.043, ON, boot], [ground + m._v(0, 0.055, 0.0), wide * 0.044, up * 0.058, up * 0.053, ON, boot],
			[ground + m._v(0, 0.042, 0.08), wide * 0.05, up * 0.042, up * 0.04, ON, boot], [ground + m._v(0, 0.026, 0.16), wide * 0.034, up * 0.022, up * 0.024, ON, boot],
		], 0.75, false, 9)
	_trunk(m, y, robe, 1.0)
	var frayed: Dictionary = {}
	for i in BodyMesh.SIDES:
		frayed[i] = m._v(0, 0.012 * sin(i * 2.7 + long * 60.0), 0)
	m._loft([
		m._ring(m._v(0, y + 0.6 - long, 0), 0.226, 0.182, 0.18, ON, robe.darkened(0.3), 0.016, frayed),
		m._ring(m._v(0, y + 0.64 - long, 0), 0.222, 0.178, 0.176, ON, _pleats(robe), 0.015, frayed),
		m._ring(m._v(0, y + 0.8, 0), 0.186, 0.148, 0.146, ON, _pleats(robe), 0.008),
		m._ring(m._v(0, y + 0.93, 0), 0.164, 0.128, 0.124, ON, robe, 0.003),
		m._ring(m._v(0, y + 0.99, 0), 0.158, 0.124, 0.118, ON, robe),
	], 0.92)
	m._loft([m._ring(m._v(0, y + 0.9, 0), 0.18, 0.143, 0.139, ON, StylePalette.LEATHER), m._ring(m._v(0, y + 0.945, 0), 0.177, 0.141, 0.137, ON, StylePalette.LEATHER)], 0.92)
	m._box(m._v(0, y + 0.922, 0.143), Vector3(0.04, 0.036, 0.01), 0.0, ON, StylePalette.ASH.darkened(0.25))
	m._box(m._v(-0.14, y + 0.87, 0.1), Vector3(0.075, 0.085, 0.045), -0.75, ON, StylePalette.EARTH)
	if rng.randi() % 2 == 0:  # Chaleco sin mangas, abierto.
		var vest: Color = [StylePalette.LEATHER, StylePalette.SLATE_DARK, robe.darkened(0.35)][rng.randi() % 3]
		var part: Callable = func(i: int) -> Color: return robe if i == 2 or i == 3 else vest
		var gap: Dictionary = {3: m._v(0, 0, -0.012)}
		m._loft([
			m._ring(m._v(0, y + 0.955, 0), 0.172, 0.134, 0.13, ON, part, 0.003, gap), m._ring(m._v(0, y + 1.16, 0), 0.182, 0.142, 0.128, ON, part, 0.003, gap),
			m._ring(m._v(0, y + 1.32, 0), 0.192, 0.128, 0.126, ON, part, 0.0, gap), m._ring(m._v(0, y + 1.4, 0), 0.142, 0.084, 0.1, ON, part, 0.0, gap),
		], 0.9)
	else:  # O un remiendo grande, y la abertura con cordón.
		m._box(m._v(0.07, y + 1.13, 0.129), Vector3(0.085, 0.08, 0.008), 0.2, ON, robe.lightened(0.16))
		m._lock([m._v(0, y + 1.39, 0.093), m._v(0.002, y + 1.32, 0.124), m._v(0, y + 1.24, 0.136)], 0.006, ON, StylePalette.LEATHER.darkened(0.3))


## Los de la capital: ropón hasta los pies, con botonadura y cuello; el noble, con vuelta de piel y cadena.
static func _gown(m: BodyMesh, robe: Color, y: float, rich: bool) -> void:
	var trim: Color = StylePalette.BONE.darkened(0.12) if rich else StylePalette.ASH.darkened(0.2)
	_trunk(m, y, robe, 1.06 if rich else 0.94)
	var front: Callable = func(i: int) -> Color: return robe.darkened(0.22) if i == 2 or i == 3 else (robe if i % 2 == 0 else robe.darkened(0.1))
	var belly: float = 1.14 if rich else 1.0
	m._loft([
		m._ring(m._v(0, y + 0.01, 0), 0.27, 0.23, 0.24, ON, trim, 0.012),
		m._ring(m._v(0, y + 0.06, 0), 0.268, 0.228, 0.238, ON, front, 0.012),
		m._ring(m._v(0, y + 0.5, 0), 0.225, 0.185, 0.19, ON, front, 0.009),
		m._ring(m._v(0, y + 0.9, 0), 0.178 * belly, 0.142 * belly, 0.132, ON, front, 0.004),
		m._ring(m._v(0, y + 1.1, 0), 0.178 * belly, 0.144 * belly, 0.126, ON, front, 0.002),
		m._ring(m._v(0, y + 1.31, 0), 0.194, 0.132, 0.126, ON, front),
		m._ring(m._v(0, y + 1.39, 0), 0.15, 0.094, 0.104, ON, front),
		m._ring(m._v(0, y + 1.42, 0), 0.09, 0.076, 0.078, ON, trim),
	], 0.94)
	for k in 9:  # La botonadura.
		var h: float = 1.33 - k * 0.075
		var deep: float = lerpf(0.146 * belly, 0.13, smoothstep(1.1, 1.33, h)) if h > 0.9 else lerpf(0.185, 0.142 * belly, (h - 0.5) / 0.4)
		m._box(m._v(0, y + h, deep + 0.004), Vector3(0.014, 0.014, 0.01), 0.0, ON, trim)
	m._loft([m._ring(m._v(0, y + 0.905, 0), 0.186 * belly, 0.152 * belly, 0.14, ON, StylePalette.LEATHER), m._ring(m._v(0, y + 0.94, 0), 0.184 * belly, 0.15 * belly, 0.138, ON, StylePalette.LEATHER)], 0.94)
	if rich:  # La cadena.
		var path: Array = []
		for k in 9:
			var a: float = lerpf(-1.0, 1.0, k / 8.0)
			path.append(m._v(a * 0.12, y + 1.38 - 0.17 * (1.0 - a * a), 0.11 + 0.05 * (1.0 - a * a)))
		for k in path.size() - 1:
			m._lock([path[k], (path[k] + path[k + 1]) * 0.5, path[k + 1]], 0.0085, ON, StylePalette.STRAW.darkened(0.2))
	else:  # El tintero y la caja de plumas, colgando del cinto.
		m._box(m._v(0.165, y + 0.8, 0.075), Vector3(0.05, 0.15, 0.04), 0.6, ON, StylePalette.LEATHER)
		m._box(m._v(-0.16, y + 0.83, 0.085), Vector3(0.05, 0.06, 0.05), -0.6, ON, StylePalette.SLATE_DARK)


## Un brazo doblado, con la manga remangada (`wide`: manga ancha de ropón) y la mano con sus dedos.
static func arm(m: BodyMesh, side: float, color: Color, y: float, wide: bool) -> void:
	var skin: Color = m._look["skin"]
	var shoulder: Vector3 = m._v(0.178 * side, y + 1.335, 0.0)
	var elbow: Vector3 = m._v(0.235 * side, y + 1.09, 0.07)
	var hand: Vector3 = m._v(0.05 * side, y + 1.0, 0.25 + 0.012 * side)
	var way: Vector3 = (hand - elbow).normalized()
	var down: Vector3 = (elbow - shoulder).normalized()
	var u: float = m._unit
	m._loft([
		m._tube(shoulder + m._v(-0.055 * side, 0.03, 0.0), m._v(side, -0.5, 0.0).normalized(), 0.036, ON, color), m._tube(shoulder + m._v(-0.01 * side, 0.012, 0.0), m._v(side, -0.9, 0.0).normalized(), 0.053, ON, color),
		m._tube(shoulder + down * 0.045 * u, down, 0.06, ON, color), m._tube(shoulder.lerp(elbow, 0.5), down, 0.054, ON, color.darkened(0.08)),
		m._tube(shoulder.lerp(elbow, 0.7), down, 0.059, ON, color), m._tube(elbow - down * 0.02 * u, (down + way).normalized(), 0.052, ON, color.darkened(0.1)),
		m._tube(elbow + way * 0.05 * u, way, 0.058, ON, color),
		m._tube(elbow.lerp(hand, 0.55), way, 0.076 if wide else 0.054, ON, color.darkened(0.12)), m._tube(elbow.lerp(hand, 0.72), way, 0.088 if wide else 0.057, ON, color.darkened(0.2)),
		m._tube(elbow.lerp(hand, 0.73), way, 0.05 if wide else 0.036, ON, color.darkened(0.45)),
	], 1.0, false, BodyMesh.LIMB_SIDES)
	m._loft([
		m._tube(elbow.lerp(hand, 0.6), way, 0.036, ON, skin), m._tube(hand - way * 0.045 * u, way, 0.027, ON, skin), m._tube(hand - way * 0.01 * u, way, 0.035, ON, skin), m._tube(hand + way * 0.035 * u, way, 0.034, ON, skin),
		m._tube(hand + way * 0.045 * u, way, 0.02, ON, skin),
	], 0.88, false, 8)
	var across: Vector3 = way.cross(Vector3.BACK).normalized()
	for f in 4:
		var from: Vector3 = hand + way * 0.032 * u + across * (0.024 - 0.016 * f) * u
		m._lock([from, from + way * 0.03 * u + Vector3.BACK * 0.006 * u, from + way * 0.052 * u - Vector3.BACK * 0.006 * u], 0.0098, ON, skin.darkened(0.04 * (f % 2)))
	var thumb: Vector3 = hand - way * 0.005 * u + across * 0.03 * u
	m._lock([thumb, thumb + way * 0.03 * u + across * 0.018 * u + Vector3.BACK * 0.01 * u, thumb + way * 0.058 * u + across * 0.014 * u], 0.011, ON, skin)
