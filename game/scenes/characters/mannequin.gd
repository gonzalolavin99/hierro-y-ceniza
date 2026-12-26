class_name Mannequin
extends Node3D
## Cuerpo animado (el esqueleto de Mixamo con la malla de BodyMesh) con espada en la mano. Lo usan el jugador y los enemigos.
## Arma el árbol de animación por código:
##
##   locomoción (BlendSpace2D) ─┐
##                              ├─ guardia (solo torso y brazos) ─┐
##   guardia (block_hold) ──────┘                                 ├─ acción ─► salida
##   acción A / acción B (se cruzan entre sí para encadenar golpes) ┘
##
## Así las transiciones son mezclas suaves y no cortes bruscos.

const LIBRARY_PATH: String = "res://assets/animations/mixamo_library.res"

## Huesos que mueve la guardia (de la cintura para arriba).
const UPPER_BODY: Array[String] = [
	"Spine", "Spine1", "Spine2", "Neck", "Head",
	"LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand",
	"RightShoulder", "RightArm", "RightForeArm", "RightHand",
]

enum Weapon { SWORD, SPEAR, BOW, NONE, CROSSBOW, MAUL }

## Arma que lleva: espada (por defecto), lanza (lancero), arco o ballesta en la mano izquierda, o nada
## (personajes de las escenas).
@export var weapon: Weapon = Weapon.SWORD
## Postura propia (BodyActing.manner) desde el principio: &"heavy" para los que pelean con el peso. Vacío = la guardia.
@export var stance: StringName = &""
## Cinta azul de Lira atada a la muñeca izquierda (Kael).
@export var ribbon: bool = false
## Lo que lleva encima para reconocerlo por la silueta (Outfit.KINDS). Vacío = nada.
@export var outfit: StringName = &""
## Pose de la parte de arriba "en guardia" (el arquero tiene el arco listo en vez de la espada).
@export var guard_anim: StringName = &"block_hold"
@export var body_color: Color = Color(0.55, 0.15, 0.12)
## Qué tan rápido entran/salen las mezclas (por segundo).
@export var block_blend_speed: float = 12.0
@export var ground_alignment_speed: float = 12.0

@onready var _bot: Node3D = $YBot
@onready var _skeleton: Skeleton3D = $YBot/Skeleton3D
@onready var _foot_grounding: FootGroundingModifier = $YBot/Skeleton3D/FootGrounding
@onready var _glint: Node3D = $YBot/Skeleton3D/RightHand/Sword/Glint
@onready var _sword: Node3D = $YBot/Skeleton3D/RightHand/Sword

## Respiración, mirada e inercia (BodyLife).
var life: BodyLife
## Posturas por código: de pie, conversación, golpes de Bram (BodyActing).
var _unarmed: bool = false
var acting: BodyActing
var _face: MeshInstance3D
var _scabbard: Node3D
var _age: float = 0.0
var _tree: AnimationTree
## Orientación base del modelo de Mixamo (girado 180°), guardada al iniciar.
var _bot_facing: Basis
## Lo alto que es (BodyMesh.TALL).
var _tall: float = 1.0
var _loco_pos: Vector2 = Vector2.ZERO
var _loco_target: Vector2 = Vector2.ZERO
var _block: float = 0.0
var _block_target: float = 0.0
var _crouch: float = 0.0
var _crouch_target: float = 0.0
var _crouch_pos: Vector2 = Vector2.ZERO
var _crouch_pos_target: Vector2 = Vector2.ZERO
var _action: float = 0.0
var _action_target: float = 0.0
var _action_fade: float = 0.1
var _mix: float = 0.0  # 0 = slot A, 1 = slot B
var _mix_target: float = 0.0
var _slot_b: bool = false
var _action_name: StringName = &""
## Ritmo del ataque en curso (ver play_shaped).
var _shape_active: bool = false
var _shape_elapsed: float = 0.0
var _shape_seconds: float = 0.0
var _shape_base: float = 1.0
var _trail: SwordTrail
## Posición (en segundos de la animación) de la acción en curso.
var _action_time: float = 0.0
var _action_speed: float = 1.0
var _flinch_tween: Tween
var _danger_material: StandardMaterial3D
var _danger_mark: Label3D
var _danger_tween: Tween
## Desplazamiento acumulado de las animaciones (en el mundo) pendiente de aplicar.
var _root_motion: Vector3 = Vector3.ZERO
## Lo que le falta al cuerpo por girar (rad) y lo que tarda un giro de golpe en verse completo.
var _turn_left: float = 0.0
var _turn_speed: float = 0.0
const TURN_SECONDS: float = 0.1
## Quien no pelea y está lejos (m), o a la espalda de la cámara, se mueve a menos pasos por segundo: no se nota y cuesta
## la tercera parte. Peleando, nunca.
const FAR: float = 16.0
const FAR_STEP: float = 1.0 / 20.0
var _far: bool = false
var _far_wait: float = 0.0
## Inclinación por un golpe (eje × ángulo, en el mundo) y tambaleo de la postura rota.
var _lean: Vector3 = Vector3.ZERO
var _wobble_left: float = 0.0
var _wobble_total: float = 1.0
var _has_offset: bool = false


## Estocada con lanza en curso: 0 = la animación manda; 1 = lanza apuntada y estirada hacia `_thrust_dir`.
var _thrust: float = 0.0
var _thrust_dir: Vector3 = Vector3.FORWARD
var _sword_rest: Transform3D
var _hand_bone: int = -1


func _ready() -> void:
	_sword_rest = _sword.transform
	_hand_bone = _skeleton.find_bone(Bones.name(&"RightHand"))
	_skeleton.skeleton_updated.connect(_apply_spear_thrust)
	_bot_facing = _bot.basis
	_tall = BodyMesh.TALL.get(outfit, 1.0)
	_bot.basis = _bot.basis.scaled_local(Vector3.ONE * _tall)
	_paint()
	acting = BodyActing.new()
	acting.name = "Acting"
	_skeleton.add_child(acting)
	_skeleton.move_child(acting, 0)  # Antes que el apoyo de pies.
	acting.face = _face
	acting.bearing = BodyActing.BEARINGS.get(outfit, {"weight": 0.6 if get_index() % 2 == 0 else -0.6})
	acting.relax_hands(1.0 if weapon == Weapon.NONE else 0.0)
	life = BodyLife.new()
	life.name = "Life"
	_skeleton.add_child(life)
	_glint.visible = false
	_build_danger_flash()
	_setup_weapon()
	_trail = SwordTrail.new()
	_trail.base_node = $YBot/Skeleton3D/RightHand/Sword/Guard
	_trail.tip_node = _glint
	add_child(_trail)
	var player := _bot.get_node("AnimationPlayer") as AnimationPlayer
	if not ResourceLoader.exists(LIBRARY_PATH):
		push_warning("Falta %s: ejecuta tests/build_anim_library.gd" % LIBRARY_PATH)
		return
	player.add_animation_library(&"m", load(LIBRARY_PATH))
	_build_tree()


