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
## Largo (m) de los trozos en que se parte lo que cruza terreno ondulado.
const PIECE: float = 3.0
## La nieve pisada y la limpia de la montaña.
const SNOW_PATH := Color("6a625a")
const SNOW := Color("878c90")

## Alrededor de una fogata (m), sin matorral.
const CAMP_CLEAR: float = 3.8

var world: StaticBody3D
var _materials: Dictionary = {}
## El terreno, si lo hay (para saber qué lado de una pared es monte).
var terrain: Terrain
var _cliffs: Array[Array] = []
var _plants: Dictionary = {}
var _batch := BlockBatch.new()
var _occluders := Occluders.new()
var _lamp_mesh: BoxMesh
## El relieve del nivel (null: llano).
var relief: Relief


## Añade algo al nivel poniéndolo sobre el terreno: su sitio se da sobre el plano.
func _put(node: Node) -> void:
	var body := node as Node3D
	if relief and body:
		var turn: float = relief.yaw(body.position.z)
		body.position = relief.place(body.position)
		if turn != 0.0:
			body.rotation.y += turn
	add_child(node)


## Lo primero de cada nivel: el cuerpo del escenario, y que los enemigos lejanos duerman (rendimiento).
func _start_world() -> void:
	Squad.sleep_distance = Squad.SLEEP_DISTANCE
	world = StaticBody3D.new()
	world.name = "World"
	add_child(world)
	Relief.current = relief
	_batch.relief = relief
	_occluders.relief = relief


## Una planta en el plano (Greenery.sow al final): `size` en metros más o menos, `tall` la estira.
func _plant_one(kind: PlantMesh.Kind, at: Vector3, size: float, color: Color, yaw: float, tall: float = 1.0) -> void:
	if not _plants.has(kind):
		_plants[kind] = []
	_plants[kind].append([Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(size, size * tall, size)), relief.place(at) if relief else at), color])


## Lo último: viste las paredes, siembra y funde las piezas quietas.
func _finish_world() -> void:
	for wall in _cliffs:
		_dress_cliff(wall[0], wall[1], wall[2])
	var fires: Array[Node] = find_children("*", "Campfire", false, false)
	for kind: PlantMesh.Kind in _plants:
		if kind != PlantMesh.Kind.TURF:  # Ni matas ni arbustos encima de un campamento.
			_plants[kind] = _plants[kind].filter(func(spot: Array) -> bool:
				return fires.all(func(fire: Node3D) -> bool: return fire.position.distance_to(spot[0].origin) > CAMP_CLEAR))
		Greenery.sow(self, kind, _plants[kind])
	_plants.clear()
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
	if Relief.current == relief:
		Relief.current = null
	Footsteps.refine = Callable()
	Squad.sleep_distance = 0.0
	Squad.update_sleep()


## Caja con colisión (en el cuerpo `world`), o solo de vista. Si es larga y el suelo ondula, va a trozos que lo siguen.
func _box(at: Vector3, size: Vector3, color: Color, collide: bool = true, basis: Basis = Basis()) -> void:
	var flat: bool = relief == null or relief.is_flat(at, size, basis)
	if not flat:
		for axis: int in [0, 2]:
			if size[axis] > PIECE * 1.25:
				var parts: int = ceili(size[axis] / PIECE)
				var part: Vector3 = size
				part[axis] = size[axis] / parts
				for i in parts:
					var step := Vector3.ZERO
					step[axis] = (i + 0.5) * part[axis] - size[axis] * 0.5
					_box(at + basis * step, part, color, collide, basis)
				return
		if not collide and size.y < 0.06 and at.y < 0.05:
			at.y += 0.035  # Manchas y rodadas: que el suelo ondulado no se las coma.
	var box := BoxMesh.new()
	box.size = size
	_batch.add(box, Transform3D(basis, at), color)
	if collide:
		_occluders.add(at, size, basis)
		_solid(Transform3D(basis, at), size, _surface_of(color))


