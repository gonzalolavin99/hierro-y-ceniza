class_name PlazaFolk
extends Node3D
## La gente de la Plaza de los Pozos (Acto III, docs/19 §5 C): hace cola con cubos ante el único pozo abierto, y se aparta
## de Kael. Tres hablan, una vez cada uno, y dicen otra cosa cuando Orme ya no está. Entonces, al descansar, la cola se
## deshace: quedan los tres, cada uno por su lado, y nadie saca agua. Nadie pelea ni se le puede hacer daño.

## [dónde está, hacia dónde mira, evento, color, bufanda, tamaño, objeto, dónde queda después (INF = ya no está)].
const PEOPLE: Array = [
	[Vector3(4.6, 0.0, 109.9), Vector3(4.5, 0.0, 112.0), &"river_queue_1", StylePalette.LEATHER, StylePalette.BONE, 1.0, &"bucket", Vector3(6.6, 0.0, 110.8)],
	[Vector3(5.6, 0.0, 108.6), Vector3(4.6, 0.0, 109.9), &"river_queue_2", StylePalette.SLATE, StylePalette.ASH, 0.96, &"bucket", Vector3(12.6, 0.0, 121.0)],
	[Vector3(6.7, 0.0, 107.4), Vector3(5.6, 0.0, 108.6), &"", StylePalette.MOSS, StylePalette.WOOD, 1.03, &"bucket", Vector3.INF],
	[Vector3(8.0, 0.0, 106.4), Vector3(6.7, 0.0, 107.4), &"", StylePalette.EARTH, StylePalette.MOSS, 0.98, &"bucket", Vector3.INF],
	[Vector3(8.7, 0.0, 105.7), Vector3(6.7, 0.0, 107.4), &"", StylePalette.ASH, StylePalette.STRAW, 0.64, &"", Vector3.INF],
	[Vector3(-3.4, 0.0, 119.6), Vector3(-5.5, 0.0, 121.0), &"river_queue_3", StylePalette.EARTH, StylePalette.BONE, 0.92, &"", Vector3(-3.4, 0.0, 119.6)],
]

var people: Array[Villager] = []
## La cola ya se ha deshecho.
var scattered: bool = false


func _ready() -> void:
	add_to_group("plaza_folk")
	for person: Array in PEOPLE:
		var villager := Villager.new()
		villager.event = person[2]
		villager.after = StoryMarks.BOSS_ORME
		villager.shy = true
		villager.robe = person[3]
		villager.scarf = person[4]
		villager.size = person[5]
		villager.prop = person[6]
		villager.position = Relief.to_world(person[0])
		villager.rotation.y = _facing(person[0], person[1])
		add_child(villager)
		people.append(villager)
	add_to_group("world_changers")
	on_world_reset.call_deferred()


## Al descansar, morir o cargar la partida. Hasta entonces la cola sigue ahí, esperando.
func on_world_reset() -> void:
	scattered = Story.heard(StoryMarks.BOSS_ORME)
	for i in people.size():
		var person: Array = PEOPLE[i]
		var after: Vector3 = person[7]
		var here: bool = not scattered or after != Vector3.INF
		people[i].visible = here
		people[i].set_solid(here)
		var at: Vector3 = after if scattered and here else person[0]
		people[i].walk_to(Relief.to_world(at), _facing(at, person[1]))


static func _facing(from: Vector3, to: Vector3) -> float:
	return atan2(to.x - from.x, to.z - from.z)
