class_name WaterSheet
extends MeshInstance3D
## Agua que corre y no hace nada: una caída, un caño, el río. Corre hacia su +X local (una caída es una lámina con el +X
## hacia abajo: `fall`). Al caer Orme se pone turbia, como los canales.

## Si tiene canal, solo corre cuando el canal lleva agua.
var canal: Canal
var clean: Color = Canal.CLEAN
var _paint := ShaderMaterial.new()


func setup(size: Vector2, flow: float, color: Color = Canal.CLEAN) -> WaterSheet:
	clean = color
	var plane := PlaneMesh.new()
	plane.size = size
	mesh = plane
	_paint.shader = load("res://scenes/props/canal_water.gdshader")
	_paint.set_shader_parameter("world", load("res://assets/textures/surface_world.png"))
	_paint.set_shader_parameter("flow", flow)
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return self


## Una caída de `wide` por `tall` metros: `top`, el centro del borde de arriba; `out`, hacia dónde mira.
func fall(top: Vector3, wide: float, tall: float, out: Vector3) -> WaterSheet:
	setup(Vector2(tall, wide), 4.2, Canal.CLEAN.lightened(0.18))
	transform = Transform3D(Basis(Vector3.DOWN, out, Vector3.DOWN.cross(out)), top + Vector3.DOWN * tall * 0.5)
	return self


func _ready() -> void:
	Story.changed.connect(_sync)
	_sync()
	set_process(canal != null)


func _sync() -> void:
	_paint.set_shader_parameter("water", Canal.MUDDY if Story.heard(StoryMarks.BOSS_ORME) else clean)


func _process(_delta: float) -> void:
	visible = canal.level > 0.02
