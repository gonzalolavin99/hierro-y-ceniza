class_name Campfire
extends Node3D
## Campamento: fogata con tienda. Junto a ella Kael puede descansar (Y / E): recupera vida, vendajes y
## herramientas, los enemigos vuelven a su puesto y este pasa a ser su punto de reaparición.
## No se puede descansar con enemigos alerta cerca. Todo se construye en código (piezas sencillas).

## Distancia a la fogata para poder descansar.
const REST_RANGE: float = 2.6
## Distancia a la que aparece el aviso.
const PROMPT_RANGE: float = 3.4
## Un enemigo que te tiene en la mira a esta distancia o menos impide descansar.
const THREAT_RANGE: float = 20.0
## Dónde se sienta Kael (respecto a la fogata).
const REST_OFFSET: Vector3 = Vector3(1.5, 0.0, 0.0)

## Lo que recuerda el anciano la primera vez que se descansa aquí (evento del narrador). Vacío = nada.
@export var memory: StringName = &""
@export var camp_name: String = "Campamento"

const FLAME: Shader = preload("res://scenes/props/flame.gdshader")

static var _tent_mesh: ArrayMesh
var _pieces: Array = []
var _light: OmniLight3D
var _flames: Array[MeshInstance3D] = []
var _prompt: Label3D
var _crackle: AudioStreamPlayer3D
var _time: float = 0.0


func _ready() -> void:
	add_to_group("campfires")
	_build_fire()
	_build_tent()
	var still := MeshInstance3D.new()  # Piedras, leños, tienda y petate: una sola malla.
	still.name = "Camp"
	still.mesh = BlockBatch.merge(_pieces)
	add_child(still)
	_pieces.clear()
	_build_prompt()
	_build_sound()


func _process(delta: float) -> void:
	_time += delta
	# Llama viva: la luz y las lenguas de fuego titilan sin ritmo fijo.
	var flicker: float = 0.75 + 0.15 * sin(_time * 11.0) + 0.1 * sin(_time * 23.7 + 1.3)
	_light.light_energy = 2.2 * flicker
	for i in _flames.size():
		var f: MeshInstance3D = _flames[i]
		var s: float = 1.0 + 0.18 * sin(_time * (9.0 + i * 3.1) + i * 2.0)
		f.scale = Vector3(1.0, s, 1.0)
	_update_prompt()


# --- Lógica --------------------------------------------------------------------------

func rest_position() -> Vector3:
	return global_position + global_basis * REST_OFFSET


## Ángulo (grados) para que Kael mire a la fogata desde su sitio.
func rest_facing_degrees() -> float:
	var to_fire: Vector3 = global_position - rest_position()
	return rad_to_deg(atan2(-to_fire.x, -to_fire.z))


func in_range(player: Player, distance: float = REST_RANGE) -> bool:
	var d: Vector3 = player.global_position - global_position
	return Vector2(d.x, d.z).length() <= distance and absf(d.y) < 1.5


func threatened() -> bool:
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if enemy and enemy.has_target() \
				and enemy.global_position.distance_to(global_position) <= THREAT_RANGE:
			return true
	return false


func can_rest(player: Player) -> bool:
	return in_range(player) and not threatened() and not player.is_dead()


## Mitad del descanso (pantalla en negro): repone a Kael, reinicia el mundo y fija la reaparición aquí.
func rest(player: Player) -> void:
	player.restore()
	player.set_spawn(rest_position(), rest_facing_degrees())
	Camps.reset_world()
	Sfx.play(&"ignite", global_position)
	# La primera vez, lo que el anciano recuerda de esa noche; las siguientes, Kael habla con Frank.
	if not Story.narrate(&"story_camp_first") and (memory == &"" or not Story.narrate(memory)):
		CampTalk.begin(player)
	SaveGame.save(player)


# --- Aviso ---------------------------------------------------------------------------

