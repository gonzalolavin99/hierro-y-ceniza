class_name OrmeMachine
extends CharacterBody3D
## La máquina de Orme (docs/19 §6): una plataforma de vigas sobre cuatro patas, con dos ballestas gigantes arriba y un ariete
## delante. La empujan cuatro de sus hombres, desde dentro. Tres ataques: los dos virotes de lejos (se desvían), la
## embestida de frente (se desvía o se esquiva; contra un muro se clava, y si pisa agua resbala) y, a quien se le pega al
## costado, un giro a ras de suelo (rojo: se salta). Se le pega en las patas, siempre en la más cercana: cada una que cede
## la deja coja, más lenta y quieta un momento. Mira hacia −Z. La vida y la postura son las de Orme.

enum Move { PARKED, ROLL, AIM, DRAW_BACK, CHARGE, WIND, SPIN, SLIP, HELD, SLUMP, WRECK }

const HALF := Vector3(1.55, 1.0, 2.1)
const DECK_Y: float = 2.05
const LEGS: Array[Vector3] = [Vector3(-1.5, 0.0, -1.95), Vector3(1.5, 0.0, -1.95), Vector3(-1.5, 0.0, 1.95), Vector3(1.5, 0.0, 1.95)]
const LEG_STRENGTH: float = 62.0
const LEG_POSTURE: float = 34.0
const LEG_NAMES: Array[String] = ["LegFL", "LegFR", "LegBL", "LegBR"]
const SPEED: float = 1.8
const TURN: float = 0.8
## Cuánto pierde (de velocidad y de giro) por cada pata rota.
const LAME: float = 0.18
const AIM_TIME: float = 1.2
const SECOND_SHOT: float = 0.7
const DRAW_TIME: float = 1.3
const CHARGE_SPEED: float = 9.5
const CHARGE_TIME: float = 1.35
const WIND_TIME: float = 0.95
const SPIN_TIME: float = 0.6
const SPIN_REACH: float = 4.1
const SLIP_TIME: float = 1.1
## Postura que sufre Orme cuando le desvían la embestida o un virote, y cuando la máquina resbala.
const RAM_DEFLECTED: float = 26.0
const BOLT_DEFLECTED: float = 10.0
const SLIP_POSTURE: float = 30.0
const RAM_DAMAGE: float = 34.0
const RAM_POSTURE: float = 60.0
const SPIN_DAMAGE: float = 26.0
const BOLT_DAMAGE: float = 28.0
const BOLT_POSTURE: float = 55.0
## Fuera de esto (medio lado del patio) no puede caer Orme.
const YARD: float = 18.0
const CREW: Array[Vector3] = [Vector3(-0.6, 0.0, -0.5), Vector3(0.6, 0.0, -0.5), Vector3(-0.6, 0.0, 1.0), Vector3(0.6, 0.0, 1.0)]
const MANNEQUIN: PackedScene = preload("res://scenes/characters/mannequin.tscn")

var orme: Orme
var home: Vector3
var move: Move = Move.PARKED
## Lo que aguanta cada pata; 0 = rota.
var legs: Array[float] = []
## Los carriles de agua del patio (FloodLane).
var lanes: Array = []
var crew: Array[Mannequin] = []
var hitbox: Hitbox
var hurtbox: Hurtbox
var _start: Transform3D
var _timer: float = 0.0
var _rest: float = 1.2
var _shots: int = 0
var _spin_way: float = 1.0
var _chassis: Node3D
var _leg_views: Array[Node3D] = []
var _bows: Array[Node3D] = []
var _ram: Node3D
var _spark: MeshInstance3D
var _ram_hit: bool = false
var _tilt := Vector3.ZERO
var _drop: float = 0.0
var _crew_gone: bool = false
var _exit: Vector3
var _creak_left: float = 0.0


func _ready() -> void:
	add_to_group("orme_machine")
	collision_layer = 4
	collision_mask = 1
	_start = global_transform
	home = global_position
	_exit = home - global_basis.z * 40.0
	_build()
	reset()


# --- Lo que le piden -------------------------------------------------------------------

func seat() -> Vector3:
	return _chassis.to_global(Vector3(0.0, DECK_Y + 0.13, 0.75))


func is_outside(at: Vector3) -> bool:
	var gap: Vector3 = at - home
	return maxf(absf(gap.x), absf(gap.z)) > YARD


