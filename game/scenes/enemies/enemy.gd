class_name Enemy
extends CharacterBody3D
## Enemigo humano base. Bloquea cuando no está atacando (como en Sekiro): la forma de vencerlo
## es presionar su postura con ataques y desvíos hasta romperla, y entonces dar el golpe mortal.

signal died
## Jefes: tras un golpe mortal que no es el último, pasa a la fase siguiente (2, 3…).
signal phase_changed(phase: int)
## Empieza la preparación de un ataque peligroso (aviso rojo). kind: HitData.Kind.
signal danger_warned(kind: int)

@export var display_name: String = "Soldado"
## Jefe: usa la barra grande de abajo (BossBar) en vez de la flotante, y aguanta varios golpes mortales.
@export var boss: bool = false
## Golpes mortales que hacen falta para vencerlo (los jefes, más de uno: uno por fase).
@export var deathblows: int = 1
## Tantos golpes seguidos sin estar atacando y responde con `answer_pattern` (0 = nunca).
@export var hits_before_answer: int = 0
@export var answer_pattern: StringName = &""
## Voz (personaje de VoiceLines): "soldier" para la tropa; los jefes tienen la suya.
@export var voice: StringName = &"soldier"
## Lo que dice al caer (evento de su voz).
var death_line: StringName = &"death"
## No se le puede matar: vencido, lo deja y se va (el corneta).
var yields: bool = false
## Experiencia que da al morir.
@export var xp_reward: int = 40
@export var walk_speed: float = 3.0
@export var turn_speed: float = 8.0
@export var gravity: float = 24.0
## Distancia a la que detecta al jugador.
@export var aggro_range: float = 12.0
@export var attack_range: float = 2.4
@export var broken_duration: float = 3.0
## Tras cuántos bloqueos seguidos contraataca.
@export var blocks_before_counter: int = 3
## Si es mayor que 0, reaparece solo tras estos segundos (para escenarios de práctica). Por defecto 0:
## los muertos solo vuelven al descansar en un campamento o al morir Kael.
@export var respawn_delay: float = 0.0

@export_group("Tipo")
## Ataques normales de este tipo (vacío = los del soldado). Ver game/data/attacks/.
@export var moveset: Array[StringName] = []
## Ataques peligrosos (aviso rojo). &"grab" solo se usa de cerca.
@export var danger_moveset: Array[StringName] = [&"sweep", &"thrust", &"slash_thrust", &"grab"]
## Proporción de ataques peligrosos.
@export var danger_ratio: float = 0.33
## Cómo se mueve mientras espera (FightStyle). Vacío = quieto (Bram, que no lo necesita).
@export var fight_style: StringName = &""
## Segundos que espera en guardia antes de atacar (mínimo, máximo).
@export var idle_wait: Vector2 = Vector2(0.5, 1.3)
## Probabilidad de apartarse de un salto al ver empezar tu ataque (en vez de bloquear).
@export var evade_chance: float = 0.0
## Qué puede hacer al terminar una esquiva (se elige uno al azar).
@export var evade_counters: Array[StringName] = [&"lunge"]
## Ataque con el que responde tras bloquear varios golpes seguidos.
@export var counter_pattern: StringName = &"counter"
## Ataques a distancia (cuchillos, saltos): los usa a veces mientras se acerca, si estás a una distancia
## dentro de ranged_range (metros: mínimo, máximo).
@export var ranged_patterns: Array[StringName] = []
@export var ranged_range: Vector2 = Vector2(4.5, 14.0)
@export var ranged_cooldown: float = 3.0
## Multiplicador del daño de sus golpes.
@export var damage_scale: float = 1.0
## Cuánto lo empujan los golpes (1 = normal; 0 = no se mueve, como un gigante).
@export var knockback_scale: float = 1.0
## Pesado (gigantes como Bram): al golpear no se mueve del sitio; ni la animación ni el castigo al curarse lo
## desplazan. Solo camina para acercarse.
@export var rooted: bool = false
## Metros extra que se aleja la cámara del jugador al fijar a este enemigo (0 = como siempre).
## Para gigantes como Bram, que con la distancia normal no caben en pantalla.
@export var lock_camera_distance: float = 0.0
## ¿Puede bloquear con su arma? (el arquero no).
@export var can_block: bool = true
## Distancia a la que se para al lanzar un golpe (más con armas largas como la lanza).
@export var strike_distance: float = 1.3
## Si te acercas más que esto, recupera distancia (0 = no le importa). El lancero salta atrás;
## el que ataca a distancia retrocede caminando.
@export var keep_away_range: float = 0.0
## Metros entre pisadas que retumban, con polvo y temblor (0 = pisadas normales). Para gigantes.
@export var heavy_step: float = 0.0
## Ataca a distancia (arquero): dispara cuando le toca atacar y estás lejos.
@export var ranged: bool = false

## Sabe dónde hay cepos (tramperos, Ilse): solo cae en uno si lo empujan encima.
@export var knows_snares: bool = false
## Cuántos cepos suyos puede haber montados a la vez (al dejar otro, el más viejo desaparece).
@export var max_snares: int = 2
## Guardia con escudo: de frente lo para todo, también mientras ataca, y casi no le sube la postura.
@export var shield: bool = false

## Clava delante un escudo de pie (Pavise) y no se mueve de detrás mientras siga en pie y Kael no llegue hasta él.
@export var plants_pavise: bool = false

@export_group("Sigilo")
## Empieza sin saber que estás ahí (patrulla o guardia). Si es false, está alerta desde el principio
## (el soldado de práctica de la arena).
@export var starts_unaware: bool = false
## Soldado de la aldea (Paso 4): al ver a Kael cerca no ataca enseguida; primero le avisa (estado Warn).
## Empieza tranquilo en su puesto. No se combina con starts_unaware.
@export var warns_first: bool = false
## Hombre de Aren (Acto IV): da el alto, y a quien baja la espada (Truce) lo deja pasar. Va con `warns_first`.
@export var cordon: bool = false
## Guarda su sitio: a más metros que estos de su puesto, deja de perseguir y vuelve (0 = persigue siempre).
@export var post_leash: float = 0.0
## Puntos de su ronda (posiciones en el mundo). Vacío = vigila quieto en su puesto.
@export var patrol_points: PackedVector3Array = PackedVector3Array()
@export var patrol_speed: float = 1.1