func _update_prompt() -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	var near: bool = player != null and in_range(player, PROMPT_RANGE) and not player.is_dead() \
			and player.state_machine.current.name != &"Rest"
	_prompt.visible = near and get_tree().get_first_node_in_group("cutscene") == null
	if near:
		_prompt.text = "Hay enemigos cerca" if threatened() else InputSetup.label(&"interact") + "  Descansar"
		_prompt.modulate = Color(1.0, 0.55, 0.45) if threatened() else Color(1.0, 0.92, 0.75)


func prompt_visible() -> bool:
	return _prompt.visible


func prompt_text() -> String:
	return _prompt.text


# --- Construcción --------------------------------------------------------------------

func _build_fire() -> void:
	for i in 9:
		var a: float = TAU * i / 9.0
		var wide: float = 0.32 + 0.07 * sin(i * 2.3)
		_pieces.append([RockMesh.pick(RockMesh.Kind.BOULDER, i * 7 + 3), Transform3D(Basis(Vector3.UP, i * 1.7) * Basis.from_scale(Vector3(wide, wide * 0.72, wide * 0.85)), Vector3(cos(a) * 0.55, 0.08, sin(a) * 0.55)), Color(0.36, 0.34, 0.32).darkened(0.12 * (i % 3)), Surface.Kind.STONE])
	for i in 5:  # Leños cruzados, apoyados unos en otros.
		var turn := Basis(Vector3.UP, TAU * i / 5.0 + 0.4)
		_stick(turn * Vector3(0.0, 0.05, 0.42), turn * Vector3(0.05, 0.42, -0.1), 0.065 - 0.006 * (i % 3), Color(0.24, 0.15, 0.09).darkened(0.25 * (i % 2)))
	var ember_mat := StandardMaterial3D.new()
	ember_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ember_mat.albedo_color = Color(1.0, 0.35, 0.08)
	var embers := MeshInstance3D.new()
	var bed := CylinderMesh.new()
	bed.top_radius = 0.38
	bed.bottom_radius = 0.42
	bed.height = 0.05
	embers.mesh = bed
	embers.material_override = ember_mat
	embers.position.y = 0.03
	add_child(embers)
	_flames = flames(self, Vector3.ZERO, 1.0)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.62, 0.3)
	_light.omni_range = 8.0
	_light.position.y = 0.9
	_light.shadow_enabled = false
	add_child(_light)
	# No se puede atravesar la fogata.
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.65
	cyl.height = 0.6
	shape.shape = cyl
	shape.position.y = 0.3
	body.add_child(shape)
	add_child(body)


func _build_tent() -> void:
	# Tienda de lona a un lado, detrás de la fogata (respecto al sitio de descanso).
	var tent := Node3D.new()
	tent.position = Vector3(-2.2, 0.0, -0.6)
	tent.rotation.y = deg_to_rad(80.0)
	add_child(tent)
	var at := tent.transform
	_pieces.append([_canvas(), at, Color(0.52, 0.46, 0.36), Surface.Kind.CLOTH])
	var wood := Color(0.3, 0.2, 0.12)
	for z: float in [-1.22, 1.22]:
		for side: float in [-1.0, 1.0]:
			_stick(at * Vector3(side * 1.0, 0.0, z), at * Vector3(side * -0.14, 1.8, z), 0.032, wood)
	_stick(at * Vector3(0.0, 1.6, -1.45), at * Vector3(0.0, 1.6, 1.45), 0.03, wood.darkened(0.15))
	for side: float in [-1.0, 1.0]:  # Los vientos y sus estacas.
		for z: float in [-1.15, 0.0, 1.15]:
			_stick(at * Vector3(side * 0.72, 0.66, z), at * Vector3(side * 1.72, 0.02, z * 1.12), 0.008, Color(0.5, 0.42, 0.28))
			_stick(at * Vector3(side * 1.78, 0.17, z * 1.13), at * Vector3(side * 1.66, -0.06, z * 1.12), 0.022, wood)
	var mat := BoxMesh.new()  # Dentro, una estera y la manta.
	mat.size = Vector3(1.25, 0.06, 2.1)
	_pieces.append([mat, at * Transform3D(Basis(), Vector3(0.0, 0.03, -0.05)), StylePalette.STRAW.darkened(0.35), Surface.Kind.EARTH])
	var blanket := BoxMesh.new()
	blanket.size = Vector3(0.8, 0.1, 1.3)
	_pieces.append([blanket, at * Transform3D(Basis(Vector3.UP, 0.12), Vector3(-0.1, 0.1, -0.3)), Color(0.36, 0.24, 0.2), Surface.Kind.CLOTH])
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.8, 1.4, 2.4)
	shape.shape = box
	shape.position.y = 0.7
	body.add_child(shape)
	tent.add_child(body)
	# Petate (manta enrollada) junto al sitio de descanso.
	var roll := CapsuleMesh.new()
	roll.radius = 0.13
	roll.height = 0.9
	roll.radial_segments = 12
	roll.rings = 3
	var lying := Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(30.0), deg_to_rad(90.0))), Vector3(-1.0, 0.13, 1.1))
	_pieces.append([roll, lying, Color(0.42, 0.24, 0.18), Surface.Kind.CLOTH])
	for side: float in [-0.24, 0.24]:  # Sus dos correas.
		var strap := CylinderMesh.new()
		strap.top_radius = 0.137
		strap.bottom_radius = 0.137
		strap.height = 0.045
		strap.radial_segments = 12
		strap.rings = 1
		_pieces.append([strap, lying * Transform3D(Basis(), Vector3(0.0, side, 0.0)), StylePalette.LEATHER, Surface.Kind.LEATHER])


