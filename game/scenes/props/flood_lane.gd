class_name FloodLane
extends Node3D
## Un carril del Patio de la Máquina por donde puede correr el agua (docs/19 §6). Su rueda abre la compuerta un rato: el
## agua pasa a ras de las losas, a Kael no le hace nada, y la máquina, si embiste por encima, resbala. El nodo va en el
## centro del carril, que cruza el patio de lado a lado (X).

const LENGTH: float = 39.0
const WIDTH: float = 4.6
const FLOW_TIME: float = 9.0
const GROW: float = 0.9
## Desde que se corta hasta que se puede volver a abrir.
const REFILL: float = 5.0

## De qué lado viene el agua (y dónde está la rueda): −1 oeste, 1 este.
var side: float = -1.0
var mark: Color = StylePalette.BONE
var _left: float = 0.0
var _wait: float = 0.0
var _grown: float = 0.0
var _water: MeshInstance3D


func _ready() -> void:
	add_to_group("flood_lanes")
	_build()


func open() -> void:
	_left = FLOW_TIME


func is_open() -> bool:
	return _left > 0.0


func can_open() -> bool:
	return _left <= 0.0 and _wait <= 0.0


func dry() -> void:
	_left = 0.0
	_wait = 0.0
	_grown = 0.0


func is_wet(at: Vector3) -> bool:
	var local: Vector3 = to_local(at)
	return _grown > 0.0 and absf(local.z) < WIDTH * 0.5 and (local.x * side) > LENGTH * (0.5 - _grown)


func _physics_process(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			_wait = REFILL
	else:
		_wait = maxf(_wait - delta, 0.0)
	_grown = move_toward(_grown, 1.0 if is_open() else 0.0, delta / GROW)
	_water.visible = _grown > 0.0
	_water.scale.x = maxf(_grown, 0.01)
	_water.position.x = side * LENGTH * 0.5 * (1.0 - _grown)


func _build() -> void:
	var stones: Array = []
	for edge: float in [-1.0, 1.0]:
		stones.append(Canal._piece(Vector3(0.0, 0.01, edge * WIDTH * 0.5), Vector3(LENGTH, 0.06, 0.22), StylePalette.SLATE_DARK))
	stones.append(Canal._piece(Vector3(side * LENGTH * 0.5, 0.55, 0.0), Vector3(0.3, 1.1, WIDTH * 0.7), mark))
	var view := MeshInstance3D.new()
	view.mesh = BlockBatch.merge(stones)
	add_child(view)
	_water = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(LENGTH, WIDTH - 0.2)
	_water.mesh = plane
	var paint := ShaderMaterial.new()
	paint.shader = load("res://scenes/props/canal_water.gdshader")
	paint.set_shader_parameter("world", load("res://assets/textures/surface_world.png"))
	paint.set_shader_parameter("water", Canal.CLEAN.darkened(0.45))
	paint.set_shader_parameter("flow", -side * 4.5)
	_water.material_override = paint
	_water.position.y = 0.035
	_water.visible = false
	add_child(_water)
	var wheel := FloodWheel.new()
	wheel.lane = self
	wheel.position = Vector3(side * (LENGTH * 0.5 - 1.2), 0.0, WIDTH * 0.5 + 1.2)
	wheel.rotation.y = PI * 0.5 * -side
	add_child(wheel)
