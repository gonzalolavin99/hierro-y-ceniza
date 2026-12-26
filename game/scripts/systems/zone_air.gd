class_name ZoneAir
extends Node3D
## Lo que flota en el aire de cada zona del Paso de Hierro: en la aldea, ceniza de la ropa quemada; en el bosque,
## alguna hoja que cae; en la fortaleza, polvo que arrastra el viento. Poco y pequeño: es aire, no un efecto, y no
## tapa los avisos del combate. Va alrededor de la cámara y cambia al pasar de una zona a otra (ZoneMood).

## [cuántas, tamaño (m), color, viento (m/s), caída (m/s)]
const KINDS: Dictionary[StringName, Array] = {
	&"aldea": [46, Vector3(0.028, 0.004, 0.022), Color("9a958c"), Vector3(0.5, 0.0, 0.2), 0.35],
	&"bosque": [14, Vector3(0.07, 0.004, 0.045), Color("7a6a3f"), Vector3(0.4, 0.0, 0.3), 0.8],
	&"fortaleza": [40, Vector3(0.016, 0.004, 0.016), Color("8c8a84"), Vector3(1.8, 0.0, 0.5), 0.12],
	&"montana": [170, Vector3(0.045, 0.045, 0.045), Color("d5d9dc"), Vector3(0.9, 0.0, 0.3), 0.7],
	&"refugio": [100, Vector3(0.045, 0.045, 0.045), Color("d5d9dc"), Vector3(0.2, 0.0, 0.1), 0.5],
	&"ciudad": [16, Vector3(0.05, 0.004, 0.035), Color("8f8250"), Vector3(0.5, 0.0, 0.3), 0.55],  # Hojas de tilo.
	&"presa": [60, Vector3(0.018, 0.018, 0.018), Color("aab6ba"), Vector3(1.2, 0.0, 0.3), 0.15],  # Agua en el aire.
	&"frontera": [30, Vector3(0.02, 0.004, 0.02), Color("8a857b"), Vector3(1.3, 0.0, 0.3), 0.2],  # Polvo del camino.
	&"alto": [30, Vector3(0.02, 0.004, 0.02), Color("8a857b"), Vector3(1.3, 0.0, 0.3), 0.2],
	&"pinar": [14, Vector3(0.07, 0.004, 0.045), Color("5d5a45"), Vector3(0.4, 0.0, 0.3), 0.8],
	&"vela": [14, Vector3(0.02, 0.004, 0.02), Color("6d7484"), Vector3(0.9, 0.0, 0.3), 0.2],
	&"patio": [18, Vector3(0.02, 0.004, 0.02), Color("a59d8e"), Vector3(0.8, 0.0, 0.2), 0.2],
	&"amanecer": [18, Vector3(0.02, 0.004, 0.02), Color("d0b48c"), Vector3(0.8, 0.0, 0.2), 0.2],
	&"abrigo": [12, Vector3(0.02, 0.004, 0.02), Color("a59d8e"), Vector3(0.3, 0.0, 0.1), 0.2],
	&"atalaya": [230, Vector3(0.04, 0.04, 0.04), Color("cfd4d8"), Vector3(2.6, 0.0, 0.8), 0.6],
}
const BOX: Vector3 = Vector3(11.0, 5.0, 11.0)
const LIFE: float = 7.0

var mood: ZoneMood
## Las zonas de este nivel (de KINDS). En la montaña cae nieve: floja en el pueblo, con viento en la Atalaya.
var zones: Array[StringName] = [&"aldea", &"bosque", &"fortaleza"]
var clouds: Dictionary[StringName, CPUParticles3D] = {}


func _ready() -> void:
	top_level = true
	for zone in zones:
		clouds[zone] = _cloud(KINDS[zone])
		add_child(clouds[zone])


func _process(_delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null or mood == null:
		return
	global_position = camera.global_position
	for zone in clouds:
		var here: bool = zone == mood.zone
		if clouds[zone].emitting != here:  # Al apagarse, lo que ya flota termina de caer.
			clouds[zone].emitting = here


static func _cloud(kind: Array) -> CPUParticles3D:
	var cloud := CPUParticles3D.new()
	cloud.amount = kind[0]
	cloud.lifetime = LIFE
	cloud.preprocess = LIFE
	cloud.emitting = false
	cloud.local_coords = false
	cloud.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	cloud.emission_box_extents = BOX
	var drift: Vector3 = kind[3] + Vector3.DOWN * float(kind[4])
	cloud.direction = drift.normalized()
	cloud.spread = 22.0
	cloud.gravity = Vector3.ZERO
	cloud.initial_velocity_min = drift.length() * 0.6
	cloud.initial_velocity_max = drift.length() * 1.3
	cloud.particle_flag_rotate_y = true
	cloud.angle_max = 360.0
	cloud.angular_velocity_min = -60.0
	cloud.angular_velocity_max = 60.0
	cloud.scale_amount_min = 0.6
	cloud.scale_amount_max = 1.3
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if (kind[1] as Vector3).y > 0.01:
		cloud.mesh = _speck((kind[1] as Vector3).x, kind[2])
		return cloud
	var flake := BoxMesh.new()
	flake.size = kind[1]
	var material := StandardMaterial3D.new()
	material.albedo_color = kind[2]
	material.roughness = 1.0
	flake.material = material
	cloud.mesh = flake
	return cloud


## Un copo o una gota: una motita redonda y blanda, siempre de cara (de cerca, los cubitos se notaban).
static func _speck(size: float, color: Color) -> QuadMesh:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.75), Color(1, 1, 1, 0.0)])
	var dot := GradientTexture2D.new()
	dot.gradient = fade
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(0.5, 0.0)
	dot.width = 32
	dot.height = 32
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.albedo_texture = dot
	material.albedo_color = color
	material.proximity_fade_enabled = false
	material.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA  # El que casi roza la cámara no tapa nada.
	material.distance_fade_min_distance = 0.6
	material.distance_fade_max_distance = 1.8
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * size * 1.35
	quad.material = material
	return quad
