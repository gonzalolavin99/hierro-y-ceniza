class_name ArenYard
extends BossArena
## El Patio de Aren (Acto IV, docs/20 §7): lo espera sentado, de espaldas a la puerta de la frontera. Primero hablan; después,
## según lo que Kael haya hecho y decida, se pelea en tres fases o se baja la espada. Al volver tras morir, Aren espera de
## pie: si Kael puede bajarla, se le ofrece, sin repetir la conversación. El origen es el centro; se entra por el norte (−Z).

## La historia termina aquí: &"legend" (Aren ha caído) o &"trial" (Kael ha bajado la espada).
signal ended(ending: StringName)

const AREN: PackedScene = preload("res://scenes/enemies/aren.tscn")
const SEAT_AT: Vector3 = Vector3(0.0, 0.0, 4.0)
const DOV_AT: Vector3 = Vector3(-2.7, 0.0, 5.0)
## El tocón libre, al lado de Aren.
const GUEST_SEAT: Vector3 = Vector3(1.7, 0.0, 4.35)
## Fuera, pasada la puerta de la frontera (plano del nivel).
const OUTSIDE: Vector3 = Vector3(0.0, 0.0, 274.6)
const HALF: float = 18.0
const LEAVE: float = 5.0
## Dónde empieza la conversación, y dónde se da por hecho que Kael vuelve a pelear.
const TALK_RANGE: float = 6.5
const FIGHT_RANGE: float = 4.5
const NOTICE_RANGE: float = 13.0
## Volviendo tras morir: lo que Aren espera antes de empezar él.
const PATIENCE: float = 5.0
const AFTER_FALL: float = 3.4
const QUIET: float = 9.0
## La fase 1 no lleva música: solo el viento y los pasos. La 2, un trozo del tema de cada uno; la 3, una flauta sola, muy baja.
const MUSIC: Array[String] = ["res://assets/audio/music/aren_duel_2.wav", "res://assets/audio/music/aren_duel_3.wav"]
const PHASE_2: Dictionary = {
	"moveset": [&"aren_varga", &"aren_bram", &"aren_ilse", &"aren_varga", &"shield_combo"],
	"danger_moveset": [&"thrust", &"slash_thrust", &"sweep"],
	"danger_ratio": 0.2,
	"ranged_patterns": [&"aren_ilse"],
	"shield": false,
	"walk_speed": 3.8,
	"fight_style": &"duelist",
	"turn_speed": 11.0,
	"idle_wait": Vector2(0.25, 0.7),
	"hits_before_answer": 4,
	"answer_pattern": &"aren_ilse",
	"counter_pattern": &"aren_varga",
	"evade_chance": 0.25,
	"evade_counters": [&"aren_measure", &"lunge"],
	"damage_scale": 1.35,
	"posture_regen": 24.0,
}
const PHASE_3: Dictionary = {
	"moveset": [&"aren_two_hand", &"aren_late", &"aren_feint", &"aren_two_hand", &"aren_varga"],
	"danger_moveset": [&"thrust", &"slash_thrust", &"sweep"],
	"danger_ratio": 0.25,
	"ranged_patterns": [&"aren_late"],
	"shield": false,
	"walk_speed": 4.4,
	"fight_style": &"duelist",
	"turn_speed": 13.0,
	"idle_wait": Vector2(0.12, 0.45),
	"hits_before_answer": 3,
	"answer_pattern": &"aren_feint",
	"counter_pattern": &"aren_two_hand",
	"evade_chance": 0.4,
	"evade_counters": [&"aren_late", &"lunge"],
	"damage_scale": 1.5,
	"posture_regen": 27.0,
}
## Lo que retrasa y amaga en cada fase (EnemyMind.cunning).
const CUNNING: Array[float] = [0.15, 0.2, 0.4]

var aren: Aren:
	get:
		return boss as Aren if is_instance_valid(boss) else null
var dov: StandingDov
var scene: ArenScene
var bridge: ArenAfter
var _guest_stump: Node3D
## Ya le ha dicho "otra vez tú" en esta vuelta.
var _noticed: bool = false
var _wait_left: float = 0.0
var _prompt: Label3D
var _sword: Node3D
var _shield: Node3D
var _player: Player


func _ready() -> void:
	ended.connect(Story.play_ending)
	_build_bar()
	_build_music(MUSIC)
	_dress()
	dov = StandingDov.new()
	dov.name = "YardDov"
	dov.here_if = StoryMarks.DOV_TRUTH
	dov.position = DOV_AT
	dov.manner = &"sit"
	dov.stool = _stump(DOV_AT + Basis(Vector3.UP, 0.15) * Vector3(0.0, 0.0, 0.16))
	add_child(dov)
	dov.rotation.y = 0.15
	boss = AREN.instantiate() as Enemy
	boss.position = SEAT_AT
	add_child(boss)
	boss.died.connect(_on_died)
	boss.phase_changed.connect(_on_phase_changed)
	var all: Dictionary = PHASE_2.duplicate()
	all.merge(PHASE_3)
	_remember_phase_1(all)
	aren.mind.cunning = CUNNING[0]
	add_to_group("interactables")
	_prompt = Label3D.new()
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.no_depth_test = true
	_prompt.fixed_size = true
	_prompt.pixel_size = 0.0012
	_prompt.font_size = 28
	_prompt.outline_size = 8
	_prompt.modulate = Color(1.0, 0.92, 0.75)
	_prompt.position = SEAT_AT + Vector3.UP * 2.35
	_prompt.visible = false
	add_child(_prompt)


