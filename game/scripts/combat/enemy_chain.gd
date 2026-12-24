class_name EnemyChain
extends Node3D
## Cadena con grillete en la mano derecha de un enemigo (Bram). Solo es la vista: el daño lo da la zona de golpe
## del ataque (AttackSwing). Cuelga de la mano; en el barrido gira sobre su cabeza y baja a los tobillos; en el
## grillete sale recta hacia delante y se recoge.

enum Move { REST, WHIRL, SWEEP, AIM, THROW, REEL }

## Eslabones como mucho, y separación entre ellos (m).
const MAX_LINKS: int = 48
const SPACING: float = 0.17
## Vueltas por segundo sobre la cabeza y radio del giro.
const WHIRL_TURNS: float = 1.7
const WHIRL_RADIUS: float = 1.7
const WHIRL_HEIGHT: float = 3.5
## A qué altura barre (tobillos de Kael): por encima se salta.
const SWEEP_HEIGHT: float = 0.3
## El barrido sale de atrás, por su derecha (radianes desde el frente), y da algo más de una vuelta.
const SWEEP_FROM: float = -0.36 * TAU
const SWEEP_TURN: float = 1.08 * TAU
const REEL_SECONDS: float = 0.55

var _enemy: Enemy
var _hand: Node3D
var _links: MultiMeshInstance3D
var _shackle: MeshInstance3D
var _move: Move = Move.REST
var _time: float = 0.0
var _seconds: float = 1.0
var _reach: float = 1.0
var _puffs: int = 0
## A quién lleva enganchado el grillete mientras se recoge.
var _hooked: Node3D
var _facing: Vector3 = Vector3.FORWARD
var _tip: Vector3


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # Ya se coloca en cada fotograma.
	global_transform = Transform3D.IDENTITY
	_enemy = get_parent() as Enemy
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.2, 0.19, 0.19)
	iron.metallic = 0.7
	iron.roughness = 0.5
	var link := TorusMesh.new()
	link.inner_radius = 0.045
	link.outer_radius = 0.09
	link.rings = 10
	link.ring_segments = 5
	link.material = iron
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = link
	multi.instance_count = MAX_LINKS
	multi.visible_instance_count = 0
	_links = MultiMeshInstance3D.new()
	_links.multimesh = multi
	# Se mueve cada fotograma: sin recuadro fijo, desaparecería al mirar solo una parte.
	_links.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	add_child(_links)
	var cuff := TorusMesh.new()
	cuff.inner_radius = 0.15
	cuff.outer_radius = 0.24
	cuff.rings = 16
	cuff.ring_segments = 6
	cuff.material = iron
	_shackle = MeshInstance3D.new()
	_shackle.mesh = cuff
	add_child(_shackle)


## Empieza un movimiento que dura `seconds` y llega a `reach` metros.
func play(move: Move, seconds: float = 1.0, reach: float = 1.0) -> void:
	if _move == move and move == Move.REST:
		return
	_move = move
	_time = 0.0
	if move != Move.REEL:
		_hooked = null
	_seconds = maxf(seconds, 0.01)
	_reach = reach
	_facing = _enemy.get_facing()


func rest() -> void:
	# Lo que estaba lejos no aparece en la mano de golpe: se recoge.
	if _move == Move.SWEEP or _move == Move.THROW:
		play(Move.REEL, REEL_SECONDS)
	elif _move != Move.REEL:
		play(Move.REST)


## Dónde va el barrido (radianes desde el frente, hacia su izquierda) cuando lleva `part` de su tiempo.
static func sweep_angle(part: float) -> float:
	return SWEEP_FROM + SWEEP_TURN * clampf(part, 0.0, 1.0)


func current_move() -> Move:
	return _move


## El grillete se cierra sobre `who`: el extremo va con él hasta que se recoge.
func hook(who: Node3D) -> void:
	_hooked = who


## Extremo de la cadena, en el mundo.
func tip() -> Vector3:
	return _tip


