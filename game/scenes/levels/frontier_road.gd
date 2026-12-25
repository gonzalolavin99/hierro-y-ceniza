class_name FrontierRoad
extends Node3D
## La gente del Camino de los Carros (Acto IV, docs/22 §3.0 y §3.1): el carretero que reconoce a Kael y el Regente junto al
## primer carro, con sus dos escenas. Después de hablar, el Regente se mete en su carro y lo guardan dos soldados: no se le
## puede ver más, ni pelear con él. Las escenas salen una vez, y solo si se llega desde la Ciudad del Río (Orme ya ha caído).

const MANNEQUIN: PackedScene = preload("res://scenes/characters/mannequin.tscn")
const REGENT_AT: Vector3 = Vector3(4.1, 0.0, 31.0)
const CARTER_AT: Vector3 = Vector3(5.6, 0.0, 19.0)
const GUARDS_AT: Array[Vector3] = [Vector3(5.8, 0.0, 30.4), Vector3(5.9, 0.0, 35.6)]
const ARRIVE_BEFORE: float = 9.0
const MEET_AFTER: float = 26.5
const MEET_BEFORE: float = 40.0
const WAIT: float = 0.35

var regent: Mannequin
var carter: Villager
var guards: Array[Mannequin] = []
var scene: LevelCutscene
var _player: Player
var _column: Node3D
var _calm: float = 0.0
var _walls: Array[StaticBody3D] = []


func _ready() -> void:
	add_to_group("frontier_road")
	regent = _stand(REGENT_AT, Relief.to_world(Vector3(1.0, 0.0, 28.0)), &"regent", StylePalette.SLATE_DARK, Mannequin.Weapon.NONE, &"behind")
	regent.name = "Regent"
	_blanket(regent)
	for at in GUARDS_AT:
		guards.append(_stand(at, Relief.to_world(at + Vector3.LEFT * 4.0), &"spearman", StylePalette.SLATE, Mannequin.Weapon.SPEAR, &"guard"))
	carter = Villager.new()
	carter.name = "RoadCarter"
	carter.event = &"road_carter"
	carter.bold = true
	carter.robe = StylePalette.LEATHER
	carter.scarf = StylePalette.STRAW
	carter.guise = &"man"
	carter.position = Relief.to_world(CARTER_AT)
	carter.rotation.y = -PI * 0.5
	add_child(carter)
	var lantern := OmniLight3D.new()  # El farol de su carro.
	lantern.light_color = Color(1.0, 0.7, 0.4)
	lantern.light_energy = 1.7
	lantern.omni_range = 7.0
	lantern.shadow_enabled = false
	lantern.position = Relief.to_world(CARTER_AT + Vector3(-0.9, 0.0, -0.9)) + Vector3.UP * 2.3
	add_child(lantern)
	Story.changed.connect(sync)
	sync()


func is_met() -> bool:
	return Story.heard(StoryMarks.SCENE_REGENT)


## Antes, él; después, su carro cerrado y dos soldados.
func sync() -> void:
	regent.visible = not is_met()
	for guard in guards:
		guard.visible = is_met()
	for i in _walls.size():
		_walls[i].collision_layer = 1 if is_met() == (i > 0) else 0


func _physics_process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	if scene != null or not Story.heard(StoryMarks.BOSS_ORME) or not _can_talk():
		_calm = 0.0
		return
	var z: float = Relief.to_plan(_player.global_position).z
	var next: LevelCutscene = null
	if not Story.heard(StoryMarks.SCENE_FRONTIER) and z < ARRIVE_BEFORE:
		next = FrontierArrival.new()
	elif not is_met() and z > MEET_AFTER and z < MEET_BEFORE:
		next = RegentScene.new()
	_calm = _calm + delta if next else 0.0
	if next == null or _calm < WAIT:
		if next:
			next.free()
		return
	scene = next
	next.call("setup", self, _player)
	next.finished.connect(func() -> void: scene = null)
	add_child(next)


func _can_talk() -> bool:
	return get_tree().get_first_node_in_group("cutscene") == null and not _player.is_dead() and _player.is_on_floor() \
			and _player.state_machine.current.name == &"Ground"


