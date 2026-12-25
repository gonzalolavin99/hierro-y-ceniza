class_name Ambience
extends Node3D
## Sonido de ambiente del Paso de Hierro (revisión del estudio, audio: "el silencio tiene que tener aire"). Todo
## va al canal Ambiente, que baja solo cuando alguien habla (AudioMix).
## - Viento en bucle; sopla más fuerte arriba, en la fortaleza.
## - La fortaleza, solo arriba: lona, cadenas, madera que cruje y un martillo lejano.
## - Rumor del arroyo junto al sendero del atajo (sonido 3D: se oye más cerca de él).
## - Murmullo de gente dentro de las casas de la aldea (3D). Se calla si hay un soldado en alerta cerca, y vuelve.
## - Pájaros lejanos de vez en cuando, en el camino, la aldea y el bosque (solo se oyen; aprobado por el
##   jugador el 2026-11-09). Callan en el duelo con un jefe.
## - Música de exploración muy suave, y una capa de tensión que entra cuando un enemigo cercano te descubre y se
##   va al calmarse (mismo tempo: entra en el mismo punto del compás). Calla en el duelo con un jefe, que pone
##   su propia música. (Aviso del jugador, 2026-11-11: "no sentí música de fondo".)
## - Lo que se oye lejos en cada zona (FAR), el eco de cada sitio (ECHO) y el techo, que apaga el viento (docs/21 §C).
## Sonidos de tools/gen_ambient.py; música de tools/gen_music.py.

const DIR: String = "res://assets/audio/ambient/"
const WIND_DB: float = -17.0
const WIND_HIGH_DB: float = -11.0
const FORTRESS_DB: float = -13.0
const RIVER_DB: float = -6.0
const MURMUR_DB: float = -7.0
## Segundos de silencio en las casas tras una alerta, y a qué distancia (m) la oyen.
const HUSH_TIME: float = 9.0
const HUSH_RANGE: float = 30.0
const BIRD_DB: float = -14.0
## Cada cuánto canta un pájaro (s) y a qué distancia de Kael (m).
const BIRD_EVERY: Vector2 = Vector2(5.0, 13.0)
const BIRD_DISTANCE: Vector2 = Vector2(18.0, 40.0)
## Por encima de esta altura (la fortaleza) sopla más el viento y no hay pájaros.
const HIGH_Y: float = 3.0

