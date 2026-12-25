extends Node
## La historia: en qué acto va el relato y qué narraciones del anciano ya sonaron (cada una, una sola vez
## por partida). Las frases están en VoiceLines (narrador, eventos "story_*"); el guion en docs/11_GUION.md.
## Uso: Story.narrate(&"story_prologue") · Story.death_event() · Story.act = 2

## Acto del relato (1–4). Cambia las frases del anciano al morir.
## Avisa cuando cambia la partida entera (nueva o cargada), para que el mundo se recoloque (Frank, la red…).
signal changed

var act: int = 1:
	set(value):
		act = clampi(value, 1, 4)
var _heard: Dictionary = {}  # evento -> true
## Narraciones que esperan a que acabe la frase de antes (o la escena): se dicen por orden.
var _queue: Array[StringName] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func _process(_delta: float) -> void:
	if _queue.is_empty() or Voice.phrase_left() > 0.0 or get_tree().get_first_node_in_group("cutscene") != null:
		return
	Voice.say(&"narrator", _queue.pop_front())


## Hace hablar al anciano si esa narración aún no sonó; si ya hay una frase suya a medias, la dirá después.
## Devuelve true si habló (o va a hablar).
func narrate(event: StringName) -> bool:
	if _heard.has(event):
		return false
	if Voice.phrase_left() > 0.0:
		_queue.append(event)
	elif not Voice.say(&"narrator", event):
		return false
	_heard[event] = true
	return true


func heard(event: StringName) -> bool:
	return _heard.has(event)


## Marca una narración o escena como ya vista (sin hacer hablar a nadie).
func mark_heard(event: StringName) -> void:
	_heard[event] = true


## Quita una marca: solo para lo que se puede deshacer (una compuerta que se vuelve a girar).
func unmark(event: StringName) -> void:
	_heard.erase(event)


## ¿Toca la escena del prólogo? Solo en la partida real (la escena principal) y si aún no se vio.
func should_play_prologue() -> bool:
	var scene: Node = get_tree().current_scene
	var main: String = GameInfo.GAME_SCENE
	return scene != null and scene.scene_file_path == main and not heard(StoryMarks.SCENE_PROLOGUE)


## Al aparecer Kael: si es una partida nueva, empieza con la escena del prólogo.
func start_if_new() -> void:
	if should_play_prologue():
		play_prologue()


## Pone la escena del prólogo (el juego queda en pausa hasta que termine o se salte).
func play_prologue() -> PrologueScene:
	# Su primera frase es la del prólogo: que la zona del inicio no la repita.
	mark_heard(&"story_prologue")
	get_tree().paused = true
	var scene := PrologueScene.new()
	get_tree().root.add_child(scene)
	scene.finished.connect(_on_prologue_finished)
	return scene


func _on_prologue_finished() -> void:
	mark_heard(StoryMarks.SCENE_PROLOGUE)
	get_tree().paused = false
	SaveGame.save(get_tree().get_first_node_in_group("player") as Player)


## Pone uno de los dos finales (&"legend" o &"trial"): el juego queda en pausa; luego, los créditos y el menú.
func play_ending(ending: StringName) -> EndingScene:
	get_tree().paused = true
	var scene: EndingScene = TrialEnding.new() if ending == &"trial" else LegendEnding.new()
	get_tree().root.add_child(scene)
	scene.finished.connect(_on_ending_finished.bind(ending))
	return scene


## La partida no se cierra: "Continuar" lleva a la última fogata, con Aren esperando y la conversación por delante.
func _on_ending_finished(ending: StringName) -> void:
	mark_heard(StoryMarks.ENDING_TRIAL if ending == &"trial" else StoryMarks.ENDING_LEGEND)
	unmark(StoryMarks.SCENE_AREN)
	var player := get_tree().get_first_node_in_group("player") as Player
	if player:
		player.set_spawn(Relief.arrival(&"frontier", FrontierLayout.LAST_FIRE + Vector3(2.2, 0.1, 0.0)), 180.0)
		SaveGame.save(player)


## Evento de voz del anciano al morir Kael, según el acto.
func death_event() -> StringName:
	return &"player_death" if act <= 1 else StringName("player_death_%d" % act)


## Partida nueva: acto 1 y ninguna narración oída.
func reset() -> void:
	act = 1
	_heard.clear()
	_queue.clear()
	changed.emit()


func to_dict() -> Dictionary:
	return {"act": act, "heard": _heard.keys().map(func(e: StringName) -> String: return String(e))}


func from_dict(data: Dictionary) -> void:
	reset()
	var saved_act: Variant = data.get("act", 1)
	act = clampi(int(saved_act), 1, 4) if (saved_act is int or saved_act is float) else 1
	var heard: Variant = data.get("heard", [])
	for event in (heard if heard is Array else []):
		if event is String:
			_heard[StringName(event)] = true
	changed.emit()
