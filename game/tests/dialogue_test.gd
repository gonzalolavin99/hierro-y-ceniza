extends Node
## Diálogos del mundo (docs/21 §C): soldados que hablan sin saber que Kael los oye, aldeanos que añaden algo si se queda,
## Kael y Frank junto al fuego, lo que recuerda el anciano en cada fogata y lo que se les escapa a los enemigos.
## Ejecutar: Godot --headless --path game res://tests/dialogue_test.tscn

var _failures: int = 0
var _player: Player
var _said: Array[String] = []


func _ready() -> void:
	Voice.spoken.connect(func(_who: StringName, _event: StringName, id: String) -> void: _said.append(id))
	add_child(load("res://scenes/levels/iron_pass.tscn").instantiate())
	_player = get_tree().get_first_node_in_group("player") as Player
	await _wait(0.6)
	Voice.always_speak = true
	_data()
	await _overheard()
	await _slips()
	await _lingering()
	await _camps()
	await _path()
	await _boss_words()
	Voice.always_speak = false
	print("RESULTADO: %s" % ("TODO OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(_failures)


func _data() -> void:
	var talks: Array[Node] = get_tree().get_nodes_in_group("overheard")
	_check("En el Paso hay cuatro conversaciones (%d)" % talks.size(), talks.size() == 4)
	var ok: bool = true
	for talk: StringName in [&"village", &"cape", &"gate", &"singing", &"eleven", &"breakfast", &"allowed", &"soup", &"monkey"]:
		var voices: Array = [&"soldier", &"worker", &"guard"].filter(func(v: StringName) -> bool: return VoiceLines.LINES[v].has(Overheard.event_of(talk, 1)))
		ok = ok and voices.size() == 1 and VoiceLines.LINES[voices[0]].has(Overheard.event_of(talk, 4)) and VoiceLines.LINES[&"frank"].has(StringName("talk_%s" % talk))
		for n in range(1, 5):
			ok = ok and VoiceLines.LINES[voices[0]][Overheard.event_of(talk, n)]["lines"][0].has("name")
	_check("Las nueve tienen cuatro frases o más, nombres propios y lo que piensa Frank", ok)
	_check("Los cuatro jefes que se pueden vencer le piden que pare", [&"varga", &"bram", &"ilse", &"orme"].all(func(v: StringName) -> bool: return VoiceLines.LINES[v].has(&"mercy")))
	ok = true
	for act: int in CampTalk.BY_ACT:
		for n: int in CampTalk.BY_ACT[act]:
			ok = ok and VoiceLines.LINES[&"kael_scene"].has(StringName("camp_%d_k" % n)) and VoiceLines.LINES[&"frank"].has(StringName("camp_%d" % n))
	_check("Kael y Frank tienen algo que decirse en cada acto", ok)


## Andando con Frank: al pasar por la cascada hablan los dos, por turnos, una sola vez.
func _path() -> void:
	var ok: bool = true
	for talk: StringName in [&"falls", &"climb", &"snow", &"icefall", &"bridge", &"high", &"canal", &"wells", &"dam", &"carts"]:
		ok = ok and PathTalk.speaker_of(talk, 1) == &"kael_scene" and PathTalk.speaker_of(talk, 2) == &"frank" and PathTalk.speaker_of(talk, 3) != &""
	_check("Las diez charlas del camino empiezan por Kael y Frank contesta", ok)
	var talk: PathTalk
	for node in get_tree().get_nodes_in_group("path_talks"):
		if (node as PathTalk).id == &"climb":
			talk = node
	for chat in get_tree().get_nodes_in_group("overheard"):
		chat.queue_free()
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	await _until(func() -> bool: return not Voice.anyone_speaking() and _player.state_machine.current.name == &"Ground", 10.0)
	Voice.reset()
	_player.frank.mode = Frank.Mode.PERCHED
	_put(talk.global_position + Vector3(2.0, 1.0, 0.0))
	await _until(func() -> bool: return "frank_path_climb_4" in _said, 25.0)
	_check("Al pasar hablan los dos hasta el final (%d frases)" % talk.line, _said.filter(func(id: String) -> bool: return id.contains("_path_climb_")).size() == 4)
	_check("…y queda apuntado", Story.heard(StoryMarks.talk(&"path_climb")))


## Los cinco jefes tienen qué decir en mitad del duelo, y cada cosa a su momento.
func _boss_words() -> void:
	var ok: bool = true
	for boss: StringName in [&"varga", &"bram", &"ilse", &"orme", &"aren"]:
		for event in BossTalk.EVENTS:
			ok = ok and VoiceLines.LINES[boss].has(event)
	_check("Los cinco jefes hablan si te vendas, si paras bien, si te alejas y a media vida", ok)


func _overheard() -> void:
	var talk: Overheard
	for node in get_tree().get_nodes_in_group("overheard"):
		if (node as Overheard).id == &"gate":
			talk = node
	_put(talk.people[0].global_position + Vector3(0.0, 0.5, 16.0))
	await _until(func() -> bool: return talk.line >= 2, 12.0)
	_check("Al acercarse sin que lo vean, los oye hablar (%d frases)" % talk.line, talk.line >= 2 and "soldier_talk_gate_1" in _said)
	_check("…de pie, con la espada guardada", talk.people[0].body.is_sheathed())
	var to: Vector3 = (talk.people[1].global_position - talk.people[0].global_position).normalized()
	_check("…y mirándose (%.2f)" % talk.people[0].get_facing().dot(to), talk.people[0].get_facing().dot(to) > 0.8)
	Voice.reset()
	var hidden: Vector3 = _player.global_position
	_put(talk.people[0].global_position + Vector3(0.0, 0.4, 7.0))
	await _wait(0.3)
	_check("Si algo los inquieta, se callan y echan mano a la espada", not talk.talking and not talk.people[0].body.is_sheathed())
	_put(hidden)
	for enemy in talk.people:
		enemy.reset_to_post()
	var at: int = talk.line
	await _until(func() -> bool: return talk.over, 40.0)
	_check("Tranquilos otra vez, siguen por donde iban y acaban (%d → %d)" % [at, talk.line], talk.over and Story.heard(StoryMarks.talk(&"gate")) and _said.count("soldier_talk_gate_1") == 1)
	await _until(func() -> bool: return "frank_talk_gate" in _said, 8.0)
	var perched: bool = _player.frank.mode == Frank.Mode.PERCHED
	_check("Frank, si va con él, dice lo que piensa", "frank_talk_gate" in _said or not perched)


func _slips() -> void:
	Voice.reset()
	var sentry: Enemy
	for node in get_tree().get_nodes_in_group("enemies"):
		if (node as Enemy).display_name == "Centinela" and (node as Enemy).starts_unaware:
			sentry = node
			break
	_put(sentry.global_position + Vector3(0.0, 0.5, 40.0))
	await _wait(0.3)
	Voice.reset()
	sentry.state_machine.transition_to(&"Suspicious", {"at": sentry.global_position + Vector3(1.0, 0.0, 0.0)})
	_check("El que sospecha lo dice", _said.back().begins_with("soldier_suspicious"))
	Voice.reset()
	sentry.state_machine.current._give_up()
	_check("…y si no ve nada, también", _said.back().begins_with("soldier_calm"))


func _lingering() -> void:
	var sweeper: Villager
	for node in get_tree().get_nodes_in_group("villagers"):
		if (node as Villager).event == &"old_man":
			sweeper = node
	_put(sweeper.global_position + Vector3(0.0, 0.3, 2.6))
	await _until(func() -> bool: return "villager_old_man_1" in _said, 8.0)
	_check("El viejo dice su frase", "villager_old_man_1" in _said)
	_check("…y todavía nada más", not "villager_old_man_more" in _said)
	await _until(func() -> bool: return "villager_old_man_more" in _said, 14.0)
	_check("Si Kael se queda, le cuenta algo más", "villager_old_man_more" in _said and Story.heard(StoryMarks.villager(&"old_man_more")))


func _camps() -> void:
	var fires: Array[Node] = get_tree().get_nodes_in_group("campfires")
	_check("Las fogatas (menos la primera) tienen su recuerdo", fires.filter(func(f: Node) -> bool: return (f as Campfire).memory != &"").size() == fires.size() - 1)
	for f: Campfire in fires:
		_check("…que existe (%s)" % f.memory, f.memory == &"" or VoiceLines.LINES[&"narrator"].has(f.memory))
	Voice.reset()
	Story.mark_heard(&"story_camp_first")
	var second := fires.filter(func(f: Node) -> bool: return (f as Campfire).memory != &"")[0] as Campfire
	second.rest(_player)
	_check("La primera noche en una fogata la recuerda el anciano", Story.heard(second.memory))
	Voice.reset()
	Story.act = 1
	if _player.frank.mode != Frank.Mode.PERCHED:
		_check("Sin Frank no hay conversación", not CampTalk.begin(_player))
		_player.frank.mode = Frank.Mode.PERCHED
	_put(second.global_position + Vector3(1.6, 0.2, 0.0))
	second.rest(_player)
	await _until(func() -> bool: return "frank_camp_1" in _said, 12.0)
	_check("Las siguientes, Kael habla con Frank", "kael_camp_1" in _said and "frank_camp_1" in _said)
	_check("…y la próxima vez, de otra cosa", CampTalk.next_talk() == 2)


func _put(at: Vector3) -> void:
	_player.global_position = at
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()


func _until(done: Callable, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0 and not done.call():
		await get_tree().process_frame
		left -= get_process_delta_time()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check(what: String, ok: bool) -> void:
	print("  %s %s" % ["ok   " if ok else "FALLO", what])
	if not ok:
		_failures += 1
