class_name IlseArena
extends BossArena
## La Atalaya de Ilse (Acto II): un rellano con cinco peñascos donde esconderse, los dos. No hay puerta que se cierre:
## si Kael se va, Ilse vuelve a su sitio entera ("no persigo a nadie que baje"). El origen es el centro del rellano;
## se entra por el sur (+Z). Vencida, queda guardado en Story ("boss_ilse").

const ILSE: PackedScene = preload("res://scenes/enemies/ilse.tscn")
const DEFEATED_FLAG: StringName = StoryMarks.BOSS_ILSE
const KEY_ITEM: StringName = &"messenger_bag"
const MUSIC: Array[String] = ["res://assets/audio/music/ilse_duel_1.wav", "res://assets/audio/music/ilse_duel_2.wav"]
const ILSE_AT: Vector3 = Vector3(0.0, 0.0, -7.0)
## Medio lado del rellano, y cuánto hay que alejarse de su borde para que se acabe el duelo.
const HALF: float = 20.0
const LEAVE: float = 5.0
const ROCK_RADIUS: float = 1.5
const ROCKS: Array[Vector3] = [Vector3(-10.0, 0.0, -9.0), Vector3(9.5, 0.0, -10.5), Vector3(-11.0, 0.0, 6.0), Vector3(10.5, 0.0, 4.5), Vector3(-1.5, 0.0, -15.0)]
const PHASE_2: Dictionary = {
	"moveset": [&"ilse_trap_hop", &"ilse_kick", &"ilse_knife", &"ilse_trap_hop"],
	"danger_moveset": [&"sweep"],
	"ranged_patterns": [&"ilse_fan", &"ilse_double", &"ilse_low", &"ilse_low"],
	"evade_counters": [&"ilse_trap_hop", &"ilse_snap"],
	"idle_wait": Vector2(0.2, 0.55),
	"walk_speed": 4.4,
	"max_snares": 4,
	"evade_chance": 0.5,
}

## Escucharla (docs/18 §5): en la última postura rota, si Kael espera cerca estos segundos sin rematarla, habla.
const LISTEN_AFTER: float = 3.0
const LISTEN_RANGE: float = 8.0
const LISTEN_PAUSE: float = 0.9

## La escena de antes del duelo, mientras dura.
var intro: IlseIntro
var _waited: float = 0.0
var _listening: bool = false
var _broken_duration: float

var ilse: Ilse:
	get:
		return boss as Ilse if is_instance_valid(boss) else null


func _ready() -> void:
	_build_rocks()
	_build_bar()
	_build_music(MUSIC)
	_build_trigger("IlseTrigger", Vector3(HALF * 2.0 - 2.0, 5.0, HALF * 2.0 - 6.0), Vector3(0.0, 2.0, -2.0)).body_entered.connect(_on_trigger)
	if not Story.heard(DEFEATED_FLAG):
		_spawn_ilse()
	Story.changed.connect(_sync)


func _spawn_ilse() -> void:
	boss = ILSE.instantiate() as Enemy
	boss.position = ILSE_AT
	boss.rotation.y = PI  # Mira a la entrada (+Z).
	add_child(boss)
	ilse.home = global_position
	for rock in ROCKS:
		ilse.rocks.append(to_global(rock))
	boss.died.connect(_on_died)
	boss.phase_changed.connect(_on_phase_changed)
	_remember_phase_1(PHASE_2)
	_broken_duration = boss.broken_duration


## Partida nueva o cargada: Ilse está solo si no se la venció.
func _sync() -> void:
	var defeated: bool = Story.heard(DEFEATED_FLAG)
	if defeated and ilse and not ilse.is_dead():
		reset_arena()
		boss.queue_free()
		boss = null
	elif not defeated and ilse == null:
		_spawn_ilse()


func phase() -> int:
	return ilse.phase() if ilse else 0


func start_fight() -> void:
	if _active or ilse == null or ilse.is_dead():
		return
	_active = true
	var player := get_tree().get_first_node_in_group("player") as Player
	if not Story.heard(StoryMarks.SCENE_ILSE) and player:
		Story.mark_heard(&"story_ilse_before")  # La dice el anciano dentro de la escena.
		intro = IlseIntro.new()
		intro.setup(player, ilse)
		intro.finished.connect(_begin_duel)
		add_child(intro)
	else:
		_begin_duel()


