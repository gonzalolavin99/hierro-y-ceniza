class_name Player
extends CharacterBody3D
## Kael, el protagonista. Este script guarda los parámetros y las utilidades;
## qué hace en cada momento lo deciden los estados (carpeta states/).

signal deflected
## Cambió el número de vendajes (para el HUD).
signal bandages_changed(count: int)
## Cambió la experiencia (total y cuánto cambió).
signal xp_changed(total: int, delta: int)
## Empezó un paso rápido (los enemigos lo observan para leer si abusa de él).
signal dashed

@export_group("Movimiento")
@export var run_speed: float = 5.5
@export var sprint_speed: float = 8.0
## Velocidad con un enemigo fijado (camina de lado mirándolo).
@export var lock_on_speed: float = 4.6
## Con objetivo fijado, hacia atrás y de lado se va más lento (como en Sekiro): las piernas no
## pueden retroceder ni cruzarse tan rápido como al correr hacia delante.
@export var lock_on_back_speed: float = 3.2
@export var lock_on_side_speed: float = 3.6
@export var block_move_speed: float = 2.2
## Agachado (sigilo): más lento y silencioso.
@export var crouch_speed: float = 1.8
@export var ground_acceleration: float = 45.0
@export var ground_deceleration: float = 60.0
@export var air_acceleration: float = 12.0
## Qué tan rápido gira el personaje hacia donde se mueve.
@export var turn_speed: float = 14.0
## Orientación inicial (0 = mirando hacia -Z, 180 = hacia +Z).
@export var start_facing_degrees: float = 0.0

@export_group("Salto")
@export var jump_height: float = 1.5
@export var gravity: float = 24.0
## Multiplicador de gravedad al caer (caída más pesada, como Sekiro).
@export var fall_gravity_multiplier: float = 1.5
## Tiempo de gracia para saltar justo después de salir de una cornisa.
@export var coyote_time: float = 0.12
## Si pulsas un botón un poco antes de poder actuar, la orden se guarda este tiempo.
@export var input_buffer_time: float = 0.15

@export_group("Paso rápido")
@export var dash_distance: float = 3.6
@export var dash_duration: float = 0.28
## Segundos de invulnerabilidad desde el inicio del paso.
@export var dash_invulnerable_time: float = 0.2
@export var dash_cooldown: float = 0.15
@export_group("Voltereta")
## Distancia y duración de la voltereta (esquiva con dirección).
@export var roll_distance: float = 3.6
@export var roll_duration: float = 0.68
## Segundos de invulnerabilidad desde el inicio de la voltereta.
@export var roll_invulnerable_time: float = 0.36
## Pausa breve tras levantarse (la animación ya trae el levantarse).
@export var roll_recovery: float = 0.12

@export_group("Respuestas a ataques peligrosos")
## Pisar la hoja: segundos desde el inicio de un paso HACIA el enemigo en que una estocada queda contrarrestada.
@export var counter_window: float = 0.3
## Pisotón: distancia horizontal máxima al enemigo para impulsarse sobre él en el aire.
@export var stomp_range: float = 1.6
## Pisotón: altura mínima de los pies sobre el suelo del enemigo.
@export var stomp_min_height: float = 0.45

@export_group("Guardia y desvío")
## Ventana de desvío (segundos tras pulsar LB).
@export var deflect_window: float = 0.2
## Ventana reducida si se pulsa LB repetidamente (castiga el "spam", como Sekiro).
@export var deflect_window_spam: float = 0.117
## Cada pulsación seguida resta esto a la ventana (castigo acumulativo, como Sekiro).
@export var spam_penalty_step: float = 0.03
## Segundos sin pulsar LB para que se borre el castigo.
@export var spam_reset_time: float = 0.5
## La postura se recupera más rápido con la guardia alta.
@export var block_posture_regen: float = 2.5

@export_group("Curación")
## Vendajes que lleva (se reponen al reaparecer y, más adelante, al descansar).
@export var max_bandages: int = 3
## Parte de la vida máxima que cura cada vendaje.
@export var bandage_heal_ratio: float = 0.45

@export_group("Técnicas")
## Escenario de pruebas: todas las técnicas desbloqueadas desde el inicio. El nivel real (iron_pass.tscn)
## lo pone a false: allí la Ráfaga se gana venciendo a Varga y las técnicas aprendidas se guardan.
@export var start_with_all_arts: bool = true

@export_group("Fijar objetivo")
@export var lock_range: float = 18.0

