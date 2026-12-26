class_name Frank
extends Node3D
## Frank, el tití con rulos (guion §12, D22): el compañero de Kael. No habla, chilla; los subtítulos dicen
## lo que Kael entiende. Es un animal de verdad: no es un enemigo ni tiene nada sobrenatural.
## Todo él se construye en código (FrankFur: pelaje por capas y rulos) y se anima por código (respira, mueve la cola,
## parpadea, mira, gesticula). Lo crea el jugador (Player._ready) y empieza oculto: hasta que Kael lo
## encuentra en la red (FrankSnare) no aparece. Después va siempre en el hombro izquierdo de Kael.
## Su estado se guarda en Story: STORY_MET (ya va con Kael) y STORY_FREED (Kael lo soltó; si pasó de
## largo, Frank lo siguió igual, ofendido).

enum Mode { HIDDEN, TRAPPED, GROUND, RUNNING, HOPPING, PERCHED }
enum Pose { IDLE, CLING, COVER_EYES, POINT, SAD, TOUCH_CURLS, LOOK_OUT, DOZE, CHEER, SCRATCH, CROSS_ARMS, SLEEP,
	WAVE, PEEK, LOOK_HANDS, GROOM, EAT, LAUGH, SHIVER, HUG, YAWN, TILT }

signal perched

## El gesto que acompaña a algunas frases suyas (id de la línea → gesto): manda sobre el que ponga quien la pida.
const LINE_POSES: Dictionary = {
	"frank_idle_long_3": Pose.GROOM, "frank_idle_long_4": Pose.GROOM, "frank_idle_long_5": Pose.TILT, "frank_idle_long_6": Pose.HUG,
	"frank_rest_2": Pose.EAT, "frank_rest_4": Pose.HUG, "frank_zone_mountain_1": Pose.SHIVER, "frank_found_item_1": Pose.CHEER,
	"frank_found_item_3": Pose.EAT, "frank_throw_hit_1": Pose.LAUGH, "frank_throw_hit_2": Pose.LAUGH, "frank_throw_wait_2": Pose.EAT,
	"frank_safe_1": Pose.HUG, "frank_safe_2": Pose.HUG, "frank_camp_5": Pose.LAUGH, "frank_path_falls_4": Pose.LAUGH,
	"frank_path_canal_4": Pose.LAUGH, "frank_path_snow_4": Pose.EAT, "frank_path_snow_2": Pose.LOOK_HANDS, "frank_talk_soup": Pose.EAT,
	"frank_peel": Pose.EAT, "frank_talk_eleven": Pose.LOOK_HANDS, "frank_talk_cape": Pose.HUG,
	# Cuando le hablan a él (FrankChat).
	"frank_fan_child_2": Pose.WAVE, "frank_fan_child_after_2": Pose.SAD, "frank_fan_sweeper_2": Pose.PEEK, "frank_fan_old_man_2": Pose.EAT,
	"frank_fan_road_man_2": Pose.CLING, "frank_fan_mother_2": Pose.PEEK, "frank_fan_mountain_door_3_2": Pose.TILT, "frank_fan_boy_home_2": Pose.CROSS_ARMS,
	"frank_fan_river_queue_1_2": Pose.CHEER, "frank_fan_river_queue_2_2": Pose.LOOK_HANDS, "frank_fan_river_queue_3_2": Pose.WAVE,
	"frank_fan_shelter_healer_2": Pose.LOOK_HANDS, "frank_fan_shelter_carter_2": Pose.WAVE, "frank_fan_shelter_girl_4": Pose.CHEER,
	"frank_fan_shelter_river_2": Pose.CROSS_ARMS, "frank_fan_shelter_scribe_2": Pose.EAT, "frank_talk_monkey": Pose.CROSS_ARMS,
	"frank_path_rope_2": Pose.CROSS_ARMS, "frank_path_rope_4": Pose.CHEER, "frank_path_rope_alone_2": Pose.CROSS_ARMS, "frank_path_rope_alone_4": Pose.HUG,
	"frank_path_leaf_2": Pose.TOUCH_CURLS, "frank_path_leaf_4": Pose.LAUGH, "frank_path_weight_1": Pose.TILT, "frank_path_weight_3": Pose.CROSS_ARMS,
}

const STORY_MET: StringName = StoryMarks.FRANK_MET
const STORY_FREED: StringName = StoryMarks.FRANK_FREED

## Los colores de su lámina (docs/estilo/referencias/frank_b.jpg).
const FUR := Color(0.52, 0.32, 0.18)
const FUR_DARK := Color(0.4, 0.23, 0.13)
const CURLS := Color(0.66, 0.36, 0.15)
const FACE := Color(0.62, 0.5, 0.45)
const BELLY := Color(0.8, 0.71, 0.57)
const TUFTS := Color(0.95, 0.9, 0.83)
const HANDS := Color(0.42, 0.32, 0.28)
const RING_DARK := Color(0.27, 0.19, 0.14)
const RING_PALE := Color(0.87, 0.79, 0.66)
## Lo grande que es respecto a sus medidas de abajo.
const SIZE: float = 0.93
## Sobre el hombro: cuánto hacia el cuello (0 = articulación del brazo, 1 = cuello) y cuánto encima.
const PERCH_TOWARD_NECK: float = 0.16
const PERCH_HEIGHT: float = 0.065
const TAIL_SEGMENTS: int = 12
const TAIL_SEGMENT_LENGTH: float = 0.042
const RUN_SPEED: float = 8.0
## Dormido junto al fuego: a cuánto de Kael (m), y lo que tarda en hacerse un ovillo (s⁻¹).
const SLEEP_ASIDE: float = 0.62
const CURL_SPEED: float = 2.2
## Cuánto ladea la cabeza y cuánto alza las orejas en cada gesto (rad).
const ROLLS: Dictionary = {Pose.TOUCH_CURLS: 0.25, Pose.SCRATCH: 0.25, Pose.TILT: 0.42, Pose.WAVE: 0.16, Pose.HUG: -0.3, Pose.EAT: 0.05}
const EARS: Dictionary = {Pose.CLING: 0.3, Pose.POINT: 0.35, Pose.LOOK_OUT: 0.3, Pose.TILT: 0.15, Pose.CHEER: 0.3, Pose.WAVE: 0.25, Pose.PEEK: 0.2, Pose.LAUGH: 0.2,
	Pose.SAD: -0.4, Pose.SLEEP: -0.35, Pose.DOZE: -0.25, Pose.SHIVER: -0.35, Pose.HUG: -0.15, Pose.YAWN: -0.2, Pose.CROSS_ARMS: -0.15}
## Cuánto se inclina el cuerpo hacia delante en algunos gestos (rad).
const LEANS: Dictionary = {Pose.HUG: 0.3, Pose.GROOM: 0.18, Pose.LAUGH: -0.12, Pose.YAWN: -0.1, Pose.SHIVER: 0.1}
const MOUTH_SIZE: Vector3 = Vector3(0.011, 0.005, 0.004)
## Rato (s) entre intentos de parlotear solo cuando va tranquilo en el hombro.
const IDLE_CHATTER_EVERY: Vector2 = Vector2(90.0, 180.0)
## Comentarios "de charla" (no avisos ni pistas): entre dos de ellos pasan al menos `chat_gap` segundos,
## para que Frank acompañe sin agobiar.
const CHATTY: Array[StringName] = [&"idle", &"idle_long", &"heal", &"heal_danger", &"kill", &"kill_2", &"kill_3", &"clang", &"safe", &"rest", &"stagger",
	&"scared", &"found_item", &"death_first", &"death_again", &"throw_hit", &"happy", &"bandages_out"]