## Suelo en cuesta de una sola pieza: sigue el relieve punto a punto, sin escalones ni juntas. Con sus costados, de `deep` m.
func _slope(area: Rect2, top: float, deep: float, color: Color) -> void:
	var nx: int = maxi(ceili(area.size.x / 1.6), 1)
	var nz: int = maxi(ceili(area.size.y / 1.6), 1)
	var rows: Array[PackedVector3Array] = []
	for j in nz + 1:
		var row := PackedVector3Array()
		for i in nx + 1:
			row.append(relief.place(Vector3(area.position.x + area.size.x * i / nx, top, area.position.y + area.size.y * j / nz)))
		rows.append(row)
	var faces := PackedVector3Array()
	for j in nz:
		for i in nx:
			faces.append_array([rows[j][i], rows[j][i + 1], rows[j + 1][i + 1], rows[j][i], rows[j + 1][i + 1], rows[j + 1][i]])
	var edge := PackedVector3Array()  # Se recorre de modo que cada costado mire hacia fuera.
	for i in nx:
		edge.append_array([rows[0][i + 1], rows[0][i], rows[nz][i], rows[nz][i + 1]])
	for j in nz:
		edge.append_array([rows[j][0], rows[j + 1][0], rows[j + 1][nx], rows[j][nx]])
	var down: Vector3 = Vector3.DOWN * deep
	for i in range(0, edge.size(), 2):
		var a: Vector3 = edge[i]
		var b: Vector3 = edge[i + 1]
		faces.append_array([a, b, b + down, a, b + down, a + down])
	var normals := PackedVector3Array()
	for i in range(0, faces.size(), 3):
		var normal: Vector3 = (faces[i + 2] - faces[i]).cross(faces[i + 1] - faces[i]).normalized()
		normals.append_array([normal, normal, normal])
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = faces
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(range(faces.size()))
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_batch.relief = null  # Ya está en su sitio.
	_batch.add(mesh, Transform3D(), color)
	_batch.relief = relief
	var shape := CollisionShape3D.new()
	var ground := ConcavePolygonShape3D.new()
	ground.set_faces(faces)
	shape.shape = ground
	shape.set_meta(Footsteps.SURFACE, _surface_of(color))
	world.add_child(shape)


## Colisión de una caja, sin malla. Con el suelo inclinado se inclina igual que lo que se ve.
func _solid(where: Transform3D, size: Vector3, surface: StringName) -> void:
	var shape := CollisionShape3D.new()
	var skew: Basis = relief.skew(where.origin) if relief else Basis()
	if skew == Basis():
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		shape.transform = Transform3D(where.basis, relief.place(where.origin) if relief else where.origin)
	else:
		var hull := ConvexPolygonShape3D.new()
		var corners := PackedVector3Array()
		for corner in 8:
			corners.append(skew * where.basis * (size * Vector3(0.5 if corner & 1 else -0.5, 0.5 if corner & 2 else -0.5, 0.5 if corner & 4 else -0.5)))
		hull.points = corners
		shape.shape = hull
		shape.position = relief.place(where.origin)
	shape.set_meta(Footsteps.SURFACE, surface)
	world.add_child(shape)


