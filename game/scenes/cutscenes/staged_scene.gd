class_name StagedScene
extends CanvasLayer
## Base de las escenas con su propio decorado: el prólogo y los dos finales. Tiene su mundo 3D (SubViewport con
## own_world_3d), así no toca el nivel; el juego queda en pausa mientras dura (lo pausa Story). Trae la pantalla en negro,
## los subtítulos, "mantén A 1 s para saltarla", la cámara, la gente que camina, y los dos decorados que se repiten: la
## fogata y el salón del Regente. Cada escena escribe su guion en `_run()` y qué pasa después en `_leave()`.

signal finished

const HOLD_TO_SKIP: float = 1.0
## Hasta este giro (unos 110°) no se para: anda en curva.
const CURVES_UNDER: float = 1.9
const CURVE_STEPS: int = 24
const KAEL_COLOR: Color = Color(0.37, 0.3, 0.24)  # El de player.tscn.
const MANNEQUIN: PackedScene = preload("res://scenes/characters/mannequin.tscn")
## Dónde está cada decorado dentro del mundo de la escena.
const FIRE_AT: Vector3 = Vector3.ZERO
const HALL_AT: Vector3 = Vector3(200.0, 0.0, 0.0)
const MUSIC_DB: float = -9.0
## Alto de las bandas negras de arriba y de abajo (parte de la pantalla).
const BAR: float = 0.085
## Cuánto se mueve sola la cámara (m).
const BREATH: float = 0.004

var _viewport: SubViewport
var _world: Node3D
var _camera: Camera3D
var _env: Environment
var _black: ColorRect
var _bars: Control
var _title: Label
var _subtitle: Label
var _skip_label: Label
var _fire_light: OmniLight3D
var _cam_tween: Tween
var _hold: float = 0.0
var _done: bool = false
var _time: float = 0.0
var _overlay_was_visible: bool = false
var _sub_tween: Tween
## Personajes caminando ahora → su velocidad (para su animación de pasos).
var _walkers: Dictionary = {}
## Los que se están volviendo: cuerpo → [ángulo de salida, giro, segundos, tiempo].
var _turns: Dictionary = {}
## A quién le han pedido volverse mientras andaba: lo hará al llegar.
var _after: Dictionary[Mannequin, float] = {}
## Montando un plano nuevo, con la pantalla en negro: nadie tiene que volverse a la vista.
var _cutting: bool = false
## Paseos en marcha: [desde, hasta, segundos, lo que lleva].
var _paths: Dictionary[Mannequin, Dictionary] = {}
var _follow_target: Node3D
var _follow_offset: Vector3
var _follow_look: Vector3
var _follow_smooth: float = 4.0
## Plano actual (para pruebas).
var shot: StringName = &""
## Quién habla con quién.
var _cast := SceneCast.new()
var _music: AudioStreamPlayer
var _bed: AudioStreamPlayer
## Lo que ha andado cada uno desde su último paso (m), y en qué suelo.
var _strides: Dictionary = {}
var ground: StringName = &"stone"
## Titíes sentados en un hombro → en el de quién.
var _perched: Dictionary[Frank, Mannequin] = {}


func _ready() -> void:
	add_to_group("cutscene")
	layer = 70
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_screen()
	_build_music("")
	_build()
	Voice.staged = true
	Voice.subtitle.connect(_on_subtitle)
	# El panel de depuración (F3) no se ve durante la escena.
	_overlay_was_visible = DebugOverlay.visible
	DebugOverlay.visible = false
	_run()


## Los decorados y la gente.
func _build() -> void:
	pass


## El guion (con `await`). Al acabar llama a `_finish()`.
func _run() -> void:
	_finish()


