class_name RefugeFolk
extends Node3D
## La gente de Alto Refugio (Acto II, docs/18 §2 C): sana, con sus cosas, y huye DE KAEL. Al acercarse él, alguien
## grita, todos corren a sus casas y cierran. Después solo quedan las voces detrás de las puertas: cada una dice una
## cosa, una vez, y otra distinta cuando Ilse ya no está. Nadie pelea ni se le puede hacer daño.
## Huyen una sola vez por partida: descansar en la fogata del pueblo no los saca otra vez a la calle.

## Distancia a la que alguien lo ve, y a la que se le oye detrás de una puerta.
const FLEE_RANGE: float = 15.0
const DOOR_RANGE: float = 3.6
const RUN_SPEED: float = 4.4
const DOORS: int = 3

## [dónde está, en qué casa se mete, color, tamaño, objeto]. Van en línea recta, sin nada en medio.
const PEOPLE: Array = [
	[Vector3(5.6, 5.0, -16.0), 1, StylePalette.EARTH, 1.0, &""],
	[Vector3(-5.0, 5.0, -10.0), 0, StylePalette.MOSS, 1.05, &""],
	[Vector3(-4.0, 5.0, -21.0), 2, StylePalette.LEATHER, 1.0, &"broom"],
	[Vector3(-3.2, 5.0, -20.0), 2, StylePalette.ASH, 0.62, &""],
	[Vector3(6.5, 5.0, -27.0), 3, StylePalette.SLATE, 1.0, &""],
]

## Lana de colores: aquí nadie viste de gris.
const SCARVES: Array[Color] = [StylePalette.MOSS, StylePalette.WOOD, StylePalette.BONE, StylePalette.MOSS, StylePalette.EARTH]

## El muchacho, si Kael lo dejó ir: junto al pozo, y dice una cosa.
const BOY_AT: Vector3 = Vector3(1.8, 5.0, -18.6)
const TALK_RANGE: float = 4.0
const BOY_HOME: StringName = &"mountain_boy_home"
const BOY_HOME_AFTER: StringName = &"mountain_boy_home_after"
## La casa de su madre: la cuarta.
const MOTHER_HOUSE: int = 3

var boy: Villager
var people: Array[Villager] = []
var fled: bool = false
var _targets: Array[Vector3] = []
var _running: Array[bool] = []
var _player: Player
var _shout_pending: bool = false


func _ready() -> void:
	add_to_group("refuge_folk")
	for i in PEOPLE.size():
		var person: Array = PEOPLE[i]
		var villager := Villager.new()
		villager.robe = person[2]
		villager.scarf = SCARVES[i]
		villager.size = person[3]
		villager.prop = person[4]
		villager.position = Relief.to_world(person[0])
		add_child(villager)
		people.append(villager)
		var house: Array = HighMountainLayout.HOUSES[person[1]]
		_targets.append(Relief.to_world(HighMountainLayout.door_of(house[0], house[1], 0.4)))
		_running.append(false)
	boy = Villager.new()
	boy.guise = &"boy"
	boy.robe = StylePalette.EARTH
	boy.scarf = StylePalette.WOOD  # La misma que llevaba en el Colladito.
	boy.size = 0.88
	boy.position = Relief.to_world(BOY_AT)
	add_child(boy)
	_show_boy(false)
	add_to_group("world_changers")
	Story.changed.connect(_sync)
	on_world_reset.call_deferred()
	_sync.call_deferred()


## Partida nueva o cargada: si ya huyeron, siguen dentro.
func _sync() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	if fled == has_fled():
		return
	fled = has_fled()
	for i in people.size():
		_running[i] = false
		_show(i, not fled)
		if not fled:
			people[i].walk_to(PEOPLE[i][0], 0.0)


## Al descansar, morir o cargar la partida: el muchacho perdonado ya ha vuelto a casa.
func on_world_reset() -> void:
	_show_boy(MountainBoy.is_spared())


func _show_boy(on: bool) -> void:
	boy.visible = on
	boy.set_solid(on)


static func has_fled() -> bool:
	return Story.heard(StoryMarks.villager(&"mountain_flee"))