@export_group("Aturdimiento")
@export var stagger_duration: float = 1.2
@export var hitstun_duration: float = 0.35

@onready var model: Node3D = $Model
@onready var body: Mannequin = $Model/Mannequin
@onready var hitbox: Hitbox = $Model/Hitbox
@onready var camera_rig: CameraRig = $CameraRig
@onready var health: Health = $Health
@onready var posture: Posture = $Posture
@onready var state_machine: StateMachine = $StateMachine

var invulnerable: bool = false
## Velocidad que "pide" la animación actual (su paso real), recalculada cada frame.
var root_motion_velocity: Vector3 = Vector3.ZERO
## Empujón que se suma al movimiento y se desvanece (choques, golpes).
var push: Vector3 = Vector3.ZERO
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var block_buffer_timer: float = 0.0
var attack_buffer_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var deflect_timer: float = 0.0
var lock_target: Enemy
## Armas secundarias (LT) y su munición.
var tools: PlayerTools = PlayerTools.new()
## Técnicas (LB + RB): la equipada y las desbloqueadas.
var arts: PlayerArts = PlayerArts.new()
## Objetos clave de la historia que lleva (cartas, llaves…; ver ItemLore). Se guardan con la partida.
var key_items: Array[StringName] = []
## Tiempo restante para pisar la hoja (lo activa un paso rápido hacia delante).
var counter_timer: float = 0.0
## Dirección del último paso rápido.
var dash_direction: Vector3 = Vector3.ZERO
## Solo un pisotón por salto (se recupera al tocar el suelo).
var can_stomp: bool = true
## Último enemigo con el que hubo contacto (para mostrar sus barras).
var engaged_enemy: Enemy
## Agachado (L3 / C): cuesta más verte y casi no haces ruido.
var crouching: bool = false
## Lleva la espada envainada y camina (Truce, Acto IV).
var sword_lowered: bool = false
## Lo que puede hacer sin sacarla.
const CALM_STATES: Array[StringName] = [&"Ground", &"Scripted", &"Rest", &"Heal"]
## Vendajes que quedan.
## Experiencia que lleva encima (se pierde al morir y queda en su morral).
var xp: int = 0:
	set(value):
		var old: int = xp
		xp = maxi(value, 0)
		xp_changed.emit(xp, xp - old)
## Atributos (Vigor, Temple, Fuerza, Destreza), que se suben en el campamento.
var attributes: Attributes
var _base_max_health: float
var _base_max_posture: float
## Último punto donde pisó suelo (allí cae el morral si muere en el aire o al caer).
var _last_floor_position: Vector3
var bandages: int = 0:
	set(value):
		bandages = clampi(value, 0, max_bandages)
		bandages_changed.emit(bandages)

## Frank, el tití (oculto hasta que Kael lo encuentra; ver scenes/companions/frank.gd).
var frank: Frank
var _last_block_press: float = -10.0
var _spam_count: int = 0
var _spawn_position: Vector3
var _stick_flicked: bool = false
## Capa del cuerpo de los enemigos, y tiempo que queda sin chocar con ellos tras resbalar de uno.
const ENEMY_BODY_LAYER: int = 4
var _off_enemy_left: float = 0.0
var footsteps: Footsteps


func _ready() -> void:
	add_to_group("player")
	attributes = Attributes.new()
	attributes.name = "Attributes"
	add_child(attributes)
	_base_max_health = health.max_health
	_base_max_posture = posture.max_posture
	model.rotation.y = deg_to_rad(start_facing_degrees)
	camera_rig.rotation.y = model.rotation.y
	_spawn_position = global_position
	bandages = max_bandages
	state_machine.setup(self)
	posture.broken.connect(_on_posture_broken)
	SaveGame.on_player_ready.call_deferred(self)
	Story.start_if_new.call_deferred()
	if start_with_all_arts:
		arts.unlock_all()
	frank = Frank.new()
	frank.name = "Frank"
	frank.setup(self)
	add_child(frank)
	footsteps = Footsteps.new()
	footsteps.loaded = true
	add_child(footsteps)
	add_child(Heartbeat.new())