## Lo que se oye lejos en cada zona (ZoneMood): [sonido, cada cuántos segundos, volumen, a qué distancia (m)]. Cuenta cosas:
## en la aldea y en el abrigo tosen; en el Alto Refugio, nadie. En la Ciudad del Río se trabaja… hasta que cae Orme.
const FAR: Dictionary = {
	&"aldea": [[&"door", Vector2(24, 50), -15.0, Vector2(16, 30)], [&"bucket", Vector2(30, 60), -15.0, Vector2(16, 30)], [&"leaves", Vector2(12, 26), -21.0, Vector2(12, 26)], [&"creak", Vector2(22, 46), -18.0, Vector2(12, 24)]],
	&"bosque": [[&"leaves", Vector2(6, 13), -17.0, Vector2(8, 24)], [&"branch", Vector2(18, 42), -13.0, Vector2(16, 34)], [&"gust", Vector2(24, 48), -20.0, Vector2(20, 36)], [&"trunk", Vector2(14, 34), -16.0, Vector2(12, 28)]],
	&"fortaleza": [[&"gust", Vector2(11, 24), -16.0, Vector2(16, 34)], [&"flap", Vector2(12, 28), -15.0, Vector2(10, 22)], [&"pebbles", Vector2(30, 70), -14.0, Vector2(18, 34)]],
	&"montana": [[&"gust", Vector2(8, 18), -13.0, Vector2(16, 36)], [&"pebbles", Vector2(20, 45), -12.0, Vector2(16, 34)], [&"ice", Vector2(32, 75), -9.0, Vector2(30, 48)], [&"snowfall", Vector2(16, 38), -14.0, Vector2(10, 26)]],
	&"refugio": [[&"cowbell", Vector2(9, 22), -15.0, Vector2(18, 38)], [&"axe", Vector2(18, 38), -12.0, Vector2(18, 34)], [&"bucket", Vector2(26, 52), -14.0, Vector2(14, 28)], [&"door", Vector2(26, 55), -15.0, Vector2(14, 28)], [&"gust", Vector2(24, 50), -20.0, Vector2(20, 36)]],
	&"atalaya": [[&"gust", Vector2(5, 11), -11.0, Vector2(12, 30)], [&"ice", Vector2(18, 40), -8.0, Vector2(28, 46)], [&"snowfall", Vector2(20, 44), -15.0, Vector2(12, 26)]],
	&"ciudad": [[&"drip", Vector2(6, 15), -17.0, Vector2(6, 16)], [&"creak", Vector2(14, 30), -16.0, Vector2(12, 26)], [&"hammer", Vector2(12, 28), -14.0, Vector2(18, 36)], [&"bucket", Vector2(14, 32), -13.0, Vector2(14, 28)], [&"door", Vector2(20, 44), -14.0, Vector2(14, 28)], [&"axe", Vector2(30, 60), -16.0, Vector2(20, 36)]],
	&"presa": [[&"drip", Vector2(8, 18), -17.0, Vector2(6, 16)], [&"creak", Vector2(16, 34), -13.0, Vector2(16, 32)], [&"gust", Vector2(14, 30), -17.0, Vector2(16, 34)], [&"hammer", Vector2(24, 48), -17.0, Vector2(26, 44)]],
	&"frontera": [[&"creak", Vector2(12, 26), -16.0, Vector2(14, 30)], [&"gust", Vector2(10, 22), -15.0, Vector2(14, 34)], [&"flap", Vector2(22, 46), -17.0, Vector2(14, 28)], [&"branch", Vector2(40, 80), -16.0, Vector2(20, 36)]],
	&"alto": [[&"gust", Vector2(10, 22), -15.0, Vector2(14, 34)], [&"flap", Vector2(18, 40), -17.0, Vector2(12, 26)], [&"creak", Vector2(14, 30), -15.0, Vector2(16, 30)]],
	&"pinar": [[&"branch", Vector2(14, 32), -13.0, Vector2(16, 34)], [&"trunk", Vector2(12, 28), -15.0, Vector2(12, 28)], [&"leaves", Vector2(8, 18), -19.0, Vector2(8, 24)]],
	&"vela": [[&"gust", Vector2(12, 26), -17.0, Vector2(16, 34)], [&"flap", Vector2(18, 38), -17.0, Vector2(16, 30)]],
	&"patio": [[&"gust", Vector2(8, 18), -15.0, Vector2(14, 34)], [&"flap", Vector2(20, 44), -18.0, Vector2(16, 30)]],
	&"amanecer": [[&"gust", Vector2(10, 22), -17.0, Vector2(14, 34)]],
	&"abrigo": [[&"spoon", Vector2(7, 17), -14.0, Vector2(7, 16)], [&"flap", Vector2(12, 28), -15.0, Vector2(9, 20)], [&"cough", Vector2(24, 50), -17.0, Vector2(12, 22)], [&"axe", Vector2(28, 60), -17.0, Vector2(18, 30)]],
}
## La tos sale de una casa de la aldea, no del aire: solo cerca de una (y se calla con la alarma, como todos).
const COUGH_EVERY: Vector2 = Vector2(20.0, 42.0)
const COUGH_RANGE: float = 22.0
const COUGH_DB: float = -13.0
## Lo que devuelven las paredes de cada zona (0–1): eco corto en el patio, largo en la garganta. Bajo techo, INDOORS.
const ECHO: Dictionary[StringName, float] = {&"aldea": 0.02, &"bosque": 0.03, &"fortaleza": 0.12, &"montana": 0.09, &"refugio": 0.04, &"atalaya": 0.14,
	&"ciudad": 0.07, &"presa": 0.1, &"frontera": 0.03, &"alto": 0.06, &"pinar": 0.03, &"vela": 0.04, &"abrigo": 0.05, &"patio": 0.04, &"amanecer": 0.04}
const INDOORS: float = 0.2
## Bajo techo el viento se queda fuera (dB que pierde).
const INDOORS_DB: float = -9.0