@onready var model: Node3D = $Model
@onready var body: Mannequin = $Model/Mannequin
@onready var hitbox: Hitbox = $Model/Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var health: Health = $Health
@onready var posture: Posture = $Posture
@onready var state_machine: StateMachine = $StateMachine
## Cadena con grillete (solo Bram).
@onready var chain: EnemyChain = get_node_or_null("Chain")
@onready var _lock_point: Marker3D = $LockPoint
@onready var _body_collision: CollisionShape3D = $Collision

## Postura que sufre al recibir un pisotón.
const STOMP_POSTURE: float = 30.0

# --- Percepción (sigilo) ---
## Vista: hasta dónde ve y su ángulo (a cada lado de hacia donde mira).
const VIEW_RANGE: float = 15.0
const VIEW_HALF_ANGLE: float = deg_to_rad(60.0)
## Sospecha por segundo al verte (se multiplica: más cerca, más rápido).
const SIGHT_RATE: float = 0.6
## Agachado cuesta más verte.
const CROUCH_SIGHT: float = 0.45
## Sospecha por segundo al oírte (dentro del radio de ruido del jugador).
const HEAR_BASE: float = 0.5
const HEAR_RATE: float = 0.9
## Solo con oírte no te descubre del todo (se acerca a mirar); hace falta verte, salvo muy de cerca.
const HEARING_MAX: float = 0.8
const HEARING_CLOSE: float = 2.0
## Tras unos segundos sin verte ni oírte, la sospecha baja.
const CALM_DELAY: float = 2.0
const CALM_RATE: float = 0.2
## Desde esta sospecha deja la ronda y va a mirar (signo "?").
const SUSPICIOUS_AT: float = 0.35
## Al descubrirte avisa a los compañeros que estén a esta distancia.
const ALARM_RADIUS: float = 12.0
## Si te pierde (lejos o escondido) durante este tiempo, se calma y vuelve a buscar y a patrullar.
const LOSE_TIME: float = 4.0
## Golpe mortal por sorpresa: distancia máxima.
const STEALTH_KILL_RANGE: float = 2.4
## Al recuperar distancia con un salto, no lo repite hasta pasado este tiempo.
const KEEP_AWAY_COOLDOWN: float = 2.5
## Más cerca que esto, el que ataca a distancia se defiende con una patada.
const MELEE_RANGE: float = 2.2
## Castigo: si te ve curarte a esta distancia o menos, se lanza a por ti.
const PUNISH_HEAL_RANGE: float = 7.0
## Esquiva: solo si el ataque empieza a esta distancia, y tras este tiempo de reacción.
const EVADE_RANGE: float = 3.2
const EVADE_REACTION: float = 0.1
## Aviso (warns_first, estado Warn): a qué distancia avisa (si ve a Kael), cuánto aguanta en guardia tras
## avisar, a qué distancia ya pelea y desde qué distancia lo deja estar. Números para ajustar tras probar con F5.
const WARN_RANGE: float = 10.0
## Vida de Kael (parte) por debajo de la que un jefe le pide que pare.
const MERCY_AT: float = 0.35
## Un compañero que ve caer a otro a esta distancia (m) lo llama, un momento después (s).
const MOURN_RANGE: float = 14.0
const MOURN_AFTER: float = 1.5
const WARN_TIME: float = 3.0
const WARN_CLOSE: float = 5.0
const WARN_LEAVE: float = 12.0
## Los hombres de Aren tienen más paciencia: hay que dar tiempo a bajar la espada.
const CORDON_TIME: float = 6.0
const CORDON_CLOSE: float = 3.2

## Parte de la postura que recibe el que para con escudo.
const SHIELD_POSTURE: float = 0.2
## Lo que tarda en soltarse de un cepo.
const SNARED_TIME: float = 1.7

const WHISTLE_EVERY: float = 2.5
static var _last_whistle: float = -100.0

var target: Player
## Lo que ha aprendido de los hábitos del jugador (ver EnemyMind).
var mind: EnemyMind = EnemyMind.new()
var blocks_in_a_row: int = 0
## Ya le habló al jugador en esta vida (frase al verlo).
var has_spoken_to_target: bool = false
## Ya avisó («¡Atrás!») en esta vida. Se reinicia en respawn(), al morir Kael o descansar.
var has_warned: bool = false
## Velocidad que "pide" la animación actual (su paso real).
var root_motion_velocity: Vector3 = Vector3.ZERO
## Empujón que se suma al movimiento y se desvanece (choques, golpes).
var push: Vector3 = Vector3.ZERO
## Sabe que estás ahí y pelea (si no, patrulla o sospecha).
var alerted: bool = true
## Sospecha: 0 = tranquilo, 1 = te ha descubierto.
var awareness: float = 0.0
## Dónde te vio u oyó por última vez.
var last_known: Vector3 = Vector3.ZERO
## Hacia dónde mira en su puesto (se toma al empezar; las pruebas pueden cambiarlo).
var post_direction: Vector3 = Vector3.FORWARD
var _calm_timer: float = 0.0
## Vuelve a su puesto (post_leash) y no se para a mirar a Kael hasta llegar.
var returning: bool = false
## Hasta cuándo (reloj de Squad) responde al cuerno: mientras, no hay puesto que guardar.
var called_until: float = -1.0
var _lost_time: float = 0.0
var _alarm_in: float = -1.0
var _mark: Label3D
var _mark_timer: float = 0.0
## Durante el inicio de una esquiva no le alcanzan los golpes (como el paso rápido del jugador).
var evading: bool = false
var _saw_player_attack: bool = false
var _saw_player_heal: bool = false
var _evade_in: float = -1.0
## Momento (reloj de Squad) del último salto para recuperar distancia.
var last_keep_away: float = -100.0
var _spawn: Transform3D
var _body_layer: int = 4
var _body_mask: int = 7
## Capa del escenario (suelo y muros): lo único con lo que choca mientras no se le puede golpear.
const WORLD_LAYER: int = 1
## Capa del cuerpo de Kael, y cómo resbala si queda encima de él (ver _slide_off_player).
const PLAYER_BODY_LAYER: int = 2
const OFF_PLAYER_PUSH: float = 4.0
const OFF_PLAYER_TIME: float = 0.35
var _off_player_left: float = 0.0
## Dormido por estar lejos de Kael (Squad.update_sleep).
var asleep: bool = false
## Con quién está hablando (Overheard).
var chatting_with: Enemy
## Su escudo de pie, si lo planta (plants_pavise).
var pavise: Pavise
var _born: float = 0.0
var _snares: Array[Snare] = []
## Si cae más que esto por debajo de su puesto (se salió del mapa), vuelve a él.
const FALL_LIMIT: float = 20.0
## Momento (reloj de Squad) del último ataque a distancia.
var last_ranged: float = -100.0
## Lo caminado desde la última pisada pesada.
var _walked: float = 0.0
## La zona de golpe de su escena (algunos ataques usan otra; ver shape_hitbox).
var _own_hit_shape: Shape3D
var _own_hit_offset: Vector3
## Golpes mortales que aún le faltan para caer.
var deathblows_left: int = 1
var _hits_taken: int = 0
var _base_posture_regen: float


