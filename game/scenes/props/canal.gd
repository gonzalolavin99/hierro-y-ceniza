class_name Canal
extends Node3D
## Un canal que cruza el camino (docs/19 §3). Lleno corta el paso; vacío se camina por el fondo. El nivel lo cambian sus
## ruedas (SluiceWheel, una en cada orilla) y se queda así al descansar y en la partida guardada. El agua no hace daño:
## a quien le cubre se lo lleva la corriente (estado Swept) hasta la escalera, y lo deja en la orilla de la que venía.
## El nodo va en el centro del cruce, a la altura de la orilla. El camino cruza por Z; la corriente va hacia +X.

## Desde aquí (m de agua sobre los pies) se lleva a cualquiera; los enemigos no se meten por su cuenta si cubre más de WADE.
const CARRY_DEPTH: float = 0.9
const WADE: float = 0.45
## Lo que tarda en llenarse o vaciarse (s) y lo que queda entre el agua y la orilla cuando está lleno (m).
const FILL_TIME: float = 2.2
const FREEBOARD: float = 0.35
const LADDER_X: float = 8.0
const CLEAN := Color("35525a")
const MUDDY := Color("5e4a35")

static var all: Array[Canal] = []

@export var canal_id: StringName = &"canal"
@export var starts_full: bool = true
@export var wide: float = 11.0
@export var deep: float = 2.4
## Hasta dónde llega a cada lado del camino (x de cada extremo).
@export var ends: Vector2 = Vector2(-12.0, 12.0)
## El color de sus ruedas y sus postes: así se sabe qué rueda mueve qué canal.
@export var mark: Color = StylePalette.BONE

## Altura del agua: 0 vacío, 1 lleno.
var level: float = 0.0
var _surface: MeshInstance3D
var _sound: AudioStreamPlayer3D
var _side: float = -1.0
var _tween: Tween


func _ready() -> void:
	add_to_group("canals")
	_build()
	Story.changed.connect(_sync)
	_sync()


func _enter_tree() -> void:
	all.append(self)


func _exit_tree() -> void:
	all.erase(self)


## ¿Cubre a quien pise aquí? (Para que los enemigos no se metan solos.)
static func covers(feet: Vector3) -> bool:
	return all.any(func(canal: Canal) -> bool: return canal.depth_at(feet) > WADE)


## ¿Es el fondo de un canal? Aunque lo vacíen, quedan charcos.
static func is_bed(feet: Vector3) -> bool:
	return all.any(func(canal: Canal) -> bool:
		var local: Vector3 = canal.to_local(feet)
		return absf(local.z) < canal.wide * 0.5 and local.x > canal.ends.x and local.x < canal.ends.y and local.y < 0.5 - canal.deep and local.y > -canal.deep - 1.0)


func is_full() -> bool:
	return starts_full != Story.heard(StoryMarks.sluice(canal_id))


func is_moving() -> bool:
	return _tween != null and _tween.is_running()


## Agua por encima de un punto (m); 0 si está fuera del canal o en seco.
func depth_at(point: Vector3) -> float:
	if level <= 0.0:
		return 0.0
	var local: Vector3 = to_local(point)
	if absf(local.z) > wide * 0.5 or local.x < ends.x or local.x > ends.y or local.y < -deep - 1.0:
		return 0.0
	return maxf(_water_y() - local.y, 0.0)


## Lo que hace una rueda: si está lleno, lo vacía; si no, lo llena.
func turn() -> void:
	var flag: StringName = StoryMarks.sluice(canal_id)
	if Story.heard(flag):
		Story.unmark(flag)
	else:
		Story.mark_heard(flag)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_level, level, 1.0 if is_full() else 0.0, FILL_TIME)


## Por dónde se lleva el agua a `body`: corriente abajo, a la escalera, arriba y a la orilla.
func way_out(body: Node3D) -> PackedVector3Array:
	var local: Vector3 = to_local(body.global_position)
	var side: float = _side if body is Player else (1.0 if local.z > 0.0 else -1.0)
	var float_y: float = minf(_water_y() - 1.0, -1.0)
	# Los enemigos, un poco más abajo: si no, estorban a Kael al salir.
	var x: float = clampf(maxf(LADDER_X + (0.0 if body is Player else 2.5), local.x + 1.5), ends.x + 1.2, ends.y - 1.2)
	var lane: float = side * (wide * 0.5 - 0.6)
	return PackedVector3Array([
		to_global(Vector3(minf(local.x + 3.0, x), float_y, local.z)), to_global(Vector3(x, float_y, lane)),
		to_global(Vector3(x, 0.25, lane)), to_global(Vector3(x, 0.1, side * (wide * 0.5 + 0.9)))])


