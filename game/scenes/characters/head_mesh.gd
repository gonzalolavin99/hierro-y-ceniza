class_name HeadMesh
extends RefCounted
## La cabeza de la gente, esculpida en código (docs/21 §B): una superficie de 24 filas por 26 columnas a la que se le hunden
## las cuencas, se le sacan pómulos, ceño y barbilla, y se le ponen ojos redondos con párpados, nariz, labios, cejas, barba y
## pelo a mechones. `look.face` cambia los rasgos: así nadie tiene la cara de otro. La cose BodyMesh, que es quien
## guarda los puntos; mira a +Z y el origen es la unión con el cuello (`at`).

## Rasgos (docs/21 §B). nose, nose_w, cheek, chin, lips, eyes: multiplican. bend: nariz torcida (m). gaunt: mejillas hundidas.
## lids: párpados caídos (0–1). age: arrugas (0–1). fem: facciones suaves (0–1). stubble: sombra de barba. freckles: pecas.
## tilt: caída del ojo hacia fuera. eye: color del iris. long: barba larga (m). thin: pelo ralo por arriba.
const FACE: Dictionary = {"nose": 1.0, "nose_w": 1.0, "bend": 0.0, "cheek": 1.0, "gaunt": 0.0, "chin": 1.0, "lips": 1.0, "eyes": 1.0, "lids": 0.15, "age": 0.0, "fem": 0.0,
	"stubble": 0.0, "freckles": 0.0, "tilt": 0.0, "eye": Color("4a3a28"), "long": 0.0, "thin": false,
	"young": 0.0, "warm": 0.0}  # young: cara redonda de niño. warm: el gesto en reposo, más amable.

## La calavera, de la barbilla a la coronilla: [altura, medio ancho, delante, detrás, centro].
const SHAPE: Array = [[-0.022, 0.006, 0.012, 0.01, 0.052], [-0.018, 0.024, 0.038, 0.03, 0.045], [0.0, 0.046, 0.066, 0.064, 0.034], [0.026, 0.062, 0.081, 0.082, 0.02], [0.05, 0.069, 0.09, 0.09, 0.01],
	[0.075, 0.074, 0.0935, 0.095, 0.004], [0.098, 0.077, 0.095, 0.098, 0.001], [0.116, 0.077, 0.096, 0.1, 0.0], [0.134, 0.077, 0.099, 0.102, 0.0], [0.165, 0.076, 0.098, 0.102, 0.0],
	[0.205, 0.061, 0.075, 0.084, -0.004], [0.228, 0.035, 0.042, 0.05, -0.008], [0.236, 0.004, 0.005, 0.006, -0.012]]
const ROWS: PackedFloat32Array = [-0.022, -0.018, -0.01, 0.0, 0.01, 0.019, 0.027, 0.035, 0.043, 0.051, 0.06, 0.07, 0.08, 0.09, 0.099, 0.107, 0.115, 0.123, 0.132, 0.143, 0.16, 0.185, 0.21, 0.236]
const HALF: int = 13
const ROUND: float = 0.94
const EYE: Vector2 = Vector2(0.0315, 0.1135)

var m: BodyMesh
var at: Vector3
var on: Dictionary = {&"Head": 1.0}
var face: Dictionary
var skin: Color
var beard: Variant
var jaw: float


static func build(maker: BodyMesh, where: Vector3) -> void:
	var h := HeadMesh.new()
	h.m = maker
	h.at = where
	h.face = FACE.merged(maker._look["face"], true)
	h.skin = maker._look["skin"]
	h.beard = maker._look["beard"]
	h.jaw = maker._look["jaw"]
	h._skull()
	if maker._look["blank"]:  # Bajo la capucha, solo sombra: ni ojos ni boca.
		h._hood_or_hair()
		return
	h._nose()
	for side: float in [-1.0, 1.0]:
		h._eye(side)
		h._brow(side)
		h._ear(side)
	h._lips()
	if h.beard:
		h._whiskers()
	h._hood_or_hair()


func _hood_or_hair() -> void:
	m._as = -1
	if m._look["hair"]:
		_hair(m._look["hair"])
	if m._look["hood"]:
		m._hood(at, on, m._look["hood"], m._look["peak"])
	if m._look["cover"]:
		_cover(m._look["cover"][0], m._look["cover"][1])