func _ready() -> void:
	add_to_group("enemies")
	_born = Squad.clock()
	deathblows_left = deathblows
	_body_layer = collision_layer
	_body_mask = collision_mask
	_spawn = global_transform
	_base_posture_regen = posture.regen_rate
	state_machine.setup(self)
	if heavy_step <= 0.0:  # Las pisadas de gigante van aparte (_stamp).
		var steps := Footsteps.new()
		steps.volume = -3.0
		steps.hearing = 20.0
		steps.armored = not ranged and wears_iron()
		add_child(steps)
	if boss:
		add_child(BossTalk.new())
	posture.broken.connect(_on_posture_broken)
	health.died.connect(_on_health_depleted)
	hitbox.hit_landed.connect(_on_hit_landed)
	_build_mark()
	mind.configure(moveset, danger_moveset, danger_ratio)
	post_direction = get_facing()
	alerted = not starts_unaware and not warns_first
	if plants_pavise:
		pavise = Pavise.new()
		add_child(pavise)
		pavise.plant(global_transform)
	if starts_unaware or warns_first:
		state_machine.transition_to(&"Patrol")


func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Player
		if target:
			target.deflected.connect(mind.on_player_deflect)
			target.dashed.connect(mind.on_player_dash)
	if target:
		mind.observe_guard(target.state_machine.current.name == &"Block", delta)
		if alerted and distance_to_target() <= aggro_range:
			DebugOverlay.watch("IA lee", mind.describe())
	_update_awareness(delta)
	_update_mark(delta)
	_watch_player_attack(delta)
	_watch_player_heal()
	_look()
	# Con poca vida, la postura se recupera más lento (como en Sekiro).
	posture.regen_multiplier = 0.25 + 0.75 * health.ratio()
	velocity.y -= gravity * delta
	# Red de seguridad: si se sale del mapa, vuelve a su puesto (sin perder lo demás).
	if global_position.y < _spawn.origin.y - FALL_LIMIT:
		global_position = _spawn.origin
		velocity = Vector3.ZERO
		reset_physics_interpolation()
	root_motion_velocity = Mannequin.step_velocity(body.consume_root_motion(), delta)
	state_machine.physics_update(delta)
	if pavise and pavise.standing and not too_close() and state_name() not in [&"Swept", &"Dead"]:
		velocity.x = 0.0
		velocity.z = 0.0
	# El empujón se suma solo durante este movimiento: no se acumula en la velocidad.
	if Squad.ledges:
		_mind_the_ledge(delta)
	velocity += push
	move_and_slide()
	velocity -= push
	_slide_off_player(delta)
	_stamp(delta)
	push = push.move_toward(Vector3.ZERO, 14.0 * delta)
	body.update_locomotion(velocity, get_facing())


## Donde hay barrancos (o canales llenos) nadie da un paso al vacío por su cuenta; si lo empujan, sí cae.
func _mind_the_ledge(delta: float) -> void:
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	if flat.length() < 0.3 or not is_on_floor():
		return
	var ahead: Vector3 = global_position + flat.normalized() * (0.5 + flat.length() * delta * 2.0)
	var query := PhysicsRayQueryParameters3D.create(ahead + Vector3.UP * 0.6, ahead + Vector3.DOWN * 2.0, WORLD_LAYER)
	if get_world_3d().direct_space_state.intersect_ray(query).is_empty() or Canal.covers(ahead + Vector3.DOWN * 0.15):
		velocity.x = 0.0
		velocity.z = 0.0


## Se despeñó: muere sin golpe mortal.
func fall_to_death() -> void:
	if is_dead():
		return
	deathblows_left = 0
	health.current = 0.0
	health.changed.emit(0.0, health.max_health)
	Squad.end_turn(self)
	state_machine.transition_to(&"Dead")


## Pisadas de gigante: se oyen y se notan, más cuanto más cerca está Kael.
func _stamp(delta: float) -> void:
	if heavy_step <= 0.0 or not is_on_floor():
		return
	_walked += Vector2(velocity.x, velocity.z).length() * delta
	if _walked < heavy_step:
		return
	_walked = 0.0
	Sfx.play(&"heavy_step", global_position)
	CombatFX.dust(global_position + Vector3.UP * 0.05, 0.35)
	CombatFX.shake(0.16 * clampf(1.0 - distance_to_target() / 14.0, 0.0, 1.0))


## ¿Va cubierto de hierro? Los cazadores, los saqueadores y los obreros, no: esos no se oyen venir.
func wears_iron() -> bool:
	return body.outfit in [&"soldier", &"spearman", &"shield_guard", &"hornblower", &"varga", &"aren"]


## ¿Puede dormirse ahora? Solo si está tranquilo (quieto, de ronda o muerto) y no es un jefe ni tiene el turno.
func can_sleep() -> bool:
	if Squad.clock() - _born < 0.6:
		return false  # Recién puesto: que le dé tiempo a tomar su postura (si no, de lejos se ve con los brazos en cruz).
	return not boss and state_name() in [&"Idle", &"Patrol", &"Dead"] and not Squad.has_turn(self)