func _process(delta: float) -> void:
	_age += delta
	_rest_far(delta)
	_wobble_left = maxf(_wobble_left - delta, 0.0)
	_apply_offsets()
	if _tree == null:
		return
	_loco_pos = _loco_pos.lerp(_loco_target, 1.0 - exp(-10.0 * delta))
	_block = move_toward(_block, _block_target, block_blend_speed * delta)
	_crouch = move_toward(_crouch, _crouch_target, delta / CROUCH_FADE)
	_crouch_pos = _crouch_pos.lerp(_crouch_pos_target, 1.0 - exp(-10.0 * delta))
	_tree.set("parameters/crouch_loco/blend_position", _crouch_pos)
	_tree.set("parameters/crouch_blend/blend_amount", smoothstep(0.0, 1.0, _crouch))
	_action = move_toward(_action, _action_target, delta / maxf(_action_fade, 0.01))
	_mix = move_toward(_mix, _mix_target, delta / maxf(_action_fade, 0.01))
	_tree.set("parameters/loco/blend_position", _loco_pos)
	_tree.set("parameters/block_blend/blend_amount", _block)
	# Curva en S: las mezclas arrancan y terminan despacio (sin tirones al empezar o acabar).
	_tree.set("parameters/act_mix/blend_amount", smoothstep(0.0, 1.0, _mix))
	_tree.set("parameters/act_blend/blend_amount", smoothstep(0.0, 1.0, _action))
	_update_shape(delta)
	_action_time += _action_speed * delta
	life.action = _action
	acting.action = _action if _action_target > 0.0 else _action * 0.5
	acting.moving = _loco_target.length()


func _rest_far(delta: float) -> void:
	var far: bool = acting.manner != &"" and _age > 1.0 and _is_far()
	if far != _far:
		_far = far
		_far_wait = randf() * FAR_STEP  # Que no caigan todos en el mismo fotograma.
		_skeleton.modifier_callback_mode_process = Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_MANUAL if far else Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_IDLE
		if _tree:
			_tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL if far else AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
	if not far:
		return
	_far_wait += delta
	if _far_wait >= FAR_STEP:
		if _tree:
			_tree.advance(_far_wait)
		_skeleton.advance(_far_wait)
		_far_wait = 0.0


func _is_far() -> bool:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return false
	var seen: Vector3 = global_position - camera.global_position
	var zoom: float = tan(deg_to_rad(camera.fov) * 0.5) / 0.767  # Con teleobjetivo se ve más de cerca.
	return seen.length() * zoom > FAR or seen.dot(camera.global_basis.z) > 3.0


# --- API -------------------------------------------------------------------------

## Velocidad real de pisada de cada animación de locomoción (tests/measure_locomotion.gd).
const WALK_SPEEDS: Dictionary = {"fwd": 0.99, "back": 0.90, "left": 1.00, "right": 1.11}
## Correr: medido en el juego con tests/anim_audit.gd (paso del pie apoyado ≈ 100 % del avance).
const RUN_SPEEDS: Dictionary = {"fwd": 4.9, "back": 2.5, "left": 2.35, "right": 3.5}
## Cuánto se puede acelerar caminar y frenar correr antes de mezclar los dos pasos.
const GAIT_STRETCH_UP: float = 1.5
const GAIT_STRETCH_DOWN: float = 0.6
## Distancia al centro del espacio de mezcla a la que están las animaciones de caminar.
const WALK_BLEND: float = 0.25
## Lanza: dónde queda el centro del asta respecto a la mano (se sujeta por un tercio).
const SPEAR_SHAFT_CENTER: float = 0.35
## Estocada con lanza: cuánto se estira la lanza hacia delante (m) en el momento del golpe. Las animaciones
## son de espada, así que la lanza se apunta y se empuja a mano (set_spear_thrust).
const SPEAR_THRUST_REACH: float = 0.45
## Colocación del arco en la mano izquierda (ajustada mirando capturas del arquero apuntando).
## Medido con tests/bow_probe.gd: apuntando, el "arriba" del mundo es -X de la mano y "adelante" es +Y.
## El arco queda vertical, con la cuerda hacia el arquero.
const BOW_GRIP: Transform3D = Transform3D(
	Basis(Vector3(-0.236, 0.268, 0.934), Vector3(-0.950, 0.140, -0.280), Vector3(-0.206, -0.953, 0.222)),
	Vector3(0.0, 0.08, 0.03))
## Mezcla mínima al empezar una acción: más corta, el cuerpo "salta" de una pose a otra.
const MIN_ACTION_FADE: float = 0.08
## Caminar agachado: velocidad de pisada de cada dirección. Provisional (son las de caminar de pie
## mientras no estén las animaciones de Mixamo de caminar agachado; medir con measure_locomotion).
const CROUCH_SPEEDS: Dictionary = {"fwd": 0.99, "back": 0.90, "left": 1.00, "right": 1.11}
## Segundos que tarda en agacharse o levantarse.
const CROUCH_FADE: float = 0.3


## Locomoción. `local_velocity`: x = lateral (+ derecha), y = adelante; 1 = posición de las animaciones
## de correr en el espacio de mezcla. `time_scale` acelera las piernas.
func set_locomotion(local_velocity: Vector2, time_scale: float = 1.0) -> void:
	_loco_target = local_velocity.limit_length(1.0)
	if _tree:
		_tree.set("parameters/loco_speed/scale", time_scale)


func set_blocking(enabled: bool) -> void:
	_block_target = 1.0 if enabled else 0.0


## Agachado (sigilo): cambia la locomoción a la de caminar agachado.
## Estocada con lanza: `amount` 0–1 (apuntar y estirar) hacia `direction` (en el mundo).
func set_spear_thrust(amount: float, direction: Vector3) -> void:
	_thrust = clampf(amount, 0.0, 1.0)
	if direction.length_squared() > 0.0001:
		_thrust_dir = direction.normalized()


## Punta del arma en el mundo (pruebas y estela).
func weapon_tip() -> Vector3:
	return _glint.global_position


## Fuera de la pelea: de pie con naturalidad (`manner`, ver BodyActing) y la espada envainada en la cadera. Vacío: vuelve
## a la guardia, con la espada en la mano.
func at_ease(manner: StringName) -> void:
	acting.manner = manner
	sheathe(manner != &"")
	if manner != &"":
		set_blocking(false)
	if weapon == Weapon.SPEAR:  # La lanza, de pie.
		set_spear_thrust(0.5 if manner != &"" else 0.0, Vector3(0.06, 1.0, 0.0))


## Guarda la espada en la cadera izquierda (con su vaina) o la vuelve a la mano. Las lanzas y los arcos no se guardan; la
## maza, al hablar, se deja a un lado.
func sheathe(away: bool) -> void:
	if weapon == Weapon.SWORD and is_sheathed() != away and _age > 1.0 and is_inside_tree():  # Al cargar el nivel, no.
		Sfx.play(&"sheathe" if away else &"draw", global_position + Vector3.UP)
	if weapon == Weapon.MAUL:
		_sword.visible = not away or acting.manner == &"heavy"
		acting.relax_hands(0.0 if _sword.visible else 1.0)
	if weapon != Weapon.SWORD:
		return
	if _scabbard == null and away:
		_build_scabbard()
	if _scabbard:
		_scabbard.visible = away
	_sword.visible = not away
	if _unarmed:
		unarm()
	acting.relax_hands(1.0 if away else 0.0)