var mode: Mode = Mode.HIDDEN
var pose: Pose = Pose.IDLE
## Hacia dónde mira la cabeza (en el mundo); null = al frente.
var look_target: Variant = null
## Hacia dónde señala (pose POINT).
var point_direction: Vector3 = Vector3.FORWARD

## El tití canoso del epílogo.
var old: bool = false
var _player: Player
var _shoulder: Node3D
var _neck: Node3D
var _rig: Node3D
var _head: Node3D
var _mouth: Node3D
var _eyes: Array[Node3D] = []
var _ears: Array[Node3D] = []  # Los abanicos blancos: se alzan y se caen con lo que siente.
var _brows: Array[Node3D] = []
var _brow: Vector2 = Vector2.ZERO  # (subida, inclinación) actuales; inclinación > 0 = pena
var _lids: float = 1.0  # 1 = ojos abiertos, 0 = cerrados
var _arms: Array[Node3D] = []  # [izquierdo, derecho]
var _elbows: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _tail: Array[Node3D] = []
var _hand_open: MeshInstance3D  # La mano derecha abierta, y con el índice estirado (solo al señalar).
var _hand_point: Node3D
var _bite: Node3D  # El trozo de fruta que mordisquea.
var _ear_lift: float = 0.0
var _roll: float = 0.0
var _time: float = 0.0
var _blink_at: float = 2.0
var _blink_end: float = 0.0
var _talk_until: float = 0.0
var _shake_until: float = 0.0
var _flinch_until: float = 0.0
var _arm_angles: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]  # (x, z) actuales, suavizados
var _elbow_angles: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _head_angles: Vector2 = Vector2.ZERO
var _curl: float = 0.0  # 0 = sentado, 1 = hecho un ovillo de lado
# Salto: de `_hop_from` a lo que devuelva `_hop_target` (se recalcula: el hombro se mueve).
var _hop_from: Transform3D
var _hop_target: Callable
var _hop_elapsed: float = 0.0
var _hop_time: float = 0.6
var _hop_height: float = 0.8
var _hop_then: Mode = Mode.PERCHED
# Atrapado: sigue a este nodo (la red).
var _trap_anchor: Node3D
# Corriendo por el suelo hacia Kael.
var _run_then_hop: bool = true
var _next_idle_chatter: float = 40.0
var _last_health: float = -1.0
var _gesture_until: float = 0.0
var _gesture_from: float = 0.0
## Segundos mínimos entre dos comentarios de charla (las pruebas lo ponen a 0).
var chat_gap: float = 30.0
var _last_chat: float = -1000.0
var _point_turn: Basis = Basis.IDENTITY
var _seat_turn: float = 0.0  # 1 = girado en el hombro, 0 = como va siempre
## Quién decide cuándo habla (consejos, bromas, pistas).
var advisor: FrankAdvisor
## Lanzar fruta para distraer (cruz abajo).
var thrower: FrankThrow


func setup(player: Player) -> void:
	_player = player


func _ready() -> void:
	top_level = true
	_build()
	visible = false
	Voice.spoken.connect(_on_spoken)
	Story.changed.connect(sync_with_story)
	if _player:
		_shoulder = _player.body.bone_attachment(Bones.name(&"LeftArm"))
		_neck = _player.body.bone_attachment(Bones.name(&"Neck"))
		_player.health.changed.connect(_on_health_changed)
		_last_health = _player.health.current
		advisor = FrankAdvisor.new()
		advisor.name = "Advisor"
		advisor.setup(self, _player)
		add_child(advisor)
		thrower = FrankThrow.new()
		thrower.name = "Thrower"
		thrower.setup(self, _player)
		add_child(thrower)
	sync_with_story.call_deferred()


## Coloca a Frank según la partida: en el hombro si ya lo conoció; si no, oculto (la red lo atrapa).
func sync_with_story() -> void:
	if _player == null:  # En una escena con su decorado: lo coloca ella.
		return
	if Story.heard(STORY_MET):
		perch()
	elif mode == Mode.PERCHED:
		hide_away()


func is_with_kael() -> bool:
	return mode == Mode.PERCHED or mode == Mode.HOPPING or mode == Mode.RUNNING


# --- Órdenes -----------------------------------------------------------------------------

func hide_away() -> void:
	mode = Mode.HIDDEN
	visible = false


## Queda colgando dentro de la red (sigue al nodo `anchor`).
func trap(anchor: Node3D) -> void:
	_trap_anchor = anchor
	mode = Mode.TRAPPED
	pose = Pose.CLING
	visible = true


## Directo al hombro de Kael.
func perch() -> void:
	mode = Mode.PERCHED
	pose = Pose.IDLE
	_gesture_until = 0.0
	look_target = null
	visible = true
	if _shoulder:
		global_transform = perch_transform()
		reset_physics_interpolation()


## Salta desde donde esté hasta `target` (un Callable que devuelve el Transform3D de llegada).
func hop(target: Callable, seconds: float, height: float, then: Mode) -> void:
	_hop_from = global_transform.orthonormalized()
	_hop_target = target
	_hop_elapsed = 0.0
	_hop_time = seconds
	_hop_height = height
	_hop_then = then
	mode = Mode.HOPPING
	visible = true


func hop_to_shoulder(seconds: float = 0.55) -> void:
	hop(perch_transform, seconds, 0.7, Mode.PERCHED)


## Cae / salta al suelo en `at`, mirando hacia `facing`.
func hop_to_ground(at: Vector3, facing: Vector3, seconds: float = 0.5, height: float = 0.4) -> void:
	var target := Transform3D(_basis_facing(facing), at)
	hop(func() -> Transform3D: return target, seconds, height, Mode.GROUND)


## Corre por el suelo hasta Kael y le salta al hombro.
## Baja del hombro y se duerme hecho un ovillo en el suelo, al lado de Kael.
func curl_up() -> void:
	if mode != Mode.PERCHED or _player == null:
		return
	var side: Vector3 = -_player.model.global_basis.x
	var at: Vector3 = _player.global_position + side * SLEEP_ASIDE - _player.model.global_basis.z * 0.12
	var ray := PhysicsRayQueryParameters3D.create(at + Vector3.UP, at + Vector3.DOWN, 1)
	var ground: Dictionary = get_world_3d().direct_space_state.intersect_ray(ray)
	hop_to_ground(ground.get("position", at), side.rotated(Vector3.UP, 0.5), 0.55, 0.25)
	_gesture_until = 0.0
	pose = Pose.SLEEP


func is_curled_up() -> bool:
	return pose == Pose.SLEEP


## Se despierta y vuelve al hombro.
func wake_up() -> void:
	if pose != Pose.SLEEP:
		return
	pose = Pose.IDLE
	hop_to_shoulder(0.45)


func run_to_kael(from: Vector3) -> void:
	global_position = from
	reset_physics_interpolation()
	mode = Mode.RUNNING
	pose = Pose.IDLE
	visible = true


