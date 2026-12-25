class_name Waterfall
extends Node3D
## Una cascada: la lámina que sale de la roca y cae en arco, la espuma del pie y la bruma que levanta. Solo adorna, y se oye.

const ROWS: int = 14
const COLUMNS: int = 4


## Cae de este nodo hacia abajo `tall` metros, saliendo hacia su +Z.
func setup(wide: float, tall: float, throw: float = 1.6, mist: bool = true) -> Waterfall:
	name = "Waterfall"
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in ROWS:
		for column in COLUMNS:
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var u: float = float(column + corner.x) / COLUMNS
				var v: float = float(row + corner.y) / ROWS
				var spread: float = wide * (1.0 + 0.35 * v)
				tool.set_uv(Vector2(u, v))
				tool.set_normal(Vector3(0.0, 0.35, 1.0).normalized())
				tool.add_vertex(Vector3((u - 0.5) * spread, -tall * v * v * 0.85 - tall * v * 0.15, throw * (1.0 - (1.0 - v) * (1.0 - v)) - 0.3 * cos((u - 0.5) * PI) * v))
	var paint := ShaderMaterial.new()
	paint.shader = load("res://scenes/props/waterfall.gdshader")
	paint.set_shader_parameter("world", load("res://assets/textures/surface_world.png"))
	paint.set_shader_parameter("tall", tall)
	paint.set_shader_parameter("wide", wide)
	var sheet := MeshInstance3D.new()
	sheet.mesh = tool.commit()
	sheet.material_override = paint
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sheet)
	var roar := AudioStreamPlayer3D.new()  # Su ruido: grave de lejos, con salpicaduras de cerca.
	roar.name = "Roar"
	roar.bus = AudioMix.AMBIENT
	roar.stream = Ambience._loop(Ambience.DIR + "falls_loop.wav")
	roar.volume_db = -5.0 + minf(wide, 6.0)
	roar.unit_size = 5.0
	roar.max_distance = 55.0
	roar.autoplay = true
	roar.position = Vector3(0.0, -tall * 0.8, throw)
	add_child(roar)
	if mist:
		var spray := CPUParticles3D.new()
		spray.amount = 14
		spray.lifetime = 3.2
		spray.preprocess = 3.2
		spray.position = Vector3(0.0, -tall + 0.4, throw)
		spray.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		spray.emission_box_extents = Vector3(wide * 0.6, 0.2, 0.5)
		spray.direction = Vector3(0.0, 0.7, 1.0)
		spray.spread = 40.0
		spray.gravity = Vector3(0.0, -0.05, 0.0)
		spray.initial_velocity_min = 0.3
		spray.initial_velocity_max = 0.9
		spray.scale_amount_min = wide * 0.5
		spray.scale_amount_max = wide * 1.0
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
		fade.colors = PackedColorArray([Color(0.88, 0.91, 0.93, 0.0), Color(0.88, 0.91, 0.93, 0.2), Color(0.88, 0.91, 0.93, 0.0)])
		spray.color_ramp = fade
		var quad := QuadMesh.new()
		quad.material = SmokeColumn._puff_material()
		spray.mesh = quad
		spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(spray)
	return self