## Lo que lleva la gente en la cabeza: &"kerchief" (pañuelo atado a la nuca), &"cap" (gorro de lana), &"straw" (sombrero de paja),
## &"coif" (cofia de escribano) o &"flat" (bonete).
func _cover(kind: StringName, color: Color) -> void:
	var folds: Callable = func(i: int) -> Color: return color if i % 2 == 0 else color.darkened(0.1)
	var rim: Color = color.darkened(0.25)
	match kind:
		&"kerchief":
			m._loft([
				m._ring(at + m._v(0, 0.045, -0.055), 0.066, 0.01, 0.055, on, rim),
				m._ring(at + m._v(0, 0.1, -0.03), 0.09, 0.018, 0.088, on, folds, 0.002),
				m._ring(at + m._v(0, 0.145, -0.012), 0.092, 0.05, 0.106, on, folds, 0.002),
				m._ring(at + m._v(0, 0.178, -0.002), 0.09, 0.103, 0.112, on, rim),
				m._ring(at + m._v(0, 0.192, -0.002), 0.088, 0.102, 0.111, on, folds, 0.002),
				m._ring(at + m._v(0, 0.226, -0.01), 0.066, 0.074, 0.085, on, folds, 0.001),
				m._ring(at + m._v(0, 0.25, -0.016), 0.014, 0.018, 0.02, on, color),
			], 0.96)
			m._box(at + m._v(0, 0.075, -0.122), Vector3(0.034, 0.03, 0.03), 0.0, on, rim)
			for side: float in [-1.0, 1.0]:
				m._lock([at + m._v(0, 0.075, -0.125), at + m._v(side * 0.03, 0.035, -0.14), at + m._v(side * 0.042, -0.03, -0.128)], 0.019, on, color.darkened(0.08))
		&"cap":
			m._loft([
				m._ring(at + m._v(0, 0.146, -0.006), 0.094, 0.104, 0.112, on, rim, 0.002), m._ring(at + m._v(0, 0.16, -0.006), 0.099, 0.112, 0.118, on, rim, 0.002), m._ring(at + m._v(0, 0.19, -0.006), 0.096, 0.108, 0.114, on, folds, 0.003),
				m._ring(at + m._v(0, 0.225, -0.014), 0.084, 0.09, 0.1, on, folds, 0.004), m._ring(at + m._v(0, 0.262, -0.036), 0.052, 0.05, 0.062, on, folds, 0.003), m._ring(at + m._v(0, 0.272, -0.062), 0.016, 0.018, 0.02, on, rim),
			], 1.0)
		&"straw":
			m._loft([
				m._ring(at + m._v(0, 0.16, 0.0), 0.186, 0.19, 0.192, on, folds, 0.004), m._ring(at + m._v(0, 0.172, 0.0), 0.184, 0.188, 0.19, on, folds, 0.003), m._ring(at + m._v(0, 0.188, -0.004), 0.1, 0.112, 0.118, on, StylePalette.LEATHER),
				m._ring(at + m._v(0, 0.208, -0.004), 0.095, 0.107, 0.112, on, folds, 0.002), m._ring(at + m._v(0, 0.262, -0.008), 0.074, 0.084, 0.088, on, folds, 0.002), m._ring(at + m._v(0, 0.274, -0.008), 0.02, 0.024, 0.026, on, color),
			], 1.0)
		&"coif":
			m._loft([
				m._ring(at + m._v(0, 0.075, -0.034), 0.09, 0.02, 0.09, on, rim), m._ring(at + m._v(0, 0.13, -0.016), 0.092, 0.04, 0.106, on, color), m._ring(at + m._v(0, 0.176, -0.002), 0.09, 0.103, 0.113, on, rim),
				m._ring(at + m._v(0, 0.19, -0.002), 0.088, 0.102, 0.111, on, color), m._ring(at + m._v(0, 0.23, -0.01), 0.064, 0.074, 0.084, on, color), m._ring(at + m._v(0, 0.252, -0.014), 0.012, 0.014, 0.016, on, color),
			], 0.96)
		&"flat":
			m._loft([
				m._ring(at + m._v(0, 0.165, -0.002), 0.092, 0.106, 0.113, on, rim), m._ring(at + m._v(0, 0.198, -0.002), 0.094, 0.108, 0.115, on, rim), m._ring(at + m._v(0, 0.206, -0.002), 0.13, 0.142, 0.15, on, folds, 0.004),
				m._ring(at + m._v(0, 0.232, -0.006), 0.134, 0.144, 0.154, on, folds, 0.005), m._ring(at + m._v(0, 0.252, -0.01), 0.07, 0.08, 0.086, on, color), m._ring(at + m._v(0, 0.255, -0.01), 0.006, 0.008, 0.008, on, color),
			], 1.0)


# --- La forma ----------------------------------------------------------------------

## Medidas de la calavera a la altura `y`: [medio ancho, delante, detrás, centro].
func _slice(y: float) -> Array:
	var k: int = 0
	while k < SHAPE.size() - 2 and y > SHAPE[k + 1][0]:
		k += 1
	var t: float = clampf(inverse_lerp(SHAPE[k][0], SHAPE[k + 1][0], y), 0.0, 1.0)
	var out: Array = []
	for c in range(1, 5):
		var a: float = SHAPE[k][c]
		var b: float = SHAPE[k + 1][c]
		out.append(cubic_interpolate(a, b, SHAPE[maxi(k - 1, 0)][c], SHAPE[mini(k + 2, SHAPE.size() - 1)][c], t))
	out[0] *= lerpf(jaw, 1.0, smoothstep(0.03, 0.085, y)) * (1.0 + 0.09 * float(face["young"]) * _bump(0.0, y, 0.0, 0.05, 1.0, 0.035))
	return out


static func _bump(x: float, y: float, cx: float, cy: float, rx: float, ry: float) -> float:
	var dx: float = (x - cx) / rx
	var dy: float = (y - cy) / ry
	return exp(-(dx * dx + dy * dy))


