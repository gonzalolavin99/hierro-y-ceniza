class_name ArenAfter
extends LevelCutscene
## Del Patio de Aren a cada final (Acto IV, docs/22 §3.9). La leyenda: una tienda se abre, la niña mira, y se cierra; Kael abre él
## solo la puerta de la frontera. El juicio: Aren le da una patata y un cuchillo, y sale el sol.
## Planos: tent, door, beyond · potato, peel, dawn.

## La tienda más cercana al patio (plano del nivel), y dónde se asoma la niña.
const TENT_AT: Vector3 = Vector3(14.0, 0.0, 227.0)
const GIRL_AT: Vector3 = Vector3(10.4, 0.0, 227.2)

var _yard: ArenYard
var _ending: StringName
var _girl: Villager


func setup(yard: ArenYard, player: Player, ending: StringName) -> void:
	_yard = yard
	_player = player
	_ending = ending


func _begin() -> void:
	_player.raise_sword()
	_player.velocity = Vector3.ZERO
	if _ending == &"trial":
		_seat_them()
		return
	_cast.add(&"kael_scene", _player.body)
	_girl = Villager.new()
	_girl.bold = true
	_girl.robe = StylePalette.STEEL
	_girl.scarf = StylePalette.BONE
	_girl.size = 0.64
	_girl.guise = &"girl"
	_girl.position = Relief.to_world(GIRL_AT)
	_girl.rotation.y = 0.25
	_yard.get_parent().add_child(_girl)


func _run() -> void:
	if _ending == &"trial":
		await _the_potato()
	else:
		await _the_door()


# --- La leyenda -----------------------------------------------------------------------------------

func _the_door() -> void:
	# 1. Una tienda, y quien se ha despertado con el ruido.
	shot = &"tent"
	var girl: Vector3 = _girl.global_position
	_place(girl + Vector3(-1.9, 1.25, 2.6), girl + Vector3.UP * 0.85)
	_push(girl + Vector3(-1.5, 1.15, 2.1), 5.0)
	if not await _wait(2.8):
		return
	_girl.visible = false
	for tent: LitTent in get_tree().get_nodes_in_group("lit_tents"):
		if tent.global_position.distance_to(Relief.to_world(TENT_AT)) < 2.0:
			tent.set_lit(false)
	if not await _wait(1.7):
		return
	# 2. La puerta. Pesa; la empuja él solo.
	shot = &"door"
	if is_instance_valid(_yard.boss):
		_yard.boss.visible = false
	var door: FrontierDoor = _door()
	var out: Vector3 = _yard.global_basis.z
	_player.global_position = door.global_position - out * 1.25 + Vector3.UP * 0.05
	_player.reset_physics_interpolation()
	_player.snap_facing(out)
	_player.body.look_ahead()
	_place(door.global_position - out * 6.4 + _yard.global_basis.x * 1.9 + Vector3.UP * 1.9, door.global_position + Vector3.UP * 1.7)
	_push(door.global_position - out * 4.9 + _yard.global_basis.x * 1.3 + Vector3.UP * 1.7, 7.0)
	var push: PackedVector3Array = BodyActing.pose(&"push")
	_player.body.acting.perform([[0.4, push], [30.0, push]], 0.5)
	if not await _wait(0.9):
		return
	door.push(3.8)
	_walk_kael(door.global_position + out * 0.5, 0.42)
	if not await _wait(4.4):
		return
	# 3. Al otro lado: un camino vacío, y detrás de él, las ruedas que echan a andar.
	shot = &"beyond"
	_player.body.acting.stop_moves(0.6)
	door.set_open(1.0)
	_player.global_position = Relief.to_world(ArenYard.OUTSIDE)
	_player.reset_physics_interpolation()
	_place(Relief.to_world(ArenYard.OUTSIDE + Vector3(0.9, 1.5, -5.4)), Relief.to_world(ArenYard.OUTSIDE + Vector3(0.0, 1.5, 4.0)))
	_push(Relief.to_world(ArenYard.OUTSIDE + Vector3(1.0, 1.9, -7.0)), 6.0)
	_walk_kael(Relief.to_world(ArenYard.OUTSIDE + Vector3(0.0, 0.0, 5.0)), 0.9)
	for i in 3:
		Sfx.play(&"creak", _yard.to_global(Vector3(-2.0 + i * 2.0, 0.5, -14.0)), 2.0 - i)
		if not await _wait(1.4):
			return
	_finish()