## Peñasco que choca: la caja que para no se ve; por fuera es una roca tallada que la llena, con otras dos arrimadas.
func _crag(at: Vector3, size: Vector3, yaw: float, snowy: bool = false) -> void:
	var basis := Basis(Vector3.UP, yaw)
	_occluders.add(at + Vector3.UP * size.y * 0.45, size * 0.8, basis)
	_solid(Transform3D(basis, at + Vector3.UP * size.y * 0.5), size, &"stone")
	var tone: Color = ROCK.lerp(StylePalette.STONE, 0.25 + 0.2 * sin(at.x * 3.0))
	var long: bool = size.x > size.z * 2.0 or size.z > size.x * 2.0
	for i in 3 if long else 1:
		var share := Vector3(size.x * 0.52 if long and size.x > size.z else size.x * 1.14, size.y * (1.04 - 0.08 * i), size.z * 0.52 if long and size.z > size.x else size.z * 1.2)
		var step := Vector3(size.x * 0.31 * (i - 1) if size.x > size.z else 0.0, -0.3, 0.0 if size.x > size.z else size.z * 0.31 * (i - 1)) if long else Vector3.DOWN * 0.3
		var turn := basis * Basis(Vector3.UP, 0.12 * sin(at.z + i * 2.0))
		_rock_mesh(at + basis * step, share + Vector3.UP * 0.3, tone, turn, RockMesh.Kind.SLAB)
		if snowy:
			_snow_on(at + basis * step, share + Vector3.UP * 0.3, turn, RockMesh.Kind.SLAB)
	for side: float in [-1.0, 1.0]:
		var small := Vector3(size.x * 0.4, size.y * 0.5, size.z * 0.55)
		_rock_mesh(at + basis * Vector3(side * size.x * 0.42, -0.2, side * size.z * 0.35), small, tone.darkened(0.08), basis * Basis(Vector3.UP, side), RockMesh.Kind.BOULDER)


## Una roca tallada (solo de vista) que llena la caja `size`, de pie en `foot`.
func _rock_mesh(foot: Vector3, size: Vector3, color: Color, basis: Basis = Basis(), kind: RockMesh.Kind = RockMesh.Kind.BOULDER) -> void:
	_batch.add(RockMesh.pick(kind, absi(hash(foot))), Transform3D(basis * Basis.from_scale(size), foot + basis.y * size.y * 0.5), color)


## A qué suena al pisarla: la madera, a tablas; casas, rocas y fortaleza, a piedra; la nieve, a nieve; lo demás, a tierra.
static func _surface_of(color: Color) -> StringName:
	if color == WOOD:
		return &"wood"
	if color in [SNOW, SNOW_PATH]:
		return &"snow"
	return &"earth" if color in [DIRT, PATH, FOREST] else &"stone"


## Farol de hierro y cristal colgado del brazo de un poste: marca el camino principal.
func _lantern(at: Vector3) -> void:
	const HANG: float = 0.4
	var way: float = -1.0 if at.x > 0.0 else 1.0  # El brazo, hacia el camino.
	var iron: Color = StylePalette.SLATE_DARK
	_box(at + Vector3(0.0, 1.25, 0.0), Vector3(0.13, 2.5, 0.13), WOOD.darkened(0.12))
	_box(at + Vector3(0.0, 2.52, 0.0), Vector3(0.18, 0.05, 0.18), WOOD.darkened(0.3), false)
	_box(at + Vector3(way * 0.24, 2.36, 0.0), Vector3(0.62, 0.075, 0.075), WOOD.darkened(0.2), false)
	_box(at + Vector3(way * 0.16, 2.2, 0.0), Vector3(0.4, 0.05, 0.05), WOOD.darkened(0.25), false, Basis(Vector3.BACK, way * 0.8))
	var lamp_at: Vector3 = at + Vector3(way * HANG, 2.03, 0.0)
	_box(lamp_at + Vector3.UP * 0.27, Vector3(0.015, 0.12, 0.015), iron, false)
	var cap := CylinderMesh.new()
	cap.top_radius = 0.03
	cap.bottom_radius = 0.165
	cap.height = 0.1
	cap.radial_segments = 4
	cap.rings = 1
	_batch.add(cap, Transform3D(Basis(Vector3.UP, PI * 0.25), lamp_at + Vector3.UP * 0.185), iron)
	_box(lamp_at + Vector3.DOWN * 0.15, Vector3(0.21, 0.035, 0.21), iron, false)
	for x: float in [-0.088, 0.088]:
		for z: float in [-0.088, 0.088]:
			_box(lamp_at + Vector3(x, 0.0, z), Vector3(0.02, 0.29, 0.02), iron, false)
	var lamp := MeshInstance3D.new()
	lamp.add_to_group("lanterns")
	if _lamp_mesh == null:
		_lamp_mesh = BoxMesh.new()
		_lamp_mesh.size = Vector3(0.165, 0.27, 0.165)
		var glass := ShaderMaterial.new()
		glass.shader = load("res://scenes/props/lantern_glass.gdshader")
		_lamp_mesh.material = glass
	lamp.mesh = _lamp_mesh
	lamp.position = lamp_at
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_put(lamp)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.68, 0.35)
	light.light_energy = 1.3
	light.omni_range = 6.0
	light.shadow_enabled = false
	light.position = lamp_at
	_put(light)


