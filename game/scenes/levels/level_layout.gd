class_name LevelLayout
extends Node3D
## Base común de los niveles hechos en código (el Paso de Hierro, la Montaña Alta): las piezas con las que se
## construyen (cajas con colisión, rampas, paredes de roca, farolillos, carteles) y la forma de colocar enemigos,
## fogatas, escondites y zonas de narración. Cada nivel hereda de aquí y solo dice qué va dónde.
## El nodo del nivel va el primero en su escena (antes que Kael), así todo existe cuando Kael aparece.

const SOLDIER: PackedScene = preload("res://scenes/enemies/training_soldier.tscn")
const BANDIT: PackedScene = preload("res://scenes/enemies/bandit.tscn")
const SPEARMAN: PackedScene = preload("res://scenes/enemies/spearman.tscn")
const ARCHER: PackedScene = preload("res://scenes/enemies/archer.tscn")
const TRAPPER: PackedScene = preload("res://scenes/enemies/trapper.tscn")
const SHIELD: PackedScene = preload("res://scenes/enemies/shield_guard.tscn")
const CROSSBOWMAN: PackedScene = preload("res://scenes/enemies/crossbowman.tscn")
const SAPPER: PackedScene = preload("res://scenes/enemies/sapper.tscn")
const VETERAN: PackedScene = preload("res://scenes/enemies/veteran.tscn")
const CORNETA: PackedScene = preload("res://scenes/enemies/corneta.tscn")
const CAMPFIRE: PackedScene = preload("res://scenes/props/campfire.tscn")

## Los colores salen de la guía de estilo (docs/16, StylePalette); el camino, un poco más claro que la tierra.
const ROCK := StylePalette.SLATE
const CLIFF := Color("3c4146")
const DIRT := StylePalette.EARTH
const PATH := Color("75634f")
const HOUSE := StylePalette.STONE
const ROOF := StylePalette.LEATHER
const CLOTH := StylePalette.GREY_CLOTH
const WOOD := StylePalette.WOOD
const FOREST := StylePalette.MOSS
const FORT := Color("66645e")
## La nieve pisada y la limpia de la montaña.
const SNOW_PATH := Color("6a625a")
const SNOW := Color("878c90")

var world: StaticBody3D
var _materials: Dictionary = {}
var _batch := BlockBatch.new()
var _occluders := Occluders.new()
var _lamp_mesh: SphereMesh


## Lo primero de cada nivel: el cuerpo del escenario, y que los enemigos lejanos duerman (rendimiento).
func _start_world() -> void:
	Squad.sleep_distance = Squad.SLEEP_DISTANCE
	world = StaticBody3D.new()
	world.name = "World"
	add_child(world)


## Lo último: funde las piezas quietas.
func _finish_world() -> void:
	_batch.build(self)
	_occluders.build(self)


## Cómo se viste una pared de roca (solo de vista). Cada nivel, la suya.
func _dress_cliff(_from: Vector3, _to: Vector3, _height: float) -> void:
	pass


func _mat(color: Color) -> StandardMaterial3D:
	if _materials.has(color):
		return _materials[color]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	if color.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_materials[color] = m
	return m


func _exit_tree() -> void:
	Footsteps.refine = Callable()
	Squad.sleep_distance = 0.0
	Squad.update_sleep()


## Caja con colisión (en el cuerpo `world`), o solo de vista.
func _box(at: Vector3, size: Vector3, color: Color, collide: bool = true, basis: Basis = Basis()) -> void:
	var box := BoxMesh.new()
	box.size = size
	_batch.add(box, Transform3D(basis, at), color)
	if collide:
		_occluders.add(at, size, basis)
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		shape.transform = Transform3D(basis, at)
		shape.set_meta(Footsteps.SURFACE, _surface_of(color))
		world.add_child(shape)


