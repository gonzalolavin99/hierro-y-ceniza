class_name SealedLetter
extends HiddenCache
## Carta del Regente (guion §5, «Cartas del Regente en los campamentos»): tras cada jefe, un mensajero deja una junto a
## la fogata, clavada en un poste. No se ve al mensajero. Al recogerla se oye al Regente leerla y queda en el
## inventario. Frank no dice nada: se agarra a Kael. Le tiene miedo al sello.

## Marca de la historia que hace que llegue la carta.
@export var after: StringName = &""
## Evento de voz del Regente.
@export var reading: StringName = &""


func _ready() -> void:
	super()
	remove_from_group("hidden_caches")  # Está a la vista: Frank no la busca.
	revealed = true
	add_to_group("sealed_letters")


func is_here() -> bool:
	return super() and Story.heard(after)


func _sync() -> void:
	super()
	revealed = true


func _process(delta: float) -> void:
	visible = is_here()  # Llega en mitad de la partida, al caer el jefe.
	super(delta)


func _react(player: Player) -> void:
	Sfx.play(&"page", global_position + Vector3.UP)
	Voice.say(&"regent", reading)
	if player.frank and player.frank.mode == Frank.Mode.PERCHED:
		player.frank.gesture(Frank.Pose.CLING, 5.0)
		player.frank.advisor.keep_quiet(12.0)


func _build_visual() -> void:
	_piece(Vector3(0.09, 1.25, 0.09), Vector3(0.0, 0.62, 0.0), StylePalette.WOOD)
	_piece(Vector3(0.26, 0.34, 0.015), Vector3(0.0, 1.0, 0.055), StylePalette.BONE, 0.08)
	_piece(Vector3(0.24, 0.012, 0.02), Vector3(0.0, 1.05, 0.06), StylePalette.ASH, 0.08)
	_piece(Vector3(0.07, 0.07, 0.03), Vector3(0.0, 0.93, 0.065), StylePalette.SLATE_DARK, PI * 0.25)  # El sello.


func _piece(size: Vector3, at: Vector3, color: Color, tilt: float = 0.0) -> void:
	var piece := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	paint.roughness = 1.0
	box.material = paint
	piece.mesh = box
	piece.position = at
	piece.rotation.z = tilt
	_visual.add_child(piece)