## Un palo de `from` a `to`.
func _stick(from: Vector3, to: Vector3, radius: float, color: Color) -> void:
	var up: Vector3 = (to - from).normalized()
	var side: Vector3 = (Vector3.RIGHT if absf(up.x) < 0.8 else Vector3.FORWARD).cross(up).normalized()
	var pole := CylinderMesh.new()
	pole.top_radius = radius * 0.85
	pole.bottom_radius = radius
	pole.height = from.distance_to(to)
	pole.radial_segments = 7
	pole.rings = 1
	_pieces.append([pole, Transform3D(Basis(side, up, side.cross(up)), (from + to) * 0.5), color, Surface.Kind.WOOD_UP])


## La lona: cae del caballete con algo de panza, se comba entre viento y viento, y por delante (+Z) deja la entrada abierta con
## una hoja recogida a cada lado. Va por las dos caras; por dentro, a oscuras.
static func _canvas() -> ArrayMesh:
	if _tent_mesh:
		return _tent_mesh
	const LONG: int = 12
	const HIGH: int = 7
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sheet := func(side: float, along: float, down: float) -> Vector3:
		var swell: float = absf(sin(along * PI * 2.0))
		var x: float = side * (lerpf(0.03, 1.2, down) - sin(down * PI) * (0.1 + 0.05 * swell))
		var y: float = lerpf(1.66 - 0.07 * sin(along * PI), 0.0, down) + 0.07 * swell * down * down
		return Vector3(x, y, lerpf(-1.3, 1.3, along) + 0.03 * sin(down * 8.0 + along * 5.0))
	var both := func(a: Vector3, b: Vector3, c: Vector3) -> void:
		var out: Vector3 = (c - a).cross(b - a).normalized()
		if out.dot(Vector3((a.x + b.x + c.x), 0.5, (a.z + b.z + c.z) * 0.4)) < 0.0:
			var swap: Vector3 = b
			b = c
			c = swap
			out = -out
		for face: Array in [[a, b, c, out, 1.0], [a, c, b, -out, 0.42]]:
			for k in 3:
				var v: Vector3 = face[k]
				var fold: float = 0.9 + 0.1 * sin(v.z * 9.0 + v.y * 4.0)
				tool.set_normal(face[3])
				tool.set_color(Color.WHITE * (float(face[4]) * fold * lerpf(0.78, 1.0, clampf(v.y * 2.5, 0.0, 1.0))))
				tool.add_vertex(v)
	for side: float in [-1.0, 1.0]:
		for i in LONG:
			for j in HIGH:
				var p: Vector3 = sheet.call(side, float(i) / LONG, float(j) / HIGH)
				var q: Vector3 = sheet.call(side, float(i + 1) / LONG, float(j) / HIGH)
				var r: Vector3 = sheet.call(side, float(i) / LONG, float(j + 1) / HIGH)
				var s: Vector3 = sheet.call(side, float(i + 1) / LONG, float(j + 1) / HIGH)
				both.call(p, q, r)
				both.call(q, s, r)
		for j in HIGH:
			var a: float = float(j) / HIGH
			var b: float = float(j + 1) / HIGH
			for end: float in [0.0, 1.0]:  # El fondo, entero; delante, la hoja recogida.
				var out_a: Vector3 = sheet.call(side, end, a)
				var out_b: Vector3 = sheet.call(side, end, b)
				var keep := Vector2(0.0, 0.0) if end == 0.0 else Vector2(0.3 + 0.55 * a, 0.3 + 0.55 * b)
				var in_a := Vector3(out_a.x * keep.x, out_a.y, out_a.z + end * 0.1 * sin(a * 9.0))
				var in_b := Vector3(out_b.x * keep.y, out_b.y, out_b.z + end * 0.1 * sin(b * 9.0))
				both.call(out_a, in_a, out_b)
				both.call(in_a, in_b, out_b)
	tool.index()
	_tent_mesh = tool.commit()
	return _tent_mesh