## Sin espada ni vaina (en una escena, antes de que se la den), hasta que `unarm(false)` se la da envainada.
func unarm(on: bool = true) -> void:
	_unarmed = on
	if not on:
		sheathe(true)
		return
	_sword.visible = false
	if _scabbard:
		_scabbard.visible = false
	acting.relax_hands(1.0)


func is_sheathed() -> bool:
	return _scabbard != null and _scabbard.visible


func _build_scabbard() -> void:
	_scabbard = Node3D.new()
	_scabbard.name = "Scabbard"
	bone_attachment(Bones.name(&"Hips")).add_child(_scabbard)
	# Colgada del cinto: la empuñadura delante y arriba, la punta atrás y abajo.
	_scabbard.position = Vector3(0.185, 0.07, 0.07)
	var down := Vector3(0.1, -0.72, -0.68).normalized()
	var side: Vector3 = down.cross(Vector3.RIGHT).normalized()
	_scabbard.basis = Basis(side.cross(down).normalized(), -down, side).orthonormalized()
	# Las medidas son en los ejes del cuerpo, no en los del hueso.
	var hips: Basis = _skeleton.get_bone_global_rest(_skeleton.find_bone(Bones.name(&"Hips"))).basis.orthonormalized()
	_scabbard.transform = Transform3D(hips.inverse(), Vector3.ZERO) * _scabbard.transform
	for part: String in ["Handle", "Guard"]:
		var copy := (_sword.get_node(part) as MeshInstance3D).duplicate() as MeshInstance3D
		_scabbard.add_child(copy)
		copy.transform = Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0.0, 0.16 - (_sword.get_node(part) as Node3D).position.y, 0.0))
	var sheath := MeshInstance3D.new()
	var tube := CylinderMesh.new()
	tube.top_radius = 0.03
	tube.bottom_radius = 0.017
	tube.height = 0.86
	tube.radial_segments = 8
	tube.rings = 1
	sheath.mesh = BlockBatch.merge([[tube, Transform3D(Basis.from_scale(Vector3(0.6, 1.0, 1.0)), Vector3(0.0, -0.45, 0.0)), StylePalette.LEATHER.darkened(0.25)]])
	_scabbard.add_child(sheath)


func set_crouching(enabled: bool) -> void:
	_crouch_target = 1.0 if enabled else 0.0


func is_crouching() -> bool:
	return _crouch_target > 0.5


## Reproduce una animación de acción (ataque, golpe recibido, salto…) sobre la locomoción.
## Empieza en `from` y avanza a `speed`. Si había otra acción, se mezclan durante `fade`.
func play_action(anim: StringName, from: float = 0.0, speed: float = 1.0, fade: float = 0.08) -> void:
	if _tree == null:
		return
	_shape_active = false
	_slot_b = not _slot_b if _action > 0.01 else false
	var slot: String = "b" if _slot_b else "a"
	(_tree.tree_root.get_node("anim_" + slot) as AnimationNodeAnimation).animation = &"m/" + anim
	_tree.set("parameters/seek_%s/seek_request" % slot, from)
	_tree.set("parameters/scale_%s/scale" % slot, speed)
	_action_time = from
	_action_speed = speed
	_mix_target = 1.0 if _slot_b else 0.0
	if _action < 0.01:
		_mix = _mix_target
	_action_target = 1.0
	_action_fade = maxf(fade, MIN_ACTION_FADE)
	_action_name = anim


## Igual que play_action, pero ajusta la velocidad para que el instante `impact` de la animación
## coincida con `seconds` desde ahora (sincroniza el golpe visual con el daño).
func play_timed(anim: StringName, from: float, impact: float, seconds: float, fade: float = 0.06) -> void:
	play_action(anim, from, clampf((impact - from) / maxf(seconds, 0.01), 0.4, 3.0), fade)


## Como play_timed pero con ritmo de esgrima: la preparación arranca lenta y acelera hasta un
## impacto seco (llega exactamente en `seconds`); después, un instante de "peso" antes de recuperar.
## La velocidad sigue v(u) = base·(0,35 + 1,3·u), cuya integral en [0,1] es 1: el impacto no se mueve.
func play_shaped(anim: StringName, from: float, impact: float, seconds: float, fade: float = 0.05) -> void:
	_shape_base = clampf((impact - from) / maxf(seconds, 0.01), 0.3, 3.0)
	play_action(anim, from, _shape_base * 0.35, fade)
	_shape_active = true
	_shape_elapsed = 0.0
	_shape_seconds = seconds


func _update_shape(delta: float) -> void:
	if not _shape_active:
		return
	_shape_elapsed += delta
	var u: float = _shape_elapsed / _shape_seconds
	var speed: float
	if u < 1.0:
		speed = _shape_base * (0.35 + 1.3 * u)
	else:
		# Tras el impacto: el filo "pesa" y frena, luego vuelve a velocidad normal.
		var after: float = _shape_elapsed - _shape_seconds
		speed = lerpf(_shape_base * 0.45, 1.0, clampf(after / 0.2, 0.0, 1.0))
		if after > 0.2:
			_shape_active = false
	_tree.set("parameters/scale_%s/scale" % ("b" if _slot_b else "a"), speed)
	_action_speed = speed


func set_action_speed(speed: float) -> void:
	_shape_active = false
	_action_speed = speed
	if _tree:
		_tree.set("parameters/scale_%s/scale" % ("b" if _slot_b else "a"), speed)


## Vuelve a la locomoción mezclando durante `fade` segundos.
## Estela del filo (solo durante el tajo).
func set_trail(enabled: bool) -> void:
	if _trail:
		_trail.emitting = enabled and weapon != Weapon.NONE  # Los puños no dejan estela de espada.


func stop_action(fade: float = 0.2) -> void:
	set_trail(false)
	_action_target = 0.0
	_action_fade = fade
	_action_name = &""


## Detiene la acción solo si sigue siendo `anim` (para no cortar una acción más nueva).
func stop_action_if(anim: StringName, fade: float = 0.2) -> void:
	if _action_name == anim:
		stop_action(fade)


## Reproduce una acción corta y vuelve sola a la locomoción/guardia al cabo de `duration`.
func play_reaction(anim: StringName, duration: float, from: float = 0.0, speed: float = 1.0) -> void:
	if acting.manner == &"heavy":
		return  # Bram apenas se inmuta: solo se sacude (flinch).
	play_action(anim, from, speed, MIN_ACTION_FADE)
	get_tree().create_timer(duration, false).timeout.connect(stop_action_if.bind(anim, 0.15))


## El personaje acaba de encararse de golpe a otro lado, desde `from_angle` (rad, respecto a donde mira ahora): el
## cuerpo recorre ese giro en TURN_SECONDS, para que se vea. El juego (guardia, golpes) ya usa la dirección nueva.
func ease_turn(from_angle: float) -> void:
	_turn_left = wrapf(_turn_left + from_angle, -PI, PI)
	_turn_speed = absf(_turn_left) / TURN_SECONDS
	_apply_offsets()


func _advance_turn(delta: float) -> void:
	if _turn_left == 0.0:
		return
	_turn_left = move_toward(_turn_left, 0.0, _turn_speed * delta)
	_apply_offsets()


