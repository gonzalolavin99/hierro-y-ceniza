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


func _ready() -> void:
	add_to_group("ambience")
	_rng.randomize()
	wind = AudioStreamPlayer.new()
	wind.bus = AudioMix.AMBIENT
	wind.stream = _loop(DIR + "wind_loop.wav")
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
	wind.volume_db = move_toward(wind.volume_db, WIND_DB - 8.0 if silent else (WIND_HIGH_DB if high else WIND_DB), delta * (8.0 if silent else 3.0))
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
