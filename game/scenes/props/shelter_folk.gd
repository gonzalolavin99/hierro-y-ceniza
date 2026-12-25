class_name ShelterFolk
extends Node3D
## La gente del Abrigo, detrás de la empalizada de Aren (Acto IV, docs/20 §2): enfermos que se están curando y quien los
## cuida. Es lo contrario de lo que Kael ha visto en todas partes: aquí nadie huye de él ni se aparta. Cinco hablan, una vez.

## [dónde está, hacia dónde mira, evento, túnica, bufanda, tamaño, objeto, gesto].
const PEOPLE: Array = [
	[Vector3(6.0, 0.0, 210.3), Vector3(6.0, 0.0, 207.0), &"shelter_healer", StylePalette.BONE, StylePalette.STEEL, 1.0, &"", &""],
	[Vector3(-7.6, 0.0, 206.0), Vector3(0.0, 0.0, 205.0), &"shelter_carter", StylePalette.LEATHER, StylePalette.STRAW, 1.02, &"", &"sit"],
	[Vector3(3.6, 0.0, 208.2), Vector3(0.0, 0.0, 204.0), &"shelter_girl", StylePalette.STEEL, StylePalette.BONE, 0.64, &"", &""],
	[Vector3(3.4, 0.0, 219.0), Vector3(0.0, 0.0, 216.0), &"shelter_river", StylePalette.EARTH, StylePalette.MOSS, 0.97, &"bucket", &""],
	[Vector3(-6.6, 0.0, 222.4), Vector3(0.0, 0.0, 220.0), &"shelter_scribe", StylePalette.SLATE, StylePalette.ASH, 0.98, &"", &"sit"],
	# Los que solo están.
	[Vector3(-8.2, 0.0, 208.6), Vector3(-4.0, 0.0, 206.0), &"", StylePalette.MOSS, StylePalette.BONE, 0.96, &"", &"sit"],
	[Vector3(-13.4, 0.0, 215.4), Vector3(-6.0, 0.0, 216.0), &"", StylePalette.EARTH, StylePalette.STRAW, 1.0, &"", &"sit"],
	[Vector3(-7.4, 0.0, 215.2), Vector3(-13.0, 0.0, 215.4), &"", StylePalette.BONE, StylePalette.SLATE, 0.98, &"", &""],
	[Vector3(9.0, 0.0, 216.4), Vector3(4.0, 0.0, 214.0), &"", StylePalette.LEATHER, StylePalette.BONE, 1.0, &"", &"sit"],
	[Vector3(9.2, 0.0, 227.0), Vector3(3.0, 0.0, 226.0), &"", StylePalette.SLATE, StylePalette.STRAW, 0.95, &"", &"sit"],
	[Vector3(-8.4, 0.0, 230.2), Vector3(-8.4, 0.0, 233.0), &"", StylePalette.STRAW, StylePalette.EARTH, 0.98, &"", &""],
	[Vector3(9.4, 0.0, 210.4), Vector3(6.0, 0.0, 209.0), &"", StylePalette.MOSS, StylePalette.ASH, 1.03, &"bucket", &""],
]

var people: Array[Villager] = []


func _ready() -> void:
	add_to_group("shelter_folk")
	for person: Array in PEOPLE:
		var to: Vector3 = person[1] - person[0]
		var villager := Villager.new()
		villager.event = person[2]
		villager.after = StoryMarks.CAPITAL_REGISTER if person[2] == &"shelter_scribe" else &""
		villager.bold = true
		villager.robe = person[3]
		villager.scarf = person[4]
		villager.size = person[5]
		villager.prop = person[6]
		villager.gesture = person[7]
		villager.position = Relief.to_world(person[0])
		villager.rotation.y = atan2(to.x, to.z)
		add_child(villager)
		people.append(villager)
	for person: Array in PEOPLE:
		if person[7] == &"sit":
			var stool := MeshInstance3D.new()
			var trunk := CylinderMesh.new()
			trunk.top_radius = 0.22
			trunk.bottom_radius = 0.25
			trunk.height = 0.4
			trunk.radial_segments = 9
			trunk.rings = 1
			trunk.material = StylePalette.material(StylePalette.WOOD)
			stool.mesh = trunk
			stool.position = Relief.to_world(person[0]) + Vector3.UP * 0.2
			add_child(stool)
