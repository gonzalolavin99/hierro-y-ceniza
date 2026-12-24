class_name MountainBoy
extends Enemy
## El muchacho del Colladito (Acto II, docs/18 §4): un trampero demasiado joven que pelea mal. Con poca vida, o con la
## postura rota, suelta el cuchillo, se arrodilla y suplica. Desde ahí ya no es un enemigo: no se le fija ni pide golpe
## mortal. Kael elige: golpearlo (muere) o irse. El juego no dice nada.
## Si Kael se aleja, descansa o muere sin tocarlo, queda perdonado y más tarde aparece en Alto Refugio (RefugeFolk).
## Marcas: boy_surrendered, boy_spared, boy_killed (StoryMarks).

const SURRENDER_AT: float = 0.45
const SPARE_RANGE: float = 20.0
## Silencio cuando Kael lo deja ir.
const SILENCE: float = 12.0

var surrendered: bool = false
var _pending_line: bool = false


func _ready() -> void:
	super()
	add_to_group("world_changers")
	died.connect(_on_died)
	Story.changed.connect(_sync)
	_sync.call_deferred()


## ¿Lo dejó vivir?
static func is_spared() -> bool:
	return Story.heard(StoryMarks.BOY_SPARED) and not Story.heard(StoryMarks.BOY_KILLED)


## Partida cargada: si aquello ya pasó, aquí no hay nadie. (Si se rindió y Kael salió del juego, es que se fue.)
func _sync() -> void:
	if surrendered or is_dead() or not visible:
		return
	if Story.heard(StoryMarks.BOY_KILLED) or Story.heard(StoryMarks.BOY_SPARED):
		_vanish()
	elif Story.heard(StoryMarks.BOY_SURRENDERED):
		_vanish()
		Story.mark_heard(StoryMarks.BOY_SPARED)


func has_target() -> bool:
	return not surrendered and super()


func receive_hit(hit: HitData) -> int:
	if surrendered:
		if is_dead() or not hit.attacker is Player:
			return HitData.Result.IGNORED
		var contact: Vector3 = global_position + Vector3.UP * 1.0
		Sfx.play(&"bolt_hit" if hit.ranged else &"hit", contact)
		CombatFX.blood(contact)
		CombatFX.hitstop(0.05)
		_kill()
		return HitData.Result.HIT
	var result: int = super(hit)
	if not is_dead() and not surrendered and health.ratio() <= SURRENDER_AT:
		surrender()
	return result


func receive_blast(origin: Vector3, damage: float, posture_damage: float) -> void:
	if surrendered:
		_kill()
		return
	super(origin, damage, posture_damage)
	if not is_dead() and not surrendered and health.ratio() <= SURRENDER_AT:
		surrender()


func receive_smoke() -> void:
	if not surrendered:
		super()


func receive_snare(damage: float, posture_damage: float) -> void:
	if not surrendered:
		super(damage, posture_damage)


## En vez de quedar expuesto a un golpe mortal, se rinde.
func _on_posture_broken() -> void:
	surrender()


func _on_health_depleted() -> void:
	surrender()


func surrender() -> void:
	if surrendered or is_dead():
		return
	surrendered = true
	xp_reward = 0
	Squad.end_turn(self)
	remove_from_group("enemies")
	if target and target.lock_target == self:
		target.lock_target = null
	state_machine.transition_to(&"Surrender")
	_pending_line = true
	Story.mark_heard(StoryMarks.BOY_SURRENDERED)
	if target:
		SaveGame.save(target)


func _physics_process(delta: float) -> void:
	super(delta)
	if not surrendered or is_dead() or target == null or target.is_dead():
		return
	if _pending_line:
		_pending_line = not Voice.say(voice, &"surrender", lock_point())
	if distance_to_target() > SPARE_RANGE:
		_spare()


func _spare() -> void:
	if Story.heard(StoryMarks.BOY_SPARED):
		return
	Story.mark_heard(StoryMarks.BOY_SPARED)
	var ambience := get_tree().get_first_node_in_group("ambience") as Ambience
	if ambience:
		ambience.hold_silence(SILENCE)
	if target.frank and target.frank.advisor:
		target.frank.advisor.keep_quiet(SILENCE)
	SaveGame.save(target)


func _kill() -> void:
	deathblows_left = 0
	health.current = 0.0
	health.changed.emit(0.0, health.max_health)
	state_machine.transition_to(&"Dead")


func _on_died() -> void:
	Story.mark_heard(StoryMarks.BOY_KILLED)
	if target:
		SaveGame.save(target)


## Muerto no vuelve.
func reset_to_post() -> void:
	if is_dead():
		_vanish()
	elif visible and not surrendered:
		super()


## Kael descansó o murió. Rendido y sin tocarlo: se ha ido.
func on_world_reset() -> void:
	if not visible or not (surrendered or is_dead()):
		return
	if not is_dead():
		Story.mark_heard(StoryMarks.BOY_SPARED)
		if target:
			SaveGame.save(target)
	_vanish()


func _vanish() -> void:
	visible = false
	remove_from_group("enemies")
	set_vulnerable(false)
	set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
