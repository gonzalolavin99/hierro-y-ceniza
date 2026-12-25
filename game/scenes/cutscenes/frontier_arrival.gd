class_name FrontierArrival
extends LevelCutscene
## La llegada a la Frontera (Acto IV, docs/22 §3.0), la primera vez: los carros del Regente suben el último puerto de noche, y
## Kael los adelanta a pie. Nadie lo mira, menos uno. Planos: pass, wheels, carter, frank, border.

const FROM: Vector3 = Vector3(1.2, 0.0, 11.0)
const TO: Vector3 = Vector3(1.6, 0.0, 18.2)

var _road: FrontierRoad


func setup(road: FrontierRoad, player: Player) -> void:
	_road = road
	_player = player


func _begin() -> void:
	Story.mark_heard(&"story_frontier")  # La dice aquí, no al cruzar su zona.
	_player.global_position = Relief.to_world(FROM) + Vector3.UP * 0.05
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	_player.snap_facing(Vector3.BACK)
	_player.body.at_ease(&"calm")
	_player.body.look_ahead()
	_road.set_column(true)


func _run() -> void:
	# 1. El puerto, desde el aire: una sola fila de luces que sube.
	shot = &"pass"
	_shot(Vector3(12.5, 8.5, -0.4), Vector3(0.0, 4.6, 48.0), Vector3(9.5, 7.0, 4.0), 9.0)
	if not await _wait(6.4):
		return
	# 2. A ras de suelo: ruedas, barro, y él, que pasa.
	_road.set_column(false)
	shot = &"wheels"
	_shot(Vector3(11.4, 0.45, 10.4), Vector3(1.4, 0.95, 13.2), Vector3(11.2, 0.5, 11.2), 6.0)
	_walk_kael(Relief.to_world(TO), 1.45)
	Sfx.play(&"creak", Relief.to_world(Vector3(8.0, 0.6, 14.0)))
	if not await _wait(4.2):
		return
	# 3. Un carretero se quita el gorro.
	shot = &"carter"
	var man: Vector3 = _road.carter.global_position + Vector3.UP * 1.5
	_place(man + Vector3(-2.0, 0.1, 1.5), man + Vector3(-0.1, -0.1, 0.0))
	_push(man + Vector3(-1.7, 0.1, 1.3), 5.0)
	_road.carter.salute()
	if not await _wait(0.9) or not await _line(&"villager", &"road_carter", 0.9, man):
		return
	# 4. Frank huele la lona, y no le gusta.
	shot = &"frank"
	_player.snap_facing(Vector3(0.45, 0.0, 1.0))
	if not await _wait(0.1):
		return
	_close_up(_player.body, 1.62, 1.35)
	if _with_frank():
		_player.frank.gesture(Frank.Pose.LOOK_OUT, 1.5)
	if not await _wait(1.6):
		return
	if _with_frank():
		_player.frank.gesture(Frank.Pose.CLING, 9.0)
	if not await _wait(2.4):
		return
	# 5. La frontera, al fondo. Humo de cocina.
	shot = &"border"
	_shot(Vector3(0.8, 2.4, 47.0), Vector3(-1.5, 3.6, 76.0), Vector3(0.4, 4.2, 54.5), 11.0)
	if not await _wait(1.0) or not await _line(&"narrator", &"story_frontier", 2.0):
		return
	_finish()


## Un plano en las medidas del plano del nivel (la altura, sobre el suelo de cada sitio), sin dejar de mirar a `look`. Elegidos a
## mano: no se aparta de los muros.
func _shot(from: Vector3, look: Vector3, to: Vector3, seconds: float) -> void:
	if _cam_tween:
		_cam_tween.kill()
	_look = _spot(look)
	_camera.global_position = _spot(from)
	_camera.look_at(_look)
	var end := Transform3D(Basis(), _spot(to)).looking_at(_look)
	_cam_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_tween.tween_property(_camera, "global_transform", end, seconds)


static func _spot(plan: Vector3) -> Vector3:
	return Relief.to_world(Vector3(plan.x, 0.0, plan.z)) + Vector3.UP * plan.y


func _with_frank() -> bool:
	return _player.frank != null and _player.frank.mode == Frank.Mode.PERCHED


func _end() -> void:
	_road.set_column(false)
	_player.body.at_ease(&"")
	_player.global_position = Relief.to_world(TO) + Vector3.UP * 0.05
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	_player.snap_facing(Vector3.BACK)
	Story.act = 4
	Story.mark_heard(StoryMarks.villager(&"road_carter"))
	Story.mark_heard(StoryMarks.SCENE_FRONTIER)
	SaveGame.save(_player)