## Inclina solo el cuerpo visual para acompañar el suelo sin girar la cápsula de colisión.
func align_to_ground(floor_normal: Vector3, grounded: bool, delta: float) -> void:
	_advance_turn(delta)
	_foot_grounding.grounded = grounded
	var normal_world: Vector3 = floor_normal.normalized() if grounded else Vector3.UP
	var normal_local: Vector3 = (global_basis.inverse() * normal_world).normalized()
	var forward: Vector3 = Vector3(0.0, 0.0, -1.0)
	forward -= normal_local * forward.dot(normal_local)
	if forward.length_squared() < 0.0001:
		forward = Vector3(0.0, 0.0, -1.0)
	forward = forward.normalized()
	var right: Vector3 = forward.cross(normal_local).normalized()
	var target_basis: Basis = Basis(right, normal_local, -forward).orthonormalized()
	# El modelo de Mixamo mira hacia +Z: hay que conservar su giro de 180° sobre la inclinación.
	target_basis = target_basis * _bot_facing
	var weight: float = 1.0 - exp(-ground_alignment_speed * delta)
	_bot.basis = _bot.basis.orthonormalized().slerp(target_basis, weight).scaled_local(Vector3.ONE * _tall)

## Elige la mezcla de caminar/correr y su velocidad de reproducción para que el pie apoyado
## avance exactamente lo que avanza el cuerpo (sin patinar), en cualquier dirección.
func update_locomotion(velocity: Vector3, facing: Vector3) -> void:
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	var right := facing.cross(Vector3.UP)
	var local := Vector2(flat.dot(right), flat.dot(facing))
	var speed: float = local.length()
	acting.pace = speed * (1.0 if local.y > -0.3 * speed else -1.0)
	if speed < 0.05:
		set_locomotion(Vector2.ZERO, 1.0)
		_set_crouch_locomotion(Vector2.ZERO, 1.0)
		return
	var dir: Vector2 = local / speed
	# Agachado: un solo paso (caminar agachado), que se acelera si hace falta.
	var crouch_natural: float = _crouch_natural_speed(dir)
	_set_crouch_locomotion(dir * minf(speed / crouch_natural, 1.0), maxf(speed / crouch_natural, 1.0))
	var walk: float = natural_speed(dir, false)
	var run: float = natural_speed(dir, true)
	# Como un cuerpo real, elige un paso (caminar o correr) y ajusta su ritmo; solo mezcla los dos en
	# una franja estrecha, porque al tener ritmos distintos la mezcla deja los pies "a medias".
	var walk_top: float = walk * GAIT_STRETCH_UP
	var run_bottom: float = run * GAIT_STRETCH_DOWN
	var amount: float
	var time_scale: float = 1.0
	if speed <= walk:
		amount = WALK_BLEND * speed / walk
	elif speed <= walk_top:
		amount = WALK_BLEND
		time_scale = speed / walk
	elif speed < run_bottom:
		var f: float = (speed - walk_top) / (run_bottom - walk_top)
		amount = lerpf(WALK_BLEND, 1.0, f)
		time_scale = speed / lerpf(walk, run, f)
	else:
		amount = 1.0
		time_scale = speed / run
	set_locomotion(dir * amount, minf(time_scale, 2.4))


func _set_crouch_locomotion(blend: Vector2, time_scale: float) -> void:
	_crouch_pos_target = blend
	if _tree:
		_tree.set("parameters/crouch_speed/scale", minf(time_scale, 2.4))


static func _crouch_natural_speed(dir: Vector2) -> float:
	var forward: float = CROUCH_SPEEDS["fwd"] if dir.y >= 0.0 else CROUCH_SPEEDS["back"]
	var side: float = CROUCH_SPEEDS["right"] if dir.x >= 0.0 else CROUCH_SPEEDS["left"]
	var wy: float = absf(dir.y)
	var wx: float = absf(dir.x)
	return (forward * wy + side * wx) / maxf(wx + wy, 0.001)


## Velocidad (m/s) a la que pisan las animaciones de caminar o correr en una dirección local
## (x = derecha, y = adelante). Medido con tests/measure_locomotion.gd.
static func natural_speed(dir: Vector2, running: bool) -> float:
	var s: Dictionary = RUN_SPEEDS if running else WALK_SPEEDS
	var forward: float = s["fwd"] if dir.y >= 0.0 else s["back"]
	var side: float = s["right"] if dir.x >= 0.0 else s["left"]
	var wy: float = absf(dir.y)
	var wx: float = absf(dir.x)
	return (forward * wy + side * wx) / maxf(wx + wy, 0.001)


## Lo más rápido que puede llevar a alguien su propia animación (m/s).
const MAX_STEP_SPEED: float = 16.0


## El paso de la animación, en velocidad. Con tope: en la pausa de un impacto el fotograma dura casi nada, y un paso normal
## entre "casi nada" lo lanzaba a más de 100 m/s.
static func step_velocity(motion: Vector3, delta: float) -> Vector3:
	return (motion / maxf(delta, 0.0001)).limit_length(MAX_STEP_SPEED)


## Devuelve (y vacía) cuánto avanzó la animación desde la última llamada, en el mundo y en horizontal.
func consume_root_motion() -> Vector3:
	var motion := Vector3(_root_motion.x, 0.0, _root_motion.z)
	_root_motion = Vector3.ZERO
	return motion


## En qué segundo de su animación va la acción en curso.
func action_time() -> float:
	return _action_time


## Cuánto se ve la acción (0 = nada, 1 = entera) y cuál es.
func action_weight() -> float:
	return _action


func action_name() -> StringName:
	return _action_name


## Inclinación breve al recibir un golpe, alejándose de donde vino (reacción según dirección).
func flinch(from_direction: Vector3, strength: float = 1.0) -> void:
	var flat := Vector3(from_direction.x, 0.0, from_direction.z)
	if flat.length() < 0.01:
		return
	# En el mundo, no en el cuerpo: aunque se gire a la vez hacia quien le pega, se dobla alejándose de él.
	var target: Vector3 = Vector3.UP.cross(-flat.normalized()) * 0.22 * strength
	if _flinch_tween:
		_flinch_tween.kill()
	_flinch_tween = create_tween()
	# 0,09 s: rápido, pero sin saltar de pose en uno o dos fotogramas.
	_flinch_tween.tween_property(self, "_lean", target, 0.09).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	_flinch_tween.tween_property(self, "_lean", Vector3.ZERO, 0.35).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)


## Gira la cabeza hacia ese punto del mundo (BodyLife).
func look_at_point(point: Vector3) -> void:
	life.look_point = point
	life.looking = true


## Vuelve a mirar al frente.
func look_ahead() -> void:
	life.looking = false


## Tambaleo de quien ha perdido el equilibrio: el cuerpo oscila cada vez menos durante `seconds`.
func wobble(seconds: float) -> void:
	_wobble_total = seconds
	_wobble_left = seconds


## Junta el giro suavizado, la inclinación del golpe y el tambaleo en la rotación del cuerpo (conserva su escala).
func _apply_offsets() -> void:
	var lean: Vector3 = (get_parent_node_3d().global_basis.orthonormalized().inverse() * _lean) if get_parent_node_3d() else _lean
	if _wobble_left > 0.0:
		var fade: float = _wobble_left / _wobble_total
		var t: float = _wobble_total - _wobble_left
		lean += Vector3(sin(t * 7.0) * 0.1, 0.0, sin(t * 4.6 + 0.6) * 0.13) * fade
	if lean.is_zero_approx() and is_zero_approx(_turn_left):
		if _has_offset:
			_has_offset = false
			quaternion = Quaternion.IDENTITY
		return
	_has_offset = true
	var tilt := Quaternion(lean.normalized(), lean.length()) if lean.length() > 0.0001 else Quaternion.IDENTITY
	quaternion = tilt * Quaternion(Vector3.UP, _turn_left)


