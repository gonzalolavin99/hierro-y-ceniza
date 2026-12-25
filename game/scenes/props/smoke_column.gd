class_name SmokeColumn
extends CPUParticles3D
## Humo de una hoguera: sube, se ensancha, se inclina con el viento y se deshace. Se ve desde lejos (orienta) sin
## parecer nada raro: es gris, lento y nace de un fuego (docs/16: que nadie confunda un efecto con magia).

const COLOR := Color(0.42, 0.41, 0.4)

static var _material: StandardMaterial3D


## `height`: hasta dónde llega (m). `puffs`: cuántas bocanadas a la vez.
func setup(height: float = 14.0, puffs: int = 30) -> SmokeColumn:
	name = "SmokeColumn"
	amount = puffs
	lifetime = height / 1.7
	preprocess = lifetime
	randomness = 0.3
	direction = Vector3(0.22, 1.0, 0.1)
	spread = 6.0
	gravity = Vector3(0.09, 0.0, 0.04)
	initial_velocity_min = 1.4
	initial_velocity_max = 1.9
	emission_shape = EMISSION_SHAPE_SPHERE
	emission_sphere_radius = 0.35
	angle_max = 360.0
	angular_velocity_min = -12.0
	angular_velocity_max = 12.0
	scale_amount_min = 0.8
	scale_amount_max = 1.2
	var grow := Curve.new()
	grow.max_value = 9.0
	grow.add_point(Vector2(0.0, 1.5))
	grow.add_point(Vector2(1.0, 8.0))
	scale_amount_curve = grow
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.12, 0.55, 1.0])
	fade.colors = PackedColorArray([Color(COLOR, 0.0), Color(COLOR.darkened(0.3), 0.6), Color(COLOR, 0.38), Color(COLOR.lightened(0.2), 0.0)])
	color_ramp = fade
	var quad := QuadMesh.new()
	quad.material = _puff_material()
	mesh = quad
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visibility_aabb = AABB(Vector3(-6.0, -1.0, -6.0), Vector3(16.0, height + 6.0, 14.0))
	return self


static func _puff_material() -> StandardMaterial3D:
	if _material:
		return _material
	var soft := Gradient.new()
	soft.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	soft.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0.0)])
	var texture := GradientTexture2D.new()
	texture.width = 64
	texture.height = 64
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	texture.gradient = soft
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_material.billboard_keep_scale = true  # Sin esto, las bocanadas no crecen: se quedan en motas.
	_material.vertex_color_use_as_albedo = true
	_material.albedo_texture = texture
	_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return _material