## Lo que sobresale (o se hunde) la cara en (x, y), hacia fuera.
func _relief(x: float, y: float) -> float:
	var a: float = absf(x)
	var soft: float = face["fem"]
	var out: float = 0.0055 * _bump(a, y, 0.026, 0.1365, 0.03, 0.0085) * (1.0 - 0.75 * soft) * (1.0 - 0.7 * float(face["young"]))  # El ceño.
	out -= 0.0115 * _bump(a, y, EYE.x, EYE.y, 0.0215, 0.0125)  # Las cuencas.
	out -= 0.003 * _bump(a, y, 0.013, 0.115, 0.007, 0.012)
	out += 0.002 * soft * _bump(a, y, 0.045, 0.05, 0.02, 0.02)  # Mejillas llenas.
	out += 0.006 * float(face["young"]) * _bump(a, y, 0.045, 0.058, 0.024, 0.022)
	out += 0.0062 * (1.0 - 0.7 * float(face["young"])) * float(face["cheek"]) * _bump(a, y, 0.048, 0.088, 0.02, 0.012)  # Los pómulos.
	out -= (0.002 + 0.0075 * float(face["gaunt"])) * _bump(a, y, 0.05, 0.053, 0.018, 0.018)
	out += 0.0055 * _bump(a, y, 0.0, 0.044, 0.027, 0.018)  # Lo que abultan los dientes.
	out -= 0.004 * _bump(a, y, 0.0, 0.0255, 0.018, 0.006)
	out += 0.0065 * float(face["chin"]) * _bump(a, y, 0.0, 0.006, 0.019, 0.012)  # La barbilla.
	out -= 0.0022 * _bump(a, y, 0.03 + (0.06 - y) * 0.25, 0.06, 0.005, 0.02) * (0.6 + float(face["age"]) * 1.5)  # El pliegue de la nariz a la boca.
	out -= 0.003 * _bump(a, y, 0.068, 0.142, 0.016, 0.018)  # Las sienes.
	if face["age"] > 0.0:
		out -= 0.0011 * float(face["age"]) * maxf(sin((y + 0.09 * a * a * 10.0) * 520.0), 0.0) * smoothstep(0.145, 0.152, y) * smoothstep(0.19, 0.18, y) * smoothstep(0.055, 0.03, a)
		out -= 0.0035 * float(face["age"]) * _bump(a, y, 0.034, 0.099, 0.014, 0.004)  # Las bolsas.
	return out


## Cuánto adelante llega la cara en (x, y).
func front(x: float, y: float) -> float:
	var s: Array = _slice(y)
	var c: float = pow(clampf(absf(x) / s[0], 0.0, 1.0), 1.0 / ROUND)
	return s[3] + s[1] * pow(maxf(1.0 - c * c, 0.0), ROUND * 0.5) + _relief(x, y)


## Dónde crece la barba (0 a 1).
func _bearded(x: float, y: float, z: float) -> float:
	var a: float = absf(x)
	if z < -0.012:
		return 0.0
	var top: float = 0.048 + 0.052 * smoothstep(0.05, 0.073, a)
	var mouth: float = _bump(x, y, 0.0, 0.043, 0.027, 0.0135)
	return smoothstep(top + 0.004, top - 0.006, y) * smoothstep(0.62, 0.4, mouth)


func _skull() -> void:
	var grid: Array[PackedVector3Array] = []
	var paint: Array[PackedColorArray] = []
	var mask: Array[PackedFloat32Array] = []
	var blank: bool = m._look["blank"]
	var grow: float = 0.0095 if beard else 0.0
	for r in ROWS.size():
		var y: float = ROWS[r]
		var s: Array = _slice(y)
		var line := PackedVector3Array()
		var tones := PackedColorArray()
		var furry := PackedFloat32Array()
		for i in HALF * 2:
			var u: float = float(i) / HALF - 1.0
			var angle: float = PI * 0.5 - PI * u * (0.6 + 0.4 * u * u)  # Más puntos por delante que por detrás.
			var c: float = cos(angle)
			var n: float = sin(angle)
			var x: float = signf(c) * pow(absf(c), ROUND) * s[0]
			var z: float = s[3] + signf(n) * pow(absf(n), ROUND) * (s[1] if n > 0.0 else s[2])
			var out := Vector3(c * 0.75, 0.0, n).normalized()
			var ahead: float = smoothstep(-0.1, 0.45, n)
			var hairy: float = _bearded(x, y, z) if beard and not blank else 0.0
			var tuft: float = 0.65 + 0.35 * sin(i * 2.4 + r * 0.9)
			var p := Vector3(x, y, z) + out * (_relief(x, y) * ahead + grow * hairy * hairy * tuft)
			p.y -= hairy * (0.004 + float(face["long"]) * smoothstep(0.03, -0.02, y) * tuft)
			if y < 0.034:  # La barbilla de ellas y de los niños, más corta.
				p.y = 0.034 + (p.y - 0.034) * (1.0 - 0.24 * float(face["fem"]) - 0.14 * float(face["young"]))
			line.append(at + p * m._unit)
			tones.append(_tone(x, y, ahead))
			furry.append(hairy)
		grid.append(line)
		paint.append(tones)
		mask.append(furry)
	m._morph = func(p: Vector3) -> Dictionary:  # Al abrir la boca baja la barbilla.
		var q: Vector3 = (p - at) / m._unit
		return {&"open": m._v(0, -0.009, -0.002) * smoothstep(0.036, 0.02, q.y) * smoothstep(-0.01, 0.05, q.z)}
	var smooth: Array[PackedVector3Array] = normals_of(grid, true)
	var width: int = HALF * 2
	for r in ROWS.size() - 1:
		for i in width:
			var j: int = (i + 1) % width
			for tri: Array in [[[r, i], [r, j], [r + 1, j]], [[r, i], [r + 1, j], [r + 1, i]]]:
				var p: Array = tri.map(func(c: Array) -> Vector3: return grid[c[0]][c[1]])
				var hairy: float = (mask[tri[0][0]][tri[0][1]] + mask[tri[1][0]][tri[1][1]] + mask[tri[2][0]][tri[2][1]]) / 3.0
				var tones: Variant
				if hairy > 0.4:
					m._as = Surface.Kind.HAIR
					tones = (beard as Color).darkened(0.16 if (i + r) % 3 == 0 else 0.0)
				else:
					m._as = Surface.Kind.PLAIN if blank else Surface.Kind.SKIN
					tones = tri.map(func(c: Array) -> Color: return paint[c[0]][c[1]])
				m._triangle(p, tri.map(func(c: Array) -> Vector3: return smooth[c[0]][c[1]]), [on, on, on], tones, at + m._v(0, 0.1, 0))
	m._morph = Callable()