func broken_legs() -> int:
	return legs.filter(func(left: float) -> bool: return left <= 0.0).size()


## Parada y a tiro: se le hace el doble.
func is_exposed() -> bool:
	return move in [Move.SLIP, Move.HELD, Move.SLUMP]


func wake() -> void:
	if move == Move.PARKED:
		_rest = 0.8
		_go(Move.ROLL)


func reset() -> void:
	global_transform = _start
	velocity = Vector3.ZERO
	reset_physics_interpolation()
	legs.assign([LEG_STRENGTH, LEG_STRENGTH, LEG_STRENGTH, LEG_STRENGTH])
	for leg in _leg_views:
		leg.rotation = Vector3.ZERO
		leg.scale = Vector3.ONE
	_crew_gone = false
	for i in crew.size():
		crew[i].visible = true
		crew[i].top_level = false
		crew[i].transform = Transform3D(Basis(), CREW[i])
	hurtbox.set_deferred("monitorable", true)
	_go(Move.PARKED)


func slump() -> void:
	if move != Move.WRECK:
		_go(Move.SLUMP)


func rise() -> void:
	if move == Move.SLUMP:
		_rest = 1.0
		_go(Move.ROLL)


## Rota del todo: se queda donde está, y sus hombres se van a casa.
func wreck() -> void:
	_go(Move.WRECK)
	hurtbox.set_deferred("monitorable", false)
	_crew_gone = true
	for man in crew:
		var at: Transform3D = man.global_transform
		man.top_level = true
		at.origin.y = global_position.y
		man.global_transform = at


## Ya estaba rota al cargar la partida: ni hombres ni ruido.
func wreck_quietly() -> void:
	reset()
	wreck()
	for i in legs.size():
		legs[i] = 0.0 if i != 3 else 1.0
		if legs[i] <= 0.0:
			_leg_views[i].rotation = Vector3(signf(LEGS[i].z) * 0.5, 0.0, -signf(LEGS[i].x) * 0.55)
			_leg_views[i].scale.y = 0.72
	for man in crew:
		man.visible = false


## El humo hace toser a los que empujan: se paran.
func choke() -> void:
	if move not in [Move.SLUMP, Move.WRECK, Move.PARKED]:
		_hold(2.0)


func receive_blast(origin: Vector3, damage: float, posture_damage: float) -> void:
	_strike(origin, damage, posture_damage)


## Lo llama su Hurtbox. Dé donde dé, cuenta la pata en pie más cercana.
func receive_hit(hit: HitData) -> int:
	if move == Move.WRECK:
		return HitData.Result.IGNORED
	_strike(hit.attacker.global_position, hit.damage, hit.posture_damage)
	return HitData.Result.HIT


func _strike(from: Vector3, damage: float, posture_damage: float) -> void:
	orme.alert()
	var which: int = nearest_leg(from)
	var at: Vector3 = _leg_at(which) if which >= 0 else global_position
	at.y = global_position.y + 0.9
	Sfx.play(&"block", at, -3.0)
	CombatFX.sparks(at, 8, 3.5)
	CombatFX.hitstop(0.04)
	if which >= 0:
		var post: Node3D = _leg_views[which]
		var tween := post.create_tween()
		tween.tween_property(post, "rotation:z", 0.05, 0.04)
		tween.tween_property(post, "rotation:z", 0.0, 0.12)
		legs[which] = maxf(legs[which] - damage, 0.0)
		if legs[which] <= 0.0:
			_break_leg(which)
	# Al final: puede romperse la postura de Orme, y entonces la máquina se viene abajo.
	orme.health.take_damage(damage)
	if orme.riding:
		orme.posture.add(posture_damage * (1.0 if is_exposed() else 0.5) + (LEG_POSTURE if which >= 0 and legs[which] <= 0.0 else 0.0))


## La pata en pie más cercana a `from` (−1 si no queda ninguna).
func nearest_leg(from: Vector3) -> int:
	var best: int = -1
	for i in legs.size():
		if legs[i] > 0.0 and (best < 0 or _leg_at(i).distance_squared_to(from) < _leg_at(best).distance_squared_to(from)):
			best = i
	return best


func _leg_at(i: int) -> Vector3:
	return to_global(LEGS[i])


