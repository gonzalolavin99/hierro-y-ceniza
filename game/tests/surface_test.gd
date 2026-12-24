extends Node
## Prueba automática de las superficies (Surface): cada color sabe de qué está hecho, el dato llega a la malla y las
## texturas están bien importadas (con sus versiones pequeñas, si no, de lejos "hierven").
## Ejecutar: Godot --headless --path game res://tests/surface_test.tscn

var _failures: int = 0


func _ready() -> void:
	const K := Surface.Kind
	for pair: Array in [[StylePalette.LEATHER, K.LEATHER], [StylePalette.SLATE, K.METAL], [StylePalette.STEEL, K.METAL], [StylePalette.RUST, K.CLOTH], [StylePalette.GREY_CLOTH, K.CLOTH]]:
		_check("Puesto, %s es %s" % [(pair[0] as Color).to_html(false), K.keys()[pair[1]]], Surface.worn(pair[0]) == pair[1])
	var tall := Vector3(1, 4, 1)
	for pair: Array in [[LevelLayout.WOOD, K.WOOD_UP], [LevelLayout.DIRT, K.EARTH], [LevelLayout.FOREST, K.MOSS], [LevelLayout.HOUSE, K.MASONRY], [LevelLayout.FORT, K.MASONRY],
			[LevelLayout.ROCK, K.STONE], [LevelLayout.CLIFF, K.STONE], [LevelLayout.SNOW, K.SNOW]]:
		_check("En el escenario, %s es %s" % [(pair[0] as Color).to_html(false), K.keys()[pair[1]]], Surface.world(pair[0], tall) == pair[1])
	_check("Una viga tumbada lleva la veta a lo largo", Surface.world(LevelLayout.WOOD, Vector3(4, 0.3, 0.3)) == K.WOOD_FLAT)
	var mesh: ArrayMesh = BlockBatch.merge([[BoxMesh.new(), Transform3D(), LevelLayout.FOREST]])
	var colors: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	_check("El dato va en el alfa del color", roundi(colors[0].a * 16.0) == K.MOSS and absf(colors[0].g - LevelLayout.FOREST.g) < 0.01)
	for file: String in ["worn", "world"]:
		var image: Image = (load("res://assets/textures/surface_%s.png" % file) as Texture2D).get_image()
		_check("La textura %s tiene versiones pequeñas y 4 canales" % file, image.has_mipmaps() and image.get_format() == Image.FORMAT_RGBA8)
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["OK" if ok else "FALLO", label])
	if not ok:
		_failures += 1
