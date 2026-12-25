class_name BramYard
extends BossArena
## El patio del lazareto con Bram, el Carcelero (Hito 9, paso 5): quieto mientras Kael está lejos; con Kael en el
## patio pelea, con su barra y su música. No hay rastrillo: Kael puede irse, y Bram se calma.
## Tras el primer golpe mortal pasa a la fase 2 (más seguido, doble vuelta de cadena y un golpe doble). Vencido, queda guardado en
## Story ("boss_bram") y no vuelve a aparecer.
## El origen del nodo es donde está Bram, y su orientación es hacia donde mira.

const BRAM: PackedScene = preload("res://scenes/enemies/bram.tscn")
## La zona delante del lazareto donde Kael ve la barra del jefe.
const TRIGGER_SIZE: Vector3 = Vector3(20.0, 4.0, 16.0)
## −Z es hacia donde mira Bram: la zona queda delante de él (unos 11 m), no dentro del lazareto.
const TRIGGER_OFFSET: Vector3 = Vector3(0.0, 2.0, -3.0)
## Hasta dónde "ve" a Kael mientras pelea (cubre la zona de la barra).
const FIGHT_RANGE: float = 14.0
## A esta distancia de su puerta ya está "en su sitio".
const HOME_RADIUS: float = 0.3
## Estados en los que se le deja: quieto, de rodillas por la postura rota, o muerto.
const CALM_STATES: Array[StringName] = [&"Scripted", &"Broken", &"Dead"]
const DEFEATED_FLAG: StringName = StoryMarks.BOSS_BRAM
const KEY_ITEM: StringName = &"bram_key"
const ART: StringName = &"art_hammer"
## Puerta del lazareto, a su espalda (la fachada está a 4 m): ancho de cada hoja, alto y cuánto se abren.
const DOOR_WIDTH: float = 1.15
const DOOR_HEIGHT: float = 3.4
const DOOR_Z: float = 3.96
const DOOR_OPEN: float = 1.9
const MUSIC: Array[String] = ["res://assets/audio/music/bram_duel_1.wav", "res://assets/audio/music/bram_duel_2.wav"]
## La fase 2 llega con el primero de sus dos golpes mortales.
const PHASE_2: Dictionary = {
	"moveset": [&"bram_swing", &"bram_hammer", &"bram_double", &"bram_double"],
	"danger_moveset": [&"bram_chain", &"bram_shackle", &"bram_chain_double"],
	"ranged_patterns": [&"bram_chain_double", &"bram_shackle"],
	"hits_before_answer": 2,
	"idle_wait": Vector2(0.35, 0.8),
	"danger_ratio": 0.45,
	"ranged_cooldown": 1.6,
}

var bram: Enemy:
	get:
		return boss if is_instance_valid(boss) else null
## La puerta y el ventanuco: qué hace Kael con la llave.
var door: LazaretDoor
## Los que salen al abrirse la puerta (solo en ese momento).
var people: LazaretPeople
## La escena de antes de pelear, mientras dura.
var intro: BramIntro
var _phase: int = 1
var _doors: Array[Node3D] = []
var _door_tween: Tween
## Lo que impide pasar con las puertas cerradas.
var _closed: CollisionShape3D
var _player: Player


func _ready() -> void:
	_build_bar()
	_build_music(MUSIC)
	_build_doors()
	door = LazaretDoor.new()
	door.name = "LazaretDoor"
	add_child(door)
	door.opened.connect(_on_opened)
	_rest_doors()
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
	boss.phase_changed.connect(_on_phase_changed)
	boss.body.at_ease(&"heavy")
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
	_rest_doors()


## Fase en la que está el duelo (1 o 2).
func phase() -> int:
	return _phase


func _on_phase_changed(next: int) -> void:
	if next >= 2 and _phase == 1:
		_phase = 2
		_apply_phase(PHASE_2)
		Voice.say(boss.voice, &"phase", boss.lock_point())
		_play_music(1, 1.2)


## Las puertas como las dejó Kael.
func _rest_doors() -> void:
	_move_doors(DOOR_OPEN if LazaretDoor.is_open() else 0.0, 0.0)


## Recompensas: su llave y su técnica, el Golpe de Martillo. El lazareto sigue cerrado: ahora decide Kael (LazaretDoor).
func _on_bram_died() -> void:
	_win(DEFEATED_FLAG, KEY_ITEM, ART, &"")


func _on_opened() -> void:
	_move_doors(DOOR_OPEN, 2.2)
	people = LazaretPeople.new()
	add_child(people)