## Deja el gesto si es `which` (al levantarse Kael, Frank deja de dormitar).
func end_gesture(which: Pose) -> void:
	if pose == which:
		_gesture_until = _time


## Gesto durante unos segundos (taparse los ojos, cabizbajo…); luego vuelve a estar tranquilo.
func gesture(which: Pose, seconds: float) -> void:
	pose = which
	_gesture_from = _time
	_gesture_until = _time + seconds


## Señala `at` (en el mundo) durante unos segundos: se gira en el hombro, estira el brazo y lo mira.
func point_at(at: Vector3, seconds: float = 1.8) -> void:
	point_direction = (at - head_position()).normalized()
	if mode == Mode.PERCHED and _seat_turn == 0.0:
		_point_turn = global_basis.orthonormalized()
	gesture(Pose.POINT, seconds)


## Sacudida de "perro mojado" (al caer de la red).
func shake(seconds: float = 0.7) -> void:
	_shake_until = _time + seconds


## Chilla un evento de Frank (VoiceLines[&"frank"]). Devuelve true si sonó.
func say(event: StringName) -> bool:
	var chatty: bool = event in CHATTY
	if chatty and _time - _last_chat < chat_gap:
		return false
	var spoke: bool = Voice.say(&"frank", event, head_position())
	if spoke and chatty:
		_last_chat = _time
	return spoke


func head_position() -> Vector3:
	return _head.global_position if _head else global_position


## Dónde se sienta en el hombro de Kael (mirando hacia donde mira Kael).
func perch_transform() -> Transform3D:
	var arm: Vector3 = _shoulder.global_position
	var neck: Vector3 = _neck.global_position
	var inward: Vector3 = neck - arm
	inward.y = 0.0
	var at: Vector3 = arm + inward * PERCH_TOWARD_NECK + Vector3.UP * PERCH_HEIGHT
	var forward: Vector3 = -_player.model.global_basis.z
	# Un poco girado hacia fuera, como quien va sentado de lado.
	forward = forward.rotated(Vector3.UP, deg_to_rad(18.0))
	return Transform3D(_basis_facing(forward), at)


# --- Cada fotograma ----------------------------------------------------------------------------

func _process(delta: float) -> void:
	_time += delta
	if _gesture_until > 0.0 and _time >= _gesture_until:
		_gesture_until = 0.0
		if mode == Mode.PERCHED:
			pose = Pose.IDLE
	match mode:
		Mode.TRAPPED:
			if _trap_anchor:
				global_transform = _trap_anchor.global_transform.orthonormalized()
		Mode.PERCHED:
			if _shoulder:
				var seat: Transform3D = perch_transform()
				if _seat_turn != 0.0 or pose in [Pose.POINT, Pose.GROOM, Pose.HUG]:
					# Se gira en el hombro: hacia lo que señala o, para peinarlo o abrazarlo, hacia la cabeza de Kael. Luego vuelve.
					var way: Vector3 = -seat.basis.z
					if pose == Pose.POINT:
						way = point_direction
					elif pose in [Pose.GROOM, Pose.HUG]:
						way = _neck.global_position - seat.origin
					_seat_turn = 1.0 if pose in [Pose.POINT, Pose.GROOM, Pose.HUG] else move_toward(_seat_turn, 0.0, delta * 2.5)
					_point_turn = _point_turn.slerp(_basis_facing(way), minf(delta * (10.0 if pose == Pose.POINT else 7.0), 1.0))
					seat.basis = _point_turn.slerp(seat.basis, 1.0 - _seat_turn) if _seat_turn < 1.0 else _point_turn
				else:
					_point_turn = seat.basis
				global_transform = seat
			_idle_chatter()
		Mode.HOPPING:
			_update_hop(delta)
		Mode.RUNNING:
			_update_run(delta)
	if visible:
		_animate(delta)


func _update_hop(delta: float) -> void:
	_hop_elapsed += delta
	var t: float = clampf(_hop_elapsed / _hop_time, 0.0, 1.0)
	var to: Transform3D = _hop_target.call()
	var at: Vector3 = _hop_from.origin.lerp(to.origin, t) + Vector3.UP * sin(t * PI) * _hop_height
	var turn: Basis = _hop_from.basis.slerp(to.basis.orthonormalized(), minf(t * 1.5, 1.0))
	global_transform = Transform3D(turn, at)
	if t >= 1.0:
		mode = _hop_then
		if mode == Mode.PERCHED:
			pose = Pose.IDLE
			perched.emit()


func _update_run(delta: float) -> void:
	var shoulder: Transform3D = perch_transform()
	var goal: Vector3 = shoulder.origin
	goal.y = _player.global_position.y
	var to: Vector3 = goal - global_position
	to.y = 0.0
	if to.length() < 1.1:
		hop_to_shoulder(0.45)
		return
	var step: Vector3 = to.normalized() * minf(RUN_SPEED * delta, to.length())
	global_position = Vector3(global_position.x + step.x, _player.global_position.y, global_position.z + step.z)
	global_basis = _basis_facing(to)


func _idle_chatter() -> void:
	if _time < _next_idle_chatter:
		return
	_next_idle_chatter = _time + randf_range(IDLE_CHATTER_EVERY.x, IDLE_CHATTER_EVERY.y)
	if advisor and advisor.is_quiet():
		return
	if _player and _player.lock_target == null and _player.state_machine.current.name == &"Ground":
		say(&"idle")


func _on_health_changed(current: float, _maximum: float) -> void:
	if _last_health >= 0.0 and current < _last_health and mode == Mode.PERCHED:
		_flinch_until = _time + 0.45
		say(&"scared")
	_last_health = current


func _on_spoken(speaker: StringName, _event: StringName, id: String) -> void:
	if speaker == &"frank":
		_talk_until = _time + Voice.last_seconds
		if LINE_POSES.has(id) and mode == Mode.PERCHED and pose != Pose.DOZE:
			gesture.call_deferred(LINE_POSES[id], maxf(Voice.last_seconds + 0.6, 2.4))


# --- Animación por código ------------------------------------------------------------------------

