class_name AttackPattern
extends Resource
## Un ataque de enemigo: uno o varios tajos seguidos. Cada ataque es un archivo de game/data/attacks/ (se abre y
## se ajusta en el editor, sin tocar código). Se piden por su nombre de archivo con AttackPattern.find(&"single").

const DIR: String = "res://data/attacks/"

## Para qué sirve y cómo se responde (solo lo lee quien ajusta el juego).
@export_multiline var notes: String = ""
@export var swings: Array[AttackSwing] = []

@export_group("Versión retrasada")
## Qué tajo se aguanta en alto (−1 = este ataque nunca se retrasa) y cuántos segundos. SIEMPRE lo mismo, para
## que el jugador lo aprenda, como en Sekiro. La mente decide si la usa (EnemyMind.wants_delay).
@export var hold_swing: int = -1
@export var hold_seconds: float = 0.0

@export_group("Encadenado")
## A veces, al terminar sin que le desvíen, sigue con este otro ataque sin volver a la guardia (nunca más de uno).
@export var follow: StringName = &""
@export_range(0.0, 1.0) var follow_chance: float = 0.0

static var _cache: Dictionary[StringName, AttackPattern] = {}


func can_hold() -> bool:
	return hold_swing >= 0


static func has(id: StringName) -> bool:
	return _cache.has(id) or ResourceLoader.exists(DIR + id + ".tres")


## El ataque con ese nombre. Si no existe, avisa y devuelve el tajo simple (nunca null).
static func find(id: StringName) -> AttackPattern:
	if not _cache.has(id):
		if not has(id):
			push_error("No existe el ataque «%s» en %s" % [id, DIR])
			return find(&"single") if id != &"single" else AttackPattern.new()
		_cache[id] = load(DIR + id + ".tres") as AttackPattern
	return _cache[id]


## Todos los ataques del juego, por orden alfabético.
static func all_names() -> Array[StringName]:
	var result: Array[StringName] = []
	for file in ResourceLoader.list_directory(DIR):
		if file.ends_with(".tres"):
			result.append(StringName(file.get_basename()))
	result.sort()
	return result