## Qué pasa después de la escena (o al saltarla). Por defecto, del negro al juego.
func _leave() -> void:
	_viewport.get_parent().visible = false
	_bars.visible = false
	_black.color.a = 1.0
	_title.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_black, "color:a", 0.0, 1.2)
	tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	_time += delta
	if _fire_light:
		_fire_light.light_energy = 2.6 + sin(_time * 13.0) * 0.25 + sin(_time * 7.3) * 0.2
	_advance(delta)
	_talkers().look()
	for body: Mannequin in _walkers:
		body.update_locomotion(_walkers[body], -body.global_basis.z)
	_step_sounds(delta)
	for frank in _perched:
		frank.global_transform = perch_on(_perched[frank])
		frank.visible = _perched[frank].visible  # Si no está él, tampoco.
	if _follow_target:
		var want: Vector3 = _follow_target.global_position + _follow_offset
		_camera.global_position = _camera.global_position.lerp(want, 1.0 - exp(-_follow_smooth * delta))
		_camera.look_at(_follow_target.global_position + _follow_look)
	# La cámara respira, como llevada por alguien.
	_camera.h_offset = (sin(_time * 0.83) + 0.5 * sin(_time * 1.9)) * BREATH
	_camera.v_offset = (sin(_time * 1.13 + 1.0) + 0.5 * sin(_time * 2.3)) * BREATH
	if not _done:
		_update_skip(delta)


func _update_skip(delta: float) -> void:
	if Input.is_action_pressed("ui_accept") or Input.is_action_pressed("pause") or Input.is_action_pressed("jump"):
		_hold += delta
		_skip_label.text = "Mantén para saltar la escena  " + "■".repeat(int(_hold / HOLD_TO_SKIP * 10.0))
		_skip_label.modulate.a = 1.0
		if _hold >= HOLD_TO_SKIP:
			_finish()
	else:
		_hold = 0.0
		_skip_label.text = "Mantén A para saltar la escena"
		_skip_label.modulate.a = move_toward(_skip_label.modulate.a, 0.45, delta)


func _finish() -> void:
	if _done:
		return
	_done = true
	Voice.reset()
	Voice.staged = false
	if _music.playing:
		_stop_music(1.0)
	if _bed:
		create_tween().tween_property(_bed, "volume_db", -60.0, 1.0)
	DebugOverlay.visible = _overlay_was_visible
	get_tree().call_group("hud", "clear_subtitle")
	_subtitle.modulate.a = 0.0
	_skip_label.visible = false
	finished.emit()
	_leave()


## El reparto que habla ahora.
func _talkers() -> SceneCast:
	return _cast


## Dice una línea y espera a que termine (más un respiro). Devuelve false si se saltó la escena.
func _line(speaker: StringName, event: StringName, pause: float = 0.6) -> bool:
	if _done:
		return false
	Voice.say(speaker, event)
	_talkers().spoke(speaker, event, Voice.last_seconds)
	await _wait(Voice.last_seconds + pause)
	return not _done


func _face(body: Mannequin, at: Vector3) -> void:
	var to: Vector3 = at - body.global_position
	_turn_body(body, atan2(-to.x, -to.z))


## Vuelve a alguien hacia `yaw`. Con la escena en negro, ya está; a la vista, tarda lo suyo y da pasitos.
func _turn_body(body: Mannequin, yaw: float) -> void:
	var angle: float = absf(wrapf(yaw - body.rotation.y, -PI, PI))
	if _paths.has(body) and not _cutting and _black.color.a <= 0.9:  # Andando no se gira en seco: mira hacia allí y se vuelve al llegar.
		_after[body] = yaw
		return
	if _cutting or angle < 0.06 or _black.color.a > 0.9:
		_turns.erase(body)
		body.acting.lead = 0.0
		body.rotation.y = yaw
		body.acting.turning = 0.0
		return
	_turns[body] = [body.rotation.y, wrapf(yaw - body.rotation.y, -PI, PI), 0.55 + angle * 0.5, 0.0]


## Hacia dónde mira `body`, o hacia dónde mirará cuando acabe de volverse.
func _front(body: Mannequin) -> Vector3:
	if _turns.has(body):
		return Vector3.FORWARD.rotated(Vector3.UP, _turns[body][0] + _turns[body][1])
	return -body.global_basis.z