## Franja plana de suelo (de vista) de `a` a `b`.
func _strip(a: Vector3, b: Vector3, width: float, color: Color) -> void:
	var run: Vector3 = b - a
	var basis := Basis(Vector3.UP, atan2(run.x, run.z))
	_box((a + b) * 0.5 + Vector3.UP * 0.015, Vector3(width, 0.02, run.length() + width * 0.5), color, false, basis)


## Pared de roca a lo largo de Z (en x), de z0 a z1.
func _cliff_x(x: float, z0: float, z1: float, height: float = 7.0) -> void:
	_cliff(Vector3(x, 0.0, minf(z0, z1)), Vector3(x, 0.0, maxf(z0, z1)), height)


## Pared de roca a lo largo de X (en z), de x0 a x1.
func _cliff_z(z: float, x0: float, x1: float, height: float = 7.0) -> void:
	_cliff(Vector3(minf(x0, x1), 0.0, z), Vector3(maxf(x0, x1), 0.0, z), height)


## Lo que choca es recto; lo que se ve lo pone `_dress_cliff`. Con relieve, el corazón de la pared queda dentro de las rocas.
func _cliff(from: Vector3, to: Vector3, height: float) -> void:
	var run: Vector3 = to - from
	var middle: Vector3 = (from + to) * 0.5
	var size := Vector3(1.0 if run.x == 0.0 else run.x, height, 1.0 if run.z == 0.0 else run.z)
	if relief == null:
		_box(middle + Vector3.UP * height * 0.5, size, CLIFF)
	else:
		var core := Vector3(minf(size.x, 0.8) if run.x == 0.0 else size.x, height * 0.62, minf(size.z, 0.8) if run.z == 0.0 else size.z)
		_box(middle + Vector3.UP * (core.y * 0.5 - 0.3), core, CLIFF, false)
		var parts: int = maxi(ceili(run.length() / PIECE), 1)
		for i in parts:
			var part := Vector3(size.x if run.x == 0.0 else run.x / parts, height + 1.0, size.z if run.z == 0.0 else run.z / parts)
			var spot: Vector3 = from + run * ((i + 0.5) / parts) + Vector3.UP * (height * 0.5 - 0.5)
			_occluders.add(spot + Vector3.DOWN * height * 0.2, Vector3(part.x, height * 0.55, part.z))
			_solid(Transform3D(Basis(), spot), part, &"stone")
	_cliffs.append([from, to, height])


## Un borde sobre el vacío: rocas bajas que dejan ver el valle y, detrás, lo que choca sin verse. `snowy`: con su nieve.
func _parapet(from: Vector3, to: Vector3, snowy: bool = false) -> void:
	var run: Vector3 = to - from
	var parts: int = maxi(ceili(run.length() / PIECE), 1)
	var yaw: float = atan2(run.x, run.z)
	for i in parts:
		var foot: Vector3 = from + run * ((i + 0.5) / parts)
		_solid(Transform3D(Basis(Vector3.UP, yaw), foot + Vector3.UP * 4.0), Vector3(1.0, 10.0, run.length() / parts + 0.02), &"stone")
		var way: float = foot.x + foot.z
		var size := Vector3(1.5, 1.05 + 0.5 * absf(sin(way * 1.7)), run.length() / parts * (0.75 + 0.35 * absf(sin(way * 0.7))))
		var turn := Basis(Vector3.UP, yaw + 0.2 * sin(way * 2.0))
		var spot: Vector3 = foot + turn.x * 0.25 * sin(way * 0.9) + Vector3.DOWN * 0.35
		_rock_mesh(spot, size, CLIFF.lerp(StylePalette.STONE, 0.15), turn)
		if snowy:
			_snow_on(spot, size, turn)