const MUSIC_DIR: String = "res://assets/audio/music/"
const EXPLORE_DB: float = -13.0
const TENSION_DB: float = -11.0
const SILENT_DB: float = -60.0
## Un enemigo alerta y con Kael a esta distancia (o menos) pone la capa de tensión.
const TENSION_RANGE: float = 16.0

## ¿Suena la fortaleza (lona, cadenas, martillo) en lo alto? En la montaña no hay fortaleza.
@export var fortress_above: bool = true
## Música de exploración del nivel (todas duran lo mismo: la capa de tensión encaja con cualquiera).
@export var explore_track: String = "pass_explore.wav"
## El viento del nivel (en la montaña silba).
@export var wind_track: String = "wind_loop.wav"
## Dónde suena el arroyo.
@export var river_points: PackedVector3Array = PackedVector3Array()
## Casas con gente dentro.
@export var murmur_points: PackedVector3Array = PackedVector3Array()

var wind: AudioStreamPlayer
var fortress: AudioStreamPlayer
var explore: AudioStreamPlayer
var tension: AudioStreamPlayer
var birds_sung: int = 0
var murmurs: Array[AudioStreamPlayer3D] = []
var _hush_left: float = 0.0
var _silence_left: float = 0.0
var _birds: Array[AudioStream] = []
var _bird_player: AudioStreamPlayer3D
var _bird_left: float = 3.0
var _player: Player
var _rng := RandomNumberGenerator.new()
## Cuántas veces ha sonado cada cosa lejana, y cuánto le falta a cada una de la zona.
var far_heard: Dictionary[StringName, int] = {}
var indoors: bool = false
var _far_streams: Dictionary[StringName, Array] = {}
var _far_left: Dictionary[StringName, float] = {}
var _far_players: Array[AudioStreamPlayer3D] = []
var _far_zone: StringName = &""
var _cough_left: float = 12.0
var _roof_left: float = 0.0
var _mood: ZoneMood
static var _echo: AudioEffectReverb


func _ready() -> void:
	add_to_group("ambience")
	_rng.randomize()
	wind = AudioStreamPlayer.new()
	wind.bus = AudioMix.AMBIENT
	wind.stream = _loop(DIR + wind_track)
	wind.volume_db = WIND_DB
	wind.autoplay = true
	add_child(wind)
	fortress = AudioStreamPlayer.new()
	fortress.bus = AudioMix.AMBIENT
	fortress.stream = _loop(DIR + "fortress_loop.wav")
	fortress.volume_db = SILENT_DB
	fortress.autoplay = true
	add_child(fortress)
	explore = _music_player(explore_track, EXPLORE_DB)
	tension = _music_player("pass_tension.wav", SILENT_DB)
	for at in river_points:
		var river := AudioStreamPlayer3D.new()
		river.bus = AudioMix.AMBIENT
		river.stream = _loop(DIR + "river_loop.wav")
		river.volume_db = RIVER_DB
		river.unit_size = 6.0
		river.max_distance = 45.0
		river.autoplay = true
		river.position = at
		add_child(river)
	for at in murmur_points:
		var murmur := AudioStreamPlayer3D.new()
		murmur.bus = AudioMix.AMBIENT
		murmur.stream = _loop(DIR + "murmur_loop.wav")
		murmur.volume_db = MURMUR_DB
		murmur.unit_size = 3.0
		murmur.max_distance = 16.0
		murmur.position = at
		add_child(murmur)
		if murmur.stream:
			murmur.play(_rng.randf() * murmur.stream.get_length())  # Cada casa, a lo suyo.
		murmurs.append(murmur)
	Events.enemy_alerted.connect(_on_enemy_alerted)
	for i in range(1, 10):
		var path: String = "%sbird_%d.wav" % [DIR, i]
		if not ResourceLoader.exists(path):
			break
		_birds.append(load(path))
	_bird_player = AudioStreamPlayer3D.new()
	_bird_player.bus = AudioMix.AMBIENT
	_bird_player.unit_size = 14.0
	_bird_player.max_distance = 90.0
	add_child(_bird_player)
	_build_far()


