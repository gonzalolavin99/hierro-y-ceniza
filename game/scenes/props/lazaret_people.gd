class_name LazaretPeople
extends Node3D
## Los enfermos del lazareto: al caer Bram salen por la puerta, despacio y en fila, cruzan el portón y bajan hacia
## el valle ("Salió gente. Él no preguntó quiénes eran."; docs/11_GUION.md, Bram). No hablan ni pelean; miran a Kael
## al pasar. No se guarda: en una partida cargada ya se fueron. Al final del camino desaparecen cuando Kael no está cerca.

## Camino en el mundo, de dentro del lazareto al pie de la rampa de la fortaleza.
const WAY: PackedVector3Array = [Vector3(-20, 4, -130.2), Vector3(-20, 4, -124.6), Vector3(-17.5, 4, -116), Vector3(-16, 4, -104),
	Vector3(-2, 4, -88), Vector3(0, 4, -68), Vector3(0, 0, -50)]
const SPEED: float = 1.1
## Esperan a que las puertas estén abiertas.
const FIRST_DELAY: float = 2.0
const GONE_DISTANCE: float = 25.0
## Cada uno: cuándo sale (s tras el primero), hacia qué lado se aparta de la fila (m), tamaño y ropa.
const PEOPLE: Array[Array] = [
	[0.0, 0.0, 0.97, StylePalette.BONE], [1.9, 0.5, 0.9, StylePalette.EARTH],
	[2.5, -0.25, 0.62, StylePalette.ASH], [5.0, 0.2, 1.0, StylePalette.STONE],
]

var people: Array[Villager] = []
var _time: float = 0.0
var _player: Player


func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	_player = get_tree().get_first_node_in_group("player") as Player


func _physics_process(delta: float) -> void:
	_time += delta
	for i in PEOPLE.size():
		var walked: float = (_time - FIRST_DELAY - float(PEOPLE[i][0])) * SPEED
		if walked < 0.0:
			continue
		if i >= people.size():
			_come_out(i)
		if is_instance_valid(people[i]):
			_walk(people[i], walked, float(PEOPLE[i][1]))
	if people.size() == PEOPLE.size() and not people.any(func(p: Variant) -> bool: return is_instance_valid(p)):
		queue_free()


func _come_out(i: int) -> void:
	var person := Villager.new()
	person.size = PEOPLE[i][2]
	person.robe = PEOPLE[i][3]
	person.position = Relief.to_world(WAY[0])
	add_child(person)
	person.set_solid(false)  # Que no empujen a Kael ni se atasquen con él.
	people.append(person)


## Lo coloca a `walked` metros del principio del camino.
func _walk(person: Villager, walked: float, aside: float) -> void:
	var left: float = walked
	for i in WAY.size() - 1:
		var step: Vector3 = WAY[i + 1] - WAY[i]
		if left <= step.length():
			var direction: Vector3 = step.normalized()
			var side := Vector3(-direction.z, 0.0, direction.x).normalized() * aside
			var sway: float = absf(sin(walked * 2.6)) * 0.03  # El paso.
			var facing: float = atan2(direction.x, direction.z)
			person.walk_to(Relief.to_world(WAY[i] + direction * left) + side * minf(walked, 1.0) + Vector3.UP * sway,
					lerp_angle(person.rotation.y, facing, 0.06) if walked > 0.2 else facing)
			return
		left -= step.length()
	if _player == null or person.global_position.distance_to(_player.global_position) > GONE_DISTANCE:
		person.queue_free()