func _break_leg(which: int) -> void:
	var post: Node3D = _leg_views[which]
	var tween := create_tween().set_parallel()
	tween.tween_property(post, "rotation", Vector3(signf(LEGS[which].z) * 0.5, 0.0, -signf(LEGS[which].x) * 0.55), 0.3)
	tween.tween_property(post, "scale:y", 0.72, 0.3)
	Sfx.play(&"slam", _leg_at(which))
	CombatFX.dust(_leg_at(which))
	CombatFX.shake(0.4)
	Voice.say(orme.voice, &"leg", orme.lock_point())
	_hold(1.8)


# --- Cada momento -------------------------------------------------------------------------

func _go(next: Move) -> void:
	move = next
	_timer = 0.0
	hitbox.deactivate()


## Parada `seconds`: expuesta.
func _hold(seconds: float) -> void:
	_go(Move.HELD)
	_rest = seconds


func _lame() -> float:
	return 1.0 - LAME * broken_legs()


func _physics_process(delta: float) -> void:
	_timer += delta
	velocity.x = 0.0
	velocity.z = 0.0
	velocity.y = -2.0 if is_on_floor() else velocity.y - 20.0 * delta
	var foe: Player = orme.target if orme else null
	var fights: bool = foe != null and not foe.is_dead() and orme.riding
	match move:
		Move.ROLL:
			if fights:
				_roll(foe, delta)
		Move.AIM:
			_aim(foe, delta)
		Move.DRAW_BACK:
			if _timer < DRAW_TIME * 0.7 and foe:
				_turn_to(foe.global_position, delta, 1.5)
			if _timer >= DRAW_TIME:
				_charge()
		Move.CHARGE:
			_run(delta)
		Move.WIND:
			if _timer >= WIND_TIME:
				_spin()
		Move.SPIN:
			rotate_y(_spin_way * PI * 0.95 / SPIN_TIME * delta)
			if _timer >= SPIN_TIME:
				_rest = 1.1
				_go(Move.ROLL)
		Move.SLIP:
			var left: float = 1.0 - _timer / SLIP_TIME
			rotate_y(_spin_way * 5.5 * left * delta)
			_forward(CHARGE_SPEED * 0.6 * left)
			if _timer >= SLIP_TIME:
				_hold(3.0)
		Move.HELD:
			if _timer >= _rest:
				_rest = 0.7
				_go(Move.ROLL)
	move_and_slide()
	if fights:
		_push_out(foe)
	_animate(delta)


func _forward(speed: float) -> void:
	velocity.x = -global_basis.z.x * speed
	velocity.z = -global_basis.z.z * speed


## Ángulo (con signo) de su frente a `at`.
func _angle_to(at: Vector3) -> float:
	var to: Vector3 = at - global_position
	to.y = 0.0
	return (-global_basis.z).signed_angle_to(to, Vector3.UP)


func _turn_to(at: Vector3, delta: float, haste: float = 1.0) -> void:
	var angle: float = _angle_to(at)
	rotate_y(clampf(angle, -TURN * haste * _lame() * delta, TURN * haste * _lame() * delta))


func _roll(foe: Player, delta: float) -> void:
	var gap: Vector3 = foe.global_position - global_position
	var far: float = Vector2(gap.x, gap.z).length()
	var angle: float = absf(_angle_to(foe.global_position))
	_turn_to(foe.global_position, delta)
	if far > 6.0 and angle < 0.9:
		_forward(SPEED * _lame())
	if _timer < _rest:
		return
	if far < 4.6 and angle > 0.7:
		_wind(foe)
	elif angle < 0.4 and far < 14.0 and (far < 7.0 or randf() < 0.5):
		_draw_back()
	elif angle < 1.2 and far > 4.5:
		_start_aim()
	elif _timer > _rest + 2.5:
		_wind(foe)


# --- Las ballestas ---

func _start_aim() -> void:
	_shots = 0
	_go(Move.AIM)
	Sfx.play(&"chain", global_position + Vector3.UP * DECK_Y, -8.0)