func _process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
		if _player == null:
			return
	var high: bool = Relief.to_plan(_player.global_position).y > HIGH_Y
	if in_danger():
		_silence_left = 0.0  # Si hay pelea, la música manda.
	_silence_left = maxf(_silence_left - delta, 0.0)
	var silent: bool = is_silent()
	var blow: float = WIND_DB - 8.0 if silent else (WIND_HIGH_DB if high else WIND_DB) + (INDOORS_DB if indoors else 0.0)
	wind.volume_db = move_toward(wind.volume_db, blow, delta * (12.0 if indoors else (8.0 if silent else 3.0)))
	_update_room(delta)
	if not silent and not _boss_fight():
		_update_far(delta)
	fortress.volume_db = move_toward(fortress.volume_db, FORTRESS_DB if high and fortress_above and not _boss_fight() else SILENT_DB, delta * 30.0)
	_hush_left = maxf(_hush_left - delta, 0.0)
	for murmur in murmurs:
		murmur.volume_db = move_toward(murmur.volume_db, SILENT_DB if _hush_left > 0.0 or silent else MURMUR_DB, delta * (90.0 if _hush_left > 0.0 else 25.0))
	var fight: bool = _boss_fight()
	var target_explore: float = SILENT_DB if fight or silent else EXPLORE_DB
	var target_tension: float = TENSION_DB if (not fight and in_danger()) else SILENT_DB
	explore.volume_db = move_toward(explore.volume_db, target_explore, delta * 20.0)
	tension.volume_db = move_toward(tension.volume_db, target_tension, delta * (30.0 if target_tension > tension.volume_db else 12.0))
	if tension.playing and absf(tension.get_playback_position() - explore.get_playback_position()) > 0.1:
		tension.seek(explore.get_playback_position())  # Siempre en el mismo punto del compás.
	_bird_left -= delta
	if _bird_left <= 0.0:
		_bird_left = _rng.randf_range(BIRD_EVERY.x, BIRD_EVERY.y)
		if not high and not silent and not _boss_fight():
			sing()


func _build_far() -> void:
	for zone: StringName in FAR:
		for entry: Array in FAR[zone]:
			_load_far(entry[0])
	_load_far(&"cough")
	for i in 3:
		var p := AudioStreamPlayer3D.new()
		p.bus = AudioMix.AMBIENT
		p.unit_size = 14.0
		p.max_distance = 90.0
		add_child(p)
		_far_players.append(p)
	if _echo == null:
		_echo = AudioEffectReverb.new()
		_echo.room_size = 0.62
		_echo.damping = 0.55
		_echo.hipass = 0.25
		_echo.wet = 0.0
		AudioServer.add_bus_effect(AudioMix.bus_index(AudioMix.SFX), _echo)


func _load_far(sound: StringName) -> void:
	if _far_streams.has(sound):
		return
	var variants: Array = []
	for i in range(1, 10):
		var path: String = "%sfar_%s_%d.wav" % [DIR, sound, i]
		if not ResourceLoader.exists(path):
			break
		variants.append(load(path))
	_far_streams[sound] = variants


func _exit_tree() -> void:
	if _echo:
		_echo.wet = 0.0


## En qué zona está Kael (la del nivel; vacía si el nivel no tiene zonas).
func zone() -> StringName:
	if _mood == null:
		_mood = get_parent().find_child("ZoneMood", false, false) as ZoneMood
	return _mood.zone if _mood else &""


## ¿Hay techo encima? Suena más cerrado, y el viento se queda fuera.
func _update_room(delta: float) -> void:
	_roof_left -= delta
	if _roof_left <= 0.0:
		_roof_left = 0.4
		var head: Vector3 = _player.global_position + Vector3.UP * 1.9
		var up := PhysicsRayQueryParameters3D.create(head, head + Vector3.UP * 5.0, 1, [_player.get_rid()])
		indoors = not _player.get_world_3d().direct_space_state.intersect_ray(up).is_empty()
	if _echo:
		_echo.wet = move_toward(_echo.wet, INDOORS if indoors else ECHO.get(zone(), 0.0), delta * 0.15)


