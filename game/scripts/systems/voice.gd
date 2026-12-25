extends Node
## Voces de los personajes: elige una línea del evento (VoiceLines), respeta su probabilidad y su
## pausa para no saturar, reproduce el audio si existe y avisa del subtítulo si es una frase.
## Para que no se pisen: cada personaje dice una cosa a la vez, suenan como mucho MAX_VOICES a la vez
## (gana la más importante, VoiceLines.EVENT_PRIORITY) y el narrador, cuando habla, calla a los demás.
## Uso: Voice.say(&"kael", &"hurt", posicion)

signal spoken(speaker: StringName, event: StringName, line_id: String)
signal subtitle(text: String, speaker_name: String, seconds: float)

const VOICE_DIR: String = "res://assets/audio/voice/"
const EXTENSIONS: Array[String] = ["mp3", "ogg", "wav"]
const POOL_SIZE: int = 6
## Voces a la vez en toda la escena (sin contar al narrador, que va solo).
const MAX_VOICES: int = 2

## Cuánto dura (s) lo último que se dijo (las escenas esperan a que termine cada frase).
var last_seconds: float = 0.0
## Solo para pruebas: ignora la probabilidad (habla siempre que la pausa lo permita).
var always_speak: bool = false

var _last_time: Dictionary = {}  # "personaje/evento" -> segundos de juego
## Reloj en tiempo de juego (se detiene en pausa y en la pausa de impacto), para medir las pausas entre voces.
## En una escena con su decorado (StagedScene) todos hablan como el narrador: sin lugar en el mapa y de uno en uno.
var staged: bool = false
var _clock: float = 0.0
var _last_line: Dictionary = {}  # "personaje/evento" -> id
var _pool: Array[AudioStreamPlayer3D] = []
var _next: int = 0
var _narrator: AudioStreamPlayer
## Quién está hablando ahora: personaje -> {priority, until (reloj de juego), player}.
var _active: Dictionary = {}
## Cuánto están bajadas ahora la música y el ambiente (dB).
var _duck: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL_SIZE:
		var p := AudioStreamPlayer3D.new()
		p.unit_size = 10.0
		p.max_distance = 50.0
		p.bus = AudioMix.VOICE
		add_child(p)
		_pool.append(p)
	_narrator = AudioStreamPlayer.new()
	_narrator.bus = AudioMix.VOICE
	add_child(_narrator)


func _process(delta: float) -> void:
	if not get_tree().paused:
		_clock += delta
	_update_duck(delta)


## Mientras alguien habla, la música y el ambiente bajan (DUCK_DB) para que se entienda; luego vuelven.
func _update_duck(delta: float) -> void:
	var target: float = AudioMix.DUCK_DB if anyone_speaking() else 0.0
	_duck = move_toward(_duck, target, delta * (24.0 if target < _duck else 8.0))
	for bus: StringName in [AudioMix.MUSIC, AudioMix.AMBIENT]:
		AudioMix.duck(bus, _duck)


## ¿Está sonando alguna voz ahora?
func anyone_speaking() -> bool:
	if _narrator.playing:
		return true
	for p in _pool:
		if p.playing:
			return true
	return false


## Intenta que `speaker` diga algo del `event`. Devuelve true si habló.
func say(speaker: StringName, event: StringName, at: Vector3 = Vector3.ZERO) -> bool:
	var events: Dictionary = VoiceLines.LINES.get(speaker, {})
	if not events.has(event):
		return false
	var data: Dictionary = events[event]
	var key: String = "%s/%s" % [speaker, event]
	var now: float = _clock
	if now - _last_time.get(key, -1000.0) < data["cooldown"]:
		return false
	if not always_speak and randf() > data["chance"]:
		return false
	var priority: int = VoiceLines.EVENT_PRIORITY.get(event, 1)
	if not _make_room(speaker, priority):
		return false
	_last_time[key] = now
	var line: Dictionary = _pick(data["lines"], _last_line.get(key, ""))
	_last_line[key] = line["id"]
	var played: Array = _play(speaker, line["id"], at)
	var seconds: float = played[0]
	# Sin audio, se estima cuánto "ocupa" la línea (para los turnos y los subtítulos).
	var busy: float = seconds if seconds > 0.0 else (0.5 + String(line.get("es", "")).length() * 0.05)
	last_seconds = busy
	_active[speaker] = {"priority": priority, "until": _clock + busy, "player": played[1], "phrase": line.has("es"), "line": line}
	# Con los subtítulos apagados siguen saliendo los de lo que no se puede entender de oído: las frases que aún
	# no tienen audio y los chillidos de Frank.
	if line.has("es") and (Settings.subtitles_on() or seconds <= 0.0 or line.has("chirp")):
		var text: String = line["es"]
		subtitle.emit(text, line.get("name", VoiceLines.SPEAKER_NAMES.get(speaker, "")), maxf(seconds + 0.6, 1.5 + text.length() * 0.05))
	spoken.emit(speaker, event, line["id"])
	return true