## A qué suena al pisarla: la madera, a tablas; casas, rocas y fortaleza, a piedra; la nieve, a nieve; lo demás, a tierra.
static func _surface_of(color: Color) -> StringName:
	if color == WOOD:
		return &"wood"
	if color in [SNOW, SNOW_PATH]:
		return &"snow"
	return &"earth" if color in [DIRT, PATH, FOREST] else &"stone"


## Farolillo en un poste: marca el camino principal.
func _lantern(at: Vector3) -> void:
	_box(at + Vector3(0.0, 1.1, 0.0), Vector3(0.14, 2.2, 0.14), WOOD)
	var lamp := MeshInstance3D.new()
	lamp.add_to_group("lanterns")
	if _lamp_mesh == null:
		_lamp_mesh = SphereMesh.new()
		_lamp_mesh.radius = 0.17
		_lamp_mesh.height = 0.34
		_lamp_mesh.radial_segments = 8
		_lamp_mesh.rings = 4
		var glow := StandardMaterial3D.new()
		glow.albedo_color = StylePalette.EMBER.darkened(0.7)
		glow.emission_enabled = true
		glow.emission = Color("e8913a")
		glow.emission_energy_multiplier = 1.25
		_lamp_mesh.material = glow
	lamp.mesh = _lamp_mesh
	lamp.position = at + Vector3(0.0, 2.35, 0.0)
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lamp)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.68, 0.35)
	light.light_energy = 1.3
	light.omni_range = 6.0
	light.shadow_enabled = false
	light.position = at + Vector3(0.0, 2.3, 0.0)
	add_child(light)


## Franja plana de suelo (de vista) de `a` a `b`.
func _strip(a: Vector3, b: Vector3, width: float, color: Color) -> void:
	var run: Vector3 = b - a
	var basis := Basis(Vector3.UP, atan2(run.x, run.z))
	_box((a + b) * 0.5 + Vector3.UP * 0.015, Vector3(width, 0.02, run.length() + width * 0.5), color, false, basis)


## Pared de roca a lo largo de Z (en x), de z0 a z1.
func _cliff_x(x: float, z0: float, z1: float, height: float = 7.0) -> void:
	_box(Vector3(x, height * 0.5, (z0 + z1) * 0.5), Vector3(1.0, height, absf(z1 - z0)), CLIFF)
	_dress_cliff(Vector3(x, 0.0, minf(z0, z1)), Vector3(x, 0.0, maxf(z0, z1)), height)


## Pared de roca a lo largo de X (en z), de x0 a x1.
func _cliff_z(z: float, x0: float, x1: float, height: float = 7.0) -> void:
	_box(Vector3((x0 + x1) * 0.5, height * 0.5, z), Vector3(absf(x1 - x0), height, 1.0), CLIFF)
	_dress_cliff(Vector3(minf(x0, x1), 0.0, z), Vector3(maxf(x0, x1), 0.0, z), height)


## Muro de la fortaleza apoyado en `at` (la base).
func _wall(at: Vector3, size: Vector3) -> void:
	_box(at + Vector3(0.0, size.y * 0.5, 0.0), size, FORT)


## Rampa recta de `from` (abajo, centro) a `to` (arriba, centro).
func _ramp(from: Vector3, to: Vector3, width: float, color: Color) -> void:
	var run: Vector3 = to - from
	var length: float = run.length()
	var forward: Vector3 = run / length
	var side: Vector3 = forward.cross(Vector3.UP).normalized()
	var up: Vector3 = side.cross(forward)
	var basis := Basis(side, up, -forward)
	_box((from + to) * 0.5 - up * 0.2, Vector3(width, 0.4, length), color, true, basis)


func _cylinder(at: Vector3, radius: float, height: float, color: Color) -> void:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 16
	cylinder.rings = 1
	_batch.add(cylinder, Transform3D(Basis(), at), color)
	var shape := CollisionShape3D.new()
	var cylinder_shape := CylinderShape3D.new()
	cylinder_shape.radius = radius
	cylinder_shape.height = height
	shape.shape = cylinder_shape
	shape.position = at
	world.add_child(shape)