func _advance_turns(delta: float) -> void:
	for body: Mannequin in _turns.keys():
		var turn: Array = _turns[body]
		turn[3] += delta
		var before: float = body.rotation.y
		var t: float = clampf((float(turn[3]) / float(turn[2]) - 0.14) / 0.86, 0.0, 1.0)  # Primero la cabeza; el cuerpo, detrás.
		body.rotation.y = turn[0] + turn[1] * t * t * t * (t * (t * 6.0 - 15.0) + 10.0)
		body.acting.lead = wrapf(turn[0] + turn[1] - body.rotation.y, -PI, PI)
		body.acting.turning = (body.rotation.y - before) / maxf(delta, 0.0001)
		if turn[3] >= turn[2]:
			_turns.erase(body)
			body.acting.turning = 0.0
			body.acting.lead = 0.0


func _start_music() -> void:
	_music.volume_db = -40.0
	_music.play()
	create_tween().tween_property(_music, "volume_db", MUSIC_DB, 3.0)


func _stop_music(seconds: float) -> void:
	var tween := create_tween()
	tween.tween_property(_music, "volume_db", -40.0, seconds)
	tween.tween_callback(_music.stop)


## Hace caminar a `body` hasta `to` a `speed` m/s, mirando hacia donde va: se vuelve, arranca, anda y frena, como
## cualquiera. Devuelve cuánto tarda.
func _walk(body: Mannequin, to: Vector3, speed: float) -> float:
	var from: Vector3 = body.global_position
	var flat := Vector3(to.x - from.x, 0.0, to.z - from.z)
	var far: float = flat.length()
	if far < 0.02:
		return 0.1
	var yaw: float = atan2(-flat.x, -flat.z)
	var angle: float = absf(wrapf(yaw - body.rotation.y, -PI, PI))
	_after.erase(body)
	var line := PackedVector3Array([from, to])
	if _cutting or _black.color.a > 0.9 or angle < 0.06:
		_paths.erase(body)
		_turn_body(body, yaw)
	elif angle < CURVES_UNDER:  # Sin pararse a girar: sale hacia donde mira y el camino se va curvando.
		_turns.erase(body)
		var bend: Vector3 = from + -body.global_basis.z * minf(far * 0.45, 1.3)
		line.clear()
		for i in CURVE_STEPS + 1:
			var t: float = float(i) / CURVE_STEPS
			line.append(from.lerp(bend, t).lerp(bend.lerp(to, t), t))
		far = 0.0
		for i in CURVE_STEPS:
			far += line[i].distance_to(line[i + 1])
	else:
		_paths.erase(body)
		_turn_body(body, yaw)
	var going: float = clampf((_walkers.get(body, Vector3.ZERO) as Vector3).length() / speed, 0.0, 1.0)
	var brake: float = minf(0.55, far / speed)
	var start: float = brake * (1.0 - going)
	var pause: float = maxf(angle - 0.6, 0.0) * 0.45 if _turns.has(body) else 0.0  # Si estaba de espaldas, primero se vuelve.
	var seconds: float = far / speed + (start + brake) * 0.5
	_walkers[body] = (line[1] - line[0]).normalized() * speed * going
	_paths[body] = {"line": line, "speed": speed, "far": far, "start": start, "brake": brake, "seconds": seconds, "time": -pause}
	return seconds + pause