func _physics_process(delta: float) -> void:
	coyote_timer = coyote_time if is_on_floor() else maxf(coyote_timer - delta, 0.0)
	jump_buffer_timer = input_buffer_time if Input.is_action_just_pressed("jump") else maxf(jump_buffer_timer - delta, 0.0)
	block_buffer_timer = input_buffer_time if Input.is_action_just_pressed("block") else maxf(block_buffer_timer - delta, 0.0)
	attack_buffer_timer = input_buffer_time if Input.is_action_just_pressed("attack") else maxf(attack_buffer_timer - delta, 0.0)
	dash_cooldown_timer = maxf(dash_cooldown_timer - delta, 0.0)
	deflect_timer = maxf(deflect_timer - delta, 0.0)
	counter_timer = maxf(counter_timer - delta, 0.0)
	_look()
	if is_on_floor():
		can_stomp = true
		_last_floor_position = global_position
	if Input.is_action_just_pressed("block"):
		_on_block_pressed()
	if Input.is_action_just_pressed("item_next"):
		tools.cycle(1)
	elif Input.is_action_just_pressed("item_prev"):
		tools.cycle(-1)
	if Input.is_action_just_pressed("art_next"):
		arts.cycle()
	_update_crouch()
	if sword_lowered and state_machine.current.name not in CALM_STATES and not _stumbling():
		raise_sword()

	_update_lock_on()
	root_motion_velocity = Mannequin.step_velocity(body.consume_root_motion(), delta)
	state_machine.physics_update(delta)
	# El empujón se suma solo durante este movimiento: no se acumula en la velocidad.
	velocity += push
	move_and_slide()
	velocity -= push
	_slide_off_enemy(delta)
	push = push.move_toward(Vector3.ZERO, 14.0 * delta)
	body.align_to_ground(get_floor_normal(), is_on_floor(), delta)
	body.update_locomotion(velocity, get_facing())

	DebugOverlay.watch("Estado", state_machine.current.name)
	DebugOverlay.watch("Velocidad", "%.1f m/s" % Vector2(velocity.x, velocity.z).length())
	DebugOverlay.watch("Objetivo", lock_target.display_name if lock_target else "—")
	DebugOverlay.watch("Ruido", "%.1f m%s" % [noise_radius(), " (agachado)" if crouching else ""])


## Agacharse se activa y desactiva con el botón (como en Sekiro). Se levanta al hacer cualquier otra
## cosa que no sea caminar (correr, saltar, atacar, cubrirse…), salvo el golpe mortal por sorpresa.
func _update_crouch() -> void:
	var state: StringName = state_machine.current.name
	if Input.is_action_just_pressed("crouch") and state == &"Ground":
		crouching = not crouching
	elif state != &"Ground" and state != &"Deathblow":
		crouching = false
	body.set_crouching(crouching)


## Envaina y camina, sin guardia.
func lower_sword() -> void:
	sword_lowered = true
	crouching = false
	lock_target = null
	body.at_ease(&"calm")


## En el aire sin haber saltado (un escalón, un desnivel): eso no es sacar la espada.
func _stumbling() -> bool:
	return state_machine.current.name == &"Air" and velocity.y <= 0.0 and velocity.y > -4.0


func raise_sword() -> void:
	if not sword_lowered:
		return
	sword_lowered = false
	body.at_ease(&"")


## Distancia (m) a la que los enemigos desprevenidos te oyen ahora. Quieto o agachado, casi nada.
func noise_radius() -> float:
	var speed: float = Vector2(velocity.x, velocity.z).length()
	match state_machine.current.name:
		&"Ground":
			if speed < 0.3:
				return 0.0
			if crouching:
				return 1.0
			return 6.0 if speed > 3.5 else 3.0
		&"Sprint":
			return 10.0
		&"Attack", &"Tool":
			return 6.0
		&"Dash", &"Air":
			return 5.0
	return 0.0


# --- Movimiento -------------------------------------------------------------

## Dirección de movimiento en el mundo según el stick y hacia dónde mira la cámara.
func get_move_direction() -> Vector3:
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var yaw: float = camera_rig.get_yaw()
	# Con objetivo fijado, "adelante" es hacia el enemigo (la cámara mira un poco en diagonal desde un lado).
	if lock_target:
		var to: Vector3 = direction_to_lock_target()
		if to.length_squared() > 0.0:
			yaw = atan2(-to.x, -to.z)
	return Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)


## Velocidad con objetivo fijado según hacia dónde se mueve respecto al enemigo.
func lock_on_speed_for(direction: Vector3) -> float:
	var to: Vector3 = direction_to_lock_target()
	if direction.length_squared() < 0.0001 or to.length_squared() < 0.0001:
		return lock_on_speed
	var dir: Vector3 = direction.normalized()
	var forward: float = dir.dot(to)
	var side: float = sqrt(maxf(1.0 - forward * forward, 0.0))
	var along: float = lock_on_speed if forward >= 0.0 else lock_on_back_speed
	return (along * absf(forward) + lock_on_side_speed * side) / maxf(absf(forward) + side, 0.001)