func _aim(foe: Player, delta: float) -> void:
	if foe:
		_turn_to(foe.global_position, delta, 0.6)
		for bow in _bows:
			var to: Vector3 = bow.to_local(foe.global_position + Vector3.UP * 1.1)
			bow.rotate_object_local(Vector3.UP, clampf(atan2(-to.x, -to.z), -2.0 * delta, 2.0 * delta))
	var due: float = AIM_TIME + SECOND_SHOT * _shots
	if _timer - delta < due - 0.35 and _timer >= due - 0.35:
		_flash(_bows[_shots].to_global(Vector3(0.0, 0.2, -0.9)))
	if _timer < due:
		return
	_fire(_bows[_shots], foe)
	_shots += 1
	if _shots >= _bows.size():
		_rest = 1.0
		_go(Move.ROLL)


func _fire(bow: Node3D, foe: Player) -> void:
	var from: Vector3 = bow.to_global(Vector3(0.0, 0.2, -1.2))
	Sfx.play(&"bow", from, 2.0)
	(bow.get_node("Bolt") as Node3D).visible = false
	if foe == null:
		return
	var bolt: Quarrel = Quarrel.spawn_heavy(get_parent(), from, foe.global_position + Vector3.UP * 1.1, orme)
	bolt.damage = BOLT_DAMAGE
	bolt.posture_damage = BOLT_POSTURE
	bolt.scale = Vector3(4.5, 4.5, 2.0)
	bolt.landed.connect(func(result: int) -> void:
		if result == HitData.Result.DEFLECTED and orme.riding:
			orme.posture.add(BOLT_DEFLECTED))


# --- El ariete ---

func _draw_back() -> void:
	_go(Move.DRAW_BACK)
	Sfx.play(&"heavy_step", global_position)
	Voice.say(orme.voice, &"attack", orme.lock_point())
	_flash(_ram.to_global(Vector3(0.0, 0.2, -1.9)), 0.8)


func _charge() -> void:
	_go(Move.CHARGE)
	_ram_hit = false
	var hit := HitData.create(orme, RAM_DAMAGE * orme.damage_scale, RAM_POSTURE, RAM_DEFLECTED)
	hit.heavy = true
	_shape(Vector3(2.0, 1.8, 1.9), Vector3(0.0, 0.95, -3.0))
	hitbox.activate(hit)
	Sfx.play(&"swing", global_position, 2.0)


func _run(_delta: float) -> void:
	_forward(CHARGE_SPEED * _lame() * (1.0 if not _ram_hit else 0.3))
	for lane: FloodLane in lanes:
		if lane.is_wet(global_position):
			_slip()
			return
	for i in get_slide_collision_count():
		var bump: KinematicCollision3D = get_slide_collision(i)
		if absf(bump.get_normal().y) < 0.4 and bump.get_normal().dot(-global_basis.z) < -0.5:
			Sfx.play(&"slam", _ram.global_position)
			CombatFX.dust(_ram.to_global(Vector3(0.0, 0.0, -2.0)))
			CombatFX.shake(0.4)
			_hold(2.4)
			return
	if _timer >= CHARGE_TIME:
		_rest = 0.9
		_go(Move.ROLL)


func _slip() -> void:
	_spin_way = 1.0 if randf() < 0.5 else -1.0
	_go(Move.SLIP)
	Sfx.play(&"slam", global_position, -2.0)
	CombatFX.shake(0.3)
	orme.posture.add(SLIP_POSTURE)


func _on_hit(result: int, _where: Hurtbox) -> void:
	if result == HitData.Result.IGNORED or move != Move.CHARGE:
		return
	_ram_hit = true
	if result == HitData.Result.DEFLECTED:
		_hold(1.7)
		orme.posture.add(RAM_DEFLECTED)
	else:
		_rest = 1.4
		_go(Move.ROLL)


# --- El giro ---

func _wind(foe: Player) -> void:
	_spin_way = signf(_angle_to(foe.global_position))
	if _spin_way == 0.0:
		_spin_way = 1.0
	_go(Move.WIND)
	orme.body.danger_flash()
	Sfx.play(&"danger", orme.lock_point())
	Voice.say(orme.voice, &"danger", orme.lock_point())
	orme.danger_warned.emit(HitData.Kind.SWEEP)