## Dormido: no piensa, no se anima ni ajusta los pies (ver Squad.update_sleep). Al despertar sigue igual.
func set_asleep(enabled: bool) -> void:
	if enabled == asleep:
		return
	asleep = enabled
	process_mode = Node.PROCESS_MODE_DISABLED if enabled else Node.PROCESS_MODE_INHERIT
	if not enabled:
		reset_physics_interpolation()


## Nadie se queda de pie sobre la cabeza de otro (aviso del jugador, 2026-11-11: Varga cayó de un salto encima
## de Kael y se quedó allí: él le pegaba y ella a él no). Si está apoyado en Kael, deja de chocar con él un
## momento y resbala hacia fuera, hasta el suelo.
func _slide_off_player(delta: float) -> void:
	if _off_player_left > 0.0:
		_off_player_left -= delta
		if _off_player_left <= 0.0 and collision_mask != WORLD_LAYER:
			collision_mask = _body_mask
		return
	for i in get_slide_collision_count():
		var hit: KinematicCollision3D = get_slide_collision(i)
		if hit.get_collider() is Player and hit.get_normal().y > 0.5:
			var away: Vector3 = global_position - (hit.get_collider() as Node3D).global_position
			away.y = 0.0
			if away.length() < 0.05:
				away = -get_facing()
			push = away.normalized() * OFF_PLAYER_PUSH
			_off_player_left = OFF_PLAYER_TIME
			if collision_mask != WORLD_LAYER:
				collision_mask = _body_mask & ~PLAYER_BODY_LAYER
			return


# --- Utilidades para los estados ------------------------------------------------

## Mira a Kael mientras pelea; vencido, rendido o aturdido, agacha la cabeza.
func _look() -> void:
	var state: StringName = state_name()
	body.life.tired = clampf(1.0 - health.ratio() * 1.4, 0.0, 1.0)
	body.life.amount = 0.0 if state == &"Dead" else 1.0
	if state == &"Scripted":  # La escena decide a dónde mira.
		return
	if has_target() and state not in [&"Dead", &"Broken", &"Dazed", &"Surrender"]:
		body.look_at_point(target.global_position + Vector3.UP * 1.6)
	else:
		body.look_ahead()


func has_target() -> bool:
	return alerted and target != null and not target.is_dead() and distance_to_target() <= aggro_range


func distance_to_target() -> float:
	return global_position.distance_to(target.global_position) if target else INF


func direction_to_target() -> Vector3:
	var to: Vector3 = target.global_position - global_position
	to.y = 0.0
	return to.normalized()


func get_facing() -> Vector3:
	return -model.global_basis.z


func face_target(delta: float, speed_multiplier: float = 1.0) -> void:
	face_direction(direction_to_target(), delta, speed_multiplier)


func face_direction(dir: Vector3, delta: float, speed_multiplier: float = 1.0) -> void:
	dir.y = 0.0
	if dir.length_squared() < 0.001:
		return
	# El modelo gira dentro del cuerpo: si el enemigo está colocado girado en el nivel, la dirección
	# del mundo hay que pasarla a la del cuerpo (si no, mira justo al revés).
	var local: Vector3 = global_basis.orthonormalized().inverse() * dir.normalized()
	var yaw: float = atan2(-local.x, -local.z)
	model.rotation.y = lerp_angle(model.rotation.y, yaw, 1.0 - exp(-turn_speed * speed_multiplier * delta))