func current_action() -> StringName:
	return _action_name


## Destello en el filo antes de atacar (aviso, como en Sekiro).
func glint() -> void:
	_glint.visible = true
	_glint.scale = Vector3.ONE * 0.2
	var t := create_tween()
	t.tween_property(_glint, "scale", Vector3.ONE * 1.5, 0.08)
	t.tween_property(_glint, "scale", Vector3.ONE * 0.1, 0.16)
	t.tween_callback(func() -> void: _glint.visible = false)


## Aviso de ataque peligroso: destello ROJO en el filo y un "!" rojo sobre la cabeza.
## Más largo y llamativo que el destello blanco normal, para que se lea al instante.
func danger_flash() -> void:
	_glint.material_override = _danger_material
	_glint.visible = true
	_glint.scale = Vector3.ONE * 0.3
	_danger_mark.visible = true
	_danger_mark.modulate.a = 1.0
	_danger_mark.scale = Vector3.ONE * 0.6
	if _danger_tween:
		_danger_tween.kill()
	_danger_tween = create_tween()
	_danger_tween.tween_property(_glint, "scale", Vector3.ONE * 2.4, 0.1)
	_danger_tween.parallel().tween_property(_danger_mark, "scale", Vector3.ONE * 1.15, 0.12)
	_danger_tween.tween_property(_glint, "scale", Vector3.ONE * 0.1, 0.3)
	_danger_tween.parallel().tween_property(_danger_mark, "modulate:a", 0.0, 0.45).set_delay(0.25)
	_danger_tween.tween_callback(func() -> void:
		_glint.visible = false
		_glint.material_override = null
		_danger_mark.visible = false)


func is_danger_flash_visible() -> bool:
	return _danger_mark.visible


func _build_danger_flash() -> void:
	_danger_material = ((_glint.mesh as PrimitiveMesh).material as StandardMaterial3D).duplicate()
	_danger_material.albedo_color = StylePalette.DANGER
	# El destello normal suma luz: con niebla clara detrás, el rojo se quedaba en rosa. Este tapa lo de detrás.
	_danger_material.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.18, 0.5, 1.0])
	fade.colors = PackedColorArray([Color(1.0, 1.0, 1.0), Color.WHITE, Color(1.0, 1.0, 1.0, 0.75), Color(1.0, 1.0, 1.0, 0.0)])
	var disc := (_danger_material.albedo_texture as GradientTexture2D).duplicate() as GradientTexture2D
	disc.gradient = fade
	_danger_material.albedo_texture = disc
	_danger_mark = Label3D.new()
	_danger_mark.text = "!"
	_danger_mark.font_size = 160
	_danger_mark.outline_size = 24
	_danger_mark.modulate = StylePalette.DANGER
	_danger_mark.outline_modulate = Color(0.12, 0.0, 0.0, 1.0)
	_danger_mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_danger_mark.no_depth_test = true
	_danger_mark.pixel_size = 0.004
	_danger_mark.position = Vector3(0.0, 2.35, 0.0)
	_danger_mark.visible = false
	add_child(_danger_mark)


# --- Construcción ----------------------------------------------------------------

func _build_tree() -> void:
	var bt := AnimationNodeBlendTree.new()

	var loco := AnimationNodeBlendSpace2D.new()
	loco.min_space = Vector2(-1, -1)
	loco.max_space = Vector2(1, 1)
	for point in [
		[&"idle", Vector2.ZERO],
		[&"walk_fwd", Vector2(0, 0.25)], [&"walk_back", Vector2(0, -0.25)],
		[&"walk_left", Vector2(-0.25, 0)], [&"walk_right", Vector2(0.25, 0)],
		[&"run_fwd", Vector2(0, 1)], [&"run_back", Vector2(0, -1)],
		[&"run_left", Vector2(-1, 0)], [&"run_right", Vector2(1, 0)],
	]:
		loco.add_blend_point(_anim(point[0]), point[1], -1, point[0])
	bt.add_node(&"loco", loco, Vector2(0, 0))
	bt.add_node(&"loco_speed", AnimationNodeTimeScale.new(), Vector2(200, 0))
	bt.connect_node(&"loco_speed", 0, &"loco")

	# Locomoción agachado (sigilo), que se mezcla con la normal según _crouch.
	var crouch := AnimationNodeBlendSpace2D.new()
	crouch.min_space = Vector2(-1, -1)
	crouch.max_space = Vector2(1, 1)
	for point in [
		[&"crouch_idle", Vector2.ZERO],
		[&"crouch_fwd", Vector2(0, 1)], [&"crouch_back", Vector2(0, -1)],
		[&"crouch_left", Vector2(-1, 0)], [&"crouch_right", Vector2(1, 0)],
	]:
		crouch.add_blend_point(_anim(point[0]), point[1], -1, point[0])
	bt.add_node(&"crouch_loco", crouch, Vector2(0, -200))
	bt.add_node(&"crouch_speed", AnimationNodeTimeScale.new(), Vector2(200, -200))
	bt.connect_node(&"crouch_speed", 0, &"crouch_loco")
	bt.add_node(&"crouch_blend", AnimationNodeBlend2.new(), Vector2(300, -100))
	bt.connect_node(&"crouch_blend", 0, &"loco_speed")
	bt.connect_node(&"crouch_blend", 1, &"crouch_speed")

	bt.add_node(&"block_anim", _anim(guard_anim), Vector2(0, 200))
	var block_blend := AnimationNodeBlend2.new()
	block_blend.filter_enabled = true
	for bone in UPPER_BODY:
		block_blend.set_filter_path(Bones.path(bone), true)
	bt.add_node(&"block_blend", block_blend, Vector2(400, 100))
	bt.connect_node(&"block_blend", 0, &"crouch_blend")
	bt.connect_node(&"block_blend", 1, &"block_anim")

	for slot in ["a", "b"]:
		bt.add_node(StringName("anim_" + slot), _anim(&"idle"), Vector2(0, 400 if slot == "a" else 600))
		bt.add_node(StringName("seek_" + slot), AnimationNodeTimeSeek.new(), Vector2(200, 400 if slot == "a" else 600))
		bt.add_node(StringName("scale_" + slot), AnimationNodeTimeScale.new(), Vector2(400, 400 if slot == "a" else 600))
		bt.connect_node(StringName("seek_" + slot), 0, StringName("anim_" + slot))
		bt.connect_node(StringName("scale_" + slot), 0, StringName("seek_" + slot))
	bt.add_node(&"act_mix", AnimationNodeBlend2.new(), Vector2(600, 500))
	bt.connect_node(&"act_mix", 0, &"scale_a")
	bt.connect_node(&"act_mix", 1, &"scale_b")

	bt.add_node(&"act_blend", AnimationNodeBlend2.new(), Vector2(800, 200))
	bt.connect_node(&"act_blend", 0, &"block_blend")
	bt.connect_node(&"act_blend", 1, &"act_mix")
	bt.connect_node(&"output", 0, &"act_blend")

	var root_motion_node := Node3D.new()
	root_motion_node.name = "RootMotion"
	_bot.add_child(root_motion_node)

	_tree = AnimationTree.new()
	_tree.name = "AnimationTree"
	_bot.add_child(_tree)
	_tree.anim_player = NodePath("../AnimationPlayer")
	_tree.root_motion_track = NodePath("RootMotion")
	_tree.mixer_applied.connect(_on_mixer_applied)
	_tree.tree_root = bt
	_tree.active = true
	_tree.set("parameters/loco_speed/scale", 1.0)
	_tree.set("parameters/crouch_speed/scale", 1.0)
	_tree.set("parameters/scale_a/scale", 1.0)
	_tree.set("parameters/scale_b/scale", 1.0)


