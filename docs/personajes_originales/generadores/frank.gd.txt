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
enum Pose { IDLE, CLING, COVER_EYES, POINT, SAD, TOUCH_CURLS, LOOK_OUT, DOZE, CHEER, SCRATCH }

signal perched

const STORY_MET: StringName = StoryMarks.FRANK_MET
const STORY_FREED: StringName = StoryMarks.FRANK_FREED

const FUR := Color(0.58, 0.37, 0.2)
const FUR_DARK := Color(0.4, 0.24, 0.13)
const CURLS := Color(0.68, 0.38, 0.16)
const FACE := Color(0.93, 0.83, 0.68)
const HANDS := Color(0.22, 0.16, 0.12)
## Sobre el hombro: cuánto hacia el cuello (0 = articulación del brazo, 1 = cuello) y cuánto encima.
const PERCH_TOWARD_NECK: float = 0.3
const PERCH_HEIGHT: float = 0.065
const TAIL_SEGMENTS: int = 12
const TAIL_SEGMENT_LENGTH: float = 0.042
const RUN_SPEED: float = 8.0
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
var _mouth: MeshInstance3D
var _eyes: Array[Node3D] = []
var _brows: Array[Node3D] = []
var _brow: Vector2 = Vector2.ZERO  # (subida, inclinación) actuales; inclinación > 0 = pena
var _lids: float = 1.0  # 1 = ojos abiertos, 0 = cerrados
var _arms: Array[Node3D] = []  # [izquierdo, derecho]
var _legs: Array[Node3D] = []
var _tail: Array[Node3D] = []
var _time: float = 0.0
var _blink_at: float = 2.0
var _blink_end: float = 0.0
var _talk_until: float = 0.0
var _shake_until: float = 0.0
var _flinch_until: float = 0.0
var _arm_angles: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]  # (x, z) actuales, suavizados
var _head_angles: Vector2 = Vector2.ZERO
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
## Segundos mínimos entre dos comentarios de charla (las pruebas lo ponen a 0).
var chat_gap: float = 30.0
var _last_chat: float = -1000.0
var _point_turn: Basis = Basis.IDENTITY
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
	_gesture_until = _time + seconds


## Señala `at` (en el mundo) durante unos segundos: se gira en el hombro, estira el brazo y lo mira.
func point_at(at: Vector3, seconds: float = 1.8) -> void:
	point_direction = (at - head_position()).normalized()
	if mode == Mode.PERCHED and pose != Pose.POINT:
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
				if pose == Pose.POINT:
					# Se gira en el hombro hacia lo que señala.
					_point_turn = _point_turn.slerp(_basis_facing(point_direction), minf(delta * 10.0, 1.0))
					seat.basis = _point_turn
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