func _process(delta: float) -> void:
	if _hand == null:
		_hand = _enemy.body.bone_attachment(Bones.name(&"RightHand"))
		_tip = _hand.global_position
	_time += delta
	var part: float = clampf(_time / _seconds, 0.0, 1.0)
	var hand: Vector3 = _hand.global_position
	var base: Vector3 = _enemy.global_position
	var wanted: Vector3 = _resting_tip(hand, base)
	## Punto por el que se curva la cadena entre la mano y el extremo.
	var bend: Vector3 = Vector3(hand.x, base.y + 0.1, hand.z)
	match _move:
		Move.WHIRL, Move.AIM:
			var turn: float = _time * TAU * WHIRL_TURNS
			if _move == Move.WHIRL:
				var center: Vector3 = Vector3(hand.x, maxf(hand.y, base.y + 2.6) + 0.35, hand.z)
				wanted = center + _around(turn) * WHIRL_RADIUS
				bend = center + _around(turn - 0.9) * WHIRL_RADIUS * 0.6
				# Al final baja a su espalda: de ahí sale el barrido.
				var drop: float = smoothstep(0.72, 0.95, part)
				var low: Vector3 = Vector3(base.x, base.y + SWEEP_HEIGHT, base.z) + _around(SWEEP_FROM) * _reach
				wanted = wanted.lerp(low, drop)
				bend = bend.lerp((hand + low) * 0.5, drop)
			else:  # A un lado, en vertical, como un lazo.
				wanted = hand + (_facing * sin(turn) + Vector3.UP * cos(turn)) * 1.15
				bend = hand + (_facing * sin(turn - 0.8) + Vector3.UP * cos(turn - 0.8)) * 0.6
		Move.SWEEP:
			var angle: float = sweep_angle(part)
			var out: Vector3 = _around(angle)
			wanted = Vector3(base.x, base.y + SWEEP_HEIGHT, base.z) + out * _reach
			bend = Vector3(base.x, base.y + SWEEP_HEIGHT + 0.5, base.z) + _around(angle - 0.3) * _reach * 0.5
			if int(part * 9.0) != _puffs:  # Levanta polvo por donde pasa.
				_puffs = int(part * 9.0)
				CombatFX.dust(Vector3(wanted.x, base.y + 0.1, wanted.z))
		Move.THROW:
			var flat: Vector3 = Vector3(base.x, base.y + 1.0, base.z)
			wanted = flat + _facing * _reach * sqrt(part)
			bend = (hand + wanted) * 0.5 + Vector3.DOWN * 0.15
	if is_instance_valid(_hooked) and (_move == Move.THROW or _move == Move.REEL):
		_tip = _hooked.global_position + Vector3.UP * 0.9
		bend = (hand + _tip) * 0.5 + Vector3.DOWN * 0.1
	elif _move == Move.SWEEP or _move == Move.THROW:
		_tip = wanted
	else:
		_tip = _tip.lerp(wanted, 1.0 - exp(-(9.0 if _move == Move.REEL else 14.0) * delta))
	if _move == Move.REEL and part >= 1.0:
		play(Move.REST)
	_place(hand, bend, _tip)


## Dirección que está a `angle` radianes de hacia donde miraba al empezar.
func _around(angle: float) -> Vector3:
	return _facing.rotated(Vector3.UP, angle)


## En reposo el grillete arrastra por el suelo, al lado de la mano.
func _resting_tip(hand: Vector3, base: Vector3) -> Vector3:
	var out: Vector3 = Vector3(hand.x - base.x, 0.0, hand.z - base.z)
	out = out.normalized() if out.length() > 0.05 else _enemy.get_facing()
	return Vector3(hand.x, base.y + 0.08, hand.z) + out * 0.7


## Reparte los eslabones por la curva mano → `bend` → extremo, alternando su giro.
func _place(hand: Vector3, bend: Vector3, end: Vector3) -> void:
	var length: float = (hand.distance_to(bend) + bend.distance_to(end) + hand.distance_to(end)) * 0.5
	var count: int = clampi(int(length / SPACING), 2, MAX_LINKS)
	_links.multimesh.visible_instance_count = count
	var previous: Vector3 = hand
	var along: Vector3 = Vector3.DOWN
	for i in count:
		var t: float = float(i + 1) / count
		var at: Vector3 = hand.lerp(bend, t).lerp(bend.lerp(end, t), t)
		if at.distance_squared_to(previous) > 0.00001:
			along = (at - previous).normalized()
		var side: Vector3 = along.cross(Vector3.UP if absf(along.y) < 0.95 else Vector3.RIGHT).normalized()
		if i % 2 == 1:
			side = side.cross(along).normalized()
		# El aro es plano en su eje Y: se estira a lo largo de la cadena.
		var basis_now := Basis(side.cross(along), side, along).orthonormalized().scaled_local(Vector3(0.8, 0.8, 1.35))
		_links.multimesh.set_instance_transform(i, Transform3D(basis_now, (previous + at) * 0.5))
		previous = at
	_shackle.global_position = end + along * 0.15