## El color de la piel en cada sitio: mejillas y nariz con sangre, cuencas en sombra, pecas, arrugas y barba de dos días.
func _tone(x: float, y: float, ahead: float) -> Color:
	var a: float = absf(x)
	var warm: float = 0.13 * _bump(a, y, 0.046, 0.076, 0.02, 0.016) + 0.05 * _bump(a, y, 0.0, 0.07, 0.02, 0.02)
	var dark: float = 0.13 * _bump(a, y, EYE.x, 0.118, 0.022, 0.011) + 0.12 * _bump(a, y, 0.03, 0.1, 0.014, 0.005) * (0.4 + float(face["age"]))
	dark += 0.1 * float(face["gaunt"]) * _bump(a, y, 0.05, 0.05, 0.02, 0.02) + 0.14 * smoothstep(0.004, -0.02, y)
	var color: Color = skin.lerp(StylePalette.RUST, (warm * (1.0 + 0.4 * float(face["fem"]))) * ahead)
	if face["stubble"] > 0.0:
		color = color.lerp(StylePalette.SLATE_DARK, 0.3 * float(face["stubble"]) * maxf(_bearded(x, y, 1.0), 0.8 * _bump(x, y, 0.0, 0.057, 0.024, 0.006)) * ahead)
	if face["freckles"] > 0.0:
		var spot: float = maxf(sin(x * 900.0) * sin(y * 1100.0 + x * 300.0), 0.0) * _bump(a, y, 0.026, 0.085, 0.03, 0.017)
		dark += 0.28 * float(face["freckles"]) * spot
	return color.darkened(clampf(dark * ahead, 0.0, 0.5))


# --- Los rasgos ----------------------------------------------------------------------

## Normales suaves de una rejilla de puntos. `closed`: la última columna toca con la primera.
static func normals_of(grid: Array[PackedVector3Array], closed: bool) -> Array[PackedVector3Array]:
	var out: Array[PackedVector3Array] = []
	var width: int = grid[0].size()
	for r in grid.size():
		var line := PackedVector3Array()
		for i in width:
			var left: int = (i + width - 1) % width if closed else maxi(i - 1, 0)
			var right: int = (i + 1) % width if closed else mini(i + 1, width - 1)
			var across: Vector3 = grid[r][right] - grid[r][left]
			var up: Vector3 = grid[mini(r + 1, grid.size() - 1)][i] - grid[maxi(r - 1, 0)][i]
			var normal: Vector3 = across.cross(up)
			line.append(normal.normalized() if normal.length_squared() > 1e-16 else Vector3.UP)
		out.append(line)
	return out


## Una lámina de puntos (filas de abajo arriba o al revés) cosida con normales suaves que huyen de `inside`.
func _sheet(grid: Array[PackedVector3Array], tone: Callable, inside: Vector3) -> void:
	var smooth: Array[PackedVector3Array] = normals_of(grid, false)
	for r in grid.size() - 1:
		for i in grid[r].size() - 1:
			for tri: Array in [[[r, i], [r, i + 1], [r + 1, i + 1]], [[r, i], [r + 1, i + 1], [r + 1, i]]]:
				var p: Array = tri.map(func(c: Array) -> Vector3: return grid[c[0]][c[1]])
				var n: Array = tri.map(func(c: Array) -> Vector3:
					var normal: Vector3 = smooth[c[0]][c[1]]
					return normal if normal.dot(grid[c[0]][c[1]] - inside) >= 0.0 else -normal)
				m._triangle(p, n, [on, on, on], tone.call(r, i), inside)


func _nose() -> void:
	m._as = Surface.Kind.SKIN
	var long: float = face["nose"]
	var wide: float = face["nose_w"] * (1.0 - 0.12 * float(face["fem"]))
	var bend: float = face["bend"]
	# [altura, medio ancho, cuánto sale]
	var cuts: Array = [[0.134, 0.012, 0.0], [0.122, 0.0098, 0.0052], [0.107, 0.0098, 0.012], [0.092, 0.0104, 0.0185], [0.0815, 0.0125, 0.0245], [0.0745, 0.0158, 0.0238], [0.069, 0.0152, 0.0165], [0.0665, 0.0105, 0.004]]
	var grid: Array[PackedVector3Array] = []
	for cut: Array in cuts:
		var y: float = 0.134 - (0.134 - cut[0]) * lerpf(1.0, long, 0.6)
		var line := PackedVector3Array()
		var base: float = front(0.016, y) - 0.004
		var shift: float = bend * _bump(0.0, y, 0.0, 0.1, 1.0, 0.018)
		for i in 9:
			var angle: float = lerpf(-PI * 0.5, PI * 0.5, i / 8.0)
			var tall: float = (cut[2] * long + front(0.0, y) - base)
			line.append(at + m._v(shift + cut[1] * wide * sin(angle), y, base + tall * pow(cos(angle), 1.25)))
		grid.append(line)
	var tip: Color = skin.lerp(StylePalette.RUST, 0.09)
	_sheet(grid, func(r: int, i: int) -> Color: return skin.darkened(0.3) if r >= 6 else (tip if r >= 3 and i > 1 and i < 6 else skin.darkened(0.03 * absf(i - 3.5) / 3.5)), at + m._v(0, 0.095, 0.07))
	var under: float = 0.134 - (0.134 - 0.0685) * lerpf(1.0, long, 0.6)
	for side: float in [-1.0, 1.0]:  # Los agujeros.
		m._as = Surface.Kind.PLAIN
		m._box(at + m._v(side * 0.0062 * wide, under - 0.0012, front(0.0, under) + 0.0085 * long), Vector3(0.0062, 0.0022, 0.0085), 0.0, on, skin.darkened(0.72))