func _on_spoken(speaker: StringName, _event: StringName, _id: String) -> void:
	if speaker == &"frank":
		_talk_until = _time + Voice.last_seconds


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
	elif mode == Mode.TRAPPED:
		bob = sin(_time * 7.0) * 0.012  # Forcejea.
	_rig.position.y = bob
	# Sacudida tras caer de la red.
	var shake_left: float = _shake_until - _time
	_rig.rotation.y = sin(_time * 42.0) * 0.6 * clampf(shake_left / 0.7, 0.0, 1.0) if shake_left > 0.0 else 0.0
	# Agacharse del susto.
	var flinch: float = 1.0 if _time < _flinch_until else 0.0
	_rig.rotation.x = lerpf(_rig.rotation.x, -0.35 * flinch, minf(delta * 14.0, 1.0))
	# Brazos según la pose.
	var targets: Array[Vector2] = _pose_arms(pose if flinch == 0.0 else Pose.CLING)
	for i in 2:
		_arm_angles[i] = _arm_angles[i].lerp(targets[i], minf(delta * 10.0, 1.0))
		var swing: float = sin(_time * 16.0 + i * PI) * 0.6 if running else 0.0
		_arms[i].rotation = Vector3(_arm_angles[i].x + swing, 0.0, _arm_angles[i].y)
	for i in 2:
		_legs[i].rotation.x = 1.3 + (sin(_time * 16.0 + i * PI) * 0.7 if running else 0.0)
	# Cabeza: mira al objetivo; al hablar, cabecea deprisa; triste, cabizbajo.
	var aim: Vector2 = _head_aim()
	if pose == Pose.SAD:
		aim = Vector2(-0.45, aim.y * 0.3)
	elif pose == Pose.DOZE:  # Da cabezadas.
		aim = Vector2(-0.4 - 0.12 * maxf(sin(_time * 1.3), 0.0), 0.15)
	elif pose == Pose.LOOK_OUT:  # Otea de lado a lado.
		aim = Vector2(0.1, sin(_time * 1.6) * 0.7)
	if talking:
		aim += Vector2(sin(_time * 28.0) * 0.08, sin(_time * 13.0) * 0.06)
	_head_angles = _head_angles.lerp(aim, minf(delta * 9.0, 1.0))
	_head.rotation = Vector3(_head_angles.x, _head_angles.y, sin(_time * 1.1) * 0.06 if pose not in [Pose.TOUCH_CURLS, Pose.SCRATCH] else 0.25)
	_mouth.scale.y = MOUTH_SIZE.y * ((0.6 + absf(sin(_time * 30.0)) * 2.2) if talking else 0.4)
	# Parpadeo.
	if _time >= _blink_at:
		_blink_end = _time + 0.12
		_blink_at = _time + randf_range(2.5, 5.0)
	var face: Vector3 = _expression(pose if flinch == 0.0 else Pose.CLING)
	_brow = _brow.lerp(Vector2(face.x, face.y), minf(delta * 10.0, 1.0))
	_lids = lerpf(_lids, face.z, minf(delta * 8.0, 1.0))
	for eye in _eyes:
		eye.scale.y = maxf(0.15, 0.0 if _time < _blink_end else _lids)
		(eye.get_child(1) as Node3D).visible = eye.scale.y > 0.3  # Cerrado, sin brillo.
	for i in 2:
		_brows[i].position.y = 0.026 + 0.008 * _brow.x + (absf(sin(_time * 9.0)) * 0.002 if talking else 0.0)
		_brows[i].rotation.z = (-1.0 if i == 0 else 1.0) * -_brow.y
	# Cola: cuelga hacia atrás, se mece y la punta se enrosca (triste: se la abraza).
	for i in _tail.size():
		var k: float = float(i) / float(_tail.size())
		var sway: float = sin(_time * 1.8 - i * 0.45) * (0.08 + 0.1 * k)
		var curl: float = -0.32 if i >= _tail.size() - 4 else 0.05
		if pose == Pose.SAD:
			curl = -0.25
		if running:
			sway = sin(_time * 16.0 - i * 0.6) * 0.15
			curl = 0.1
		_tail[i].rotation = Vector3(curl, 0.0, sway)


## La cara de cada pose: (cejas arriba, pena, ojos abiertos).
func _expression(which: Pose) -> Vector3:
	match which:
		Pose.CLING, Pose.COVER_EYES:
			return Vector3(1.0, 0.5, 1.1)
		Pose.POINT:
			return Vector3(0.9, -0.15, 1.1)
		Pose.SAD:
			return Vector3(0.2, 0.6, 0.65)
		Pose.TOUCH_CURLS:
			return Vector3(0.6, 0.15, 0.9)
		Pose.LOOK_OUT:
			return Vector3(0.7, -0.1, 0.8)
		Pose.DOZE:
			return Vector3(-0.2, 0.2, 0.0)
		Pose.CHEER:
			return Vector3(1.0, 0.0, 1.05)
		Pose.SCRATCH:
			return Vector3(0.5, -0.2, 0.85)
	return Vector3(0.0, 0.0, 1.0)


