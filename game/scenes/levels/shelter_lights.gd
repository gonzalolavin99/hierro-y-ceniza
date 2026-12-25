class_name ShelterLights
extends Node
## Si suena el cuerno, detrás de la muralla se apagan las luces, tienda a tienda (docs/22 §3.5): nadie sale a pelear, es gente
## que esconde a los suyos. Vuelven cuando Kael envaina, o cuando los de la puerta dejan de pelear.

const EVERY: float = 0.7
const CALM: float = 6.0

var dark: bool = false
var _next: float = 0.0
var _calm: float = 0.0


func _ready() -> void:
	add_to_group("shelter_lights")


func go_dark() -> void:
	dark = true
	_calm = 0.0


func tents() -> Array:
	var all: Array = get_tree().get_nodes_in_group("lit_tents")
	all.sort_custom(func(a: LitTent, b: LitTent) -> bool: return a.global_position.z < b.global_position.z)
	return all


func _physics_process(delta: float) -> void:
	if dark:
		var player := get_tree().get_first_node_in_group("player") as Player
		_calm = 0.0 if _fighting() else _calm + delta
		if player and (player.sword_lowered or _calm >= CALM):
			dark = false
	_next -= delta
	if _next > 0.0:
		return
	for tent: LitTent in tents():
		if tent.lit == dark:
			tent.set_lit(not dark)
			_next = EVERY
			return


func _fighting() -> bool:
	return get_tree().get_nodes_in_group("enemies").any(func(e: Enemy) -> bool: return e.cordon and e.alerted and not e.is_dead())
