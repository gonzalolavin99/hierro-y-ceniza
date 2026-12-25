class_name RiverNotaries
extends LevelLayout
## Los hombres del Regente en la Plaza de los Pozos (Acto III, docs/19 §8). Llegan al descansar tras vencer a Orme: dos
## carros, una mesa y tres notarios que apuntan qué casas quedan vacías; en esas puertas dejan una hoja clavada. No traen
## médicos, y el juego no lo comenta. Si en la montaña Kael le dijo la verdad a Dov, Dov está aquí, mirando los carros.

const WAGONS: Array = [[Vector3(-13.2, 0.0, 114.2), 0.1], [Vector3(-12.8, 0.0, 118.4), -0.12]]
const DESK_AT: Vector3 = Vector3(-9.6, 0.0, 115.6)
## Puertas ya apuntadas (sitio de la hoja): las dos casas del norte.
const SHEETS: PackedVector3Array = [Vector3(-14.74, 1.55, 106.2), Vector3(14.74, 1.55, 107.2)]
## [dónde está, hacia dónde mira, evento].
const MEN: Array = [
	[Vector3(-10.5, 0.0, 115.6), Vector3(-8.0, 0.0, 115.2), &"river_notary"],
	[Vector3(-13.7, 0.0, 106.6), Vector3(-15.0, 0.0, 106.2), &""],
	[Vector3(13.7, 0.0, 107.0), Vector3(15.0, 0.0, 107.2), &""],
]
const DOV_AT: Vector3 = Vector3(-10.6, 0.0, 112.4)
const TALK_RANGE: float = 4.0
const DOV_EVENT: StringName = &"river_1"

var men: Array[Villager] = []
var dov: Mannequin
## Ya han llegado.
var here: bool = false
var _dov_wall: StaticBody3D
var _player: Player


func _ready() -> void:
	add_to_group("river_notaries")
	add_to_group("world_changers")
	world = StaticBody3D.new()
	add_child(world)
	relief = Relief.current
	_batch.relief = relief
	_occluders.relief = relief
	for wagon: Array in WAGONS:
		PassDressing.cart(self, wagon[0], wagon[1])
		PassDressing.crate(self, wagon[0] + Vector3(-1.6, 0.0, 0.5), wagon[1] + 0.3, 0.7)
	_box(DESK_AT + Vector3.UP * 0.78, Vector3(0.75, 0.07, 1.5), StylePalette.WOOD)
	for z: float in [-0.65, 0.65]:
		_box(DESK_AT + Vector3(0.0, 0.38, z), Vector3(0.6, 0.76, 0.08), StylePalette.WOOD)
	for i in 3:  # Los legajos.
		_box(DESK_AT + Vector3(0.05, 0.86 + i * 0.05, -0.45), Vector3(0.3, 0.045, 0.22), StylePalette.BONE.darkened(i * 0.08), false, Basis(Vector3.UP, i * 0.35))
	for at in SHEETS:
		_box(at, Vector3(0.03, 0.34, 0.26), StylePalette.BONE, false)
	_batch.build(self)
	for man: Array in MEN:
		var notary := Villager.new()
		notary.event = man[2]
		notary.after = &""  # Dice siempre lo mismo.
		notary.robe = StylePalette.SLATE
		notary.scarf = StylePalette.LEATHER
		notary.prop = &"ledger"
		notary.position = man[0]
		notary.rotation.y = PlazaFolk._facing(man[0], man[1])
		_put(notary)
		men.append(notary)
	_build_dov()
	_show()
	on_world_reset.call_deferred()


func _exit_tree() -> void:
	pass  # Las pisadas y el sueño de los enemigos son cosa del nivel, no de los carros.


func _build_dov() -> void:
	dov = Dov.MANNEQUIN.instantiate() as Mannequin
	dov.weapon = Mannequin.Weapon.NONE
	dov.body_color = Dov.COLOR
	dov.outfit = Outfit.DOV
	dov.position = DOV_AT
	_put(dov)
	var to: Vector3 = (WAGONS[0][0] as Vector3) - DOV_AT
	dov.rotation.y = atan2(-to.x, -to.z)
	dov.at_ease(&"plain")
	_dov_wall = StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	_dov_wall.add_child(shape)
	_dov_wall.position = DOV_AT
	_put(_dov_wall)


## Al descansar, morir o cargar la partida.
func on_world_reset() -> void:
	here = Story.heard(StoryMarks.BOSS_ORME)
	_show()


func _show() -> void:
	visible = here
	world.collision_layer = 1 if here else 0
	for man in men:
		man.set_solid(here)
		man.process_mode = Node.PROCESS_MODE_INHERIT if here else Node.PROCESS_MODE_DISABLED
	dov.visible = here and Dov.has_gone_down()
	_dov_wall.collision_layer = 1 if dov.visible else 0


func _process(_delta: float) -> void:
	if not here or not dov.visible:
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	var gap: float = _player.global_position.distance_to(dov.global_position)
	if gap < Dov.LOOK_RANGE:
		dov.look_at_point(_player.global_position + Vector3.UP * 1.6)
	else:
		dov.look_ahead()
	var mark: StringName = StoryMarks.villager(StringName("dov_%s" % DOV_EVENT))
	if gap < TALK_RANGE and not _player.is_dead() and not Story.heard(mark) and Voice.say(&"dov", DOV_EVENT, dov.global_position + Vector3.UP * 1.6):
		Story.mark_heard(mark)
		SaveGame.save(_player)