## Ángulos (x adelante/arriba, z hacia dentro/fuera) de los brazos [izquierdo, derecho] para cada pose.
func _pose_arms(which: Pose) -> Array[Vector2]:
	match which:
		Pose.CLING:
			return [Vector2(2.7, -0.45), Vector2(2.7, 0.45)]
		Pose.COVER_EYES:
			return [Vector2(2.2, 0.38), Vector2(2.2, -0.38)]
		Pose.POINT:
			# Brazo derecho estirado hacia el objetivo (más arriba si está alto: un arquero en un muro).
			var flat: float = Vector2(point_direction.x, point_direction.z).length()
			var lift: float = clampf(atan2(point_direction.y, maxf(flat, 0.001)), -0.5, 0.9)
			return [Vector2(0.3, -0.1), Vector2(1.55 + lift, 0.0)]
		Pose.SAD:
			return [Vector2(0.9, 0.7), Vector2(0.9, -0.7)]
		Pose.TOUCH_CURLS:
			return [Vector2(0.35, -0.15), Vector2(2.9, -0.35)]
		Pose.LOOK_OUT:  # La mano de visera.
			return [Vector2(0.4, -0.15), Vector2(2.55, -0.22)]
		Pose.DOZE:  # Las manos en la barriga.
			return [Vector2(0.75, 0.45), Vector2(0.75, -0.45)]
		Pose.CHEER:  # Los dos puños arriba, a botes.
			var pump: float = sin(_time * 11.0) * 0.35
			return [Vector2(2.6 + pump, -0.3), Vector2(2.6 + pump, 0.3)]
		Pose.SCRATCH:  # Se rasca detrás de la oreja.
			return [Vector2(0.4, -0.15), Vector2(2.75 + sin(_time * 19.0) * 0.16, 0.12)]
	return [Vector2(0.4, -0.15), Vector2(0.4, 0.15)]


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
	var hands: StandardMaterial3D = _material(HANDS)
	var pupil: StandardMaterial3D = _material(Color(0.03, 0.02, 0.02))
	pupil.roughness = 0.12
	pupil.metallic_specular = 0.9
	var iris: StandardMaterial3D = _material(Color(0.42, 0.22, 0.07))
	iris.roughness = 0.2
	var glint := StandardMaterial3D.new()
	glint.albedo_color = Color.WHITE
	glint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_rig = Node3D.new()
	_rig.name = "Rig"
	add_child(_rig)
	# Cuerpo sentado: cadera, barriga clara, pecho, lomo y hombros, todo fundido.
	_part(_rig, FrankFur.melt("body" + _age(), [
		[Vector3(0.0, 0.055, 0.015), Vector3(0.062, 0.05, 0.06), _tone(FUR), 0.013], [Vector3(0.0, 0.115, 0.008), Vector3(0.045, 0.065, 0.044), _tone(FUR), 0.014],
		[Vector3(0.0, 0.1, 0.034), Vector3(0.042, 0.075, 0.034), _tone(FUR_DARK), 0.015], [Vector3(0.0, 0.088, -0.028), Vector3(0.036, 0.05, 0.03), FACE, 0.009],
		[Vector3(0.036, 0.158, -0.004), Vector3(0.026, 0.022, 0.024), _tone(FUR), 0.013], [Vector3(-0.036, 0.158, -0.004), Vector3(0.026, 0.022, 0.024), _tone(FUR), 0.013],
		[Vector3(0.0, 0.178, -0.006), Vector3(0.032, 0.026, 0.03), _tone(FUR), 0.015]], Vector3(0.0, 0.1, 0.0)))
	# Patas dobladas (sentado): muslo, pantorrilla y pie largo con sus dedos.
	for side: float in [-1.0, 1.0]:
		var hip := Node3D.new()
		hip.position = Vector3(0.04 * side, 0.05, -0.01)
		_rig.add_child(hip)
		_part(hip, FrankFur.melt("leg%d" % side + _age(), [
			[Vector3(0.004 * side, -0.018, 0.004), Vector3(0.026, 0.04, 0.028), _tone(FUR), 0.011], [Vector3(0.003 * side, -0.05, 0.0), Vector3(0.015, 0.026, 0.016), _tone(FUR), 0.007],
			[Vector3(0.0, -0.074, -0.01), Vector3(0.0125, 0.0085, 0.024), HANDS, 0.0]], Vector3(0.003 * side, -0.035, 0.0), 14, 14, 0.008))
		_part(hip, _fingers(4, Vector3(0.0, -0.077, -0.03), Vector3(0.0, -0.1, -1.0), 0.0056, 0.0036, 0.017))
		_legs.append(hip)
	# Brazos: pivote en el hombro, el brazo cuelga hacia -Y.
	for side: float in [-1.0, 1.0]:
		var shoulder := Node3D.new()
		shoulder.position = Vector3(0.05 * side, 0.16, -0.01)
		_rig.add_child(shoulder)
		_part(shoulder, FrankFur.melt("arm%d" % side + _age(), [
			[Vector3(0.0, -0.018, 0.0), Vector3(0.017, 0.03, 0.017), _tone(FUR), 0.012], [Vector3(0.002 * side, -0.056, 0.002), Vector3(0.0125, 0.033, 0.013), _tone(FUR), 0.01],
			[Vector3(0.0, -0.094, 0.0), Vector3(0.0105, 0.012, 0.0075), HANDS, 0.0]], Vector3(0.0, -0.05, 0.0), 14, 14, 0.008))
		_part(shoulder, _fingers(4, Vector3(0.0, -0.103, 0.0), Vector3(0.0, -1.0, -0.12), 0.0048, 0.0031, 0.016))
		_part(shoulder, _fingers(1, Vector3(-0.009 * side, -0.093, -0.003), Vector3(-0.7 * side, -0.7, -0.3), 0.0, 0.0031, 0.011))
		_arms.append(shoulder)
	# Cabeza: cráneo, mofletes peludos, antifaz claro, hocico corto y mechones claros en las orejas, como los titíes.
	_head = Node3D.new()
	_head.name = "Head"
	_head.position = Vector3(0.0, 0.215, -0.005)
	_rig.add_child(_head)
	_part(_head, FrankFur.melt("head" + _age(), [
		[Vector3(0.0, 0.006, 0.008), Vector3(0.055, 0.051, 0.052), _tone(FUR), 0.013],
		[Vector3(0.04, -0.022, -0.012), Vector3(0.02, 0.024, 0.024), _tone(FUR), 0.016], [Vector3(-0.04, -0.022, -0.012), Vector3(0.02, 0.024, 0.024), _tone(FUR), 0.016],
		[Vector3(0.0, 0.03, -0.034), Vector3(0.036, 0.013, 0.017), _tone(FUR_DARK), 0.008],
		[Vector3(0.021, 0.0, -0.041), Vector3(0.022, 0.023, 0.018), FACE, 0.0025], [Vector3(-0.021, 0.0, -0.041), Vector3(0.022, 0.023, 0.018), FACE, 0.0025],
		[Vector3(0.0, -0.024, -0.052), Vector3(0.0215, 0.0155, 0.021), FACE, 0.0], [Vector3(0.0, -0.008, -0.058), Vector3(0.0085, 0.013, 0.011), FACE.darkened(0.08), 0.0],
		[Vector3(0.0, -0.038, -0.038), Vector3(0.022, 0.01, 0.018), FACE, 0.005]], Vector3(0.0, 0.0, -0.005), 26, 32, 0.009))
	for side: float in [-1.0, 1.0]:
		_part(_head, FrankFur.melt("ear%d" % side + _age(), [
			[Vector3(0.058 * side, 0.006, 0.006), Vector3(0.007, 0.02, 0.015), FACE.darkened(0.3), 0.003]], Vector3(0.058 * side, 0.006, 0.006), 8, 10))
		_part(_head, FrankFur.melt("tuft%d" % side + _age(), [
			[Vector3(0.062 * side, 0.014, 0.014), Vector3(0.008, 0.016, 0.012), FACE, 0.024]], Vector3(0.062 * side, 0.014, 0.014), 8, 10))
		_head.add_child(_ball(Vector3(0.0042 * side, -0.0165, -0.0715), Vector3(0.0024, 0.0018, 0.0016), hands))  # Narinas.
	_head.add_child(_ball(Vector3(0.0, -0.0125, -0.0682), Vector3(0.0072, 0.0045, 0.0042), _material(Color(0.5, 0.33, 0.27))))
	_mouth = _ball(Vector3(0.0, -0.0315, -0.0695), MOUTH_SIZE, hands)
	_head.add_child(_mouth)
	for side: float in [-1.0, 1.0]:
		var eye := Node3D.new()
		eye.position = Vector3(0.0215 * side, 0.003, -0.0535)
		_head.add_child(eye)
		eye.add_child(_ball(Vector3.ZERO, Vector3(0.0135, 0.0142, 0.0085), iris))
		eye.add_child(_ball(Vector3(0.004 * side, 0.0052, -0.0085), Vector3(0.0034, 0.0034, 0.002), glint))
		eye.add_child(_ball(Vector3(0.0, 0.0, -0.0028), Vector3(0.0088, 0.0098, 0.0067), pupil))
		eye.add_child(_ball(Vector3(0.0, 0.0, 0.0022), Vector3(0.0162, 0.0166, 0.0072), hands))  # El borde del párpado.
		_eyes.append(eye)
		var brow := Node3D.new()
		brow.position = Vector3(0.022 * side, 0.026, -0.0545)
		_head.add_child(brow)
		for k in 3:  # Tres mechones, no un palote.
			brow.add_child(_ball(Vector3((k - 1) * 0.0072 * side, 0.0012 * (1 - absi(k - 1)), 0.0016 * absi(k - 1)), Vector3(0.0058, 0.0036 - 0.0006 * k, 0.0044), _material(_tone(FUR_DARK))))
		_brows.append(brow)
	_build_curls()
	# Cola: larga, peluda y a anillos (como la de los titíes); una cadena de articulaciones que nace detrás, abajo.
	var base := Node3D.new()
	base.position = Vector3(0.0, 0.04, 0.06)
	base.rotation.x = -1.0  # Hacia atrás y abajo.
	_rig.add_child(base)
	var parent: Node3D = base
	for i in TAIL_SEGMENTS:
		var joint := Node3D.new()
		if i > 0:
			joint.position = Vector3(0.0, -TAIL_SEGMENT_LENGTH, 0.0)
		parent.add_child(joint)
		var dark: bool = i % 2 == 1 or i == TAIL_SEGMENTS - 1
		var tone: Color = _tone(FUR_DARK) if dark else _tone(FUR).lightened(0.12)
		var thick: float = lerpf(0.0085, 0.0055, float(i) / TAIL_SEGMENTS)
		var last: bool = i == TAIL_SEGMENTS - 1
		_part(joint, FrankFur.tube("tail%d" % i + _age(), [Vector3(0, 0.006, 0), Vector3(0, -TAIL_SEGMENT_LENGTH * 0.5, 0), Vector3(0, -TAIL_SEGMENT_LENGTH - (0.0 if last else 0.004), 0)],
			[thick, thick, 0.001 if last else thick * 0.97], [tone, tone, tone], 0.011))
		_tail.append(joint)
		parent = joint


