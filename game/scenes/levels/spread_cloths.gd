class_name SpreadCloths
extends LevelLayout
## Telas grises nuevas en la aldea del Paso (guion §4, Bram): si Kael abrió el lazareto, la próxima vez que descanse o
## muera hay tres casas más marcadas. Nadie lo comenta. Si dejó la llave, no aparecen.

## Las casas que estaban limpias: [sitio, giro], como en IronPassLayout.
const HOUSES: Array = [[Vector3(-25.0, 0.0, 50.0), 0.2], [Vector3(13.0, 0.0, 66.0), 0.15], [Vector3(13.0, 0.0, 33.0), -0.2]]


func _ready() -> void:
	add_to_group("world_changers")
	_batch.relief = Relief.current
	for house: Array in HOUSES:
		var at: Vector3 = house[0]
		var basis := Basis(Vector3.UP, house[1])
		var face: float = -1.0 if at.x > 0.0 else 1.0
		_cloth(at + basis * Vector3(face * 3.12, 1.1, 0.0), Vector3(0.05, 2.2, 1.4), basis if face > 0.0 else basis * Basis(Vector3.UP, PI))
	_batch.build(self)
	Story.changed.connect(on_world_reset)
	on_world_reset()


func _exit_tree() -> void:
	pass  # Las pisadas y el sueño de los enemigos son cosa del nivel.


func on_world_reset() -> void:
	visible = LazaretDoor.is_open()