## Aro o tapa redonda, solo de vista.
func _ring(at: Vector3, radius: float, height: float, color: Color, basis: Basis = Basis()) -> void:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 12
	cylinder.rings = 1
	_batch.add(cylinder, Transform3D(basis, at), color)


func _cloth(at: Vector3, size: Vector3, basis: Basis = Basis()) -> void:
	# La tela cuelga del borde de arriba; mira hacia su lado más fino.
	var across: bool = size.x < size.z
	var turn: Basis = basis * Basis(Vector3.UP, PI * 0.5) if across else basis
	_batch.cloth(at + Vector3.UP * size.y * 0.5, Vector2(size.z if across else size.x, size.y), CLOTH, turn, 0.12)


func _sign(at: Vector3, text: String) -> void:
	var label := Label3D.new()
	label.text = text
	label.position = at
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 44
	label.outline_size = 12
	label.pixel_size = 0.006
	label.modulate = Color(1.0, 0.95, 0.85)
	add_child(label)


## Cartel del tutorial: solo se ve de cerca (que no se amontonen a lo lejos) y nombra los botones del mando o
## del teclado, según lo que use el jugador ({jump} → "A" o "Espacio"; ver InputSetup.LABELS).
func _tip(at: Vector3, template: String) -> void:
	_sign(at, tip_text(template))
	var label := get_child(get_child_count() - 1) as Label3D
	label.add_to_group("tutorial_tips")
	label.set_meta("template", template)
	label.visibility_range_end = 13.0
	label.visibility_range_end_margin = 2.0
	label.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	InputSetup.device_changed.connect(func(_pad: bool) -> void: label.text = tip_text(template))


static func tip_text(template: String) -> String:
	var text: String = template
	for action in InputSetup.LABELS:
		text = text.replace("{%s}" % action, InputSetup.label(action))
	return text


## `setup` cambia valores del enemigo antes de que entre en el nivel (su repertorio se lee al aparecer).
func _enemy(scene: PackedScene, at: Vector3, facing_degrees: float, setup: Callable = Callable()) -> Enemy:
	var enemy := scene.instantiate() as Enemy
	enemy.position = at
	enemy.rotation.y = deg_to_rad(facing_degrees)
	if setup.is_valid():
		setup.call(enemy)
	add_child(enemy)
	return enemy


## Soldado desprevenido (se le puede rematar por la espalda).
func _sentry(at: Vector3, facing_degrees: float) -> Enemy:
	var enemy := SOLDIER.instantiate() as Enemy
	enemy.position = at
	enemy.rotation.y = deg_to_rad(facing_degrees)
	enemy.display_name = "Centinela"
	enemy.starts_unaware = true
	add_child(enemy)
	return enemy


func _campfire(at: Vector3, camp_name: String) -> Campfire:
	var fire := CAMPFIRE.instantiate() as Campfire
	fire.camp_name = camp_name
	fire.position = at
	add_child(fire)
	return fire


func _zone(event: StringName, at: Vector3, size: Vector3, act: int = 0) -> NarrationZone:
	var zone := NarrationZone.new()
	zone.event = event
	zone.size = size
	zone.act = act
	zone.position = at
	add_child(zone)
	return zone


## Una carta del Regente: el objeto, su lectura y su marca se llaman igual.
func _letter(id: StringName, after: StringName, at: Vector3) -> void:
	var letter := SealedLetter.new()
	letter.name = String(id).to_pascal_case()
	letter.cache_id = id
	letter.reward_item = id
	letter.reward_xp = 0
	letter.reading = id
	letter.after = after
	letter.position = at
	add_child(letter)


func _cache(id: StringName, at: Vector3, xp: int, item: StringName = &"") -> void:
	var cache := HiddenCache.new()
	cache.cache_id = id
	cache.reward_xp = xp
	cache.reward_item = item
	cache.position = at
	add_child(cache)
