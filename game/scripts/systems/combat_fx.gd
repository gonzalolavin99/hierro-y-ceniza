extends Node
## Efectos del combate: congelado breve del impacto (hitstop), chispas y temblor de cámara.
## Las chispas son físicas (metal contra metal), nada de efectos "mágicos".

signal camera_shake_requested(strength: float)

const SPARK_COLOR: Color = Color(1.0, 0.75, 0.3)
const BLOOD_COLOR: Color = Color(0.3, 0.03, 0.02)
const SOOT_COLOR: Color = Color(0.12, 0.11, 0.1)
const DUST_COLOR: Color = Color(0.66, 0.58, 0.48)

## 0 = sin sangre (solo chispas), 1 = mínima estilo Sekiro.
var blood_level: int = 1

var _hitstop_until: int = 0
## Cámara lenta (golpe mortal a un jefe): hasta cuándo, cuánto dura y a qué velocidad.
var _slow_until: int = 0
var _slow_msec: float = 1.0
var _slow_scale: float = 1.0
var _spark_material: StandardMaterial3D
var _fire_material: StandardMaterial3D
## Nubes blandas (polvo, hollín, gotas): una estampa difuminada que mira a la cámara, crece y se deshace.
var _puff_material: StandardMaterial3D
var _drop_material: StandardMaterial3D
var _puff_mesh: QuadMesh
var _leaf_material: StandardMaterial3D
var _particle_mesh: BoxMesh


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_spark_material = _make_material(SPARK_COLOR, true)
	_fire_material = _make_material(Color(1.0, 0.45, 0.1), true)
	_puff_material = _make_puff(_soft_stamp(0.55))
	_drop_material = _make_puff(_soft_stamp(0.0))
	_puff_mesh = QuadMesh.new()
	_leaf_material = _make_material(StylePalette.MOSS, false)
	_particle_mesh = BoxMesh.new()
	_particle_mesh.size = Vector3(0.014, 0.014, 0.13)


## Congela el juego un instante para dar peso al impacto.
func hitstop(duration: float) -> void:
	_hitstop_until = maxi(_hitstop_until, Time.get_ticks_msec() + int(duration * 1000.0))
	Engine.time_scale = 0.03


## Cámara lenta durante `seconds` reales; vuelve poco a poco a la velocidad normal.
func slow(scale: float, seconds: float) -> void:
	_slow_scale = scale
	_slow_msec = seconds * 1000.0
	_slow_until = Time.get_ticks_msec() + int(_slow_msec)


func _process(_delta: float) -> void:
	# Se mide en tiempo real (no afectado por la cámara lenta) para no quedarse congelado.
	if Engine.time_scale < 1.0 and Time.get_ticks_msec() >= _hitstop_until:
		var left: float = (_slow_until - Time.get_ticks_msec()) / _slow_msec
		# Un poco por debajo de 1 mientras dura, para que este mismo código la termine.
		Engine.time_scale = 1.0 if left <= 0.0 else minf(lerpf(_slow_scale, 1.0, smoothstep(0.45, 0.0, left)), 0.999)


func shake(strength: float) -> void:
	camera_shake_requested.emit(strength)


func sparks(at: Vector3, amount: int = 18, speed: float = 6.0) -> void:
	_burst(at, amount, speed, _spark_material, 0.25, 9.8)


## Explosión de pólvora: fogonazo, chispas, humo negro y un destello de luz breve.
func explosion(at: Vector3) -> void:
	_burst(at, 40, 9.0, _spark_material, 0.45, 6.0)
	_burst(at + Vector3.UP * 0.3, 20, 3.0, _fire_material, 0.35, -2.0)
	_puffs(at + Vector3.UP * 0.4, 14, 2.4, SOOT_COLOR, 1.8, -0.8, 1.1)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.6, 0.25)
	light.light_energy = 6.0
	light.omni_range = 6.0
	get_tree().current_scene.add_child(light)
	light.global_position = at + Vector3.UP * 0.5
	var t := light.create_tween()
	t.tween_property(light, "light_energy", 0.0, 0.25)
	t.tween_callback(light.queue_free)