## Ya amanece: Aren ha soltado el escudo, o ha caído, o Kael se ha sentado con él.
func is_dawn() -> bool:
	return aren == null or aren.is_dead() or phase() == 3 or bridge != null


func dov_height() -> float:
	return Aren.SEAT_HEIGHT if dov.body.acting.manner == &"sit" else 1.6


func phase() -> int:
	return aren.phase() if aren else 0


## Kael ha vuelto tras morir y puede bajar la espada.
func offers_interaction(player: Player) -> bool:
	return _noticed and not _active and scene == null and Endings.can_lower_sword() and player.state_machine.current.name == &"Ground"


func _physics_process(delta: float) -> void:
	_prompt.visible = false
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	if aren == null or aren.is_dead() or _player.is_dead() or scene != null or not aren.waiting:
		if _active and aren and not aren.is_dead() and aren.target:
			var at: Vector3 = to_local(aren.target.global_position)
			if maxf(absf(at.x), absf(at.z)) > HALF + LEAVE:
				reset_arena()
		return
	var distance: float = _player.global_position.distance_to(aren.global_position)
	if distance < NOTICE_RANGE:
		aren.body.look_at_point(_player.global_position + Vector3.UP * 1.6)
	if get_tree().get_first_node_in_group("cutscene") != null:
		return
	if not Story.heard(StoryMarks.SCENE_AREN):
		if distance <= TALK_RANGE and _player.is_on_floor():
			_talk(false)
		return
	if not _noticed:
		if distance <= NOTICE_RANGE:
			_noticed = true
			_wait_left = PATIENCE
			aren.stand()
			Voice.reset()
			Voice.say(&"aren", &"again", aren.lock_point())
		return
	_prompt.visible = offers_interaction(_player)
	if _prompt.visible:
		_prompt.text = InputSetup.label(&"interact") + "  Bajar la espada"
		if Input.is_action_just_pressed("interact"):
			_talk(true)
			return
	_wait_left -= delta
	if _wait_left <= 0.0 or distance <= FIGHT_RANGE:
		_begin_duel()


func _talk(lowering: bool) -> void:
	_prompt.visible = false
	scene = ArenScene.new()
	scene.lowering = lowering
	scene.setup(self, _player)
	scene.answered.connect(_on_answered)
	Story.mark_heard(StoryMarks.SCENE_AREN)
	Story.mark_heard(&"story_aren_before")
	add_child(scene)


func _on_answered(lowered: bool) -> void:
	scene = null
	if lowered:
		aren.stand()
		_bridge(&"trial")
		return
	SaveGame.save(_player)
	_begin_duel()


func start_fight() -> void:
	_begin_duel()


func _begin_duel() -> void:
	if _active or aren == null or aren.is_dead():
		return
	_active = true
	_player.raise_sword()
	dov.away = true
	_props(false)
	aren.take_arms()
	aren.has_spoken_to_target = true
	aren.aggro_range = 60.0
	aren.alerted = true
	aren.state_machine.transition_to(&"Idle", {"wait": 1.0})
	_bar.show_boss(aren)
	fight_started.emit()


## Kael murió, descansó o se fue: Aren vuelve a su tocón, con el escudo y la espada en el suelo.
func reset_arena() -> void:
	super.reset_arena()
	_noticed = false
	dov.away = false
	_props(true)
	if aren == null:
		return
	aren.reset_to_post()
	_apply_phase(_phase_1)
	aren.mind.cunning = CUNNING[0]
	aren.rest()


func _on_phase_changed(new_phase: int) -> void:
	_apply_phase(PHASE_2 if new_phase == 2 else PHASE_3)
	aren.mind.cunning = CUNNING[new_phase - 1]
	if new_phase == 2:
		_play_music(0, 1.2)
	else:
		_hush()
	Voice.say(&"aren", StringName("phase_%d" % new_phase), aren.lock_point())
	if new_phase == 3:
		_drop_shield()


## Al salir el sol, la música se calla; al rato queda la flauta.
func _hush() -> void:
	_stop_music(2.5)
	await get_tree().create_timer(QUIET, false).timeout
	if _active and phase() == 3:
		_play_music(1, 6.0)


## Lo suelta mientras se rehace: cae a su lado y ahí se queda.
func _drop_shield() -> void:
	await get_tree().create_timer(1.3, false).timeout
	if aren == null or aren.phase() != 3 or not aren.has_shield():
		return
	_shield.global_transform = aren.shield_transform()
	_shield.visible = true
	aren.carry_shield(false)
	var side: Vector3 = aren.get_facing().cross(Vector3.DOWN)
	var down: Vector3 = aren.global_position + side * 1.1
	down.y = global_position.y + 0.06
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(_shield, "global_position", down, 0.45)
	tween.tween_property(_shield, "rotation:x", -PI * 0.5, 0.45)
	tween.chain().tween_callback(Sfx.play.bind(&"block", down))