func doors_open() -> bool:
	return absf(_doors[0].rotation.y) > DOOR_OPEN * 0.9


## Dos hojas de madera en la fachada del lazareto. Cerradas hasta que Kael usa la llave.
func _build_doors() -> void:
	var body := StaticBody3D.new()
	body.name = "ClosedDoors"
	var box := BoxShape3D.new()
	box.size = Vector3(DOOR_WIDTH * 2.0, DOOR_HEIGHT, 0.3)
	_closed = CollisionShape3D.new()
	_closed.shape = box
	_closed.position = Vector3(0.0, DOOR_HEIGHT * 0.5, DOOR_Z + 0.1)
	body.add_child(_closed)
	add_child(body)
	for side: float in [-1.0, 1.0]:
		var hinge := Node3D.new()
		hinge.position = Vector3(side * DOOR_WIDTH, 0.0, DOOR_Z - 0.06)
		add_child(hinge)
		_doors.append(hinge)
		var leaf := _panel(Vector3(DOOR_WIDTH - 0.03, DOOR_HEIGHT, 0.08), Color(0.27, 0.19, 0.12))
		leaf.position = Vector3(-side * DOOR_WIDTH * 0.5, DOOR_HEIGHT * 0.5, 0.0)
		hinge.add_child(leaf)
		for y: float in [0.5, DOOR_HEIGHT - 0.5]:
			var band := _panel(Vector3(DOOR_WIDTH - 0.03, 0.12, 0.1), Color(0.14, 0.14, 0.15))
			band.position = Vector3(0.0, y - DOOR_HEIGHT * 0.5, 0.0)
			leaf.add_child(band)


func _panel(size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	mesh.material = material
	var panel := MeshInstance3D.new()
	panel.mesh = mesh
	return panel


func _move_doors(angle: float, seconds: float) -> void:
	# Abiertas, se pasa: las hojas no estorban.
	_closed.set_deferred("disabled", angle != 0.0)
	if _door_tween:
		_door_tween.kill()
	if seconds <= 0.0:
		_doors[0].rotation.y = angle
		_doors[1].rotation.y = -angle
		return
	_door_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_door_tween.tween_property(_doors[0], "rotation:y", angle, seconds)
	_door_tween.tween_property(_doors[1], "rotation:y", -angle, seconds)


## Kael entra en el patio: Bram lo ve y pelea.
func _start_fight() -> void:
	if _active or bram == null or bram.is_dead():
		return
	if intro:
		return
	if not Story.heard(StoryMarks.SCENE_BRAM) and _player and _player.state_machine.current.name == &"Ground":
		Story.mark_heard(StoryMarks.SCENE_BRAM)
		intro = BramIntro.new()
		intro.setup(self, _player)
		intro.finished.connect(_begin_duel)
		add_child(intro)
	else:
		_begin_duel()


func _begin_duel() -> void:
	if intro:
		bram.has_spoken_to_target = true  # Ya habló en la escena.
	intro = null
	_active = true
	bram.aggro_range = FIGHT_RANGE
	_bar.show_boss(bram)
	_play_music(_phase - 1, 1.5)
	Story.narrate(&"story_bram_before")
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
	elif intro:
		pass
	elif bram.state_name() == &"Scripted":
		_walk_home()
	elif not CALM_STATES.has(bram.state_name()):
		# Tras un golpe, una bomba de humo, la pólvora o el reinicio al morir Kael, vuelve a quedarse quieto.
		bram.state_machine.transition_to(&"Scripted")


## En calma y lejos de la puerta: vuelve andando a su sitio y se queda mirando al patio.
func _walk_home() -> void:
	var scripted := bram.state_machine.current as EnemyScripted
	var way: Vector3 = global_position - bram.global_position
	way.y = 0.0
	if way.length() > HOME_RADIUS:
		scripted.walk_velocity = way.normalized() * bram.walk_speed
	else:
		scripted.walk_velocity = Vector3.ZERO
		bram.face_direction(-global_basis.z, get_physics_process_delta_time())


func _on_entered(body: Node3D) -> void:
	if body is Player:
		_player = body as Player
		_start_fight()
		# Partidas de antes de que Bram diera recompensa: la recoge al volver a su patio.
		if Story.heard(DEFEATED_FLAG) and bram == null and not LazaretDoor.key_left():
			_reward(_player, KEY_ITEM, ART, 0.5)


func _on_exited(body: Node3D) -> void:
	if body is Player:
		_stop_fight()
