class_name EndingScene
extends StagedScene
## Lo común a los dos finales (Acto IV, docs/20 §8): el camino de la frontera, el salón del prólogo —ahora vacío— y la
## fogata, donde se ve por primera vez la cara del anciano y la del niño. Después, los créditos. Sin música épica.

const ROAD_AT: Vector3 = Vector3(400.0, 0.0, 0.0)
const ELDER_SEAT: Vector3 = Vector3(1.15, 0.0, 0.55)
const CHILD_SEAT: Vector3 = Vector3(-1.0, 0.0, 0.35)
const CHILD_SIZE: float = 0.62
## Altura de los ojos, sentados.
const ELDER_EYES: float = 1.13
const CHILD_EYES: float = 0.72
const DAY: Color = Color(0.62, 0.62, 0.6)
const NIGHT: Color = Color(0.015, 0.012, 0.012)

## Para las pruebas: al terminar no cambia de escena.
static var stay: bool = false

var _sun: DirectionalLight3D
var _elder: Mannequin
var _child: Mannequin


func _build() -> void:
	_sun = DirectionalLight3D.new()
	_sun.light_color = Color(1.0, 0.95, 0.86)
	_sun.light_energy = 1.1
	_sun.rotation_degrees = Vector3(-38.0, 40.0, 0.0)
	_sun.shadow_enabled = true
	_sun.visible = false
	_world.add_child(_sun)
	_build_fire_set()
	_build_hall_set()
	_build_road()
	_elder = _sitter(ELDER_SEAT, 1.0, &"old_kael", true)
	_elder.name = "Elder"
	_child = _sitter(CHILD_SEAT, CHILD_SIZE, &"child", false)
	_child.name = "Child"


## De día (el camino, el lazareto) o a oscuras (la fogata, el salón).
func _daylight(on: bool, fog: float = 0.007) -> void:
	_sun.visible = on
	_env.background_color = DAY if on else NIGHT
	_env.fog_light_color = DAY if on else Color(0.06, 0.05, 0.05)
	_env.fog_density = fog if on else 0.03
	_env.ambient_light_color = Color(0.66, 0.69, 0.76) if on else Color(0.5, 0.45, 0.4)
	_env.ambient_light_energy = 0.7 if on else 0.5


## A los créditos, sin volver al nivel.
func _leave() -> void:
	_black.color.a = 1.0
	_viewport.get_parent().visible = false
	get_tree().paused = false
	if not stay:
		get_tree().change_scene_to_file(GameInfo.CREDITS_SCENE)
	queue_free()


# --- La fogata ---------------------------------------------------------------------------------------

## El fuego y los dos, de espaldas y a lo lejos; luego la cara de él.
func _to_the_fire() -> bool:
	return await _cut_to(&"fire", func() -> void:
		_daylight(false)
		_place_camera(FIRE_AT + Vector3(3.4, 1.7, 3.6), FIRE_AT + Vector3(0.0, 0.6, 0.0))
		_push_camera(FIRE_AT + Vector3(2.4, 1.3, 2.9), 12.0), 1.4, 1.6)


func _elder_face() -> void:
	shot = &"elder"
	_portrait(_elder, ELDER_EYES, 1.35)


func _child_face() -> void:
	shot = &"child"
	_portrait(_child, CHILD_EYES, 1.15)


func _portrait(body: Mannequin, eyes: float, distance: float) -> void:
	var head: Vector3 = body.global_position + Vector3.UP * eyes
	var front: Vector3 = (-body.global_basis.z).normalized()
	var side: Vector3 = front.cross(Vector3.UP) * (1.0 if body == _child else -1.0)
	_place_camera(head + front * distance * 0.8 + side * distance * 0.6 + Vector3.UP * 0.08, head)
	_push_camera(head + front * distance * 0.68 + side * distance * 0.52 + Vector3.UP * 0.05, 9.0, head)


## Alguien sentado en un tronco, mirando al fuego.
func _sitter(at: Vector3, size: float, look: StringName, ribbon: bool) -> Mannequin:
	var body := _person(FIRE_AT + at, FIRE_AT, StylePalette.STONE, size, false, Mannequin.Weapon.NONE, ribbon, look)
	body.at_ease(&"sit")
	_stump(FIRE_AT + at + (at * Vector3(1, 0, 1)).normalized() * 0.16 * size, 0.42 * size)
	return body


# --- El cuarto de Lira ---------------------------------------------------------------------------------

## El mismo cuarto del prólogo, con la cama hecha: solo la luz de la ventana.
func _build_home(at: Vector3) -> void:
	_place_set(SceneSet.home, at)
	_glow(at + Vector3(-1.3, 1.7, -1.89), Vector3(0.8, 0.96, 0.02), Color(0.62, 0.66, 0.72), 0.7)
	_lamp(at + Vector3(-1.0, 2.2, -0.9), 1.3, 6.0, Color(0.68, 0.76, 0.92))


# --- El camino de la frontera ------------------------------------------------------------------------

## La puerta que guardaba Aren, abierta: a este lado (z > 0) el camino; al otro, el Abrigo.
func _build_road() -> void:
	_place_set(SceneSet.frontier, ROAD_AT)