func _part(parent: Node3D, mesh: Mesh) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	parent.add_child(part)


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


## Rulos: tirabuzones sobre la coronilla, la nuca y los lados, repartidos por igual; ninguno tapa la cara.
func _build_curls() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var spots: Array = []
	const TRIES: int = 190
	for i in TRIES:
		var y: float = 1.0 - 2.0 * (i + 0.5) / TRIES
		var angle: float = i * 2.399963 + rng.randf_range(-0.15, 0.15)
		var flat: float = sqrt(1.0 - y * y)
		var dir := Vector3(cos(angle) * flat, y, sin(angle) * flat)
		if y < -0.12 or (dir.z < -0.25 and dir.y < 0.6) or (absf(dir.x) > 0.8 and dir.y < 0.4 and dir.z < 0.45):
			continue  # Deja despejadas la cara y las orejas.
		var at := Vector3(dir.x * 0.055, dir.y * 0.052 + 0.006, dir.z * 0.053 + 0.008)
		var way: Vector3 = (dir + Vector3(rng.randf_range(-0.35, 0.35), 0.25, rng.randf_range(-0.25, 0.35))).normalized()
		spots.append([at, way, rng.randf_range(0.036, 0.05), _tone(CURLS).darkened(rng.randf_range(0.05, 0.4))])
	var hair := MeshInstance3D.new()
	hair.name = "Curls"
	hair.mesh = FrankFur.ringlets(spots)
	hair.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_head.add_child(hair)


func _ball(at: Vector3, radii: Vector3, material: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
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