## La fila de carros en marcha, camino arriba: solo en el primer plano de la llegada.
func set_column(there: bool) -> void:
	if _column:
		_column.queue_free()
		_column = null
	if not there:
		return
	_column = Node3D.new()
	add_child(_column)
	var batch := BlockBatch.new()
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color("f0a24c")
	glow.emission_enabled = true
	glow.emission = Color("f0a24c")
	glow.emission_energy_multiplier = 3.0
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var bulb := SphereMesh.new()
	bulb.radius = 0.16
	bulb.height = 0.32
	bulb.radial_segments = 8
	bulb.rings = 4
	bulb.material = glow
	for i in 9:
		var at: Vector3 = Relief.to_world(Vector3(1.0 + 0.8 * sin(i * 1.3), 0.0, 13.0 + i * 5.6))
		var ahead: Vector3 = Relief.to_world(Vector3(1.0, 0.0, 16.0 + i * 5.6)) - at
		var turn := Basis.looking_at(ahead, Vector3.UP)
		var bed := BoxMesh.new()
		bed.size = Vector3(1.8, 0.55, 3.4)
		batch.add(bed, Transform3D(turn, at + turn * Vector3(0.0, 1.1, 0.0)), StylePalette.WOOD.darkened(0.2))
		var hood := CylinderMesh.new()
		hood.top_radius = 0.93
		hood.bottom_radius = 0.93
		hood.height = 3.4
		hood.radial_segments = 14
		hood.rings = 1
		batch.add(hood, Transform3D(turn * Basis(Vector3.RIGHT, PI * 0.5), at + turn * Vector3(0.0, 1.45, 0.0)), StylePalette.BONE.darkened(0.42))
		for side: float in [-1.0, 1.0]:
			for z: float in [-1.15, 1.15]:
				var wheel := CylinderMesh.new()
				wheel.top_radius = 0.66
				wheel.bottom_radius = 0.66
				wheel.height = 0.1
				wheel.radial_segments = 14
				wheel.rings = 1
				batch.add(wheel, Transform3D(turn * Basis(Vector3.BACK, PI * 0.5), at + turn * Vector3(side * 1.02, 0.66, z)), StylePalette.LEATHER)
		var lamp := MeshInstance3D.new()
		lamp.mesh = bulb
		lamp.position = at + turn * Vector3(0.95, 1.7, -1.9)
		_column.add_child(lamp)
		if i % 2 == 0:
			var light := OmniLight3D.new()
			light.light_color = Color(1.0, 0.68, 0.36)
			light.light_energy = 1.6
			light.omni_range = 5.5
			light.shadow_enabled = false
			light.position = lamp.position + Vector3.UP * 0.3
			_column.add_child(light)
	batch.build(_column)


func _stand(at: Vector3, look: Vector3, outfit: StringName, color: Color, weapon: Mannequin.Weapon, manner: StringName) -> Mannequin:
	var body := MANNEQUIN.instantiate() as Mannequin
	body.body_color = color
	body.outfit = outfit
	body.weapon = weapon
	add_child(body)
	body.position = Relief.to_world(at)
	var to: Vector3 = look - body.position
	body.rotation.y = atan2(-to.x, -to.z)
	body.at_ease(manner)
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	wall.add_child(shape)
	wall.position = body.position
	add_child(wall)
	_walls.append(wall)
	return body


## Una manta de lana por los hombros: el mismo hombre, con frío.
static func _blanket(body: Mannequin) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	const AROUND: int = 18
	const DOWN: Array = [[0.2, 0.115, 0.115], [0.15, 0.21, 0.15], [0.05, 0.285, 0.19], [-0.12, 0.315, 0.215], [-0.34, 0.345, 0.26], [-0.5, 0.36, 0.28]]  # [altura, medio ancho, medio fondo].
	var spot := func(i: int, j: int) -> Vector3:
		var a: float = lerpf(-0.78, 0.78, float(i) / AROUND) * PI - PI * 0.5  # Abierta por delante.
		var fold: float = 1.0 + 0.045 * sin(i * 2.4) * float(j) / DOWN.size()
		return Vector3(cos(a) * DOWN[j][1] * fold, DOWN[j][0] + (0.035 * sin(i * 0.9) if j == DOWN.size() - 1 else 0.0), sin(a) * DOWN[j][2] * fold)
	for j in DOWN.size() - 1:
		for i in AROUND:
			for c: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				tool.set_smooth_group(0)
				tool.add_vertex(spot.call(i + c.x, j + c.y))
	tool.index()
	tool.generate_normals()
	var wool := MeshInstance3D.new()
	wool.name = "Blanket"
	wool.mesh = tool.commit()
	wool.material_override = Surface.painted(StylePalette.EARTH.lerp(StylePalette.STONE, 0.45), Surface.Kind.CLOTH, true)
	body.bone_attachment(Bones.name(&"Spine2")).add_child(wool)