## Polvo del suelo: un golpe enorme contra la tierra, o la pisada de un gigante (`strength` < 1).
func dust(at: Vector3, strength: float = 1.0) -> void:
	_puffs(at, maxi(int(16 * strength), 5), 3.4 * strength, DUST_COLOR, 1.1, 0.6, 0.95 * sqrt(strength))


## Tierra o polvo que levanta un pie al correr, rodar o caer. Poco y bajo: se nota sin mirar.
func scuff(at: Vector3, surface: StringName, amount: int = 4) -> void:
	if surface == &"grass":
		_burst(at + Vector3.UP * 0.04, amount, 1.1, _leaf_material, 0.45, 3.5, 0.8)
	else:
		_puffs(at + Vector3.UP * 0.05, maxi(amount / 2, 2), 0.7, StylePalette.ASH if surface == &"stone" else DUST_COLOR, 0.6, 0.2, 0.3)


func blood(at: Vector3) -> void:
	if blood_level <= 0:
		return
	_puffs(at, 9, 2.6, BLOOD_COLOR, 0.32, 13.0, 0.045, _drop_material)


func _burst(at: Vector3, amount: int, speed: float, material: Material, lifetime: float, gravity: float, size: float = 1.0) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = amount
	p.lifetime = lifetime
	p.explosiveness = 1.0
	p.mesh = _particle_mesh
	p.material_override = material
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = Vector3.DOWN * gravity
	p.particle_flag_align_y = true
	p.scale_amount_min = 0.6 * size
	p.scale_amount_max = 1.2 * size
	get_tree().current_scene.add_child(p)
	p.global_position = at
	p.emitting = true
	p.finished.connect(p.queue_free)


## Nube de estampas blandas: salen hacia los lados, se frenan, crecen y se deshacen.
func _puffs(at: Vector3, amount: int, speed: float, color: Color, lifetime: float, gravity: float, size: float, material: Material = null) -> void:
	var drops: bool = material != null
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = amount
	p.lifetime = lifetime
	p.explosiveness = 1.0
	p.mesh = _puff_mesh
	p.material_override = material if drops else _puff_material
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = size * 0.3
	p.direction = Vector3.UP
	p.spread = 88.0
	p.initial_velocity_min = speed * 0.35
	p.initial_velocity_max = speed
	p.gravity = Vector3.DOWN * gravity
	p.scale_amount_min = 0.6 * size
	p.scale_amount_max = 1.2 * size
	p.color = color
	var fade := Gradient.new()
	if drops:
		fade.set_color(0, Color(1, 1, 1, 1))
		fade.set_color(1, Color(1, 1, 1, 0.5))
	else:
		p.damping_min = speed * 1.6
		p.damping_max = speed * 2.4
		p.angle_min = 0.0
		p.angle_max = 360.0
		p.angular_velocity_min = -25.0
		p.angular_velocity_max = 25.0
		var grow := Curve.new()
		grow.add_point(Vector2(0.0, 0.35))
		grow.add_point(Vector2(0.35, 0.8))
		grow.add_point(Vector2(1.0, 1.0))
		p.scale_amount_curve = grow
		fade.set_color(0, Color(1, 1, 1, 0.55))
		fade.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = fade
	get_tree().current_scene.add_child(p)
	p.global_position = at
	p.emitting = true
	p.finished.connect(p.queue_free)


## Mancha redonda de borde blando; `lumps` = cuánto se deshilacha (0 = lisa).
func _soft_stamp(lumps: float) -> ImageTexture:
	const SIDE: int = 64
	var noise := FastNoiseLite.new()
	noise.seed = 7
	noise.frequency = 0.05
	var img := Image.create(SIDE, SIDE, true, Image.FORMAT_RGBA8)
	for y in SIDE:
		for x in SIDE:
			var from: float = Vector2(x - SIDE * 0.5 + 0.5, y - SIDE * 0.5 + 0.5).length() / (SIDE * 0.5)
			var edge: float = from + noise.get_noise_2d(x, y) * lumps
			var solid: float = smoothstep(1.0, 0.15 if lumps > 0.0 else 0.7, edge) * smoothstep(1.0, 0.8, from)
			img.set_pixel(x, y, Color(1, 1, 1, solid))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _make_puff(stamp: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = stamp
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	return m


func _make_material(color: Color, emissive: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if emissive:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 3.0
	return m
