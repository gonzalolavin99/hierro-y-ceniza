class_name BramYard
extends Node3D
## El patio del lazareto con Bram, el Carcelero (Hito 9, paso 5.1): quieto mientras Kael está lejos; con Kael en el
## patio gira y lanza su barrido (paso 5.4).
## Aún no es un duelo: sin música, sin rastrillo ni recompensa (llegan después). Vencido, queda guardado en Story
## ("boss_bram") y no vuelve a aparecer (paso 5.3).
## El origen del nodo es donde está Bram, y su orientación es hacia donde mira.

const BRAM: PackedScene = preload("res://scenes/enemies/bram.tscn")
## La zona delante del lazareto donde Kael ve la barra del jefe.
const TRIGGER_SIZE: Vector3 = Vector3(20.0, 4.0, 16.0)
## −Z es hacia donde mira Bram: la zona queda delante de él (unos 11 m), no dentro del lazareto.
const TRIGGER_OFFSET: Vector3 = Vector3(0.0, 2.0, -3.0)
## Hasta dónde "ve" a Kael mientras pelea (cubre la zona de la barra).
const FIGHT_RANGE: float = 14.0
## Estados en los que se le deja: quieto, de rodillas por la postura rota, o muerto.
const CALM_STATES: Array[StringName] = [&"Scripted", &"Broken", &"Dead"]
const DEFEATED_FLAG: StringName = StoryMarks.BOSS_BRAM

var bram: Enemy
var _bar: BossBar
var _fighting: bool = false
var _player: Player


func _ready() -> void:
	if not Story.heard(DEFEATED_FLAG):
		_spawn_bram()
	_bar = BossBar.new()
	add_child(_bar)
	var trigger := Area3D.new()
	trigger.name = "BramTrigger"
	trigger.collision_layer = 0
	trigger.collision_mask = 2  # Jugador.
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = TRIGGER_SIZE
	shape.shape = box
	shape.position = TRIGGER_OFFSET
	trigger.add_child(shape)
	add_child(trigger)
	trigger.body_entered.connect(_on_entered)
	trigger.body_exited.connect(_on_exited)
	Story.changed.connect(_sync)


func _spawn_bram() -> void:
	bram = BRAM.instantiate() as Enemy
	add_child(bram)
	bram.state_machine.transition_to(&"Scripted")
	bram.aggro_range = FIGHT_RANGE if _fighting else 0.0
	bram.died.connect(_on_bram_died)


## Partida nueva o cargada: Bram está solo si no se le venció.
func _sync() -> void:
	var defeated: bool = Story.heard(DEFEATED_FLAG)
	if defeated and is_instance_valid(bram):
		_bar.hide_boss()
		bram.queue_free()
		bram = null
	elif not defeated and not is_instance_valid(bram):
		_spawn_bram()


func _on_bram_died() -> void:
	Story.mark_heard(DEFEATED_FLAG)
	_bar.hide_boss(2.5)
	SaveGame.save(get_tree().get_first_node_in_group("player") as Player)


## Kael entra en el patio: Bram lo ve y pelea.
func _start_fight() -> void:
	_fighting = true
	if is_instance_valid(bram) and not bram.is_dead():
		bram.aggro_range = FIGHT_RANGE


## Kael se fue o murió: Bram vuelve a quedarse quieto.
func _stop_fight() -> void:
	_fighting = false
	if is_instance_valid(bram) and not bram.is_dead():
		bram.aggro_range = 0.0
		if not CALM_STATES.has(bram.state_name()):
			bram.state_machine.transition_to(&"Scripted")


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(bram) or bram.is_dead():
		return
	if _fighting and (_player == null or _player.is_dead()):
		_stop_fight()
	if _fighting:
		if bram.state_name() == &"Scripted":
			bram.state_machine.transition_to(&"Idle")
	elif not CALM_STATES.has(bram.state_name()):
		# Tras un golpe, una bomba de humo, la pólvora o el reinicio al morir Kael, vuelve a quedarse quieto.
		bram.state_machine.transition_to(&"Scripted")


func _on_entered(body: Node3D) -> void:
	if body is Player:
		_player = body as Player
		_start_fight()
		if is_instance_valid(bram) and not bram.is_dead():
			_bar.show_boss(bram)


func _on_exited(body: Node3D) -> void:
	if body is Player:
		_stop_fight()
		_bar.hide_boss()