func _animate(delta: float) -> void:
	var talking: bool = _time < _talk_until
	var running: bool = mode == Mode.RUNNING
	# Respira y, si corre, va a saltitos.
	var bob: float = sin(_time * 3.2) * 0.004
	if running:
		bob = absf(sin(_time * 16.0)) * 0.07
	elif pose == Pose.CHEER:
		bob = absf(sin(_time * 11.0)) * 0.018
	elif pose == Pose.LAUGH:
		bob = absf(sin(_time * 14.0)) * 0.008
	elif mode == Mode.TRAPPED:
		bob = sin(_time * 7.0) * 0.012  # Forcejea.
	# Sacudida tras caer de la red.
	var shake_left: float = _shake_until - _time
	_rig.rotation.y = sin(_time * 42.0) * 0.6 * clampf(shake_left / 0.7, 0.0, 1.0) if shake_left > 0.0 else 0.0
	if pose == Pose.SHIVER:  # Tirita.
		_rig.rotation.y = sin(_time * 55.0) * 0.035
	# Agacharse del susto.
	var flinch: float = 1.0 if _time < _flinch_until else 0.0
	_rig.rotation.x = lerpf(_rig.rotation.x, -0.35 * flinch - LEANS.get(pose, 0.0) * (1.0 - flinch), minf(delta * 14.0, 1.0))
	# Dormido: se tumba de lado, encogido, y respira hondo y despacio.
	_curl = move_toward(_curl, 1.0 if pose == Pose.SLEEP and mode == Mode.GROUND else 0.0, delta * (CURL_SPEED if pose == Pose.SLEEP else 6.0))
	var lying: float = smoothstep(0.0, 1.0, _curl)
	var breath: float = sin(_time * 1.5)
	_rig.rotation.z = -1.38 * lying
	_rig.position = Vector3(-0.09 * lying, lerpf(bob, 0.062 + breath * 0.0015, lying), 0.0)
	_rig.scale = Vector3.ONE * SIZE * (Vector3.ONE + Vector3(0.022, 0.0, 0.022) * breath * lying)
	# Brazos según la pose.
	var targets: Array[Vector2] = _pose_arms(pose if flinch == 0.0 else Pose.CLING)
	var folds: Array[Vector2] = _pose_elbows(pose if flinch == 0.0 else Pose.CLING)
	for i in 2:
		_arm_angles[i] = _arm_angles[i].lerp(targets[i], minf(delta * 10.0, 1.0))
		var swing: float = sin(_time * 16.0 + i * PI) * 0.6 if running else 0.0
		_arms[i].rotation = Vector3(_arm_angles[i].x + swing, 0.0, _arm_angles[i].y)
		_elbow_angles[i] = _elbow_angles[i].lerp(folds[i], minf(delta * 10.0, 1.0))
		_elbows[i].rotation = Vector3(_elbow_angles[i].x, 0.0, _elbow_angles[i].y)
	for i in 2:
		_legs[i].rotation.x = sin(_time * 16.0 + i * PI) * 0.7 if running else 0.55 * lying
	# Cabeza: mira al objetivo; al hablar, cabecea deprisa; triste, cabizbajo.
	var aim: Vector2 = _head_aim()
	if pose == Pose.SAD:
		aim = Vector2(-0.45, aim.y * 0.3)
	elif pose == Pose.DOZE:  # Da cabezadas.
		aim = Vector2(-0.55 - 0.12 * maxf(sin(_time * 1.3), 0.0), 0.15)
	elif pose == Pose.SLEEP:  # El hocico contra el pecho; de vez en cuando se acomoda.
		aim = Vector2(-0.85 + 0.03 * breath, 0.25 + 0.12 * smoothstep(0.96, 1.0, sin(_time * 0.41)))
	elif pose == Pose.LOOK_OUT:  # Otea de lado a lado.
		aim = Vector2(0.1, sin(_time * 1.6) * 0.7)
	elif pose == Pose.CROSS_ARMS:  # Muy digno: la barbilla arriba y la cara vuelta.
		aim = Vector2(0.28, 0.55)
	elif pose == Pose.LOOK_HANDS:  # Una mano, la otra, y otra vez la primera.
		aim = Vector2(-0.5, 0.32 * signf(sin(_time * 2.4)))
	elif pose == Pose.EAT:
		aim = Vector2(-0.12 + sin(_time * 16.0) * 0.03, sin(_time * 0.9) * 0.3)
	elif pose == Pose.LAUGH:
		aim = Vector2(0.32 + sin(_time * 14.0) * 0.06, 0.1)
	elif pose == Pose.YAWN:
		aim = Vector2(0.4 * _swell(), 0.0)
	elif pose == Pose.SHIVER:
		aim = Vector2(-0.3, sin(_time * 50.0) * 0.03)
	elif pose == Pose.HUG:
		aim = Vector2(-0.05, 0.25)
	elif pose == Pose.GROOM:
		aim = Vector2(0.12 + sin(_time * 1.9) * 0.08, sin(_time * 1.3) * 0.2)
	if talking:
		aim += Vector2(sin(_time * 28.0) * 0.08, sin(_time * 13.0) * 0.06)
	_head_angles = _head_angles.lerp(aim, minf(delta * 9.0, 1.0))
	_roll = lerpf(_roll, ROLLS.get(pose, sin(_time * 1.1) * 0.06), minf(delta * 7.0, 1.0))
	_head.rotation = Vector3(_head_angles.x, _head_angles.y, _roll)
	# Los abanicos de las orejas: arriba si algo le interesa, abajo si está triste o tiene frío; van con la cabeza y dan tirones.
	var lift: float = EARS.get(pose if flinch == 0.0 else Pose.CLING, 0.0) + (0.12 * sin(_time * 21.0) if talking else 0.0)
	lift += 0.3 * smoothstep(0.985, 1.0, sin(_time * 0.83)) * sin(_time * 30.0) - clampf(bob * 6.0, -0.2, 0.3)
	_ear_lift = lerpf(_ear_lift, lift, minf(delta * 11.0, 1.0))
	for i in 2:
		_ears[i].rotation.z = (-1.0 if i == 0 else 1.0) * (_ear_lift + (0.3 if pose == Pose.TILT and i == 1 else 0.0))
	_hand_point.visible = pose == Pose.POINT and flinch == 0.0
	_hand_open.visible = not _hand_point.visible
	_bite.visible = pose == Pose.EAT and _time - _gesture_from > 0.25
	# Callado, la boca es la pintada; al chillar o reír se abre de verdad.
	var open: float = 0.5 + absf(sin(_time * 30.0)) * 1.6 if talking else 0.0
	if pose == Pose.CHEER or (pose == Pose.PEEK and not _hiding()):
		open = maxf(open, 1.5)
	elif pose == Pose.LAUGH:
		open = 1.3 + 0.5 * sin(_time * 14.0)
	elif pose == Pose.YAWN:
		open = 2.6 * _swell()
	elif pose == Pose.EAT and _bite.visible:
		open = maxf(sin(_time * 16.0), 0.0) * 0.5
	_mouth.visible = open > 0.05
	_mouth.scale = Vector3(1.0 if open < 1.9 else 0.85, maxf(open, 0.1), 1.0)
	# Parpadeo.
	if _time >= _blink_at:
		_blink_end = _time + 0.12
		_blink_at = _time + randf_range(2.5, 5.0)
	var face: Vector3 = _expression(pose if flinch == 0.0 else Pose.CLING)
	_brow = _brow.lerp(Vector2(face.x, face.y), minf(delta * 10.0, 1.0))
	_lids = lerpf(_lids, face.z, minf(delta * 8.0, 1.0))
	for eye in _eyes:
		eye.scale.y = maxf(0.15, 0.0 if _time < _blink_end else _lids)
		for k in 3:  # Cerrado, solo se ve la línea de las pestañas (el párpado está pintado).
			(eye.get_child(k) as Node3D).visible = eye.scale.y > 0.3
	for i in 2:
		_brows[i].position.y = 0.0225 + 0.008 * _brow.x + (absf(sin(_time * 9.0)) * 0.002 if talking else 0.0)
		_brows[i].rotation.z = (-1.0 if i == 0 else 1.0) * -_brow.y
	# Cola: cuelga hacia atrás, se mece y la punta se enrosca (triste: se la abraza).
	for i in _tail.size():
		var k: float = float(i) / float(_tail.size())
		var sway: float = sin(_time * 1.8 - i * 0.45) * (0.08 + 0.1 * k)
		var curl: float = -0.32 if i >= _tail.size() - 4 else 0.05
		if pose == Pose.SAD:
			curl = -0.25
		elif pose in [Pose.CHEER, Pose.WAVE, Pose.LAUGH, Pose.PEEK]:  # Contento, la menea.
			sway = sin(_time * 7.0 - i * 0.5) * (0.1 + 0.16 * k)
		if lying > 0.0:  # La cola, alrededor, hasta la nariz; la punta se le mueve en sueños.
			curl = lerpf(curl, 0.62 if i < 3 else 0.3, lying)
			sway = lerpf(sway, 0.09 * smoothstep(0.93, 1.0, sin(_time * 0.7)) * sin(_time * 9.0) * k, lying)
		if running:
			sway = sin(_time * 16.0 - i * 0.6) * 0.15
			curl = 0.1
		_tail[i].rotation = Vector3(curl, 0.0, sway)