func _begin_duel() -> void:
	if intro:
		ilse.has_spoken_to_target = true  # Ya habló en la escena.
	Story.mark_heard(StoryMarks.SCENE_ILSE)
	intro = null
	ilse.aggro_range = 60.0
	ilse.alert()
	_bar.show_boss(ilse)
	Story.narrate(&"story_ilse_before")
	_play_music(0, 1.5)
	fight_started.emit()


## Kael murió, descansó o se fue: Ilse vuelve a su sitio, entera y en la fase 1.
func reset_arena() -> void:
	super.reset_arena()
	_stop_listening()
	if ilse == null or ilse.is_dead():
		return
	ilse.aggro_range = 0.0
	ilse.reset_to_post()
	_apply_phase(_phase_1)


func _physics_process(_delta: float) -> void:
	if not _active or ilse == null or ilse.target == null or ilse.is_dead():
		return
	_wait_for_her(_delta)
	var at: Vector3 = to_local(ilse.target.global_position)
	if maxf(absf(at.x), absf(at.z)) > HALF + LEAVE:
		reset_arena()
		get_tree().call_group("snares", "on_world_reset")


## Última postura rota: no se levanta mientras Kael esté ahí sin rematarla. A los LISTEN_AFTER segundos, habla.
func _wait_for_her(delta: float) -> void:
	if _listening or ilse.deathblows_left > 1:
		return
	var near: bool = ilse.state_name() == &"Broken" and ilse.distance_to_target() <= LISTEN_RANGE
	_waited = _waited + delta if near else 0.0
	ilse.broken_duration = _broken_duration + (1.0 if near else 0.0)
	if _waited >= LISTEN_AFTER:
		_listen()


func is_listening() -> bool:
	return _listening


## Habla de rodillas y ya no se levanta: muere igual cuando Kael la remate. Cuenta como escuchada si la deja llegar a
## su última frase. No hay aviso.
func _listen() -> void:
	_listening = true
	ilse.broken_duration = INF
	_stop_music(3.0)
	for line: StringName in [&"listen_1", &"listen_2", &"listen_3"]:
		Voice.say(ilse.voice, line, ilse.lock_point())
		if line == &"listen_3":
			Story.mark_heard(StoryMarks.ILSE_LISTENED)
			ilse.death_line = &"death_heard"
		await get_tree().create_timer(Voice.last_seconds + LISTEN_PAUSE, false).timeout
		if not _listening or ilse == null or ilse.is_dead():
			return


func _stop_listening() -> void:
	_listening = false
	_waited = 0.0
	if ilse and not ilse.is_dead():
		ilse.broken_duration = _broken_duration
		ilse.death_line = &"death"


func _on_trigger(body: Node3D) -> void:
	if body is Player:
		start_fight()


func _on_phase_changed(new_phase: int) -> void:
	if new_phase >= 2:
		_apply_phase(PHASE_2)
		Voice.say(ilse.voice, &"phase", ilse.lock_point())
		_play_music(1, 1.2)


func _on_died() -> void:
	_win(DEFEATED_FLAG, KEY_ITEM, &"", &"story_ilse_after")


## Peñascos de siete caras: tapan las flechas y a quien se agache detrás.
func _build_rocks() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("5d6470")
	mat.roughness = 0.95
	for i in ROCKS.size():
		var tall: float = 2.5 + (i % 3) * 0.35
		var body := StaticBody3D.new()
		body.position = ROCKS[i] + Vector3.UP * tall * 0.5
		body.rotation.y = i * 1.3
		add_child(body)
		var shape := CollisionShape3D.new()
		shape.set_meta(Footsteps.SURFACE, &"stone")
		var cylinder := CylinderShape3D.new()
		cylinder.radius = ROCK_RADIUS
		cylinder.height = tall
		shape.shape = cylinder
		body.add_child(shape)
		var mesh := CylinderMesh.new()
		mesh.top_radius = ROCK_RADIUS * 0.72
		mesh.bottom_radius = ROCK_RADIUS * 1.08
		mesh.height = tall
		mesh.radial_segments = 7
		mesh.rings = 1
		mesh.material = mat
		var view := MeshInstance3D.new()
		view.mesh = mesh
		body.add_child(view)
