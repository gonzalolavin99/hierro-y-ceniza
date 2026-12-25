class_name ZoneMood
extends Node
## Niebla y color del sol de cada zona del Paso de Hierro (docs/16_GUIA_DE_ESTILO.md §5, StylePalette.ZONES): la aldea
## gris y cálida, el bosque verde apagado y más cerrado, la fortaleza fría y azulada. Cambian poco a poco al
## caminar de una a otra, según dónde está Kael.

## Al sur de FOREST_Z empieza la aldea; al norte de FORTRESS_Z, la fortaleza (z baja hacia el norte).
const FOREST_Z: float = 20.0
const FORTRESS_Z: float = -52.0
## El sendero del atajo (al este) une la fortaleza con la aldea sin pasar por el bosque.
const PATH_X: float = 31.5
## Parte de la diferencia que recorre por segundo (unos 4 s en cambiar casi del todo).
const SPEED: float = 0.7

var zone: StringName = &"aldea"
var _environment: Environment
var _sun: DirectionalLight3D
var _player: Player
## Qué zona hay en cada sitio (recibe la posición, devuelve la zona). Cada nivel pone la suya; la del Paso, si no.
var finder: Callable = zone_at
## El cielo de ahora, camino del de la zona (StylePalette.SKIES).
var _sky: Array = []
## Las montañas del fondo, que toman el color de la niebla.
var mountains: MountainRing


func _ready() -> void:
	var world: Array[Node] = get_parent().get_parent().find_children("*", "WorldEnvironment", false, false)
	var suns: Array[Node] = get_parent().get_parent().find_children("*", "DirectionalLight3D", false, false)
	if world.is_empty() or suns.is_empty():
		set_process(false)
		return
	# Una copia: el recurso de la escena se comparte entre cargas.
	(world[0] as WorldEnvironment).environment = (world[0] as WorldEnvironment).environment.duplicate()
	_environment = (world[0] as WorldEnvironment).environment
	_sun = suns[0]


static func zone_at(at: Vector3) -> StringName:
	if at.z < FORTRESS_Z:
		return &"fortaleza"
	return &"bosque" if at.z < FOREST_Z and at.x < PATH_X else &"aldea"


func _process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
		if _player == null:
			return
		zone = finder.call(_player.global_position)
		_blend(1.0)  # Al cargar, ya con el color de la zona.
		return
	zone = finder.call(_player.global_position)
	_blend(1.0 - exp(-SPEED * delta))


func _blend(weight: float) -> void:
	var mood: Array = StylePalette.ZONES[zone]
	_environment.fog_light_color = _environment.fog_light_color.lerp(mood[0], weight)
	_environment.fog_density = lerpf(_environment.fog_density, mood[1], weight)
	_sun.light_color = _sun.light_color.lerp(mood[2], weight)
	if StylePalette.HOURS.has(zone):
		_turn_hour(StylePalette.HOURS[zone], weight)
	if mountains:
		var wanted: Array = StylePalette.SKIES[zone]
		if _sky.is_empty():
			_sky = wanted.duplicate()
		for i in wanted.size():
			_sky[i] = lerp(_sky[i], wanted[i], weight)
		mountains.tint(_environment.fog_light_color, _sky, _sun.light_color)


## La hora (docs/22 §2): el sol baja, sale la luna y vuelve a amanecer al ir de un tramo al siguiente.
func _turn_hour(hour: Array, weight: float) -> void:
	if _environment.ambient_light_source != Environment.AMBIENT_SOURCE_COLOR:
		_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		_environment.ambient_light_color = hour[3]
		_environment.ambient_light_energy = hour[4]
		_sun.rotation = Vector3(-deg_to_rad(hour[1]), deg_to_rad(hour[2]), 0.0)
	_environment.ambient_light_color = _environment.ambient_light_color.lerp(hour[3], weight)
	_environment.ambient_light_energy = lerpf(_environment.ambient_light_energy, hour[4], weight)
	_sun.light_energy = lerpf(_sun.light_energy, hour[0], weight)
	_sun.rotation = Vector3(lerp_angle(_sun.rotation.x, -deg_to_rad(hour[1]), weight), lerp_angle(_sun.rotation.y, deg_to_rad(hour[2]), weight), 0.0)
	if mountains:
		mountains.sun_way(_sun.basis.z)