## La cara de cada pose: (cejas arriba, pena, ojos abiertos).
func _expression(which: Pose) -> Vector3:
	match which:
		Pose.CLING:
			return Vector3(1.0, 0.5, 1.1)
		Pose.COVER_EYES:  # Tapado y, por si acaso, apretando los ojos.
			return Vector3(0.6, 0.5, 0.0)
		Pose.POINT:
			return Vector3(0.9, -0.15, 1.1)
		Pose.SAD:
			return Vector3(0.2, 0.6, 0.65)
		Pose.TOUCH_CURLS:
			return Vector3(0.6, 0.15, 0.9)
		Pose.LOOK_OUT:
			return Vector3(0.7, -0.1, 0.8)
		Pose.DOZE, Pose.SLEEP:
			return Vector3(-0.2, 0.2, 0.0)
		Pose.CHEER:
			return Vector3(1.0, 0.0, 1.05)
		Pose.SCRATCH:
			return Vector3(0.5, -0.2, 0.85)
		Pose.CROSS_ARMS:
			return Vector3(-0.5, -0.5, 0.6)
		Pose.WAVE, Pose.TILT:
			return Vector3(0.9, 0.05, 1.05)
		Pose.PEEK:
			return Vector3(1.0, 0.1, 0.0 if _hiding() else 1.1)
		Pose.LOOK_HANDS:
			return Vector3(0.7, 0.25, 0.8)
		Pose.GROOM:
			return Vector3(0.3, -0.25, 0.65)
		Pose.EAT:
			return Vector3(0.4, 0.1, 0.7)
		Pose.LAUGH:
			return Vector3(0.9, 0.2, 0.0)
		Pose.SHIVER:
			return Vector3(0.7, 0.6, 0.55)
		Pose.HUG:
			return Vector3(0.4, 0.35, 0.0)
		Pose.YAWN:
			return Vector3(0.8, 0.2, 1.0 - _swell())
	return Vector3(0.0, 0.0, 1.0)


## Ángulos (x adelante/arriba, z hacia dentro/fuera) de los brazos [izquierdo, derecho] para cada pose.
func _pose_arms(which: Pose) -> Array[Vector2]:
	match which:
		Pose.CLING:
			return [Vector2(2.1, -0.35), Vector2(2.1, 0.35)]
		Pose.COVER_EYES:
			return [Vector2(1.46, 0.0), Vector2(1.46, 0.0)]
		Pose.POINT:
			# Brazo derecho estirado hacia el objetivo (más arriba si está alto: un arquero en un muro).
			var flat: float = Vector2(point_direction.x, point_direction.z).length()
			var lift: float = clampf(atan2(point_direction.y, maxf(flat, 0.001)), -0.5, 0.9)
			return [Vector2(0.36, 0.16), Vector2(1.55 + lift, 0.0)]
		Pose.SAD:
			return [Vector2(0.42, 0.2), Vector2(0.42, -0.2)]
		Pose.TOUCH_CURLS:
			return [Vector2(0.36, 0.16), Vector2(1.7, 0.35)]
		Pose.LOOK_OUT:  # La mano de visera.
			return [Vector2(0.36, 0.16), Vector2(1.5, 0.2)]
		Pose.DOZE:  # Las manos en la barriga.
			return [Vector2(0.55, 0.05), Vector2(0.55, -0.05)]
		Pose.SLEEP:  # Abrazado a sí mismo.
			return [Vector2(0.95, 0.1), Vector2(0.8, -0.1)]
		Pose.CHEER:  # Los dos puños arriba, a botes.
			var pump: float = sin(_time * 11.0) * 0.3
			return [Vector2(2.3 + pump, -0.4), Vector2(2.3 + pump, 0.4)]
		Pose.SCRATCH:  # Se rasca detrás de la oreja.
			return [Vector2(0.36, 0.16), Vector2(1.75, 0.55)]
		Pose.CROSS_ARMS:
			return [Vector2(0.75, -0.1), Vector2(0.9, 0.1)]
		Pose.WAVE:  # Saluda con la mano derecha.
			return [Vector2(0.36, 0.16), Vector2(2.45, 0.55)]
		Pose.PEEK:  # ¡Cucú!: se tapa los ojos y los destapa.
			if _hiding():
				return [Vector2(1.46, 0.0), Vector2(1.46, 0.0)]
			return [Vector2(1.6, -0.75), Vector2(1.6, 0.75)]
		Pose.LOOK_HANDS:
			var first: float = maxf(signf(sin(_time * 2.4)), 0.0)
			return [Vector2(0.7 + 0.35 * first, 0.0), Vector2(1.05 - 0.35 * first, 0.0)]
		Pose.GROOM:  # Las dos manos hurgando en el pelo de Kael.
			return [Vector2(1.75 + sin(_time * 7.0) * 0.1, -0.05), Vector2(1.75 - sin(_time * 7.0) * 0.1, 0.05)]
		Pose.EAT:
			return [Vector2(0.98, 0.0), Vector2(0.98, 0.0)]
		Pose.LAUGH:  # Una mano en la barriga y la otra, en la rodilla, a palmadas.
			return [Vector2(0.5, 0.0), Vector2(0.75 + maxf(sin(_time * 14.0), 0.0) * 0.5, 0.2)]
		Pose.SHIVER:
			return [Vector2(0.85, 0.1), Vector2(0.95, -0.1)]
		Pose.HUG:
			return [Vector2(1.7, -0.5), Vector2(1.7, 0.5)]
		Pose.YAWN:  # Se estira, y con la otra se tapa a medias.
			return [Vector2(0.36 + 2.2 * _swell(), 0.16 - 0.6 * _swell()), Vector2(0.36 + 0.75 * _swell(), -0.1)]
	return [Vector2(0.36, 0.16), Vector2(0.36, -0.16)]


