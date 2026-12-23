class_name AudioMix
extends RefCounted
## Canales de mezcla del sonido (revisión del estudio, audio): cada sonido va a su canal, y así se puede subir o
## bajar cada uno aparte (opciones: Settings) y la música baja sola cuando alguien habla.
## Los canales están en game/default_bus_layout.tres (Godot los carga al arrancar).
## - Musica: la música (duelo, prólogo, exploración).
## - Voz: lo que se habla (personajes, narrador, chillidos de Frank).
## - Efectos: golpes, pasos, armas, fuego cercano.
## - Ambiente: los sonidos de fondo (viento, río, pájaros lejanos, la hoguera de la ropa de la aldea).

const MUSIC: StringName = &"Musica"
const VOICE: StringName = &"Voz"
const SFX: StringName = &"Efectos"
const AMBIENT: StringName = &"Ambiente"
const ALL: Array[StringName] = [MUSIC, VOICE, SFX, AMBIENT]
## Cuánto bajan la música y el ambiente mientras alguien habla (para que se entienda la voz).
const DUCK_DB: float = -6.0


## Volumen de cada canal elegido en las opciones (dB; 0 = tope). El silencio total se hace apagando el canal.
static var _user_db: Dictionary[StringName, float] = {}


## Volumen que elige el jugador, de 0 (nada) a 1 (tope).
static func set_user_level(bus: StringName, level: float) -> void:
	var i: int = bus_index(bus)
	if i < 0:
		return
	_user_db[bus] = linear_to_db(maxf(level, 0.001))
	AudioServer.set_bus_mute(i, level <= 0.0)
	AudioServer.set_bus_volume_db(i, _user_db[bus])


## Baja un canal `db` por debajo de lo que eligió el jugador (mientras alguien habla).
static func duck(bus: StringName, db: float) -> void:
	var i: int = bus_index(bus)
	if i >= 0:
		AudioServer.set_bus_volume_db(i, _user_db.get(bus, 0.0) + db)


static func bus_index(bus: StringName) -> int:
	return AudioServer.get_bus_index(bus)


static func volume(bus: StringName) -> float:
	var i: int = bus_index(bus)
	return AudioServer.get_bus_volume_db(i) if i >= 0 else 0.0
