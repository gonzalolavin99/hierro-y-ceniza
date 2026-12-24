class_name OrmeYard
extends BossArena
## El Patio de la Máquina (Acto III, docs/19 §6): Orme, su máquina y dos carriles por donde soltar el agua. No hay puerta que
## se cierre: si Kael se va, Orme vuelve a su sitio. El origen es el centro del patio; se entra por el norte (−Z), y hacia
## allí apunta la máquina. Vencido, queda guardado en Story ("boss_orme").

const ORME: PackedScene = preload("res://scenes/enemies/orme.tscn")
const DEFEATED_FLAG: StringName = StoryMarks.BOSS_ORME
const KEY_ITEM: StringName = &"orme_notebooks"
const MACHINE_AT: Vector3 = Vector3(0.0, 0.0, 6.0)
const MUSIC: Array[String] = ["res://assets/audio/music/orme_duel_1.wav", "res://assets/audio/music/orme_duel_2.wav"]
const HALF: float = 20.0
const LEAVE: float = 5.0
## Carriles: z, y de qué lado viene el agua.
const LANES: Array = [[-6.0, -1.0], [13.0, 1.0]]
const LANE_MARKS: Array[Color] = [RiverCityLayout.MARK_1, RiverCityLayout.MARK_2]
## A pie: más corta, y él se cansa. Golpea menos fuerte que un zapador, pero sin descanso, y dispara si Kael se aleja.
const PHASE_2: Dictionary = {
	"moveset": [&"orme_mallet", &"sapper_slam", &"orme_mallet", &"sapper_double"],
	"ranged_patterns": [&"orme_bolt"],
	"ranged_range": Vector2(5.0, 16.0),
	"idle_wait": Vector2(0.35, 0.8),
	"hits_before_answer": 3,
	"answer_pattern": &"kick_push",
	"lock_camera_distance": 0.0,
	"posture_regen": 14.0,
}

## La escena de antes del duelo, mientras dura.
var intro: OrmeIntro
var machine: OrmeMachine
var lanes: Array[FloodLane] = []
var orme: Orme:
	get:
		return boss as Orme if is_instance_valid(boss) else null


func _ready() -> void:
	_build_bar()
	_build_music(MUSIC)
	for i in LANES.size():
		var lane := FloodLane.new()
		lane.side = LANES[i][1]
		lane.mark = LANE_MARKS[i]
		lane.position = Vector3(0.0, 0.0, LANES[i][0])
		add_child(lane)
		lanes.append(lane)
	machine = OrmeMachine.new()
	machine.position = MACHINE_AT
	machine.lanes = lanes
	add_child(machine)
	_build_trigger("OrmeTrigger", Vector3(HALF * 2.0 - 2.0, 5.0, HALF * 2.0 - 6.0), Vector3(0.0, 2.0, 2.0)).body_entered.connect(_on_trigger)
	if not Story.heard(DEFEATED_FLAG):
		_spawn_orme()
	else:
		machine.wreck_quietly()
	Story.changed.connect(_sync)


func _spawn_orme() -> void:
	boss = ORME.instantiate() as Enemy
	boss.position = MACHINE_AT
	add_child(boss)
	machine.reset()
	orme.mount(machine)
	boss.died.connect(_on_died)
	boss.phase_changed.connect(_on_phase_changed)
	_remember_phase_1(PHASE_2)


## Partida nueva o cargada: Orme está solo si no se le venció.
func _sync() -> void:
	var defeated: bool = Story.heard(DEFEATED_FLAG)
	if defeated and orme and not orme.is_dead():
		reset_arena()
		boss.queue_free()
		boss = null
		machine.wreck_quietly()
	elif not defeated and orme == null:
		_spawn_orme()


func phase() -> int:
	return orme.phase() if orme else 0


func start_fight() -> void:
	if _active or orme == null or orme.is_dead():
		return
	_active = true
	var player := get_tree().get_first_node_in_group("player") as Player
	if not Story.heard(StoryMarks.SCENE_ORME) and player:
		intro = OrmeIntro.new()
		intro.setup(player, orme)
		intro.finished.connect(_begin_duel)
		add_child(intro)
	else:
		_begin_duel()


func _begin_duel() -> void:
	orme.aggro_range = 60.0
	orme.alerted = true
	if intro == null:
		Voice.say(orme.voice, &"spot", orme.lock_point())
	intro = null
	Story.mark_heard(StoryMarks.SCENE_ORME)
	machine.wake()
	_bar.show_boss(orme)
	_play_music(0, 1.5)
	fight_started.emit()


## Kael murió, descansó o se fue: todo vuelve a su sitio, entero.
func reset_arena() -> void:
	super.reset_arena()
	for lane in lanes:
		lane.dry()
	if orme == null or orme.is_dead():
		return
	orme.aggro_range = 0.0
	orme.reset_to_post()
	_apply_phase(_phase_1)


func _physics_process(_delta: float) -> void:
	if not _active or orme == null or orme.target == null or orme.is_dead():
		return
	var at: Vector3 = to_local(orme.target.global_position)
	if maxf(absf(at.x), absf(at.z)) > HALF + LEAVE:
		reset_arena()


func _on_trigger(body: Node3D) -> void:
	if body is Player:
		start_fight()


func _on_phase_changed(new_phase: int) -> void:
	if new_phase >= 2:
		_apply_phase(PHASE_2)
		_play_music(1, 1.2)
		Voice.say(orme.voice, &"phase", orme.lock_point())


## El anciano solo se corrige («No… sí la leyó. La guardó.») si Kael guardó la carta.
func _on_died() -> void:
	_win(DEFEATED_FLAG, KEY_ITEM, &"", &"story_orme_after" if Story.heard(StoryMarks.ORME_LETTER) else &"")