## Lo que se doblan los codos en cada pose: (adelante, hacia el otro lado) de [izquierdo, derecho].
func _pose_elbows(which: Pose) -> Array[Vector2]:
	match which:
		Pose.CLING:
			return [Vector2(0.7, 0.35), Vector2(0.7, -0.35)]
		Pose.COVER_EYES:
			return [Vector2(1.66, 0.4), Vector2(1.66, -0.4)]
		Pose.POINT:
			return [Vector2(0.08, 0.0), Vector2.ZERO]
		Pose.TOUCH_CURLS:
			return [Vector2(0.08, 0.0), Vector2(1.35 + sin(_time * 5.0) * 0.12, -0.5)]
		Pose.LOOK_OUT:
			return [Vector2(0.08, 0.0), Vector2(1.55, -0.5)]
		Pose.DOZE:
			return [Vector2(0.95, 0.75), Vector2(0.95, -0.75)]
		Pose.SLEEP:
			return [Vector2(1.5, 0.5), Vector2(1.3, -0.5)]
		Pose.CHEER:
			return [Vector2(0.5, 0.2), Vector2(0.5, -0.2)]
		Pose.SCRATCH:
			return [Vector2(0.08, 0.0), Vector2(1.45 + sin(_time * 19.0) * 0.2, -0.45)]
		Pose.CROSS_ARMS:
			return [Vector2(0.75, 1.25), Vector2(0.75, -1.25)]
		Pose.WAVE:
			return [Vector2(0.08, 0.0), Vector2(0.35, sin(_time * 10.0) * 0.55)]
		Pose.PEEK:
			if _hiding():
				return [Vector2(1.66, 0.4), Vector2(1.66, -0.4)]
			return [Vector2(1.2, -0.2), Vector2(1.2, 0.2)]
		Pose.LOOK_HANDS:
			return [Vector2(1.05, 0.25), Vector2(1.05, -0.25)]
		Pose.GROOM:
			return [Vector2(0.35 + maxf(sin(_time * 7.0), 0.0) * 0.4, 0.15), Vector2(0.35 + maxf(-sin(_time * 7.0), 0.0) * 0.4, -0.15)]
		Pose.EAT:
			return [Vector2(1.72, 0.42), Vector2(1.72, -0.42)]
		Pose.LAUGH:
			return [Vector2(1.0, 0.8), Vector2(0.3, 0.0)]
		Pose.SHIVER:
			return [Vector2(1.3, 1.0), Vector2(1.3, -1.0)]
		Pose.HUG:
			return [Vector2(0.4, 0.7), Vector2(0.4, -0.7)]
		Pose.YAWN:
			return [Vector2(0.1, 0.0), Vector2(1.75 * _swell(), -0.4 * _swell())]
	return [Vector2(0.08, 0.0), Vector2(0.08, 0.0)]


## ¿Está ahora tapándose los ojos (PEEK)? Dos veces, y se queda destapado.
func _hiding() -> bool:
	var since: float = _time - _gesture_from
	return since < 0.95 or (since > 1.8 and since < 2.7)


## El bostezo: crece despacio, aguanta y se va (0 a 1).
func _swell() -> float:
	var since: float = _time - _gesture_from
	return smoothstep(0.1, 0.9, since) * (1.0 - smoothstep(1.7, 2.3, since))


## (inclinación, giro) de la cabeza hacia `look_target` o hacia donde señala.
func _head_aim() -> Vector2:
	var target: Variant = look_target
	if pose == Pose.POINT:
		target = head_position() + point_direction * 3.0
	if target == null:
		return Vector2(0.0, sin(_time * 0.37) * 0.35)  # Curioseando.
	var local: Vector3 = global_basis.inverse() * ((target as Vector3) - head_position())
	var yaw: float = clampf(atan2(-local.x, -local.z), -1.3, 1.3)
	var pitch: float = clampf(atan2(local.y, Vector2(local.x, local.z).length()), -0.6, 0.6)
	return Vector2(pitch, yaw)


static func _basis_facing(direction: Vector3) -> Basis:
	direction.y = 0.0
	if direction.length() < 0.001:
		return Basis.IDENTITY
	return Basis.looking_at(direction.normalized(), Vector3.UP)


# --- Construcción (piezas simples) --------------------------------------------------------------