func move_horizontal(direction: Vector3, speed: float, delta: float, acceleration: float = 30.0) -> void:
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).move_toward(direction * speed, acceleration * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z


## Aplica el avance real de la animación, frenando antes de atravesar al jugador
## y estirándolo si está lejos para que el ataque llegue.
func apply_root_motion(stop_distance: float = -1.0) -> void:
	if stop_distance < 0.0:
		stop_distance = strike_distance
	if rooted:
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var motion := root_motion_velocity
	if target:
		var dir := direction_to_target()
		var forward: float = motion.dot(dir)
		var dist: float = distance_to_target()
		if forward > 0.0:
			if dist <= stop_distance:
				motion -= dir * forward
			elif dist > 2.6:
				motion += dir * forward * 0.4
	velocity.x = motion.x
	velocity.z = motion.z


## Zona que hiere en el tajo que empieza (AttackSwing.hit_size). Tamaño 0 = la de su escena.
func shape_hitbox(size: Vector3, offset: Vector3, is_round: bool = false) -> void:
	var node := hitbox.get_node("Shape") as CollisionShape3D
	if _own_hit_shape == null:
		_own_hit_shape = node.shape
		_own_hit_offset = hitbox.position
	if size == Vector3.ZERO:
		node.shape = _own_hit_shape
		hitbox.position = _own_hit_offset
		return
	if is_round:
		var disc := CylinderShape3D.new()
		disc.radius = size.x * 0.5
		disc.height = size.y
		node.shape = disc
	else:
		var box := BoxShape3D.new()
		box.size = size
		node.shape = box
	hitbox.position = offset


## Centro (en el mundo) de la zona que hiere ahora.
func hitbox_center() -> Vector3:
	return hitbox.global_position


func lock_point() -> Vector3:
	return _lock_point.global_position


func state_name() -> StringName:
	return state_machine.current.name


func is_dead() -> bool:
	return state_name() == &"Dead"


func can_be_deathblowed() -> bool:
	return state_name() == &"Broken"


# --- Combate ---------------------------------------------------------------------

func receive_hit(hit: HitData) -> int:
	var state: StringName = state_name()
	if state == &"Dead" or state == &"Broken" or evading:
		return HitData.Result.IGNORED

	var to_attacker: Vector3 = hit.attacker.global_position - global_position
	to_attacker.y = 0.0
	to_attacker = to_attacker.normalized()
	var contact: Vector3 = global_position + Vector3.UP * 1.3 + to_attacker * 0.55
	if pavise and pavise.covers(self, hit.attacker.global_position):  # Lo para el escudo; de una patada se cae.
		alert()
		Sfx.play(&"block_wood", pavise.global_position + Vector3.UP * 0.8)
		CombatFX.sparks(contact, 6, 3.0)
		if hit.guard_break:
			pavise.fall()
			state_machine.transition_to(&"Recoil", {"long": true})
		return HitData.Result.BLOCKED
	var facing_attacker: bool = get_facing().dot(to_attacker) > 0.0
	# Desprevenido no se cubre; el golpe lo pone en alerta.
	var unaware: bool = not alerted and not warns_first
	alert()

	# Fuera de sus ataques, bloquea todo lo que tenga de frente.
	# La patada rompe la guardia: queda expuesto sin bloquear.
	# Aturdido (humo) o retrocediendo: no puede bloquear.
	var can_guard: bool = can_block and not unaware and (state != &"Attack" or shield) and state != &"Recoil" and state != &"Dazed" and facing_attacker
	if hit.guard_break and can_guard:
		posture.add(hit.posture_damage)
		Sfx.play(&"block_wood" if shield else &"block", contact, -4.0)
		CombatFX.hitstop(0.05)
		CombatFX.shake(0.2)
		push = -to_attacker * 3.0
		blocks_in_a_row = 0
		if not posture.is_broken:
			state_machine.transition_to(&"Recoil", {"long": shield})
		return HitData.Result.HIT

	var guarded_posture: float = hit.posture_damage * (SHIELD_POSTURE if shield else 1.0)
	if can_guard and hit.ranged:
		# Virote bloqueado con la espada: chispa y un poco de postura, sin reacción grande.
		posture.add(guarded_posture)
		Sfx.play(&"block_wood" if shield else &"block", contact, -6.0)
		CombatFX.sparks(contact, 6, 3.0)
		return HitData.Result.BLOCKED

	if can_guard:
		posture.add(guarded_posture)
		Sfx.play(&"block_wood" if shield else &"block", contact)
		CombatFX.sparks(contact, 10, 4.0)
		CombatFX.hitstop(0.035)
		if state == &"Attack":
			return HitData.Result.BLOCKED  # Con el escudo delante sigue atacando.
		body.play_reaction(&"block_impact", 0.25, 0.0, 1.5)
		body.flinch(to_attacker, 0.35)
		push = -to_attacker * 1.2
		blocks_in_a_row += 1
		mind.on_attack_blocked()
		if blocks_in_a_row >= mind.blocks_before_counter(blocks_before_counter) and not posture.is_broken:
			blocks_in_a_row = 0
			state_machine.transition_to(&"Attack", {"pattern": counter_pattern})
		return HitData.Result.BLOCKED

	# Golpe directo (atacando, retrocediendo o de espaldas).
	health.take_damage(hit.damage)
	Voice.say(voice, &"hurt", lock_point())
	var shooting := state_machine.current as EnemyShootState
	var exposed: bool = state == &"Recoil" or state == &"Dazed" or (shooting != null and shooting.is_reloading())
	posture.add(hit.posture_damage * (1.0 if exposed else 0.5))
	Sfx.play(&"bolt_hit" if hit.ranged else &"hit", contact)
	if wears_iron() and not hit.ranged:
		Sfx.play(&"hit_armor", contact)
	CombatFX.blood(contact)
	CombatFX.hitstop(0.05 if hit.damage < 18.0 else 0.08)
	body.flinch(to_attacker, 0.8 if hit.damage < 18.0 else 1.2)
	# Fuera de sus ataques (que aguantan el golpe, como en Sekiro), el golpe se nota: retrocede y se
	# sacude, más cuanto más fuerte.
	if state != &"Attack" and state != &"Broken" and state != &"Rally":
		push = -to_attacker * (2.0 + hit.damage * 0.07) * knockback_scale
		if hit.damage >= 18.0:
			body.play_reaction(&"hit", 0.45, 0.05, 1.6)
		else:
			body.play_reaction(&"hit_light", 0.32, 0.05, 1.7)
	if state == &"Attack" or exposed:
		_hits_taken = 0
	elif hits_before_answer > 0 and not posture.is_broken and health.current > 0.0:
		_hits_taken += 1
		if _hits_taken >= hits_before_answer:
			_hits_taken = 0
			state_machine.transition_to(&"Attack", {"pattern": answer_pattern, "delay": 0.0})
	# El virote interrumpe el ataque que estaba preparando o lanzando.
	if hit.interrupts and state == &"Attack" and not posture.is_broken:
		state_machine.transition_to(&"Recoil")
	return HitData.Result.HIT


## Explosión de pólvora: daña aunque esté en guardia, sube mucho la postura y lo desequilibra
## (interrumpe cualquier ataque).
func receive_blast(origin: Vector3, damage: float, posture_damage: float) -> void:
	var state: StringName = state_name()
	if state == &"Dead" or state == &"Broken":
		return
	var away: Vector3 = global_position - origin
	away.y = 0.0
	away = away.normalized() if away.length() > 0.01 else -get_facing()
	alert()
	health.take_damage(damage)
	posture.add(posture_damage)
	Voice.say(voice, &"hurt", lock_point())
	CombatFX.blood(global_position + Vector3.UP * 1.2)
	body.flinch(-away, 1.2)
	push = away * 5.0 * knockback_scale
	blocks_in_a_row = 0
	if not posture.is_broken and not is_dead() and state_name() != &"Broken":
		state_machine.transition_to(&"Recoil")


## Bomba de humo: tose y queda aturdido un momento (ni ataca ni bloquea).
func receive_smoke() -> void:
	var state: StringName = state_name()
	if state == &"Dead" or state == &"Broken":
		return
	blocks_in_a_row = 0
	alert()
	state_machine.transition_to(&"Dazed")


## Pisó un cepo (Snare): daño, postura y un rato sin poder atacar ni cubrirse.
func receive_snare(damage: float, posture_damage: float) -> void:
	alert()
	push = Vector3.ZERO
	velocity.x = 0.0
	velocity.z = 0.0
	health.take_damage(damage)
	posture.add(posture_damage)
	Voice.say(voice, &"hurt", lock_point())
	CombatFX.blood(global_position + Vector3.UP * 0.3)
	blocks_in_a_row = 0
	if not posture.is_broken and state_name() != &"Broken":
		state_machine.transition_to(&"Dazed", {"seconds": SNARED_TIME})


## Deja un cepo donde está. El más viejo desaparece si ya hay demasiados.
func drop_snare() -> void:
	_snares = _snares.filter(func(s: Variant) -> bool: return is_instance_valid(s) and not (s as Snare).is_queued_for_deletion())
	var snare: Snare = Snare.drop(get_parent(), global_position)
	if snare == null:
		return
	Sfx.play(&"snare_set", global_position)
	_snares.append(snare)
	if _snares.size() > max_snares:
		(_snares.pop_front() as Snare).queue_free()


func receive_deathblow(_attacker: Node3D) -> void:
	var at: Vector3 = global_position + Vector3.UP * 1.2
	Sfx.play(&"deathblow", at)
	CombatFX.sparks(at, 24, 7.0)
	CombatFX.blood(at)
	CombatFX.blood(at)
	CombatFX.hitstop(0.14)
	CombatFX.shake(0.6)
	if boss:  # El golpe que decide la pelea se ve entero.
		CombatFX.slow(0.3, 0.7 if deathblows_left > 1 else 1.1)
	if deathblows_left > 1:
		# Jefe: no cae aún. Se rehace con todo y pasa a la siguiente fase.
		deathblows_left -= 1
		health.heal(health.max_health)
		posture.reset()
		blocks_in_a_row = 0
		state_machine.transition_to(&"Rally")
		phase_changed.emit(phase())
		return
	deathblows_left = 0
	health.current = 0.0
	health.changed.emit(0.0, health.max_health)
	state_machine.transition_to(&"Dead")


## Vencido, pero vivo: lo que suelta y por dónde se va (solo los que `yields`).
func give_up() -> void:
	pass


func walk_off(delta: float) -> void:
	move_horizontal(Vector3.ZERO, 0.0, delta)


## Fase actual (1 = la primera). Sube con cada golpe mortal que no es el último.
func phase() -> int:
	return deathblows - deathblows_left + 1


## Vulnerable o no (muerto, o un jefe rehaciéndose). Sin vulnerabilidad no recibe golpes y Kael lo
## atraviesa, pero su cuerpo SIGUE apoyado en el suelo (antes se apagaba entero y caía a través del piso).
func set_vulnerable(enabled: bool) -> void:
	hurtbox.set_deferred("monitorable", enabled)
	set_deferred("collision_layer", _body_layer if enabled else 0)
	# Sin chocar con Kael ni con otros (si no, al rehacerse junto a él podía quedarse de pie sobre su cabeza).
	set_deferred("collision_mask", _body_mask if enabled else WORLD_LAYER)


func respawn() -> void:
	global_transform = _spawn
	if pavise:
		pavise.plant(_spawn)
	velocity = Vector3.ZERO
	reset_physics_interpolation()
	model.rotation = Vector3.ZERO
	body.stop_action(0.1)
	health.heal(health.max_health)
	posture.reset()
	deathblows_left = deathblows
	blocks_in_a_row = 0
	has_spoken_to_target = false
	has_warned = false
	returning = false
	called_until = -1.0
	alerted = not starts_unaware and not warns_first
	awareness = 0.0
	_lost_time = 0.0
	set_vulnerable(true)


## Al descansar en un campamento (o morir Kael): vuelve vivo y tranquilo a su puesto.
func reset_to_post() -> void:
	if boss and is_dead() and deathblows_left <= 0:
		return  # Un jefe vencido no vuelve.
	Squad.end_turn(self)
	evading = false
	respawn()
	_mark_timer = 0.0
	_mark.visible = false
	state_machine.transition_to(&"Patrol" if starts_unaware or warns_first else &"Idle")


## Pisotón: el jugador salta sobre él y se impulsa en su cabeza/hombros. Daña la postura;
## si estaba haciendo un barrido, lo interrumpe.
func receive_stomp(attacker: Node3D) -> void:
	if is_dead() or state_name() == &"Broken":
		return
	var at: Vector3 = global_position + Vector3.UP * 1.7
	Sfx.play(&"block", at, -2.0)
	CombatFX.hitstop(0.06)
	CombatFX.shake(0.25)
	var to_attacker: Vector3 = attacker.global_position - global_position
	to_attacker.y = 0.0
	body.flinch(to_attacker.normalized(), 1.0)
	alert()
	var attack := state_machine.current as EnemyAttackState
	var interrupted: bool = attack != null and attack.is_sweeping()
	posture.add(STOMP_POSTURE)
	blocks_in_a_row = 0
	if interrupted and not posture.is_broken:
		state_machine.transition_to(&"Recoil")


func _on_hit_landed(result: int, _hurtbox: Hurtbox) -> void:
	var attack := state_machine.current as EnemyAttackState
	if result == HitData.Result.HIT:
		mind.on_player_hit()
		if boss and target and not target.is_dead() and target.health.current <= target.health.max_health * MERCY_AT:
			Voice.say(voice, &"mercy", lock_point())
	if attack and result != HitData.Result.IGNORED:
		attack.on_connected(result)
	if result == HitData.Result.DEFLECTED and attack:
		attack.on_deflected()
	elif result == HitData.Result.COUNTERED and attack:
		attack.on_countered()


func _on_posture_broken() -> void:
	if not is_dead():
		state_machine.transition_to(&"Broken")


func _on_health_depleted() -> void:
	if not is_dead():
		state_machine.transition_to(&"Broken")


# --- Sigilo ----------------------------------------------------------------------

## Te descubre: entra en combate y avisa a los compañeros cercanos y al resto del mundo (Events.enemy_alerted: los aldeanos se asustan).
func alert() -> void:
	if alerted or is_dead():
		return
	alerted = true
	returning = false
	awareness = 1.0
	_lost_time = 0.0
	_alarm_in = -1.0
	if target:
		last_known = target.global_position
	_show_mark("!", Color(1.0, 0.2, 0.15), 1.2)
	if starts_unaware and body.weapon == Mannequin.Weapon.SWORD and not body.is_sheathed():
		Sfx.play(&"draw", lock_point(), -3.0)  # Echa mano a la espada: se oye antes de verlo.
	var calls: bool = false
	for node in get_tree().get_nodes_in_group("enemies"):
		var other := node as Enemy
		if other and other != self and other.cordon == cordon and not other.alerted and not other.is_dead() \
				and other.global_position.distance_to(global_position) <= ALARM_RADIUS:
			other.hear_alarm(0.4)
			calls = true
	if calls and not boss:
		whistle()
	Events.enemy_alerted.emit(self)
	var state: StringName = state_name()
	if state == &"Patrol" or state == &"Suspicious" or state == &"Idle" or state == &"Warn":
		state_machine.transition_to(&"Chase")


## Silbido de alarma. No es una voz: suena al momento aunque alguien esté hablando (aviso del jugador, #25: el
## soldado amenazaba tarde, porque esperaba su turno para hablar). Uno cada WHISTLE_EVERY s entre todos.
func whistle() -> void:
	if Squad.clock() - _last_whistle < WHISTLE_EVERY and Squad.clock() >= _last_whistle:
		return
	_last_whistle = Squad.clock()
	Sfx.play(&"whistle", lock_point())


## Un compañero dio la alarma: se pone en alerta tras un instante (lo que tarda en reaccionar).
func hear_alarm(delay: float) -> void:
	if not alerted and _alarm_in < 0.0:
		_alarm_in = delay


## Cae: el compañero más cercano que sigue en pie lo llama.
func call_out_fallen() -> void:
	var nearest: Enemy
	for node in get_tree().get_nodes_in_group("enemies"):
		var other := node as Enemy
		if other and other != self and not other.boss and not other.is_dead() and other.alerted and other.global_position.distance_to(global_position) <= MOURN_RANGE \
				and (nearest == null or other.global_position.distance_to(global_position) < nearest.global_position.distance_to(global_position)):
			nearest = other
	if nearest and not boss:
		get_tree().create_timer(MOURN_AFTER, false).timeout.connect(func() -> void:
			if is_instance_valid(nearest) and not nearest.is_dead() and nearest.alerted:
				Voice.say(nearest.voice, &"ally_down", nearest.lock_point()))


## Te pierde mucho rato: deja el combate, va a mirar dónde te vio y luego vuelve a su ronda.
func calm_down() -> void:
	alerted = false
	awareness = 0.5
	_calm_timer = 0.0
	_lost_time = 0.0
	Squad.end_turn(self)
	state_machine.transition_to(&"Suspicious", {"at": last_known, "lost": true})


## ¿Se le puede dar un golpe mortal por sorpresa? Desprevenido y con el jugador a su espalda o costado.
func can_be_stealth_killed(by: Player) -> bool:
	if alerted or warns_first or is_dead() or state_name() == &"Broken":
		return false
	var to: Vector3 = by.global_position - global_position
	to.y = 0.0
	if to.length() > STEALTH_KILL_RANGE:
		return false
	return get_facing().dot(to.normalized()) < 0.3


## Soldado que avisa: ¿ve a Kael a menos de WARN_RANGE? (Patrol lo usa para pasar a Warn).
func should_warn() -> bool:
	return warns_first and not alerted and not returning and target != null and not target.is_dead() \
			and distance_to_target() <= WARN_RANGE and _can_see_target()


## Lejos de su puesto, o sin nadie delante un rato, vuelve a él. Con el cuerno sonando, no.
func _mind_the_post(delta: float) -> void:
	_lost_time = 0.0 if has_target() else _lost_time + delta
	if state_name() not in [&"Idle", &"Chase", &"Circle"] or Squad.clock() < called_until:
		return
	if global_position.distance_to(_spawn.origin) > post_leash or _lost_time >= LOSE_TIME:
		alerted = false
		returning = true
		has_spoken_to_target = false
		_lost_time = 0.0
		Squad.end_turn(self)
		state_machine.transition_to(&"Patrol")


## Oyó el cuerno: acude, y recobra el aliento y la guardia.
func answer_horn(seconds: float) -> void:
	if is_dead() or state_name() == &"Broken":
		return
	called_until = Squad.clock() + seconds
	posture.reset()
	alert()


## Ronda: los puntos de patrulla, o su puesto si no tiene.
func patrol_route() -> PackedVector3Array:
	return patrol_points if not patrol_points.is_empty() else PackedVector3Array([_spawn.origin])


## Hacia dónde mira en su puesto (para volver a esa orientación). De charla, a su compañero (Overheard).
func post_facing() -> Vector3:
	if chatting_with and is_instance_valid(chatting_with):
		var to: Vector3 = chatting_with.global_position - global_position
		to.y = 0.0
		return to.normalized()
	return post_direction


func _update_awareness(delta: float) -> void:
	if is_dead():
		return
	if not starts_unaware:
		# El que avisa no tiene sigilo (lo decide Warn), pero sí oye la alarma de un compañero (hear_alarm).
		if warns_first and not alerted and _alarm_in >= 0.0:
			_alarm_in -= delta
			if _alarm_in < 0.0:
				alert()
		if post_leash > 0.0 and alerted:
			_mind_the_post(delta)
		return
	if alerted:
		if has_target():
			_lost_time = 0.0
			last_known = target.global_position
		else:
			_lost_time += delta
			var state: StringName = state_name()
			if _lost_time >= LOSE_TIME and (state == &"Idle" or state == &"Chase" or state == &"Circle"):
				calm_down()
		return
	if _alarm_in >= 0.0:
		_alarm_in -= delta
		if _alarm_in < 0.0:
			alert()
			return
	var sight: float = _sight_gain()
	var hearing: float = _hearing_gain()
	if sight + hearing > 0.0:
		var before: float = awareness
		awareness += (sight + hearing) * delta
		if sight <= 0.0 and distance_to_target() > HEARING_CLOSE:
			awareness = minf(awareness, maxf(before, HEARING_MAX))
		_calm_timer = 0.0
	else:
		_calm_timer += delta
		if _calm_timer >= CALM_DELAY:
			awareness -= CALM_RATE * delta
	awareness = clampf(awareness, 0.0, 1.0)
	if awareness >= 1.0:
		alert()
	elif awareness >= SUSPICIOUS_AT and state_name() == &"Patrol":
		state_machine.transition_to(&"Suspicious", {"at": last_known})


## Sospecha por segundo por lo que ve ahora (cono de visión, distancia, obstáculos, agachado).
func _sight_gain() -> float:
	if target == null or target.is_dead():
		return 0.0
	var to: Vector3 = target.global_position - global_position
	to.y = 0.0
	var dist: float = to.length()
	if dist > VIEW_RANGE or dist < 0.01 or get_facing().angle_to(to / dist) > VIEW_HALF_ANGLE or not _can_see_target():
		return 0.0
	last_known = target.global_position
	var closeness: float = 1.0 - dist / VIEW_RANGE
	return SIGHT_RATE * (0.35 + 1.65 * closeness) * (CROUCH_SIGHT if target.crouching else 1.0)


## Sospecha por segundo por lo que oye ahora (dentro del radio de ruido del jugador).
func _hearing_gain() -> float:
	if target == null or target.is_dead():
		return 0.0
	var noise: float = target.noise_radius()
	var dist: float = distance_to_target()
	if noise <= 0.0 or dist > noise:
		return 0.0
	last_known = target.global_position
	return HEAR_BASE + HEAR_RATE * (1.0 - dist / noise)


## Línea de vista desde sus ojos al pecho del jugador (agachado, más bajo: se esconde tras muros bajos).
func _can_see_target() -> bool:
	var eyes: Vector3 = global_position + Vector3.UP * 1.6
	var chest: Vector3 = target.global_position + Vector3.UP * (0.7 if target.crouching else 1.3)
	var query := PhysicsRayQueryParameters3D.create(eyes, chest, 1, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


# --- Signo de sospecha / alerta sobre la cabeza ---

func _build_mark() -> void:
	_mark = Label3D.new()
	_mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_mark.no_depth_test = true
	_mark.fixed_size = true
	_mark.pixel_size = 0.0018
	_mark.font_size = 64
	_mark.outline_size = 16
	_mark.position = Vector3.UP * 2.35
	_mark.visible = false
	add_child(_mark)


func _show_mark(text: String, color: Color, seconds: float) -> void:
	_mark.text = text
	_mark.modulate = color
	_mark.visible = true
	_mark_timer = seconds


func _update_mark(delta: float) -> void:
	if not starts_unaware and not warns_first:
		return
	if _mark_timer > 0.0:
		_mark_timer -= delta
		if _mark_timer <= 0.0:
			_mark.visible = false
		return
	# "?" amarillo que se llena con la sospecha.
	var showing: bool = not alerted and not is_dead() and awareness > 0.05
	_mark.visible = showing
	if showing:
		_mark.text = "?"
		_mark.modulate = Color(1.0, 0.85, 0.2, clampf(0.35 + awareness, 0.0, 1.0))


# --- Esquiva (tipos ágiles como el bandido) ----------------------------------------

## Ve EMPEZAR tu ataque (lo mismo que vería un rival real) y, según su probabilidad, se aparta de un salto
## tras un instante de reacción. Decide una vez por ataque.
func _watch_player_attack(delta: float) -> void:
	if _evade_in >= 0.0:
		_evade_in -= delta
		if _evade_in < 0.0 and _can_evade_now():
			state_machine.transition_to(&"Evade", {"counter": evade_counters.pick_random()})
		return
	if target == null or evade_chance <= 0.0:
		return
	var attacking: bool = target.state_machine.current.name == &"Attack"
	if attacking and not _saw_player_attack and _can_evade_now() and distance_to_target() <= EVADE_RANGE \
			and randf() < evade_chance:
		_evade_in = EVADE_REACTION
	_saw_player_attack = attacking


func _can_evade_now() -> bool:
	var state: StringName = state_name()
	return alerted and (state == &"Idle" or state == &"Circle" or state == &"Chase")


## ¿Está demasiado cerca el jugador para su gusto (lancero, arquero)?
## ¿Toca un ataque a distancia? (tiene alguno, estás a media distancia y pasó su pausa)
func wants_ranged_attack() -> bool:
	if ranged_patterns.is_empty() or not has_target():
		return false
	var d: float = distance_to_target()
	return d >= ranged_range.x and d <= ranged_range.y and Squad.clock() - last_ranged >= ranged_cooldown


func too_close() -> bool:
	return keep_away_range > 0.0 and distance_to_target() < keep_away_range


## Hacia dónde retrocede quien pelea de lejos (Ilse evita arrinconarse).
func retreat_direction() -> Vector3:
	return -direction_to_target()


## ¿Hay línea de tiro limpia hasta el jugador? (para disparar)
func has_clear_shot() -> bool:
	return _can_see_target()


# --- Castigar curarse a destiempo ----------------------------------------------------

## Si te ve EMPEZAR a vendarte cerca, no espera su turno de ataque: se lanza (embestida si está lejos,
## tajo rápido si está cerca) o, si es arquero, dispara. Respeta a un compañero que ya esté atacando.
func _watch_player_heal() -> void:
	if target == null:
		return
	var healing: bool = target.state_machine.current.name == &"Heal"
	if healing and not _saw_player_heal and _can_punish_heal():
		Squad.take_turn(self)
		if ranged and ranged_patterns.is_empty():
			state_machine.transition_to(&"Shoot")
		elif ranged:
			state_machine.transition_to(&"Attack", {"pattern": counter_pattern})
		else:
			var pattern: StringName = &"lunge" if distance_to_target() > 2.6 else &"quick"
			state_machine.transition_to(&"Attack", {"pattern": pattern})
	_saw_player_heal = healing


func _can_punish_heal() -> bool:
	if rooted or mind.predictable or not alerted or not has_target() or distance_to_target() > PUNISH_HEAL_RANGE:
		return false
	if Squad.is_busy_for(self):
		return false
	if ranged and not has_clear_shot():
		return false
	var state: StringName = state_name()
	return state == &"Idle" or state == &"Circle" or state == &"Chase"