## Hacia dónde mira el personaje (en el plano horizontal).
func get_facing() -> Vector3:
	return -model.global_basis.z


func apply_gravity(delta: float) -> void:
	var multiplier: float = fall_gravity_multiplier if velocity.y < 0.0 else 1.0
	velocity.y -= gravity * multiplier * delta


## Velocidad del paso rápido en un instante; se limita a cero fuera de su duración.
func dash_speed_at(elapsed: float) -> float:
	var duration: float = maxf(dash_duration, 0.01)
	var progress: float = clampf(elapsed / duration, 0.0, 1.0)
	return dash_distance / duration * 2.0 * (1.0 - progress)


## Velocidad media de este fotograma para conservar la distancia exacta del paso.
func dash_speed_for_interval(previous_elapsed: float, elapsed: float, delta: float) -> float:
	var duration: float = maxf(dash_duration, 0.01)
	var start: float = clampf(previous_elapsed / duration, 0.0, 1.0)
	var finish: float = clampf(elapsed / duration, 0.0, 1.0)
	var distance: float = dash_distance * (2.0 * (finish - start) - (finish * finish - start * start))
	return distance / maxf(delta, 0.0001)


## Velocidad media de este fotograma en la voltereta: arranca con impulso y frena suave al levantarse.
## Recorrido acumulado: roll_distance · 1,5 · (p − p³/3), con p = progreso 0–1 (total = roll_distance).
func roll_speed_for_interval(previous_elapsed: float, elapsed: float, delta: float) -> float:
	var duration: float = maxf(roll_duration, 0.01)
	var a: float = clampf(previous_elapsed / duration, 0.0, 1.0)
	var b: float = clampf(elapsed / duration, 0.0, 1.0)
	var distance: float = roll_distance * 1.5 * ((b - b * b * b / 3.0) - (a - a * a * a / 3.0))
	return distance / maxf(delta, 0.0001)