func _build() -> void:
	var iris := ShaderMaterial.new()
	iris.shader = load("res://scenes/companions/frank_eye.gdshader")
	var glint := StandardMaterial3D.new()
	glint.albedo_color = Color(0.82, 0.82, 0.8)
	glint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_rig = Node3D.new()
	_rig.name = "Rig"
	add_child(_rig)
	_rig.scale = Vector3.ONE * SIZE
	# Cuerpo sentado, en pera: ancas, lomo, pecho y hombros, con la barriga clara. Encima, mechones sueltos.
	var trunk: Array = [
		[Vector3(0.0, 0.062, 0.022), Vector3(0.058, 0.055, 0.054), _tone(FUR_DARK), 0.013], [Vector3(0.0, 0.112, 0.004), Vector3(0.05, 0.058, 0.046), _tone(FUR), 0.014],
		[Vector3(0.0, 0.158, -0.014), Vector3(0.046, 0.04, 0.038), _tone(FUR), 0.013],
		[Vector3(0.0, 0.11, -0.031), Vector3(0.027, 0.062, 0.024), _tone(BELLY), 0.011], [Vector3(0.0, 0.055, -0.018), Vector3(0.03, 0.04, 0.03), _tone(BELLY), 0.009],
		[Vector3(0.0, 0.192, -0.02), Vector3(0.03, 0.026, 0.028), _tone(FUR), 0.011]]
	_part(_rig, FrankFur.melt("body" + _age(), trunk, Vector3(0.0, 0.1, 0.0)))
	_locks(_rig, FrankFur.coat("body_coat" + _age(), trunk, 430, 0.023, Vector3(0.0, -0.8, 0.25)))
	_part(_rig, FrankFur.scarf()).position = Vector3(0.0, 0.192, -0.02)
	(_rig.get_child(-1) as MeshInstance3D).material_override = Surface.painted(StylePalette.STONE.darkened(0.1), Surface.Kind.CLOTH, true)
	# Patas dobladas (sentado): el muslo grande con la rodilla arriba, la espinilla y el pie largo con sus dedos.
	for side: float in [-1.0, 1.0]:
		var hip := Node3D.new()
		hip.position = Vector3(0.05 * side, 0.055, -0.002)
		_rig.add_child(hip)
		var leg: Array = [
			[Vector3(0.014 * side, 0.01, -0.004), Vector3(0.027, 0.046, 0.04), _tone(FUR), 0.013], [Vector3(0.01 * side, -0.02, -0.022), Vector3(0.018, 0.028, 0.02), _tone(FUR), 0.01],
			[Vector3(0.004 * side, -0.044, -0.045), Vector3(0.0125, 0.0085, 0.03), HANDS, 0.0]]
		_part(hip, FrankFur.melt("leg%d" % side + _age(), leg, Vector3(0.01 * side, -0.012, -0.018), 16, 16, 0.01))
		_locks(hip, FrankFur.coat("leg_coat%d" % side + _age(), leg, 130, 0.021, Vector3(0.15 * side, -0.8, 0.1), 0.01))
		_part(hip, _fingers(4, Vector3(0.004 * side, -0.047, -0.074), Vector3(0.0, -0.12, -1.0), 0.0062, 0.0037, 0.021))
		_legs.append(hip)
		if side > 0.0:  # El trozo de cuerda de la red, que aún lleva en el tobillo derecho.
			var twine := TorusMesh.new()
			twine.inner_radius = 0.0165
			twine.outer_radius = 0.0205
			twine.rings = 14
			twine.ring_segments = 6
			for k in 2:
				_part(hip, twine).transform = Transform3D(Basis(Vector3.RIGHT, 0.5 + k * 0.2), Vector3(0.009 * side, -0.027 + k * 0.004, -0.028))
			for k in 2:
				hip.add_child(_ball(Vector3(0.02 + k * 0.006, -0.03 - k * 0.008, -0.046), Vector3(0.0017, 0.013, 0.0017), _material(StylePalette.EARTH.lightened(0.45))))
				(hip.get_child(-1) as Node3D).rotation = Vector3(0.3, 0.0, 0.5 + k * 0.7)
			for piece in hip.get_children():
				if piece is MeshInstance3D and (piece as MeshInstance3D).mesh == twine:
					(piece as MeshInstance3D).material_override = _material(StylePalette.EARTH.lightened(0.45))
	# Brazos largos, con codo: el brazo cuelga hacia -Y desde el hombro, y el antebrazo desde el codo.
	for side: float in [-1.0, 1.0]:
		var shoulder := Node3D.new()
		shoulder.position = Vector3(0.043 * side, 0.166, -0.022)
		_rig.add_child(shoulder)
		var upper: Array = [[Vector3(0.0, -0.014, 0.0), Vector3(0.02, 0.028, 0.02), _tone(FUR), 0.012], [Vector3(0.0, -0.05, 0.0), Vector3(0.0145, 0.036, 0.0145), _tone(FUR), 0.011]]
		_part(shoulder, FrankFur.melt("arm%d" % side + _age(), upper, Vector3(0.0, -0.034, 0.0), 14, 14, 0.008))
		_locks(shoulder, FrankFur.coat("arm_coat" + _age(), upper, 60, 0.019, Vector3(0.0, -0.9, 0.0), 0.008))
		_arms.append(shoulder)
		var elbow := Node3D.new()
		elbow.position = Vector3(0.0, -0.076, 0.0)
		shoulder.add_child(elbow)
		var fore: Array = [[Vector3(0.0, -0.006, 0.0), Vector3(0.0135, 0.018, 0.0135), _tone(FUR), 0.01], [Vector3(0.0, -0.038, 0.0), Vector3(0.0105, 0.03, 0.0105), _tone(FUR_DARK), 0.006],
			[Vector3(0.0, -0.07, -0.001), Vector3(0.0115, 0.013, 0.0075), HANDS, 0.0]]
		_part(elbow, FrankFur.melt("fore" + _age(), fore, Vector3(0.0, -0.032, 0.0), 14, 14, 0.008))
		_locks(elbow, FrankFur.coat("fore_coat" + _age(), fore, 26, 0.013, Vector3(0.0, -0.9, 0.0), 0.008))
		var open_hand := _part(elbow, _fingers(4, Vector3(0.0, -0.08, -0.001), Vector3(0.0, -1.0, -0.2), 0.0054, 0.0033, 0.02))
		if side > 0.0:
			_hand_open = open_hand
			_hand_point = Node3D.new()
			elbow.add_child(_hand_point)
			_part(_hand_point, _fingers(1, Vector3(-0.007, -0.083, -0.001), Vector3(0.0, -1.0, 0.0), 0.0, 0.0036, 0.027))
			_part(_hand_point, _fingers(3, Vector3(0.003, -0.08, -0.007), Vector3(0.0, 0.25, -1.0), 0.0054, 0.0036, 0.013))
			_bite = Node3D.new()
			elbow.add_child(_bite)
			_bite.position = Vector3(-0.012, -0.088, -0.012)
			_bite.add_child(_ball(Vector3.ZERO, Vector3(0.0135, 0.0125, 0.0135), _material(Color(0.62, 0.16, 0.08))))
			_bite.add_child(_ball(Vector3(0.0, 0.007, -0.0045), Vector3(0.0095, 0.0075, 0.0105), _material(Color(0.93, 0.85, 0.62))))  # Lo ya mordido.
		_part(elbow, _fingers(1, Vector3(-0.01 * side, -0.069, -0.003), Vector3(-0.7 * side, -0.7, -0.3), 0.0, 0.0033, 0.012))
		_elbows.append(elbow)
	# Cabeza: cráneo, mofletes peludos y hocico corto; la cara es la de su lámina (tools/gen_frank_face.py).
	_head = Node3D.new()
	_head.name = "Head"
	_head.position = Vector3(0.0, 0.243, -0.026)
	_rig.add_child(_head)
	_part(_head, FrankFur.melt("head" + _age(), [
		[Vector3(0.0, 0.006, 0.008), Vector3(0.055, 0.051, 0.052), _tone(FUR), 0.012],
		[Vector3(0.038, -0.024, -0.014), Vector3(0.02, 0.024, 0.024), _tone(FUR), 0.013], [Vector3(-0.038, -0.024, -0.014), Vector3(0.02, 0.024, 0.024), _tone(FUR), 0.013],
		[Vector3(0.0, 0.022, -0.036), Vector3(0.036, 0.016, 0.016), _tone(FACE), 0.003],
		[Vector3(0.021, 0.0, -0.041), Vector3(0.022, 0.023, 0.018), _tone(FACE), 0.0022], [Vector3(-0.021, 0.0, -0.041), Vector3(0.022, 0.023, 0.018), _tone(FACE), 0.0022],
		[Vector3(0.0, -0.026, -0.05), Vector3(0.0225, 0.0165, 0.021), _tone(FACE), 0.0022], [Vector3(0.0, -0.0115, -0.0585), Vector3(0.0095, 0.0115, 0.0115), _tone(FACE), 0.0],
		[Vector3(0.0, -0.041, -0.038), Vector3(0.022, 0.011, 0.018), _tone(FACE), 0.005]], Vector3(0.0, 0.0, -0.005), 30, 36, 0.009, true))
	var fans := RandomNumberGenerator.new()
	fans.seed = 21
	for side: float in [-1.0, 1.0]:
		_part(_head, FrankFur.melt("ear%d" % side + _age(), [
			[Vector3(0.058 * side, 0.0, 0.004), Vector3(0.007, 0.02, 0.015), FACE.darkened(0.15), 0.003]], Vector3(0.058 * side, 0.0, 0.004), 8, 10))
		# Los abanicos blancos: nacen sobre la oreja, se abren hacia arriba y afuera, y caen.
		var fan: Array = []
		for i in 230:
			var turn: float = fans.randf_range(-0.75, 1.25)  # De colgar casi recto a subir.
			var lean: float = fans.randf_range(-0.55, 0.6)
			fan.append([Vector3(fans.randf() * 0.006 * side, turn * 0.012, lean * 0.016), Vector3(side * cos(turn), sin(turn) + 0.25, lean),
				fans.randf_range(0.042, 0.066), _tone(TUFTS).darkened(fans.randf_range(0.0, 0.14)), fans.randf_range(0.002, 0.0036), 0.55])
		var ear := Node3D.new()
		ear.position = Vector3(0.052 * side, 0.016, 0.004)
		_head.add_child(ear)
		_ears.append(ear)
		_locks(ear, FrankFur.locks("fan%d" % side + _age(), fan))
	# La boca abierta: el hueco, la lengua y los dientecillos de arriba.
	_mouth = Node3D.new()
	_mouth.position = Vector3(0.0, -0.0335, -0.0695)
	_mouth.add_child(_ball(Vector3.ZERO, MOUTH_SIZE, _material(Color(0.13, 0.04, 0.04)), 16))
	_mouth.add_child(_ball(Vector3(0.0, -0.0019, -0.0017), MOUTH_SIZE * Vector3(0.6, 0.45, 0.75), _material(Color(0.62, 0.27, 0.26)), 12))
	for k in 4:
		_mouth.add_child(_ball(Vector3((k - 1.5) * 0.0031, 0.0031, -0.0021), Vector3(0.0015, 0.0011, 0.0011), _material(Color(0.9, 0.86, 0.76)), 8))
	_mouth.visible = false
	_head.add_child(_mouth)
	for side: float in [-1.0, 1.0]:
		var eye := Node3D.new()
		eye.position = Vector3(0.0215 * side, 0.003, -0.0562)
		_head.add_child(eye)
		eye.add_child(_ball(Vector3.ZERO, Vector3(0.0108, 0.0108, 0.0082), iris, 28))
		eye.add_child(_ball(Vector3(0.0032 * side, 0.0042, -0.0078), Vector3(0.0021, 0.0021, 0.0012), glint))
		eye.add_child(_ball(Vector3(-0.0034 * side, -0.0036, -0.0074), Vector3(0.001, 0.001, 0.0007), glint))
		eye.add_child(_ball(Vector3(0.0, 0.0, 0.0018), Vector3(0.0126, 0.0121, 0.0074), _material(Color(0.2, 0.13, 0.12)), 28))  # El borde del párpado.
		_eyes.append(eye)
		var brow := Node3D.new()
		brow.position = Vector3(0.022 * side, 0.0225, -0.0555)
		_head.add_child(brow)
		var hairs: Array = []
		for k in 9:
			hairs.append([Vector3((k - 4) * 0.0024 * side, 0.0008 * (2 - absi(k - 4)), 0.0009 * absi(k - 4)), Vector3(side * (0.35 + k * 0.08), 0.9, -0.35), 0.0085, _tone(FACE).lightened(0.12 if k % 2 == 0 else 0.3), 0.0012, 0.2])
		_part(brow, FrankFur.locks("brow%d" % side + _age(), hairs))
		_brows.append(brow)
	_build_curls()
	# Cola: larga, gorda, peluda y a anillos claros y oscuros; una cadena de articulaciones que nace detrás, abajo.
	var base := Node3D.new()
	base.position = Vector3(0.0, 0.04, 0.066)
	base.rotation.x = -1.0  # Hacia atrás y abajo.
	_rig.add_child(base)
	var parent: Node3D = base
	for i in TAIL_SEGMENTS:
		var joint := Node3D.new()
		if i > 0:
			joint.position = Vector3(0.0, -TAIL_SEGMENT_LENGTH, 0.0)
		parent.add_child(joint)
		var tone: Color = _tone(RING_DARK if i % 2 == 1 else RING_PALE)
		var thick: float = lerpf(0.0115, 0.0085, float(i) / TAIL_SEGMENTS)
		var last: bool = i == TAIL_SEGMENTS - 1
		_part(joint, FrankFur.tube("tail%d" % i + _age(), [Vector3(0, 0.006, 0), Vector3(0, -TAIL_SEGMENT_LENGTH * 0.5, 0), Vector3(0, -TAIL_SEGMENT_LENGTH - (0.0 if last else 0.004), 0)],
			[thick, thick, 0.002 if last else thick * 0.97], [tone, tone, tone], 0.0125))
		_tail.append(joint)
		parent = joint