## Un punto de la esfera del ojo: `turn` hacia fuera, `up` hacia arriba (radianes).
func _on_eye(middle: Vector3, radius: float, turn: float, up: float) -> Vector3:
	return middle + m._v(1.12 * radius * sin(turn) * cos(up), radius * sin(up), radius * cos(turn) * cos(up))


func _eye(side: float) -> void:
	var big: float = 0.0148 * float(face["eyes"]) * (1.0 + 0.1 * float(face["fem"]))
	var here := Vector3(side * EYE.x, EYE.y, front(EYE.x, EYE.y) - big + 0.0062)
	var middle: Vector3 = at + here * m._unit
	# El globo: pupila, iris (con su borde oscuro) y blanco; y una chispa de luz.
	m._as = Surface.Kind.PLAIN
	var iris: Color = face["eye"]
	var rings: Array = [[0.0, null], [0.15, StylePalette.SLATE_DARK.darkened(0.72)], [0.33, iris], [0.42, iris.darkened(0.5)], [0.68, StylePalette.BONE.darkened(0.08)], [1.05, StylePalette.BONE.darkened(0.5)]]
	const AROUND: int = 10
	for k in range(1, rings.size()):
		for i in AROUND:
			var a: float = TAU * i / AROUND
			var b: float = TAU * (i + 1) / AROUND
			var corner: Array = [[rings[k - 1][0], a], [rings[k - 1][0], b], [rings[k][0], b], [rings[k][0], a]].map(func(c: Array) -> Vector3:
				return middle + m._v(1.12 * big * sin(c[0]) * cos(c[1]), big * sin(c[0]) * sin(c[1]), big * cos(c[0])))
			if k > 1:
				m._triangle([corner[0], corner[1], corner[2]], [], [on, on, on], rings[k][1], middle)
			m._triangle([corner[0], corner[2], corner[3]], [], [on, on, on], rings[k][1], middle)
	m._box(_on_eye(middle, big * 1.03, -0.17, 0.2), Vector3(0.0024, 0.0024, 0.001), 0.0, on, Color.WHITE)
	# Los párpados: el de arriba baja al parpadear.
	m._as = Surface.Kind.SKIN
	const ACROSS: int = 8
	const SIDE: float = 1.38
	var drop: float = 0.24 * float(face["lids"])
	var lid: Color = skin.darkened(0.1 + 0.06 * float(face["age"])).lerp(StylePalette.RUST, 0.05)
	var upper := func(i: int, open: bool) -> float:
		var turn: float = lerpf(-1.0, 1.0, float(i) / ACROSS)
		var lean: float = -float(face["tilt"]) * turn * side
		return (lerpf(0.47 - drop, -0.12, turn * turn) if open else lerpf(-0.42, -0.14, turn * turn)) + lean
	var lower := func(i: int) -> float:
		var turn: float = lerpf(-1.0, 1.0, float(i) / ACROSS)
		return lerpf(-0.46, -0.14, turn * turn) - float(face["tilt"]) * turn * side
	var top: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	var lash: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	var bottom: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	var shut: Dictionary = {}
	for i in ACROSS + 1:
		var turn: float = lerpf(-SIDE, SIDE, float(i) / ACROSS)
		var edge: float = upper.call(i, true)
		var closed: float = upper.call(i, false)
		for r in 4:
			var t: float = r / 3.0
			var p: Vector3 = _on_eye(middle, big * lerpf(1.14, 1.1, t), turn, lerpf(edge, 1.35, t))
			top[r].append(p)
			shut[p] = _on_eye(middle, big * lerpf(1.17, 1.1, t), turn, lerpf(closed, 1.35, t)) - p
		for r in 2:
			var p: Vector3 = _on_eye(middle, big * lerpf(1.16, 1.2, r), turn, edge + lerpf(0.03, -0.085 - 0.04 * float(face["fem"]), r))
			lash[r].append(p)
			shut[p] = _on_eye(middle, big * lerpf(1.18, 1.22, r), turn, closed + lerpf(0.03, -0.085, r)) - p
		var low: float = lower.call(i)
		for r in 3:
			bottom[r].append(_on_eye(middle, big * lerpf(1.08, 1.12, r / 2.0), turn, lerpf(low, -1.3, r / 2.0)))
	m._morph = func(p: Vector3) -> Dictionary: return {&"blink": shut[p]} if shut.has(p) else {}
	_sheet(top, func(r: int, _i: int) -> Color: return lid.darkened(0.06) if r == 0 else lid, middle)
	m._as = Surface.Kind.PLAIN
	_sheet(lash, func(_r: int, _i: int) -> Color: return skin.darkened(0.7 + 0.1 * float(face["fem"])), middle)
	m._morph = Callable()
	m._as = Surface.Kind.SKIN
	_sheet(bottom, func(r: int, _i: int) -> Color: return lid.lerp(StylePalette.RUST, 0.08) if r == 0 else lid, middle)