## Lo que se oye ahora detrás de la puerta `i`.
static func door_event(i: int) -> StringName:
	if i == 0 and Story.heard(StoryMarks.BOSS_ORME):  # Ya les ha llegado lo del agua.
		return &"river_ask_mountain"
	var event: String = "mountain_door_%d" % (i + 1)
	return StringName(event + "_after") if Story.heard(StoryMarks.BOSS_ILSE) else StringName(event)


## Lo que dice ahora la madre del muchacho, según lo que haya sido de él.
static func mother_event() -> StringName:
	if Story.heard(StoryMarks.BOY_KILLED):
		return &"mountain_mother_killed"
	return &"mountain_mother_spared" if MountainBoy.is_spared() else &"mountain_mother"


func is_anyone_outside() -> bool:
	return people.any(func(v: Villager) -> bool: return v.visible)


func _physics_process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player) or _player.is_dead():
		return
	if not fled:
		for villager in people:
			if villager.global_position.distance_to(_player.global_position) < FLEE_RANGE:
				_flee()
				break
	for i in people.size():
		if _running[i]:
			_run(i, delta)
	if fled:
		if _shout_pending:
			_shout_pending = not Voice.say(&"villager", &"mountain_flee", people[0].global_position + Vector3.UP * 1.5)
		_talk_through_doors()
		_talk_boy()


func _flee() -> void:
	fled = true
	_shout_pending = true
	for i in people.size():
		_running[i] = true
		people[i].set_solid(false)
	Story.mark_heard(StoryMarks.villager(&"mountain_flee"))
	SaveGame.save(_player)


func _run(i: int, delta: float) -> void:
	var villager: Villager = people[i]
	var to: Vector3 = _targets[i] - villager.global_position
	to.y = 0.0
	if to.length() < 0.3:
		_running[i] = false
		_show(i, false)
		Sfx.play(&"door", _targets[i] + Vector3.UP)  # El portazo.
		return
	var next: Vector3 = Relief.to_plan(villager.global_position + to.normalized() * minf(RUN_SPEED * delta, to.length()))
	next.y = HighMountainLayout.REFUGE_Y  # La calle está en cuesta: los pies, siempre en el suelo.
	villager.walk_to(Relief.to_world(next), atan2(to.x, to.z))


func _show(i: int, on: bool) -> void:
	people[i].visible = on
	people[i].set_solid(on)


func _talk_boy() -> void:
	var mark: StringName = BOY_HOME_AFTER if Story.heard(StoryMarks.BOSS_ILSE) else BOY_HOME
	if not boy.visible:
		return
	if Story.heard(StoryMarks.villager(mark)):
		_talk_to_frank(&"boy_home", boy.global_position + Vector3.UP * 1.4, TALK_RANGE)
		return
	var event: StringName = &"home_after" if mark == BOY_HOME_AFTER else &"home"
	if boy.global_position.distance_to(_player.global_position) < TALK_RANGE and Voice.say(&"boy", event, boy.global_position + Vector3.UP * 1.4):
		Story.mark_heard(StoryMarks.villager(mark))
		SaveGame.save(_player)


## Si Kael se queda, le hablan a Frank (FrankChat).
func _talk_to_frank(who: StringName, at: Vector3, near: float) -> void:
	if at.distance_to(_player.global_position + Vector3.UP * 1.4) < near and not Voice.anyone_speaking() and FrankChat.can_begin(who, _player):
		FrankChat.begin(who, _player, at)


func _talk_through_doors() -> void:
	for i in DOORS + 1:
		var event: StringName = mother_event() if i == MOTHER_HOUSE else door_event(i)
		var house: Array = HighMountainLayout.HOUSES[i]
		var door: Vector3 = Relief.to_world(HighMountainLayout.door_of(house[0], house[1]))
		if Story.heard(StoryMarks.villager(event)):
			_talk_to_frank(event, door + Vector3.UP * 1.4, DOOR_RANGE)
			continue
		if door.distance_to(_player.global_position) < DOOR_RANGE and Voice.say(&"villager", event, door + Vector3.UP * 1.4):
			Story.mark_heard(StoryMarks.villager(event))
			SaveGame.save(_player)