func _build_prompt() -> void:
	_prompt = Label3D.new()
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.no_depth_test = true
	_prompt.fixed_size = true
	_prompt.pixel_size = 0.0012
	_prompt.font_size = 28
	_prompt.outline_size = 8
	_prompt.position = Vector3(0.0, 1.5, 0.0)
	_prompt.visible = false
	add_child(_prompt)


func _build_sound() -> void:
	var path: String = "res://assets/audio/sfx/fire_1.wav"
	if not ResourceLoader.exists(path):
		return
	var stream := (load(path) as AudioStreamWAV).duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	_crackle = AudioStreamPlayer3D.new()
	_crackle.bus = AudioMix.SFX
	_crackle.stream = stream
	_crackle.volume_db = -8.0
	_crackle.unit_size = 3.0
	_crackle.max_distance = 22.0
	_crackle.position.y = 0.4
	_crackle.autoplay = true
	add_child(_crackle)


## La llama de una vela, con su punta: `at` es la mecha.
static func candle_flame(parent: Node3D, at: Vector3, tall: float = 0.1) -> MeshInstance3D:
	var flame := MeshInstance3D.new()
	var sheet := QuadMesh.new()
	sheet.size = Vector2(tall * 0.62, tall)
	flame.mesh = sheet
	var mat := ShaderMaterial.new()
	mat.shader = FLAME
	mat.set_shader_parameter("seed", fposmod(at.x * 3.7 + at.z * 5.3, 9.0))
	mat.set_shader_parameter("speed", 0.55)
	mat.set_shader_parameter("calm", 0.25)
	flame.material_override = mat
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flame.position = at + Vector3.UP * tall * 0.42
	parent.add_child(flame)
	return flame


## Tres lenguas de fuego sobre `at` (también las usan las cinemáticas).
static func flames(parent: Node3D, at: Vector3, size: float) -> Array[MeshInstance3D]:
	var made: Array[MeshInstance3D] = []
	for i in 3:
		var flame := MeshInstance3D.new()
		var sheet := QuadMesh.new()
		sheet.size = Vector2(0.78 - i * 0.16, 0.95 - i * 0.2) * size
		flame.mesh = sheet
		var mat := ShaderMaterial.new()
		mat.shader = FLAME
		mat.set_shader_parameter("seed", i + 1.0)
		mat.set_shader_parameter("speed", 1.5 + i * 0.35)
		flame.material_override = mat
		flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flame.position = at + Vector3(0.09 * (i - 1), 0.06 + sheet.size.y * 0.5 / size, 0.07 * (1 - i)) * size
		parent.add_child(flame)
		made.append(flame)
	return made