## La nieve que descansa encima de una roca de `_rock_mesh` (los mismos datos).
func _snow_on(foot: Vector3, size: Vector3, basis: Basis, kind: RockMesh.Kind = RockMesh.Kind.BOULDER, color: Color = MountainDressing.SNOW_CAP) -> void:
	var cap := Vector3(size.x * 0.95, size.y, size.z * 0.95)
	_batch.add(RockMesh.pick(kind, absi(hash(foot))), Transform3D(basis * Basis.from_scale(cap), foot + basis.y * (size.y * 0.5 + minf(size.y * 0.07, 0.22))), color)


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
	shape.position = relief.place(at) if relief else at
	world.add_child(shape)


## Aro o tapa redonda, solo de vista.
func _ring(at: Vector3, radius: float, height: float, color: Color, basis: Basis = Basis()) -> void:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 12
	cylinder.rings = 1
	if relief and height < 0.06 and at.y < 0.05:
		at.y += 0.035
	_batch.add(cylinder, Transform3D(basis, at), color)


func _cloth(at: Vector3, size: Vector3, basis: Basis = Basis()) -> void:
	# La tela cuelga del borde de arriba; mira hacia su lado más fino.
	var across: bool = size.x < size.z
	var turn: Basis = basis * Basis(Vector3.UP, PI * 0.5) if across else basis
	_batch.cloth(at + Vector3.UP * size.y * 0.5, Vector2(size.z if across else size.x, size.y), CLOTH.darkened(0.32), turn, 0.12)  # Al sol, sin oscurecerla, se quemaba en blanco.


func _sign(at: Vector3, text: String) -> void:
	var label := Label3D.new()
	label.text = text
	label.position = at
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 44
	label.outline_size = 12
	label.pixel_size = 0.006
	label.modulate = Color(1.0, 0.95, 0.85)
	_put(label)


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
	_put(enemy)
	return enemy


## Dos soldados que hablan de sus cosas mientras no ven a nadie (Overheard).
func _chat(talk: StringName, first: Enemy, second: Enemy) -> void:
	var people: Array[Enemy] = [first, second]
	add_child(Overheard.new().setup(talk, people))


## Soldado desprevenido (se le puede rematar por la espalda).
func _sentry(at: Vector3, facing_degrees: float) -> Enemy:
	var enemy := SOLDIER.instantiate() as Enemy
	enemy.position = at
	enemy.rotation.y = deg_to_rad(facing_degrees)
	enemy.display_name = "Centinela"
	enemy.starts_unaware = true
	_put(enemy)
	return enemy


func _campfire(at: Vector3, camp_name: String, memory: StringName = &"") -> Campfire:
	var fire := CAMPFIRE.instantiate() as Campfire
	fire.camp_name = camp_name
	fire.memory = memory
	fire.position = at
	_put(fire)
	return fire


func _zone(event: StringName, at: Vector3, size: Vector3, act: int = 0) -> NarrationZone:
	var zone := NarrationZone.new()
	zone.event = event
	zone.size = size
	zone.act = act
	zone.position = at
	_put(zone)
	return zone


## Kael y Frank hablan al pasar por aquí (PathTalk).
func _path_talk(talk: StringName, at: Vector3, near: float = 7.0, only_if: Callable = Callable()) -> void:
	var chat := PathTalk.new().setup(talk, at, near)
	chat.only_if = only_if
	_put(chat)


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
	_put(letter)


func _cache(id: StringName, at: Vector3, xp: int, item: StringName = &"") -> void:
	var cache := HiddenCache.new()
	cache.cache_id = id
	cache.reward_xp = xp
	cache.reward_item = item
	cache.position = at
	_put(cache)