## Mueve a los que caminan antes que nada en el fotograma (con un Tween, lo que cuelga de ellos iría un fotograma tarde).
func _advance(delta: float) -> void:
	_advance_turns(delta)
	for body: Mannequin in _paths.keys():
		var path: Dictionary = _paths[body]
		path["time"] += delta
		var t: float = maxf(path["time"], 0.0)
		var start: float = path["start"]
		var left: float = maxf(float(path["seconds"]) - t, 0.0)
		var speed: float = path["speed"]
		var done: float  # Metros andados: arranca de menos a más y frena antes de llegar.
		if t < start:
			var first: float = speed * (1.0 - start / float(path["brake"]))
			done = first * t + (speed - first) * t * t / (2.0 * start)
			speed = lerpf(first, speed, t / start)
		elif left < float(path["brake"]):
			speed *= left / float(path["brake"])
			done = float(path["far"]) - speed * left * 0.5
		else:
			done = float(path["far"]) - speed * (left - float(path["brake"]) * 0.5)
		var line: PackedVector3Array = path["line"]
		var ahead: float = maxf(done, 0.0)
		var i: int = 0
		while i < line.size() - 2 and ahead > line[i].distance_to(line[i + 1]):
			ahead -= line[i].distance_to(line[i + 1])
			i += 1
		var way: Vector3 = (line[i + 1] - line[i]).normalized()
		body.global_position = (line[i] + way * ahead) if left > 0.0 else line[-1]
		if line.size() > 2:  # En la curva, el cuerpo sigue al camino y la cabeza ya mira a donde va.
			var before: float = body.rotation.y
			body.rotation.y = lerp_angle(before, atan2(-way.x, -way.z), 1.0 - exp(-5.0 * delta))
			var end: Vector3 = line[-1] - line[-2]
			body.acting.lead = wrapf(atan2(-end.x, -end.z) - body.rotation.y, -PI, PI) * 0.8
		if _after.has(body):
			body.acting.lead = wrapf(_after[body] - body.rotation.y, -PI, PI)
		_walkers[body] = Vector3(way.x, 0.0, way.z) * (speed if path["time"] > 0.0 else 0.0)
		if left <= 0.0:
			_stop_walking(body)


func _stop_walking(body: Mannequin) -> void:
	_walkers.erase(body)
	_paths.erase(body)
	_strides.erase(body)
	body.update_locomotion(Vector3.ZERO, -body.global_basis.z)
	if _after.has(body):
		var yaw: float = _after[body]
		_after.erase(body)
		_turn_body(body, yaw)
	elif not _turns.has(body):
		body.acting.lead = 0.0


## Lo planta en otro sitio, mirando a `look` (corta el paseo que llevara).
func _stand_at(body: Mannequin, at: Vector3, look: Vector3) -> void:
	body.global_position = at
	_turns.erase(body)
	_after.erase(body)
	body.acting.turning = 0.0
	body.acting.lead = 0.0
	body.rotation.y = atan2(at.x - look.x, at.z - look.z)
	_stop_walking(body)


## La cámara sigue a `target` desde `offset` (en el mundo), mirando a su `look` (relativo a él).
## Con `null`, deja de seguir.
func _follow(target: Node3D, offset: Vector3 = Vector3.ZERO, look: Vector3 = Vector3.ZERO, smooth: float = 4.0) -> void:
	if _cam_tween:
		_cam_tween.kill()
	_follow_target = target
	_follow_offset = offset
	_follow_look = look
	_follow_smooth = smooth
	if target:
		_camera.global_position = target.global_position + offset
		_camera.look_at(target.global_position + look)


## Primer plano de la cara de `body` (`height`: altura de la cabeza), desde delante y algo de lado.
func _close_up(body: Mannequin, height: float, distance: float) -> void:
	var head: Vector3 = body.global_position + Vector3.UP * height
	var front: Vector3 = _front(body)
	var side: Vector3 = front.cross(Vector3.UP)
	_place_camera(head + front * distance + side * distance * 0.35 + Vector3.UP * 0.05, head)
	_push_camera(head + front * distance * 0.8 + side * distance * 0.3 + Vector3.UP * 0.05, 6.0, head)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout


func _fade(alpha: float, seconds: float) -> void:
	var tween := create_tween()
	tween.tween_property(_black, "color:a", alpha, seconds)
	await tween.finished


## Pasa por negro a otro sitio: `move` coloca la luz, la cámara y a la gente mientras no se ve.
func _cut_to(name: StringName, move: Callable, out: float = 0.8, into: float = 1.0) -> bool:
	await _fade(1.0, out)
	if _done:
		return false
	shot = name
	_follow(null)
	_cutting = true
	move.call()
	_cutting = false
	await _fade(0.0, into)
	return not _done


