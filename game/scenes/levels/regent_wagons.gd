class_name RegentWagons
extends LevelLayout
## Los carros del Regente en la calle de Alto Refugio (Acto II): no están hasta que cae Ilse. Es lo que pasa cuando ya
## nadie vigila el camino; el juego no lo comenta, solo lo hacen Dov y la gente tras las puertas.

## [sitio, giro], respecto al nodo.
const WAGONS: Array = [[Vector3(0.0, 0.0, 0.0), 0.12], [Vector3(-0.5, 0.0, -5.4), -0.08], [Vector3(0.3, 0.0, -10.6), 0.2]]


func _ready() -> void:
	world = StaticBody3D.new()
	add_child(world)
	for wagon: Array in WAGONS:
		var at: Vector3 = wagon[0]
		PassDressing.cart(self, at, wagon[1])
		PassDressing.crate(self, at + Vector3(-1.5, 0.0, 0.6), wagon[1] + 0.3, 0.7)
	_batch.build(self)
	_sync()


func _exit_tree() -> void:
	pass  # Las pisadas y el sueño de los enemigos son cosa del nivel, no de los carros.


func _process(_delta: float) -> void:
	if visible != has_come():
		_sync()


static func has_come() -> bool:
	return Story.heard(StoryMarks.BOSS_ILSE)


func _sync() -> void:
	visible = has_come()
	world.collision_layer = 1 if visible else 0