## Acelera la velocidad horizontal hacia `direction * speed`.
func move_horizontal(direction: Vector3, speed: float, acceleration: float, delta: float) -> void:
	var target := direction * speed
	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	var rate: float = acceleration if direction.length_squared() > 0.0 else ground_deceleration
	horizontal = horizontal.move_toward(target, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z


## Gira el modelo suavemente hacia una dirección.
func face_direction(direction: Vector3, delta: float) -> void:
	if direction.length_squared() < 0.001:
		return
	var target_yaw: float = atan2(-direction.x, -direction.z)
	model.rotation.y = lerp_angle(model.rotation.y, target_yaw, 1.0 - exp(-turn_speed * delta))


## Aplica el avance real de la animación, frenando antes de atravesar al objetivo
## (y estirándolo un poco si está lejos, para que el golpe llegue: "magnetismo" de ataque).
func apply_root_motion(target: Node3D, stop_distance: float = 1.25) -> void:
	var motion := root_motion_velocity
	if target:
		var to := target.global_position - global_position
		to.y = 0.0
		var dist: float = to.length()
		var dir: Vector3 = to / maxf(dist, 0.001)
		var forward: float = motion.dot(dir)
		if forward > 0.0:
			if dist <= stop_distance:
				motion -= dir * forward
			elif dist > 2.5:
				motion += dir * forward * 0.35
	velocity.x = motion.x
	velocity.z = motion.z


## Gira al instante hacia una dirección (el cuerpo se ve girar en 0,1 s: Mannequin.ease_turn).
func snap_facing(direction: Vector3) -> void:
	if direction.length_squared() > 0.001:
		var before: float = model.rotation.y
		model.rotation.y = atan2(-direction.x, -direction.z)
		body.ease_turn(angle_difference(model.rotation.y, before))


## Dirección horizontal hacia el objetivo fijado (o Vector3.ZERO).
func direction_to_lock_target() -> Vector3:
	if lock_target == null:
		return Vector3.ZERO
	var to := lock_target.global_position - global_position
	to.y = 0.0
	return to.normalized()


## Hacia dónde orientar un ataque: el objetivo fijado, si no el stick, si no el frente.
func attack_direction() -> Vector3:
	if lock_target:
		return direction_to_lock_target()
	var input_dir := get_move_direction()
	return input_dir.normalized() if input_dir.length_squared() > 0.04 else get_facing()


func jump_velocity() -> float:
	return sqrt(2.0 * gravity * jump_height)


## ¿Se puede saltar ahora? (en el suelo o recién salido de él, y con salto guardado)
func wants_jump() -> bool:
	return jump_buffer_timer > 0.0 and coyote_timer > 0.0


func do_jump() -> void:
	velocity.y = jump_velocity()
	jump_buffer_timer = 0.0
	coyote_timer = 0.0


func wants_attack() -> bool:
	return attack_buffer_timer > 0.0


func wants_block() -> bool:
	return Input.is_action_pressed("block") or block_buffer_timer > 0.0


func consume_attack() -> void:
	attack_buffer_timer = 0.0


# --- Combate ----------------------------------------------------------------

## Pisotón (como Sekiro): en el aire, saltar otra vez sobre un enemigo cercano lo pisa,
## le daña la postura y te impulsa hacia arriba. Devuelve true si lo hizo.
func try_stomp() -> bool:
	if not can_stomp or is_on_floor():
		return false
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if enemy == null or enemy.is_dead():
			continue
		var to: Vector3 = enemy.global_position - global_position
		var height: float = -to.y
		to.y = 0.0
		# Hay que estar encima y de cara a él (no basta con saltar cerca).
		var facing_it: bool = to.length() < 0.3 or get_facing().dot(to.normalized()) > 0.3
		if to.length() <= stomp_range and height >= stomp_min_height and facing_it:
			can_stomp = false
			jump_buffer_timer = 0.0
			velocity.y = jump_velocity() * 0.85
			# Se impulsa un poco hacia atrás, alejándose del enemigo.
			var away: Vector3 = -to.normalized() if to.length() > 0.01 else -get_facing()
			velocity.x = away.x * 2.5
			velocity.z = away.z * 2.5
			body.play_action(&"jump", 0.15, 1.3, 0.05)
			enemy.receive_stomp(self)
			engaged_enemy = enemy
			return true
	return false


## Si hay un enemigo expuesto cerca, inicia el golpe mortal. Devuelve true si lo hizo.
func try_deathblow() -> bool:
	var best: Enemy = null
	var best_dist: float = 3.5
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		# Expuesto (postura rota) o desprevenido por la espalda (golpe mortal por sorpresa).
		if enemy == null or not (enemy.can_be_deathblowed() or enemy.can_be_stealth_killed(self)):
			continue
		var dist: float = global_position.distance_to(enemy.global_position)
		if enemy == lock_target:
			dist -= 1.0  # Preferir el fijado
		if dist < best_dist:
			best_dist = dist
			best = enemy
	if best == null:
		return false
	consume_attack()
	state_machine.transition_to(&"Deathblow", {"target": best})
	return true


## Mira al enemigo fijado; quieto, hacia donde mira la cámara.
func _look() -> void:
	body.life.amount = 0.0 if is_dead() else 1.0
	body.life.tired = clampf(1.0 - health.ratio() * 1.4, 0.0, 1.0)
	if state_machine.current.name == &"Scripted":  # La escena decide.
		return
	var camera: Camera3D = get_viewport().get_camera_3d()
	if lock_target:
		body.look_at_point(lock_target.lock_point() + Vector3.UP * 0.3)
	elif camera and state_machine.current.name == &"Ground" and Vector2(velocity.x, velocity.z).length() < 0.5:
		body.look_at_point(global_position + Vector3.UP * 1.6 - camera.global_basis.z * Vector3(6.0, 2.0, 6.0))
	else:
		body.look_ahead()


func is_dead() -> bool:
	return state_machine.current.name == &"Dead"


## Lo llama el Hurtbox cuando un arma enemiga nos alcanza.
func receive_hit(hit: HitData) -> int:
	if is_dead():
		return HitData.Result.IGNORED
	var attacker_enemy := hit.attacker as Enemy
	if attacker_enemy:
		engaged_enemy = attacker_enemy

	var to_attacker := hit.attacker.global_position - global_position
	to_attacker.y = 0.0
	to_attacker = to_attacker.normalized()
	var contact: Vector3 = global_position + Vector3.UP * 1.3 + to_attacker * 0.55

	# Pisar la hoja: paso rápido HACIA el enemigo justo cuando llega su estocada.
	if hit.kind == HitData.Kind.THRUST and counter_timer > 0.0 and dash_direction.dot(to_attacker) > 0.5:
		counter_timer = 0.0
		_on_thrust_countered(to_attacker)
		return HitData.Result.COUNTERED
	if invulnerable or state_machine.current.name == &"Scripted":  # En una escena nadie le pega.
		return HitData.Result.IGNORED
	# El barrido y el agarre se evitan saltando.
	if (hit.kind == HitData.Kind.SWEEP or hit.kind == HitData.Kind.GRAB) and not is_on_floor():
		return HitData.Result.IGNORED

	var facing_attacker: bool = get_facing().dot(to_attacker) > 0.2
	# Los ataques peligrosos (aviso rojo) no se pueden bloquear ni desviar.
	var guarding: bool = state_machine.current.name == &"Block" and not hit.is_perilous()

	if guarding and facing_attacker and deflect_timer > 0.0:
		# ¡Desvío! Sin daño, casi sin postura propia; el atacante la sufre.
		posture.add(hit.posture_damage * 0.25)
		Sfx.play(&"deflect", contact)
		CombatFX.sparks(contact, 30, 9.0)
		CombatFX.hitstop(0.09)
		CombatFX.shake(0.25)
		body.play_reaction(&"block_impact", 0.22, 0.05, 1.8)
		push = -to_attacker * (0.4 if hit.ranged else 1.6)  # Choque de espadas: los dos retroceden
		_spam_count = 0
		InputSetup.rumble(0.9, 0.15, 0.1)  # Seco y agudo: el desvío se reconoce hasta con los ojos cerrados.
		deflected.emit()
		return HitData.Result.DEFLECTED

	if guarding and facing_attacker:
		# Bloqueo: sin daño a la vida, pero la postura sube.
		posture.add(hit.posture_damage)
		Sfx.play(&"block", contact)
		CombatFX.sparks(contact, 10, 4.0)
		CombatFX.hitstop(0.04)
		CombatFX.shake(0.12)
		push = -to_attacker * (0.6 if hit.ranged else 2.5)
		body.play_reaction(&"block_impact", 0.3, 0.0, 1.4)
		body.flinch(to_attacker, 0.4)
		return HitData.Result.BLOCKED

	health.take_damage(hit.damage)
	posture.add(hit.posture_damage * 0.5)
	# Cuanto más fuerte el golpe, más se nota: pausa del impacto, temblor y reacción (ver Hitstun).
	var strength: int = PlayerHitstun.strength_of(hit.damage, hit.is_perilous() or hit.heavy)
	Sfx.play(&"hit", contact, 2.0 if strength == PlayerHitstun.Strength.HEAVY else 0.0)
	CombatFX.blood(contact)
	if strength == PlayerHitstun.Strength.HEAVY:
		CombatFX.blood(contact)
	CombatFX.hitstop([0.05, 0.08, 0.12][strength])
	body.flinch(to_attacker, [0.8, 1.1, 1.4][strength])
	CombatFX.shake([0.3, 0.5, 0.8][strength])
	if health.current <= 0.0:
		state_machine.transition_to(&"Dead")
	elif state_machine.current.name != &"Stagger":
		state_machine.transition_to(&"Hitstun", {"from": to_attacker, "strength": strength})
	return HitData.Result.HIT


## ¿Se puede usar ahora el arma secundaria? (LT pulsado y le queda munición)
func wants_tool() -> bool:
	if not Input.is_action_just_pressed("item"):
		return false
	if not tools.can_use():
		Sfx.play(&"block", global_position + Vector3.UP * 1.3, -18.0)  # "clic" seco: vacía
		return false
	return true


## Explosión de pólvora cerca (la propia, si se lanza demasiado cerca).
func receive_blast(origin: Vector3, damage: float) -> void:
	if is_dead() or invulnerable:
		return
	var away: Vector3 = global_position - origin
	away.y = 0.0
	away = away.normalized() if away.length() > 0.01 else -get_facing()
	health.take_damage(damage)
	posture.add(damage)
	CombatFX.blood(global_position + Vector3.UP * 1.2)
	body.flinch(-away, 1.2)
	push = away * 5.0
	if health.current <= 0.0:
		state_machine.transition_to(&"Dead")
	elif state_machine.current.name != &"Stagger":
		state_machine.transition_to(&"Hitstun", {"from": -away})


## Pisó un cepo (Snare): algo de daño, que nunca lo mata, y se queda sujeto un momento.
func receive_snare(damage: float) -> void:
	health.take_damage(minf(damage, health.current - 1.0))
	CombatFX.blood(global_position + Vector3.UP * 0.3)
	CombatFX.hitstop(0.06)
	CombatFX.shake(0.4)
	InputSetup.rumble(0.8, 0.6, 0.2)
	if state_machine.current.name != &"Stagger":
		state_machine.transition_to(&"Snared")


func _on_thrust_countered(to_attacker: Vector3) -> void:
	var contact: Vector3 = global_position + to_attacker * 0.8 + Vector3.UP * 0.2
	Sfx.play(&"counter", contact)
	Sfx.play(&"deflect", contact, -6.0)
	CombatFX.sparks(contact, 24, 6.0)
	CombatFX.hitstop(0.12)
	CombatFX.shake(0.35)
	snap_facing(to_attacker)
	state_machine.transition_to(&"Counter")


func respawn() -> void:
	raise_sword()
	global_position = _spawn_position
	velocity = Vector3.ZERO
	reset_physics_interpolation()
	model.rotation = Vector3(0.0, deg_to_rad(start_facing_degrees), 0.0)
	body.stop_action(0.1)
	restore()
	lock_target = null
	camera_rig.recenter()


## Recupera vida, postura, herramientas y vendajes (al reaparecer o al descansar).
func restore() -> void:
	health.heal(health.max_health)
	posture.reset()
	tools.refill()
	bandages = max_bandages


func spawn_position() -> Vector3:
	return _spawn_position


## Nuevo punto de reaparición (el último campamento donde descansó).
func set_spawn(at: Vector3, facing_degrees: float) -> void:
	_spawn_position = at
	start_facing_degrees = facing_degrees


## Kael no se queda de pie sobre la cabeza de un enemigo (lo mismo que Enemy._slide_off_player, al revés):
## deja de chocar con los enemigos un momento y resbala hacia fuera.
func _slide_off_enemy(delta: float) -> void:
	if _off_enemy_left > 0.0:
		_off_enemy_left -= delta
		if _off_enemy_left <= 0.0:
			collision_mask |= ENEMY_BODY_LAYER
		return
	for i in get_slide_collision_count():
		var hit: KinematicCollision3D = get_slide_collision(i)
		if hit.get_collider() is Enemy and hit.get_normal().y > 0.5:
			var away: Vector3 = global_position - (hit.get_collider() as Node3D).global_position
			away.y = 0.0
			if away.length() < 0.05:
				away = model.global_basis.z
			push = away.normalized() * 4.0
			_off_enemy_left = 0.35
			collision_mask &= ~ENEMY_BODY_LAYER
			return


## ¿Hay junto a Kael algo con lo que hacer algo con Y / E (soltar a Frank, abrir una puerta, recoger un
## escondite, descansar)? Entonces Y / E no da una patada (aviso del jugador: al soltar a Frank pateaba el aire).
func interaction_nearby() -> bool:
	for node in get_tree().get_nodes_in_group("interactables"):
		if node.has_method("offers_interaction") and node.offers_interaction(self):
			return true
	for node in get_tree().get_nodes_in_group("campfires"):
		if (node as Campfire).can_rest(self):
			return true
	return false


## Fogata a su alcance donde puede descansar ahora (o null). Solo cuenta si pulsa Y / E.
func wants_rest() -> Campfire:
	if not Input.is_action_just_pressed("interact"):
		return null
	for node in get_tree().get_nodes_in_group("interactables"):
		if node.has_method("offers_interaction") and node.offers_interaction(self):
			return null  # Hay algo más a mano (hablar con Dov, junto al fuego): va antes que descansar.
	for node in get_tree().get_nodes_in_group("campfires"):
		var fire := node as Campfire
		if fire and fire.can_rest(self):
			return fire
	return null


## Ventana de desvío al estilo Sekiro: 0,2 s, que se achica (hasta ~7 fotogramas) si se pulsa
## la guardia repetidamente. El castigo se borra tras medio segundo sin pulsar o al desviar con éxito.
func _on_block_pressed() -> void:
	var now: float = Time.get_ticks_msec() / 1000.0
	_spam_count = _spam_count + 1 if now - _last_block_press < spam_reset_time else 0
	deflect_timer = maxf(deflect_window - spam_penalty_step * _spam_count, deflect_window_spam)
	_last_block_press = now


func _on_posture_broken() -> void:
	Sfx.play(&"posture_break", global_position + Vector3.UP * 1.2)
	if not is_dead():
		state_machine.transition_to(&"Stagger")


# --- Fijar objetivo -----------------------------------------------------------

func _update_lock_on() -> void:
	if lock_target and lock_target.is_dead():
		# Como en Sekiro: al caer el fijado, pasa al enemigo más cercano que tengas delante.
		lock_target = _find_lock_target(0)
	elif lock_target and global_position.distance_to(lock_target.global_position) > lock_range * 1.3:
		lock_target = null

	if Input.is_action_just_pressed("lock_on"):
		if lock_target:
			lock_target = null
		else:
			lock_target = _find_lock_target(0)
			if lock_target == null:
				camera_rig.recenter()

	# Con objetivo fijado, mover el stick derecho a un lado cambia de objetivo.
	if lock_target:
		var stick_x: float = Input.get_axis("cam_left", "cam_right")
		if absf(stick_x) > 0.75 and not _stick_flicked:
			_stick_flicked = true
			var next := _find_lock_target(1 if stick_x > 0.0 else -1)
			if next:
				lock_target = next
		elif absf(stick_x) < 0.3:
			_stick_flicked = false
	if lock_target:
		engaged_enemy = lock_target


## Busca el mejor enemigo para fijar. side: 0 = el más centrado, -1/1 = hacia la izquierda/derecha.
func _find_lock_target(side: int) -> Enemy:
	var cam: Camera3D = camera_rig.camera
	var cam_forward: Vector3 = -cam.global_basis.z
	var best: Enemy = null
	var best_score: float = INF
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if enemy == null or enemy.is_dead() or enemy == lock_target:
			continue
		var to: Vector3 = enemy.lock_point() - cam.global_position
		if global_position.distance_to(enemy.global_position) > lock_range:
			continue
		var angle: float = cam_forward.angle_to(to)
		var lateral: float = cam.global_basis.x.dot(to.normalized())
		if side == 0 and angle > deg_to_rad(70.0):
			continue
		if side != 0 and signf(lateral) != float(side):
			continue
		if not _has_line_of_sight(enemy):
			continue
		var score: float = (absf(lateral) if side != 0 else angle) * 10.0 + to.length() * 0.2
		if score < best_score:
			best_score = score
			best = enemy
	return best


func _has_line_of_sight(enemy: Enemy) -> bool:
	var query := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.5, enemy.lock_point(), 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


# --- Curación ----------------------------------------------------------------------

## ¿Quiere vendarse? Sin vendajes suena un "clic" seco y no hace nada.
func wants_heal() -> bool:
	if not Input.is_action_just_pressed("heal"):
		return false
	if bandages <= 0:
		Sfx.play(&"block", global_position + Vector3.UP * 1.3, -18.0)
		return false
	return true


## El vendaje queda apretado: cura y se gasta.
func apply_bandage() -> void:
	if bandages <= 0:
		return
	bandages -= 1
	health.heal(health.max_health * bandage_heal_ratio)


# --- Experiencia -------------------------------------------------------------------

func gain_xp(amount: int) -> void:
	if amount > 0:
		xp += amount


## Al morir: la experiencia queda en su morral donde cayó (el morral anterior, si lo había, se pierde).
func drop_xp() -> void:
	for node in get_tree().get_nodes_in_group("xp_satchels"):
		node.queue_free()
	if xp > 0:
		var at: Vector3 = global_position if is_on_floor() else _last_floor_position
		XpSatchel.spawn(get_parent(), at, xp)
		xp = 0
	SaveGame.save(self)


## Recogió su morral.
func recover_xp(amount: int, at: Vector3) -> void:
	Sfx.play(&"pickup", at + Vector3.UP * 0.3)
	gain_xp(amount)
	SaveGame.save(self)


# --- Atributos ---------------------------------------------------------------------

## Sube un atributo pagando su coste en experiencia. Devuelve si pudo.
func raise_attribute(attribute: StringName) -> bool:
	if not attributes.can_raise(attribute, xp):
		return false
	xp -= attributes.next_cost()
	attributes.raise(attribute)
	apply_attributes()
	SaveGame.save(self)
	return true


## Ajusta vida y postura máximas a los atributos (lo ganado se suma también a la actual).
func apply_attributes() -> void:
	var new_health: float = attributes.max_health(_base_max_health)
	var gained: float = new_health - health.max_health
	health.max_health = new_health
	health.heal(maxf(gained, 0.0))
	posture.max_posture = attributes.max_posture(_base_max_posture)
	posture.changed.emit(posture.current, posture.max_posture)


## Golpe del jugador con Fuerza (daño) y Destreza (postura) aplicadas.
func make_hit(damage: float, posture_damage: float) -> HitData:
	return HitData.create(self, damage * attributes.damage_scale(), posture_damage * attributes.posture_scale())