func _spin() -> void:
	_go(Move.SPIN)
	var hit := HitData.create(orme, SPIN_DAMAGE * orme.damage_scale, 30.0, 0.0)
	hit.kind = HitData.Kind.SWEEP
	var disc := CylinderShape3D.new()
	disc.radius = SPIN_REACH
	disc.height = 0.7
	(hitbox.get_node("Shape") as CollisionShape3D).shape = disc
	hitbox.position = Vector3(0.0, 0.4, 0.0)
	hitbox.activate(hit)
	Sfx.play(&"swing", global_position, 3.0)
	for i in 6:
		CombatFX.scuff(global_position + Vector3.FORWARD.rotated(Vector3.UP, i * PI / 3.0) * 2.8, &"stone", 5)


func _shape(size: Vector3, at: Vector3) -> void:
	var box := BoxShape3D.new()
	box.size = size
	(hitbox.get_node("Shape") as CollisionShape3D).shape = box
	hitbox.position = at


## Al rodar no hace daño: aparta a quien tenga pegado.
func _push_out(foe: Player) -> void:
	var at: Vector3 = to_local(foe.global_position)
	var room := Vector2(HALF.x + 0.42 - absf(at.x), HALF.z + 0.42 - absf(at.z))
	if at.y > 1.5 or room.x <= 0.0 or room.y <= 0.0:
		return
	var way := Vector3(signf(at.x) * room.x, 0.0, 0.0) if room.x < room.y else Vector3(0.0, 0.0, signf(at.z) * room.y)
	foe.move_and_collide(global_basis * way)


# --- Lo que se ve -----------------------------------------------------------------------------

func _flash(at: Vector3, size: float = 0.6) -> void:
	Sfx.play(&"glint", at)
	_spark.global_position = at
	_spark.visible = true
	var tween := _spark.create_tween()
	tween.tween_property(_spark, "scale", Vector3.ONE * size, 0.08).from(Vector3.ONE * 0.05)
	tween.tween_property(_spark, "scale", Vector3.ONE * 0.05, 0.22)
	tween.tween_callback(_spark.hide)


func _animate(delta: float) -> void:
	# Se vence hacia las patas rotas; sin fuerzas, se sienta.
	var lean := Vector3.ZERO
	for i in legs.size():
		if legs[i] <= 0.0:
			lean += Vector3(-signf(LEGS[i].z) * -0.05, 0.0, -signf(LEGS[i].x) * 0.06)
	var down: float = 0.09 * broken_legs()
	if move in [Move.SLUMP, Move.WRECK]:
		lean.x -= 0.09
		down += 0.32
	_tilt = _tilt.lerp(lean, 1.0 - exp(-6.0 * delta))
	_drop = lerpf(_drop, down, 1.0 - exp(-7.0 * delta))
	var going: float = Vector2(velocity.x, velocity.z).length()
	_creak_left -= delta * (0.4 + going)
	if _creak_left <= 0.0 and going > 0.3:
		_creak_left = 1.5
		Sfx.play(&"creak", global_position + Vector3.UP * 0.6, 3.0 if move == Move.CHARGE else 0.0, 0.1)
	_chassis.rotation = _tilt + Vector3(0.0, 0.0, sin(_timer * 9.0) * 0.006 * minf(going, 3.0))
	_chassis.position.y = -_drop
	var ram_z: float = 0.0
	match move:
		Move.DRAW_BACK:
			ram_z = 0.9 * smoothstep(0.1, 0.8, _timer / DRAW_TIME)
		Move.CHARGE:
			ram_z = -0.7
	_ram.position.z = lerpf(_ram.position.z, ram_z, 1.0 - exp(-(14.0 if move == Move.CHARGE else 6.0) * delta))
	if move != Move.AIM:
		for bow in _bows:
			bow.rotation.y = lerp_angle(bow.rotation.y, 0.0, 1.0 - exp(-3.0 * delta))
	if move == Move.ROLL and _timer > 0.5:
		for bow in _bows:
			(bow.get_node("Bolt") as Node3D).visible = true
	_move_crew(delta, going)