func _on_died() -> void:
	_active = false
	_bar.hide_boss(2.5)
	_stop_music(3.5)
	boss_defeated.emit()
	await get_tree().create_timer(AFTER_FALL, false).timeout
	if not _player.is_dead():
		_bridge(&"legend")


## Del patio al final: la puerta que Kael abre solo, o la patata que Aren le da.
func _bridge(ending: StringName) -> void:
	if bridge:
		return
	bridge = ArenAfter.new()
	bridge.setup(self, _player, ending)
	bridge.finished.connect(func() -> void:
		bridge = null
		ended.emit(ending))
	add_child(bridge)


## El escudo y la espada en el suelo, junto al tocón, mientras no los empuña.
func _props(there: bool) -> void:
	_sword.visible = there
	_shield.visible = there
	_shield.transform = Transform3D(Basis(Vector3.BACK, 0.3) * Basis(Vector3.UP, PI * 0.5), SEAT_AT + Vector3(0.5, 0.46, 0.2))


# --- Construcción (en bloques) -------------------------------------------------------------------------

func _dress() -> void:
	_stump(SEAT_AT + Vector3(0.0, 0.0, 0.16))
	_guest_stump = _stump(GUEST_SEAT + Vector3(0.0, 0.0, 0.16))
	_potatoes(SEAT_AT + Vector3(-0.6, 0.0, 0.25))
	_sword = Node3D.new()
	_sword.position = SEAT_AT + Vector3(-0.75, 0.04, -0.5)
	_sword.rotation = Vector3(0.0, 0.5, 0.0)
	add_child(_sword)
	var steel := BlockBatch.new()
	_piece(steel, Vector3(0.0, 0.0, -0.45), Vector3(0.05, 0.014, 0.9), StylePalette.STEEL)
	_piece(steel, Vector3(0.0, 0.0, 0.02), Vector3(0.2, 0.03, 0.035), StylePalette.SLATE_DARK)
	_piece(steel, Vector3(0.0, 0.0, 0.14), Vector3(0.032, 0.032, 0.2), StylePalette.LEATHER)
	steel.build(_sword)
	_shield = Node3D.new()
	add_child(_shield)
	var planks := BlockBatch.new()
	for i in 5:
		_piece(planks, Vector3((i - 2) * 0.124, 0.0, 0.012 * absf(i - 2.0)), Vector3(0.118, 0.95 - 0.05 * absf(i - 2.0), 0.045), StylePalette.WOOD)
	for y: float in [-0.3, 0.3]:
		_piece(planks, Vector3(0.0, y, -0.03), Vector3(0.62, 0.07, 0.03), StylePalette.SLATE_DARK)
	planks.build(_shield)
	_props(true)


func _stump(at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.position = at
	add_child(node)
	var stump := CylinderMesh.new()
	stump.top_radius = 0.26
	stump.bottom_radius = 0.3
	stump.height = 0.44
	stump.radial_segments = 11
	stump.rings = 1
	var batch := BlockBatch.new()
	batch.add(stump, Transform3D(Basis(), Vector3(0.0, 0.22, 0.0)), StylePalette.WOOD)
	batch.build(node)
	return node


## Un cubo con las que ya ha pelado, y las mondas en el suelo.
func _potatoes(at: Vector3) -> void:
	var batch := BlockBatch.new()
	var pail := CylinderMesh.new()
	pail.top_radius = 0.17
	pail.bottom_radius = 0.13
	pail.height = 0.26
	pail.radial_segments = 12
	pail.rings = 1
	batch.add(pail, Transform3D(Basis(), at + Vector3(0.0, 0.13, 0.0)), StylePalette.WOOD.darkened(0.1))
	for i in 7:
		var ball := SphereMesh.new()
		ball.radius = 0.045
		ball.height = 0.1
		ball.radial_segments = 8
		ball.rings = 4
		batch.add(ball, Transform3D(Basis(Vector3.UP, i * 1.3), at + Vector3(0.085 * cos(i * 0.95), 0.27 + 0.03 * (i % 2), 0.085 * sin(i * 0.95))), StylePalette.STRAW.lerp(StylePalette.BONE, 0.5))
	for i in 12:
		_piece(batch, at + Vector3(0.35 + 0.3 * cos(i * 2.4), 0.006, -0.35 + 0.22 * sin(i * 1.7)), Vector3(0.07, 0.006, 0.018), StylePalette.EARTH.lerp(StylePalette.STRAW, 0.4))
	batch.build(self)


static func _piece(batch: BlockBatch, at: Vector3, size: Vector3, color: Color) -> void:
	var box := BoxMesh.new()
	box.size = size
	batch.add(box, Transform3D(Basis(), at), color)
