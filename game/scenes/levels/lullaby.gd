class_name Lullaby
extends AudioStreamPlayer3D
## Alguien canta bajito al otro lado de la muralla (docs/22 §3.4): la melodía del salón del Regente, que era la nana de Lira.
## Solo se oye desde el campo de la última fogata, y se calla si hay pelea o si apagan las luces. tools/gen_music.py.

const PATH: String = "res://assets/audio/music/lullaby.wav"
const HEARD_FROM: float = 150.0
const HEARD_TO: float = 199.0
const REST: float = 11.0
const LOUD_DB: float = -3.0
const SILENT_DB: float = -50.0

var _player: Player
var _left: float = 2.0


func _ready() -> void:
	add_to_group("lullaby")
	bus = AudioMix.AMBIENT
	stream = load(PATH) as AudioStream
	unit_size = 34.0
	max_distance = 130.0
	attenuation_filter_cutoff_hz = 3200.0
	volume_db = SILENT_DB


func can_be_heard() -> bool:
	if _player == null or _player.is_dead():
		return false
	var z: float = Relief.to_plan(_player.global_position).z
	var ambience := get_tree().get_first_node_in_group("ambience") as Ambience
	var lights := get_tree().get_first_node_in_group("shelter_lights") as ShelterLights
	return z > HEARD_FROM and z < HEARD_TO and not (ambience and ambience.in_danger()) and not (lights and lights.dark)


func _process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	var on: bool = can_be_heard()
	volume_db = move_toward(volume_db, LOUD_DB if on else SILENT_DB, delta * (12.0 if on else 30.0))
	if playing:
		if not on and volume_db <= SILENT_DB:
			stop()
		return
	_left -= delta
	if on and _left <= 0.0:
		_left = REST
		play()