## Olvida las pausas y calla a todos (al reaparecer o en pruebas).
func reset() -> void:
	_last_time.clear()
	for speaker: StringName in _active.keys():
		_silence(speaker)


## Lo que le queda (s) a la frase que se está diciendo: del narrador y los de su voz o, con `anyone`, de cualquiera.
## Los gritos y esfuerzos no cuentan. Quien quiera hablar después espera este rato, y así nadie se come el final de una frase.
func phrase_left(anyone: bool = false) -> float:
	_prune()
	var left: float = 0.0
	for speaker: StringName in _active:
		if _active[speaker]["phrase"] and (anyone or speaker in VoiceLines.NARRATORS):
			left = maxf(left, _active[speaker]["until"] - _clock)
	return left


## Vuelve a mandar el subtítulo de lo que se está diciendo (al empezar una escena, que tiene los suyos).
func repeat_subtitle() -> void:
	var left: float = phrase_left(true)
	for speaker: StringName in _active:
		if left > 0.0 and _active[speaker]["phrase"] and is_equal_approx(_active[speaker]["until"] - _clock, left):
			var line: Dictionary = _active[speaker]["line"]
			if Settings.subtitles_on() or line.has("chirp"):
				subtitle.emit(line["es"], line.get("name", VoiceLines.SPEAKER_NAMES.get(speaker, "")), left)
			return


## ¿Está hablando ahora este personaje?
func is_speaking(speaker: StringName) -> bool:
	_prune()
	return _active.has(speaker)


## Cuántas voces suenan ahora.
func active_count() -> int:
	_prune()
	return _active.size()


## Decide si `speaker` puede hablar ya con esta importancia, callando a quien haga falta.
func _make_room(speaker: StringName, priority: int) -> bool:
	_prune()
	var narrator: bool = staged or speaker in VoiceLines.NARRATORS
	if narrator:
		for other: StringName in _active.keys():
			_silence(other)
		return true
	for other: StringName in _active:
		if other in VoiceLines.NARRATORS:
			return false  # Nadie pisa al narrador.
	if _active.has(speaker):
		if priority <= _active[speaker]["priority"]:
			return false  # Ya está diciendo algo igual o más importante.
		_silence(speaker)
	if _active.size() >= MAX_VOICES:
		var weakest: StringName = &""
		for other: StringName in _active:
			if weakest == &"" or _active[other]["priority"] < _active[weakest]["priority"]:
				weakest = other
		if priority <= _active[weakest]["priority"]:
			return false
		_silence(weakest)
	return true


func _silence(speaker: StringName) -> void:
	var player: Node = _active[speaker]["player"]
	if player and player.has_method("stop"):
		player.call("stop")
	_active.erase(speaker)


func _prune() -> void:
	for speaker: StringName in _active.keys():
		if _active[speaker]["until"] <= _clock:
			_active.erase(speaker)


func _pick(lines: Array, avoid: String) -> Dictionary:
	if lines.size() == 1:
		return lines[0]
	var options: Array = lines.filter(func(l: Dictionary) -> bool: return l["id"] != avoid)
	return options.pick_random()


## Reproduce el archivo de la línea si existe. Devuelve [duración (0 si no hay audio), reproductor o null].
func _play(speaker: StringName, id: String, at: Vector3) -> Array:
	var stream: AudioStream = null
	for ext in EXTENSIONS:
		var path: String = "%s%s/%s.%s" % [VOICE_DIR, speaker, id, ext]
		if ResourceLoader.exists(path):
			stream = load(path)
			break
	if stream == null:
		return [0.0, null]
	if staged or speaker in VoiceLines.NARRATORS:
		_narrator.stream = stream
		_narrator.play()
		return [stream.get_length(), _narrator]
	var p: AudioStreamPlayer3D = _pool[_next]
	_next = (_next + 1) % POOL_SIZE
	p.stream = stream
	p.pitch_scale = randf_range(0.97, 1.03)
	p.volume_db = VoiceLines.VOLUME_DB.get(speaker, 0.0)
	p.global_position = at
	p.play()
	return [stream.get_length(), p]
