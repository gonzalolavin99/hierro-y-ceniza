extends Node
## Efectos del combate: congelado breve del impacto (hitstop), chispas y temblor de cámara.
## Las chispas son físicas (metal contra metal), nada de efectos "mágicos".

signal camera_shake_requested(strength: float)

const SPARK_COLOR: Color = Color(1.0, 0.75, 0.3)
const BLOOD_COLOR: Color = Color(0.35, 0.03, 0.02)

## 0 = sin sangre (solo chispas), 1 = mínima estilo Sekiro.
var blood_level: int = 1

var _hitstop_until: int = 0
## Cámara lenta (golpe mortal a un jefe): hasta cuándo, cuánto dura y a qué velocidad.
var _slow_until: int = 0
var _slow_msec: float = 1.0
var _slow_scale: float = 1.0
var _spark_material: StandardMaterial3D
var _blood_material: StandardMaterial3D
var _fire_material: StandardMaterial3D
var _soot_material: StandardMaterial3D
var _dust_material: StandardMaterial3D
var _stone_dust_material: StandardMaterial3D
var _leaf_material: StandardMaterial3D
var _particle_mesh: BoxMesh


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_spark_material = _make_material(SPARK_COLOR, true)
	_blood_material = _make_material(BLOOD_COLOR, false)
	_fire_material = _make_material(Color(1.0, 0.45, 0.1), true)
	_soot_material = _make_material(Color(0.12, 0.11, 0.1), false)
	_dust_material = _make_material(Color(0.42, 0.38, 0.33), false)
	_stone_dust_material = _make_material(StylePalette.ASH.darkened(0.25), false)
	_leaf_material = _make_material(StylePalette.MOSS, false)
	_particle_mesh = BoxMesh.new()
	_particle_mesh.size = Vector3(0.03, 0.03, 0.12)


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
	_burst(at + Vector3.UP * 0.4, 14, 1.6, _soot_material, 1.4, -1.0, 4.0)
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
	_burst(at, int(26 * strength), 3.6 * strength, _dust_material, 0.8, 4.0, 3.2)


## Tierra o polvo que levanta un pie al correr, rodar o caer. Poco y bajo: se nota sin mirar.
func scuff(at: Vector3, surface: StringName, amount: int = 4) -> void:
	var material: StandardMaterial3D = {&"stone": _stone_dust_material, &"grass": _leaf_material}.get(surface, _dust_material)
	_burst(at + Vector3.UP * 0.04, amount, 1.1, material, 0.45, 3.5, 1.5)


func blood(at: Vector3) -> void:
	if blood_level <= 0:
		return
	_burst(at, 6, 2.5, _blood_material, 0.35, 14.0)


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


func _make_material(color: Color, emissive: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if emissive:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 3.0
	return m