func _place_camera(at: Vector3, look: Vector3) -> void:
	if _cam_tween:
		_cam_tween.kill()
	_camera.global_position = at
	_camera.look_at(look)


## Acercamiento lento de la cámara hasta `to` en `seconds` (mirando a donde miraba, o a `look`).
func _push_camera(to: Vector3, seconds: float, look: Variant = null) -> void:
	var start: Transform3D = _camera.global_transform
	var target := Transform3D(start.basis, to)
	if look is Vector3:
		target = target.looking_at(look)
	_cam_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_tween.tween_property(_camera, "global_transform", target, seconds)


func _on_subtitle(text: String, speaker_name: String, seconds: float) -> void:
	if _done:
		return
	_subtitle.text = "%s:  %s" % [speaker_name, text]
	Settings.style_subtitle(_subtitle, 30)
	_subtitle.modulate.a = 1.0
	# Un solo desvanecido a la vez: si no, el de la frase anterior borraba la nueva a medias.
	if _sub_tween:
		_sub_tween.kill()
	_sub_tween = create_tween()
	_sub_tween.tween_interval(seconds)
	_sub_tween.tween_property(_subtitle, "modulate:a", 0.0, 0.4)


## Un maniquí quieto: arrodillado/sentado (`kneel`) o de pie, mirando hacia `look`.
func _person(at: Vector3, look: Vector3, color: Color, size: float, kneel: bool = true,
		weapon: Mannequin.Weapon = Mannequin.Weapon.NONE, ribbon: bool = false, outfit: StringName = &"") -> Mannequin:
	var body := MANNEQUIN.instantiate() as Mannequin
	body.body_color = color
	body.weapon = weapon
	body.ribbon = ribbon
	body.outfit = outfit
	_world.add_child(body)
	body.position = at
	body.scale = Vector3.ONE * size
	var to := look - at
	body.rotation.y = atan2(-to.x, -to.z)  # El maniquí mira hacia su -Z.
	if kneel:
		body.acting.settle(&"grieve", 0.0)
	return body


