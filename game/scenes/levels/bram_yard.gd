class_name BramYard
extends BossArena
## El patio del lazareto con Bram, el Carcelero (Hito 9, paso 5): quieto mientras Kael está lejos; con Kael en el
## patio pelea, con su barra y su música. No hay rastrillo: Kael puede irse, y Bram se calma.
## Con la mitad de la vida pasa a la fase 2 (más seguido, más cadena y un golpe doble). Vencido, queda guardado en
## Story ("boss_bram") y no vuelve a aparecer.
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
const MUSIC: Array[String] = ["res://assets/audio/music/bram_duel_1.wav", "res://assets/audio/music/bram_duel_2.wav"]
## Un solo golpe mortal, así que la fase 2 llega por la vida: desde esta fracción.
const PHASE_2_AT: float = 0.5
const PHASE_2: Dictionary = {
	"moveset": [&"bram_swing", &"bram_hammer", &"bram_double", &"bram_double"],
	"idle_wait": Vector2(0.5, 1.0),
	"danger_ratio": 0.45,
	"ranged_cooldown": 1.6,
}

var bram: Enemy:
	get:
		return boss if is_instance_valid(boss) else null
var _phase: int = 1
var _player: Player


func _ready() -> void:
	_build_bar()
	_build_music(MUSIC)
	if not Story.heard(DEFEATED_FLAG):
		_spawn_bram()
	var trigger: Area3D = _build_trigger("BramTrigger", TRIGGER_SIZE, TRIGGER_OFFSET)
	trigger.body_entered.connect(_on_entered)
	trigger.body_exited.connect(_on_exited)
	Story.changed.connect(_sync)


func _spawn_bram() -> void:
	boss = BRAM.instantiate() as Enemy
	add_child(boss)
	boss.state_machine.transition_to(&"Scripted")
	boss.aggro_range = FIGHT_RANGE if _active else 0.0
	boss.died.connect(_on_bram_died)
	boss.health.changed.connect(_on_health_changed)
	_phase = 1
	_remember_phase_1(PHASE_2)


## Partida nueva o cargada: Bram está solo si no se le venció.
func _sync() -> void:
	var defeated: bool = Story.heard(DEFEATED_FLAG)
	if defeated and bram and not bram.is_dead():
		reset_arena()
		boss.queue_free()
		boss = null
	elif not defeated and bram == null:
		_spawn_bram()


## Fase en la que está el duelo (1 o 2).
func phase() -> int:
	return _phase


func _on_health_changed(current: float, maximum: float) -> void:
	if _phase == 1 and _active and current > 0.0 and current <= maximum * PHASE_2_AT:
		_phase = 2
		_apply_phase(PHASE_2)
		Voice.say(boss.voice, &"phase", boss.lock_point())
		_play_music(1, 1.2)


func _on_bram_died() -> void:
	_active = false
	Story.mark_heard(DEFEATED_FLAG)
	_bar.hide_boss(2.5)
	_stop_music(3.5)
	SaveGame.save.call_deferred(get_tree().get_first_node_in_group("player") as Player)
	boss_defeated.emit()


## Kael entra en el patio: Bram lo ve y pelea.
func _start_fight() -> void:
	if _active or bram == null or bram.is_dead():
		return
	_active = true
	bram.aggro_range = FIGHT_RANGE
	_bar.show_boss(bram)
	_play_music(_phase - 1, 1.5)
	fight_started.emit()


## Kael se fue o murió: Bram vuelve a quedarse quieto.
func _stop_fight() -> void:
	if not _active:
		return
	_active = false
	_bar.hide_boss()
	_stop_music(2.5)
	bram.aggro_range = 0.0
	if not CALM_STATES.has(bram.state_name()):
		bram.state_machine.transition_to(&"Scripted")


## Kael murió o descansó: Bram ya se ha curado; vuelve a la fase 1.
func reset_arena() -> void:
	_stop_fight()
	if bram and not bram.is_dead():
		_phase = 1
		_apply_phase(_phase_1)


func _physics_process(_delta: float) -> void:
	if bram == null or bram.is_dead():
		return
	if _active and (_player == null or _player.is_dead()):
		_stop_fight()
	if _active:
		if bram.state_name() == &"Scripted":
			bram.state_machine.transition_to(&"Idle")
	elif not CALM_STATES.has(bram.state_name()):
		# Tras un golpe, una bomba de humo, la pólvora o el reinicio al morir Kael, vuelve a quedarse quieto.
		bram.state_machine.transition_to(&"Scripted")


func _on_entered(body: Node3D) -> void:
	if body is Player:
		_player = body as Player
		_start_fight()


func _on_exited(body: Node3D) -> void:
	if body is Player:
		_stop_fight()