## La ceja: dos mechones que siguen el hueso.
func _brow(side: float) -> void:
	var color: Color = m._look["hair"] if m._look["hair"] else (beard if beard else StylePalette.LEATHER)
	var thick: float = float(m._look["brow"]) * (1.0 - 0.5 * float(face["young"]))
	if thick <= 0.0:
		return
	m._as = Surface.Kind.HAIR
	m._morph = _brow_shift
	var arch: float = 0.0025 + 0.003 * float(face["fem"])
	var path: Array = []
	for k in 5:
		var x: float = lerpf(0.0125, 0.0535, k / 4.0)
		var y: float = 0.1335 + arch * sin(PI * k / 4.0 * 0.8) - 0.004 * pow(k / 4.0, 3.0) + float(face["warm"]) * (0.0042 * (1.0 - k / 4.0) - 0.0008)
		path.append(at + m._v(side * x, y, front(x, y) + 0.0012))
	m._lock(path, (0.0034 + 0.0031 * thick) * (1.0 - 0.32 * float(face["fem"])), on, color.darkened(0.1))
	m._lock([path[0] + m._v(0, -0.0015, 0), path[1] + m._v(0, 0.002, 0.0006), path[2] + m._v(0, 0.0015, 0)], (0.0022 + 0.0026 * thick) * (1.0 - 0.4 * float(face["fem"])), on, color.darkened(0.2))
	m._morph = Callable()


## Cejas: arriba, fruncidas (baja la punta de dentro) o de pena (sube).
func _brow_shift(p: Vector3) -> Dictionary:
	var x: float = (p.x - at.x) / m._unit
	var out: float = clampf((absf(x) - 0.014) / 0.04, 0.0, 1.0)
	return {&"brows_up": m._v(0, 0.0065, 0), &"brows_down": m._v(-signf(x) * 0.003, lerpf(-0.0075, 0.0015, out), 0.001),
		&"brows_sad": m._v(-signf(x) * 0.001, lerpf(0.0085, -0.004, out), 0)}


func _ear(side: float) -> void:
	m._as = Surface.Kind.SKIN
	var red: Color = skin.lerp(StylePalette.RUST, 0.1)
	m._loft([
		m._ring(at + m._v(side * 0.074, 0.074, 0.002), 0.004, 0.007, 0.007, on, red),
		m._ring(at + m._v(side * 0.081, 0.084, 0.0), 0.0065, 0.011, 0.011, on, red),
		m._ring(at + m._v(side * 0.083, 0.102, -0.004), 0.0065, 0.013, 0.016, on, skin.darkened(0.05)),
		m._ring(at + m._v(side * 0.086, 0.121, -0.008), 0.0065, 0.014, 0.018, on, skin),
		m._ring(at + m._v(side * 0.084, 0.136, -0.009), 0.003, 0.007, 0.009, on, skin),
	], 1.0, false, 8)
	m._box(at + m._v(side * 0.0885, 0.106, -0.001), Vector3(0.003, 0.02, 0.009), side * 0.25, on, skin.darkened(0.4))


## La boca: labio de arriba, la raya (oscura: al abrirse es el hueco) y labio de abajo, siguiendo la curva de la cara.
func _lips() -> void:
	m._as = Surface.Kind.SKIN
	var wide: float = 0.0245 - 0.0035 * float(face["fem"])
	var full_: float = face["lips"] * (1.0 + 0.3 * float(face["fem"]))
	var lip: Color = skin.darkened(0.1).lerp(StylePalette.RUST, 0.2 + 0.1 * float(face["fem"]))
	var rows: Array = [[0.0418 + 0.0072 * full_, -0.0012], [0.0418 + 0.0032 * full_, 0.0026], [0.0422, 0.0004], [0.0408, 0.0004], [0.0408 - 0.003 * full_, 0.0032], [0.0408 - 0.0088 * full_, -0.001]]
	var tones: Array = [lip.darkened(0.06), lip.darkened(0.14), skin.darkened(0.75), lip, lip.lightened(0.05)]
	m._morph = func(p: Vector3) -> Dictionary:
		var q: Vector3 = (p - at) / m._unit
		var side: float = clampf(q.x / wide, -1.0, 1.0)
		var shift: Dictionary = {&"smile": m._v(0.0028 * side, 0.0075 * side * side - 0.0012, -0.0012 * side * side)}
		if q.y < 0.0415:
			shift[&"open"] = m._v(0, -0.0125 * (1.0 - side * side), -0.0012)
		return shift
	const COLUMNS: int = 10
	var grid: Array = []
	for r in rows.size():
		var line := PackedVector3Array()
		for c in COLUMNS + 1:
			var x: float = lerpf(-wide, wide, float(c) / COLUMNS)
			var t: float = absf(x) / wide
			var full: float = 1.0 - pow(t, 2.4)
			var y: float = lerpf(0.0412, rows[r][0] - (0.0012 * exp(-pow(x / 0.004, 2.0)) if r == 0 else 0.0), full)
			y += float(face["warm"]) * (0.0042 * t * t - 0.0006)
			line.append(at + m._v(x, y, front(x, y) + 0.0022 + rows[r][1] * full - 0.0012 * t))
		grid.append(line)
	var inside: Vector3 = at + m._v(0, 0.042, 0.03)
	for r in rows.size() - 1:
		m._as = Surface.Kind.PLAIN if r == 2 else Surface.Kind.SKIN
		for c in COLUMNS:
			m._triangle([grid[r][c], grid[r][c + 1], grid[r + 1][c + 1]], [], [on, on, on], tones[r], inside)
			m._triangle([grid[r][c], grid[r + 1][c + 1], grid[r + 1][c]], [], [on, on, on], tones[r], inside)
	m._morph = Callable()