func _box(at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = Surface.painted(color, Surface.world(color, size))
	mesh_instance.position = at
	_world.add_child(mesh_instance)
	return mesh_instance


## Una caja que da luz (una ventana, una rendija, una vela).
func _glow(at: Vector3, size: Vector3, color: Color, energy: float) -> MeshInstance3D:
	var piece := _box(at, size, color)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = energy
	piece.material_override = mat
	return piece


## Una luz puntual cálida (vela, farol, antorcha).
func _lamp(at: Vector3, energy: float, reach: float, color: Color = Color(1.0, 0.66, 0.36)) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = reach
	lamp.position = at
	_world.add_child(lamp)
	return lamp


func _villager(at: Vector3, look: Vector3, robe: Color, scarf: Color, prop: StringName = &"", gesture: StringName = &"", guise: StringName = &"", size: float = 1.0) -> Villager:
	var villager := Villager.new()
	villager.size = size
	villager.guise = guise
	villager.robe = robe
	villager.scarf = scarf
	villager.prop = prop
	villager.gesture = gesture
	villager.bold = true
	villager.position = at
	var to: Vector3 = look - at
	villager.rotation.y = atan2(to.x, to.z)
	_world.add_child(villager)
	return villager


## Nieve que cae dentro de una caja (`half`: medio tamaño). `wind`: hacia dónde la lleva el aire (m/s).
func _flakes(at: Vector3, half: Vector3, count: int, wind: Vector3 = Vector3(0.25, 0.0, 0.1)) -> CPUParticles3D:
	return _floating(at, half, count, wind + Vector3(0.0, -0.75, 0.0), 0.05, Color(0.86, 0.9, 0.96, 0.95), half.y * 2.0 / 0.75)


## Motas de polvo en un rayo de luz.
func _motes(at: Vector3, half: Vector3, count: int) -> CPUParticles3D:
	return _floating(at, half, count, Vector3(0.02, -0.035, 0.015), 0.018, Color(1.0, 0.86, 0.62, 0.6), 9.0)


func _floating(at: Vector3, half: Vector3, count: int, drift: Vector3, size: float, color: Color, life: float) -> CPUParticles3D:
	var air := CPUParticles3D.new()
	air.amount = count
	air.lifetime = life
	air.preprocess = life
	air.position = at
	air.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	air.emission_box_extents = half
	air.gravity = Vector3.ZERO
	air.direction = drift.normalized()
	air.spread = 18.0
	air.initial_velocity_min = drift.length() * 0.7
	air.initial_velocity_max = drift.length() * 1.3
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	fade.colors = PackedColorArray([Color(color, 0.0), color, color, Color(color, 0.0)])
	air.color_ramp = fade
	var speck := QuadMesh.new()
	speck.size = Vector2.ONE * size
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.vertex_color_use_as_albedo = true
	var round_ := GradientTexture2D.new()  # Redondos y sin borde; pegados a la cámara, se borran.
	round_.width = 16
	round_.height = 16
	round_.fill = GradientTexture2D.FILL_RADIAL
	round_.fill_from = Vector2(0.5, 0.5)
	round_.fill_to = Vector2(1.0, 0.5)
	round_.gradient = Gradient.new()
	round_.gradient.colors = PackedColorArray([Color.WHITE, Color(1.0, 1.0, 1.0, 0.0)])
	mat.albedo_texture = round_
	mat.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	mat.distance_fade_min_distance = 0.8
	mat.distance_fade_max_distance = 2.5
	speck.material = mat
	air.mesh = speck
	air.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(air)
	return air


## Un tocón para sentarse.
func _stump(at: Vector3, height: float) -> void:
	var mesh_instance := MeshInstance3D.new()
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.24
	trunk.bottom_radius = 0.28
	trunk.height = height
	trunk.radial_segments = 11
	trunk.rings = 1
	trunk.material = StylePalette.material(StylePalette.WOOD)
	mesh_instance.mesh = trunk
	mesh_instance.position = at + Vector3.UP * height * 0.5
	_world.add_child(mesh_instance)


## Un decorado hecho con las piezas de los niveles (SceneSet), en `at`.
func _place_set(make: Callable, at: Vector3) -> SceneSet:
	var made: SceneSet = SceneSet.built(make)
	made.position = at
	_world.add_child(made)
	return made


# --- Lo que se oye ------------------------------------------------------------------------------------

## El aire del sitio, en bucle (de assets/audio/ambient). Vacío: silencio.
func _air(track: String, volume: float = -16.0) -> void:
	if _bed == null:
		_bed = AudioStreamPlayer.new()
		_bed.bus = AudioMix.AMBIENT
		_bed.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_bed)
	_bed.stop()
	if track == "" or _done:
		return
	var loop: AudioStreamWAV = load("res://assets/audio/ambient/%s.wav" % track)
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_begin = 0
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	_bed.stream = loop
	_bed.volume_db = volume
	_bed.play()


## Un sonido suelto (de assets/audio, sin extensión): un cierre, un papel, una puerta.
func _sound(path: String, volume: float = -10.0) -> void:
	if _done:
		return
	var one := AudioStreamPlayer.new()
	one.bus = AudioMix.SFX
	one.process_mode = Node.PROCESS_MODE_ALWAYS
	one.stream = load("res://assets/audio/%s.wav" % path)
	one.volume_db = volume
	add_child(one)
	one.finished.connect(one.queue_free)
	one.play()


## Los pasos de los que andan, más flojos cuanto más lejos de la cámara.
func _step_sounds(delta: float) -> void:
	for body: Mannequin in _walkers:
		var falls: int = body.acting.footfalls
		if _strides.get(body, falls) != falls:
			var far: float = body.global_position.distance_to(_camera.global_position)
			if far < 24.0:
				_sound("sfx/step_%s_%d" % [ground, randi_range(1, 5)], -13.0 - far * 0.9)
		_strides[body] = falls


