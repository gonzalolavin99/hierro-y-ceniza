class_name Relief
extends RefCounted
## El relieve de un nivel (docs/21). Los niveles se piensan sobre un plano (recto y a la altura de siempre) y el Relieve lo
## convierte en montaña: sube y baja el suelo y curva el camino. `place` lleva un punto del plano al mundo y `plan` lo
## trae de vuelta. Todo pasa por aquí (piezas, colisión, enemigos, fogatas), así que nada queda enterrado ni en el aire.

## El del nivel cargado, para quien solo sabe dónde está algo sobre el plano (null: llano).
static var current: Relief

## Alturas del camino: [z, metros]. Entre una y otra, una cuesta suave; dos iguales seguidas = llano.
var climbs: Array = []
## Curvas del camino: [z, metros hacia el este].
var bends: Array = []
## Cuánto ondula el suelo: [z, metros].
var rough: Array = []
## Ladera de lado a lado: [z, metros que sube por cada metro hacia el oeste], entre las x de `tilt_span`.
var tilts: Array = []
var tilt_span := Vector2(-40.0, 30.0)
## Rellanos llanos (casas, fogatas, pozos): [centro x, centro z, radio].
var pads: Array = []

const PAD_EDGE: float = 4.5
const NUDGE: float = 0.2

var _noise := FastNoiseLite.new()
var _pad_heights := PackedFloat32Array()


func _init(noise_seed: int = 7) -> void:
	_noise.seed = noise_seed
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.frequency = 1.0 / 34.0
	_noise.fractal_type = FastNoiseLite.FRACTAL_NONE


## El valor de una lista [z, valor] en `z`: suave entre dos marcas, quieto más allá de la primera y la última.
static func along(keys: Array, z: float) -> float:
	if keys.is_empty():
		return 0.0
	if z >= keys[0][0]:
		return keys[0][1]
	for i in range(1, keys.size()):
		if z >= keys[i][0]:
			return lerpf(keys[i][1], keys[i - 1][1], smoothstep(keys[i][0], keys[i - 1][0], z))
	return keys[-1][1]


func bend(z: float) -> float:
	return along(bends, z)


func lift(x: float, z: float) -> float:
	var height: float = _open_lift(x, z)
	if _pad_heights.size() != pads.size():
		_pad_heights.clear()
		for pad: Array in pads:
			_pad_heights.append(_open_lift(pad[0], pad[1]))
	for i in pads.size():
		var pad: Array = pads[i]
		var reach: float = float(pad[2]) + PAD_EDGE
		var dx: float = x - float(pad[0])
		var dz: float = z - float(pad[1])
		if absf(dx) < reach and absf(dz) < reach:
			height = lerpf(_pad_heights[i], height, smoothstep(pad[2], reach, sqrt(dx * dx + dz * dz)))
	return height


func _open_lift(x: float, z: float) -> float:
	var height: float = along(climbs, z)
	var wave: float = along(rough, z)
	if wave > 0.0:
		height += _noise.get_noise_2d(x, z) * wave
	var tilt: float = along(tilts, z)
	if tilt != 0.0:
		height -= clampf(x, tilt_span.x, tilt_span.y) * tilt
	return height


func place(at: Vector3) -> Vector3:
	return Vector3(at.x + bend(at.z), at.y + lift(at.x, at.z), at.z)


func plan(at: Vector3) -> Vector3:
	var x: float = at.x - bend(at.z)
	return Vector3(x, at.y - lift(x, at.z), at.z)


## Hacia dónde gira el camino en `z` (radianes).
func yaw(z: float) -> float:
	return atan((bend(z + NUDGE) - bend(z - NUDGE)) / (2.0 * NUDGE))


## Cómo se estira el plano alrededor de un punto. Donde el suelo es llano y recto, la identidad exacta.
func skew(at: Vector3) -> Basis:
	var sideways: float = (bend(at.z + NUDGE) - bend(at.z - NUDGE)) / (2.0 * NUDGE)
	var by_x: float = (lift(at.x + NUDGE, at.z) - lift(at.x - NUDGE, at.z)) / (2.0 * NUDGE)
	var by_z: float = (lift(at.x, at.z + NUDGE) - lift(at.x, at.z - NUDGE)) / (2.0 * NUDGE)
	if absf(sideways) < 0.002 and absf(by_x) < 0.002 and absf(by_z) < 0.002:
		return Basis()
	return Basis(Vector3(1.0, by_x, 0.0), Vector3.UP, Vector3(sideways, by_z, 1.0))


## Una pieza pequeña, ya en su sitio y con la inclinación del suelo.
func warp(where: Transform3D) -> Transform3D:
	return Transform3D(skew(where.origin) * where.basis, place(where.origin))


## ¿Es llano todo lo que ocupa esta caja?
func is_flat(at: Vector3, size: Vector3, basis: Basis) -> bool:
	var height: float = lift(at.x, at.z)
	var side: float = bend(at.z)
	for x: float in [-0.5, 0.0, 0.5]:
		for z: float in [-0.5, 0.0, 0.5]:
			var corner: Vector3 = at + basis * Vector3(x * size.x, 0.0, z * size.z)
			if absf(lift(corner.x, corner.z) - height) > 0.004 or absf(bend(corner.z) - side) > 0.004:
				return false
	return true


## El relieve de cada nivel, por su nombre (null: el nivel es llano).
static func of(level: StringName) -> Relief:
	match level:
		&"iron_pass":
			return load("res://scenes/levels/iron_pass_layout.gd").make_relief()  # `load`: el nivel ya depende de este.
		&"high_mountain":
			return load("res://scenes/levels/high_mountain_layout.gd").make_relief()
		&"river_city":
			return load("res://scenes/levels/river_city_layout.gd").make_relief()
		&"frontier":
			return load("res://scenes/levels/frontier_layout.gd").make_relief()
	return null


## Un punto del plano de otro nivel, ya en su mundo (para saber dónde se llega al viajar).
static func arrival(level: StringName, at: Vector3) -> Vector3:
	var there: Relief = of(level)
	return there.place(at) if there else at


## Un punto del plano del nivel cargado, en el mundo (con su cuesta y su curva), y al revés.
static func to_world(at: Vector3) -> Vector3:
	return current.place(at) if current else at


static func to_plan(at: Vector3) -> Vector3:
	return current.plan(at) if current else at