## Bigote en dos caídas y mechones en la barbilla: la barba no acaba en línea recta.
func _whiskers() -> void:
	m._as = Surface.Kind.HAIR
	var long: float = face["long"]
	for side: float in [-1.0, 1.0]:
		for k in 2:
			var up: float = 0.0035 * k
			m._lock([at + m._v(side * 0.0015, 0.0585 + up, front(0.0, 0.058) + 0.003), at + m._v(side * 0.014, 0.0555 + up, front(0.014, 0.056) + 0.0045), at + m._v(side * 0.027, 0.047 + up, front(0.027, 0.047) + 0.004),
				at + m._v(side * 0.0335, 0.029, front(0.0335, 0.03) + 0.004)], 0.0062 - 0.001 * k, on, (beard as Color).darkened(0.1 * (1 - k)))
	m._morph = func(_p: Vector3) -> Dictionary: return {&"open": m._v(0, -0.009, -0.002)}
	for k in 7:
		var x: float = lerpf(-0.04, 0.04, k / 6.0)
		var reach: float = 0.03 + long * (1.0 - absf(x) * 9.0) + 0.006 * sin(k * 5.0)
		var z: float = 0.088 - absf(x) * 0.62
		m._lock([at + m._v(x, 0.014, z), at + m._v(x * 0.95, -0.006, z + 0.002), at + m._v(x * 0.75, -0.004 - reach * 0.6, z - 0.003), at + m._v(x * 0.5, -0.004 - reach, z - 0.01)], 0.013, on, (beard as Color).darkened(0.1 * (k % 2)))
	m._morph = Callable()


# --- El pelo ----------------------------------------------------------------------------