func _update_far(delta: float) -> void:
	var here: StringName = zone()
	if here != _far_zone:  # Cambia de sitio: cada cosa empieza en cualquier punto de su espera.
		_far_zone = here
		_far_left.clear()
		for entry: Array in FAR.get(here, []):
			_far_left[entry[0]] = _rng.randf_range(1.5, entry[1].y)
	for entry: Array in FAR.get(here, []):
		_far_left[entry[0]] -= delta
		if _far_left[entry[0]] <= 0.0:
			_far_left[entry[0]] = _rng.randf_range(entry[1].x, entry[1].y)
			if not _is_quiet(here, entry[0]):
				play_far(entry[0], entry[2], entry[3])
	_cough_left -= delta
	if _cough_left <= 0.0:
		_cough_left = _rng.randf_range(COUGH_EVERY.x, COUGH_EVERY.y)
		if here == &"aldea" and not is_hushed():
			for murmur in murmurs:
				if murmur.global_position.distance_to(_player.global_position) <= COUGH_RANGE:
					_play_far_at(&"cough", murmur.global_position, COUGH_DB)
					return


## Lo que deja de oírse por lo que ha hecho Kael: sin Orme, en la ciudad ya no trabaja nadie.
func _is_quiet(here: StringName, sound: StringName) -> bool:
	return here in [&"ciudad", &"presa"] and sound in [&"hammer", &"bucket", &"axe"] and Story.heard(StoryMarks.BOSS_ORME)


## Suena algo lejos, en cualquier dirección.
func play_far(sound: StringName, db: float, distance: Vector2) -> bool:
	if _player == null:
		return false
	var angle: float = _rng.randf() * TAU
	var far: float = _rng.randf_range(distance.x, distance.y)
	return _play_far_at(sound, _player.global_position + Vector3(cos(angle) * far, 3.0, sin(angle) * far), db)


func _play_far_at(sound: StringName, at: Vector3, db: float) -> bool:
	var variants: Array = _far_streams.get(sound, [])
	for p in _far_players:
		if not p.playing and not variants.is_empty():
			p.stream = variants[_rng.randi() % variants.size()]
			p.global_position = at
			p.volume_db = db + 6.0  # Ya llega bajo por la distancia: se compensa.
			p.pitch_scale = _rng.randf_range(0.93, 1.07)
			p.play()
			far_heard[sound] = far_heard.get(sound, 0) + 1
			return true
	return false


## Un soldado da la alarma: en las casas se callan de golpe.
func _on_enemy_alerted(enemy: Node3D) -> void:
	for murmur in murmurs:
		if murmur.global_position.distance_to(enemy.global_position) <= HUSH_RANGE:
			_hush_left = HUSH_TIME
			return


## Silencio: durante `seconds` callan la música, los pájaros y las casas; queda el viento, muy bajo. Para los
## momentos que pesan (Kael perdona al desertor; docs/15, D).
func hold_silence(seconds: float) -> void:
	_silence_left = maxf(_silence_left, seconds)


func is_silent() -> bool:
	return _silence_left > 0.0


## ¿Están callados en las casas, porque acaban de oír la alarma?
func is_hushed() -> bool:
	return _hush_left > 0.0


## ¿Hay un enemigo cerca que ya ha visto a Kael y va a por él?
func in_danger() -> bool:
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if enemy and not enemy.boss and not enemy.is_dead() and not enemy.asleep and enemy.has_target() 				and enemy.distance_to_target() <= TENSION_RANGE:
			return true
	return false


func _music_player(file: String, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = AudioMix.MUSIC
	p.stream = _loop(MUSIC_DIR + file)
	p.volume_db = db
	p.autoplay = true
	add_child(p)
	return p


## Un pájaro canta en algún sitio lejos de Kael.
func sing() -> bool:
	if _birds.is_empty() or _player == null:
		return false
	var angle: float = _rng.randf() * TAU
	var distance: float = _rng.randf_range(BIRD_DISTANCE.x, BIRD_DISTANCE.y)
	_bird_player.global_position = _player.global_position + Vector3(cos(angle) * distance, 8.0, sin(angle) * distance)
	_bird_player.stream = _birds[_rng.randi() % _birds.size()]
	_bird_player.volume_db = BIRD_DB
	_bird_player.pitch_scale = _rng.randf_range(0.92, 1.08)
	_bird_player.play()
	birds_sung += 1
	return true


func _boss_fight() -> bool:
	for arena in get_tree().get_nodes_in_group("arenas"):
		if arena.has_method("is_active") and arena.is_active():
			return true
	return false


static func _loop(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var stream := (load(path) as AudioStreamWAV).duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	return stream
