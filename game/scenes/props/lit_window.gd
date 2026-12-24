class_name LitWindow
extends MeshInstance3D
## La luz de una vela detrás de una ventana: en esa casa hay alguien. Si un soldado da la alarma cerca, la apagan
## (a la vez que callan las voces: Ambience) y la vuelven a encender cuando pasa.

const GLOW := Color("c9863f")
const ENERGY: float = 0.75
const FADE_OUT: float = 6.0
const FADE_IN: float = 0.5

var ambience: Ambience
var level: float = 1.0
var _material := StandardMaterial3D.new()
var _time: float = 0.0


func setup(size: Vector3, from: Ambience) -> LitWindow:
	ambience = from
	var box := BoxMesh.new()
	box.size = size
	mesh = box
	_material.albedo_color = GLOW.darkened(0.8)
	_material.emission_enabled = true
	_material.emission = GLOW
	_material.emission_energy_multiplier = ENERGY
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if from:  # Solo las que obedecen a la alarma.
		add_to_group("lit_windows")
	return self


func _ready() -> void:
	_time = position.x + position.z * 2.0


func _process(delta: float) -> void:
	_time += delta
	var hushed: bool = ambience != null and ambience.is_hushed()
	level = move_toward(level, 0.0 if hushed else 1.0, delta * (FADE_OUT if hushed else FADE_IN))
	_material.emission_energy_multiplier = ENERGY * level * (0.92 + 0.08 * sin(_time * 5.0) * sin(_time * 1.7))