## Un casquete que baja por la nuca y, encima, mechones sueltos desde el remolino. Con casco o gorro (`hat`), solo lo que asoma.
func _hair(color: Color) -> void:
	m._as = Surface.Kind.HAIR
	var hat: bool = m._look["hat"] or m._look["hood"] != null
	var thin: bool = face["thin"]
	var dark: Color = color.darkened(0.22)
	var strands: Callable = func(i: int) -> Color: return color if i % 2 == 0 else color.darkened(0.14)
	var cap: Array = [
		m._ring(at + m._v(0, 0.03, -0.052), 0.05, 0.01, 0.045, on, dark),
		m._ring(at + m._v(0, 0.075, -0.035), 0.078, 0.016, 0.076, on, strands, 0.002),
		m._ring(at + m._v(0, 0.128, -0.018), 0.084, 0.03, 0.094, on, strands, 0.002),
	]
	if hat:
		cap.append(m._ring(at + m._v(0, 0.15, -0.012), 0.084, 0.06, 0.098, on, strands, 0.002))
	elif not thin:
		cap.append_array([
			m._ring(at + m._v(0, 0.156, -0.004), 0.083, 0.082, 0.105, on, strands, 0.002),
			m._ring(at + m._v(0, 0.185, -0.004), 0.078, 0.098, 0.103, on, strands, 0.003),
			m._ring(at + m._v(0, 0.222, -0.008), 0.053, 0.066, 0.07, on, strands, 0.002),
			m._ring(at + m._v(0, 0.243, -0.012), 0.012, 0.016, 0.018, on, color),
		])
	else:
		cap.append(m._ring(at + m._v(0, 0.165, -0.024), 0.078, 0.02, 0.084, on, strands, 0.002))
	m._loft(cap, 0.95, false, 18)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(m._look["hair"]) ^ hash(m._look["style"]) ^ int(jaw * 1000.0)
	if not m._look["hood"]:
		# De atrás a las sienes, por capas: cada mechón, su largo y su tono.
		var count: int = 17
		for k in count:
			var reach: float = 1.72 if hat or thin else 2.45
			var angle: float = lerpf(-reach, reach, (k + rng.randf_range(-0.25, 0.25)) / (count - 1))  # 0 = la nuca.
			var s: float = sin(angle)
			var b: float = -cos(angle)
			var long: float = rng.randf_range(0.045, 0.08) + 0.035 * smoothstep(1.4, 0.4, absf(angle))
			var root: float = (0.15 if hat else 0.166) if hat or thin else rng.randf_range(0.215, 0.236)
			var path: Array = []
			for t: float in [0.0, 0.3, 0.62, 1.0]:
				var y: float = lerpf(root, maxf(0.128 - long, 0.03) if absf(angle) < 1.7 else 0.12 - long * 0.25, t)
				var swell: float = [0.62, 0.98, 1.05, 0.95][int(t * 3.4)] if not (hat or thin) else [0.78, 1.0, 1.03, 0.98][int(t * 3.4)]
				var wide: float = 0.088 * swell * (0.86 if y < 0.07 else 1.0)
				var deep: float = (0.104 if b < 0.0 else 0.1) * swell * (0.8 if y < 0.07 else 1.0)
				path.append(at + m._v(s * wide, y, b * deep - 0.006 - (0.016 if y < 0.1 and b < 0.0 else 0.0)))
			m._lock(path, rng.randf_range(0.015, 0.021) * (0.75 if hat else 1.0), on, color.darkened(rng.randf_range(0.0, 0.2)))
	# Flequillo, o abierto por el centro y echado a los lados.
	if not hat and not thin and m._look["fringe"]:
		var part: float = -0.02
		for x: float in [-0.068, -0.052, -0.034, 0.002, 0.018, 0.036, 0.056, 0.07]:
			var fall: float = 0.022 + 0.32 * absf(x - part) + rng.randf_range(-0.004, 0.007)
			var side: float = clampf(absf(x) / 0.079, 0.0, 0.92)
			var brow_z: float = 0.106 * sqrt(1.0 - side * side)
			m._lock([at + m._v(lerpf(part, x, 0.5), 0.232, 0.045), at + m._v(lerpf(part, x, 0.85), 0.214, 0.082 - absf(x) * 0.3), at + m._v(x * 1.04, 0.19, brow_z + 0.004), at + m._v(x * 1.14, 0.186 - fall, brow_z + 0.002)], 0.0145, on, color.darkened(rng.randf_range(0.0, 0.16)))
	elif not hat and not thin:
		for side: float in [-1.0, 1.0]:
			for k in 3:
				var back: float = 0.018 * k
				m._lock([at + m._v(side * 0.004, 0.231, 0.05 - back), at + m._v(side * (0.036 + 0.004 * k), 0.212, 0.082 - back), at + m._v(side * 0.071, 0.17, 0.066 - back), at + m._v(side * 0.085, 0.118, 0.034 - back * 0.7), at + m._v(side * 0.082, 0.08, 0.018 - back)], 0.018 - 0.002 * k, on, color.darkened(0.07 * k))
	if face["fem"] > 0.65 and m._look["style"] != &"short" and not m._look["hood"]:  # Mechones largos que enmarcan la cara.
		for side: float in [-1.0, 1.0]:
			for k in 3:
				var back: float = 0.02 * k
				m._lock([at + m._v(side * 0.078, 0.165 if hat else 0.195, 0.042 - back), at + m._v(side * (0.088 + 0.002 * k), 0.12, 0.036 - back), at + m._v(side * (0.085 + 0.003 * k), 0.06, 0.03 - back), at + m._v(side * (0.07 + 0.006 * k), 0.012 - 0.018 * k, 0.034 - back * 1.3)], 0.0135, on, color.darkened(0.08 * k))
	for side: float in [-1.0, 1.0]:  # Las patillas.
		m._lock([at + m._v(side * 0.078, 0.158, 0.034), at + m._v(side * 0.082, 0.125, 0.03), at + m._v(side * 0.078, 0.082, 0.032)], 0.0105, on, dark)
	match m._look["style"]:
		&"tied":
			for k in 3:
				var x: float = 0.007 * (k - 1)
				m._lock([at + m._v(x, 0.165, -0.095), at + m._v(x * 1.6, 0.171 - 0.004 * k, -0.128), at + m._v(x * 2.2 + 0.004, 0.11, -0.15 + 0.004 * k), at + m._v(x * 2.4, 0.045, -0.142), at + m._v(x * 1.8 + 0.004, -0.012 - 0.012 * k, -0.12)], 0.018, on, color.darkened(0.08 * k))
			m._as = Surface.Kind.PLAIN
			m._loft([m._ring(at + m._v(0, 0.158, -0.112), 0.021, 0.019, 0.019, on, StylePalette.STEEL), m._ring(at + m._v(0, 0.176, -0.112), 0.021, 0.019, 0.019, on, StylePalette.STEEL)], 1.0, false, 8)
		&"bun":
			m._loft([m._ring(at + m._v(0, 0.148, -0.118), 0.014, 0.014, 0.014, on, dark), m._ring(at + m._v(0, 0.166, -0.122), 0.036, 0.03, 0.034, on, strands, 0.003), m._ring(at + m._v(0, 0.192, -0.12), 0.037, 0.03, 0.035, on, strands, 0.003),
				m._ring(at + m._v(0, 0.212, -0.114), 0.018, 0.016, 0.018, on, color)], 1.0, false, 10)
		&"braid_back":  # Una trenza por la espalda, con su cinta.
			var rings: Array = []
			for k in 11:
				var fat: float = (0.02 if k % 2 == 0 else 0.014) * (1.0 - 0.03 * k)
				rings.append(m._ring(at + m._v(0.004 * sin(k * 1.6), 0.11 - 0.024 * k, -0.112 - 0.012 * sin(k * 0.3)), fat, fat * 0.8, fat * 0.8, on, color if k % 4 < 2 else dark))
			m._loft(rings, 1.0, false, 6)
			m._lock([at + m._v(0, -0.13, -0.115), at + m._v(0, -0.15, -0.113), at + m._v(0.003, -0.185, -0.11)], 0.012, on, StylePalette.EARTH)
		&"braid":
			m._braid(at, on, color)
	m._as = -1
