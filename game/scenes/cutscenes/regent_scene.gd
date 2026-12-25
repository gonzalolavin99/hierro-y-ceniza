class_name RegentScene
extends LevelCutscene
## El Regente, junto al primer carro (Acto IV, docs/22 §3.1): la única vez que Kael lo ve desde el prólogo. Es el mismo hombre
## bueno, con una manta en los hombros; mira el camino antes que a Kael, levanta la mano hacia él y la deja caer. El juego no
## lo acusa de nada. Planos: wide, regent, kael, road, hand, aren.

## Dónde se pone Kael.
const GUEST: Vector3 = Vector3(2.5, 0.0, 30.0)

var _road: FrontierRoad
var _regent: Mannequin


func setup(road: FrontierRoad, player: Player) -> void:
	_road = road
	_regent = road.regent
	_player = player


func _begin() -> void:
	_cast.add(&"kael_scene", _player.body)
	_cast.add(&"regent", _regent, &"behind")
	_player.global_position = Relief.to_world(GUEST) + Vector3.UP * 0.05
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	_player.snap_facing(_regent.global_position - _player.global_position)
	_turn(_player.global_position)
	if _player.frank and _player.frank.mode == Frank.Mode.PERCHED:  # No saca la cabeza en toda la escena.
		_player.frank.gesture(Frank.Pose.COVER_EYES, 90.0)


func _run() -> void:
	var kael: Vector3 = _player.global_position
	var him: Vector3 = _regent.global_position
	var to: Vector3 = ((him - kael) * Vector3(1.0, 0.0, 1.0)).normalized()
	var side: Vector3 = to.cross(Vector3.UP)
	shot = &"wide"
	_place(kael - to * 2.7 - side * 1.7 + Vector3.UP * 1.7, him + Vector3.UP * 1.25)
	_push(kael - to * 1.6 - side * 1.2 + Vector3.UP * 1.65, 7.0)
	if not await _wait(1.2) or not await _line(&"regent", &"road_thin", 0.9, _mouth()):
		return
	if not await _kael(&"road_1"):
		return
	# Pregunta mirando la empalizada, no a él.
	shot = &"road"
	_cast.still = true
	_turn(Relief.to_world(Vector3(0.0, 0.0, 74.0)))
	_regent.look_ahead()
	_place(him - Vector3.BACK * 2.3 + Vector3(1.0, 1.75, 0.0), him + Vector3(-1.0, 1.5, 6.0))
	_push(him - Vector3.BACK * 1.9 + Vector3(0.9, 1.7, 0.0), 6.0)
	if not await _wait(0.8) or not await _line(&"regent", &"road_long", 1.1, _mouth()) or not await _kael(&"road_2"):
		return
	_turn(kael)
	_cast.still = false
	if not await _wait(0.6):
		return
	if not await _he(&"road_noon") or not await _kael(&"road_3") or not await _he(&"road_help", 1.2):
		return
	if Story.heard(StoryMarks.ORME_LETTER) and (not await _kael(&"road_4") or not await _he(&"road_orme", 1.0)):
		return
	# La mano que en el prólogo le puso en el hombro.
	shot = &"hand"
	var mid: Vector3 = (kael + him) * 0.5 + Vector3.UP * 1.35
	_place(mid - side * 2.7, mid)
	_push(mid - side * 2.3, 5.0)
	_regent.acting.perform([[0.5, BodyActing.pose(&"point")], [1.5, BodyActing.pose(&"point")], [2.6, BodyActing.pose(&"behind")]], 0.4)
	if not await _wait(3.0):
		return
	# Se va. Lo último lo dice sin volverse.
	shot = &"aren"
	_cast.still = true
	_turn(him + Vector3(2.0, 0.0, 1.2))
	_regent.look_ahead()
	_place(kael + side * 0.7 - to * 0.9 + Vector3.UP * 1.7, him + Vector3.UP * 1.4)
	_push(kael + side * 0.6 - to * 0.6 + Vector3.UP * 1.7, 6.0)
	if not await _wait(1.2) or not await _line(&"regent", &"road_aren", 1.4, _mouth()):
		return
	_finish()


func _mouth() -> Vector3:
	return _regent.global_position + Vector3.UP * 1.6


func _turn(at: Vector3) -> void:
	var way: Vector3 = at - _regent.global_position
	var yaw: float = atan2(-way.x, -way.z)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_regent, "global_rotation:y", lerp_angle(_regent.global_rotation.y, yaw, 1.0), 0.7)


func _he(event: StringName, pause: float = 0.7) -> bool:
	shot = &"regent"
	_close_up(_regent, 1.62, 1.35)
	return await _line(&"regent", event, pause, _mouth())


func _kael(event: StringName) -> bool:
	shot = &"kael"
	_close_up(_player.body, 1.6, 1.4)
	return await _line(&"kael_scene", event, 0.7)


func _end() -> void:
	Story.mark_heard(StoryMarks.SCENE_REGENT)
	_road.sync()
	if _player.frank and _player.frank.mode == Frank.Mode.PERCHED:
		_player.frank.gesture(Frank.Pose.IDLE, 0.1)
	SaveGame.save(_player)