func _door() -> FrontierDoor:
	return get_tree().get_first_node_in_group("frontier_door") as FrontierDoor


# --- El juicio ------------------------------------------------------------------------------------

func _seat_them() -> void:
	var aren: Aren = _yard.aren
	aren.global_position = _yard.to_global(ArenYard.SEAT_AT)
	aren.reset_physics_interpolation()
	aren.rest()
	_player.global_position = _yard.to_global(ArenYard.GUEST_SEAT)
	_player.reset_physics_interpolation()
	_player.snap_facing(-_yard.global_basis.z)
	_cast.add(&"kael_scene", _player.body, &"sit")
	_cast.add(&"aren", aren.body, &"sit")


func _the_potato() -> void:
	var mid: Vector3 = _yard.to_global((ArenYard.SEAT_AT + ArenYard.GUEST_SEAT) * 0.5)
	var front: Vector3 = -_yard.global_basis.z
	var side: Vector3 = _yard.global_basis.x
	# 1. Le da la suya.
	shot = &"potato"
	_place(mid + front * 2.3 + side * 0.5 + Vector3.UP * 1.25, mid + Vector3.UP * 0.95)
	_push(mid + front * 1.9 + side * 0.4 + Vector3.UP * 1.2, 7.0)
	var offer: PackedVector3Array = BodyActing.pose(&"peel_out")
	offer[BodyActing.P.ARM_L] = Vector3(0.35, -0.7, 0.6)
	offer[BodyActing.P.FORE_L] = Vector3(0.5, 0.0, 1.0)
	_yard.aren.body.acting.perform([[0.7, offer], [3.0, offer]], 0.4)
	if not await _wait(1.4) or not await _line(&"aren", &"peel", 0.6, _yard.aren.lock_point()):
		return
	Potato.give(_player.body)
	_yard.aren.body.acting.stop_moves(0.6)
	if not await _wait(0.8):
		return
	# 2. Pelan los dos. Nadie dice nada importante.
	shot = &"peel"
	_cast.still = true
	_player.body.look_ahead()
	_yard.aren.body.look_ahead()
	Potato.peel(_player.body, 20.0)
	Potato.peel(_yard.aren.body, 20.0)
	_place(_yard.to_global(ArenYard.GUEST_SEAT) + front * 1.5 + side * 1.0 + Vector3.UP * 1.05, mid + Vector3.UP * 0.8 + side * 0.4)
	_push(_yard.to_global(ArenYard.GUEST_SEAT) + front * 1.3 + side * 0.8 + Vector3.UP * 1.0, 6.0)
	if not await _wait(1.6):
		return
	if _player.frank and _player.frank.mode == Frank.Mode.PERCHED:
		if not await _line(&"frank", &"peel", 0.8, _player.frank.global_position):
			return
	elif not await _wait(1.6):
		return
	# 3. Sale el sol por el otro país.
	shot = &"dawn"
	_place(mid - side * 4.6 - front * 1.6 + Vector3.UP * 1.7, mid + side * 6.0 + Vector3.UP * 1.9)
	_push(mid - side * 6.0 - front * 2.0 + Vector3.UP * 2.1, 8.0)
	if await _wait(5.5):
		_finish()


func _end() -> void:
	if _girl:
		_girl.queue_free()
	_player.body.acting.stop_moves(0.1)
	Potato.take(_player.body)
	_player.body.at_ease(&"")