func _move_crew(delta: float, going: float) -> void:
	for i in crew.size():
		var man: Mannequin = crew[i]
		if not man.visible:
			continue
		if not _crew_gone:
			man.position.y = -maxf(_drop - 0.12, 0.0)  # Se agachan con el tablero.
			man.update_locomotion(-global_basis.z * going, -man.global_basis.z)
			man.consume_root_motion()
			continue
		# A casa: salen por donde vinieron.
		var goal: Vector3 = _exit
		if absf(man.global_position.z - _exit.z) > 21.0:
			goal = _exit.lerp(home, 0.5) + Vector3((i - 1.5) * 0.7, 0.0, 0.0)
		var way: Vector3 = (goal - man.global_position) * Vector3(1.0, 0.0, 1.0)
		if way.length() < 1.5 or _timer > 12.0:
			man.visible = false
			continue
		if _timer < 0.4 + i * 0.25:
			continue
		way = way.normalized()
		man.global_position += way * 4.6 * delta
		man.global_rotation.y = lerp_angle(man.global_rotation.y, atan2(-way.x, -way.z), 1.0 - exp(-8.0 * delta))
		man.update_locomotion(way * 4.6, way)
		man.consume_root_motion()


# --- Cómo está hecha -----------------------------------------------------------------------------

static func _beam(at: Vector3, size: Vector3, color: Color, turn := Basis()) -> Array:
	var box := BoxMesh.new()
	box.size = size
	return [box, Transform3D(turn, at), color]


static func _view(parent: Node3D, parts: Array) -> MeshInstance3D:
	var view := MeshInstance3D.new()
	view.mesh = BlockBatch.merge(parts)
	parent.add_child(view)
	return view


func _build() -> void:
	const WOOD: Color = StylePalette.WOOD
	const IRON: Color = StylePalette.SLATE_DARK
	_chassis = Node3D.new()
	add_child(_chassis)
	var frame: Array = []
	for i in 7:  # El tablero, de tablones.
		frame.append(_beam(Vector3(0.0, DECK_Y, -1.92 + i * 0.64), Vector3(3.3, 0.12, 0.6), WOOD))
	for side: float in [-1.0, 1.0]:
		frame.append(_beam(Vector3(side * 1.45, DECK_Y - 0.18, 0.0), Vector3(0.2, 0.26, 4.5), WOOD))
		frame.append(_beam(Vector3(side * 1.5, 0.72, 0.0), Vector3(0.14, 0.16, 3.9), WOOD))
		frame.append(_beam(Vector3(side * 1.52, 1.3, 0.1), Vector3(0.06, 0.9, 2.5), StylePalette.LEATHER))  # Mantas de cuero que tapan a los que empujan.
		frame.append(_beam(Vector3(side * 1.5, 1.25, 0.0), Vector3(0.1, 0.12, 4.2), WOOD, Basis(Vector3.RIGHT, 0.32 * side)))
		frame.append(_beam(Vector3(side * 1.55, DECK_Y + 0.5, 0.9), Vector3(0.07, 0.9, 0.07), WOOD))
		frame.append(_beam(Vector3(side * 1.55, DECK_Y + 0.5, 2.1), Vector3(0.07, 0.9, 0.07), WOOD))
		frame.append(_beam(Vector3(side * 1.55, DECK_Y + 0.93, 1.5), Vector3(0.08, 0.08, 1.35), WOOD))
	for z: float in [-0.95, 0.55]:  # Las barras de empujar.
		frame.append(_beam(Vector3(0.0, 1.12, z), Vector3(2.9, 0.09, 0.09), WOOD))
	frame.append(_beam(Vector3(0.0, DECK_Y - 0.18, -2.15), Vector3(3.2, 0.3, 0.22), IRON))
	frame.append(_beam(Vector3(0.0, DECK_Y + 0.93, 2.1), Vector3(3.15, 0.08, 0.08), WOOD))
	_view(_chassis, frame)
	for i in LEGS.size():
		var leg := Node3D.new()
		leg.name = LEG_NAMES[i]
		leg.position = LEGS[i]
		add_child(leg)
		var wheel := CylinderMesh.new()
		wheel.top_radius = 0.34
		wheel.bottom_radius = 0.34
		wheel.height = 0.2
		wheel.radial_segments = 14
		wheel.rings = 1
		_view(leg, [_beam(Vector3(0.0, 1.12, 0.0), Vector3(0.34, 1.75, 0.34), WOOD), _beam(Vector3(0.0, 0.62, 0.0), Vector3(0.42, 0.14, 0.42), IRON),
			_beam(Vector3(0.0, 1.6, 0.0), Vector3(0.42, 0.14, 0.42), IRON), [wheel, Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.0, 0.34, 0.0)), WOOD]])
		_leg_views.append(leg)
	_ram = Node3D.new()
	_ram.position.y = 0.95
	_chassis.add_child(_ram)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.2
	trunk.bottom_radius = 0.24
	trunk.height = 3.2
	trunk.radial_segments = 10
	trunk.rings = 1
	var head := CylinderMesh.new()
	head.top_radius = 0.2
	head.bottom_radius = 0.33
	head.height = 0.5
	head.radial_segments = 8
	head.rings = 1
	var lying := Basis(Vector3.RIGHT, -PI * 0.5)
	_view(_ram, [[trunk, Transform3D(lying, Vector3(0.0, 0.0, -1.4)), WOOD], [head, Transform3D(lying, Vector3(0.0, 0.0, -3.1)), IRON]])
	for side: float in [-1.0, 1.0]:
		_bows.append(_build_bow(Vector3(side * 1.0, DECK_Y + 0.55, -1.35)))
	_spark = MeshInstance3D.new()
	var star := QuadMesh.new()
	star.size = Vector2.ONE
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	glow.billboard_keep_scale = true
	glow.albedo_color = Color(1.0, 1.0, 0.92)
	star.material = glow
	_spark.mesh = star
	_spark.visible = false
	_spark.top_level = true
	add_child(_spark)
	_build_crew()
	_build_bodies()