func _physics_process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if player:
		var local: Vector3 = to_local(player.global_position)
		if absf(local.z) > wide * 0.5:  # La orilla de la que viene, aunque salte hasta la mitad.
			_side = signf(local.z)
		if level > 0.0 and player.is_inside_tree() and depth_at(player.global_position) > CARRY_DEPTH \
				and player.state_machine.current.name not in [&"Swept", &"Dead", &"Scripted", &"Rest", &"Deathblow"]:
			player.state_machine.transition_to(&"Swept", {"path": way_out(player)})
	if level <= 0.0:
		return
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if enemy == null or depth_at(enemy.global_position) <= CARRY_DEPTH:
			continue
		if enemy.state_name() in [&"Swept", &"Dead", &"Scripted", &"Surrender"]:
			continue
		if enemy.asleep:  # Lejos y dormido: ya estaba en la orilla.
			enemy.global_position = way_out(enemy)[3]
			continue
		Squad.end_turn(enemy)
		enemy.state_machine.transition_to(&"Swept", {"path": way_out(enemy)})


func _water_y() -> float:
	return lerpf(-deep, -FREEBOARD, level)


func _sync() -> void:
	if _tween:
		_tween.kill()
	_set_level(1.0 if is_full() else 0.0)
	(_surface.material_override as ShaderMaterial).set_shader_parameter("water", MUDDY if Story.heard(StoryMarks.BOSS_ORME) else CLEAN)


func _set_level(value: float) -> void:
	level = value
	_surface.visible = level > 0.02
	_surface.position.y = _water_y()
	_sound.volume_db = lerpf(-30.0, -10.0, level)
	if _sound.playing != (level > 0.02):
		_sound.playing = level > 0.02


func _build() -> void:
	var middle: float = (ends.x + ends.y) * 0.5
	var plane := PlaneMesh.new()
	plane.size = Vector2(ends.y - ends.x, wide)
	var material := ShaderMaterial.new()
	material.shader = load("res://scenes/props/canal_water.gdshader")
	material.set_shader_parameter("world", load("res://assets/textures/surface_world.png"))
	_surface = MeshInstance3D.new()
	_surface.name = "Water"
	_surface.mesh = plane
	_surface.position.x = middle
	_surface.material_override = material
	_surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_surface)
	_sound = AudioStreamPlayer3D.new()
	_sound.stream = Ambience._loop(Ambience.DIR + "river_loop.wav")
	_sound.bus = AudioMix.AMBIENT
	_sound.unit_size = 4.0
	_sound.max_distance = 30.0
	add_child(_sound)
	# Escaleras de hierro, las rejas por donde entra y sale el agua, y los postes con el color de la rueda.
	var iron: Color = StylePalette.SLATE_DARK
	var parts: Array = []
	var ladder: float = clampf(LADDER_X, ends.x + 1.2, ends.y - 1.2)
	for side: float in [-1.0, 1.0]:
		var edge: float = side * (wide * 0.5 - 0.08)
		for x: float in [-0.35, 0.35]:
			parts.append(_piece(Vector3(ladder + x, -deep * 0.5, edge), Vector3(0.07, deep, 0.07), iron))
		for i in 6:
			parts.append(_piece(Vector3(ladder, -deep + 0.3 + i * 0.38, edge), Vector3(0.7, 0.05, 0.06), iron))
		for x: float in [-2.3, 2.3]:
			var post := Vector3(x, 0.0, side * (wide * 0.5 + 0.35))
			parts.append(_piece(post + Vector3.UP * 0.55, Vector3(0.2, 1.1, 0.2), StylePalette.WOOD))
			parts.append(_piece(post + Vector3.UP * 0.92, Vector3(0.23, 0.26, 0.23), mark))
	for end: float in [ends.x + 0.12, ends.y - 0.12]:
		for i in int(wide / 0.5):
			parts.append(_piece(Vector3(end, -deep * 0.5, -wide * 0.5 + 0.25 + i * 0.5), Vector3(0.07, deep, 0.07), iron))
	var fixed := MeshInstance3D.new()
	fixed.name = "Iron"
	fixed.mesh = BlockBatch.merge(parts, true)
	add_child(fixed)


static func _piece(at: Vector3, size: Vector3, color: Color) -> Array:
	var box := BoxMesh.new()
	box.size = size
	return [box, Transform3D(Basis(), at), color]