func _on_mixer_applied() -> void:
	# Pasar el avance de la animación del espacio del maniquí al mundo.
	# El giro que se está suavizando es solo de vista: el avance va hacia donde ya mira de verdad.
	_root_motion += (_bot.global_basis * _tree.get_root_motion_position()).rotated(Vector3.UP, -_turn_left)


func _anim(anim_name: StringName) -> AnimationNodeAnimation:
	var node := AnimationNodeAnimation.new()
	node.animation = &"m/" + anim_name
	return node


func _paint() -> void:
	var body: MeshInstance3D = BodyMesh.wear(_skeleton, outfit, body_color)
	if (body.mesh as ArrayMesh).get_blend_shape_count() > 0:
		_face = body


# --- Armas ------------------------------------------------------------------------

static var _blade: ArrayMesh


## Hoja de espada: cuatro caras hasta el filo, se estrecha y acaba en punta. El centro, donde estaba el de la caja.
static func blade_mesh() -> ArrayMesh:
	if _blade:
		return _blade
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Cortes: [altura, medio grueso, medio ancho].
	var cuts: Array[Vector3] = [Vector3(-0.525, 0.013, 0.042), Vector3(0.36, 0.009, 0.031), Vector3(0.525, 0.001, 0.002)]
	for i in cuts.size() - 1:
		for side: Vector2 in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
			var ridge := [Vector3(side.x * cuts[i].y, cuts[i].x, 0), Vector3(side.x * cuts[i + 1].y, cuts[i + 1].x, 0)]
			var edge := [Vector3(0, cuts[i].x, side.y * cuts[i].z), Vector3(0, cuts[i + 1].x, side.y * cuts[i + 1].z)]
			for tri: Array in [[ridge[0], ridge[1], edge[1]], [ridge[0], edge[1], edge[0]]]:
				var normal: Vector3 = (tri[1] - tri[0]).cross(tri[2] - tri[0]).normalized()
				if normal.x * side.x > 0.0:  # Godot dibuja las caras en el sentido del reloj.
					tri.reverse()
				else:
					normal = -normal
				for point: Vector3 in tri:
					tool.set_normal(normal)
					tool.add_vertex(point)
	_blade = tool.commit()
	var steel := StylePalette.material(StylePalette.STEEL.lerp(StylePalette.BONE, 0.55))
	steel.metallic = 0.4
	steel.roughness = 0.38
	_blade.surface_set_material(0, steel)
	return _blade


static var _hilt: ArrayMesh
static var _cross: ArrayMesh


## Empuñadura de cuero con vueltas de cordón, y el pomo.
static func hilt_mesh() -> ArrayMesh:
	if _hilt == null:
		var parts: Array = []
		var grip := CylinderMesh.new()
		grip.top_radius = 0.0165
		grip.bottom_radius = 0.0145
		grip.height = 0.3
		grip.radial_segments = 8
		grip.rings = 1
		parts.append([grip, Transform3D(Basis(), Vector3(0, 0.01, 0)), StylePalette.LEATHER])
		for i in 7:
			var turn := CylinderMesh.new()
			turn.top_radius = 0.0185
			turn.bottom_radius = 0.0185
			turn.height = 0.008
			turn.radial_segments = 8
			turn.rings = 1
			parts.append([turn, Transform3D(Basis(Vector3.RIGHT, 0.25), Vector3(0, -0.1 + i * 0.038, 0)), StylePalette.EARTH])
		var pommel := SphereMesh.new()
		pommel.radius = 0.028
		pommel.height = 0.05
		pommel.radial_segments = 8
		pommel.rings = 4
		parts.append([pommel, Transform3D(Basis.from_scale(Vector3(0.7, 1, 1)), Vector3(0, -0.158, 0)), StylePalette.SLATE])
		_hilt = BlockBatch.merge(parts)
	return _hilt


## Cruz: dos brazos que se afinan y se curvan un poco hacia la hoja.
static func guard_mesh() -> ArrayMesh:
	if _cross == null:
		var parts: Array = []
		var middle := BoxMesh.new()
		middle.size = Vector3(0.036, 0.04, 0.06)
		parts.append([middle, Transform3D(), StylePalette.SLATE])
		for side: float in [-1.0, 1.0]:
			var arm := CylinderMesh.new()
			arm.top_radius = 0.009
			arm.bottom_radius = 0.014
			arm.height = 0.1
			arm.radial_segments = 6
			arm.rings = 1
			parts.append([arm, Transform3D(Basis(Vector3.RIGHT, side * (PI * 0.5 - 0.14)), Vector3(0, 0.007, side * 0.072)), StylePalette.SLATE])
			var end := SphereMesh.new()
			end.radius = 0.015
			end.height = 0.03
			end.radial_segments = 6
			end.rings = 3
			parts.append([end, Transform3D(Basis(), Vector3(0, 0.015, side * 0.122)), StylePalette.SLATE])
		_cross = BlockBatch.merge(parts)
	return _cross


## Lanza y arco se construyen aquí a partir de piezas simples (provisionales, como el maniquí).
func _setup_weapon() -> void:
	var sword: Node3D = $YBot/Skeleton3D/RightHand/Sword
	match weapon:
		Weapon.SWORD:
			(sword.get_node("Blade") as MeshInstance3D).mesh = blade_mesh()
			(sword.get_node("Handle") as MeshInstance3D).mesh = hilt_mesh()
			(sword.get_node("Guard") as MeshInstance3D).mesh = guard_mesh()
		Weapon.SPEAR:
			_build_spear(sword)
		Weapon.BOW:
			_build_bow(sword)
		Weapon.MAUL:
			_build_maul(sword)
		Weapon.CROSSBOW:
			_build_crossbow(sword)
		Weapon.NONE:
			for child in sword.get_children():
				if child != _glint:
					(child as Node3D).visible = false
	if ribbon:
		_build_ribbon()
	Outfit.dress(self, outfit)
	if SculptedBody.has(outfit):
		SculptedBody.hang(self, outfit)
		if weapon == Weapon.SWORD:  # El mango cruza la palma y los dedos lo rodean.
			_sword_rest = SculptedBody.grip(_skeleton, outfit, 0.085)
			sword.transform = _sword_rest
	if weapon == Weapon.SWORD and acting != null and _hand_bone >= 0:
		acting.blade = (_skeleton.get_bone_global_rest(_hand_bone).basis.orthonormalized() * _sword_rest.basis.y).normalized()
	if stance != &"":
		at_ease(stance)