func _part(parent: Node3D, mesh: Mesh) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	parent.add_child(part)
	return part


## Mechones: sin sombra propia (son finos y ya la da el cuerpo).
func _locks(parent: Node3D, mesh: Mesh) -> void:
	_part(parent, mesh).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Dedos en fila: `count` desde `at`, hacia `way`, separados `gap`.
func _fingers(count: int, at: Vector3, way: Vector3, gap: float, thick: float, long: float) -> ArrayMesh:
	var capsule := CapsuleMesh.new()
	capsule.radius = thick
	capsule.height = long
	capsule.radial_segments = 6
	capsule.rings = 2
	var up: Vector3 = -way.normalized()
	var turn := Basis(Quaternion(Vector3.UP, up))
	var parts: Array = []
	for i in count:
		var x: float = (i - (count - 1) * 0.5) * gap
		parts.append([capsule, Transform3D(turn, at + Vector3(x, 0.0, 0.0) + way.normalized() * long * (0.3 - absf(x) * 14.0)), HANDS, Surface.Kind.SKIN])
	return BlockBatch.merge(parts)


## Rulos: sobre la coronilla, la nuca y los lados, repartidos por igual, y un flequillo que cae sobre la frente; ninguno le
## tapa los ojos.
func _build_curls() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var spots: Array = []
	const TRIES: int = 380
	for i in TRIES:
		var y: float = 1.0 - 2.0 * (i + 0.5) / TRIES
		var angle: float = i * 2.399963 + rng.randf_range(-0.15, 0.15)
		var flat: float = sqrt(1.0 - y * y)
		var dir := Vector3(cos(angle) * flat, y, sin(angle) * flat)
		if y < -0.62 or (dir.z < -0.2 and dir.y < 0.5) or (absf(dir.x) > 0.72 and dir.y < 0.42 and dir.z < 0.4) or (dir.y < -0.1 and dir.z < 0.35):
			continue  # Deja despejadas la cara y las orejas.
		var at := Vector3(dir.x * 0.055, dir.y * 0.052 + 0.006 + 0.016 * maxf(dir.y, 0.0) * float(i % 2), dir.z * 0.053 + 0.008)  # En lo alto, dos pisos.
		var way: Vector3 = (dir + Vector3(rng.randf_range(-0.3, 0.3), 0.3, rng.randf_range(-0.25, 0.3))).normalized()
		spots.append([at, way, rng.randf_range(0.038, 0.052) * (1.0 + 0.35 * maxf(dir.y, 0.0)), _tone(CURLS).darkened(rng.randf_range(0.0, 0.34))])
	for i in 9:  # El flequillo.
		var x: float = (i - 4) * 0.0085 + rng.randf_range(-0.002, 0.002)
		spots.append([Vector3(x, 0.046 - absf(x) * 0.22, -0.036 + absf(x) * 0.3), Vector3(x * 5.0, 0.12, -1.0).normalized(), rng.randf_range(0.032, 0.05), _tone(CURLS).darkened(rng.randf_range(0.0, 0.2))])
	var hair := MeshInstance3D.new()
	hair.name = "Curls"
	hair.mesh = FrankFur.ringlets("curls" + _age(), spots)
	hair.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_head.add_child(hair)


func _ball(at: Vector3, radii: Vector3, material: Material, sides: int = 12) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = sides
	mesh.rings = sides / 2
	mesh.material = material
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.scale = radii
	return part


## De viejo, canoso.
func _tone(color: Color) -> Color:
	return color.lerp(StylePalette.ASH, 0.68).lightened(0.12) if old else color


## Las mallas del viejo se guardan aparte de las del joven.
func _age() -> String:
	return "_old" if old else ""


static func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.95
	return m
