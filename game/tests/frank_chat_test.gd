extends Node
## Prueba: la gente le habla a Frank (FrankChat), sus gestos (LINE_POSES), sus manías cuando no pasa nada y las charlas nuevas del camino.
## Ejecutar: Godot --headless --path game res://tests/frank_chat_test.tscn

const FANS: Array[StringName] = [&"child", &"child_after", &"sweeper", &"old_man", &"road_man", &"mother", &"mountain_door_3", &"boy_home", &"river_queue_1",
	&"river_queue_2", &"river_queue_3", &"shelter_healer", &"shelter_carter", &"shelter_girl", &"shelter_river", &"shelter_scribe"]

var _failures: int = 0
var _player: Player
var _said: Array[String] = []


func _ready() -> void:
	SaveGame.path = "user://save_frank_chat_test.json"
	SaveGame.erase()
	Voice.spoken.connect(func(_who: StringName, _event: StringName, id: String) -> void: _said.append(id))
	add_child(load("res://scenes/levels/iron_pass.tscn").instantiate())
	_player = get_tree().get_first_node_in_group("player") as Player
	for group: StringName in [&"overheard", &"enemies"]:
		for node in get_tree().get_nodes_in_group(group):
			node.queue_free()
	await _wait(0.6)
	Story.mark_heard(StoryMarks.FRANK_MET)
	Story.mark_heard(StoryMarks.FRANK_FREED)
	_player.frank.sync_with_story()
	_player.frank.advisor._fidget_in = 1e9
	_data()
	await _mother()
	await _leaving()
	await _fidgets()
	await _rope()
	SaveGame.erase()
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _data() -> void:
	var ok: bool = true
	for who in FANS:
		var frank_answers: bool = false
		for n in range(1, 6):
			frank_answers = frank_answers or FrankChat.speaker_of(who, n) == &"frank"
		ok = ok and FrankChat.speaker_of(who, 1) in [&"villager", &"boy"] and frank_answers
	_check("Las dieciséis charlas las empieza la gente, y Frank contesta en todas", ok)
	var ids: Array = []
	for event: StringName in VoiceLines.LINES[&"frank"]:
		for l: Dictionary in VoiceLines.LINES[&"frank"][event]["lines"]:
			ids.append(l["id"])
	var lost: Array = Frank.LINE_POSES.keys().filter(func(id: String) -> bool: return not id in ids)
	_check("Todos los gestos van con una frase que existe %s" % [lost], lost.is_empty())


## La madre, por partes: lo suyo, algo más, y luego lo del mono.
func _mother() -> void:
	var mother: Villager = _villager(&"mother")
	_put(mother.global_position + mother.global_basis.z * 2.6)
	await _until(func() -> bool: return "villager_mother_more" in _said, 25.0)
	_check("Primero le dice a Kael lo suyo", "villager_mother_more" in _said and not "villager_fan_mother_1" in _said)
	await _until(func() -> bool: return "frank_fan_mother_2" in _said, 20.0)
	await _wait(0.1)
	_check("Si se queda, le habla a Frank, y él hace cucú", "frank_fan_mother_2" in _said and _player.frank.pose == Frank.Pose.PEEK)
	_check("…mirándola", _player.frank.look_target != null)
	await _until(func() -> bool: return get_tree().get_first_node_in_group("frank_chat") == null, 15.0)
	_check("…y acaban (la niña se ha reído)", "villager_fan_mother_3" in _said and _player.frank.look_target == null)
	await _wait(4.0)
	_check("Una sola vez", _said.count("villager_fan_mother_1") == 1 and Story.heard(FrankChat.mark(&"mother")))


## Si Kael se va a media charla, no lo persiguen las voces.
func _leaving() -> void:
	Voice.reset()
	var chat := FrankChat.begin(&"shelter_girl", _player, _player.global_position + Vector3(0.0, 1.0, 2.0))
	await _until(func() -> bool: return chat.line == 1, 5.0)
	_put(_player.global_position + Vector3(0.0, 0.5, 14.0))
	await _wait(5.0)
	_check("Si Kael se va, se queda ahí", not is_instance_valid(chat) and not "villager_fan_shelter_girl_3" in _said)


func _fidgets() -> void:
	Voice.reset()
	var frank: Frank = _player.frank
	var advisor: FrankAdvisor = frank.advisor
	advisor._quiet_until = 0.0
	advisor.fidget_every = Vector2(0.2, 0.2)
	advisor._fidget_in = 0.0
	frank.gesture(Frank.Pose.IDLE, 0.0)
	await _until(func() -> bool: return frank.pose in FrankAdvisor.FIDGETS, 12.0)
	_check("Si no pasa nada, hace algo suyo (%s)" % Frank.Pose.keys()[frank.pose], frank.pose in FrankAdvisor.FIDGETS)
	advisor._fidget_in = 1e9
	await _until(func() -> bool: return frank.pose == Frank.Pose.IDLE, 5.0)
	_check("…y se le pasa", frank.pose == Frank.Pose.IDLE)
	var last: int = -1
	var repeated: bool = false
	for i in 40:
		var next: int = advisor.next_fidget(i % 2 == 0)
		repeated = repeated or next == last
		last = next
	_check("Nunca el mismo dos veces seguidas", not repeated)
	# Al peinarlo se gira hacia la cabeza de Kael, y luego vuelve a mirar al frente.
	frank.gesture(Frank.Pose.GROOM, 1.4)
	await _wait(1.2)
	var head: Vector3 = _player.body.bone_attachment(Bones.name(&"Neck")).global_position - frank.global_position
	head.y = 0.0
	_check("Para peinarlo se gira hacia él", (-frank.global_basis.z).dot(head.normalized()) > 0.8)
	await _wait(1.4)
	_check("…y luego vuelve", (-frank.global_basis.z).dot(-frank.perch_transform().basis.z) > 0.98)


## La cuerda del tobillo: lo que dicen depende de quién lo soltó.
func _rope() -> void:
	Voice.reset()
	_player.frank.advisor._quiet_until = 0.0
	var talk: PathTalk
	for node in get_tree().get_nodes_in_group("path_talks"):
		if (node as PathTalk).id == &"rope":
			talk = node
	_put(talk.global_position + Vector3(0.0, 1.0, 0.0))
	await _until(func() -> bool: return "frank_path_rope_4" in _said, 30.0)
	_check("Kael lo soltó: hablan de su trozo de cuerda", "frank_path_rope_4" in _said and not "kael_path_rope_alone_1" in _said)


func _villager(event: StringName) -> Villager:
	for node in get_tree().get_nodes_in_group("villagers"):
		if (node as Villager).event == event:
			return node
	return null


func _put(at: Vector3) -> void:
	_player.global_position = at
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()


func _until(done: Callable, seconds: float) -> bool:
	var left: float = seconds
	while left > 0.0 and not done.call():
		await _wait(0.1)
		left -= 0.1
	return done.call()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check(what: String, ok: bool) -> void:
	print("%s  %s" % ["OK   " if ok else "FALLO", what])
	if not ok:
		_failures += 1