func is_done() -> bool:
	return _done


## La pista de la escena (vacía = en silencio).
func _build_music(path: String) -> void:
	if _music == null:
		_music = AudioStreamPlayer.new()
		_music.bus = AudioMix.MUSIC
		_music.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_music)
	if path == "" or not ResourceLoader.exists(path):
		return
	var track: AudioStreamWAV = load(path)
	track.loop_mode = AudioStreamWAV.LOOP_FORWARD
	track.loop_begin = 0
	track.loop_end = int(track.get_length() * track.mix_rate)
	_music.stream = track


## Un tití en el hombro izquierdo de `body` (el de Kael o, en el epílogo, el viejo de rulos grises).
func _perch_frank(body: Mannequin, old: bool = false) -> Frank:
	var frank := Frank.new()
	frank.old = old
	_world.add_child(frank)
	frank.visible = true
	frank.scale = Vector3.ONE
	_perched[frank] = body
	return frank


static func perch_on(body: Mannequin) -> Transform3D:
	var arm: Vector3 = body.bone_attachment(Bones.name(&"LeftArm")).global_position
	var inward: Vector3 = body.bone_attachment(Bones.name(&"Neck")).global_position - arm
	inward.y = 0.0
	var forward: Vector3 = (-body.global_basis.z).normalized().rotated(Vector3.UP, deg_to_rad(18.0))
	return Transform3D(Basis.looking_at(forward, Vector3.UP), arm + inward * Frank.PERCH_TOWARD_NECK + Vector3.UP * Frank.PERCH_HEIGHT)


func _build_screen() -> void:
	var container := SubViewportContainer.new()
	container.stretch = true
	container.set_anchors_preset(Control.PRESET_FULL_RECT)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(container)
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.msaa_3d = Viewport.MSAA_2X
	container.add_child(_viewport)
	_world = Node3D.new()
	# Aquí todo lo mueven los tweens: sin esto, al cambiar de plano la cámara pasaba un fotograma a medio camino.
	_world.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_viewport.add_child(_world)
	_camera = Camera3D.new()
	_camera.fov = 50.0
	_world.add_child(_camera)
	_camera.make_current()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.015, 0.012, 0.012)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.32, 0.26, 0.2)
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.06, 0.05, 0.05)
	env.fog_density = 0.03
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	_world.add_child(world_env)
	_env = env
	_bars = Control.new()  # Las dos bandas negras.
	_bars.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bars)
	for top: bool in [true, false]:
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.anchor_right = 1.0
		bar.anchor_top = 0.0 if top else 1.0 - BAR
		bar.anchor_bottom = BAR if top else 1.0
		_bars.add_child(bar)
	_black = ColorRect.new()
	_black.color = Color(0.0, 0.0, 0.0, 1.0)
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_black)
	_title = Label.new()
	_title.text = "HIERRO Y CENIZA"
	_title.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 76)
	_title.add_theme_color_override("font_color", Color(0.93, 0.8, 0.58))
	_title.modulate.a = 0.0
	add_child(_title)
	_subtitle = Label.new()
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle.add_theme_font_size_override("font_size", 30)
	_subtitle.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88))
	_subtitle.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_subtitle.add_theme_constant_override("outline_size", 8)
	_subtitle.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_subtitle.offset_left = -700.0
	_subtitle.offset_right = 700.0
	_subtitle.offset_top = -90.0  # Dentro de la banda negra: se lee siempre, sea cual sea el fondo.
	_subtitle.offset_bottom = -4.0
	_subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_subtitle.add_theme_constant_override("line_spacing", -4)
	_subtitle.modulate.a = 0.0
	add_child(_subtitle)
	_skip_label = Label.new()
	_skip_label.text = "Mantén A para saltar la escena"
	_skip_label.add_theme_font_size_override("font_size", 18)
	_skip_label.add_theme_color_override("font_color", Color(0.8, 0.75, 0.68))
	_skip_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)  # Arriba: abajo van los subtítulos.
	_skip_label.offset_left = -420.0
	_skip_label.offset_top = 30.0
	_skip_label.offset_right = -30.0
	_skip_label.offset_bottom = 60.0
	_skip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_skip_label.modulate.a = 0.45
	add_child(_skip_label)


