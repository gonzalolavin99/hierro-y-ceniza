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
	_begin_duel()


func _begin_duel() -> void:
	ilse.aggro_range = 60.0
	ilse.alert()
	_bar.show_boss(ilse)
	Story.narrate(&"story_ilse_before")
	_play_music(0, 1.5)
	fight_started.emit()


## Kael murió, descansó o se fue: Ilse vuelve a su sitio, entera y en la fase 1.
func reset_arena() -> void:
	super.reset_arena()
	if ilse == null or ilse.is_dead():
		return
	ilse.aggro_range = 0.0
	ilse.reset_to_post()
	_apply_phase(_phase_1)


func _physics_process(_delta: float) -> void:
	if not _active or ilse == null or ilse.target == null or ilse.is_dead():
		return
	var at: Vector3 = to_local(ilse.target.global_position)
	if maxf(absf(at.x), absf(at.z)) > HALF + LEAVE:
		reset_arena()
		get_tree().call_group("snares", "on_world_reset")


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