## Tras posar el esqueleto: si hay estocada, la lanza deja de seguir el giro de la muñeca y apunta al
## frente, estirándose al golpear (la mano sigue siendo el punto de agarre).
func _apply_spear_thrust() -> void:
	if not is_inside_tree():  # Al cerrar la zona, el esqueleto avisa una última vez.
		return
	if weapon == Weapon.MAUL:
		_aim_maul()
		return
	if weapon == Weapon.SWORD and _hand_bone >= 0 and acting != null:
		_aim_sword()
		return
	if weapon != Weapon.SPEAR or _hand_bone < 0:
		return
	if _thrust <= 0.001:
		_sword.transform = _sword_rest
		return
	var hand: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_pose(_hand_bone)
	var rest: Transform3D = hand * _sword_rest
	var aim: float = smoothstep(0.0, 1.0, clampf(_thrust * 1.6, 0.0, 1.0))
	var reach: float = smoothstep(0.55, 1.0, _thrust) * SPEAR_THRUST_REACH
	var y: Vector3 = (_thrust_dir + Vector3.DOWN * 0.06).normalized()
	var x: Vector3 = y.cross(Vector3.UP).normalized()
	var target := Basis(x, y, x.cross(y))
	var scale_now: Vector3 = rest.basis.get_scale()
	var basis_now: Basis = rest.basis.orthonormalized().slerp(target, aim).scaled_local(scale_now)
	var wanted := Transform3D(basis_now, rest.origin + y * reach)
	_sword.transform = hand.affine_inverse() * wanted


## La espada apunta adonde dice la postura (BodyActing, BLADE): la muñeca hace casi todo el giro y el agarre, el resto.
func _aim_sword() -> void:
	if acting.blade_weight <= 0.001:
		if _sword.transform != _sword_rest:
			_sword.transform = _sword_rest
		return
	var hand: Basis = _skeleton.get_bone_global_pose(_hand_bone).basis.orthonormalized()
	var way: Vector3 = hand.inverse() * acting.blade_way
	var now: Vector3 = _sword_rest.basis.y.normalized()
	var axis: Vector3 = now.cross(way)
	if axis.length() < 0.001:
		_sword.transform = _sword_rest
		return
	_sword.transform = Transform3D(Basis(axis.normalized(), now.angle_to(way) * acting.blade_weight) * _sword_rest.basis, _sword_rest.origin)


## La maza sigue al antebrazo, vencida por su peso: arriba cae hacia la espalda y abajo llega al suelo.
func _aim_maul() -> void:
	var elbow: int = _skeleton.get_bone_parent(_hand_bone)
	var hand: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_pose(_hand_bone)
	var from: Vector3 = _skeleton.global_transform * _skeleton.get_bone_global_pose(elbow).origin
	var y: Vector3 = ((hand.origin - from).normalized() + Vector3.DOWN * 0.38).normalized()
	var x: Vector3 = y.cross(global_basis.z).normalized() if absf(y.dot(global_basis.z.normalized())) < 0.95 else y.cross(Vector3.UP).normalized()
	var rest: Transform3D = hand * _sword_rest
	_sword.transform = hand.affine_inverse() * Transform3D(Basis(x, y, x.cross(y)).scaled_local(rest.basis.get_scale()), hand.origin)


## Punto que sigue a un hueso del esqueleto (lo crea la primera vez). Lo usa Frank para ir en el hombro.
func bone_attachment(bone: String) -> BoneAttachment3D:
	var node_name: String = "Follow_" + bone
	var existing: Node = _skeleton.get_node_or_null(node_name)
	if existing:
		return existing as BoneAttachment3D
	var follow := BoneAttachment3D.new()
	follow.name = node_name
	follow.bone_name = bone
	_skeleton.add_child(follow)
	return follow


## Le ata una cinta a quien ya está vestido.
func wear_ribbon() -> void:
	if not ribbon:
		ribbon = true
		_build_ribbon()


## Azul de lino lavado muchas veces, como en la lámina de Kael.
const RIBBON_BLUE := Color(0.235, 0.315, 0.4)
static var _ribbon: ArrayMesh


## La tela atada: tres vueltas algo torcidas, que no son un aro perfecto, y el nudo.
static func ribbon_mesh() -> ArrayMesh:
	if _ribbon:
		return _ribbon
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	const AROUND: int = 14
	const PROFILE: Array[Vector2] = [Vector2(-0.0095, 0.0), Vector2(-0.006, 0.0036), Vector2(0.0, 0.0028), Vector2(0.006, 0.004), Vector2(0.0095, 0.0)]
	var at: int = 0
	for turn in 3:
		for i in AROUND + 1:
			var a: float = TAU * i / AROUND
			var tilt: float = [0.16, -0.1, 0.05][turn]
			for p: Vector2 in PROFILE:
				var r: float = 0.0372 + p.y + 0.0012 * sin(a * 3.0 + turn * 2.0) + 0.001 * turn
				tool.add_vertex(Vector3(sin(a) * r * 0.97, (turn - 1) * 0.0135 + p.x + sin(a + turn) * tilt * 0.037, cos(a) * r * 1.08))
		for i in AROUND:
			for k in PROFILE.size() - 1:
				var q: int = at + i * PROFILE.size() + k
				for n: int in [0, 1, PROFILE.size() + 1, 0, PROFILE.size() + 1, PROFILE.size()]:
					tool.add_index(q + n)
		at += (AROUND + 1) * PROFILE.size()
	const LOOPS: int = 6
	for i in LOOPS + 1:  # El nudo.
		for k in 7:
			var a: float = TAU * k / 6.0
			var r: float = 0.0105 * sin(PI * clampf(i / float(LOOPS), 0.04, 0.96))
			tool.add_vertex(Vector3(cos(a) * r * 1.25, -0.013 + 0.026 * i / LOOPS + 0.002 * sin(a * 2.0), 0.043 + sin(a) * r * 0.8))
	for i in LOOPS:
		for k in 6:
			for n: int in [0, 8, 1, 0, 7, 8]:
				tool.add_index(at + i * 7 + k + n)
	tool.generate_normals()
	_ribbon = tool.commit()
	return _ribbon


## Cinta de Lira: una vuelta de tela azul descolorida en la muñeca izquierda, con un cabo suelto que se mueve.
func _build_ribbon() -> void:
	var wrist := BoneAttachment3D.new()
	wrist.name = "LeftWrist"
	wrist.bone_name = Bones.name(&"LeftHand")
	_skeleton.add_child(wrist)
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = RIBBON_BLUE
	cloth.roughness = 0.95
	cloth.metallic_specular = 0.2
	var band := MeshInstance3D.new()
	band.name = "Ribbon"
	band.mesh = ribbon_mesh()
	band.material_override = cloth
	band.position = Vector3(0.0, -0.012, 0.0)
	wrist.add_child(band)
	var knot := Node3D.new()
	knot.position = Vector3(0.0, 0.0, 0.043)
	band.add_child(knot)
	var tail := RibbonTail.new()
	tail.name = "RibbonTail"
	tail.setup(knot, cloth)
	add_child(tail)