## Noche, campo abierto: la fogata, sin nadie todavía.
func _build_fire_set() -> void:
	_place_set(SceneSet.camp, FIRE_AT)
	Campfire.flames(_world, FIRE_AT + Vector3.UP * 0.04, 0.82)
	_fire_light = OmniLight3D.new()
	_fire_light.light_color = Color(1.0, 0.58, 0.28)
	_fire_light.omni_range = 11.0
	_fire_light.light_energy = 2.6
	_fire_light.shadow_enabled = true
	_fire_light.position = FIRE_AT + Vector3(0.0, 0.7, 0.0)
	_world.add_child(_fire_light)


## La sala del Regente: piedra clara, columnas, estandartes lisos y la luz dorada de las ventanas (cálida:
## el jugador tiene que sentirse bien recibido).
func _build_hall_set() -> void:
	var stone := Color(0.33, 0.32, 0.31)
	_box(HALL_AT + Vector3(0.0, -0.1, -2.0), Vector3(10.0, 0.2, 26.0), Color(0.24, 0.23, 0.22))
	_box(HALL_AT + Vector3(-5.0, 3.5, -2.0), Vector3(0.4, 7.0, 26.0), stone)
	_box(HALL_AT + Vector3(5.0, 3.5, -2.0), Vector3(0.4, 7.0, 26.0), stone)
	_box(HALL_AT + Vector3(0.0, 3.5, -9.0), Vector3(10.0, 7.0, 0.4), stone)
	_box(HALL_AT + Vector3(0.0, 0.25, -6.0), Vector3(5.0, 0.5, 3.0), Color(0.28, 0.27, 0.26))  # estrado
	_box(HALL_AT + Vector3(0.0, 0.01, 0.0), Vector3(1.8, 0.02, 14.0), Color(0.42, 0.1, 0.09))  # alfombra
	for z in [-6.0, -2.0, 2.0, 6.0]:
		for x in [-3.6, 3.6]:
			_box(HALL_AT + Vector3(x, 3.5, z), Vector3(0.7, 7.0, 0.7), Color(0.38, 0.37, 0.35))
	for x in [-2.2, 2.2]:  # Estandartes lisos, sin símbolos.
		_box(HALL_AT + Vector3(x, 4.3, -8.75), Vector3(1.1, 3.6, 0.06), Color(0.45, 0.08, 0.08))
	for z in [-4.0, 0.0, 4.0]:  # Ventanas altas.
		_glow(HALL_AT + Vector3(4.78, 4.6, z), Vector3(0.05, 2.4, 0.9), Color(1.0, 0.82, 0.54), 1.6)
		var beam := SpotLight3D.new()
		beam.light_color = Color(1.0, 0.84, 0.6)
		beam.light_energy = 3.4
		beam.spot_range = 12.0
		beam.spot_angle = 22.0
		beam.shadow_enabled = true
		beam.position = HALL_AT + Vector3(4.5, 5.0, z)
		_world.add_child(beam)
		beam.look_at(HALL_AT + Vector3(-1.0, 0.0, z + 0.5))
	var torch := OmniLight3D.new()
	torch.light_color = Color(1.0, 0.72, 0.46)
	torch.light_energy = 1.9
	torch.omni_range = 9.0
	torch.position = HALL_AT + Vector3(0.0, 3.0, -7.5)
	_world.add_child(torch)
	_lamp(HALL_AT + Vector3(-1.4, 4.4, 1.6), 1.5, 12.0, Color(1.0, 0.9, 0.76))  # Lo que devuelven los muros.
	_lamp(HALL_AT + Vector3(0.0, 4.4, 8.0), 0.9, 10.0, Color(1.0, 0.86, 0.68))
	_place_set(SceneSet.hall, HALL_AT)