## Una ballesta gigante sobre su horquilla, con el virote cargado.
func _build_bow(at: Vector3) -> Node3D:
	const WOOD: Color = StylePalette.WOOD
	const IRON: Color = StylePalette.SLATE_DARK
	_view(_chassis, [_beam(at + Vector3(0.0, -0.28, 0.0), Vector3(0.16, 0.5, 0.16), WOOD)])
	var bow := Node3D.new()
	bow.position = at
	_chassis.add_child(bow)
	var parts: Array = [_beam(Vector3(0.0, 0.05, -0.1), Vector3(0.18, 0.16, 1.7), WOOD), _beam(Vector3(0.0, 0.05, -0.85), Vector3(0.26, 0.24, 0.16), IRON)]
	for side: float in [-1.0, 1.0]:
		parts.append(_beam(Vector3(side * 0.42, 0.08, -0.78), Vector3(0.84, 0.1, 0.09), IRON, Basis(Vector3.UP, side * -0.3)))
		parts.append(_beam(Vector3(side * 0.4, 0.14, -0.3), Vector3(0.95, 0.02, 0.02), StylePalette.BONE, Basis(Vector3.UP, side * 0.42)))
	_view(bow, parts)
	var bolt: MeshInstance3D = _view(bow, [_beam(Vector3(0.0, 0.17, -0.45), Vector3(0.06, 0.06, 1.5), WOOD), _beam(Vector3(0.0, 0.17, -1.26), Vector3(0.09, 0.07, 0.2), IRON)])
	bolt.name = "Bolt"
	return bow


func _build_crew() -> void:
	for i in CREW.size():
		var man := MANNEQUIN.instantiate() as Mannequin
		man.weapon = Mannequin.Weapon.NONE
		man.outfit = &"sapper"
		man.body_color = StylePalette.ASH
		man.stance = &"heavy"
		man.position = CREW[i]
		add_child(man)
		crew.append(man)


func _build_bodies() -> void:
	var solid := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(HALF.x * 2.0, 2.3, HALF.z * 2.0)
	solid.shape = box
	solid.position.y = 1.2
	add_child(solid)
	hurtbox = Hurtbox.new()
	hurtbox.collision_layer = 16
	hurtbox.collision_mask = 0
	hurtbox.target = self
	var soft := CollisionShape3D.new()
	var wide := BoxShape3D.new()
	wide.size = Vector3(HALF.x * 2.0 + 0.7, 2.2, HALF.z * 2.0 + 0.7)
	soft.shape = wide
	soft.position.y = 1.1
	hurtbox.add_child(soft)
	add_child(hurtbox)
	hitbox = Hitbox.new()
	hitbox.collision_layer = 0
	hitbox.collision_mask = 8
	var reach := CollisionShape3D.new()
	reach.name = "Shape"
	reach.shape = BoxShape3D.new()
	hitbox.add_child(reach)
	hitbox.hit_landed.connect(_on_hit)
	add_child(hitbox)