## Lanza: asta larga sujeta por un tercio, con la punta de hierro hacia delante.
func _build_spear(sword: Node3D) -> void:
	var wood: Material = Surface.painted(Color(0.36, 0.25, 0.15), Surface.Kind.WOOD_UP)
	var shaft := CylinderMesh.new()
	shaft.top_radius = 0.018
	shaft.bottom_radius = 0.022
	shaft.height = 2.3
	shaft.material = wood
	var handle := sword.get_node("Handle") as MeshInstance3D
	handle.mesh = shaft
	handle.position = Vector3(0.0, SPEAR_SHAFT_CENTER, 0.0)
	var blade := sword.get_node("Blade") as MeshInstance3D
	var head := BoxMesh.new()
	head.size = Vector3(0.025, 0.32, 0.07)
	head.material = (blade.mesh as BoxMesh).material
	blade.mesh = head
	blade.position = Vector3(0.0, SPEAR_SHAFT_CENTER + 1.15 + 0.16, 0.0)
	# La guarda pasa a ser el refuerzo bajo la punta (y la base de la estela).
	(sword.get_node("Guard") as Node3D).position = Vector3(0.0, SPEAR_SHAFT_CENTER + 1.12, 0.0)
	_glint.position = Vector3(0.0, SPEAR_SHAFT_CENTER + 1.47, 0.0)


## Maza de obra: mango largo y un bloque de madera con aros de hierro.
func _build_maul(sword: Node3D) -> void:
	for child in sword.get_children():
		if child != _glint:
			(child as Node3D).visible = false
	var parts: Array = []
	var put := func(at: Vector3, size: Vector3, color: Color, turn: Basis = Basis()) -> void:
		var box := BoxMesh.new()
		box.size = size
		parts.append([box, Transform3D(turn, at), color])
	put.call(Vector3(0.0, 0.32, 0.0), Vector3(0.046, 1.24, 0.046), StylePalette.WOOD.lightened(0.06))
	for y: float in [-0.12, 0.02, 0.4]:  # Las vueltas de cuero donde van las manos.
		put.call(Vector3(0.0, y, 0.0), Vector3(0.056, 0.1, 0.056), StylePalette.LEATHER)
	# La cabeza, un tocón de diez caras: aros de hierro y las bocas gastadas.
	for ring: Array in [[0.0, 0.112, 0.35, StylePalette.WOOD], [0.0, 0.1, 0.374, StylePalette.WOOD.darkened(0.25)], [0.13, 0.12, 0.045, StylePalette.SLATE_DARK], [-0.13, 0.12, 0.045, StylePalette.SLATE_DARK]]:
		var drum := CylinderMesh.new()
		drum.top_radius = ring[1]
		drum.bottom_radius = ring[1]
		drum.height = ring[2]
		drum.radial_segments = 10
		drum.rings = 1
		parts.append([drum, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.9, ring[0])), ring[3]])
	put.call(Vector3(0.0, 1.03, 0.0), Vector3(0.05, 0.03, 0.07), StylePalette.SLATE)
	var maul := MeshInstance3D.new()
	maul.name = "Maul"
	maul.mesh = BlockBatch.merge(parts, true)
	sword.add_child(maul)
	_glint.position = Vector3(0.0, 0.95, 0.0)


## Lo que se sujeta con la mano izquierda para disparar (la espada no se ve). Dentro: −Z hacia delante, Y arriba.
func _left_grip(sword: Node3D) -> Node3D:
	for child in sword.get_children():
		if child != _glint:
			(child as Node3D).visible = false
	var hand := BoneAttachment3D.new()
	hand.name = "LeftHand"
	hand.bone_name = Bones.name(&"LeftHand")
	_skeleton.add_child(hand)
	var grip := Node3D.new()
	grip.name = "Bow"
	hand.add_child(grip)
	grip.transform = BOW_GRIP
	return grip


## Ballesta de Orme: la caja de madera con su estribo, y el arco de hierro atravesado.
func _build_crossbow(sword: Node3D) -> void:
	var grip: Node3D = _left_grip(sword)
	var parts: Array = []
	for piece: Array in [[Vector3(0.0, 0.03, 0.08), Vector3(0.055, 0.07, 0.86), StylePalette.WOOD], [Vector3(0.0, 0.0, 0.46), Vector3(0.05, 0.12, 0.2), StylePalette.WOOD],
			[Vector3(0.0, 0.075, 0.02), Vector3(0.018, 0.02, 0.5), StylePalette.STEEL], [Vector3(0.0, 0.03, -0.42), Vector3(0.16, 0.03, 0.03), StylePalette.SLATE_DARK]]:
		var box := BoxMesh.new()
		box.size = piece[1]
		parts.append([box, Transform3D(Basis(), piece[0]), piece[2]])
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var limb := BoxMesh.new()
			limb.size = Vector3(0.15, 0.045 - i * 0.008, 0.03)
			parts.append([limb, Transform3D(Basis(Vector3.UP, -side * (0.12 + i * 0.2)), Vector3(side * (0.09 + i * 0.13), 0.05, -0.3 + i * i * 0.028 + i * 0.012)), StylePalette.SLATE_DARK])
	var crossbow := MeshInstance3D.new()
	crossbow.mesh = BlockBatch.merge(parts, true)
	grip.add_child(crossbow)
	_glint.reparent(grip, false)
	_glint.position = Vector3(0.0, 0.08, -0.35)


## Arco en la mano izquierda. El destello de aviso pasa al arco.
func _build_bow(sword: Node3D) -> void:
	var bow: Node3D = _left_grip(sword)
	var wood: Material = Surface.painted(Color(0.3, 0.2, 0.12), Surface.Kind.WOOD_UP)
	# Palas del arco: segmentos a lo largo de un arco de circunferencia (el centro, en la empuñadura).
	var segments: int = 8
	var radius: float = 0.85
	var half_angle: float = deg_to_rad(42.0)
	var tips: Array[Vector3] = []
	for i in segments:
		var a0: float = lerpf(-half_angle, half_angle, float(i) / segments)
		var a1: float = lerpf(-half_angle, half_angle, float(i + 1) / segments)
		var p0 := Vector3(0.0, sin(a0) * radius, (1.0 - cos(a0)) * radius)
		var p1 := Vector3(0.0, sin(a1) * radius, (1.0 - cos(a1)) * radius)
		if i == 0:
			tips.append(p0)
		if i == segments - 1:
			tips.append(p1)
		bow.add_child(_rod(p0, p1, 0.016, wood))
	var string_material := StandardMaterial3D.new()
	string_material.albedo_color = Color(0.85, 0.82, 0.72)
	bow.add_child(_rod(tips[0], tips[1], 0.003, string_material))
	_glint.reparent(bow, false)
	_glint.position = Vector3.ZERO


## Cilindro de `from` a `to` (para montar piezas simples).
func _rod(from: Vector3, to: Vector3, radius: float, material: Material) -> MeshInstance3D:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = from.distance_to(to)
	cylinder.material = material
	var rod := MeshInstance3D.new()
	rod.mesh = cylinder
	var up: Vector3 = (to - from).normalized()
	var side: Vector3 = up.cross(Vector3.FORWARD) if absf(up.dot(Vector3.FORWARD)) < 0.99 else up.cross(Vector3.RIGHT)
	side = side.normalized()
	rod.transform = Transform3D(Basis(side, up, side.cross(up)), (from + to) * 0.5)
	return rod
