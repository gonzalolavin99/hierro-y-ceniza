class_name Truce
extends Node3D
## Bajar la espada (Acto IV, docs/20 §3). Si un hombre de Aren da el alto, sale "Y  Bajar la espada": Kael la envaina,
## camina, y ellos lo dejan pasar sin perderlo de vista. Atacar, cubrirse, saltar, apartarse o usar un arma la vuelve a
## sacar (Player). Lejos de todos ellos, Kael la recupera solo: así puede volver a correr.

## A qué distancia de un hombre de Aren se puede bajar, y a cuál se deja de llevar bajada.
const OFFER_RANGE: float = 13.0
const FORGET_RANGE: float = 20.0
const FORGET_AFTER: float = 1.5

var _player: Player
var _prompt: Label3D
var _alone: float = 0.0
var _thanked: bool = false


func _ready() -> void:
	add_to_group("interactables")
	_prompt = Label3D.new()
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.no_depth_test = true
	_prompt.fixed_size = true
	_prompt.pixel_size = 0.0012
	_prompt.font_size = 28
	_prompt.outline_size = 8
	_prompt.modulate = Color(1.0, 0.92, 0.75)
	_prompt.visible = false
	add_child(_prompt)


func _physics_process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	var guard: Enemy = nearest_guard()
	_prompt.visible = offers_interaction(_player)
	if _prompt.visible:
		_prompt.global_position = guard.lock_point() + Vector3.UP * 0.75
		_prompt.text = InputSetup.label(&"interact") + "  Bajar la espada"
		if Input.is_action_just_pressed("interact"):
			_player.lower_sword()
			_thank(guard)
			_frank_wonders()
	if not _player.sword_lowered or _player.state_machine.current.name == &"Scripted":
		_alone = 0.0
		return
	var far: bool = guard == null or guard.global_position.distance_to(_player.global_position) > FORGET_RANGE
	_alone = _alone + delta if far else 0.0
	if _alone >= FORGET_AFTER:
		_player.raise_sword()


func offers_interaction(player: Player) -> bool:
	if player.sword_lowered or player.state_machine.current.name != &"Ground" or _in_a_fight(player):
		return false
	var guard: Enemy = nearest_guard()
	return guard != null and guard.has_warned and guard.global_position.distance_to(player.global_position) <= OFFER_RANGE


## El hombre de Aren tranquilo más cercano a Kael.
func nearest_guard() -> Enemy:
	var best: Enemy = null
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if enemy.cordon and not enemy.alerted and not enemy.is_dead() \
				and (best == null or enemy.distance_to_target() < best.distance_to_target()):
			best = enemy
	return best


func _in_a_fight(player: Player) -> bool:
	return get_tree().get_nodes_in_group("enemies").any(func(e: Enemy) -> bool:
		return e.alerted and e.has_target() and e.global_position.distance_to(player.global_position) < FORGET_RANGE)


## El que dio el alto se lo agradece. Una vez cada visita.
func _thank(guard: Enemy) -> void:
	if _thanked or guard == null:
		return
	_thanked = true
	await get_tree().create_timer(0.9, false).timeout
	if is_instance_valid(guard) and not guard.alerted and not guard.is_dead():
		Voice.reset()
		Voice.say(guard.voice, &"thanks", guard.lock_point())
		guard.body.acting.talk(Voice.last_seconds, &"warm")


func _frank_wonders() -> void:
	var mark: StringName = StoryMarks.hint(&"truce")
	if Story.heard(mark) or not _player.frank.is_with_kael():
		return
	Story.mark_heard(mark)
	await get_tree().create_timer(5.2, false).timeout
	_player.frank.say(&"truce")
