class_name BossTalk
extends Node
## Lo que un jefe le dice a Kael en mitad del duelo (docs/21 §C): cuando se venda, cuando para bien varios golpes, cuando se
## queda lejos y cuando ya le ha quitado media vida. Cada uno con lo suyo: Bram pide silencio, Orme piensa en el agua. No avisa de
## ningún ataque ni da pistas. Las frases: VoiceLines "heal_seen", "parried", "far" y "half" de cada jefe.

const EVENTS: Array[StringName] = [&"heal_seen", &"parried", &"far", &"half"]
## Paradas buenas para que lo comente, metros que son "lejos" (Ilse pelea de lejos) y segundos que espera.
const PARRIES: int = 5
const FAR: float = 9.0
const FAR_SHOOTER: float = 15.0
const FAR_TIME: float = 5.0

var _boss: Enemy
var _player: Player
var _bandages: int = 0
var _parries: int = 0
var _away: float = 0.0
var _half_said: bool = false


func _ready() -> void:
	name = "BossTalk"
	_boss = get_parent() as Enemy


func _physics_process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
		if _player:
			_bandages = _player.bandages
			_player.bandages_changed.connect(_on_bandages)
			_player.deflected.connect(_on_deflected)
		return
	if not fighting():
		_parries = 0
		_away = 0.0
		if _boss.health.ratio() > 0.95 and _boss.phase() == 1:
			_half_said = false
		return
	if not _half_said and _boss.health.ratio() < 0.5:
		_half_said = _say(&"half")
	var far: float = FAR_SHOOTER if _boss.ranged else FAR
	_away = _away + delta if _boss.global_position.distance_to(_player.global_position) > far else 0.0
	if _away > FAR_TIME:
		_away = 0.0
		_say(&"far")


## En pleno duelo, los dos en pie y sin ninguna escena.
func fighting() -> bool:
	if _boss.is_dead() or _player.is_dead() or _boss.state_name() in [&"Broken", &"Scripted", &"Dead", &"Rally"]:
		return false
	if get_tree().get_first_node_in_group("cutscene") != null:
		return false
	for arena in get_tree().get_nodes_in_group("arenas"):
		if arena.has_method("is_active") and arena.is_active():
			return true
	return false


func _on_bandages(count: int) -> void:
	if count < _bandages and fighting():
		_say(&"heal_seen")
	_bandages = count


func _on_deflected() -> void:
	if not fighting():
		return
	_parries += 1
	if _parries >= PARRIES:
		_parries = 0
		_say(&"parried")


func _say(event: StringName) -> bool:
	return VoiceLines.LINES.get(_boss.voice, {}).has(event) and Voice.say(_boss.voice, event, _boss.lock_point())
